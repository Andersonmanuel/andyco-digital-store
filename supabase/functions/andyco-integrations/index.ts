const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").replace(/\/$/, "");
function readDefaultKey(secretName: string): string {
  try {
    const raw = Deno.env.get(secretName) ?? "{}";
    const keys = JSON.parse(raw);
    return typeof keys?.default === "string" ? keys.default : "";
  } catch {
    return "";
  }
}
const SERVICE_KEY = readDefaultKey("SUPABASE_SECRET_KEYS") || Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
const ANON_KEY = readDefaultKey("SUPABASE_PUBLISHABLE_KEYS") || Deno.env.get("SUPABASE_ANON_KEY") || "";
const APP_ORIGIN = Deno.env.get("APP_ORIGIN") ?? "https://andyco-digital-store.onrender.com";
const GEMINI_KEY = Deno.env.get("GEMINI_API_KEY") ?? "";
const GEMINI_MODEL = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.8-flash";
const WA_TOKEN = Deno.env.get("WHATSAPP_ACCESS_TOKEN") ?? "";
const WA_PHONE_ID = Deno.env.get("WHATSAPP_PHONE_NUMBER_ID") ?? "";
const WA_VERIFY_TOKEN = Deno.env.get("WHATSAPP_VERIFY_TOKEN") ?? "";
const META_APP_SECRET = Deno.env.get("META_APP_SECRET") ?? "";
const META_TOKEN = Deno.env.get("META_ACCESS_TOKEN") ?? "";
const META_ACCOUNT = (Deno.env.get("META_AD_ACCOUNT_ID") ?? "").replace(/^act_/, "");
const GRAPH_VERSION = Deno.env.get("META_GRAPH_API_VERSION") ?? "v27.0";
const enc = new TextEncoder();

