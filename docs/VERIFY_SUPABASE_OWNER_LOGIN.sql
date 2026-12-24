-- Safe verification only: this query does not change data or reveal secrets.
-- Run in the KADER Supabase SQL Editor.
select
  to_regclass('public.kader_owner_login_attempts') is not null as attempt_table_exists,
  to_regprocedure('public.kader_check_owner_login_attempt(text)') is not null as rate_limit_function_exists,
  case
    when to_regprocedure('public.kader_check_owner_login_attempt(text)') is null then false
    else has_function_privilege(
      'service_role',
      'public.kader_check_owner_login_attempt(text)',
      'EXECUTE'
    )
  end as service_role_can_execute;
