# ColorSense AI proxy (Cloudflare Worker)

Proxy ตัวเล็กระหว่างแอปกับ Claude API ทำหน้าที่ถือ API key ไว้ฝั่ง server เพื่อไม่ให้ key อยู่ในไฟล์ APK

## Endpoint

`POST /analyze`

| ส่วน | ค่า |
|---|---|
| Header `Authorization` | `Bearer <token ของ proxy>` (หนึ่งในค่าของ secret `APP_TOKENS`) |
| Header `X-Device-Id` | UUID ที่แอปสุ่มเองครั้งแรก ใช้เป็น key ของ rate limit เท่านั้น |
| Body (JSON) | `{"image": "<JPEG base64>", "feature": "color\|food\|fashion\|traffic", "language": "th\|en"}` |

ข้อจำกัดของคำขอ:

- ภาพต้องเป็น JPEG ด้านยาวไม่เกิน 768px และไม่เกิน 600 KB (ตรวจจากหัวไฟล์ JPEG)
- rate limit 10 คำขอต่อ 60 วินาทีต่อเครื่อง (`DEVICE_LIMITER` ใน `wrangler.jsonc`)
- proxy ตัดการรอ Claude ที่ 7 วินาที (แอปรอ 8 วินาที)

ผลสำเร็จ (200) มีรูปแบบเดียวกับ AnalysisResult ฝั่งแอป:

```json
{
  "labels": ["เสื้อยืด"],
  "colors": [{ "name_th": "แดง", "name_en": "Red", "hex": "#C0392B" }],
  "object_type": "เสื้อยืดคอกลม",
  "confidence": 0.86,
  "explanation": "เสื้อยืดสีแดงเข้ม ..."
}
```

ผิดพลาด: `{"error": "<code>"}` เช่น `unauthorized` (401), `rate_limited` (429), `image_too_large` (413), `not_jpeg` (415), `refused` (422), `upstream_timeout` (504), `upstream_error` / `bad_ai_output` (502)

## ความเป็นส่วนตัว

- ไม่เก็บภาพหรือผลบน proxy (ไม่มี KV/R2/D1 และไม่ log body) ภาพอยู่ในหน่วยความจำระหว่างคำขอเท่านั้น
- ภาพถูกส่งต่อให้ Claude API ของ Anthropic เพื่อวิเคราะห์ ตามนโยบายข้อมูลของ Anthropic
- `X-Device-Id` เป็นค่าสุ่ม ไม่ผูกกับตัวตนหรือข้อมูลเครื่อง

## Deploy

ต้องมี Node.js 20+ และบัญชี Cloudflare

```powershell
cd server
npm install
npx wrangler login
npx wrangler secret put ANTHROPIC_API_KEY
npx wrangler secret put APP_TOKENS
npm run typecheck
npm test
npx wrangler deploy
```

- `ANTHROPIC_API_KEY`: สร้างที่ Claude Console (ห้ามใส่ในแอปหรือ commit ลง git)
- `APP_TOKENS`: สุ่มสตริงยาว ๆ เอง (เช่น 32 ตัวขึ้นไป) ใส่ได้หลายค่าคั่นด้วยจุลภาค เพื่อเปลี่ยน token ใหม่โดยไม่ตัดเครื่องเก่าทันที
- รุ่นที่ใช้: `claude-haiku-5-5` (เปลี่ยนได้ด้วย var `MODEL`)

## เชื่อมกับแอป

ส่ง URL และ token ตอน build แอป แอปจะเก็บ token ลง secure storage ในครั้งแรกที่เปิด:

```powershell
flutter run --dart-define=CS_AI_ENDPOINT=https://colorsense-ai-proxy.<subdomain>.workers.dev --dart-define=CS_AI_TOKEN=<token>
```

token ของ proxy ไม่ใช่ API key: ถ้าหลุดก็เปลี่ยนใน `APP_TOKENS` ได้ทันที และยังถูกจำกัดด้วย rate limit ต่อเครื่อง
