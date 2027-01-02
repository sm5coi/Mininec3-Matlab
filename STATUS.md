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
- RunTests: 67 testfall. Impedans och strömmar jämförs med C++.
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
- Hela fjärrfältet (FarField.m, FarFieldGain.m), även verklig jord med flera
  medier och radialer (medium, boundary, radials i indatafilen). Jämfört med
  C++, gren objektorientering, i dBi, belopp och fas.
- Närfältet, E och H (NearField.m, NearFieldCalculation.m, PeakField.m).
  Jämfört med MININEC4.BAS, eftersom C++ saknar närfält.

Nästa steg, förslag:
- Rita närfältet (PlotNearField.m) och en knapp i editorn.

Bra att veta:
- Manualen MININEC(3) finns som PDF, be om den vid behov. Ekv. 48 och 54 är
  feltryckta. BASIC är rätt.
- Verklig jord påverkar bara fjärrfältet, och pulser i jorden räknas även där
  med perfekt spegelbild (rad 717 och 741-743). Det är som i BASIC.
- NearField sätter S.CSd till 'N' i sin egen kopia av S (BASIC rad 154). När
  strömmarna räknas ska den vara 'C'.
- Kör C före N i BASIC. Annars fylls matrisen med C$="N" och strömmarna blir fel.
- C6 och C8 i EllipticIntegral skiljer sig i sista siffrorna från
  manualen, men är som i BASIC. Låt dem vara.

Tips för BASIC-körning: välj utdata till fil (D, OUT.TXT) och
avsluta indatan med Q och SYSTEM. Utan terminal: pcbasic -n. Håll fallen under 20 pulser.
