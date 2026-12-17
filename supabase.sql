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

-- Korisnici: administratori (mogu da dodaju korisnike) i korisnici koje je dodao administrator
create table if not exists public.rs_admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.rs_admins enable row level security;
revoke all on public.rs_admins from anon, authenticated;
grant select on public.rs_admins to authenticated;
drop policy if exists "rs_admins_self" on public.rs_admins;
create policy "rs_admins_self" on public.rs_admins for select to authenticated using ((select auth.uid()) = user_id);

create table if not exists public.rs_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  name text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.rs_users enable row level security;
revoke all on public.rs_users from anon, authenticated;
-- rs_users koristi samo serverska funkcija rs-korisnici (service role), zato nema pravila za klijente.

-- Prvi administrator: vlasnik postojećih podataka rasporeda (ako postoji tačno jedan)
insert into public.rs_admins (user_id)
select owner from public.raspored_sedenja
where (select count(*) from public.raspored_sedenja) = 1
on conflict do nothing;

-- serverska funkcija rs-korisnici (service role) mora da čita i piše ove tabele
grant select, insert, update, delete on public.rs_admins to service_role;
grant select, insert, update, delete on public.rs_users to service_role;
