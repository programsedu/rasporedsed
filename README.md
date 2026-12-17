# Raspored sedenja

Web aplikacija za nasumično raspoređivanje učenika u učionici.

- nasumičan raspored, uz zamrzavanje izabranih učenika
- opcija „dečak sa devojčicom“
- unos učenika (pojedinačno ili ceo spisak odjednom)
- podesiva učionica: broj kolona i klupa po koloni, položaj katedre, prozora i ulaza
- oznake kolona i redova
- sačuvani rasporedi sa nazivom i datumom od kog važe
- više odeljenja

Podaci se čuvaju u pregledaču, a posle prijave i na internetu u Supabase bazi (projekat Kviz arene), odvojeno za svakog korisnika. Administrator dodaje korisnike (e-mail + lozinka) u aplikaciji, preko serverske funkcije `supabase/functions/rs-korisnici`. Šema baze je u `supabase.sql`.
