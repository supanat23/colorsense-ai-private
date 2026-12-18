# ColorSense AI: โครงสร้างแอปและขั้นตอนสร้างด้วย Claude Code

เอกสารวางแผนสำหรับสร้างแอปจริงจาก Master Prompt (ไม่ใช่รายงานโครงงาน) ใช้คู่กับไฟล์ในโฟลเดอร์ `tools/` ซึ่งมีสคริปต์ตรวจ Contrast และไฟล์ชุดสี `theme_tokens.json`

---

## 0. วิธีใช้เอกสารนี้

1. ติดตั้งเครื่องมือก่อน (ดู Phase 0) แล้วสร้างโฟลเดอร์โปรเจกต์ใหม่ เปิด Claude Code ในโฟลเดอร์นั้น
2. คัดลอกไฟล์นี้ไปไว้ที่ `docs/PLAN.md` และคัดลอกโฟลเดอร์ `tools/` ไปไว้ที่ `tools/` ในโปรเจกต์ เพื่อให้ Claude Code อ่านได้ทุกครั้ง
3. ทำทีละ Phase ตามลำดับ คัดลอก prompt ในกรอบของ Phase นั้นไปวางใน Claude Code
4. เมื่อ Claude Code ทำเสร็จ ให้ตรวจ "เกณฑ์ตรวจว่าเสร็จ" ด้วยตัวเองบนมือถือจริง ถ้าผ่านค่อยสั่ง commit แล้วไป Phase ถัดไป ถ้าไม่ผ่าน ให้บอก Claude Code ว่าข้อไหนไม่ผ่านและเห็นอะไรบนจอ
5. เริ่ม session ใหม่ (`/clear`) เมื่อขึ้น Phase ใหม่ เพื่อไม่ให้บริบทยาวเกินไป ไฟล์ `CLAUDE.md` และ `docs/PLAN.md` จะช่วยให้ Claude Code จำกฎของโปรเจกต์ได้เอง

### แผนเวลาถึงวันสมัคร (25 ธ.ค. 2569)

เวลามีประมาณ 9 วัน จึงแบ่งเป็น "รุ่นแรก" ที่ต้องมี กับ "ทำภายหลัง"

| วัน | Phase | ผลที่ได้ |
|---|---|---|
| 16–17 ธ.ค. | 0, 1, 2 | โปรเจกต์รันบนมือถือได้, ระบบธีม 10 ชุด, เมนูหลัก |
| 18 ธ.ค. | 3, 4 | เลือกภาษา/Vision Profile, เปิดกล้องและเลือกภาพ |
| 19 ธ.ค. | 5, 6 | วิเคราะห์สีออฟไลน์ แสดงชื่อสี HEX RGB และ ColorSym |
| 20 ธ.ค. | 7, 8 | อ่านชื่อสีด้วยเสียง, ฐานข้อมูลและหน้าประวัติ |
| 21 ธ.ค. | 9, 10, 11 | คัดกรองสายตา, หน้าตั้งค่า, CS Orb |
| 22 ธ.ค. | 12, 13 | จับคู่สีเสื้อผ้า, ผู้ช่วยสัญญาณไฟจราจร (ออฟไลน์) |
| 23 ธ.ค. | 14, 15 | วิเคราะห์อาหาร (ออฟไลน์เบื้องต้น), ตัวชี้วัดการใช้งาน |
| 24 ธ.ค. | 16, 17 | Online AI (ถ้ามี API key), ทดสอบรวมและ build APK |
| 25 ธ.ค. | สำรอง | แก้บั๊ก, ถ่ายวิดีโอสาธิต |

ถ้าเวลาไม่พอ ชุดขั้นต่ำที่สาธิตได้คือ Phase 0–8, 11 และ 17 (แอปวิเคราะห์สีจากกล้อง พร้อม ColorSym เสียงพูด ธีม 10 ชุด ประวัติ และ CS Orb)

### สิ่งที่ "ทำภายหลัง" (ไม่อยู่ในรุ่นแรก)

- ระบบบัญชีผู้ใช้และ Cloud Sync (รุ่นแรกทำงานในเครื่องโดยไม่ต้องสมัคร)
- โมเดล AI ตรวจจับวัตถุแบบออฟไลน์ (เช่นหาไฟจราจรในภาพอัตโนมัติ) รุ่นแรกให้ผู้ใช้เล็งเป้ากลางจอเอง
- การวิเคราะห์เนื้อหมูแบบออฟไลน์ด้วยโมเดล (รุ่นแรกเป็นคำแนะนำการสังเกต + Online AI ถ้ามี)
- Online AI ทั้งหมด ถ้ายังไม่มี API key หรือ server (แอปต้องใช้งานได้ครบแบบออฟไลน์ก่อน)
- หน้าจออนาคต: Color Learning Center, Color Training, Object Recognition, Personalized Recommendations
- การ build และทดสอบบน iOS ถ้าไม่มีเครื่อง Mac (โค้ด Flutter ชุดเดียวกันรองรับ iOS อยู่แล้ว แต่การ build iOS ต้องใช้ macOS และ Xcode)

---

## 1. เทคโนโลยีที่เลือก

### 1.1 เปรียบเทียบ

| ตัวเลือก | ข้อดี | ข้อจำกัด | เหมาะกับโครงงานนี้ไหม |
|---|---|---|---|
| **Flutter (Dart)** | โค้ดชุดเดียวได้ทั้ง Android และ iOS, ควบคุมสีทุกพิกเซลด้วยระบบธีมของตัวเอง, มีแพ็กเกจกล้อง เสียง SQLite ML ครบ, Hot reload เร็ว, Claude Code เขียนได้ดี | ไฟล์แอปใหญ่กว่าแบบ native เล็กน้อย, ต้องเรียนภาษา Dart | **เลือก** |
| React Native (TypeScript) | ใช้ภาษาเว็บ, ชุมชนใหญ่ | การจัดการกล้องและอ่านพิกเซลต้องพึ่งไลบรารี native หลายตัว, ระบบธีมต้องทำเองมากกว่า | ได้ แต่ซับซ้อนกว่า |
| Kotlin (Android native) | เร็วที่สุดบน Android, เข้าถึงฮาร์ดแวร์ตรง | ได้แค่ Android ต้องเขียน iOS ใหม่ทั้งหมด | ไม่ตรงข้อกำหนด 2 แพลตฟอร์ม |
| Swift (iOS native) | เร็วที่สุดบน iOS | ได้แค่ iOS และต้องใช้ Mac | ไม่ตรงข้อกำหนด 2 แพลตฟอร์ม |

**เหตุผลที่เลือก Flutter:** ข้อกำหนดบังคับ Android + iOS ด้วยเวลาจำกัด โค้ดชุดเดียวจึงคุ้มที่สุด และ Flutter วาดทุกอย่างเอง ทำให้ระบบสี 10 ธีมแสดงผลเหมือนกันทุกเครื่อง

### 1.2 แพ็กเกจที่ใช้ (ให้ Claude Code ใช้เวอร์ชันเสถียรล่าสุด)

| หน้าที่ | แพ็กเกจ / เทคโนโลยี | หมายเหตุ |
|---|---|---|
| ภาษาและเฟรมเวิร์ก | Dart + Flutter (stable) | |
| UI Components | Material 3 + `ThemeExtension` ของเราเอง | ห้าม hardcode สีใน widget |
| State management | `flutter_riverpod` | แยก logic ออกจาก UI |
| Navigation | `go_router` + Feature Registry ของเราเอง | รองรับ deep link และเพิ่มหน้าจอใหม่ |
| หลายภาษา | `flutter_localizations` + ไฟล์ ARB (th, en) | |
| Local Database | SQLite ผ่าน `drift` | มีระบบ migration ในตัว |
| Key-Value | `shared_preferences` | ภาษา ธีม ขนาดตัวอักษร เสียง |
| Secure Storage | `flutter_secure_storage` | token สำหรับ Online AI |
| ไฟล์ในเครื่อง | `path_provider` | เก็บภาพที่ผู้ใช้เลือกบันทึก |
| กล้อง / แกลเลอรี | `camera`, `image_picker`, `permission_handler` | |
| ประมวลผลภาพ | `image` (อ่านพิกเซล), โค้ดแปลงสี sRGB → Lab, CIEDE2000 ที่เขียนเอง | ไม่แก้ไขพิกเซลภาพต้นฉบับ |
| Text-to-Speech | `flutter_tts` | th-TH / en-US ขึ้นกับเสียงที่มีในเครื่อง |
| Speech Recognition | `speech_to_text` | ภาษาไทยขึ้นกับเครื่อง บางเครื่องต้องออนไลน์ |
| Offline AI (ทำภายหลัง) | `tflite_flutter` หรือ `google_mlkit_*` | รุ่นแรกใช้ Image Processing แบบกฎ |
| Online AI | Backend proxy เล็ก ๆ (เช่น Cloudflare Workers หรือ Firebase Cloud Functions) เรียก Vision LLM API | API key อยู่ที่ server ไม่ใส่ในแอป |
| Cloud Database (ทำภายหลัง) | Firebase Firestore หรือ Supabase | สำหรับ Sync ในอนาคต |
| ตรวจ Contrast | `tools/contrast_check.py` + unit test ฝั่ง Dart | ทดสอบอัตโนมัติทุกครั้ง |

---

## 2. สถาปัตยกรรม 10 Layer

| # | Layer | หน้าที่ | อยู่ในโฟลเดอร์ |
|---|---|---|---|
| 1 | Mobile Presentation | หน้าจอและ widget ทั้งหมด | `lib/features/*/presentation`, `lib/core/widgets` |
| 2 | Application Logic | Use case, state (Riverpod providers) | `lib/features/*/application` |
| 3 | AI Processing | รับภาพ → ตัดส่วน → วิเคราะห์ → ผลพร้อม confidence, เลือก online/offline | `lib/core/ai/` |
| 4 | Local Storage | SQLite (drift), Key-Value, Secure, ไฟล์ | `lib/core/storage/` |
| 5 | Backend & API | HTTP client ไป AI server, ตรวจการเชื่อมต่อ | `lib/core/api/` |
| 6 | Online AI Services | ผู้ให้บริการ AI ฝั่ง server (อยู่นอกแอป) | `server/` (ทำภายหลังได้) |
| 7 | Offline AI Engine | วิเคราะห์สีในเครื่อง: เฉลี่ยพิกเซล, Lab, จับคู่สีอ้างอิง, กฎ hue | `lib/core/ai/offline/` |
| 8 | Device Hardware | กล้อง ไมโครโฟน ลำโพง สิทธิ์การใช้งาน | `lib/core/device/` |
| 9 | Adaptive Theme & Accessibility | 10 ธีม, ขนาดตัวอักษร, ColorSym, TTS | `lib/core/theme/`, `lib/core/accessibility/` |
| 10 | Modular Navigation & Feature Management | Feature Registry, router, คำสั่ง CS Orb | `lib/core/navigation/`, `lib/core/orb/` |

### 2.1 Architecture Diagram

```mermaid
flowchart TB
  subgraph Device["Device Hardware Integration"]
    CAM[กล้อง]:::hw
    MIC[ไมโครโฟน]:::hw
    SPK[ลำโพง]:::hw
  end
  subgraph App["ColorSense AI (Flutter)"]
    UI["Mobile Presentation<br/>10 หน้าจอ + Feature ใหม่"]
    NAV["Modular Navigation & Feature Registry"]
    ORB["CS Orb + Voice Command Router"]
    THEME["Adaptive Theme & Accessibility Engine<br/>5 Vision Profile x Light/Dark, ColorSym, TTS, Font scale"]
    LOGIC["Application Logic (Riverpod)"]
    AIP["AI Processing Layer<br/>เลือกโหมด + จัดการผิดพลาด"]
    OFF["Offline AI Engine<br/>Lab / CIEDE2000 / กฎ hue"]
    API["Backend & API Client"]
    STORE["Local Storage Layer"]
    DB[(SQLite / drift)]
    KV[(Key-Value)]
    SEC[(Secure Storage)]
    FILES[(Local Files)]
  end
  subgraph Cloud["Backend & Cloud (ทำภายหลังได้)"]
    PROXY["AI Proxy Server"]
    LLM["Online AI Service"]
    SYNC[(Cloud DB สำหรับ Sync ในอนาคต)]
  end
  CAM --> LOGIC
  MIC --> ORB
  ORB --> NAV
  NAV --> UI
  THEME --> UI
  UI --> LOGIC
  LOGIC --> AIP
  AIP --> OFF
  AIP -->|มีเน็ต + ผู้ใช้อนุญาต| API
  API --> PROXY --> LLM
  LOGIC --> STORE
  STORE --> DB & KV & SEC & FILES
  LOGIC -->|ข้อความ| SPK
  STORE -.-> SYNC
  classDef hw fill:#E9ECEF,stroke:#737A83,color:#1B1E22
```

### 2.2 หลักที่ทำให้เพิ่มหน้าจอได้ไม่จำกัด: Feature Module Contract

ทุกฟีเจอร์ (หน้าจอ) ลงทะเบียนตัวเองใน `FeatureRegistry` ด้วยข้อมูลชุดเดียวกัน เมนู Dashboard, router, และ CS Orb อ่านจาก registry นี้ ไม่ต้องแก้ไฟล์กลางเมื่อเพิ่มหน้าจอใหม่

```dart
abstract class FeatureModule {
  String get id;                       // 'smart_analysis'
  String get titleKey;                 // คีย์ข้อความใน ARB
  IconData get icon;
  FeatureGroup get group;              // analyze / daily_life / history / settings / learning
  List<GoRoute> get routes;            // เส้นทางของฟีเจอร์ เช่น /analyze
  List<OrbCommand> get orbCommands;    // คำพูดที่เรียกฟีเจอร์นี้ (th/en)
  OfflineSupport get offlineSupport;   // full / partial / none + ข้อความแจ้งข้อจำกัด
  bool get showOnDashboard;            // false = อยู่ในเมนูพับเก็บ
}
```

เพิ่มหน้าจอใหม่ = สร้างโฟลเดอร์ `lib/features/<ชื่อ>/` + คลาสที่ implement `FeatureModule` + บรรทัดเดียวใน `feature_list.dart` + test case ของหน้าจอนั้น

### 2.3 โครงสร้างโฟลเดอร์

