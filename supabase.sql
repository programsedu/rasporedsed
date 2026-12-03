-- Raspored sedenja: podaci nastavnika (svako vidi i menja samo svoje)
-- Tabela je u Supabase projektu Kviz arene (dyipdqzqohthcqntnjxo); prijava je isti nalog.
create table if not exists public.raspored_sedenja (
  owner uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.raspored_sedenja enable row level security;
revoke all on public.raspored_sedenja from anon;
grant select, insert, update, delete on public.raspored_sedenja to authenticated;
drop policy if exists "rs_select" on public.raspored_sedenja;
drop policy if exists "rs_insert" on public.raspored_sedenja;
drop policy if exists "rs_update" on public.raspored_sedenja;
drop policy if exists "rs_delete" on public.raspored_sedenja;
create policy "rs_select" on public.raspored_sedenja for select to authenticated using ((select auth.uid()) = owner);
create policy "rs_insert" on public.raspored_sedenja for insert to authenticated with check ((select auth.uid()) = owner);
create policy "rs_update" on public.raspored_sedenja for update to authenticated using ((select auth.uid()) = owner) with check ((select auth.uid()) = owner);
create policy "rs_delete" on public.raspored_sedenja for delete to authenticated using ((select auth.uid()) = owner);
