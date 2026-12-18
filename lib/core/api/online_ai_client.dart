import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';

import '../storage/secure_store.dart';

/// เวลารอผลออนไลน์สูงสุด เกินนี้ใช้ผลออฟไลน์
const Duration onlineAiTimeout = Duration(seconds: 8);

/// ด้านยาวสูงสุดของภาพที่ส่งออกนอกเครื่อง
const int onlineMaxSide = 768;

/// ที่อยู่ของ AI proxy (ตั้งตอน build ด้วย --dart-define ไม่มี API key ในแอป)
class OnlineAiConfig {
  const OnlineAiConfig({required this.endpoint, this.seedToken = ''});

  factory OnlineAiConfig.fromEnvironment() => const OnlineAiConfig(
    endpoint: String.fromEnvironment('CS_AI_ENDPOINT'),
    seedToken: String.fromEnvironment('CS_AI_TOKEN'),
  );

  /// เช่น `https://colorsense-ai-proxy.example.workers.dev` (ว่าง = ยังไม่ตั้งค่า)
  final String endpoint;

  /// token ของ proxy ที่ใส่ตอน build ใช้ตั้งค่าใน secure storage ครั้งแรกเท่านั้น
  final String seedToken;

  bool get isConfigured => endpoint.startsWith('https://');

  Uri get analyzeUri => Uri.parse(endpoint).resolve('/analyze');

  /// ชื่อโฮสต์ที่ภาพจะถูกส่งไป (แสดงในหน้าขอความยินยอม)
  String get host => isConfigured ? Uri.parse(endpoint).host : '';
}

final onlineAiConfigProvider = Provider<OnlineAiConfig>(
  (ref) => OnlineAiConfig.fromEnvironment(),
);

/// สาเหตุที่ได้ผลออนไลน์ไม่สำเร็จ (ค่า [code] ใช้เป็น error_code ใน ai_processing_logs)
enum OnlineAiError {
  timeout('timeout'),
  noNetwork('no_network'),
  serverError('server_error'),
  invalidJson('invalid_json'),
  unauthorized('unauthorized'),
  rateLimited('rate_limited'),
  rejected('rejected'),
  notConfigured('not_configured');

  const OnlineAiError(this.code);

  final String code;
}

class OnlineAiException implements Exception {
  const OnlineAiException(this.error, [this.detail]);

  final OnlineAiError error;
  final String? detail;

  @override
  String toString() => 'OnlineAiException(${error.code}, $detail)';
}

/// สีที่ AI บอก (ใช้เป็นข้อมูลเสริมเท่านั้น ค่าสีที่แสดงมาจากการวัดในเครื่อง)
class OnlineAiColor {
  const OnlineAiColor({
    required this.nameTh,
    required this.nameEn,
    required this.hex,
  });

  final String nameTh;
  final String nameEn;
  final String hex;
}

/// ผลจาก AI proxy: {labels, colors[{name_th,name_en,hex}], object_type, confidence, explanation}
class OnlineAiResult {
  const OnlineAiResult({
    required this.labels,
    required this.colors,
    required this.objectType,
    required this.confidence,
    required this.explanation,
  });

  /// แปลง JSON จาก proxy ถ้ารูปแบบผิดโยน [OnlineAiError.invalidJson]
  factory OnlineAiResult.fromJson(Object? json) {
    Never bad(String why) =>
        throw OnlineAiException(OnlineAiError.invalidJson, why);
    if (json is! Map<String, dynamic>) bad('not an object');
    final labels = json['labels'];
    final colors = json['colors'];
    final objectType = json['object_type'];
    final confidence = json['confidence'];
    final explanation = json['explanation'];
    if (labels is! List || labels.any((l) => l is! String)) bad('labels');
    if (colors is! List) bad('colors');
    if (objectType is! String) bad('object_type');
    if (confidence is! num || confidence < 0 || confidence > 1) {
      bad('confidence');
    }
    if (explanation is! String) bad('explanation');
    return OnlineAiResult(
      labels: labels.cast<String>(),
      colors: [
        for (final c in colors)
          if (c
              case {
                'name_th': final String th,
                'name_en': final String en,
                'hex': final String hex,
              }
              when RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex))
            OnlineAiColor(nameTh: th, nameEn: en, hex: hex.toUpperCase())
          else
            bad('color item'),
      ],
      objectType: objectType,
      confidence: confidence.toDouble(),
      explanation: explanation,
    );
  }

  final List<String> labels;
  final List<OnlineAiColor> colors;
  final String objectType;
  final double confidence;
  final String explanation;
}

/// ส่งภาพไปวิเคราะห์ที่ AI proxy
abstract class OnlineAiClient {
  /// [jpeg] ต้องย่อแล้ว (ดู [prepareOnlineJpeg]) [feature] = color/food/fashion/traffic
  Future<OnlineAiResult> analyze({
    required Uint8List jpeg,
    required String feature,
    required String language,
  });
}