```
colorsense_ai/
├─ CLAUDE.md                     # กฎของโปรเจกต์ให้ Claude Code อ่าน
├─ docs/PLAN.md                  # เอกสารนี้
├─ tools/contrast_check.py       # สคริปต์ตรวจ Contrast
├─ tools/theme_tokens.json       # ชุดสี 10 ธีม (แหล่งความจริงเดียว)
├─ assets/
│  ├─ tokens/theme_tokens.json   # สำเนาที่แอปโหลด
│  ├─ data/color_references.json # ชื่อสีไทย/อังกฤษ + HEX + ColorSym
│  └─ coloradd/                  # สัญลักษณ์ ColorSym (จากคู่มือทางการ)
├─ lib/
│  ├─ main.dart, app.dart
│  ├─ l10n/ (app_th.arb, app_en.arb)
│  ├─ core/
│  │  ├─ theme/          # VisionProfile, AppThemeMode, ColorTokens, contrast.dart
│  │  ├─ accessibility/  # ColorSymSymbol widget, tts_service, font scale
│  │  ├─ navigation/     # FeatureModule, FeatureRegistry, app_router
│  │  ├─ orb/            # CsOrb widget, OrbState, VoiceCommandRouter
│  │  ├─ ai/             # AnalysisPipeline, AiModeSelector
│  │  │  ├─ offline/     # color_math.dart (Lab, CIEDE2000), color_classifier.dart
│  │  │  └─ online/      # online_ai_client.dart
│  │  ├─ device/         # camera_service, permission_service
│  │  ├─ storage/        # drift database, tables/, migrations/, settings_store, secure_store
│  │  ├─ metrics/        # usage & performance logging (ไม่ระบุตัวตน ปิดได้)
│  │  └─ widgets/        # AppButton, AppCard, ColorResultCard, CollapsibleMenu, Disclaimer
│  └─ features/
│     ├─ welcome/  screening/  vision_profile/  dashboard/
│     ├─ smart_analysis/  food/  fashion/  traffic/
│     └─ history/  settings/
├─ test/                         # unit + widget tests
└─ integration_test/
```

---

## 3. การจัดเก็บข้อมูล (Local-First)

| ที่เก็บ | เก็บอะไร | หมายเหตุ |
|---|---|---|
| SQLite (drift) | ประวัติวิเคราะห์สี อาหาร เสื้อผ้า จราจร, ผลคัดกรอง, ชุดสีอ้างอิง, log | มี schemaVersion + migration |
| Key-Value | ภาษา, Light/Dark, Vision Profile, Accent theme, ขนาดตัวอักษร, เสียง, โหมด Online/Offline, เปิด/ปิดตัวชี้วัด | |
| Secure Storage | token ของ AI proxy, ข้อมูลลับ | ไม่เก็บใน Key-Value |
| Local Files | ภาพที่ผู้ใช้กดบันทึกเท่านั้น, ไฟล์โมเดล (ภายหลัง) | ลบได้จากหน้าตั้งค่า |
| Cloud (ทำภายหลัง) | Online AI, สำรองข้อมูล | ส่งภาพเมื่อผู้ใช้อนุญาตเท่านั้น |

**นโยบายข้อมูลรุ่นแรก:** ไม่ต้องสมัครบัญชี, ภาพไม่ถูกบันทึกถ้าผู้ใช้ไม่กดบันทึก, ลบประวัติรายการเดียวหรือทั้งหมดได้, ปุ่ม "ลบข้อมูลทั้งหมด" ในหน้าตั้งค่า, ไม่ส่งภาพออกนอกเครื่องจนกว่าผู้ใช้จะเปิด Online AI และยืนยัน

**การแยกธีมออกจากผลวิเคราะห์:** ตาราง `vision_profile_themes` และ `theme_color_tokens` เก็บสีของ UI เท่านั้น ส่วน `color_analysis` เก็บค่าสีจริงที่วัดจากภาพ (RGB/HEX/Lab) ที่ไม่ผ่านการแปลงใด ๆ เปลี่ยนธีมแล้วค่าสีในผลวิเคราะห์ต้องเท่าเดิม

### 3.1 ER Diagram

ตาราง 15 ตารางตาม Master Prompt + `usage_events` (เพิ่มเพื่อเก็บตัวชี้วัดโครงงาน)

```mermaid
erDiagram
  users ||--|| user_profiles : has
  users ||--o{ vision_screening_results : takes
  users ||--|| app_settings : owns
  vision_profile_themes ||--o{ theme_color_tokens : defines
  theme_color_tokens ||--o{ color_contrast_validation : checked_in
  users ||--o{ analysis_history : creates
  analysis_history ||--o| color_analysis : detail
  analysis_history ||--o| food_analysis : detail
  analysis_history ||--o| fashion_analysis : detail
  analysis_history ||--o| traffic_analysis : detail
  color_references ||--o{ color_analysis : matched_to
  users ||--o{ voice_commands : speaks
  analysis_history ||--o{ ai_processing_logs : logs
  users ||--o{ usage_events : generates

  users {
    TEXT id PK "UUID ในเครื่อง"
    INTEGER created_at
  }
  user_profiles {
    TEXT user_id PK,FK
    TEXT vision_profile
    TEXT display_name "ไม่บังคับ"
    INTEGER updated_at
  }
  vision_screening_results {
    INTEGER id PK
    TEXT user_id FK
    INTEGER total_plates
    INTEGER correct
    TEXT suggested_profile
    TEXT answers_json
    INTEGER created_at
  }
  app_settings {
    TEXT user_id PK,FK
    TEXT language
    TEXT theme_mode
    TEXT vision_profile
    TEXT accent
    REAL font_scale
    REAL speech_rate
    TEXT ai_mode
    INTEGER metrics_enabled
  }
  vision_profile_themes {
    TEXT id PK "เช่น protanopia_dark"
    TEXT profile
    TEXT mode
    INTEGER version
  }
  theme_color_tokens {
    INTEGER id PK
    TEXT theme_id FK
    TEXT token
    TEXT hex
    INTEGER r
    INTEGER g
    INTEGER b
  }
  color_contrast_validation {
    INTEGER id PK
    TEXT theme_id FK
    TEXT fg_token
    TEXT bg_token
    REAL ratio
    REAL required
    INTEGER passed
    INTEGER checked_at
  }
  color_references {
    INTEGER id PK
    TEXT name_th
    TEXT name_en
    TEXT hex
    REAL l
    REAL a
    REAL b
    TEXT colorsym_code
    TEXT family
  }
  analysis_history {
    INTEGER id PK
    TEXT user_id FK
    TEXT feature
    TEXT image_path "null ถ้าไม่บันทึกภาพ"
    TEXT summary_th
    TEXT summary_en
    INTEGER created_at
  }
  color_analysis {
    INTEGER history_id PK,FK
    INTEGER r
    INTEGER g
    INTEGER b
    TEXT hex
    REAL lab_l
    REAL lab_a
    REAL lab_b
    INTEGER reference_id FK
    REAL delta_e
    REAL confidence
    TEXT source
  }
  food_analysis {
    INTEGER history_id PK,FK
    TEXT food_type
    TEXT stage
    REAL confidence
    TEXT explanation
    TEXT source
  }
  fashion_analysis {
    INTEGER history_id PK,FK
    TEXT main_hex
    TEXT main_name
    TEXT suggestions_json
    TEXT harmony_rule
  }
  traffic_analysis {
    INTEGER history_id PK,FK
    TEXT signal "red/yellow/green/unknown"
    REAL confidence
    TEXT source
  }
  voice_commands {
    INTEGER id PK
    TEXT user_id FK
    TEXT transcript
    TEXT matched_command
    TEXT language
    INTEGER success
    INTEGER created_at
  }
  ai_processing_logs {
    INTEGER id PK
    INTEGER history_id FK
    TEXT feature
    TEXT mode "online/offline"
    INTEGER duration_ms
    INTEGER success
    TEXT error_code
    INTEGER created_at
  }
  usage_events {
    INTEGER id PK
    TEXT event
    TEXT feature
    INTEGER value
    INTEGER created_at
  }
```

**ตัวอย่าง JSON ผลวิเคราะห์สี**

```json
{
  "feature": "smart_analysis",
  "color": { "hex": "#C8102E", "rgb": [200, 16, 46], "lab": [43.1, 66.4, 37.9] },
  "match": { "name_th": "แดง", "name_en": "Red", "colorsym_code": "red", "delta_e": 4.2 },
  "confidence": 0.86,
  "source": "offline",
  "duration_ms": 38
}
```

**การขยาย Schema:** ฟีเจอร์ใหม่ที่มีผลวิเคราะห์ ให้สร้างตารางรายละเอียดของตัวเองที่อ้าง `analysis_history.id` (แบบเดียวกับ food/fashion/traffic) โดยไม่แก้ตารางเดิม แล้วเพิ่ม `schemaVersion` และเขียน migration step ใน `migrations/` พร้อม test ที่สร้างฐานข้อมูลเวอร์ชันเก่าแล้ว migrate

---

## 4. ระบบสี 10 ธีมและผลตรวจ Contrast จริง

ค่าทั้งหมดในส่วนนี้คำนวณด้วย `tools/contrast_check.py` (สูตร relative luminance และ contrast ratio ของ WCAG 2.x) ไม่ได้ประมาณด้วยตา รันซ้ำได้ด้วยคำสั่ง `python3 tools/contrast_check.py` สคริปต์จะจบด้วย exit code 1 ถ้ามีคู่สีใดไม่ผ่าน

**แนวคิดการออกแบบ**

- พื้นหลังไม่ใช้ขาวล้วนหรือดำล้วน (Light `#F6F6F3`, Dark `#121417`) และข้อความ Dark ใช้ `#E6E8EB` แทนขาวล้วน เพื่อลดแสงจ้า
- Protanopia / Deuteranopia: ใช้แกนสี **น้ำเงิน–ส้ม/น้ำตาล** แทนแดง–เขียว (Success = น้ำเงิน)
- Tritanopia: ใช้แกนสี **ชมพูแดง–เขียวน้ำทะเล** แทนน้ำเงิน–เหลือง
- Monochromacy: เทาล้วน แยกด้วยความสว่าง รูปทรง และไอคอน
- ทุกสถานะ (Success/Warning/Error) ต้องมี **ไอคอนต่างรูปทรง + ข้อความ** เสมอ ไม่ใช้สีอย่างเดียว

### 4.1 คู่สีที่ตรวจ (26 คู่ต่อธีม รวม 260 คู่)

- ข้อความ 4.5:1 : textPrimary และ textSecondary บน background / surface / surfaceVariant, primary และ secondary บน background / surface, buttonText บน button, success / warning / error บน background / surface
- องค์ประกอบ UI 3:1 : button กับ background / surface, accent (CS Orb) กับ background / surface, border กับ background / surface, focus กับ background / surface
- Disabled 3:1 บน surface (WCAG ยกเว้นสถานะ disabled แต่เราตั้งเป้าเองเพื่อให้ยังอ่านออก)

### 4.2 สรุปผล

| ธีม | คู่สีที่ตรวจ | ผ่าน | ไม่ผ่าน | Contrast ต่ำสุดที่พบ (คู่สี) |
|---|---|---|---|---|
| normal_light | 26 | 26 | 0 | 3.22:1 (disabled/surface, เกณฑ์ 3.0:1) |
| normal_dark | 26 | 26 | 0 | 3.40:1 (disabled/surface, เกณฑ์ 3.0:1) |
| protanopia_light | 26 | 26 | 0 | 3.22:1 (disabled/surface, เกณฑ์ 3.0:1) |
| protanopia_dark | 26 | 26 | 0 | 3.40:1 (disabled/surface, เกณฑ์ 3.0:1) |
| deuteranopia_light | 26 | 26 | 0 | 3.22:1 (disabled/surface, เกณฑ์ 3.0:1) |
| deuteranopia_dark | 26 | 26 | 0 | 3.40:1 (disabled/surface, เกณฑ์ 3.0:1) |
| tritanopia_light | 26 | 26 | 0 | 3.22:1 (disabled/surface, เกณฑ์ 3.0:1) |
| tritanopia_dark | 26 | 26 | 0 | 3.40:1 (disabled/surface, เกณฑ์ 3.0:1) |
| monochromacy_light | 26 | 26 | 0 | 3.36:1 (disabled/surface, เกณฑ์ 3.0:1) |
| monochromacy_dark | 26 | 26 | 0 | 3.34:1 (disabled/surface, เกณฑ์ 3.0:1) |

**ผล: 260 จาก 260 คู่สีผ่านเกณฑ์** คอลัมน์ขวาสุดคือคู่สีที่เฉียดเกณฑ์ที่สุดของแต่ละธีม (เทียบเป็นสัดส่วนกับเกณฑ์)

### 4.3 Color Token ทั้ง 10 ธีม (HEX และ RGB)

**Normal**

| Token | Light HEX | Light RGB | Dark HEX | Dark RGB |
|---|---|---|---|---|
| primary | `#1F5FA8` | (31, 95, 168) | `#8AB8F0` | (138, 184, 240) |
| secondary | `#00695C` | (0, 105, 92) | `#5FC7B6` | (95, 199, 182) |
| accent | `#7B3FA0` | (123, 63, 160) | `#CFA6EC` | (207, 166, 236) |
| background | `#F6F6F3` | (246, 246, 243) | `#121417` | (18, 20, 23) |
| surface | `#FFFFFF` | (255, 255, 255) | `#1B1E22` | (27, 30, 34) |
| surfaceVariant | `#E9ECEF` | (233, 236, 239) | `#272B30` | (39, 43, 48) |
| textPrimary | `#1B1E22` | (27, 30, 34) | `#E6E8EB` | (230, 232, 235) |
| textSecondary | `#474D55` | (71, 77, 85) | `#B3B9C0` | (179, 185, 192) |
| button | `#1F5FA8` | (31, 95, 168) | `#8AB8F0` | (138, 184, 240) |
| buttonText | `#FFFFFF` | (255, 255, 255) | `#0D1B2A` | (13, 27, 42) |
| border | `#737A83` | (115, 122, 131) | `#7F8790` | (127, 135, 144) |
| focus | `#A04A00` | (160, 74, 0) | `#FFB870` | (255, 184, 112) |
| success | `#1B6E30` | (27, 110, 48) | `#7FD49A` | (127, 212, 154) |
| warning | `#7F5200` | (127, 82, 0) | `#F2C14E` | (242, 193, 78) |
| error | `#B3261E` | (179, 38, 30) | `#FF8A80` | (255, 138, 128) |
| disabled | `#8A9097` | (138, 144, 151) | `#6B7179` | (107, 113, 121) |

**Protanopia**

