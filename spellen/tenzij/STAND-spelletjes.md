# Tenzij: de spelletjes, hoe het ervoor staat (1 januari 2027, na het proefspelen)

**In het kort:** de wegwijzer en alle vier de spelletjes zijn speelbaar, ook in het hele spel (knop Spelletjes op het beginscherm). Een proefspeler (een kind van 10 nagespeeld) deed ze alle vier; zijn verslag staat in `PROEFVERSLAG-spelletjes.md`, en wat hij vond is opgelost (zie "Na het proefspelen").
- Proeven: `gereedschap/spelletjes/proef.sh` (een minuut of anderhalf). 24 tochten van de sluizenvaart komen uit waar een lezend kind heen wil; Raaf is in 180 spelletjes altijd dicht te krijgen; alle 19 wensen van Puntkomma kunnen uitkomen; elke dubbelzin geeft twee foto's; en `tik`: overal tikken mag, bladeren gaat niet rond, een verkeerde toeter wordt een keer tegengehouden.
- In een browser gespeeld zonder fouten in de console, en bekeken op 360 x 640, 360 x 780 en tabletmaat.
- Niet gedaan: gespeeld op een echte telefoon, door een echt kind, of beluisterd. Het geluid is op gevoel gekozen.
- Foto's: `tmp/foto/beste/` (in `voor-het-proefspelen/` staat hoe het eerst was). De laatste bouw van het hele spel met deze spelletjes erin: `tmp/uit-heel`.

## Wat er is
- **De wegwijzer** (`spel/schermen/spelletjes/`): een paal voor de stadspoort met een bord per spelletje. Puntkomma, Raaf, de duif en de bel doen iets terug als je ze aantikt.
- **Het losse woordje** (`spel/spelletjes/mits/`), bij de **stadspoort** uit de kast: acht borden en een negende waar je allebei de helften zelf kiest (512 zinnen). De wereld rekent uit wat de zin betekent (`wet.gd`), en de poort gaat voor hun neus dicht zodra het van het bord niet mag. Op het eerste bord liggen vier woordjes; bij elk bord komen er bij, tot acht. Puntkomma vraagt per bord twee of drie dingen en stempelt GOEDGEKEURD als het gebeurt, met welk woordje dan ook.
- **De sluizenvaart** (`spel/spelletjes/sluizenvaart/`): kies waar je heen wilt, en lees bij elke sluis het bord. Vlag, lamp en mast zet je om met de knoppen of op de boot zelf. Elke tocht en elk bord worden nieuw gemaakt (`regels.gd`). Zes plekken om uit te komen.
- **Raaf dicht** (`spel/spelletjes/raaf/`), op de **sluiskade** uit de kast: Bever hangt een regel op, Raaf zoekt er een gat in, en jij plakt er een strook bij. Drie borden: hoeden op de kade, zwemmen in de sluis, en 's avonds de eenden voeren. Raaf rekent echt (`zaken.gd`).
- **Dubbelzin** (`spel/spelletjes/dubbelzin/`), in de **Rechtstraat** uit de kast: *De otter zag de reiger met de verrekijker.* Je geeft de verrekijker aan een van de twee, en er komt een foto van met een onderschrift. Zijn er twee, dan valt de stempel ALLEBEI WAAR. Om de drie zinnen beschrijft Puntkomma eerst een foto en maak jij hem. Twaalf zinnen, en daarna bouw je er zelf een.

