# KADER owner code login — deployment checklist

The browser already calls the Supabase Edge Function `admin-code-login` and verifies its returned magic-link token. The function and rate-limit migration are now committed, but **nothing is active in the live Supabase project until the steps below are completed**.

## 1. Apply the database migration

Owner previously reported a successful run of `supabase/migrations/202612240001_owner_code_login_rate_limit.sql` in the KADER SQL Editor. Verify the table, function, and service-role grant with [`docs/VERIFY_SUPABASE_OWNER_LOGIN.sql`](./VERIFY_SUPABASE_OWNER_LOGIN.sql). If any check is false, run the migration file in the SQL Editor.

The migration creates a private attempt log and a service-role-only function that limits an address fingerprint to five attempts per 15 minutes. The Edge Function fails closed if this limiter is unavailable.

## 2. Configure Edge Function secrets

In Supabase Dashboard → Edge Functions → Secrets, set:

- `KADER_ADMIN_LOGIN_CODE`: the owner code selected by the owner (do not put it in GitHub or browser code).
- `KADER_ADMIN_LOGIN_EMAIL`: the email address of the existing KADER owner/admin Auth account.
- `SUPABASE_URL`: the KADER project URL.
- `SUPABASE_SERVICE_ROLE_KEY`: the project's service-role key.

Never paste the service-role key into the app, GitHub files, chat, or a public issue. The owner account must already exist in Supabase Auth and have `role = 'admin'` in `public.user_roles`.

## 3. Deploy the function

Deploy `supabase/functions/admin-code-login/index.ts` as the Edge Function named `admin-code-login`. The function is configured with `verify_jwt = false` because the code-entry screen is used before a user session exists; the function performs its own server-side code check and rate limiting.

## 4. Verify

Test a wrong code (must fail), then the owner code (must create a valid Auth session for the configured admin account). Confirm the resulting app role is admin and that a sixth attempt within 15 minutes is rate-limited. Do not test with the service-role key in a browser.

## Current status

- Edge Function source committed.
- Rate-limit SQL migration committed.
- Live SQL migration: **reported successful by owner; verify with the read-only query before deployment**.
- Supabase secrets: **not configured / unverified**.
- Edge Function deployment: **not deployed / unverified**.
- Owner code is intentionally not stored in this repository.
