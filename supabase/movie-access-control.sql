-- KADER movie entitlement control.
-- Run after kader-roles-setup.sql and activation-codes.sql.
-- Admins explicitly mark the small free sample with movies.is_free = true.
-- All other published titles require an active PREMIUM or VIP subscription.

alter table public.movies
  add column if not exists is_free boolean not null default false;

create index if not exists movies_published_free_idx
  on public.movies (is_published, is_free);

create or replace function public.kader_can_access_movie(p_movie_id bigint)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.movies m
    where m.id = p_movie_id
      and (
        (
          auth.uid() is not null
          and exists (
            select 1
            from public.user_roles ur
            where ur.user_id = auth.uid()
              and ur.role = 'admin'
          )
        )
        or (
          m.is_published is true
          and (
            m.is_free is true
            or exists (
              select 1
              from public.kader_subscriptions s
              where s.user_id = auth.uid()
                and s.plan in ('PREMIUM', 'VIP')
                and (s.starts_at is null or s.starts_at <= now())
                and (s.expires_at is null or s.expires_at > now())
            )
          )
        )
      )
  );
$$;

revoke all on function public.kader_can_access_movie(bigint) from public;
grant execute on function public.kader_can_access_movie(bigint) to anon, authenticated;

comment on column public.movies.is_free is
  'When true, this published title can be watched by users without an active paid subscription. Admins control the free sample.';
