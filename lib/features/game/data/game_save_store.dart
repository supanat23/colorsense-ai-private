import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// เก็บเหรียญ เลเวล ของที่ปลดล็อก และสถิติของโหมดเกมไว้ในเครื่อง
///
/// อยู่ใน shared_preferences จึงถูกลบไปพร้อมกับ "ลบข้อมูลทั้งหมด" ในตั้งค่า
class GameSaveStore {
  static const _key = 'game.player';

  /// ข้อมูลปกติไม่ถึง 2 KB ใหญ่กว่านี้ถือว่าผิดปกติ ไม่บันทึก
  static const _maxLength = 20000;

  Future<String?> load() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  Future<void> save(Map<String, dynamic> player) async {
    final json = jsonEncode(player);
    if (json.length > _maxLength) return;
    await (await SharedPreferences.getInstance()).setString(_key, json);
  }
}

final gameSaveStoreProvider = Provider<GameSaveStore>((ref) => GameSaveStore());
