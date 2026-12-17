# ColorSense AI: กฎของโปรเจกต์

แอปช่วยระบุสีสำหรับผู้มีภาวะบกพร่องการมองเห็นสี แผนงานฉบับเต็มอยู่ที่ `docs/PLAN.md` (อ่านก่อนเริ่มแต่ละ Phase)
ชุดสีของธีมอยู่ที่ `tools/theme_tokens.json` (แหล่งความจริงเดียว) และตรวจ Contrast ด้วย `tools/contrast_check.py`

## กฎที่ต้องทำตามเสมอ

1. **แพลตฟอร์ม:** เป็นแอปมือถือ Flutter สำหรับ Android และ iOS เท่านั้น ห้ามเพิ่ม web, windows, macos หรือ linux
2. **สี:** ห้าม hardcode สีใน widget (`Color(0x...)`, `Colors.*`) ให้ใช้ `ColorTokens` จากระบบธีม (`lib/core/theme/`) เท่านั้น
   ข้อยกเว้นเดียวคือการแสดงค่าสีจริงที่วัดได้จากภาพ และแผ่นภาพคัดกรองสายตาซึ่งเป็นสิ่งเร้าทดสอบ
3. **ColorADD:** ทุกที่ที่แสดงชื่อสีต้องแสดงสัญลักษณ์ ColorADD คู่กัน (ใช้ `ColorNameLabel` เมื่อสร้างแล้ว)
4. **ไม่สื่อความหมายด้วยสีอย่างเดียว:** สถานะหรือความหมายใด ๆ ต้องมีไอคอนหรือข้อความกำกับด้วยเสมอ
5. **ภาพต้นฉบับ:** ห้ามแก้ไขพิกเซลของภาพต้นฉบับก่อนวิเคราะห์ ธีมไม่มีผลกับค่าสีที่วัดได้ (เปลี่ยนธีมแล้ว HEX/RGB/Lab ของผลต้องเท่าเดิม)
6. **คัดกรองสายตา:** ข้อความคัดกรองสายตาต้องระบุว่าไม่ใช่การวินิจฉัยทางการแพทย์
7. **อาหาร:** ผลวิเคราะห์อาหารต้องระบุว่าไม่สามารถยืนยันความปลอดภัยของอาหารได้
8. **จราจร:** ผู้ช่วยจราจรต้องเตือนให้ผู้ใช้สังเกตสภาพแวดล้อมจริงเสมอ
9. **ความเป็นส่วนตัว:** ไม่ส่งภาพออกนอกเครื่องหากผู้ใช้ไม่อนุญาต
10. **ฟีเจอร์ใหม่:** อยู่ใน `lib/features/<name>/` และลงทะเบียนผ่าน `FeatureRegistry` (ดู PLAN.md หัวข้อ 2.2)
11. **ข้อความ:** ข้อความที่ผู้ใช้เห็นทุกข้อความอยู่ในไฟล์ ARB (`lib/l10n/app_th.arb` และ `lib/l10n/app_en.arb`) ห้ามเขียนข้อความตรงในโค้ด UI
12. **ก่อนบอกว่าเสร็จ:** ต้องรัน `flutter analyze` และ `flutter test` ให้ผ่าน

## โครงสร้าง

- `lib/core/` ระบบกลาง: theme, accessibility, navigation, orb, ai (offline/online), device, storage, metrics, widgets
- `lib/features/` หน้าจอแต่ละฟีเจอร์ แบ่งเป็น presentation / application / data
- `test/` unit และ widget test, `integration_test/` flow ทั้งแอป
- State management: `flutter_riverpod`, Navigation: `go_router`

## คำสั่งที่ใช้บ่อย

```
flutter pub get
flutter analyze
flutter test
flutter run
python tools/contrast_check.py
```
