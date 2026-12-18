import { describe, expect, it } from "vitest";

import {
  RequestError,
  checkImage,
  isDeviceId,
  jpegSize,
  normalizeResult,
  parseAnalyzeBody,
  tokenMatches,
} from "../src/validate";

/** หัว JPEG ขั้นต่ำ: SOI + APP0 สั้น ๆ + SOF0 ที่บอกขนาด */
function fakeJpeg(width: number, height: number): Uint8Array {
  return new Uint8Array([
    0xff, 0xd8,
    0xff, 0xe0, 0x00, 0x04, 0x00, 0x00,
    0xff, 0xc0, 0x00, 0x11, 0x08,
    height >> 8, height & 0xff, width >> 8, width & 0xff,
    0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  ]);
}

const code = (f: () => unknown) => {
  try {
    f();
  } catch (e) {
    return (e as RequestError).code;
  }
  return null;
};

describe("parseAnalyzeBody", () => {
  it("รับเฉพาะ feature และ language ที่กำหนด", () => {
    expect(parseAnalyzeBody({ image: "AA==", feature: "food", language: "th" }).feature).toBe("food");
    expect(code(() => parseAnalyzeBody({ image: "AA==", feature: "x", language: "th" }))).toBe("bad_feature");
    expect(code(() => parseAnalyzeBody({ image: "AA==", feature: "color", language: "fr" }))).toBe("bad_language");
    expect(code(() => parseAnalyzeBody({ feature: "color", language: "th" }))).toBe("bad_image");
  });
});

describe("ภาพ", () => {
  it("อ่านขนาดจากหัว JPEG", () => {
    expect(jpegSize(fakeJpeg(768, 512))).toEqual({ width: 768, height: 512 });
    expect(jpegSize(new Uint8Array([0x89, 0x50, 0x4e, 0x47]))).toBeNull();
  });

  it("ด้านยาวเกิน 768 หรือไม่ใช่ JPEG ถูกปฏิเสธ", () => {
    expect(code(() => checkImage(fakeJpeg(768, 768)))).toBeNull();
    expect(code(() => checkImage(fakeJpeg(1024, 300)))).toBe("image_too_large");
    expect(code(() => checkImage(new Uint8Array([1, 2, 3, 4])))).toBe("not_jpeg");
  });
});

describe("ยืนยันตัวและ rate limit key", () => {
  it("token ต้องตรงทั้งหมด", () => {
    expect(tokenMatches("abc", ["xyz", "abc"])).toBe(true);
    expect(tokenMatches("ab", ["abc"])).toBe(false);
    expect(tokenMatches("", [""])).toBe(false);
  });

  it("device id ต้องเป็น UUID", () => {
    expect(isDeviceId("3f2b8c1e-9a4d-4e2f-8b1a-0c9d7e6f5a4b")).toBe(true);
    expect(isDeviceId("192.168.1.1")).toBe(false);
    expect(isDeviceId(null)).toBe(false);
  });
});

describe("normalizeResult", () => {
  it("บีบ confidence ให้อยู่ใน 0..1 และทิ้งสีที่ hex ผิด", () => {
    const r = normalizeResult({
      labels: ["shirt"],
      colors: [
        { name_th: "แดง", name_en: "Red", hex: "#ff0000" },
        { name_th: "?", name_en: "?", hex: "red" },
      ],
      object_type: "shirt",
      confidence: 1.4,
      explanation: "A red shirt.",
    });
    expect(r.confidence).toBe(1);
    expect(r.colors).toEqual([{ name_th: "แดง", name_en: "Red", hex: "#FF0000" }]);
  });

  it("ขาดฟิลด์ = bad_ai_output", () => {
    expect(code(() => normalizeResult({ labels: [] }))).toBe("bad_ai_output");
  });
});