| Token | Light HEX | Light RGB | Dark HEX | Dark RGB |
|---|---|---|---|---|
| primary | `#0B5CAD` | (11, 92, 173) | `#7DB7F5` | (125, 183, 245) |
| secondary | `#5A4A00` | (90, 74, 0) | `#E8CF6A` | (232, 207, 106) |
| accent | `#8F4F00` | (143, 79, 0) | `#FFB45E` | (255, 180, 94) |
| background | `#F6F6F3` | (246, 246, 243) | `#121417` | (18, 20, 23) |
| surface | `#FFFFFF` | (255, 255, 255) | `#1B1E22` | (27, 30, 34) |
| surfaceVariant | `#E9ECEF` | (233, 236, 239) | `#272B30` | (39, 43, 48) |
| textPrimary | `#1B1E22` | (27, 30, 34) | `#E6E8EB` | (230, 232, 235) |
| textSecondary | `#474D55` | (71, 77, 85) | `#B3B9C0` | (179, 185, 192) |
| button | `#0B5CAD` | (11, 92, 173) | `#7DB7F5` | (125, 183, 245) |
| buttonText | `#FFFFFF` | (255, 255, 255) | `#0D1B2A` | (13, 27, 42) |
| border | `#737A83` | (115, 122, 131) | `#7F8790` | (127, 135, 144) |
| focus | `#8F4F00` | (143, 79, 0) | `#FFB45E` | (255, 180, 94) |
| success | `#0B5CAD` | (11, 92, 173) | `#7DB7F5` | (125, 183, 245) |
| warning | `#6E5A00` | (110, 90, 0) | `#E8CF6A` | (232, 207, 106) |
| error | `#7A1F1F` | (122, 31, 31) | `#FF7A85` | (255, 122, 133) |
| disabled | `#8A9097` | (138, 144, 151) | `#6B7179` | (107, 113, 121) |

**Deuteranopia**

| Token | Light HEX | Light RGB | Dark HEX | Dark RGB |
|---|---|---|---|---|
| primary | `#1A56A6` | (26, 86, 166) | `#86BCF7` | (134, 188, 247) |
| secondary | `#5A4A00` | (90, 74, 0) | `#E8CF6A` | (232, 207, 106) |
| accent | `#9C4A00` | (156, 74, 0) | `#FFAA5C` | (255, 170, 92) |
| background | `#F6F6F3` | (246, 246, 243) | `#121417` | (18, 20, 23) |
| surface | `#FFFFFF` | (255, 255, 255) | `#1B1E22` | (27, 30, 34) |
| surfaceVariant | `#E9ECEF` | (233, 236, 239) | `#272B30` | (39, 43, 48) |
| textPrimary | `#1B1E22` | (27, 30, 34) | `#E6E8EB` | (230, 232, 235) |
| textSecondary | `#474D55` | (71, 77, 85) | `#B3B9C0` | (179, 185, 192) |
| button | `#1A56A6` | (26, 86, 166) | `#86BCF7` | (134, 188, 247) |
| buttonText | `#FFFFFF` | (255, 255, 255) | `#0D1B2A` | (13, 27, 42) |
| border | `#737A83` | (115, 122, 131) | `#7F8790` | (127, 135, 144) |
| focus | `#9C4A00` | (156, 74, 0) | `#FFAA5C` | (255, 170, 92) |
| success | `#1A56A6` | (26, 86, 166) | `#86BCF7` | (134, 188, 247) |
| warning | `#6E5A00` | (110, 90, 0) | `#E8CF6A` | (232, 207, 106) |
| error | `#7A1F1F` | (122, 31, 31) | `#FF7A85` | (255, 122, 133) |
| disabled | `#8A9097` | (138, 144, 151) | `#6B7179` | (107, 113, 121) |

**Tritanopia**

| Token | Light HEX | Light RGB | Dark HEX | Dark RGB |
|---|---|---|---|---|
| primary | `#A3214F` | (163, 33, 79) | `#FF8FB3` | (255, 143, 179) |
| secondary | `#00666B` | (0, 102, 107) | `#5CD0D6` | (92, 208, 214) |
| accent | `#B0174F` | (176, 23, 79) | `#FF8FB3` | (255, 143, 179) |
| background | `#F6F6F3` | (246, 246, 243) | `#121417` | (18, 20, 23) |
| surface | `#FFFFFF` | (255, 255, 255) | `#1B1E22` | (27, 30, 34) |
| surfaceVariant | `#E9ECEF` | (233, 236, 239) | `#272B30` | (39, 43, 48) |
| textPrimary | `#1B1E22` | (27, 30, 34) | `#E6E8EB` | (230, 232, 235) |
| textSecondary | `#474D55` | (71, 77, 85) | `#B3B9C0` | (179, 185, 192) |
| button | `#A3214F` | (163, 33, 79) | `#FF8FB3` | (255, 143, 179) |
| buttonText | `#FFFFFF` | (255, 255, 255) | `#2A0A16` | (42, 10, 22) |
| border | `#737A83` | (115, 122, 131) | `#7F8790` | (127, 135, 144) |
| focus | `#00666B` | (0, 102, 107) | `#5CD0D6` | (92, 208, 214) |
| success | `#00666B` | (0, 102, 107) | `#5CD0D6` | (92, 208, 214) |
| warning | `#5C5C5C` | (92, 92, 92) | `#D9D9D9` | (217, 217, 217) |
| error | `#B0174F` | (176, 23, 79) | `#FF8FB3` | (255, 143, 179) |
| disabled | `#8A9097` | (138, 144, 151) | `#6B7179` | (107, 113, 121) |

**Monochromacy**

| Token | Light HEX | Light RGB | Dark HEX | Dark RGB |
|---|---|---|---|---|
| primary | `#262626` | (38, 38, 38) | `#E0E0E0` | (224, 224, 224) |
| secondary | `#4D4D4D` | (77, 77, 77) | `#BDBDBD` | (189, 189, 189) |
| accent | `#000000` | (0, 0, 0) | `#FFFFFF` | (255, 255, 255) |
| background | `#F5F5F5` | (245, 245, 245) | `#121212` | (18, 18, 18) |
| surface | `#FFFFFF` | (255, 255, 255) | `#1C1C1C` | (28, 28, 28) |
| surfaceVariant | `#E6E6E6` | (230, 230, 230) | `#2A2A2A` | (42, 42, 42) |
| textPrimary | `#1A1A1A` | (26, 26, 26) | `#E8E8E8` | (232, 232, 232) |
| textSecondary | `#4A4A4A` | (74, 74, 74) | `#B5B5B5` | (181, 181, 181) |
| button | `#262626` | (38, 38, 38) | `#E0E0E0` | (224, 224, 224) |
| buttonText | `#FFFFFF` | (255, 255, 255) | `#121212` | (18, 18, 18) |
| border | `#767676` | (118, 118, 118) | `#808080` | (128, 128, 128) |
| focus | `#000000` | (0, 0, 0) | `#FFFFFF` | (255, 255, 255) |
| success | `#333333` | (51, 51, 51) | `#E0E0E0` | (224, 224, 224) |
| warning | `#4D4D4D` | (77, 77, 77) | `#C2C2C2` | (194, 194, 194) |
| error | `#1A1A1A` | (26, 26, 26) | `#FFFFFF` | (255, 255, 255) |
| disabled | `#8C8C8C` | (140, 140, 140) | `#6E6E6E` | (110, 110, 110) |


### 4.4 ทดสอบด้วยการจำลองภาวะตาบอดสี

จำลองสีสถานะด้วยเมทริกซ์ Machado et al. (2009) ความรุนแรงเต็ม แล้ววัดความต่างสี ΔE (CIE76) ค่ายิ่งมากยิ่งแยกง่าย (ประมาณ 10 ขึ้นไปคือเห็นความต่างชัด)

| ธีม | จำลองเป็น | Success vs Error ΔE | Success vs Warning ΔE | Warning vs Error ΔE |
|---|---|---|---|---|
| normal_light | ไม่จำลอง | 94.6 | 55.5 | 42.6 |
| normal_dark | ไม่จำลอง | 82.0 | 60.6 | 53.6 |
| protanopia_light | protan | 65.2 | 92.2 | 34.2 |
| protanopia_dark | protan | 45.0 | 89.8 | 51.3 |
| deuteranopia_light | deutan | 78.7 | 96.2 | 20.0 |
| deuteranopia_dark | deutan | 61.1 | 89.9 | 31.2 |
| tritanopia_light | tritan | 99.1 | 26.8 | 72.8 |
| tritanopia_dark | tritan | 93.9 | 45.9 | 51.2 |
| monochromacy_light | achroma | 12.0 | 11.5 | 23.5 |
| monochromacy_dark | achroma | 10.8 | 10.7 | 21.6 |

ข้อสังเกตตามจริง: ธีม Monochromacy แยก Success/Warning/Error ด้วยสีได้น้อย (ΔE ประมาณ 11–24) ซึ่งเป็นธรรมชาติของภาพขาวดำ แอปจึง **ต้อง** ใช้ไอคอนต่างรูปทรง (✓ วงกลม, ! สามเหลี่ยม, ✕ สี่เหลี่ยม) และข้อความกำกับทุกครั้ง ส่วน Deuteranopia Light คู่ Warning กับ Error ได้ ΔE 20 ซึ่งแยกได้แต่ไม่ห่างมาก ก็ใช้กฎไอคอนเดียวกัน

### 4.5 ตารางตรวจ Contrast ฉบับเต็ม (260 แถว)

ไฟล์เดียวกันอยู่ที่ `tools/contrast_report.md` และ `tools/contrast_report.csv` (เปิดใน Excel/Google Sheets ได้)

<details><summary>กดเพื่อดูตารางทั้งหมด</summary>

