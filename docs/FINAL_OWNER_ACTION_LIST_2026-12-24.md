# KADER — final owner action list
Updated: 2026-12-24

This document separates work already committed from actions that require the project owner's authenticated Supabase account, an adult/legal representative where required, or third-party rights holders.

## Work completed in repository
- Full-screen authentication gate with login and registration.
- Registration asks first name, last name, email, password, and password confirmation.
- Email confirmation flow and temporary free-catalogue pending-verification state.
- Password reset flow.
- Resend confirmation-email control for pending registrations, with a 24-hour expiry on the temporary browser marker.
- Legacy create-account entry point now routes to the full registration form.
- FREE / PREMIUM / VIP selection UI and activation-code redemption client flow.
- Admin code-login browser flow and server-side Edge Function source.
- Rate-limit SQL migration for owner-code login was reported successful by the owner; a read-only verification query is available at `docs/VERIFY_SUPABASE_OWNER_LOGIN.sql`.
- Playback hardening disables legacy direct video_url playback path; catalog queries no longer select that field.
- Rights-gate SQL now requires rights holder, documented territory/platform/business-model grant fields, explicit current license dates, reviewer identity/timestamp, and CNC clearance evidence before playback.
- CI includes static playback-safety checks to prevent reintroducing legacy direct-video selection or bypassing the authorization/signed-URL path.
- Rights-clearance, CNC technical-sheet, licensing-outreach, playback-audit, and release-register documentation exists in docs/.

Latest code commit: d86d74476450eabacba0473a3837cca5486cbdcf

## Latest CI/deployment status for latest code commit
- Validate KADER: success.
- Deploy KADER Web App: success.
- GitHub Pages build/deployment: success.
- Android APK workflow: success.
- iOS Simulator workflow: queued at last check; not confirmed.
These are CI/deployment results, not a real-device or live-Supabase end-to-end test.

## Owner actions still required

### A. Finish owner code login in Supabase
1. In Supabase Dashboard → Edge Functions → Secrets, configure:
   - KADER_ADMIN_LOGIN_CODE (use a strong, newly chosen secret; do not reuse a code exposed in chat)
   - KADER_ADMIN_LOGIN_EMAIL (existing Auth email of the owner account)
   - SUPABASE_URL
   - SUPABASE_SERVICE_ROLE_KEY
2. Never put SUPABASE_SERVICE_ROLE_KEY in GitHub, frontend code, chat, or screenshots.
3. Deploy the existing source at supabase/functions/admin-code-login/index.ts as function admin-code-login.
4. Confirm function setting verify_jwt = false (already declared in supabase/config.toml).
5. Test wrong code rejection, successful admin login, and rate limiting.
6. Confirm owner account exists in Supabase Auth and public.user_roles has role=admin for that user.

### B. Verify email authentication
1. Confirm Auth → Providers → Email → Confirm email is enabled.
2. Confirm Auth → URL Configuration:
   Site URL: https://kadervip.github.io/Kader/
   Redirect URLs include https://kadervip.github.io/Kader/ and https://kadervip.github.io/Kader/**
3. Register a test account, receive the email, click the confirmation link, sign in, and test resend flow.
4. Confirm SMTP delivery and spam-folder handling; default provider limits may apply.

### C. Verify subscription security
- Confirm schema and data for movies.is_free and subscription fields used by the frontend/RPC.
- Enforce FREE/PREMIUM/VIP permissions on the server (RPC/RLS/Edge Function), not only in client-side filtering.
- Test expired subscriptions and activation-code redemption with test accounts.
- Confirm admin bypass is restricted to the actual admin role.

### D. Rights and catalogue
- Do not publish or stream any title without written rights evidence for Algeria, platform type, business model, term, language/subtitle rights, and any required film exploitation visa.
- Obtain written confirmation from CNC/counsel on the declaration dossier and applicable requirements under current Algerian rules.
- Complete one rights-register row per title before release.
- Correct missing/mismatched posters using title/year/season/edition matching.
- Add only authorized playback sources; verify each stream and subtitle track.
- Last known audit (not a new live audit): 1,840 titles; 6 direct HTTPS video links; 0 private-storage videos; 0 official in-app players; 1,834 titles without confirmed playable in-app viewing; 1,400 missing/invalid covers. Re-run the audit after exporting current Supabase data.

### E. Admin and device QA
- Test Library Management add/edit/delete, poster upload, private video upload, subtitle upload, code generation, expiry, and user-role management.
- Test playback on current iPhone Safari/PWA, Android Chrome/app build, and target TV devices.
- Test account creation, confirmation, password reset, sign-out, plan expiry, and admin access end-to-end.

## Important limitations
- Repository commits and successful CI do not prove live Supabase configuration, email delivery, legal rights, or real-device playback.
- No title-level streaming licenses are verified in the repository as of this update.
- The iOS Simulator workflow was still queued at the last status check.
- Contracting, legal filings, payments, and rights negotiations must be handled by an adult/legal representative with authority.
