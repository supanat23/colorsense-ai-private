import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// เก็บภาพที่ผู้ใช้เลือก "บันทึกภาพด้วย" ไว้ในโฟลเดอร์เอกสารของแอป (ในเครื่องเท่านั้น)
class HistoryImageStore {
  HistoryImageStore(this._directory);

  /// โฟลเดอร์ปลายทาง (ทดสอบใช้โฟลเดอร์ชั่วคราว)
  final Future<Directory> Function() _directory;

  static const folderName = 'history_images';

  /// เปิดที่เก็บในโฟลเดอร์เอกสารของแอป
  factory HistoryImageStore.appDocuments() => HistoryImageStore(() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, folderName));
  });

  Future<Directory> _dir() async {
    final dir = await _directory();
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// บันทึกไฟล์ภาพตามต้นฉบับ (ไม่แก้พิกเซล) คืน path ของไฟล์
  Future<String> save(Uint8List bytes) async {
    final dir = await _dir();
    final file = File(
      p.join(dir.path, '${const Uuid().v4()}${_extension(bytes)}'),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// path ปัจจุบันของภาพที่บันทึกไว้
  ///
  /// iOS เปลี่ยนที่อยู่ของแอปทุกครั้งที่อัปเดต path เต็มที่บันทึกไว้จึงใช้ไม่ได้อีก
  /// ใช้แค่ชื่อไฟล์แล้วต่อกับโฟลเดอร์ปัจจุบัน
  Future<String> resolve(String path) async {
    try {
      return p.join((await _directory()).path, p.basename(path));
    } on Object {
      return path;
    }
  }

  /// ลบไฟล์ภาพ (ไม่มีไฟล์แล้วก็ไม่ error)
  Future<void> delete(String? path) async {
    if (path == null) return;
    final file = File(await resolve(path));
    if (file.existsSync()) await file.delete();
  }

  /// ลบไฟล์ภาพทั้งหมดในโฟลเดอร์ประวัติ
  Future<void> deleteAll() async {
    final dir = await _directory();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  static String _extension(Uint8List b) {
    if (b.length > 4 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return '.png';
    }
    if (b.length > 12 && String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') {
      return '.webp';
    }
    if (b.length > 12 && String.fromCharCodes(b.sublist(4, 8)) == 'ftyp') {
      return '.heic';
    }
    return '.jpg';
  }
}

final historyImageStoreProvider = Provider<HistoryImageStore>(
  (ref) => HistoryImageStore.appDocuments(),
);
