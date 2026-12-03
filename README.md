# Raspored sedenja

Web aplikacija za nasumično raspoređivanje učenika u učionici.

- nasumičan raspored, uz zamrzavanje izabranih učenika
- opcija „dečak sa devojčicom“
- unos učenika (pojedinačno ili ceo spisak odjednom)
- podesiva učionica: broj kolona i klupa po koloni, položaj katedre, prozora i ulaza
- oznake kolona i redova
- sačuvani rasporedi sa nazivom i datumom od kog važe
- više odeljenja

Podaci se čuvaju u pregledaču, a posle prijave (isti nalog kao Kviz arena) i na internetu u Supabase bazi, pa su isti na svim uređajima. Šema baze je u `supabase.sql`.
