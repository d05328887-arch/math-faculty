// Рассылка уведомлений на телефон (Web Push).
// Будит её база (триггер очереди и ежеминутная проверка) с секретом в заголовке x-mf-key.
// Ключи берутся из public.mf_secrets: vapid_public, vapid_private, push_hook.
import webpush from "npm:web-push@3.6.7";
import { createClient } from "npm:@supabase/supabase-js@2.45.4";

const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false, autoRefreshToken: false },
});

type Q = { id: number; user_id: string; body: string; url: string | null };

Deno.serve(async (req: Request) => {
  const { data: sec, error: e1 } = await sb.from("mf_secrets").select("key, value").in("key", ["push_hook", "vapid_public", "vapid_private"]);
  if (e1) return new Response(e1.message, { status: 500 });
  const S: Record<string, string> = {};
  for (const r of sec ?? []) S[r.key] = r.value;
  if (!S.push_hook || req.headers.get("x-mf-key") !== S.push_hook) return new Response("forbidden", { status: 403 });
  webpush.setVapidDetails("https://d05328887-arch.github.io/math-faculty/", S.vapid_public, S.vapid_private);

  const { data: rows, error: e2 } = await sb.rpc("mf_push_take");
  if (e2) return new Response(e2.message, { status: 500 });
  const list = (rows ?? []) as Q[];
  if (!list.length) return Response.json({ sent: 0 });

  // по одному уведомлению на человека: последние три события и «+N»
  const by = new Map<string, Q[]>();
  for (const r of list) { const a = by.get(r.user_id) ?? []; a.push(r); by.set(r.user_id, a); }
  const { data: subs, error: e3 } = await sb.from("mf_push").select("endpoint, user_id, p256dh, auth").in("user_id", [...by.keys()]);
  if (e3) return new Response(e3.message, { status: 500 });

  let sent = 0, gone = 0, fail = 0;
  await Promise.all((subs ?? []).map(async (s) => {
    const q = by.get(s.user_id) ?? [];
    const lines = q.map((r) => r.body);
    const body = lines.slice(-3).join("\n") + (lines.length > 3 ? `\n+${lines.length - 3}` : "");
    const urls = [...new Set(q.map((r) => r.url || "#home"))];
    const url = urls.length === 1 ? urls[0] : "#home";
    const payload = JSON.stringify({ title: "Факультет математики", body, url, tag: "mf-" + url.replace("#", "") });
    try {
      await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, payload, { TTL: 86400, urgency: "normal" });
      sent++;
    } catch (e) {
      const code = (e as { statusCode?: number }).statusCode;
      if (code === 404 || code === 410) { gone++; await sb.from("mf_push").delete().eq("endpoint", s.endpoint); }
      else { fail++; console.error("push fail", code, String((e as { body?: string; message?: string }).body ?? (e as Error).message).slice(0, 300)); }
    }
  }));
  return Response.json({ users: by.size, sent, gone, fail });
});
