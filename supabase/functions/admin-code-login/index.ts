import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

function constantTimeEqual(a: string, b: string) {
  const encoder = new TextEncoder();
  const left = encoder.encode(a);
  const right = encoder.encode(b);
  let diff = left.length ^ right.length;
  for (let i = 0; i < Math.max(left.length, right.length); i++) {
    diff |= (left[i] ?? 0) ^ (right[i] ?? 0);
  }
  return diff === 0;
}

async function hash(value: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const expectedCode = Deno.env.get("KADER_ADMIN_LOGIN_CODE") ?? "";
  const adminEmail = Deno.env.get("KADER_ADMIN_LOGIN_EMAIL") ?? "";
  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  // The owner code stays in Supabase Function secrets, never in client code or Git.
  if (!expectedCode || !adminEmail || !supabaseUrl || !serviceRoleKey) {
    return json({ error: "admin_code_login_not_configured" }, 503);
  }

  let suppliedCode = "";
  try {
    const body = await req.json();
    suppliedCode = typeof body?.code === "string" ? body.code.trim() : "";
  } catch {
    return json({ error: "invalid_request" }, 400);
  }
  if (!suppliedCode || suppliedCode.length > 128) return json({ error: "invalid_code" }, 401);

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  // Enforce a server-side limit of five attempts per source fingerprint per 15 minutes.
  const ip = req.headers.get("cf-connecting-ip") ?? req.headers.get("x-real-ip") ?? "unknown";
  const fingerprint = await hash(ip + "|" + adminEmail.toLowerCase());
  const { data: allowed, error: limitError } = await admin.rpc(
    "kader_check_owner_login_attempt",
    { p_fingerprint: fingerprint },
  );
  if (limitError) {
    console.error("Owner-code rate limiter unavailable:", limitError.message);
    return json({ error: "temporarily_unavailable" }, 503);
  }
  if (allowed !== true) return json({ error: "too_many_attempts" }, 429);

  if (!constantTimeEqual(suppliedCode, expectedCode)) {
    return json({ error: "invalid_code" }, 401);
  }

  const { data: usersData, error: usersError } = await admin.auth.admin.listUsers({ page: 1, perPage: 1000 });
  const owner = usersData?.users?.find(
    (user) => user.email?.toLowerCase() === adminEmail.toLowerCase(),
  );
  if (usersError || !owner) return json({ error: "admin_account_not_found" }, 403);

  const { data: role, error: roleError } = await admin
    .from("user_roles").select("role").eq("user_id", owner.id).maybeSingle();
  if (roleError || role?.role !== "admin") return json({ error: "admin_role_required" }, 403);

  const { data: linkData, error: linkError } = await admin.auth.admin.generateLink({
    type: "magiclink",
    email: adminEmail,
  });
  const tokenHash = linkData?.properties?.hashed_token;
  if (linkError || !tokenHash) {
    console.error("Owner session creation failed:", linkError?.message ?? "");
    return json({ error: "session_creation_failed" }, 500);
  }
  return json({ token_hash: tokenHash });
});
