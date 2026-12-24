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

## Work completed
- Added `docs/EXPORT_MOVIES_FOR_RIGHTS_REVIEW.sql` to export metadata from `public.movies` without exposing customer data or credentials.
- Confirmed the current rights CSV is a header-only template.
- Confirmed the licensing policy already defines UNVERIFIED, CONTACTED, IN_NEGOTIATION, APPROVED, QA_PASSED, EXPIRED, SUSPENDED, and REJECTED gates.
- Identified Filmhub's official buyer/licensing information at https://filmhub.com/buyers and its published acquisitions contact at acquisitions@filmhub.com.
- Identified AniBiz as an anime B2B licensing marketplace; its official site publishes cs@anibiz.com. AniBiz's Terms require users to be at least 18 (or age of majority) and legally capable of contracting. A parent/guardian or authorized adult business representative must handle any account, proposal, negotiation, or contract.

## Remaining blockers
1. A live export of `public.movies` is required to populate the title-by-title register. No Supabase database connection is available to this repository workflow.
2. A legally authorized adult representative must handle external licensing accounts, outreach, negotiations, fees, and signatures.
3. Rights holders/distributors must issue written title-specific grants covering Algeria and KADER's intended web, iOS, Android, and TV services.
4. Each authorized feed must pass playback, geo-restriction, language, subtitle/dubbing, entitlement, and security QA before publication.

## Safe next action
Use the SQL in `docs/EXPORT_MOVIES_FOR_RIGHTS_REVIEW.sql` in Supabase SQL Editor and export the result as CSV. If the user cannot operate Supabase from their phone, an authorized adult or trusted technical helper can perform this one export. Do not share passwords, service-role keys, or private customer data.

## External references
- Filmhub buyer/licensing information: https://filmhub.com/buyers
- Filmhub acquisitions contact: acquisitions@filmhub.com
- AniBiz official licensing marketplace: https://anibiz.com/
- AniBiz published contact: cs@anibiz.com
- AniBiz Terms of Service (age and legal-capacity requirement): https://anibiz.com/legal/terms-of-service
