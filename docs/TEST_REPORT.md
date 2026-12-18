# ColorSense AI: รายงานผลทดสอบ (Phase 17)

วันที่ทดสอบ: 18 ธันวาคม 2026
เครื่องที่ใช้: Windows 11 (เครื่องพัฒนา), Flutter 3.50.3, Dart 3.14.3
commit ที่ทดสอบ: Phase 17 (ต่อจาก af4948e)

รายงานนี้บอกผลตามจริง ทุกข้อที่ระบุว่า "ผ่าน" รันได้ผลจริงบนเครื่องพัฒนาด้วย `flutter test`
ข้อที่ต้องใช้มือถือจริง กล้องจริง หรือคนทดสอบ ระบุไว้ว่า **ยังไม่ได้ทดสอบ** และยังไม่มีผล

## 1. สรุปผลรวม

| รายการ | คำสั่ง | ผล |
|---|---|---|
| วิเคราะห์โค้ด | `flutter analyze` | ผ่าน ไม่มี issue |
| test ทั้งหมด | `flutter test` | **412 ผ่าน, 0 ไม่ผ่าน** (ใช้เวลาประมาณ 50 วินาที) |
| Contrast | `python tools/contrast_check.py` | **260/260 ผ่าน** (26 คู่ × 10 ธีม, fails = 0) |
| Contrast (Dart) | `test/theme/contrast_test.dart` | ผ่าน และค่าตรงกับรายงานของสคริปต์ |
| Integration test บนเครื่องพัฒนา | `flutter test test/app_flow_test.dart` | ผ่าน |
| Integration test บนมือถือ/emulator | `flutter test integration_test/app_flow_test.dart -d <device>` | **ยังไม่ได้รัน** (ไม่มีเครื่องเชื่อมต่อ) |
| Build Android | `flutter build apk --release` | **สำเร็จ** `build/app/outputs/flutter-apk/app-release.apk` (66.2 MB) |
| Build iOS | `flutter build ipa` | **ยังไม่ได้ทดสอบ** (ต้องใช้ macOS + Xcode) |

## 2. test ที่เพิ่มใน Phase 17

| ไฟล์ | จำนวน | ตรวจอะไร |
|---|---|---|
| `test/theme_matrix_test.dart` | 60 | Dashboard, หน้าผลวิเคราะห์ และ Settings ใน 10 ธีม (5 โปรไฟล์ × Light/Dark) × fontScale 1.0 และ 1.6 เลื่อนจนสุดหน้าแล้วไม่มี overflow หรือ exception |
| `test/accessibility_test.dart` | 6 | `labeledTapTargetGuideline`, `androidTapTargetGuideline` (≥ 48 dp) และ `iOSTapTargetGuideline` (≥ 44 pt) บน Dashboard, หน้ากล้อง/ผลวิเคราะห์ และ Settings ทั้งภาษาไทยและอังกฤษ รวมถึงตรวจ semantics label ของปุ่มวิเคราะห์สี, CS Orb และการ์ดเมนูหลัก |
| `test/test_plan_cases_test.dart` | 7 | กระดาษสีแดง, ภาพแนวนอนแตะมุมขวาบน, โหมดเครื่องบิน 4 ฟีเจอร์, ค่าสีไม่เปลี่ยนตามธีม |
| `test/app_flow_test.dart` + `integration_test/` | 1 (+1 บนเครื่องจริง) | onboarding → วิเคราะห์ภาพตัวอย่าง `assets/samples/red_paper.png` → บันทึก → เปิดประวัติเจอรายการสีแดง |

พบและแก้ระหว่างทดสอบ: การ์ดเมนูบน Dashboard (`AppCard`) ไม่มี semantics label ของตัวเอง TalkBack จึงอ่านชื่อกับคำอธิบายแยกเป็นหลายจุด แก้ให้รวมเป็นปุ่มเดียวด้วย `MergeSemantics`

## 3. ผลตามตาราง Test Case (PLAN.md หัวข้อ 7)

ผล: ✅ ผ่าน (มี test อัตโนมัติ) · ⚠️ ผ่านบางส่วน · ⏳ ยังไม่ได้ทดสอบ (ต้องทดสอบด้วยมือบนเครื่องจริง)

