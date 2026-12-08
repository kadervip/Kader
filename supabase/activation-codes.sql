-- KADER Premium activation-code backend.
-- Run in Supabase SQL Editor after kader-roles-setup.sql.
-- Codes are single-use. Only admins can create/list codes; users can redeem
-- a code and read only their own subscription.

create table if not exists public.kader_activation_codes (
  id bigint generated always as identity primary key,
  code text not null unique,
  plan text not null check (plan in ('PREMIUM','VIP')),
  duration_days integer not null default 30 check (duration_days between 1 and 3650),
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  redeemed_by uuid references auth.users(id),
  redeemed_at timestamptz,
  expires_at timestamptz
);

create table if not exists public.kader_subscriptions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null default 'FREE' check (plan in ('FREE','PREMIUM','VIP')),
  starts_at timestamptz,
  expires_at timestamptz,
  updated_at timestamptz not null default now()
);

alter table public.kader_activation_codes enable row level security;
alter table public.kader_subscriptions enable row level security;

drop policy if exists "KADER users read own subscription" on public.kader_subscriptions;
create policy "KADER users read own subscription"
on public.kader_subscriptions for select to authenticated
using (auth.uid() = user_id);

drop policy if exists "KADER admins read activation codes" on public.kader_activation_codes;
create policy "KADER admins read activation codes"
on public.kader_activation_codes for select to authenticated
using (public.kader_has_role('admin'));

revoke all on public.kader_activation_codes from anon, authenticated;
revoke all on public.kader_subscriptions from anon, authenticated;
grant select on public.kader_subscriptions to authenticated;
grant select on public.kader_activation_codes to authenticated;

create or replace function public.kader_create_activation_code(
  p_code text,
  p_plan text default 'PREMIUM',
  p_duration_days integer default 30
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text := upper(trim(coalesce(p_code, '')));
  v_plan text := upper(trim(coalesce(p_plan, 'PREMIUM')));
begin
  if auth.uid() is null or not public.kader_has_role('admin') then
    raise exception 'admin_only';
  end if;
  if length(v_code) < 8 or length(v_code) > 80 then
    raise exception 'invalid_code_length';
  end if;
  if v_plan not in ('PREMIUM','VIP') then
    raise exception 'invalid_plan';
  end if;
  if p_duration_days is null or p_duration_days < 1 or p_duration_days > 3650 then
    raise exception 'invalid_duration';
  end if;

  insert into public.kader_activation_codes(code, plan, duration_days, created_by)
  values (v_code, v_plan, p_duration_days, auth.uid());

  return jsonb_build_object(
    'success', true,
    'code', v_code,
    'plan', v_plan,
    'duration_days', p_duration_days
  );
exception when unique_violation then
  raise exception 'code_already_exists';
end;
$$;

create or replace function public.kader_redeem_activation_code(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.kader_activation_codes%rowtype;
  v_user uuid := auth.uid();
  v_code text := upper(trim(coalesce(p_code, '')));
  v_expiry timestamptz;
begin
  if v_user is null then
    raise exception 'login_required';
  end if;
  if v_code = '' then
    raise exception 'code_required';
  end if;

  select * into v_row
  from public.kader_activation_codes
  where code = v_code
  for update;

  if not found then
    raise exception 'invalid_code';
  end if;
  if v_row.redeemed_by is not null then
    raise exception 'code_already_used';
  end if;

  update public.kader_activation_codes
  set redeemed_by = v_user,
      redeemed_at = now(),
      expires_at = now() + make_interval(days => v_row.duration_days)
  where id = v_row.id;

  insert into public.kader_subscriptions(user_id, plan, starts_at, expires_at, updated_at)
  values (v_user, v_row.plan, now(), now() + make_interval(days => v_row.duration_days), now())
  on conflict (user_id) do update
    set plan = excluded.plan,
        starts_at = case
          when public.kader_subscriptions.plan = excluded.plan
            and public.kader_subscriptions.expires_at > now()
          then public.kader_subscriptions.starts_at
          else now()
        end,
        expires_at = case
          -- Extend only an active subscription of the same plan. A different
          -- plan starts a fresh term instead of inheriting the old plan's time.
          when public.kader_subscriptions.plan = excluded.plan
            and public.kader_subscriptions.expires_at > now()
          then public.kader_subscriptions.expires_at + make_interval(days => v_row.duration_days)
          else now() + make_interval(days => v_row.duration_days)
        end,
        updated_at = now()
  returning expires_at into v_expiry;

  return jsonb_build_object(
    'success', true,
    'plan', v_row.plan,
    'expires_at', v_expiry
  );
end;
$$;

revoke all on function public.kader_create_activation_code(text,text,integer) from public;
revoke all on function public.kader_redeem_activation_code(text) from public;
grant execute on function public.kader_create_activation_code(text,text,integer) to authenticated;
grant execute on function public.kader_redeem_activation_code(text) to authenticated;