/// ย่อภาพ (สำเนา) ให้ด้านยาวไม่เกิน [onlineMaxSide] แล้วเข้ารหัส JPEG
///
/// ไม่แก้ภาพต้นฉบับ: copyResize คืนภาพใหม่เสมอ
Uint8List prepareOnlineJpeg(img.Image image, {int quality = 80}) {
  final longSide = image.width > image.height ? image.width : image.height;
  final resized = longSide <= onlineMaxSide
      ? image
      : image.width >= image.height
      ? img.copyResize(image, width: onlineMaxSide)
      : img.copyResize(image, height: onlineMaxSide);
  return img.encodeJpg(resized, quality: quality);
}

/// token ของ proxy และ id เครื่องแบบสุ่ม เก็บใน flutter_secure_storage
class OnlineAiCredentials {
  OnlineAiCredentials(this._store, this._config);

  static const tokenKey = 'online_ai.token';
  static const deviceIdKey = 'online_ai.device_id';

  final SecureStore _store;
  final OnlineAiConfig _config;

  /// token ใน secure storage (ครั้งแรกตั้งจากค่าที่ใส่ตอน build)
  Future<String?> token() async {
    final saved = await _store.read(tokenKey);
    if (saved != null && saved.isNotEmpty) return saved;
    if (_config.seedToken.isEmpty) return null;
    await _store.write(tokenKey, _config.seedToken);
    return _config.seedToken;
  }

  /// UUID สุ่มครั้งเดียว ใช้เป็น key ของ rate limit ไม่ผูกกับตัวตนหรือเครื่อง
  Future<String> deviceId() async {
    final saved = await _store.read(deviceIdKey);
    if (saved != null && saved.isNotEmpty) return saved;
    final id = const Uuid().v4();
    await _store.write(deviceIdKey, id);
    return id;
  }
}

final onlineAiCredentialsProvider = Provider<OnlineAiCredentials>(
  (ref) => OnlineAiCredentials(
    ref.watch(secureStoreProvider),
    ref.watch(onlineAiConfigProvider),
  ),
);

/// เรียก proxy ผ่าน HTTPS ด้วย dart:io
class HttpOnlineAiClient implements OnlineAiClient {
  HttpOnlineAiClient(this._config, this._credentials);

  final OnlineAiConfig _config;
  final OnlineAiCredentials _credentials;

  @override
  Future<OnlineAiResult> analyze({
    required Uint8List jpeg,
    required String feature,
    required String language,
  }) async {
    if (!_config.isConfigured) {
      throw const OnlineAiException(OnlineAiError.notConfigured);
    }
    final token = await _credentials.token();
    if (token == null) {
      throw const OnlineAiException(OnlineAiError.notConfigured, 'no token');
    }
    final deviceId = await _credentials.deviceId();
    final client = HttpClient()..connectionTimeout = onlineAiTimeout;
    try {
      return await _send(
        client,
        jpeg,
        feature,
        language,
        token,
        deviceId,
      ).timeout(onlineAiTimeout);
    } on TimeoutException {
      throw const OnlineAiException(OnlineAiError.timeout);
    } on SocketException catch (e) {
      throw OnlineAiException(OnlineAiError.noNetwork, e.message);
    } on HandshakeException catch (e) {
      throw OnlineAiException(OnlineAiError.noNetwork, e.message);
    } on HttpException catch (e) {
      throw OnlineAiException(OnlineAiError.serverError, e.message);
    } finally {
      client.close(force: true);
    }
  }

  Future<OnlineAiResult> _send(
    HttpClient client,
    Uint8List jpeg,
    String feature,
    String language,
    String token,
    String deviceId,
  ) async {
    final request = await client.postUrl(_config.analyzeUri);
    request.headers
      ..contentType = ContentType.json
      ..set(HttpHeaders.authorizationHeader, 'Bearer $token')
      ..set('x-device-id', deviceId);
    request.add(
      utf8.encode(
        jsonEncode({
          'image': base64Encode(jpeg),
          'feature': feature,
          'language': language,
        }),
      ),
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return parseOnlineResponse(response.statusCode, body);
  }
}

/// แปลงคำตอบของ proxy เป็นผลหรือ [OnlineAiException]
OnlineAiResult parseOnlineResponse(int status, String body) {
  switch (status) {
    case 200:
      final Object? json;
      try {
        json = jsonDecode(body);
      } on FormatException {
        throw const OnlineAiException(OnlineAiError.invalidJson, 'not json');
      }
      return OnlineAiResult.fromJson(json);
    case 401 || 403:
      throw const OnlineAiException(OnlineAiError.unauthorized);
    case 429:
      throw const OnlineAiException(OnlineAiError.rateLimited);
    case 504:
      throw const OnlineAiException(OnlineAiError.timeout, 'upstream');
    case >= 400 && < 500:
      throw OnlineAiException(OnlineAiError.rejected, '$status');
    default:
      throw OnlineAiException(OnlineAiError.serverError, '$status');
  }
}

final onlineAiClientProvider = Provider<OnlineAiClient>(
  (ref) => HttpOnlineAiClient(
    ref.watch(onlineAiConfigProvider),
    ref.watch(onlineAiCredentialsProvider),
  ),
);
