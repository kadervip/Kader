-- Apply in Supabase SQL Editor before deploying admin-code-login.
create table if not exists public.kader_owner_login_attempts (
  id bigint generated always as identity primary key,
  fingerprint text not null,
  attempted_at timestamptz not null default now()
);
create index if not exists kader_owner_login_attempts_fingerprint_time_idx
  on public.kader_owner_login_attempts (fingerprint, attempted_at desc);
alter table public.kader_owner_login_attempts enable row level security;

create or replace function public.kader_check_owner_login_attempt(p_fingerprint text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare recent_count integer;
begin
  if p_fingerprint is null or length(p_fingerprint) <> 64 then return false; end if;
  perform pg_advisory_xact_lock(hashtext(p_fingerprint));
  select count(*) into recent_count
  from public.kader_owner_login_attempts
  where fingerprint = p_fingerprint and attempted_at > now() - interval '15 minutes';
  if recent_count >= 5 then return false; end if;
  insert into public.kader_owner_login_attempts(fingerprint) values (p_fingerprint);
  return true;
end;
$$;
revoke all on function public.kader_check_owner_login_attempt(text) from public, anon, authenticated;
grant execute on function public.kader_check_owner_login_attempt(text) to service_role;
