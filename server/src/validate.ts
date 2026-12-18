/** ตรวจคำขอและผลจาก AI (ไม่มี dependency ภายนอก ทดสอบแยกได้) */

export const FEATURES = ["color", "food", "fashion", "traffic"] as const;
export type Feature = (typeof FEATURES)[number];

export const LANGUAGES = ["th", "en"] as const;
export type Language = (typeof LANGUAGES)[number];

/** ด้านยาวสูงสุดของภาพที่รับ (แอปย่อภาพก่อนส่ง) */
export const MAX_SIDE = 768;

/** ขนาดภาพ JPEG สูงสุดหลังถอด base64 */
export const MAX_IMAGE_BYTES = 600 * 1024;

/** ขนาด body สูงสุด (base64 ใหญ่กว่าข้อมูลจริงราว 4/3 + ฟิลด์อื่น) */
export const MAX_BODY_BYTES = Math.ceil((MAX_IMAGE_BYTES * 4) / 3) + 4096;

export interface AnalyzeRequest {
  imageBase64: string;
  feature: Feature;
  language: Language;
}

export class RequestError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
  ) {
    super(code);
  }
}

/** แปลง body JSON เป็นคำขอที่ผ่านการตรวจแล้ว */
export function parseAnalyzeBody(body: unknown): AnalyzeRequest {
  if (typeof body !== "object" || body === null) {
    throw new RequestError(400, "bad_request");
  }
  const b = body as Record<string, unknown>;
  const feature = b.feature;
  const language = b.language;
  const image = b.image;
  if (!FEATURES.includes(feature as Feature)) {
    throw new RequestError(400, "bad_feature");
  }
  if (!LANGUAGES.includes(language as Language)) {
    throw new RequestError(400, "bad_language");
  }
  if (typeof image !== "string" || image.length === 0) {
    throw new RequestError(400, "bad_image");
  }
  return {
    imageBase64: image,
    feature: feature as Feature,
    language: language as Language,
  };
}

export function base64ToBytes(b64: string): Uint8Array {
  let bin: string;
  try {
    bin = atob(b64);
  } catch {
    throw new RequestError(400, "bad_image");
  }
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

/**
 * อ่านขนาดภาพจากหัว JPEG (marker SOF) โดยไม่ถอดรหัสภาพ
 * คืน null ถ้าไม่ใช่ JPEG ที่อ่านได้
 */
export function jpegSize(bytes: Uint8Array): { width: number; height: number } | null {
  if (bytes.length < 4 || bytes[0] !== 0xff || bytes[1] !== 0xd8) return null;
  let i = 2;
  while (i + 9 < bytes.length) {
    if (bytes[i] !== 0xff) return null;
    const marker = bytes[i + 1];
    // marker ที่ไม่มีความยาวตามหลัง
    if (marker === 0xd8 || marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      i += 2;
      continue;
    }
    if (marker === 0xff) {
      i += 1;
      continue;
    }
    const length = (bytes[i + 2] << 8) | bytes[i + 3];
    const isSof =
      marker >= 0xc0 && marker <= 0xcf && marker !== 0xc4 && marker !== 0xc8 && marker !== 0xcc;
    if (isSof) {
      const height = (bytes[i + 5] << 8) | bytes[i + 6];
      const width = (bytes[i + 7] << 8) | bytes[i + 8];
      return { width, height };
    }
    if (length < 2) return null;
    i += 2 + length;
  }
  return null;
}

/** ตรวจภาพ: เป็น JPEG ขนาดไม่เกินกำหนด */
export function checkImage(bytes: Uint8Array): void {
  if (bytes.length > MAX_IMAGE_BYTES) throw new RequestError(413, "image_too_large");
  const size = jpegSize(bytes);
  if (size === null) throw new RequestError(415, "not_jpeg");
  if (size.width < 1 || size.height < 1) throw new RequestError(400, "bad_image");
  if (Math.max(size.width, size.height) > MAX_SIDE) {
    throw new RequestError(413, "image_too_large");
  }
}

/** id เครื่องที่แอปสุ่มขึ้นเอง (UUID) ใช้เป็น key ของ rate limit เท่านั้น */
export function isDeviceId(v: string | null): v is string {
  return v !== null && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v);
}

/** เทียบ token แบบใช้เวลาคงที่ */
export function tokenMatches(given: string, allowed: string[]): boolean {
  let ok = false;
  for (const t of allowed) {
    if (t.length === 0) continue;
    let diff = given.length ^ t.length;
    for (let i = 0; i < Math.max(given.length, t.length); i++) {
      diff |= (given.charCodeAt(i) || 0) ^ (t.charCodeAt(i) || 0);
    }
    if (diff === 0) ok = true;
  }
  return ok;
}

export interface AiColor {
  name_th: string;
  name_en: string;
  hex: string;
}

/** รูปแบบผลเดียวกับ AnalysisResult ฝั่งแอป */
export interface AiResult {
  labels: string[];
  colors: AiColor[];
  object_type: string;
  confidence: number;
  explanation: string;
}

/** JSON schema สำหรับ structured outputs (ไม่ใช้ minimum/maximum เพราะ API ไม่รองรับ) */
export const RESULT_SCHEMA = {
  type: "object",
  properties: {
    labels: { type: "array", items: { type: "string" } },
    colors: {
      type: "array",
      items: {
        type: "object",
        properties: {
          name_th: { type: "string" },
          name_en: { type: "string" },
          hex: { type: "string" },
        },
        required: ["name_th", "name_en", "hex"],
        additionalProperties: false,
      },
    },
    object_type: { type: "string" },
    confidence: { type: "number" },
    explanation: { type: "string" },
  },
  required: ["labels", "colors", "object_type", "confidence", "explanation"],
  additionalProperties: false,
} as const;

const clip = (s: string, n: number) => (s.length > n ? s.slice(0, n) : s);

/** ตรวจและจัดรูปผลจาก AI อีกชั้น (ค่าที่ schema บังคับไม่ได้ เช่น ช่วง confidence และรูปแบบ hex) */
export function normalizeResult(raw: unknown): AiResult {
  if (typeof raw !== "object" || raw === null) throw new RequestError(502, "bad_ai_output");
  const r = raw as Record<string, unknown>;
  const str = (v: unknown) => (typeof v === "string" ? v.trim() : null);
  const labels = Array.isArray(r.labels) ? r.labels : null;
  const colors = Array.isArray(r.colors) ? r.colors : null;
  const objectType = str(r.object_type);
  const explanation = str(r.explanation);
  const confidence = typeof r.confidence === "number" ? r.confidence : NaN;
  if (!labels || !colors || objectType === null || explanation === null || Number.isNaN(confidence)) {
    throw new RequestError(502, "bad_ai_output");
  }
  return {
    labels: labels
      .map(str)
      .filter((v): v is string => !!v)
      .slice(0, 8)
      .map((v) => clip(v, 60)),
    colors: colors
      .map((c) => {
        const o = (c ?? {}) as Record<string, unknown>;
        const hex = str(o.hex)?.toUpperCase() ?? "";
        const nameTh = str(o.name_th);
        const nameEn = str(o.name_en);
        if (!nameTh || !nameEn || !/^#[0-9A-F]{6}$/.test(hex)) return null;
        return { name_th: clip(nameTh, 40), name_en: clip(nameEn, 40), hex };
      })
      .filter((c): c is AiColor => c !== null)
      .slice(0, 5),
    object_type: clip(objectType, 80),
    confidence: Math.min(1, Math.max(0, confidence)),
    explanation: clip(explanation, 600),
  };
}