| ประเภท | Test Case | ผล | หลักฐาน / หมายเหตุ |
|---|---|---|---|
| Functional | กระดาษสีแดงล้วน | ⚠️ | ภาพตัวอย่างใน assets ได้ตระกูลแดง + HEX + RGB + ColorSym (`test_plan_cases_test`) แต่ยังไม่ได้ถ่ายกระดาษจริงด้วยกล้อง |
| Functional | บันทึกแล้วเปิดประวัติ | ✅ | `history_test` (ล่าสุดอยู่บนสุด), `app_flow_test` |
| UI | ทุกหน้าที่ fontScale 1.6 | ✅ | `theme_matrix_test` และ test fontScale 1.6 ของทุกหน้าจอเดิม |
| Camera | ปฏิเสธสิทธิ์กล้อง | ⚠️ | `capture_test` ด้วย permission ปลอม ยังไม่ได้ทดสอบหน้าต่างขอสิทธิ์ของ Android/iOS จริง |
| Camera | ภาพแนวนอน แตะมุมขวาบน | ✅ | `test_plan_cases_test` และ EXIF orientation ใน `pixel_sampler_test` |
| Voice | "วิเคราะห์สี" / "analyze color" | ⚠️ | `voice_router_test` ตรวจการแปลงข้อความเป็นคำสั่ง ยังไม่ได้ทดสอบการฟังเสียงจริง |
| Voice | คำที่ไม่ใช่คำสั่ง | ✅ | `voice_router_test` (Orb พูดตอบว่าไม่เข้าใจ + แสดงคำสั่งที่ใช้ได้) |
| AI Accuracy | กระดาษสีมาตรฐาน 20 สี | ⏳ | ยังไม่มีผล ต้องถ่ายกระดาษจริงแล้วจดจำนวนที่ถูก |
| AI Accuracy | ไฟจราจรสีละ 5 ภาพ + ภาพมืด | ⚠️ | `traffic_test` ใช้ภาพสังเคราะห์ (แดง เหลือง เขียว มืด ไม่ได้เล็ง ก้ำกึ่ง) ยังไม่ได้ทดสอบภาพถ่ายจริง |
| Offline | โหมดเครื่องบิน 4 ฟีเจอร์ | ⚠️ | `test_plan_cases_test` จำลองไม่มีเน็ต: ทั้ง 4 ฟีเจอร์ได้ผลและไม่ส่งภาพ ยังไม่ได้เปิดโหมดเครื่องบินบนมือถือจริง |
| Offline | ตัดเน็ตระหว่างรอ Online AI | ⚠️ | `capture_test` (Phase 16) ใช้ client ปลอมที่ค้าง/ล้มเหลว ได้ผลออฟไลน์พร้อมป้าย ยังไม่ได้ทดสอบกับ server จริง (Worker ยังไม่ได้ deploy) |
| Database | ลบรายการที่มีภาพ | ✅ | `database_test`, `history_test` |
| Database | migrate schema 1 → 2 | ✅ | `database_test` (ไฟล์เวอร์ชัน 1 อัปเกรดแล้วข้อมูลยังอยู่) |
| Accessibility | TalkBack/VoiceOver บน Dashboard | ⚠️ | `accessibility_test` ตรวจ label และขนาดแตะผ่าน guideline ของ flutter_test ยังไม่ได้เปิด TalkBack/VoiceOver ฟังจริง |
| Accessibility | ColorSym ทุกจุดที่แสดงชื่อสี | ✅ | `colorsym_test`: ทุกชื่อสีอยู่ใน `ColorNameLabel` พร้อมสัญลักษณ์ ColorSym จากไฟล์ SVG ต้นฉบับ 11 ตัว ทุกสีอ้างอิงมี code ไม่มีที่ขาด (ยังไม่ได้ดูบนมือถือจริง) |
| Performance | วิเคราะห์ 20 ครั้ง เครื่องเก่า/ใหม่ | ⏳ | ยังไม่มีผล ต้องรันบนมือถือจริงแล้วดูหน้าสถิติ |
| Vision Profile | สลับครบ 5 โปรไฟล์ | ✅ | `theme_test`, `onboarding_test` |
| Dark/Light | สลับโหมดในแต่ละโปรไฟล์ | ✅ | `test_plan_cases_test`: HEX/RGB ของผลเหมือนกันทั้ง 10 ธีม |
| Contrast | contrast_check.py + contrast_test.dart | ✅ | 260/260 |
| Navigation | deep link colorsense://history | ⚠️ | `registry_test` ตรวจการแปลงลิงก์และเปิดหน้า ยังไม่ได้เปิดลิงก์จากภายนอกแอปบนมือถือจริง |
| Module Integration | เพิ่ม module ทดสอบ 1 ตัว | ✅ | `registry_test`, `orb_test` |
| Regression | รัน test ทั้งหมด | ✅ | 417/417 |
| ข้อความเตือน | คัดกรอง / อาหาร / จราจร | ✅ | `screening_test`, `capture_test` (อาหารทุกชนิดทุกระดับ, แบนเนอร์จราจร) |

