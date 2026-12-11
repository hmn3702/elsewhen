-- ELSEWHEN sync backend (Supabase / Postgres)
-- One shared planner, protected by a secret sync code.
-- The browser never reads tables directly: everything goes through two
-- SECURITY DEFINER functions that check the code first.

create extension if not exists pgcrypto with schema extensions;

create schema if not exists private;
revoke all on schema private from anon, authenticated;

-- Only the SHA-256 of the sync code is stored.
create table if not exists private.sync_secret (
  id int primary key default 1 check (id = 1),
  code_sha256 text not null
);

-- One row per day: { "done": {...}, "skipped": {...}, "updatedAt": <ms> }
create table if not exists private.planner_day (
  day date primary key,
  data jsonb not null,
  updated_at bigint not null
);

create or replace function private.check_code(p_code text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_code is null or length(p_code) < 16 or not exists (
    select 1 from private.sync_secret
    where code_sha256 = encode(extensions.digest(p_code, 'sha256'), 'hex')
  ) then
    raise exception 'invalid sync code' using errcode = '28000';
  end if;
end;
$$;

-- Returns every day as { "YYYY-MM-DD": {...}, ... }
create or replace function public.elsewhen_load(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.check_code(p_code);
  return coalesce(
    (select jsonb_object_agg(to_char(day, 'YYYY-MM-DD'), data || jsonb_build_object('updatedAt', updated_at)) from private.planner_day),
    '{}'::jsonb
  );
end;
$$;

-- Saves one day. Last writer wins per day, judged by updatedAt (ms).
-- p_data = null deletes the day (keeps a tombstone so other devices also clear it).
create or replace function public.elsewhen_save_day(p_code text, p_day text, p_data jsonb, p_updated_at bigint)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_day date;
begin
  perform private.check_code(p_code);
  if p_day !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'bad day';
  end if;
  v_day := p_day::date;
  if p_data is not null and length(p_data::text) > 20000 then
    raise exception 'payload too large';
  end if;

  insert into private.planner_day as t (day, data, updated_at)
  values (v_day, coalesce(p_data, '{"deleted":true}'::jsonb), p_updated_at)
  on conflict (day) do update
    set data = excluded.data, updated_at = excluded.updated_at
    where t.updated_at <= excluded.updated_at;
  return true;
end;
$$;

revoke all on function private.check_code(text) from public, anon, authenticated;
revoke all on function public.elsewhen_load(text) from public;
revoke all on function public.elsewhen_save_day(text, text, jsonb, bigint) from public;
grant execute on function public.elsewhen_load(text) to anon;
grant execute on function public.elsewhen_save_day(text, text, jsonb, bigint) to anon;

-- Set the sync code (run separately; only the hash is stored):
-- insert into private.sync_secret (id, code_sha256) values (1, '<sha256 hex>')
--   on conflict (id) do update set code_sha256 = excluded.code_sha256;