## Na het proefspelen
| wat hij vond | wat er nu gebeurt |
|---|---|
| nergens staat of het goed was | stempel GOEDGEKEURD, snippers en gejuich; kwam de wens niet uit, dan zegt Puntkomma dat na een ronde |
| lang wachten tot de dieren gelopen hebben | ze lopen sneller, en de eerste wens komt nu na 7 tellen uit; een tik op het toneel haalt een ballon weg en gaat meteen verder |
| steeds dezelfde acht woordjes | vier om te beginnen |
| het knopje rechtsboven snapte ik niet | het staat nu onderaan, met woorden: *regen aan*, *roep Geit*, *maak nacht* |
| het pijltje brengt je bij een zin die je al had | bladeren gaat niet meer rond, en er staat 3 / 9 bij |
| tik op Puntkomma: niets | hij geeft een hint, elke keer een grotere |
| "Toet!" drukken zonder lezen werkt ook, en niets zegt dat je verkeerd gaat | Puntkomma houdt je een keer per sluis tegen: *Ho! Zo gaan we naar rechts, maar naar de friet is het links.* Wie dan toch toetert, gaat gewoon |
| "mast omlaag": is dat hoe hij staat, of wat er gebeurt? | *de mast is* **omlaag** |
| lange regels, "licht voert", "vaart men", "bovendien" | korter (hoogstens 127 letters, was 162) en in gewone woorden |
| lang naar water kijken | anderhalf keer zo snel, wie onderweg toetert vaart door, en langs de kant zwaait er iemand; elke sluis doet er nu toe, en op de pijlborden springt jouw plek eruit |
| geen aankomst gezien doordat ik bleef tikken | *Nog een tocht* komt pas als het praten klaar is en de vinger rust heeft |
| bij Raaf komen de knopjes te laat | ze liggen er zodra Raaf begint te praten |
| niets zei of ik de goede koos | Bever zegt het: *Ha! Dat kunstje is hij kwijt.* of *O jee. Nu zit er juist een gat bij.* |
| de regel wordt enorm en de letters klein | het midden klapt in (*en nog 3 stukjes*; een tik klapt hem open), en het nieuwste stukje is geel |
| ik tikte op de verrekijker en er gebeurde niets | dan springen ze allebei op, en zegt Puntkomma wat je kunt doen |
| de twee plaatjes lijken op elkaar; de stempel valt over de tekst | foto's van dichtbij met een onderschrift, en de stempel staat over de foto's |
| na ALLEBEI WAAR gebeurt er niets | ze maken er ruzie over, en de pijl klopt |

## Starten
- Alleen de spelletjes: `gereedschap/spelletjes/bouw-alleen.sh`, dan staat er een webversie in `tmp/uit-spelletjes` (`node gereedschap/spel/serveer.js tmp/uit-spelletjes`).
- In het hele spel: `Hoofd.nu.ga("spelletjes")`; het beginscherm laat de knop vanzelf zien.
- Proeven: `gereedschap/spelletjes/lees.sh` (fouten in scripts), `gereedschap/spelletjes/proef.sh` (kloppen de regels, raakt niemand vast), `python3 gereedschap/spelletjes/platen.py` (bestaat elk plaatje nog; met `haal` erachter komen de plekken opnieuw uit de kast), `gereedschap/spelletjes/foto.sh mits 360x640 1 tik:woord_tenzij 4 foto:a` (foto zonder browser), `node gereedschap/spelletjes/browser.mjs --spel mits woord_als 4 foto:b`.
- Zelf stap voor stap spelen in een browser die open blijft: `node gereedschap/spelletjes/kind.mjs --map tmp/uit-spelletjes --maat 360x640 &`, en dan `curl -s localhost:7711 -d 'tik:spel_raaf 3 foto:a stand'` (`stop` sluit hem af).
- Beeld: de plekken staan in `spel/spelletjes/plekken/` (kopieen uit de kast; `gedeeld/plek.gd` leest ze). Losse spullen: `gereedschap/kunst/spelletjes/teken.sh <onderdeel>` (zie `lijst.gd`). Na nieuwe platen eerst `godot --headless --path spel --import`.
- Geluid uit de kast dat alleen de spelletjes gebruiken staat in `spel/spelletjes/geluid/`.

## Nog niet
- **Loket** (rijmen op dinsdag) is niet begonnen.
- Er zijn geen stemmen; alles staat als tekst in ballonnen.
- De rivier van de sluizenvaart is van bovenaf getekend, en zo een plek heeft de kast niet: die tekeningen zijn nog van de spelletjes zelf. `kade.png`, `poort.png` en `lucht.png` in `spel/spelletjes/beeld/` worden niet meer gebruikt.
- De terugknop van de telefoon gaat vanuit een spelletje naar de wegwijzer via een omweg (`Vanger` in `spelletjes.gd`). Netter: `hoofd.gd` eerst `scherm.terug()` laten vragen.

## Voor de eigenaar
- Puntkomma zegt u tegen het kind. De proefspeler vond dat hier en daar deftig. Hoort het bij hem, of toch liever je?
- Er is een achtste woordje bij: *zodat* (iedereen danst, zodat het regent). Mag het blijven?
