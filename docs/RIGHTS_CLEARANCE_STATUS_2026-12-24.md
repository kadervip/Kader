# KADER — Rights Clearance Status
Updated: 2026-12-24

## Current verified project state
- The repository contains a rights-register CSV template only; it has no title rows or license evidence.
- The rights policy document defines the required clearance fields and publication gates.
- The starter SQL catalog is sample metadata only. It is not the live Supabase catalog export and does not grant rights.
- No executed title-level license agreements, authorized distributor confirmations, or verified streaming feeds are recorded in this repository.
- Therefore, no title can currently be marked APPROVED or QA_PASSED based on the evidence available here.

## Required status handling
All existing titles must be treated as UNVERIFIED until their exact title/version/season, rights holder, territory (Algeria), platforms, business model, license term, language/subtitle/dubbing permissions, delivery method, and written grant are verified.
Do not enable playback or advertise a title as licensed based only on metadata, a poster, a trailer, or a public link.

## Work completed in the repository
- Added `docs/EXPORT_MOVIES_FOR_RIGHTS_REVIEW.sql` to export metadata from `public.movies` without exposing customer data or credentials.
- Confirmed the current rights CSV is a header-only template.
- Confirmed the licensing policy already defines UNVERIFIED, CONTACTED, IN_NEGOTIATION, APPROVED, QA_PASSED, EXPIRED, SUSPENDED, and REJECTED gates.
- Added licensing inquiry drafts in `docs/LICENSING_OUTREACH_TEMPLATES.md`. They are drafts only and have not been sent.
- Added this status report.

## Verified external licensing routes (not approvals)
- Filmhub's official buyer page says it licenses films and series across multiple formats and directs prospective buyers to its licensing team. This does not establish that any particular title is available for Algeria or KADER; territory, platforms, business model, term, and price must be confirmed title by title.
  - Buyer/licensing page: https://filmhub.com/buyers
  - Published catalog acquisitions contact: acquisitions@filmhub.com
- AniBiz describes itself as a B2B anime IP licensing marketplace and publishes cs@anibiz.com as a contact.
  - Official marketplace: https://anibiz.com/
  - Contact: cs@anibiz.com
  - Terms: https://anibiz.com/legal/terms-of-service
  - Its Terms require users to be at least 18 (or the age of majority) and legally capable of contracting. An adult legal representative must handle any account, proposal, negotiation, or contract.
- AniBiz's own terms state it does not validate users' ownership or chain-of-title claims and that a license arises only through a separate agreement directly between users. Marketplace listings alone are not proof of rights.

## Remaining blockers
1. A live export of `public.movies` is required to populate the title-by-title register. No Supabase database connection is available to this repository workflow.
2. A legally authorized adult representative must handle external licensing accounts, outreach, negotiations, fees, and signatures.
3. Rights holders/distributors must issue written title-specific grants covering Algeria and KADER's intended web, iOS, Android, and TV services.
4. Each authorized feed must pass playback, geo-restriction, language, subtitle/dubbing, entitlement, and security QA before publication.

## Safe next action
Use the SQL in `docs/EXPORT_MOVIES_FOR_RIGHTS_REVIEW.sql` in Supabase SQL Editor and export the result as CSV. If the user cannot operate Supabase from their phone, an authorized adult or trusted technical helper can perform this one export. Do not share passwords, service-role keys, or private customer data.

## Evidence references
- Filmhub buyer/licensing information: https://filmhub.com/buyers
- Filmhub acquisitions contact and catalog context: https://filmhub.com/blog/posts/specialist-distributor-earned-4m-beyond-library-deals
- AniBiz official marketplace and contact: https://anibiz.com/about
- AniBiz Terms of Service (age, legal capacity, marketplace limitations): https://anibiz.com/legal/terms-of-service
