-- Answer Board: database setup for Supabase.
-- Paste all of this into Supabase → SQL Editor → New query, change the email on the last line, and press Run.
-- It is safe to run again.

-- 1) One table holds everything: each team's answers (col = 'answers', id = the device's user id)
--    and the teacher settings (col = 'config', id = 'settings').
create table if not exists public.board (
  col        text not null check (col in ('answers', 'config')),
  id         text not null check (char_length(id) between 1 and 100),
  data       jsonb not null default '{}'::jsonb check (octet_length(data::text) < 200000),
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

create or replace function public.board_touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists board_touch on public.board;
create trigger board_touch before insert or update on public.board for each row execute function public.board_touch();

-- 2) Teacher accounts. Only emails in this table may change settings or other teams' answers.
create table if not exists public.teachers (email text primary key);
alter table public.teachers enable row level security;   -- no policies: nobody can read or change it from the website

create or replace function public.is_teacher() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) = false
     and exists (select 1 from public.teachers t where lower(t.email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
grant execute on function public.is_teacher() to anon, authenticated;

-- 3) Security rules: everyone can read; each device may only write its own row; the teacher may write anything.
--    (The grants make the table reachable from the website even if "expose new tables" was turned off;
--    the policies below still decide which rows each person may touch.)
grant usage on schema public to anon, authenticated;
grant select on public.board to anon, authenticated;
grant insert, update, delete on public.board to authenticated;
alter table public.board enable row level security;

drop policy if exists "board read"   on public.board;
drop policy if exists "board insert" on public.board;
drop policy if exists "board update" on public.board;
drop policy if exists "board delete" on public.board;

create policy "board read" on public.board for select to anon, authenticated using (true);
create policy "board insert" on public.board for insert to authenticated
  with check ((col = 'answers' and id = auth.uid()::text) or public.is_teacher());
create policy "board update" on public.board for update to authenticated
  using      ((col = 'answers' and id = auth.uid()::text) or public.is_teacher())
  with check ((col = 'answers' and id = auth.uid()::text) or public.is_teacher());
create policy "board delete" on public.board for delete to authenticated
  using ((col = 'answers' and id = auth.uid()::text) or public.is_teacher());

-- 4) Live updates: send changes in this table to every open page.
do $$ begin
  alter publication supabase_realtime add table public.board;
exception when duplicate_object then null; end $$;

-- 5) The teacher account. Change the email to the one you create under Authentication → Users.
insert into public.teachers (email) values ('teacher@example.com') on conflict do nothing;
