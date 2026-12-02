-- KADER PREMIUM: secure role setup
-- Run this in Supabase SQL Editor. Replace the UUID in the final section
-- with your own Auth user ID after signing in.

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','vip'))
);

-- Enforce at most one administrator account.
create unique index if not exists user_roles_single_admin
on public.user_roles ((role))
where role = 'admin';

alter table public.user_roles enable row level security;

-- Users can read only their own role. No client-side role assignment is allowed.
drop policy if exists "Users read own role" on public.user_roles;
create policy "Users read own role"
on public.user_roles for select
to authenticated
using (auth.uid() = user_id);

create or replace function public.kader_has_role(required_role text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = required_role
  );
$$;

revoke all on function public.kader_has_role(text) from public;
grant execute on function public.kader_has_role(text) to authenticated;

-- Admin-only content management. Keep your existing public SELECT policy for movies.
drop policy if exists "KADER admins insert movies" on public.movies;
create policy "KADER admins insert movies"
on public.movies for insert
to authenticated
with check (public.kader_has_role('admin'));

drop policy if exists "KADER admins update movies" on public.movies;
create policy "KADER admins update movies"
on public.movies for update
to authenticated
using (public.kader_has_role('admin'))
with check (public.kader_has_role('admin'));

drop policy if exists "KADER admins delete movies" on public.movies;
create policy "KADER admins delete movies"
on public.movies for delete
to authenticated
using (public.kader_has_role('admin'));

-- IMPORTANT: before assigning the admin, check existing policies on public.movies.
-- PostgreSQL permissive policies are combined with OR. Remove any old anon/authenticated
-- INSERT, UPDATE or DELETE policy that grants broader write access.
--
-- To make your account the only admin, run this separately after replacing the UUID:
-- insert into public.user_roles (user_id, role)
-- values ('YOUR-AUTH-USER-UUID-HERE', 'admin')
-- on conflict (user_id) do update set role = excluded.role;
