# Status

Klistra in texten nedan när en ny chatt startas. Uppdatera den vid varje milstolpe.

---

Jag har en Matlab-version av MININEC3 i sm5coi/Mininec3-Matlab, gren main.
Miljö: Matlab R2026b på Ubuntu (på svenska), även GNU Octave 11.1.
Du testar i Octave (sudo apt install octave). Koden ska fungera i både
Matlab och Octave.
Facit: C++-versionen i sm5coi/Mininec-Claude, tagg v0.1, och
mininec4/MININEC4.BAS i samma repo (körs med pcbasic).
Läs först: README.md här och docs/GEOMETRI.md i C++-repot.

Arbetssätt: små steg, ingen ändring av logiken (fel rättas i egen
commit), BASIC-radnumren behålls i kommentarerna. Du ger mig en
patchfil, jag kör git apply --index, kör RunTests i Matlab, committar
och pushar.
Svara vänligt och kort.

Kommandon (fungerar oavsett språk på datorn):

    git pull
    git apply --index "$(xdg-user-dir DOWNLOAD)/NAMN.patch"
    RunTests                (i Matlab, i programmets mapp)
    git commit -m "..."
    git push

Klart:
- Samma funktioner och indatafiler som C++ v0.1: geometri, flera källor,
  laster (load och sload), indatakontroller, impedans och strömmar.
- RunTests: 50 testfall. Impedans och strömmar jämförs med C++.
- WriteInputFile.m skriver indatafiler, utan avrundning.
- PlotGeometry.m ritar antennen med pulsnummer. Tar filnamn eller struct, och
  en axel om den ska ritas i editorn.
- InputEditor.m är editorn. Alla rutor är text, så att inget avrundas.
- Inga globala variabler. Allt finns i structen S, se MainProgram.m.
- Taggen v0.1 är satt. Koden har MIT-licens (LICENSE).
- Rättade fel: krasch med ensegmentstrådar, och fjärrfältet som använde
  högerledet i stället för strömmarna.

- Editorn kan beräkna, svepa frekvensen (FrequencySweep.m) och rita
  strålningsdiagram (PlotFarField.m).
- Fjärrfältet i fri rymd och över perfekt jord (FarField.m, FarFieldGain.m),
  jämfört med C++ i dBi, belopp och fas.

Nästa steg, förslag:
- Verklig jord i fjärrfältet: medium, boundary och radials i indatafilen.
  Finns i C++-repot, gren objektorientering (FarField.cpp, MediaInput.cpp).
- Närfält (BASIC rad 873-).

Bra att veta:
- NearField(S) startar, men slingan över K är tom så inget räknas ut.
- S.CSd ska vara 'N' när närfältet räknas (BASIC rad 154), annars 'C'.
- C6 och C8 i EllipticIntegral skiljer sig i sista siffrorna från
  manualen, men är som i BASIC. Låt dem vara.

Tips för BASIC-körning: välj utdata till fil (D, OUT.TXT) och
avsluta indatan med Q och SYSTEM. Håll fallen under 20 pulser.