| ธีม | คู่สี (fg / bg) | HEX fg | HEX bg | Contrast | เกณฑ์ | ประเภท | ผล |
|---|---|---|---|---|---|---|---|
| normal_light | textPrimary / background | `#1B1E22` | `#F6F6F3` | 15.45:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | textPrimary / surface | `#1B1E22` | `#FFFFFF` | 16.73:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | textPrimary / surfaceVariant | `#1B1E22` | `#E9ECEF` | 14.11:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | textSecondary / background | `#474D55` | `#F6F6F3` | 7.88:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | textSecondary / surface | `#474D55` | `#FFFFFF` | 8.53:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | textSecondary / surfaceVariant | `#474D55` | `#E9ECEF` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | primary / background | `#1F5FA8` | `#F6F6F3` | 5.95:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| normal_light | primary / surface | `#1F5FA8` | `#FFFFFF` | 6.44:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| normal_light | secondary / background | `#00695C` | `#F6F6F3` | 6.11:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | secondary / surface | `#00695C` | `#FFFFFF` | 6.61:1 | 4.5:1 | ข้อความ | Pass |
| normal_light | buttonText / button | `#FFFFFF` | `#1F5FA8` | 6.44:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| normal_light | button / background | `#1F5FA8` | `#F6F6F3` | 5.95:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| normal_light | button / surface | `#1F5FA8` | `#FFFFFF` | 6.44:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| normal_light | accent / background | `#7B3FA0` | `#F6F6F3` | 6.34:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| normal_light | accent / surface | `#7B3FA0` | `#FFFFFF` | 6.86:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| normal_light | border / background | `#737A83` | `#F6F6F3` | 4.01:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| normal_light | border / surface | `#737A83` | `#FFFFFF` | 4.34:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| normal_light | focus / background | `#A04A00` | `#F6F6F3` | 5.58:1 | 3.0:1 | UI: Focus ring | Pass |
| normal_light | focus / surface | `#A04A00` | `#FFFFFF` | 6.04:1 | 3.0:1 | UI: Focus ring | Pass |
| normal_light | success / background | `#1B6E30` | `#F6F6F3` | 5.84:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | success / surface | `#1B6E30` | `#FFFFFF` | 6.33:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | warning / background | `#7F5200` | `#F6F6F3` | 6.24:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | warning / surface | `#7F5200` | `#FFFFFF` | 6.75:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | error / background | `#B3261E` | `#F6F6F3` | 6.04:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | error / surface | `#B3261E` | `#FFFFFF` | 6.54:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_light | disabled / surface | `#8A9097` | `#FFFFFF` | 3.22:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| normal_dark | textPrimary / background | `#E6E8EB` | `#121417` | 15.03:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | textPrimary / surface | `#E6E8EB` | `#1B1E22` | 13.63:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | textPrimary / surfaceVariant | `#E6E8EB` | `#272B30` | 11.60:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | textSecondary / background | `#B3B9C0` | `#121417` | 9.33:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | textSecondary / surface | `#B3B9C0` | `#1B1E22` | 8.46:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | textSecondary / surfaceVariant | `#B3B9C0` | `#272B30` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | primary / background | `#8AB8F0` | `#121417` | 8.96:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| normal_dark | primary / surface | `#8AB8F0` | `#1B1E22` | 8.12:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| normal_dark | secondary / background | `#5FC7B6` | `#121417` | 9.08:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | secondary / surface | `#5FC7B6` | `#1B1E22` | 8.23:1 | 4.5:1 | ข้อความ | Pass |
| normal_dark | buttonText / button | `#0D1B2A` | `#8AB8F0` | 8.44:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| normal_dark | button / background | `#8AB8F0` | `#121417` | 8.96:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| normal_dark | button / surface | `#8AB8F0` | `#1B1E22` | 8.12:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| normal_dark | accent / background | `#CFA6EC` | `#121417` | 9.07:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| normal_dark | accent / surface | `#CFA6EC` | `#1B1E22` | 8.22:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| normal_dark | border / background | `#7F8790` | `#121417` | 5.07:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| normal_dark | border / surface | `#7F8790` | `#1B1E22` | 4.60:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| normal_dark | focus / background | `#FFB870` | `#121417` | 10.84:1 | 3.0:1 | UI: Focus ring | Pass |
| normal_dark | focus / surface | `#FFB870` | `#1B1E22` | 9.83:1 | 3.0:1 | UI: Focus ring | Pass |
| normal_dark | success / background | `#7FD49A` | `#121417` | 10.36:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | success / surface | `#7FD49A` | `#1B1E22` | 9.39:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | warning / background | `#F2C14E` | `#121417` | 10.99:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | warning / surface | `#F2C14E` | `#1B1E22` | 9.97:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | error / background | `#FF8A80` | `#121417` | 8.08:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | error / surface | `#FF8A80` | `#1B1E22` | 7.33:1 | 4.5:1 | ข้อความสถานะ | Pass |
| normal_dark | disabled / surface | `#6B7179` | `#1B1E22` | 3.40:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| protanopia_light | textPrimary / background | `#1B1E22` | `#F6F6F3` | 15.45:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | textPrimary / surface | `#1B1E22` | `#FFFFFF` | 16.73:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | textPrimary / surfaceVariant | `#1B1E22` | `#E9ECEF` | 14.11:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | textSecondary / background | `#474D55` | `#F6F6F3` | 7.88:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | textSecondary / surface | `#474D55` | `#FFFFFF` | 8.53:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | textSecondary / surfaceVariant | `#474D55` | `#E9ECEF` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | primary / background | `#0B5CAD` | `#F6F6F3` | 6.16:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| protanopia_light | primary / surface | `#0B5CAD` | `#FFFFFF` | 6.67:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| protanopia_light | secondary / background | `#5A4A00` | `#F6F6F3` | 8.03:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | secondary / surface | `#5A4A00` | `#FFFFFF` | 8.70:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_light | buttonText / button | `#FFFFFF` | `#0B5CAD` | 6.67:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| protanopia_light | button / background | `#0B5CAD` | `#F6F6F3` | 6.16:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| protanopia_light | button / surface | `#0B5CAD` | `#FFFFFF` | 6.67:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| protanopia_light | accent / background | `#8F4F00` | `#F6F6F3` | 5.90:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| protanopia_light | accent / surface | `#8F4F00` | `#FFFFFF` | 6.39:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| protanopia_light | border / background | `#737A83` | `#F6F6F3` | 4.01:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| protanopia_light | border / surface | `#737A83` | `#FFFFFF` | 4.34:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| protanopia_light | focus / background | `#8F4F00` | `#F6F6F3` | 5.90:1 | 3.0:1 | UI: Focus ring | Pass |
| protanopia_light | focus / surface | `#8F4F00` | `#FFFFFF` | 6.39:1 | 3.0:1 | UI: Focus ring | Pass |
| protanopia_light | success / background | `#0B5CAD` | `#F6F6F3` | 6.16:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | success / surface | `#0B5CAD` | `#FFFFFF` | 6.67:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | warning / background | `#6E5A00` | `#F6F6F3` | 6.21:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | warning / surface | `#6E5A00` | `#FFFFFF` | 6.72:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | error / background | `#7A1F1F` | `#F6F6F3` | 9.49:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | error / surface | `#7A1F1F` | `#FFFFFF` | 10.28:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_light | disabled / surface | `#8A9097` | `#FFFFFF` | 3.22:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| protanopia_dark | textPrimary / background | `#E6E8EB` | `#121417` | 15.03:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | textPrimary / surface | `#E6E8EB` | `#1B1E22` | 13.63:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | textPrimary / surfaceVariant | `#E6E8EB` | `#272B30` | 11.60:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | textSecondary / background | `#B3B9C0` | `#121417` | 9.33:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | textSecondary / surface | `#B3B9C0` | `#1B1E22` | 8.46:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | textSecondary / surfaceVariant | `#B3B9C0` | `#272B30` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | primary / background | `#7DB7F5` | `#121417` | 8.75:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| protanopia_dark | primary / surface | `#7DB7F5` | `#1B1E22` | 7.94:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| protanopia_dark | secondary / background | `#E8CF6A` | `#121417` | 11.92:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | secondary / surface | `#E8CF6A` | `#1B1E22` | 10.80:1 | 4.5:1 | ข้อความ | Pass |
| protanopia_dark | buttonText / button | `#0D1B2A` | `#7DB7F5` | 8.25:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| protanopia_dark | button / background | `#7DB7F5` | `#121417` | 8.75:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| protanopia_dark | button / surface | `#7DB7F5` | `#1B1E22` | 7.94:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| protanopia_dark | accent / background | `#FFB45E` | `#121417` | 10.49:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| protanopia_dark | accent / surface | `#FFB45E` | `#1B1E22` | 9.51:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| protanopia_dark | border / background | `#7F8790` | `#121417` | 5.07:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| protanopia_dark | border / surface | `#7F8790` | `#1B1E22` | 4.60:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| protanopia_dark | focus / background | `#FFB45E` | `#121417` | 10.49:1 | 3.0:1 | UI: Focus ring | Pass |
| protanopia_dark | focus / surface | `#FFB45E` | `#1B1E22` | 9.51:1 | 3.0:1 | UI: Focus ring | Pass |
| protanopia_dark | success / background | `#7DB7F5` | `#121417` | 8.75:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | success / surface | `#7DB7F5` | `#1B1E22` | 7.94:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | warning / background | `#E8CF6A` | `#121417` | 11.92:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | warning / surface | `#E8CF6A` | `#1B1E22` | 10.80:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | error / background | `#FF7A85` | `#121417` | 7.36:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | error / surface | `#FF7A85` | `#1B1E22` | 6.67:1 | 4.5:1 | ข้อความสถานะ | Pass |
| protanopia_dark | disabled / surface | `#6B7179` | `#1B1E22` | 3.40:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| deuteranopia_light | textPrimary / background | `#1B1E22` | `#F6F6F3` | 15.45:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | textPrimary / surface | `#1B1E22` | `#FFFFFF` | 16.73:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | textPrimary / surfaceVariant | `#1B1E22` | `#E9ECEF` | 14.11:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | textSecondary / background | `#474D55` | `#F6F6F3` | 7.88:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | textSecondary / surface | `#474D55` | `#FFFFFF` | 8.53:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | textSecondary / surfaceVariant | `#474D55` | `#E9ECEF` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | primary / background | `#1A56A6` | `#F6F6F3` | 6.63:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| deuteranopia_light | primary / surface | `#1A56A6` | `#FFFFFF` | 7.18:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| deuteranopia_light | secondary / background | `#5A4A00` | `#F6F6F3` | 8.03:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | secondary / surface | `#5A4A00` | `#FFFFFF` | 8.70:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_light | buttonText / button | `#FFFFFF` | `#1A56A6` | 7.18:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| deuteranopia_light | button / background | `#1A56A6` | `#F6F6F3` | 6.63:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| deuteranopia_light | button / surface | `#1A56A6` | `#FFFFFF` | 7.18:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| deuteranopia_light | accent / background | `#9C4A00` | `#F6F6F3` | 5.72:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| deuteranopia_light | accent / surface | `#9C4A00` | `#FFFFFF` | 6.19:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| deuteranopia_light | border / background | `#737A83` | `#F6F6F3` | 4.01:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| deuteranopia_light | border / surface | `#737A83` | `#FFFFFF` | 4.34:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| deuteranopia_light | focus / background | `#9C4A00` | `#F6F6F3` | 5.72:1 | 3.0:1 | UI: Focus ring | Pass |
| deuteranopia_light | focus / surface | `#9C4A00` | `#FFFFFF` | 6.19:1 | 3.0:1 | UI: Focus ring | Pass |
| deuteranopia_light | success / background | `#1A56A6` | `#F6F6F3` | 6.63:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | success / surface | `#1A56A6` | `#FFFFFF` | 7.18:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | warning / background | `#6E5A00` | `#F6F6F3` | 6.21:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | warning / surface | `#6E5A00` | `#FFFFFF` | 6.72:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | error / background | `#7A1F1F` | `#F6F6F3` | 9.49:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | error / surface | `#7A1F1F` | `#FFFFFF` | 10.28:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_light | disabled / surface | `#8A9097` | `#FFFFFF` | 3.22:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| deuteranopia_dark | textPrimary / background | `#E6E8EB` | `#121417` | 15.03:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | textPrimary / surface | `#E6E8EB` | `#1B1E22` | 13.63:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | textPrimary / surfaceVariant | `#E6E8EB` | `#272B30` | 11.60:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | textSecondary / background | `#B3B9C0` | `#121417` | 9.33:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | textSecondary / surface | `#B3B9C0` | `#1B1E22` | 8.46:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | textSecondary / surfaceVariant | `#B3B9C0` | `#272B30` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | primary / background | `#86BCF7` | `#121417` | 9.27:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| deuteranopia_dark | primary / surface | `#86BCF7` | `#1B1E22` | 8.40:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| deuteranopia_dark | secondary / background | `#E8CF6A` | `#121417` | 11.92:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | secondary / surface | `#E8CF6A` | `#1B1E22` | 10.80:1 | 4.5:1 | ข้อความ | Pass |
| deuteranopia_dark | buttonText / button | `#0D1B2A` | `#86BCF7` | 8.74:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| deuteranopia_dark | button / background | `#86BCF7` | `#121417` | 9.27:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| deuteranopia_dark | button / surface | `#86BCF7` | `#1B1E22` | 8.40:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| deuteranopia_dark | accent / background | `#FFAA5C` | `#121417` | 9.80:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| deuteranopia_dark | accent / surface | `#FFAA5C` | `#1B1E22` | 8.89:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| deuteranopia_dark | border / background | `#7F8790` | `#121417` | 5.07:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| deuteranopia_dark | border / surface | `#7F8790` | `#1B1E22` | 4.60:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| deuteranopia_dark | focus / background | `#FFAA5C` | `#121417` | 9.80:1 | 3.0:1 | UI: Focus ring | Pass |
| deuteranopia_dark | focus / surface | `#FFAA5C` | `#1B1E22` | 8.89:1 | 3.0:1 | UI: Focus ring | Pass |
| deuteranopia_dark | success / background | `#86BCF7` | `#121417` | 9.27:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | success / surface | `#86BCF7` | `#1B1E22` | 8.40:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | warning / background | `#E8CF6A` | `#121417` | 11.92:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | warning / surface | `#E8CF6A` | `#1B1E22` | 10.80:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | error / background | `#FF7A85` | `#121417` | 7.36:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | error / surface | `#FF7A85` | `#1B1E22` | 6.67:1 | 4.5:1 | ข้อความสถานะ | Pass |
| deuteranopia_dark | disabled / surface | `#6B7179` | `#1B1E22` | 3.40:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| tritanopia_light | textPrimary / background | `#1B1E22` | `#F6F6F3` | 15.45:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | textPrimary / surface | `#1B1E22` | `#FFFFFF` | 16.73:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | textPrimary / surfaceVariant | `#1B1E22` | `#E9ECEF` | 14.11:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | textSecondary / background | `#474D55` | `#F6F6F3` | 7.88:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | textSecondary / surface | `#474D55` | `#FFFFFF` | 8.53:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | textSecondary / surfaceVariant | `#474D55` | `#E9ECEF` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | primary / background | `#A3214F` | `#F6F6F3` | 6.72:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| tritanopia_light | primary / surface | `#A3214F` | `#FFFFFF` | 7.27:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| tritanopia_light | secondary / background | `#00666B` | `#F6F6F3` | 6.23:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | secondary / surface | `#00666B` | `#FFFFFF` | 6.75:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_light | buttonText / button | `#FFFFFF` | `#A3214F` | 7.27:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| tritanopia_light | button / background | `#A3214F` | `#F6F6F3` | 6.72:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| tritanopia_light | button / surface | `#A3214F` | `#FFFFFF` | 7.27:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| tritanopia_light | accent / background | `#B0174F` | `#F6F6F3` | 6.29:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| tritanopia_light | accent / surface | `#B0174F` | `#FFFFFF` | 6.81:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| tritanopia_light | border / background | `#737A83` | `#F6F6F3` | 4.01:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| tritanopia_light | border / surface | `#737A83` | `#FFFFFF` | 4.34:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| tritanopia_light | focus / background | `#00666B` | `#F6F6F3` | 6.23:1 | 3.0:1 | UI: Focus ring | Pass |
| tritanopia_light | focus / surface | `#00666B` | `#FFFFFF` | 6.75:1 | 3.0:1 | UI: Focus ring | Pass |
| tritanopia_light | success / background | `#00666B` | `#F6F6F3` | 6.23:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | success / surface | `#00666B` | `#FFFFFF` | 6.75:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | warning / background | `#5C5C5C` | `#F6F6F3` | 6.18:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | warning / surface | `#5C5C5C` | `#FFFFFF` | 6.69:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | error / background | `#B0174F` | `#F6F6F3` | 6.29:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | error / surface | `#B0174F` | `#FFFFFF` | 6.81:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_light | disabled / surface | `#8A9097` | `#FFFFFF` | 3.22:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| tritanopia_dark | textPrimary / background | `#E6E8EB` | `#121417` | 15.03:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | textPrimary / surface | `#E6E8EB` | `#1B1E22` | 13.63:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | textPrimary / surfaceVariant | `#E6E8EB` | `#272B30` | 11.60:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | textSecondary / background | `#B3B9C0` | `#121417` | 9.33:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | textSecondary / surface | `#B3B9C0` | `#1B1E22` | 8.46:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | textSecondary / surfaceVariant | `#B3B9C0` | `#272B30` | 7.20:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | primary / background | `#FF8FB3` | `#121417` | 8.64:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| tritanopia_dark | primary / surface | `#FF8FB3` | `#1B1E22` | 7.83:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| tritanopia_dark | secondary / background | `#5CD0D6` | `#121417` | 10.06:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | secondary / surface | `#5CD0D6` | `#1B1E22` | 9.12:1 | 4.5:1 | ข้อความ | Pass |
| tritanopia_dark | buttonText / button | `#2A0A16` | `#FF8FB3` | 8.52:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| tritanopia_dark | button / background | `#FF8FB3` | `#121417` | 8.64:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| tritanopia_dark | button / surface | `#FF8FB3` | `#1B1E22` | 7.83:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| tritanopia_dark | accent / background | `#FF8FB3` | `#121417` | 8.64:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| tritanopia_dark | accent / surface | `#FF8FB3` | `#1B1E22` | 7.83:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| tritanopia_dark | border / background | `#7F8790` | `#121417` | 5.07:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| tritanopia_dark | border / surface | `#7F8790` | `#1B1E22` | 4.60:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| tritanopia_dark | focus / background | `#5CD0D6` | `#121417` | 10.06:1 | 3.0:1 | UI: Focus ring | Pass |
| tritanopia_dark | focus / surface | `#5CD0D6` | `#1B1E22` | 9.12:1 | 3.0:1 | UI: Focus ring | Pass |
| tritanopia_dark | success / background | `#5CD0D6` | `#121417` | 10.06:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | success / surface | `#5CD0D6` | `#1B1E22` | 9.12:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | warning / background | `#D9D9D9` | `#121417` | 13.07:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | warning / surface | `#D9D9D9` | `#1B1E22` | 11.85:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | error / background | `#FF8FB3` | `#121417` | 8.64:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | error / surface | `#FF8FB3` | `#1B1E22` | 7.83:1 | 4.5:1 | ข้อความสถานะ | Pass |
| tritanopia_dark | disabled / surface | `#6B7179` | `#1B1E22` | 3.40:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| monochromacy_light | textPrimary / background | `#1A1A1A` | `#F5F5F5` | 15.96:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | textPrimary / surface | `#1A1A1A` | `#FFFFFF` | 17.40:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | textPrimary / surfaceVariant | `#1A1A1A` | `#E6E6E6` | 13.94:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | textSecondary / background | `#4A4A4A` | `#F5F5F5` | 8.13:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | textSecondary / surface | `#4A4A4A` | `#FFFFFF` | 8.86:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | textSecondary / surfaceVariant | `#4A4A4A` | `#E6E6E6` | 7.10:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | primary / background | `#262626` | `#F5F5F5` | 13.88:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| monochromacy_light | primary / surface | `#262626` | `#FFFFFF` | 15.13:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| monochromacy_light | secondary / background | `#4D4D4D` | `#F5F5F5` | 7.75:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | secondary / surface | `#4D4D4D` | `#FFFFFF` | 8.45:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_light | buttonText / button | `#FFFFFF` | `#262626` | 15.13:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| monochromacy_light | button / background | `#262626` | `#F5F5F5` | 13.88:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| monochromacy_light | button / surface | `#262626` | `#FFFFFF` | 15.13:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| monochromacy_light | accent / background | `#000000` | `#F5F5F5` | 19.26:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| monochromacy_light | accent / surface | `#000000` | `#FFFFFF` | 21.00:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| monochromacy_light | border / background | `#767676` | `#F5F5F5` | 4.17:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| monochromacy_light | border / surface | `#767676` | `#FFFFFF` | 4.54:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| monochromacy_light | focus / background | `#000000` | `#F5F5F5` | 19.26:1 | 3.0:1 | UI: Focus ring | Pass |
| monochromacy_light | focus / surface | `#000000` | `#FFFFFF` | 21.00:1 | 3.0:1 | UI: Focus ring | Pass |
| monochromacy_light | success / background | `#333333` | `#F5F5F5` | 11.59:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | success / surface | `#333333` | `#FFFFFF` | 12.63:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | warning / background | `#4D4D4D` | `#F5F5F5` | 7.75:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | warning / surface | `#4D4D4D` | `#FFFFFF` | 8.45:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | error / background | `#1A1A1A` | `#F5F5F5` | 15.96:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | error / surface | `#1A1A1A` | `#FFFFFF` | 17.40:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_light | disabled / surface | `#8C8C8C` | `#FFFFFF` | 3.36:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |
| monochromacy_dark | textPrimary / background | `#E8E8E8` | `#121212` | 15.29:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | textPrimary / surface | `#E8E8E8` | `#1C1C1C` | 13.91:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | textPrimary / surfaceVariant | `#E8E8E8` | `#2A2A2A` | 11.71:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | textSecondary / background | `#B5B5B5` | `#121212` | 9.14:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | textSecondary / surface | `#B5B5B5` | `#1C1C1C` | 8.31:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | textSecondary / surfaceVariant | `#B5B5B5` | `#2A2A2A` | 7.00:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | primary / background | `#E0E0E0` | `#121212` | 14.19:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| monochromacy_dark | primary / surface | `#E0E0E0` | `#1C1C1C` | 12.91:1 | 4.5:1 | ข้อความ/ลิงก์ | Pass |
| monochromacy_dark | secondary / background | `#BDBDBD` | `#121212` | 9.97:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | secondary / surface | `#BDBDBD` | `#1C1C1C` | 9.07:1 | 4.5:1 | ข้อความ | Pass |
| monochromacy_dark | buttonText / button | `#121212` | `#E0E0E0` | 14.19:1 | 4.5:1 | ข้อความบนปุ่ม | Pass |
| monochromacy_dark | button / background | `#E0E0E0` | `#121212` | 14.19:1 | 3.0:1 | UI: ปุ่มกับพื้นหลัง | Pass |
| monochromacy_dark | button / surface | `#E0E0E0` | `#1C1C1C` | 12.91:1 | 3.0:1 | UI: ปุ่มกับการ์ด | Pass |
| monochromacy_dark | accent / background | `#FFFFFF` | `#121212` | 18.73:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| monochromacy_dark | accent / surface | `#FFFFFF` | `#1C1C1C` | 17.04:1 | 3.0:1 | UI: CS Orb/ไฮไลต์ | Pass |
| monochromacy_dark | border / background | `#808080` | `#121212` | 4.74:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| monochromacy_dark | border / surface | `#808080` | `#1C1C1C` | 4.32:1 | 3.0:1 | UI: เส้นขอบ | Pass |
| monochromacy_dark | focus / background | `#FFFFFF` | `#121212` | 18.73:1 | 3.0:1 | UI: Focus ring | Pass |
| monochromacy_dark | focus / surface | `#FFFFFF` | `#1C1C1C` | 17.04:1 | 3.0:1 | UI: Focus ring | Pass |
| monochromacy_dark | success / background | `#E0E0E0` | `#121212` | 14.19:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | success / surface | `#E0E0E0` | `#1C1C1C` | 12.91:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | warning / background | `#C2C2C2` | `#121212` | 10.52:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | warning / surface | `#C2C2C2` | `#1C1C1C` | 9.57:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | error / background | `#FFFFFF` | `#121212` | 18.73:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | error / surface | `#FFFFFF` | `#1C1C1C` | 17.04:1 | 4.5:1 | ข้อความสถานะ | Pass |
| monochromacy_dark | disabled / surface | `#6E6E6E` | `#1C1C1C` | 3.34:1 | 3.0:1 | Disabled (WCAG ยกเว้น, ตั้งเป้าเอง) | Pass |

