/**
 * ColorSense AI proxy (Cloudflare Worker)
 *
 * POST /analyze  { image: <JPEG base64>, feature, language }
 * ส่งภาพที่แอปย่อแล้วไปให้ Claude วิเคราะห์ แล้วคืนผลเป็น JSON รูปแบบเดียวกับ AnalysisResult
 *
 * - API key ของ Anthropic อยู่ใน secret ANTHROPIC_API_KEY เท่านั้น (ไม่อยู่ในแอป)
 * - แอปยืนยันตัวด้วย token ของ proxy (secret APP_TOKENS คั่นด้วยจุลภาค เปลี่ยนได้โดยไม่แตะ API key)
 * - rate limit ต่อเครื่องด้วย X-Device-Id (UUID ที่แอปสุ่มเอง ไม่ใช่ข้อมูลระบุตัวตน)
 * - ไม่เก็บภาพ ไม่ log ภาพหรือผล: ภาพอยู่ในหน่วยความจำระหว่างคำขอเท่านั้น
 */
import Anthropic from "@anthropic-ai/sdk";

import {
  type AnalyzeRequest,
  type Feature,
  MAX_BODY_BYTES,
  RESULT_SCHEMA,
  RequestError,
  base64ToBytes,
  checkImage,
  isDeviceId,
  normalizeResult,
  parseAnalyzeBody,
  tokenMatches,
} from "./validate";

export interface Env {
  ANTHROPIC_API_KEY: string;
  APP_TOKENS: string;
  DEVICE_LIMITER: RateLimit;
  /** ไม่บังคับ: เปลี่ยนรุ่นได้โดยไม่แก้โค้ด */
  MODEL?: string;
}

interface RateLimit {
  limit(options: { key: string }): Promise<{ success: boolean }>;
}

const DEFAULT_MODEL = "claude-haiku-5-5";

/** แอปรอ 8 วินาที: ให้ proxy ตัดก่อนเพื่อคืน error ที่อ่านได้ */
const UPSTREAM_TIMEOUT_MS = 7000;

const FEATURE_TASK: Record<Feature, string> = {
  color:
    "Identify the main object in the photo and its main colors, for a person with color vision deficiency.",
  fashion:
    "Identify the clothing item(s) in the photo, their main colors and the fabric pattern if any, and say briefly what colors would go well with them.",
  food:
    "Identify the food in the photo and describe visible signs of ripeness or freshness (color, spots, surface). You cannot confirm that food is safe to eat: never say it is safe; if anything looks doubtful, advise not to eat it.",
  traffic:
    "Identify any traffic light or pedestrian signal and which lamp appears lit, or curb markings. Describe only what is visible; never tell the user to cross or to go. If unclear, say it is unclear.",
};

function systemPrompt(req: AnalyzeRequest): string {
  const lang = req.language === "th" ? "Thai" : "English";
  return [
    "You analyze one photo for ColorSense AI, an accessibility app for people with color vision deficiency.",
    FEATURE_TASK[req.feature],
    `Write labels, object_type and explanation in ${lang}. Keep explanation under 3 short sentences.`,
    "colors: up to 5 main colors, each with a Thai name, an English name and an approximate hex code like #RRGGBB.",
    "confidence: a number from 0 to 1 for how sure you are about object_type.",
    "If the photo is unclear, say so and use a low confidence instead of guessing.",
  ].join("\n");
}

const json = (status: number, body: unknown, extra: Record<string, string> = {}) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", ...extra },
  });

const error = (status: number, code: string) => json(status, { error: code });

async function readBody(request: Request): Promise<unknown> {
  const declared = Number(request.headers.get("content-length") ?? "0");
  if (declared > MAX_BODY_BYTES) throw new RequestError(413, "body_too_large");
  if (!request.headers.get("content-type")?.startsWith("application/json")) {
    throw new RequestError(415, "json_required");
  }
  // อ่านจริงแล้วตรวจอีกครั้ง เผื่อไม่มี content-length
  const text = await request.text();
  if (text.length > MAX_BODY_BYTES) throw new RequestError(413, "body_too_large");
  try {
    return JSON.parse(text);
  } catch {
    throw new RequestError(400, "bad_json");
  }
}

async function analyze(env: Env, req: AnalyzeRequest) {
  const client = new Anthropic({
    apiKey: env.ANTHROPIC_API_KEY,
    timeout: UPSTREAM_TIMEOUT_MS,
    maxRetries: 0,
  });
  let message: Anthropic.Message;
  try {
    message = await client.messages.create({
      model: env.MODEL || DEFAULT_MODEL,
      max_tokens: 4096,
      system: systemPrompt(req),
      // งานสั้น: effort ต่ำเพื่อให้ตอบทันเวลา
      output_config: {
        effort: "low",
        format: { type: "json_schema", schema: RESULT_SCHEMA },
      },
      messages: [
        {
          role: "user",
          content: [
            {
              type: "image",
              source: { type: "base64", media_type: "image/jpeg", data: req.imageBase64 },
            },
            { type: "text", text: `Analyze this photo for the "${req.feature}" feature.` },
          ],
        },
      ],
    } as Anthropic.MessageCreateParamsNonStreaming);
  } catch (e) {
    if (e instanceof Anthropic.APIConnectionTimeoutError) throw new RequestError(504, "upstream_timeout");
    if (e instanceof Anthropic.RateLimitError) throw new RequestError(503, "upstream_busy");
    if (e instanceof Anthropic.BadRequestError) throw new RequestError(502, "upstream_rejected");
    if (e instanceof Anthropic.APIError) throw new RequestError(502, "upstream_error");
    throw new RequestError(502, "upstream_error");
  }

  if (message.stop_reason === "refusal") throw new RequestError(422, "refused");
  if (message.stop_reason === "max_tokens") throw new RequestError(502, "bad_ai_output");
  const text = message.content.find((b) => b.type === "text");
  if (!text || text.type !== "text") throw new RequestError(502, "bad_ai_output");
  let parsed: unknown;
  try {
    parsed = JSON.parse(text.text);
  } catch {
    throw new RequestError(502, "bad_ai_output");
  }
  return normalizeResult(parsed);
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname !== "/analyze") return error(404, "not_found");
    if (request.method !== "POST") return error(405, "method_not_allowed");

    try {
      const auth = request.headers.get("authorization") ?? "";
      const token = auth.startsWith("Bearer ") ? auth.slice(7) : "";
      const allowed = (env.APP_TOKENS ?? "").split(",").map((t) => t.trim());
      if (!token || !tokenMatches(token, allowed)) throw new RequestError(401, "unauthorized");

      const deviceId = request.headers.get("x-device-id");
      if (!isDeviceId(deviceId)) throw new RequestError(400, "bad_device_id");
      const { success } = await env.DEVICE_LIMITER.limit({ key: deviceId.toLowerCase() });
      if (!success) return json(429, { error: "rate_limited" }, { "retry-after": "60" });

      const req = parseAnalyzeBody(await readBody(request));
      checkImage(base64ToBytes(req.imageBase64));

      const result = await analyze(env, req);
      return json(200, result);
    } catch (e) {
      if (e instanceof RequestError) return error(e.status, e.code);
      return error(500, "internal_error");
    }
  },
};
