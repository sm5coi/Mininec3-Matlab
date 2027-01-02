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
- RunTests: 49 testfall. Impedans och strömmar jämförs med C++.
- WriteInputFile.m skriver indatafiler, utan avrundning.
- PlotGeometry.m ritar antennen med pulsnummer. Tar filnamn eller struct, och
  en axel om den ska ritas i editorn.
- InputEditor.m är editorn. Alla rutor är text, så att inget avrundas.
- Inga globala variabler. Allt finns i structen S, se MainProgram.m.
- Taggen v0.1 är satt. Koden har MIT-licens (LICENSE).
- Rättade fel: krasch med ensegmentstrådar, och fjärrfältet som använde
  högerledet i stället för strömmarna.

Nästa steg: en editor för indatafilen, med klassisk figure/uicontrol så att
den fungerar i både Matlab och Octave. Filformatet ändras inte.
1. WriteInputFile.m (klar)
2. PlotGeometry.m med pulsnummer (klar)
3. Editorn, InputEditor.m (klar)
4. Beräkna-knapp och frekvenssvep, FrequencySweep.m (klar)

Senare, förslag:
- Jämför fjärrfältet med BASIC och lägg till det i RunTests.
- Närfält (BASIC rad 873-).

Bra att veta:
- FarFieldCalculation(S) fungerar i fri rymd och över perfekt ledande jord,
  men är bara rimlighetskontrollerad: halvvågsdipol 2.1 dBi, kvartsvåg
  över jord 5.16 dBi. Vinklarna är inskrivna i filen.
- NearField(S) startar, men slingan över K är tom så inget räknas ut.
- S.CSd ska vara 'N' när närfältet räknas (BASIC rad 154), annars 'C'.
- C6 och C8 i EllipticIntegral skiljer sig i sista siffrorna från
  manualen, men är som i BASIC. Låt dem vara.

Tips för BASIC-körning: välj utdata till fil (D, OUT.TXT) och
avsluta indatan med Q och SYSTEM. Håll fallen under 20 pulser.