</details>

---

## 5. User Flow

```mermaid
flowchart TD
  A[เปิดแอป] --> B{ครั้งแรก?}
  B -- ใช่ --> C[01 เลือกภาษา ไทย/อังกฤษ]
  C --> D{ทำแบบคัดกรองสายตา?}
  D -- ทำ --> E[02 คัดกรองเบื้องต้น<br/>ไม่ใช่การวินิจฉัย]
  E --> F[03 เลือก Vision Profile<br/>ระบบแนะนำจากผลคัดกรอง]
  D -- ข้าม --> F
  F --> G[โหลดชุดสีของโปรไฟล์ + เลือก Light/Dark]
  B -- ไม่ --> G
  G --> H[04 Dashboard + CS Orb]
  H --> I[05 วิเคราะห์สี] --> R[แสดงชื่อสี HEX RGB ColorSym + อ่านออกเสียง]
  H --> J[06 อาหาร] --> R2[ผล + ระดับความมั่นใจ + คำเตือนความปลอดภัย]
  H --> K[07 เสื้อผ้า] --> R3[ชื่อสี + ชุดสีที่เข้ากัน]
  H --> L[08 จราจร] --> R4[แดง/เหลือง/เขียว + ข้อความ + สัญลักษณ์ + คำเตือนให้สังเกตจริง]
  R & R2 & R3 & R4 --> S{บันทึก?} -- ใช่ --> DB[(ประวัติ)]
  H --> M[09 ประวัติ ค้นหา/ลบ]
  H --> N[10 ตั้งค่า]
  N --> O{Online/Offline}
  O -- Online + มีเน็ต + ยินยอม --> P[Online AI]
  O -- ไม่มีเน็ต/ปิด --> Q[Offline Engine + แจ้งข้อจำกัด]
  H --> ORB[CS Orb: แตะ = ปุ่มลัด 2x2, กดค้าง = สั่งด้วยเสียง]
  ORB --> I & M & N
  ORB -.-> FUT[หน้าจอใหม่ในอนาคต<br/>ลงทะเบียนผ่าน Feature Registry]
```

**Flow สำหรับหน้าจอใหม่ในอนาคต:** ลงทะเบียน `FeatureModule` → เลือก group (ถ้าไม่ใช่ฟีเจอร์หลักให้อยู่ในเมนูพับเก็บ) → เพิ่มคำสั่ง CS Orb → ระบุว่าออฟไลน์ได้แค่ไหน → ใช้ component กลางเท่านั้น → รัน contrast test และ widget test ทั้ง 10 ธีม

---
## 6. ขั้นตอนการสร้าง (Phase 0 ถึง Phase 17)

ทุก prompt เขียนให้คัดลอกไปวางใน Claude Code ได้ทันที ทุก Phase จบด้วยการรัน `flutter analyze` และ `flutter test` ให้ผ่านก่อนเสมอ

---

### Phase 0: เตรียมเครื่องมือและโครงโปรเจกต์

**เป้าหมาย:** มีโปรเจกต์ Flutter ว่างที่รันบนมือถือจริงได้ พร้อมกฎโปรเจกต์ใน `CLAUDE.md`

**ทำเองก่อน (ไม่ต้องใช้ Claude Code):**
1. ติดตั้ง Flutter SDK ตามคู่มือที่ docs.flutter.dev, ติดตั้ง Android Studio (สำหรับ Android SDK), ติดตั้ง Git
2. เปิด Developer options + USB debugging บนมือถือ Android แล้วเสียบสาย
3. รัน `flutter doctor` ให้ไม่มีเครื่องหมาย ✗ ในส่วน Android
4. สร้างโฟลเดอร์ `colorsense_ai` วาง `docs/PLAN.md` (ไฟล์นี้) และ `tools/` ลงไป แล้วเปิด Claude Code ในโฟลเดอร์นั้น

**Prompt:**
```text
อ่าน docs/PLAN.md ทั้งไฟล์ก่อน นี่คือแผนสร้างแอป ColorSense AI ด้วย Flutter

งาน Phase 0:
1. สร้างโปรเจกต์ Flutter ในโฟลเดอร์ปัจจุบัน (org: com.colorsense, ชื่อ colorsense_ai) รองรับ android และ ios เท่านั้น ไม่ต้องมี web/desktop
2. สร้างโครงโฟลเดอร์ตามหัวข้อ 2.3 ใน PLAN.md (ใส่ไฟล์ .gitkeep ในโฟลเดอร์ที่ยังว่าง)
3. เพิ่มแพ็กเกจพื้นฐาน: flutter_riverpod, go_router, flutter_localizations, intl, shared_preferences, flutter_secure_storage, path_provider ใช้เวอร์ชันเสถียรล่าสุด
4. ตั้ง minSdk ของ Android ให้พอสำหรับ camera และ speech (อย่างน้อย 23) และ iOS deployment target 13 ขึ้นไป
5. เขียน CLAUDE.md ที่มีกฎเหล่านี้:
   - เป็นแอปมือถือ Flutter สำหรับ Android/iOS เท่านั้น
   - ห้าม hardcode สีใน widget ให้ใช้ ColorTokens จากระบบธีมเท่านั้น
   - ทุกที่ที่แสดงชื่อสีต้องแสดงสัญลักษณ์ ColorSym คู่กัน
   - ห้ามใช้สีอย่างเดียวในการสื่อความหมาย ต้องมีไอคอนหรือข้อความด้วย
   - ห้ามแก้ไขพิกเซลของภาพต้นฉบับก่อนวิเคราะห์ ธีมไม่มีผลกับค่าสีที่วัดได้
   - ข้อความคัดกรองสายตาต้องระบุว่าไม่ใช่การวินิจฉัยทางการแพทย์
   - ผลวิเคราะห์อาหารต้องระบุว่าไม่สามารถยืนยันความปลอดภัยของอาหารได้
   - ผู้ช่วยจราจรต้องเตือนให้ผู้ใช้สังเกตสภาพแวดล้อมจริงเสมอ
   - ไม่ส่งภาพออกนอกเครื่องหากผู้ใช้ไม่อนุญาต
   - ฟีเจอร์ใหม่อยู่ใน lib/features/<name>/ และลงทะเบียนผ่าน FeatureRegistry
   - ข้อความทุกข้อความอยู่ในไฟล์ ARB (th และ en)
   - ก่อนบอกว่าเสร็จ ต้องรัน flutter analyze และ flutter test ให้ผ่าน
6. ให้ main.dart แสดงหน้าว่างที่มีข้อความ "ColorSense AI"
7. git init และ commit แรก

เมื่อเสร็จ บอกคำสั่งที่ฉันต้องใช้รันแอปบนมือถือ
```

**ไฟล์ที่จะเกิด:** `pubspec.yaml`, `lib/main.dart`, `CLAUDE.md`, โครงโฟลเดอร์ `lib/core/*`, `lib/features/*`, `android/`, `ios/`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] `flutter run` แล้วเห็นคำว่า ColorSense AI บนมือถือจริง
- [ ] `flutter analyze` ไม่มี error
- [ ] มีไฟล์ `CLAUDE.md` ครบกฎข้างบน

---

### Phase 1: ระบบธีมและ Color Token (10 ธีม)

**เป้าหมาย:** แอปโหลดชุดสีจาก `theme_tokens.json` แยก Vision Profile ออกจาก Light/Dark และมี unit test ที่คำนวณ Contrast จริงทุกครั้ง

**Prompt:**
```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 4 ก่อน

งาน Phase 1: ระบบธีม
1. คัดลอก tools/theme_tokens.json ไปที่ assets/tokens/theme_tokens.json และลงทะเบียนใน pubspec
2. สร้างใน lib/core/theme/:
   - enum VisionProfile { normal, protanopia, deuteranopia, tritanopia, monochromacy }
   - enum AppThemeMode { light, dark, system }
   - class ColorTokens extends ThemeExtension<ColorTokens> มี 16 token ตามไฟล์ json (primary, secondary, accent, background, surface, surfaceVariant, textPrimary, textSecondary, button, buttonText, border, focus, success, warning, error, disabled)
   - ThemeRepository โหลด json แล้วคืน ColorTokens จาก (VisionProfile, Brightness)
   - buildAppTheme(ColorTokens, fontScale) สร้าง ThemeData Material 3 ที่ map token ไปยัง ColorScheme
   - contrast.dart: ฟังก์ชัน relativeLuminance และ contrastRatio ตามสูตร WCAG 2.x (เหมือน tools/contrast_check.py)
3. สร้าง Riverpod providers: visionProfileProvider, themeModeProvider (ค่าเริ่มต้น normal + system) ยังไม่ต้องบันทึกค่า
4. ผู้ใช้ Normal Vision เลือก accent ได้ 3 แบบ (ฟ้า, เขียวน้ำทะเล, ม่วง) แต่ต้องใช้ค่าที่ผ่าน contrast เท่านั้น ถ้าไม่แน่ใจให้ใช้ primary/secondary/accent ของ normal ที่มีอยู่
5. unit test test/theme/contrast_test.dart:
   - ทดสอบ contrastRatio('#767676','#FFFFFF') ≈ 4.54 และ ('#000000','#FFFFFF') = 21
   - วนทุก 10 ธีม ตรวจคู่สีและเกณฑ์ตามรายการ CHECKS ใน tools/contrast_check.py ถ้าคู่ใดต่ำกว่าเกณฑ์ test ต้อง fail และพิมพ์ชื่อธีม/คู่สี/ค่าที่ได้
6. หน้าทดสอบชั่วคราว ThemePreviewPage: dropdown เลือก VisionProfile และสวิตช์ Light/Dark แสดงตัวอย่างปุ่ม การ์ด ข้อความหลัก ข้อความรอง สถานะ success/warning/error (มีไอคอนต่างรูปทรงกำกับ) และปุ่ม disabled
```

**ไฟล์ที่จะเกิด:** `lib/core/theme/{vision_profile,color_tokens,theme_repository,app_theme,contrast}.dart`, `assets/tokens/theme_tokens.json`, `test/theme/contrast_test.dart`, `lib/features/dev/theme_preview_page.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] `flutter test` ผ่าน และลองแก้สี textSecondary ในไฟล์ json ให้จางลง (เช่น `#AAAAAA`) แล้ว test ต้อง fail จากนั้นแก้กลับ
- [ ] เปลี่ยนโปรไฟล์ทั้ง 5 แบบ × Light/Dark บนมือถือแล้วสีเปลี่ยนครบ 10 แบบ
- [ ] สลับ Light/Dark แล้วโปรไฟล์เดิมยังคงอยู่ (ไม่เด้งกลับ Normal)

---

### Phase 2: โครงแอป, Navigation แบบขยายได้, การตั้งค่าและภาษา

