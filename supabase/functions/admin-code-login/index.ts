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
  const size = Math.max(left.length, right.length);
  for (let i = 0; i < size; i++) diff |= (left[i] ?? 0) ^ (right[i] ?? 0);
  return diff === 0;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const expectedCode = Deno.env.get("KADER_ADMIN_LOGIN_CODE") ?? "";
  const adminEmail = Deno.env.get("KADER_ADMIN_LOGIN_EMAIL") ?? "";
  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  if (!expectedCode || expectedCode.length < 24 || !adminEmail || !supabaseUrl || !serviceRoleKey) {
    return json({ error: "admin_code_login_not_configured" }, 503);
  }

  let suppliedCode = "";
  try {
    const body = await req.json();
    suppliedCode = typeof body?.code === "string" ? body.code : "";
  } catch {
    return json({ error: "invalid_request" }, 400);
  }

  if (!suppliedCode || suppliedCode.length > 256 || !constantTimeEqual(suppliedCode, expectedCode)) {
    return json({ error: "invalid_code" }, 401);
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  const { data: usersData, error: usersError } = await admin.auth.admin.listUsers({
    page: 1,
    perPage: 1000,
  });
  const adminUser = usersData?.users?.find(
    (user) => user.email?.toLowerCase() === adminEmail.toLowerCase(),
  );
  if (usersError || !adminUser) return json({ error: "admin_account_not_found" }, 403);

  const { data: role, error: roleError } = await admin
    .from("user_roles")
    .select("role")
    .eq("user_id", adminUser.id)
    .maybeSingle();

  if (roleError || role?.role !== "admin") return json({ error: "admin_role_required" }, 403);

  const { data: linkData, error: linkError } = await admin.auth.admin.generateLink({
    type: "magiclink",
    email: adminEmail,
  });

  const tokenHash = linkData?.properties?.hashed_token;
  if (linkError || !tokenHash) return json({ error: "session_creation_failed" }, 500);

  return json({ token_hash: tokenHash });
});