function json(body: unknown, status = 200, headers: HeadersInit = {}) {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json", ...headers } });
}
function cors(origin: string | null) {
  const allowed = origin === APP_ORIGIN ? origin : APP_ORIGIN;
  return {
    "Access-Control-Allow-Origin": allowed,
    "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-hub-signature-256",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Vary": "Origin",
  };
}
async function adminFetch(path: string, init: RequestInit = {}) {
  if (!SUPABASE_URL || !SERVICE_KEY) throw new Error("SUPABASE_SERVICE_ROLE_KEY_NOT_CONFIGURED");
  return await fetch(SUPABASE_URL + "/rest/v1/" + path, {
    ...init,
    headers: {
      "apikey": SERVICE_KEY,
      "Authorization": "Bearer " + SERVICE_KEY,
      "Content-Type": "application/json",
      ...(init.headers ?? {}),
    },
  });
}
async function authenticateOwner(req: Request) {
  const auth = req.headers.get("Authorization") ?? "";
  const token = auth.replace(/^Bearer\s+/i, "");
  if (!token) throw new Error("AUTH_REQUIRED");
  const userRes = await fetch(SUPABASE_URL + "/auth/v1/user", {
    headers: { "apikey": ANON_KEY || SERVICE_KEY, "Authorization": "Bearer " + token },
  });
  if (!userRes.ok) throw new Error("SESSION_INVALID");
  const user = await userRes.json();
  if (!user?.id) throw new Error("SESSION_INVALID");

  const membershipRes = await adminFetch("and_workspace_members?user_id=eq." + encodeURIComponent(user.id) + "&select=workspace_id,role&limit=1");
  const memberships = await membershipRes.json();
  if (!membershipRes.ok || !memberships?.length || !["owner", "admin"].includes(memberships[0].role)) {
    throw new Error("WORKSPACE_OWNER_REQUIRED");
  }
  const adminRes = await adminFetch("and_platform_admins?user_id=eq." + encodeURIComponent(user.id) + "&enabled=eq.true&select=user_id&limit=1");
  const admins = await adminRes.json();
  const isPlatformAdmin = adminRes.ok && !!admins?.length;
  return { userId: user.id as string, workspaceId: memberships[0].workspace_id as string, accessToken: token, isPlatformAdmin };
}
async function consumeCredit(session: { accessToken: string }, action: string) {
  const r = await fetch(SUPABASE_URL + "/rest/v1/rpc/consume_my_credits", {
    method: "POST",
    headers: { "apikey": ANON_KEY || SERVICE_KEY, "Authorization": "Bearer " + session.accessToken, "Content-Type": "application/json" },
    body: JSON.stringify({ p_action_code: action, p_credits: 1 }),
  });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data.message || data.details || "CREDIT_CONSUMPTION_FAILED");
  return data;
}
async function callGemini(prompt: string) {
  if (!GEMINI_KEY) throw new Error("GEMINI_API_KEY_NOT_CONFIGURED");
  const r = await fetch("https://generativelanguage.googleapis.com/v1beta/interactions", {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-goog-api-key": GEMINI_KEY },
    body: JSON.stringify({
      model: GEMINI_MODEL,
      store: false,
      input: [{ type: "user_input", content: prompt }],
    }),
  });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data?.error?.message || "GEMINI_HTTP_" + r.status);
  const stepText = (data.steps ?? [])
    .filter((step: any) => step?.type === "model_output")
    .flatMap((step: any) => step?.content ?? [])
    .filter((part: any) => part?.type === "text")
    .map((part: any) => part.text ?? "")
    .join("\n").trim();
  const fallback = data.output_text ?? data.output?.map?.((x: any) => x.text ?? "").join("\n") ?? "";
  const text = stepText || fallback;
  if (data.status === "in_progress") throw new Error("GEMINI_RESPONSE_PENDING");
  if (!text) throw new Error("GEMINI_EMPTY_RESPONSE");
  return { text, model: data.model ?? GEMINI_MODEL, usage: data.usage ?? null };
}
function requirePlatformAdmin(session: { isPlatformAdmin?: boolean }) {
  if (!session.isPlatformAdmin) throw new Error("PLATFORM_ADMIN_REQUIRED");
}
function missing(names: string[], values: Record<string, string>) {
  return names.filter((name) => !values[name]);
}
async function whatsappStatus() {
  const needs = missing(["WHATSAPP_ACCESS_TOKEN", "WHATSAPP_PHONE_NUMBER_ID"], { WHATSAPP_ACCESS_TOKEN: WA_TOKEN, WHATSAPP_PHONE_NUMBER_ID: WA_PHONE_ID });
  if (needs.length) return { configured: false, missing: needs };
  const url = new URL("https://graph.facebook.com/" + GRAPH_VERSION + "/" + encodeURIComponent(WA_PHONE_ID));
  url.searchParams.set("fields", "display_phone_number,verified_name,quality_rating");
  const r = await fetch(url, { headers: { Authorization: "Bearer " + WA_TOKEN } });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data?.error?.message || "WHATSAPP_HTTP_" + r.status);
  return { configured: true, phone: data, webhookUrl: SUPABASE_URL + "/functions/v1/andyco-integrations" };
}
async function sendWhatsAppTest(body: any) {
  const needs = missing(["WHATSAPP_ACCESS_TOKEN", "WHATSAPP_PHONE_NUMBER_ID"], { WHATSAPP_ACCESS_TOKEN: WA_TOKEN, WHATSAPP_PHONE_NUMBER_ID: WA_PHONE_ID });
  if (needs.length) throw new Error("MISSING_SECRETS:" + needs.join(","));
  if (body.consentConfirmed !== true) throw new Error("RECIPIENT_CONSENT_REQUIRED");
  const to = String(body.to ?? "").replace(/[^\d]/g, "");
  const templateName = String(body.templateName ?? "").trim();
  const languageCode = String(body.languageCode ?? "es_PE").trim();
  if (to.length < 8 || to.length > 15 || !templateName || !/^[a-zA-Z0-9_]+$/.test(templateName)) {
    throw new Error("INVALID_WHATSAPP_TEST_INPUT");
  }
  const r = await fetch("https://graph.facebook.com/" + GRAPH_VERSION + "/" + encodeURIComponent(WA_PHONE_ID) + "/messages", {
    method: "POST",
    headers: { Authorization: "Bearer " + WA_TOKEN, "Content-Type": "application/json" },
    body: JSON.stringify({
      messaging_product: "whatsapp",
      recipient_type: "individual",
      to,
      type: "template",
      template: { name: templateName, language: { code: languageCode } },
    }),
  });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data?.error?.message || "WHATSAPP_SEND_HTTP_" + r.status);
  return { messageId: data?.messages?.[0]?.id ?? null, recipient: to };
}
async function metaStatus() {
  const needs = missing(["META_ACCESS_TOKEN", "META_AD_ACCOUNT_ID"], { META_ACCESS_TOKEN: META_TOKEN, META_AD_ACCOUNT_ID: META_ACCOUNT });
  if (needs.length) return { configured: false, missing: needs };
  const url = new URL("https://graph.facebook.com/" + GRAPH_VERSION + "/act_" + encodeURIComponent(META_ACCOUNT));
  url.searchParams.set("fields", "name,currency,account_status");
  const r = await fetch(url, { headers: { Authorization: "Bearer " + META_TOKEN } });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data?.error?.message || "META_HTTP_" + r.status);
  return { configured: true, account: data, apiVersion: GRAPH_VERSION };
}
async function metaInsights() {
  const status = await metaStatus();
  if (!status.configured) return status;
  const url = new URL("https://graph.facebook.com/" + GRAPH_VERSION + "/act_" + encodeURIComponent(META_ACCOUNT) + "/insights");
  url.searchParams.set("fields", "impressions,clicks,spend,ctr,cpc,reach");
  url.searchParams.set("date_preset", "last_7d");
  const r = await fetch(url, { headers: { Authorization: "Bearer " + META_TOKEN } });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data?.error?.message || "META_INSIGHTS_HTTP_" + r.status);
  return { configured: true, account: status.account, apiVersion: GRAPH_VERSION, insights: data?.data?.[0] ?? null };
}
function safeEqual(a: string, b: string) {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}
async function verifyMetaSignature(raw: string, signature: string) {
  if (!META_APP_SECRET || !signature.startsWith("sha256=")) return false;
  const key = await crypto.subtle.importKey("raw", enc.encode(META_APP_SECRET), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const digest = new Uint8Array(await crypto.subtle.sign("HMAC", key, enc.encode(raw)));
  const expected = "sha256=" + Array.from(digest).map((b) => b.toString(16).padStart(2, "0")).join("");
  return safeEqual(expected, signature.toLowerCase());
}
async function webhookWorkspaceId() {
  const adminsRes = await adminFetch("and_platform_admins?enabled=eq.true&select=user_id&limit=1");
  const admins = await adminsRes.json();
  if (!adminsRes.ok || !admins?.length) throw new Error("PLATFORM_ADMIN_NOT_CONFIGURED");
  const memberRes = await adminFetch("and_workspace_members?user_id=eq." + encodeURIComponent(admins[0].user_id) + "&role=eq.owner&select=workspace_id&limit=1");
  const members = await memberRes.json();
  if (!memberRes.ok || !members?.length) throw new Error("PLATFORM_WORKSPACE_NOT_FOUND");
  return members[0].workspace_id as string;
}
async function receiveWhatsAppWebhook(req: Request) {
  const signature = req.headers.get("x-hub-signature-256") ?? "";
  const raw = await req.text();
  if (!(await verifyMetaSignature(raw, signature))) return json({ error: "INVALID_WEBHOOK_SIGNATURE" }, 401);
  const event = JSON.parse(raw);
  const workspaceId = await webhookWorkspaceId();
  const rows: any[] = [];
  for (const entry of event.entry ?? []) {
    for (const change of entry.changes ?? []) {
      const value = change.value ?? {};
      for (const message of value.messages ?? []) {
        const contact = (value.contacts ?? []).find((c: any) => c.wa_id === message.from);
        rows.push({
          workspace_id: workspaceId,
          provider: "whatsapp",
          event_type: "message",
          external_event_id: message.id ?? null,
          payload: {
            from: message.from ?? "",
            profileName: contact?.profile?.name ?? "",
            messageType: message.type ?? "unknown",
            text: message.text?.body ?? "",
            timestamp: message.timestamp ?? "",
            phoneNumberId: value.metadata?.phone_number_id ?? "",
          },
        });
      }
      for (const status of value.statuses ?? []) {
        rows.push({
          workspace_id: workspaceId,
          provider: "whatsapp",
          event_type: "message_status",
          external_event_id: (status.id ?? "status") + ":" + (status.status ?? "unknown") + ":" + (status.timestamp ?? ""),
          payload: { recipientId: status.recipient_id ?? "", status: status.status ?? "", timestamp: status.timestamp ?? "" },
        });
      }
    }
  }
  if (rows.length) {
    const r = await adminFetch("and_integration_events?on_conflict=provider,external_event_id", {
      method: "POST",
      headers: { Prefer: "resolution=ignore-duplicates,return=minimal" },
      body: JSON.stringify(rows),
    });
    if (!r.ok) throw new Error("WEBHOOK_STORE_HTTP_" + r.status);
  }
  return json({ received: true, stored: rows.length });
}
function errorStatus(message: string) {
  if (["AUTH_REQUIRED", "SESSION_INVALID"].includes(message)) return 401;
  if (["WORKSPACE_OWNER_REQUIRED", "PLATFORM_ADMIN_REQUIRED"].includes(message)) return 403;
  if (message.includes("NOT_CONFIGURED") || message.includes("MISSING_SECRETS")) return 424;
  if (message.includes("INSUFFICIENT_CREDITS")) return 402;
  return 400;
}
Deno.serve(async (req: Request) => {
  const headers = cors(req.headers.get("Origin"));
  if (req.method === "OPTIONS") return new Response("ok", { headers });
  const url = new URL(req.url);
  if (req.method === "GET" && url.searchParams.get("hub.mode") === "subscribe") {
    const verify = url.searchParams.get("hub.verify_token") ?? "";
    const challenge = url.searchParams.get("hub.challenge") ?? "";
    if (!WA_VERIFY_TOKEN || verify !== WA_VERIFY_TOKEN || !challenge) return json({ error: "WEBHOOK_VERIFICATION_FAILED" }, 403, headers);
    return new Response(challenge, { status: 200, headers: { "Content-Type": "text/plain", ...headers } });
  }
  if (req.method === "POST" && req.headers.has("x-hub-signature-256")) {
    try { return await receiveWhatsAppWebhook(req); }
    catch (error) { return json({ error: error instanceof Error ? error.message : "WEBHOOK_ERROR" }, 400, headers); }
  }
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405, headers);
  try {
    const session = await authenticateOwner(req);
    const body = await req.json();
    switch (body.action) {
      case "gemini_status":
        return json({ configured: !!GEMINI_KEY, model: GEMINI_MODEL }, 200, headers);
      case "gemini_test": {
        if (!GEMINI_KEY) throw new Error("GEMINI_API_KEY_NOT_CONFIGURED");
        const result = await callGemini("Responde exactamente: ANDYCO GEMINI OK");
        return json({ ok: true, model: result.model, message: result.text }, 200, headers);
      }
      case "gemini_generate": {
        const prompt = String(body.prompt ?? "").trim();
        const requestedAction = String(body.creditAction ?? (body.generationType === "funnel" ? "funnel_template" : "creative_generation"));
        const type = ["creative_generation", "funnel_template"].includes(requestedAction) ? requestedAction : "creative_generation";
        if (!prompt || prompt.length > 12000) throw new Error("INVALID_PROMPT");
        const result = await callGemini(prompt);
        const credits = await consumeCredit(session, type);
        return json({ ok: true, text: result.text, model: result.model, usage: result.usage, credits }, 200, headers);
      }
      case "whatsapp_status":
        requirePlatformAdmin(session);
        return json(await whatsappStatus(), 200, headers);
      case "whatsapp_send_test":
        requirePlatformAdmin(session);
        return json({ ok: true, ...await sendWhatsAppTest(body) }, 200, headers);
      case "whatsapp_events": {
        requirePlatformAdmin(session);
        const r = await adminFetch("and_integration_events?workspace_id=eq." + encodeURIComponent(session.workspaceId) + "&provider=eq.whatsapp&select=id,event_type,payload,received_at&order=received_at.desc&limit=30");
        const events = await r.json().catch(() => []);
        if (!r.ok) throw new Error("WHATSAPP_EVENTS_READ_FAILED");
        return json({ events }, 200, headers);
      }
      case "meta_status":
        requirePlatformAdmin(session);
        return json(await metaStatus(), 200, headers);
      case "meta_insights":
        requirePlatformAdmin(session);
        return json(await metaInsights(), 200, headers);
      default:
        return json({ error: "UNKNOWN_ACTION" }, 400, headers);
    }
  } catch (error) {
    const message = error instanceof Error ? error.message : "INTEGRATION_ERROR";
    return json({ error: message }, errorStatus(message), headers);
  }
});