**เป้าหมาย:** มี Feature Registry, Dashboard ที่สร้างเมนูจาก registry, เมนูพับเก็บ, component กลาง, บันทึกการตั้งค่าลงเครื่อง และ 2 ภาษา

**Prompt:**
```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 2.2 และ 3 ก่อน

งาน Phase 2:
1. lib/core/navigation/: สร้าง FeatureModule (ตามหัวข้อ 2.2), FeatureGroup, OfflineSupport, FeatureRegistry และ app_router.dart (go_router) ที่รวม routes จากทุก FeatureModule อัตโนมัติ รองรับ deep link ภายใน เช่น colorsense://analyze
2. สร้าง feature_list.dart ที่เป็นที่เดียวสำหรับลงทะเบียน module ใส่ module placeholder ของหน้าจอ 01–10 ไว้ก่อน (แต่ละหน้ามีแค่หัวข้อ)
3. Dashboard (Screen 04): ปุ่มใหญ่ "วิเคราะห์สี" ด้านบน, การ์ดของ module ที่ showOnDashboard = true, เมนูพับเก็บ (CollapsibleMenu) สำหรับ module อื่น, แสดง Vision Profile ปัจจุบัน, เว้นพื้นที่มุมขวาล่างให้ CS Orb
4. Component กลางใน lib/core/widgets/: AppButton (ขนาดแตะอย่างน้อย 48x48 dp, มีสถานะ focus/selected/disabled ต่างกันชัดเจน), AppCard, SectionHeader, DisclaimerBanner, StatusBadge (ไอคอน + ข้อความ)
5. SettingsStore ใช้ shared_preferences เก็บ language, themeMode, visionProfile, accent, fontScale, speechRate, aiMode, metricsEnabled, onboardingDone และเชื่อมกับ providers จาก Phase 1 ให้ปิดแอปแล้วเปิดใหม่ค่ายังอยู่
6. หลายภาษา: ตั้งค่า gen-l10n สร้าง app_th.arb และ app_en.arb ย้ายข้อความทั้งหมดไปไว้ในนั้น
7. ขนาดตัวอักษร: fontScale 1.0 / 1.3 / 1.6 ใช้กับทั้งแอป หน้าจอต้องไม่ล้นที่ 1.6 (ใช้ scroll ได้)
8. widget test: Dashboard แสดงการ์ดจาก registry และหน้าไม่ overflow ที่ fontScale 1.6 ทั้งธีม light และ dark
```

**ไฟล์ที่จะเกิด:** `lib/core/navigation/*`, `lib/features/feature_list.dart`, `lib/features/dashboard/*`, `lib/core/widgets/*`, `lib/core/storage/settings_store.dart`, `lib/l10n/app_{th,en}.arb`, `test/dashboard_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] Dashboard แสดงเมนูที่มาจาก registry และเมนูพับเก็บเปิด/ปิดได้
- [ ] เปลี่ยนภาษาแล้วข้อความเปลี่ยนทั้งหน้า ปิดแอปแล้วเปิดใหม่ยังเป็นภาษาเดิม
- [ ] ตั้ง fontScale 1.6 แล้วไม่มีแถบเหลืองดำ (overflow)
- [ ] ลองเพิ่ม module ทดสอบ 1 ตัวด้วยการแก้ `feature_list.dart` บรรทัดเดียว แล้วโผล่ในเมนู (เสร็จแล้วลบออก)

---

### Phase 3: Welcome, เลือกภาษา และเลือก Vision Profile (Screen 01, 03)

**เป้าหมาย:** ผู้ใช้ครั้งแรกเลือกภาษาและโปรไฟล์ได้ พร้อมดูตัวอย่างสีของแต่ละโปรไฟล์ทั้ง Light/Dark

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 3:
1. Screen 01 Welcome & Language (lib/features/welcome/): โลโก้ ชื่อแอป ปุ่มใหญ่ 2 ปุ่ม "ภาษาไทย" / "English" เลือกแล้วข้อความเปลี่ยนทันที ปุ่มถัดไป
2. Screen 03 Vision Profile Setup (lib/features/vision_profile/): การ์ด 5 โปรไฟล์ แต่ละการ์ดมีคำอธิบายสั้น และแถบตัวอย่างสี (primary, accent, success, warning, error พร้อมไอคอน) สวิตช์ดูตัวอย่าง Light/Dark ในหน้าเดียวกัน กดเลือกแล้วธีมทั้งแอปเปลี่ยนทันที
3. ลำดับครั้งแรก: 01 → (ปุ่ม "ทำแบบคัดกรอง" ซึ่งตอนนี้ยังพาไปหน้า placeholder ของ Screen 02 / ปุ่ม "ข้าม") → 03 → Dashboard แล้วบันทึก onboardingDone = true เปิดครั้งต่อไปไปที่ Dashboard ทันที
4. widget test: ลำดับ onboarding และการเปลี่ยนโปรไฟล์ทำให้ ColorTokens เปลี่ยน
```

**ไฟล์ที่จะเกิด:** `lib/features/welcome/*`, `lib/features/vision_profile/*`, `test/onboarding_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ติดตั้งใหม่แล้วผ่าน 01 → 03 → Dashboard ได้ เปิดแอปรอบสองไม่ต้องทำซ้ำ
- [ ] ตัวอย่างสีของแต่ละโปรไฟล์ตรงกับตารางหัวข้อ 4.3

---

### Phase 4: กล้องและเลือกภาพจากแกลเลอรี (Screen 05 ส่วนรับภาพ)

**เป้าหมาย:** เปิดกล้องสด, ถ่ายภาพ, เลือกภาพจากแกลเลอรี, แตะเลือกจุดบนภาพ และขอสิทธิ์อย่างถูกต้อง

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 4:
1. เพิ่มแพ็กเกจ camera, image_picker, permission_handler, image ตั้งค่าข้อความขอสิทธิ์ใน AndroidManifest และ Info.plist (ภาษาไทยและอังกฤษ อธิบายว่าใช้กล้องเพื่อวิเคราะห์สี)
2. lib/core/device/camera_service.dart และ permission_service.dart แยกจาก UI
3. Screen 05 ส่วนรับภาพ (lib/features/smart_analysis/): preview กล้องเต็มจอ มีเป้าเล็งกลางจอ (crosshair วงกลม) ปุ่มถ่าย ปุ่มแกลเลอรี ปุ่มไฟฉาย
4. หลังได้ภาพ แสดงภาพนิ่ง ผู้ใช้แตะจุดที่ต้องการได้ (ค่าเริ่มต้นคือจุดกลาง) แสดงวงกลมตรงจุดที่แตะ
5. ฟังก์ชัน samplePatch(image, x, y, radius=7) คืนค่าเฉลี่ย RGB ของพิกเซลรอบจุดแบบไม่แก้ไขภาพต้นฉบับ (ตัดพิกเซลที่สว่างหรือมืดสุดขั้ว 10% ออกก่อนเฉลี่ยเพื่อลดผลจากแสงสะท้อน) ต้องจัดการ EXIF orientation ให้พิกัดตรงกับภาพที่เห็น
6. ถ้าผู้ใช้ปฏิเสธสิทธิ์กล้อง แสดงคำอธิบายและปุ่มไปหน้าตั้งค่าของระบบ ยังใช้แกลเลอรีได้
7. ตอนนี้ให้แสดงแค่ RGB ที่วัดได้ (การตั้งชื่อสีทำ Phase ถัดไป)
8. unit test samplePatch ด้วยภาพสังเคราะห์สีเดียว (เช่น 100x100 สี #3366CC) ต้องได้ค่าตรงเป๊ะ
```

**ไฟล์ที่จะเกิด:** `lib/core/device/*`, `lib/features/smart_analysis/presentation/capture_page.dart`, `lib/core/ai/offline/pixel_sampler.dart`, `test/ai/pixel_sampler_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ถ่ายภาพกระดาษสีและเลือกภาพจากแกลเลอรีได้บนมือถือจริง
- [ ] ภาพแนวตั้ง/แนวนอน แตะแล้วจุดที่วัดตรงกับที่แตะ
- [ ] ปฏิเสธสิทธิ์กล้องแล้วแอปไม่ค้าง

---

### Phase 5: วิเคราะห์และจำแนกสีแบบออฟไลน์

**เป้าหมาย:** จาก RGB ได้ชื่อสีไทย/อังกฤษ, HEX, RGB และความมั่นใจ ทำงานโดยไม่ใช้อินเทอร์เน็ต

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 5: Offline Color Classification
1. lib/core/ai/offline/color_math.dart: แปลง sRGB → linear → XYZ (D65) → CIELAB, และ CIEDE2000 พร้อม unit test กับค่าอ้างอิงจากตารางของ Sharma et al. (2005) อย่างน้อย 5 คู่
2. assets/data/color_references.json: สีอ้างอิงประมาณ 30–40 สีที่คนใช้ในชีวิตประจำวัน (แดง แดงเข้ม ชมพู ส้ม เหลือง เขียว เขียวอ่อน เขียวเข้ม ฟ้า น้ำเงิน กรมท่า ม่วง น้ำตาล เบจ ครีม เทา ดำ ขาว ทอง เงิน ฯลฯ) แต่ละสีมี name_th, name_en, hex, family และ colorsym_code (อ้างตระกูลสีหลักที่ ColorSym ใช้ เช่น red, yellow, blue, orange, green, purple, brown, black, white, grey พร้อมระดับ light/dark ถ้ามี)
3. color_classifier.dart: หา reference ที่ ΔE2000 น้อยที่สุด คืน ColorMatch(name, hex, rgb, lab, deltaE, confidence, alternatives top 3)
   confidence คำนวณจาก ΔE: ≤5 → สูง, 5–12 → กลาง, >12 → ต่ำ (คืนเป็น 0–1 และป้ายข้อความ) ถ้าต่ำให้แสดงว่า "ใกล้เคียง <ชื่อ>"
4. AnalysisPipeline ใน lib/core/ai/: รับภาพ+จุด → samplePatch → classify → AnalysisResult และวัดเวลา duration_ms ด้วย Stopwatch
5. Screen 05 หน้าผลลัพธ์: แสดงช่องสีจริงที่วัดได้ (ใช้ค่าจริง ไม่ผ่านธีม) ชื่อสีตัวใหญ่ HEX RGB ระดับความมั่นใจ (ข้อความ + ไอคอน) และเว้นที่ไว้สำหรับสัญลักษณ์ ColorSym
6. unit test: ป้อน #FF0000 ต้องได้ตระกูลแดง, #FFFF00 เหลือง, #0000FF น้ำเงิน, #808080 เทา, #8B4513 น้ำตาล
```

**ไฟล์ที่จะเกิด:** `lib/core/ai/offline/{color_math,color_classifier}.dart`, `lib/core/ai/analysis_pipeline.dart`, `assets/data/color_references.json`, `test/ai/*`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ปิด Wi-Fi และเน็ตมือถือแล้วยังวิเคราะห์ได้
- [ ] ทดสอบกับกระดาษสีหรือวัตถุจริง 10 สี บันทึกผลว่าถูกกี่สี (ใช้เป็นข้อมูลความแม่นยำของโครงงาน)
- [ ] เปลี่ยนธีมแล้ว HEX/RGB ของผลวิเคราะห์ภาพเดิมยังเท่าเดิม

---

### Phase 6: สัญลักษณ์ ColorSym

> **เปลี่ยนแผน (18 ธ.ค. 2026):** เดิมใช้ ColorADD (มีเจ้าของสิทธิ์ ต้องขออนุญาต) เปลี่ยนเป็น ColorSym (colorsym.com, CC BY-SA 4.0) ซึ่งเปิดให้ใช้ฟรี ใช้ไฟล์ SVG ต้นฉบับ 11 ตัวใน `assets/colorsym/` แสดงด้วย flutter_svg แทน CustomPainter ระบบนี้ไม่มีสัญลักษณ์แยกสีอ่อน/เข้ม รายละเอียดข้างล่างเป็นแผนเดิม

**เป้าหมาย:** ทุกที่ที่แสดงชื่อสีมีสัญลักษณ์ ColorSym คู่กัน

**ทำเองก่อน:** ColorSym เป็นระบบที่มีเจ้าของสิทธิ์ ให้อ่านเงื่อนไขการใช้งานที่เว็บไซต์ทางการของ ColorSym (colorsym.com) สำหรับงานการศึกษา และเตรียมภาพหรือคู่มือสัญลักษณ์ทางการไว้ในโฟลเดอร์ `assets/colorsym/` ระบุแหล่งที่มาในหน้า "เกี่ยวกับแอป" ไม่ควรให้ AI เดารูปสัญลักษณ์เอง

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 6: ColorSym
1. ดูภาพ/คู่มือใน assets/colorsym/ แล้วสร้าง widget ColorSymSymbol(code, size) ใน lib/core/accessibility/ ที่วาดสัญลักษณ์ด้วย CustomPainter ให้ตรงตามคู่มือ (สัญลักษณ์สีหลัก, การผสมสี, และเครื่องหมายระดับอ่อน/เข้ม, ขาว, ดำ, เทา) สีของเส้นใช้ textPrimary ของธีมเพื่อให้ contrast ผ่าน
2. ถ้า code ใดยังไม่มีในคู่มือ ให้คืน widget ว่างพร้อม log เตือน ห้ามเดารูปเอง และรายงานรายชื่อ code ที่ขาด
3. สร้าง ColorNameLabel(match) ที่แสดง ColorSymSymbol + ชื่อสี เสมอ ใช้ widget นี้แทนการแสดงชื่อสีทุกที่ในแอป
4. ใส่ใน Screen 05 หน้าผลลัพธ์
5. golden test หรือ widget test ว่า ColorNameLabel แสดงสัญลักษณ์ทุกครั้งที่มีชื่อสี
6. เพิ่มหน้า About ที่ระบุแหล่งที่มาของ ColorSym
```

**ไฟล์ที่จะเกิด:** `lib/core/accessibility/{colorsym_symbol,color_name_label}.dart`, `lib/features/settings/about_page.dart`, `test/colorsym_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] เทียบสัญลักษณ์บนจอกับคู่มือทางการทีละสีแล้วตรงกัน
- [ ] ค้นในโค้ดว่าไม่มีที่ไหนแสดงชื่อสีโดยไม่ใช้ `ColorNameLabel`

---

### Phase 7: เสียงพูด (Text-to-Speech) และคำสั่งเสียงพื้นฐาน

