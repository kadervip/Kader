# KADER — Content Rights & Licensing Register

This register is the source of truth for whether a title may be published or streamed in KADER. **A title must remain unavailable for playback until written authorization and the delivery/source terms have been verified.** Listing a title, owning a poster, or having a public trailer does not grant streaming rights.

## Required clearance for every title

Record and retain:
- Canonical title, original title, content type, release year, season/episode scope, and language/version.
- Rights holder or authorized distributor, legal entity name, and verification contact.
- Written agreement or license reference, signed date, territory (including Algeria), permitted platforms (web, iOS, Android, TV), and permitted business model (subscription/AVOD/TVOD).
- Start and end dates, exclusivity, permitted languages/subtitles/dubbing, promotional-art rights, and any reporting/payment obligations.
- Approved playback delivery method, DRM/security requirements, geo-restrictions, and technical contact.
- Evidence file location and the staff member who verified it.

## Publication gates

1. **UNVERIFIED** — no evidence reviewed; playback disabled.
2. **CONTACTED** — rights holder contacted; playback disabled.
3. **IN_NEGOTIATION** — terms pending; playback disabled.
4. **APPROVED** — signed authorization verified and all scope fields complete; may proceed to technical QA.
5. **QA_PASSED** — playback, territory, language, and entitlement checks passed; may be published within the license scope.
6. **EXPIRED / SUSPENDED / REJECTED** — playback disabled immediately.

Never change a title to APPROVED based on an email conversation alone unless the email itself is a legally sufficient written grant from an authorized rights holder and has been reviewed.

## CSV register template

Use one row per title/version/season where rights differ. Keep evidence files in a restricted location; do not commit contracts, personal data, credentials, or private stream URLs to this repository.

Columns:
`catalog_id,title,original_title,content_type,release_year,season_scope,version_language,rights_holder,authorized_distributor,territory,platforms,business_model,license_reference,agreement_date,start_date,end_date,subtitle_rights,dubbing_rights,artwork_rights,delivery_method,drm_requirements,geo_restrictions,status,evidence_location,verified_by,technical_qa,notes`

## Outreach workflow

- Send a rights inquiry to the official licensing/business-development contact published by the studio, distributor, or sales agent.
- Ask whether they control digital exhibition rights for Algeria and the intended territories, and request a catalog/availability list and licensing terms.
- Do not send passwords, Supabase service-role keys, private URLs, or customer data.
- Do not promise a launch date or claim that KADER already holds rights.
- Obtain legal review of agreements before enabling playback.

## Launch blockers

- No title-level inventory export has yet been attached to this register.
- No executed license agreements or verified playback feeds are recorded here.
- The register is a process/template, not proof that any title is licensed.
- A production launch requires rights clearance, tested feeds, privacy/security review, platform-store compliance, and signed production builds.
