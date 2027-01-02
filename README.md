# Mininec3-Matlab

MININEC3 (J.C. Logan och J.W. Rockway, 1986) omskrivet från BASIC till Matlab.
Programmet beräknar strömmar och matningsimpedans för trådantenner, i fri rymd
eller över perfekt ledande jord. Det fungerar i Matlab och GNU Octave.

Matlab-versionen har samma funktioner och samma indatafiler som C++-versionen,
[Mininec-Claude](https://github.com/sm5coi/Mininec-Claude) tagg v0.1. Den är
facit, tillsammans med `mininec4/MININEC4.BAS` i samma repo.

Siffrorna i kodens kommentarer är MININEC3:s radnummer. BASIC-listningen finns
i `MININEC3.doc`. Samma rad i `MININEC4.BAS` har tio gånger så högt nummer,
till exempel 497 och 4970.

## Köra

Starta i programmets mapp:

    MainProgram('MININEC_L.INP')

Utan filnamn läses `MININEC_DIPOLE.INP`. Allt skrivs på skärmen.

Resultatet kan sparas i en struct för egna beräkningar:

    S = MainProgram('MININEC_L.INP');
    abs(S.CurrX)                % strömmen i varje puls (ampere)

## Skriva en indatafil

`WriteInputFile` skriver samma struct som `InputFile` läser:

    inp = InputFile('MININEC_L.INP');
    inp.frequency = 300;
    WriteInputFile('NY.INP',inp)

Innehållet kontrolleras först. Är något fel lämnas en befintlig fil orörd.

## Editor

    InputEditor                     % ny antenn, börjar med en dipol
    InputEditor('MININEC_L.INP')

Tabeller för trådar, källor och laster till vänster, antennen till höger.
Figuren ritas om efter varje ändring och fel visas i rött längst ner.
`+` lägger till en rad: en ny tråd börjar där den förra slutar. `-` tar bort
den markerade raden. Decimalkomma ändras till punkt.

`Beräkna` visar impedans, SWR och effekt för varje källa. `Frekvenssvep` ritar
R, X och SWR i en ny figur. Samma knapp avbryter ett svep som pågår.

## Frekvenssvep

    FrequencySweep('MININEC_L.INP',280:1:320)           % ritar R, X och SWR
    r = FrequencySweep('MININEC_L.INP',280:1:320);      % r.f, r.pulse, r.Z

Laster R + jX är lika för alla frekvenser. Använd `sload` för laster som ska
följa med frekvensen.

## Rita antennen

    PlotGeometry('MININEC_L.INP')

Visar trådar (T1, T2, ...), pulsnummer, källor och laster. `5,10` betyder två
pulser i samma knutpunkt. I stället för ett filnamn går det bra med structen
från `InputFile`. Källor och laster behöver inte stämma: pekar någon på en puls
som inte finns står det i rubriken.

## Testa

    RunTests

Alla testfall ska vara `ok`. Impedans och strömmar jämförs med C++-versionen
(`tests/facit`). Största tillåtna avvikelse är 1e-4. I Octave från terminalen:

    octave --no-gui --eval RunTests

## Indatafilen

    environment -1
    frequency 299.8
    4 0 0 0      0 0     0.191 0.004
    6 0 0 0.191  0 0.309 0.191 0.004
    source 1 1 0

| Rad | Betydelse |
|-----|-----------|
| `environment` | `1` = fri rymd, `-1` = jord, perfekt ledande om `medium` saknas |
| `frequency` | frekvens i MHz |
| trådrad | antal segment (heltal, minst 1), ände 1 (x y z), ände 2 (x y z), radie. Allt i meter. |
| `source` | puls, spänning i volt, fas i grader. En rad per källa, högst en källa per puls. |
| `load` | puls, resistans och reaktans i ohm. Valfri. En rad per last, högst en last per puls. |
| `sload` | S-parameterlast: puls, grad och sedan två tal för varje potens av S, se nedan. Valfri. |
| `medium` | dielektricitetskonstant och S/m, se Verklig jord. Valfri. |
| `boundary` | gräns mellan medier: `1` = rak, `2` = cirkulär. Krävs vid flera medier. |
| `radials` | antal jordradialer och trådradie. Valfri. |

### S-parameterlast

Impedansen är en kvot av två polynom i S = jω, så lasten följer med när
frekvensen ändras. Efter graden kommer täljarens och nämnarens koefficient för
S^0, sedan för S^1 och så vidare. R anges i ohm, L i µH och C i µF
(1 pF = 1e-6 µF).

| Last | Impedans | Rad |
|------|----------|-----|
| R och L i serie | R + SL | `sload puls 1  R 1  L 0` |
| R, L och C i serie | (1 + S RC + S² LC) / (S C) | `sload puls 2  1 0  RC C  LC 0` |
| Trap: R och L i serie, C parallellt | (R + S L) / (1 + S RC + S² LC) | `sload puls 2  R 1  L RC  0 LC` |

`R`, `L`, `RC` och så vidare byts mot uträknade tal. Exempel: en trap på puls 8
med R = 2 ohm, L = 0.02 µH och C = 5 pF:

    sload 8 2  2 1  0.02 1e-5  0 1e-7

### Verklig jord

    environment -1
    medium 13 0.005

Raden anger markens relativa dielektricitetskonstant och ledningsförmåga i S/m.
Utan `medium` är jorden perfekt ledande. Marken påverkar bara fjärrfältet.
Strömmar och impedans räknas alltid med perfekt ledande jord, som i MININEC3.
Resultatet är därför bäst när marken närmast antennen leder bra.

Flera medier skrivs inifrån och ut. Från och med det andra anges också var mediet
börjar och dess höjd, i meter:

    environment -1
    boundary 1
    medium 13 0.005
    medium 4 0.001  9 -2
    medium 80 5  25 -6

Här börjar medium 2 vid 9 m och ligger på höjden -2 m, och medium 3 börjar vid
25 m på höjden -6 m. Vid rak gräns (`boundary 1`) är avståndet x-koordinaten. Vid
cirkulär gräns (`boundary 2`) är det radien från origo. Medium 1 har alltid höjden 0.

Jordradialerna utgår från origo och når till slutet av medium 1. Det krävs därför
cirkulär gräns och minst två medier, men de kan ha samma värden. 120 radialer som
är 10 m långa, med trådradien 1 mm:

    environment -1
    boundary 2
    medium 13 0.005
    medium 13 0.005  10 0
    radials 120 0.001

Modellen gäller täta jordnät. Manualen rekommenderar minst 100 radialer.
Radialerna påverkar inte heller matningsimpedansen.

Formatet är samma som i C++-versionens gren `objektorientering`, utom att raden
`farfield` inte finns här. Den ger felet `Bad line`.

### Regler

Tal skrivs med decimalpunkt. En rad med något extra på slutet, till exempel en
kommentar, ger felet `Bad line`.

Pulsernas nummer står i geometritabellen som programmet skriver ut. Hur trådar,
pulser och kopplingar fungerar beskrivs i C++-versionens
[docs/GEOMETRI.md](https://github.com/sm5coi/Mininec-Claude/blob/v0.1/docs/GEOMETRI.md).

## Så hänger programmet ihop

    MainProgram
      InputFile                     läser och kontrollerar indatafilen
      FrequencyInput                våglängd och värden som beror på frekvensen
      EnvironmentInput              jordens egenskaper, används av FarField
      GeometryInput                 trådar, pulser och brytpunkter
        Connections                 vilka trådändar som sitter ihop
        GeometryOutput              skriver ut geometrin
      ExcitationInput               sätter källorna
      LoadsInput                    kontrollerar lasterna och skriver ut dem
      ImpedanceMatrixCalculation    fyller matrisen och räknar ut strömmarna
        Beta_247_315                ett element i matrisen
          VectorPotentialPsi
          Sub_273_312               skalärpotentialens del
            ScalarPotentialPsi
        AdditionOfLoads             lägger till lasterna på diagonalen
        MatSolve                    högerled och lösning
      SourceData                    skriver ut ström, impedans och effekt i källorna
      PrintCurrents                 skriver ut strömmarna tråd för tråd

`VectorPotentialPsi` och `ScalarPotentialPsi` beräknar integralen psi på samma sätt:

    RelativeVectors                 vektorer till integrationens gränser
    IntegratePsi                    Gausskvadratur
      KernelEval                    kärnan
        EllipticIntegral            elliptisk integral

Programmet har inga globala variabler. Allt finns i structen `S`, som skickas
till funktionerna. Fälten beskrivs i `MainProgram.m`.

## Fjärrfält

    S = MainProgram('MININEC_L.INP');
    PlotFarField(S)                             % strålningsdiagram
    PlotFarField(S,90,30)                       % azimut 90, elevation 30 grader
    FarFieldCalculation(S,0:15:90,0:30:90)      % tabell: zenit, azimut
    [v,h,t] = FarFieldGain(S,45,30);            % dBi: vertikal, horisontell, total

Zenitvinkeln räknas från z-axeln, så 90 är horisonten. Elevation är 90 minus
zenitvinkeln. Värdet -999 betyder att fältet är noll. Utan vinklar går
diagrammets snitt genom den största strålningen. I editorn finns samma diagram
på knappen `Strålningsdiagram`.

## Närfält

    S = MainProgram('MININEC_L.INP');
    NearFieldCalculation(S,'E',0.5,0,0:0.1:1)       % tabell, elektriskt fält
    NearFieldCalculation(S,'H',0.5,0,0:0.1:1,100)   % magnetiskt fält vid 100 W
    E = NearField(S,'E',0.5,0,0:0.1:1);             % V/m, kolumner x, y, z
    H = NearField(S,'H',0.5,0,0:0.1:1);             % A/m
    PeakField(E)                                    % största värdet i varje punkt

Punkterna anges som x, y och z i meter. I tabellen räknas alla kombinationer. I
`NearField` hör x(1), y(1) och z(1) ihop, och så vidare. Fälten är komplexa
toppvärden. Utan effekt som sista värde används effekten från källorna, `S.PWR`.

Resultatet är noggrant på mer än en segmentlängds avstånd från trådarna.
Verklig jord (`medium`) påverkar inte närfältet, som i MININEC3.

I BASIC måste strömmarna räknas med `C` innan man väljer `N`. Annars räknas de
utan den exakta kärnan, eftersom rad 154 bara ser kommandot, och blir fel.

## Finns inte ännu

- Närfältet i editorn och som diagram.
- Menyn i BASIC. Programmet kör rakt igenom, som C++-versionen.

## Licens

Matlab-koden har MIT-licens, se `LICENSE`.

Originalprogrammet MININEC3 är skrivet av J.C. Logan och J.W. Rockway vid Naval
Ocean Systems Center (NOSC). Deras BASIC-listning i `MININEC3.doc` omfattas inte
av licensen här.