## 4. รายการที่ยังไม่ผ่านหรือยังไม่ได้ทดสอบ

1. **ยังไม่ได้ติดตั้ง APK บนมือถือจริง** ทุกอย่างที่เกี่ยวกับกล้อง ไฟฉาย ไมโครโฟน เสียงอ่าน สิทธิ์ของระบบ และ EXIF จากภาพถ่ายจริง ยังไม่ได้ทดสอบ
2. **Integration test บนเครื่องจริง** เขียนแล้วแต่ยังไม่ได้รัน
3. **iOS** ยังไม่ได้ build หรือทดสอบเลย (ต้องใช้ Mac)
4. **ความแม่นยำ AI** (20 สี, ไฟจราจรจริง) และ **ประสิทธิภาพ** ยังไม่มีตัวเลข
5. **ColorSym** ไม่มีสัญลักษณ์แยกสีอ่อน/เข้ม สีเข้ม-อ่อนของตระกูลเดียวกันใช้สัญลักษณ์เดียวกัน ชื่อสีที่แสดงคู่กันบอกระดับ
6. **Online AI** ตัว server (`server/`) ยังไม่ได้ typecheck, รัน test หรือ deploy (ไม่มี Node.js บนเครื่องนี้) ส่วนแอปทดสอบกับ client ปลอมเท่านั้น
7. **แบบคัดกรองสายตา** แผ่นภาพสร้างจากโค้ด ไม่ได้ผ่านการรับรองทางคลินิก
8. **APK เซ็นด้วย debug key** ใช้ติดตั้งทดสอบได้ แต่ส่งขึ้น Play Store ไม่ได้ ต้องสร้าง keystore ของตัวเองก่อน

## 4.1 ฟอนต์ (เพิ่ม 18 ธ.ค. 2026)

แอปใช้ Noto Sans (ละติน) + Noto Sans Thai (ไทย) ฝังใน `assets/fonts/` ไม่ดาวน์โหลดตอนรัน ใบอนุญาต SIL OFL 1.1 อยู่ในโฟลเดอร์เดียวกัน และลงทะเบียนในหน้า License ของระบบ ตัวหนาใช้ไฟล์ Bold (น้ำหนัก 600 และ 800 ที่โค้ดเรียกจะแสดงเป็นตัวหนาเดียวกัน) test ไม่ overflow 60 กรณีรันด้วยฟอนต์จริงนี้ และ `test/font_test.dart` ตรวจว่าธีมใช้ฟอนต์ถูกต้องและบรรทัดไทยมีพื้นที่สระ/วรรณยุกต์ ยังไม่ได้ดูหน้าจอจริงบนมือถือ

## 5. การตั้งค่า build ที่เปลี่ยนใน Phase 17

- ชื่อแอป "ColorSense AI" (Android `android:label`, iOS `CFBundleDisplayName`)
- ไอคอนใหม่ (วงล้อ 6 สีมีเส้นขาวคั่น + เลนส์ตรงกลาง) สร้างด้วย `dart run tools/make_assets.dart`
- เพิ่มสิทธิ์ `INTERNET` ใน AndroidManifest สำหรับโหมด AI ออนไลน์ (release build ไม่มีสิทธิ์นี้โดยอัตโนมัติ)
- `compileSdk = 37` เพราะ `permission_handler_android` รุ่นปัจจุบันต้องการ (targetSdk ยังตาม Flutter)
- `kotlin.incremental=false` เพราะโปรเจกต์อยู่ไดรฟ์ D: แต่ pub cache อยู่ไดรฟ์ C: ทำให้ Kotlin cache พัง
- ติดตั้ง Android NDK 28.2.13676358 ที่ Gradle ต้องใช้
