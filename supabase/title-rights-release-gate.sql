-- KADER title-level rights gate.
-- REVIEW BEFORE RUNNING. This migration intentionally fails closed:
-- all existing titles remain blocked until an authorized reviewer records
-- documentary rights and required Algerian clearance evidence.
-- This file is committed to GitHub only; it has NOT been applied to Supabase.

begin;

alter table public.movies
  add column if not exists rights_status text not null default 'UNVERIFIED',
  add column if not exists rights_holder text,
  add column if not exists license_reference text,
  add column if not exists license_territories text[] not null default '{}',
  add column if not exists license_platforms text[] not null default '{}',
  add column if not exists license_business_models text[] not null default '{}',
  add column if not exists license_start_date date,
  add column if not exists license_end_date date,
  add column if not exists cnc_declaration_reference text,
  add column if not exists cnc_title_clearance_status text not null default 'UNVERIFIED',
  add column if not exists cnc_title_clearance_reference text,
  add column if not exists rights_reviewed_at timestamptz,
  add column if not exists rights_reviewed_by uuid;

alter table public.movies
  drop constraint if exists movies_rights_status_check;
alter table public.movies
  add constraint movies_rights_status_check
  check (rights_status in (
    'UNVERIFIED','CONTACTED','IN_NEGOTIATION','APPROVED',
    'QA_PASSED','EXPIRED','SUSPENDED','REJECTED'
  ));

alter table public.movies
  drop constraint if exists movies_cnc_title_clearance_status_check;
alter table public.movies
  add constraint movies_cnc_title_clearance_status_check
  check (cnc_title_clearance_status in (
    'UNVERIFIED','PENDING','CLEARED','NOT_REQUIRED_CONFIRMED','REJECTED'
  ));

create index if not exists movies_rights_release_gate_idx
  on public.movies (rights_status, cnc_title_clearance_status, license_end_date);

create or replace function public.kader_can_access_movie(p_movie_id bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.movies m
    where m.id = p_movie_id
      and m.is_published is true
      and m.rights_status = 'QA_PASSED'
      and m.rights_holder is not null
      and btrim(m.rights_holder) <> ''
      and m.license_reference is not null
      and btrim(m.license_reference) <> ''
      and m.license_territories @> array['DZ']::text[]
      and cardinality(m.license_platforms) > 0
      and cardinality(m.license_business_models) > 0
      and m.license_start_date is not null
      and m.license_end_date is not null
      and m.license_start_date <= current_date
      and m.license_end_date >= current_date
      and m.license_end_date >= m.license_start_date
      and m.rights_reviewed_at is not null
      and m.rights_reviewed_by is not null
      and m.cnc_title_clearance_status in ('CLEARED','NOT_REQUIRED_CONFIRMED')
      and m.cnc_title_clearance_reference is not null
      and btrim(m.cnc_title_clearance_reference) <> ''
      and (
        (
          auth.uid() is not null
          and exists (
            select 1
            from public.user_roles ur
            where ur.user_id = (select auth.uid())
              and ur.role = 'admin'
          )
        )
        or m.is_free is true
        or exists (
          select 1
          from public.kader_subscriptions s
          where s.user_id = (select auth.uid())
            and s.plan in ('PREMIUM', 'VIP')
            and (s.starts_at is null or s.starts_at <= now())
            and (s.expires_at is null or s.expires_at > now())
        )
      )
  );
$$;

revoke all on function public.kader_can_access_movie(bigint) from public;
grant execute on function public.kader_can_access_movie(bigint) to anon, authenticated;

comment on function public.kader_can_access_movie(bigint) is
  'Requires title-level QA_PASSED rights, DZ territory, current license dates, documented CNC title clearance, and then admin/free/paid subscription entitlement. Fail-closed release gate.';

commit;
