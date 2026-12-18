import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// ส่งไฟล์ CSV ผ่าน share sheet ของระบบ (ผู้ใช้เลือกปลายทางเอง)
abstract class CsvSharer {
  Future<void> share(String fileName, List<int> bytes, {String? subject});
}

class SystemCsvSharer implements CsvSharer {
  @override
  Future<void> share(
    String fileName,
    List<int> bytes, {
    String? subject,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: subject,
      ),
    );
  }
}

final csvSharerProvider = Provider<CsvSharer>((ref) => SystemCsvSharer());