**เป้าหมาย:** อ่านชื่อสีออกเสียงตามภาษาที่เลือก และรับคำสั่งเสียงง่าย ๆ

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 7:
1. เพิ่ม flutter_tts และ speech_to_text ตั้งสิทธิ์ไมโครโฟนใน AndroidManifest/Info.plist
2. lib/core/accessibility/tts_service.dart: speak(text) ใช้ th-TH หรือ en-US ตามภาษาแอป ใช้ speechRate จาก settings ถ้าเครื่องไม่มีเสียงภาษาไทย แสดงคำแนะนำวิธีติดตั้งเสียงภาษาไทยในเครื่อง
3. Screen 05: อ่านผลอัตโนมัติหลังวิเคราะห์ (ปิดได้ใน settings) และปุ่ม "อ่านอีกครั้ง" ประโยคตัวอย่าง: "สีแดงเข้ม ความมั่นใจสูง"
4. lib/core/orb/voice_command_router.dart: ฟังเสียง แปลงเป็นข้อความ แล้วจับคู่กับ OrbCommand ที่ module ลงทะเบียนไว้ (keyword ภาษาไทยและอังกฤษ เช่น "วิเคราะห์สี", "analyze color", "ประวัติ", "history", "ตั้งค่า", "settings", "อ่านสี", "read color") ถ้าไม่ตรงคำสั่งใดให้พูดว่าไม่เข้าใจและแสดงรายการคำสั่งที่ใช้ได้
5. unit test การจับคู่คำสั่ง (รวมกรณีมีคำอื่นปน เช่น "ช่วยวิเคราะห์สีหน่อย")
```

**ไฟล์ที่จะเกิด:** `lib/core/accessibility/tts_service.dart`, `lib/core/orb/{orb_command,voice_command_router}.dart`, `test/voice_router_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] วิเคราะห์สีแล้วได้ยินชื่อสีเป็นภาษาไทย และเป็นอังกฤษเมื่อเปลี่ยนภาษา
- [ ] พูด "เปิดประวัติ" แล้วไปหน้าประวัติ (หมายเหตุ: บางเครื่องรู้จำภาษาไทยได้เฉพาะตอนออนไลน์ ให้บันทึกข้อจำกัดนี้ไว้)

---

### Phase 8: ฐานข้อมูล SQLite และหน้าประวัติ (Screen 09)

**เป้าหมาย:** สร้างตารางตามหัวข้อ 3.1 บันทึกผลวิเคราะห์ ค้นหา และลบได้

**Prompt:**
```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 3 ก่อน งาน Phase 8:
1. เพิ่ม drift, drift_flutter (หรือ sqlite3_flutter_libs), build_runner, drift_dev, uuid
2. สร้างตารางทั้ง 16 ตารางตาม ER Diagram หัวข้อ 3.1 ใน lib/core/storage/tables/ ตั้ง schemaVersion = 1 และโครง migration (MigrationStrategy) พร้อมคอมเมนต์วิธีเพิ่มเวอร์ชัน
3. ตอนเปิดแอปครั้งแรก: สร้าง users 1 แถว (UUID ในเครื่อง ไม่มีข้อมูลส่วนตัว), seed vision_profile_themes + theme_color_tokens จาก theme_tokens.json, seed color_references, และเขียนผล contrast ที่คำนวณด้วย contrast.dart ลง color_contrast_validation
4. Repository แยกตามฟีเจอร์ เช่น AnalysisHistoryRepository.saveColorAnalysis(result, saveImage: bool) ภาพบันทึกลง app documents เฉพาะเมื่อ saveImage = true
5. Screen 05: ปุ่ม "บันทึก" และตัวเลือก "บันทึกภาพด้วย" (ค่าเริ่มต้นปิด)
6. Screen 09 History: รายการเรียงล่าสุด แสดง ColorNameLabel วันที่ ภาพย่อ (ถ้ามี) ค้นหาด้วยชื่อสี/ประเภทฟีเจอร์ ปัดเพื่อลบพร้อมยืนยัน ปุ่มลบทั้งหมด ลบแล้วไฟล์ภาพต้องถูกลบด้วย
7. test: ใช้ in-memory database ทดสอบบันทึก ค้นหา ลบ และ test migration เบื้องต้น
```

**ไฟล์ที่จะเกิด:** `lib/core/storage/{app_database.dart,tables/*,migrations/*}`, `lib/features/history/*`, `test/storage/*`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] บันทึก 3 รายการ ปิดแอป เปิดใหม่ ยังอยู่ครบ
- [ ] ค้นหาคำว่า "แดง" เจอเฉพาะรายการสีแดง
- [ ] ลบรายการที่มีภาพแล้วไฟล์ภาพหายจากเครื่อง

---

### Phase 9: คัดกรองสายตาเบื้องต้น (Screen 02)

**เป้าหมาย:** แบบคัดกรองสั้น ๆ ที่แนะนำ Vision Profile โดยไม่อ้างว่าวินิจฉัย

