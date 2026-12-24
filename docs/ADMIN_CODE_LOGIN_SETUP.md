# KADER admin code-only login

The web app includes a **Dخول المشرف بالكود فقط** option. It does not store the admin code in JavaScript or in the repository. The code is checked by the Supabase Edge Function, which only issues a one-time Supabase magic-link token for the configured existing admin account after checking that account's `user_roles.role` is exactly `admin`.

## Required one-time setup in Supabase

An adult account owner / authorized administrator must do this in the Supabase Dashboard:

1. Open **Edge Functions** and deploy the function folder `supabase/functions/admin-code-login` as `admin-code-login`.
2. In the function's settings / secrets, set:
   - `KADER_ADMIN_LOGIN_CODE`: a newly generated random secret with at least 24 characters. Do not reuse a password or activation code.
   - `KADER_ADMIN_LOGIN_EMAIL`: the email of the existing KADER administrator account. This is stored only as a server secret.
3. Confirm the project already provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to Edge Functions. Never place the service-role key or admin code in the website, GitHub, chat, or a public document.
4. Confirm the configured email belongs to the existing account whose `public.user_roles.role` is `admin`.
5. Test the code once, then rotate it if it may have been exposed.

The function endpoint must allow unauthenticated invocation because the visitor has no session yet; this is why `supabase/config.toml` sets `verify_jwt = false` for this function only. The code itself is still checked server-side. The function returns a one-time token hash, not the secret code.

## Important security notes

- Use a long, random code and keep it private. Anyone who obtains it can attempt to enter the administrator account.
- Do not paste the code or service-role key into ChatGPT or source files.
- Add rate limiting / abuse monitoring at the edge or gateway before production use. A shared static code is a bearer credential and can be shared or guessed if weak.
- This flow signs into the existing administrator account; it does not create a second account and does not grant admin role to other users.
- The feature is not operational until the Edge Function is deployed and both KADER secrets are configured.