**หมายเหตุลิขสิทธิ์:** แผ่นภาพ Ishihara ต้นฉบับมีลิขสิทธิ์ จึงให้แอป "สร้างแผ่นภาพจุดสีแบบเดียวกัน (pseudo-isochromatic) ขึ้นเอง" ด้วยโค้ด แทนการสแกนภาพจากหนังสือ

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 9: Vision Screening
1. lib/features/screening/: สร้าง PlateGenerator วาดแผ่นภาพจุดวงกลมหลายขนาดแบบ pseudo-isochromatic ด้วย CustomPainter (สุ่มด้วย seed คงที่เพื่อให้ภาพเหมือนเดิมทุกครั้ง) มีตัวเลข 1 หลักซ่อนอยู่ ใช้คู่สีตามแนวสับสนของ protan, deutan, tritan และแผ่นควบคุมที่ทุกคนควรอ่านได้
2. ชุดทดสอบ 8–10 แผ่น ผู้ใช้กดตอบตัวเลข 0–9 หรือ "มองไม่เห็น"
3. แผ่นภาพใช้สีคงที่ ไม่เปลี่ยนตามธีม (เพราะเป็นสิ่งเร้าทดสอบ) แต่ UI รอบ ๆ ใช้ธีม
4. ก่อนเริ่มแสดงคำแนะนำ: ความสว่างหน้าจอสูง ไม่เปิด night light/filter ระยะห่าง และข้อความ "นี่เป็นการคัดกรองเบื้องต้นเท่านั้น ไม่ใช่การวินิจฉัยทางการแพทย์"
5. หน้าสรุป: จำนวนที่ตอบถูก, โปรไฟล์ที่ "อาจเหมาะ" พร้อมปุ่มเลือกใช้หรือเลือกเอง, ถ้าพบความผิดปกติแสดงคำแนะนำให้ปรึกษาจักษุแพทย์ ห้ามใช้คำว่า "คุณเป็นโรค" หรือ "ผลวินิจฉัย"
6. บันทึกลง vision_screening_results
7. test: ตรรกะสรุปผลจากคำตอบ และ test ว่าข้อความสรุปมีคำเตือนไม่ใช่การวินิจฉัยเสมอ
```

**ไฟล์ที่จะเกิด:** `lib/features/screening/*`, `test/screening_test.dart`

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ทำแบบคัดกรองจบ ได้หน้าสรุปพร้อมคำเตือน
- [ ] ข้อความสรุปไม่มีคำว่า "วินิจฉัย" ในความหมายว่าแอปวินิจฉัย

---

### Phase 10: หน้าตั้งค่าและความเป็นส่วนตัว (Screen 10)

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 10: Settings & Accessibility
1. Screen 10 แบ่งหมวด: ภาษา, การแสดงผล (Light/Dark/ตามระบบ, Vision Profile, accent สำหรับ Normal, ขนาดตัวอักษร), เสียง (อ่านอัตโนมัติ, ความเร็ว, ทดลองฟัง), AI (Online/Offline/อัตโนมัติ), ความเป็นส่วนตัว (เปิด/ปิดตัวชี้วัด, ลบประวัติทั้งหมด, ลบข้อมูลทั้งหมดและเริ่มใหม่), เกี่ยวกับแอป
2. ทุกตัวเลือกบันทึกผ่าน SettingsStore และมีผลทันที
3. "ลบข้อมูลทั้งหมด" ต้องยืนยัน 2 ขั้น ลบ SQLite, key-value, secure storage และไฟล์ภาพ แล้วกลับไป Screen 01
4. หน้านโยบายข้อมูลสั้น ๆ (ภาษาไทย/อังกฤษ): เก็บอะไร เก็บที่ไหน ส่งออกนอกเครื่องเมื่อไร ลบอย่างไร
5. widget test ของการลบข้อมูลทั้งหมด
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ทุกตัวเลือกเปลี่ยนแล้วเห็นผลทันทีและยังอยู่หลังเปิดแอปใหม่
- [ ] ลบข้อมูลทั้งหมดแล้วแอปกลับเป็นเหมือนติดตั้งใหม่

---

### Phase 11: CS Orb

**เป้าหมาย:** ลูกแก้วมุมขวาล่างทุกหน้าหลัก มี 6 สถานะ ปุ่มลัด 2x2 และคำสั่งเสียง

**Prompt:**
```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 2.2 ก่อน งาน Phase 11: CS Orb
1. lib/core/orb/cs_orb.dart: วงกลมขนาด 64 dp มุมขวาล่าง สีจาก token accent (ขอบ border/focus) ด้านล่างมีแถบคลื่นเสียงแบบ spectrum เล็ก ๆ ที่ขยับตามระดับเสียงจาก speech_to_text
2. OrbState: idle, listening, processing, speaking, offline, error แต่ละสถานะต่างกันทั้งรูปแบบ animation และไอคอน/ข้อความ (ไม่ใช้สีอย่างเดียว) และมี semantics label สำหรับ TalkBack/VoiceOver
3. แตะ = เปิดแผงปุ่มลัด 2x2: วิเคราะห์สี, อ่านสีด้วยเสียง (อ่านผลล่าสุด), เปิดประวัติ, ตั้งค่า กดค้าง = เริ่มฟังคำสั่งเสียงผ่าน VoiceCommandRouter
4. ปุ่มลัดและคำสั่งเสียงอ่านจาก FeatureRegistry ไม่ hardcode เพื่อให้ module ใหม่เพิ่มคำสั่งได้เอง
5. เคารพการตั้งค่า "ลดการเคลื่อนไหว" ของระบบ (MediaQuery.disableAnimations)
6. ใส่ Orb ใน ShellRoute ให้แสดงทุกหน้าหลัก ยกเว้นหน้ากล้องเต็มจอและแบบคัดกรอง
7. widget test: เปลี่ยนสถานะแล้ว semantics label เปลี่ยน, ปุ่มลัดพาไปหน้าถูกต้อง
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ปุ่มลัดทั้ง 4 ทำงานจริง
- [ ] กดค้างแล้วพูด "วิเคราะห์สี" เปิดหน้ากล้อง
- [ ] ปิดเน็ตแล้ว Orb แสดงสถานะ offline
- [ ] Orb มองเห็นชัดทั้ง 10 ธีม (accent ผ่าน 3:1 ตามตารางหัวข้อ 4)

---

### Phase 12: จับคู่สีเสื้อผ้า (Screen 07)

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 12: Fashion & Color Matching (ทำงานออฟไลน์ได้ทั้งหมด)
1. ใช้ AnalysisPipeline เดิมหาสีหลักของเสื้อผ้า (ผู้ใช้แตะจุด หรือหาสีเด่นในกรอบกลางด้วย k-means k=3 บนภาพที่ย่อขนาด)
2. FashionAdvisor ใน lib/features/fashion/application/: แนะนำสีที่เข้ากันด้วยกฎทฤษฎีสีบน LCh: สีกลาง (ขาว เทา ดำ กรมท่า เบจ), สีตรงข้าม (hue +180), สีใกล้เคียง (hue ±30), โทนเดียวกัน (เปลี่ยน lightness) แล้ว snap แต่ละคำแนะนำไปยังสีใน color_references ที่ใกล้ที่สุด
3. UI: สีเสื้อผ้าที่วัดได้ (ColorNameLabel) + การ์ด "ชุดสีที่เข้ากัน" 3–4 ชุด แต่ละชุดมีช่องสี ชื่อ ColorSym และเหตุผลสั้น ๆ
4. บันทึกลง fashion_analysis ผ่าน analysis_history
5. ลงทะเบียนเป็น FeatureModule พร้อมคำสั่ง Orb "จับคู่สีเสื้อ" / "match outfit"
6. unit test กฎแนะนำสี
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ถ่ายเสื้อจริงแล้วได้ชื่อสีและคำแนะนำ 3–4 ชุดที่มี ColorSym ครบ
- [ ] ใช้งานได้ตอนปิดเน็ต

---

### Phase 13: ผู้ช่วยสัญญาณไฟจราจร (Screen 08)

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 13: Traffic & Pedestrian Assistant (รุ่นแรกออฟไลน์ ผู้ใช้เล็งเป้าเอง)
1. หน้ากล้องที่มีกรอบเล็งเล็ก ๆ ให้ผู้ใช้เล็งที่ดวงไฟ
2. TrafficSignalClassifier: ในกรอบเล็ง หาพิกเซลที่สว่างและอิ่มตัวสูง แล้วจำแนกด้วยช่วง hue เป็น red / yellow / green / unknown พร้อม confidence ถ้าไม่ชัดให้ตอบ unknown (ห้ามเดา)
3. แสดงผลด้วย "ข้อความใหญ่ + รูปทรง + ตำแหน่ง" ไม่ใช้สีอย่างเดียว เช่น แดง = แปดเหลี่ยม "หยุด", เหลือง = สามเหลี่ยม "ระวัง", เขียว = วงกลม "ไปได้" และอ่านออกเสียง
4. แบนเนอร์ถาวรบนหน้า: "ใช้ประกอบการตัดสินใจเท่านั้น ต้องสังเกตสภาพแวดล้อมและสัญญาณจริงทุกครั้ง"
5. ส่วนเครื่องหมายทางเท้า: รุ่นแรกให้วิเคราะห์สีของขอบทางเท้า/เส้นที่เล็ง (เช่น ขาวแดง เหลือง) แล้วแสดงความหมายตามกฎจราจรไทยแบบข้อความ ระบุว่าเป็นข้อมูลอ้างอิง
6. บันทึกลง traffic_analysis และลงทะเบียน FeatureModule
7. unit test classifier ด้วยภาพสังเคราะห์ดวงไฟแดง เหลือง เขียว และภาพมืด (ต้องได้ unknown)
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] ทดสอบกับภาพไฟจราจรจริงหรือภาพบนจอคอมพิวเตอร์ อย่างน้อยสีละ 5 ภาพ บันทึกความแม่นยำ
- [ ] ภาพที่ไม่ชัดได้ผล "ไม่แน่ใจ" แทนการเดา

**ทำภายหลัง:** โมเดลตรวจจับไฟจราจรอัตโนมัติด้วย TFLite (เช่นโมเดลที่ฝึกบนชุดข้อมูลที่มีคลาส traffic light)

---

### Phase 14: วิเคราะห์ความสุกของผลไม้และสภาพเนื้อหมู (Screen 06)

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 14: Food Freshness & Ripeness (รุ่นแรก)
1. ผู้ใช้เลือกชนิดก่อน: มะม่วง กล้วย มะละกอ อะโวคาโด เนื้อหมู
2. ผลไม้ (ออฟไลน์): หาสัดส่วนสีของผิวในกรอบด้วย Lab/hue แล้วจัดระดับ "ยังไม่สุก / กำลังสุก / สุก / สุกมาก" ตามกฎสีของแต่ละชนิด เก็บกฎไว้ในไฟล์ assets/data/ripeness_rules.json เพื่อแก้ไขได้ง่าย แสดงคำอธิบายว่าตัดสินจากสีอะไรกี่เปอร์เซ็นต์ และระดับความมั่นใจ
3. เนื้อหมู: รุ่นแรกแสดงสีที่วัดได้ + รายการสิ่งที่ควรตรวจเอง (กลิ่น ความเหนียวเมือก วันหมดอายุ การเก็บรักษา) ถ้าเปิด Online AI ค่อยส่งให้ AI ประเมินใน Phase 16
4. ทุกผลต้องมี DisclaimerBanner: "ผลจากภาพไม่สามารถยืนยันความปลอดภัยของอาหารได้ หากสงสัยไม่ควรรับประทาน"
5. บันทึกลง food_analysis และลงทะเบียน FeatureModule
6. unit test กฎความสุกด้วยภาพสังเคราะห์ และ test ว่าผลทุกแบบมีข้อความเตือน
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] กล้วยเขียว กล้วยเหลือง กล้วยมีจุดดำ ได้ระดับต่างกัน
- [ ] ทุกหน้าผลอาหารมีคำเตือนความปลอดภัย

---

### Phase 15: ตัวชี้วัดการใช้งานและเวลาประมวลผล (ไม่ระบุตัวตน ปิดได้)

**เป้าหมาย:** เก็บข้อมูลจริงสำหรับประเมินโครงงาน เช่น เวลาวิเคราะห์ต่อครั้ง สัดส่วนออนไลน์/ออฟไลน์ จำนวนครั้งที่ใช้แต่ละฟีเจอร์ บนอุปกรณ์หลายรุ่น โดยไม่ส่งข้อมูลออกนอกเครื่อง

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 15: Metrics
1. lib/core/metrics/metrics_service.dart: ถ้า metricsEnabled = true ให้บันทึก
   - ai_processing_logs: feature, mode, duration_ms, success, error_code ทุกครั้งที่วิเคราะห์
   - usage_events: เปิดแอป, เปิดฟีเจอร์, ใช้ Orb, ใช้คำสั่งเสียง (สำเร็จ/ไม่สำเร็จ), เปลี่ยนโปรไฟล์
   ห้ามเก็บภาพ ข้อความที่พูด หรือข้อมูลระบุตัวตน
2. เก็บข้อมูลอุปกรณ์แบบหยาบเพื่อเทียบหลายเครื่อง: ระบบปฏิบัติการ, รุ่นเครื่อง, จำนวน RAM โดยประมาณ (ถ้าหาได้) เก็บครั้งเดียว
3. หน้า "สถิติการใช้งาน" ใน Settings: เวลาวิเคราะห์เฉลี่ย/มัธยฐาน/สูงสุดแยกตามฟีเจอร์และโหมด, จำนวนครั้งต่อฟีเจอร์, อัตราคำสั่งเสียงสำเร็จ
4. ปุ่ม "ส่งออก CSV" ผ่าน share sheet ของระบบ (ผู้ใช้เลือกเองว่าจะส่งไปที่ไหน) และปุ่มล้างสถิติ
5. ค่าเริ่มต้น: ถามผู้ใช้ครั้งแรกว่ายินยอมเก็บสถิติในเครื่องหรือไม่ ปิดได้ตลอดเวลา
6. unit test: ปิด metrics แล้วต้องไม่มีแถวใหม่
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] วิเคราะห์ 10 ครั้งแล้วหน้าสถิติแสดงเวลาเฉลี่ยได้
- [ ] ส่งออก CSV เปิดใน Google Sheets ได้
- [ ] ปิดสถิติแล้วไม่มีการบันทึกเพิ่ม

**ใช้กับการประเมินโครงงาน:** ติดตั้งแอปบนมือถือหลายรุ่นที่มีอยู่แล้ว (เครื่องเก่าและใหม่) ส่งออก CSV แล้วเทียบเวลาประมวลผลแบบออฟไลน์ในแต่ละเครื่อง ส่วนการเปรียบเทียบก่อน-หลังใช้แอป (เช่น ความถูกต้องและเวลาในการระบุสีของผู้เข้าร่วม) และแบบประเมินความพึงพอใจ ให้ทำนอกแอปด้วยแบบฟอร์มของตัวเอง แล้วรายงานตัวเลขตามที่วัดได้จริง ไม่ประมาณผลการประหยัดพลังงานล่วงหน้า

---

### Phase 16: Online AI และการสลับโหมดอัตโนมัติ (ทำเมื่อมี API key)

**เป้าหมาย:** เมื่อมีเน็ตและผู้ใช้อนุญาต ส่งภาพที่ย่อแล้วไปวิเคราะห์ที่ AI server ได้ผลละเอียดขึ้น ถ้าล้มเหลวกลับไปใช้ออฟไลน์อัตโนมัติ

**ทำเองก่อน:** เลือกผู้ให้บริการ Vision AI ที่มีโควตาให้ใช้ (เช่น Claude API ด้วยรุ่นที่เร็วและราคาต่ำอย่าง `claude-haiku-5-5`) ขอ API key และเตรียมบัญชี Cloudflare หรือ Firebase สำหรับ proxy **ห้ามใส่ API key ไว้ในแอป** เพราะถูกแกะออกจากไฟล์ APK ได้

**Prompt:**
```text
อ่าน CLAUDE.md ก่อน งาน Phase 16: Online AI + Offline Fallback
1. server/: สร้าง proxy เล็ก ๆ (Cloudflare Worker หรือ Firebase Function ตามที่ฉันเลือก: ____ ) endpoint POST /analyze รับภาพ JPEG ย่อขนาด (ด้านยาวไม่เกิน 768px) + feature (color/food/fashion/traffic) + language เรียก Vision AI แล้วบังคับตอบเป็น JSON schema เดียวกับ AnalysisResult: {labels, colors[{name_th,name_en,hex}], object_type, confidence 0-1, explanation} เก็บ API key ใน environment secret จำกัดขนาดคำขอ และ rate limit ต่อเครื่อง ตรวจเอกสารล่าสุดของผู้ให้บริการก่อนเขียนโค้ด
2. แอป: lib/core/api/online_ai_client.dart (timeout 8 วินาที), lib/core/ai/ai_mode_selector.dart ตัดสินโหมดจาก settings (online/offline/auto) + สถานะเน็ต (connectivity_plus) + ความยินยอม
3. ครั้งแรกที่จะส่งภาพ แสดงหน้าขอความยินยอมที่บอกชัดว่าภาพจะถูกส่งไปที่ไหนและไม่ถูกเก็บบน server ผู้ใช้ปฏิเสธได้และยังใช้ออฟไลน์ต่อ
4. การจัดการผิดพลาด: timeout / ไม่มีเน็ต / server error / JSON ผิดรูปแบบ → ใช้ผลออฟไลน์ แสดงป้าย "ผลออฟไลน์" และบันทึก error_code ใน ai_processing_logs
5. ค่าสี HEX/RGB ที่แสดงยังมาจากการวัดพิกเซลในเครื่องเสมอ ผล Online ใช้เสริมเรื่องชนิดวัตถุและคำอธิบาย
6. ฟีเจอร์ที่ไม่รองรับออฟไลน์ (เช่น ประเมินเนื้อหมูด้วย AI) แสดงข้อความแจ้งข้อจำกัดตาม OfflineSupport ของ module
7. token ของ proxy เก็บใน flutter_secure_storage
8. test: mock client ให้ timeout แล้วต้องได้ผลออฟไลน์
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] เปิดเน็ตได้ผลที่มีคำอธิบายจาก AI และป้าย "ออนไลน์"
- [ ] ปิดเน็ตกลางทางแล้วได้ผลออฟไลน์โดยไม่ค้าง
- [ ] ค้นในโค้ดแอปแล้วไม่พบ API key

---

### Phase 17: ทดสอบรวมและ build แอป

**Prompt:**
```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 7 ก่อน งาน Phase 17:
1. เขียน test ที่ยังขาดตามตาราง Test Case หัวข้อ 7 ใน PLAN.md (unit, widget, integration_test สำหรับ flow onboarding → วิเคราะห์สีจากภาพตัวอย่างใน assets → บันทึก → ดูประวัติ)
2. widget test ที่ render Dashboard, ผลวิเคราะห์, Settings ใน 10 ธีม × fontScale 1.0 และ 1.6 ต้องไม่ overflow
3. ตรวจ semantics label ของปุ่มหลักทุกปุ่ม (สำหรับ TalkBack/VoiceOver) และขนาดแตะอย่างน้อย 48 dp ด้วย accessibility guideline matchers ของ flutter_test
4. รัน python3 tools/contrast_check.py และ flutter test ทั้งหมด สรุปผลเป็นตาราง
5. ตั้งชื่อแอป ไอคอน แล้ว build APK แบบ release (flutter build apk --release) บอก path ของไฟล์
6. เขียน docs/TEST_REPORT.md สรุปผลทดสอบตามจริง รวมรายการที่ยังไม่ผ่านหรือยังไม่ได้ทดสอบ
```

**เกณฑ์ตรวจว่าเสร็จ:**
- [ ] `flutter test` ผ่านทั้งหมด และ `contrast_check.py` ผ่าน 260/260
- [ ] ติดตั้ง APK บนมือถืออีกเครื่องที่ไม่เคยติดตั้งแล้วใช้งานได้
- [ ] เปิด TalkBack แล้วใช้งานหน้าหลักได้

---

## 7. แผนทดสอบและ Test Case

| ประเภท | Test Case | ผลที่คาดหวัง |
|---|---|---|
| Functional | ถ่ายภาพกระดาษสีแดงล้วนแล้ววิเคราะห์ | ชื่อสีตระกูลแดง + HEX + RGB + ColorSym แสดงครบ |
| Functional | บันทึกผลแล้วเปิดประวัติ | พบรายการล่าสุดอยู่บนสุด |
| UI | ทุกหน้าที่ fontScale 1.6 | ไม่มี overflow, เลื่อนอ่านได้ |
| Camera | ปฏิเสธสิทธิ์กล้อง | มีคำอธิบาย ปุ่มไปตั้งค่า ยังใช้แกลเลอรีได้ |
| Camera | ภาพแนวนอนจากแกลเลอรี แตะมุมขวาบน | สีที่วัดตรงกับมุมขวาบนของภาพ |
| Voice | พูด "วิเคราะห์สี" (th) / "analyze color" (en) | เปิดหน้าวิเคราะห์สี |
| Voice | พูดคำที่ไม่ใช่คำสั่ง | Orb แจ้งว่าไม่เข้าใจ + แสดงคำสั่งที่ใช้ได้ |
| AI Accuracy | กระดาษสีมาตรฐาน 20 สี | บันทึกจำนวนที่ถูก (รายงานตามจริง) |
| AI Accuracy | ภาพไฟจราจรสีละ 5 ภาพ + ภาพมืด | ภาพชัดจำแนกถูก ภาพไม่ชัดได้ unknown |
| Offline | โหมดเครื่องบิน วิเคราะห์สี/เสื้อผ้า/จราจร/ผลไม้ | ทำงานได้ทั้งหมด Orb แสดง offline |
| Offline | ตัดเน็ตระหว่างรอ Online AI | ได้ผลออฟไลน์ภายในเวลา timeout พร้อมป้าย |
| Database | ลบรายการที่มีภาพ | แถวและไฟล์ภาพถูกลบ |
| Database | migrate จาก schemaVersion 1 → 2 (test) | ข้อมูลเดิมยังอยู่ |
| Accessibility | TalkBack/VoiceOver บน Dashboard | อ่านชื่อปุ่มทุกปุ่มได้ถูกต้อง |
| Accessibility | ทุกจุดที่แสดงชื่อสี | มี ColorSym คู่กัน |
| Performance | วิเคราะห์สีออฟไลน์ 20 ครั้งบนเครื่องเก่าและใหม่ | บันทึกเวลาเฉลี่ยจากหน้าสถิติ (รายงานตามจริง) |
| Vision Profile | สลับครบ 5 โปรไฟล์ | สี UI เปลี่ยนตามตารางหัวข้อ 4.3 |
| Dark/Light | สลับโหมดในแต่ละโปรไฟล์ | โปรไฟล์ไม่เปลี่ยน สีผลวิเคราะห์ไม่เปลี่ยน |
| Contrast | `contrast_check.py` + `contrast_test.dart` | 260/260 Pass |
| Navigation | deep link colorsense://history | เปิดหน้าประวัติ |
| Module Integration | เพิ่ม module ทดสอบ 1 ตัว | โผล่ในเมนู/Orb/router โดยไม่แก้ไฟล์อื่น |
| Regression | หลังเพิ่มฟีเจอร์ใหม่ รัน test ทั้งหมด | test เดิมผ่านทั้งหมด |
| ความปลอดภัยของข้อความ | หน้าผลคัดกรอง / อาหาร / จราจร | มีคำเตือนครบทุกครั้ง |

**เมื่อเพิ่มหน้าจอใหม่:** เพิ่ม test case ของหน้าจอนั้นในตารางนี้, เพิ่ม widget test ใน 10 ธีม, และรัน test ทั้งหมดเพื่อตรวจผลกระทบกับหน้าจอเดิม

---

## 8. Prompt สำหรับเพิ่มหน้าจอใหม่ในอนาคต (ใช้ซ้ำได้)

```text
อ่าน CLAUDE.md และ docs/PLAN.md หัวข้อ 2.2, 3, 5, 7 ก่อน
ฉันต้องการเพิ่มฟีเจอร์ใหม่ชื่อ <ชื่อ> ทำหน้าที่ <อธิบาย>
1. สร้าง lib/features/<name>/ แบ่ง presentation / application / data
2. implement FeatureModule: group, routes, orbCommands (th/en), offlineSupport, showOnDashboard (ถ้าไม่ใช่ฟีเจอร์หลักให้เป็น false)
3. ลงทะเบียนใน feature_list.dart บรรทัดเดียว
4. ใช้ component กลางและ ColorTokens เท่านั้น ถ้าแสดงชื่อสีต้องใช้ ColorNameLabel
5. ถ้าต้องเก็บผล ให้สร้างตารางรายละเอียดที่อ้าง analysis_history.id เพิ่ม schemaVersion และเขียน migration + test
6. เพิ่มข้อความใน ARB ทั้งสองภาษา
7. เพิ่ม test case ในหัวข้อ 7 ของ PLAN.md, widget test ใน 10 ธีม และรัน flutter test ทั้งหมด
```
