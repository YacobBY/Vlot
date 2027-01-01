# Een nieuw spel van Vlot bouwen (1 januari 2027)

Zes leesspellen voor Nederlandse kinderen, een per groep van de basisschool. **Los** (groep 3) en **Leesspel** (groep 4 en 5) bestaan al. Nu beginnen Hup (2), Klopt (6), Tenzij (7) en Bron (8). Elk spel krijgt twee bouwers tegelijk: een voor **het kunstje en verhaal 1**, een voor **de vier spelletjes**. Dit is een eerste, speelbare versie: de eigenaar wil het kunstje kunnen *voelen* en aan zijn kinderen kunnen laten zien.

Lees eerst: `verhalen/0-de-rivier.md`, het verhaal van jouw spel in `verhalen/`, `AGENTS.md`, en dan jouw opdracht `spellen/<spel>/OPDRACHT-kunstje.md` of `OPDRACHT-spelletjes.md`. Alles staat in deze map.


## Waar je staat
- Jouw spel staat in `spellen/<spel>/`. In `spel/` zit de motor van Los (Godot 4.7.2, GDScript, 2D-pixelwerk, in de browser): `hoofd.gd` (schermen), `schermen/wereld/` (een plek met dieren en dingen), `kern/regie.gd` (speelt een hoofdstukje: `r.zeg`, `r.tik`, `r.lees`, `r.kies`), `kern/geluid.gd`, `kern/oor.gd` (luistert of een kind iets voorleest), `ui/` (paneel, leeskaart, portret, bordjes). Het is een kopie: verander wat je nodig hebt, gooi weg wat niet van jouw spel is, en houd de stijl van de code aan (Nederlandse namen, kort commentaar dat zegt waarom, `# SPDX-License-Identifier: GPL-3.0-or-later` bovenaan).
- Hoe Los het doet staat in `spellen/los` (`AGENTS.md`, `docs/ONTWERP.md`, `spel/verhaal/hoofdstuk1.gd` en `hoofdstuk2.gd`). Leesspel (`spellen/leesspel`, `spel/schermen/`, `spel/spelletjes/` of wat daar zo heet) heeft veel dat je kunt afkijken. **In die twee mappen, en in `spellen/baab`, lees je alleen.** Overnemen mag (GPL-3.0; zet erboven waar het vandaan komt).
- Beeld: `kast/plekken/<id>` en `kast/beeld/dieren|portretten/<id>.*` zijn klaar of worden nu getekend door andere agents (zie `productie/*.md`). Kopieer wat je gebruikt naar `spel/plekken/` en `spel/beeld/`, en draai daarna `node gereedschap/kunst/kern/index.mjs spellen/<spel>/spel/plekken` (kijk in dat script hoe het heet). Is jouw plek er nog niet, neem dan zolang een plek van Los, Leesspel (`spel/plekken/`) of Baab, en wissel hem later. Kleine plaatjes die niemand tekent maak je zelf, in dezelfde pixelstijl: `gereedschap/kunst/LEESMIJ.md`.
- Tekst van verhaal 1: een schrijver werkt op dit moment aan `verhalen/uitgeschreven/<spel>-1.md`. Begin met het kunstje en gebruik die tekst woord voor woord zodra hij er is. Is hij er niet op tijd, schrijf hem dan zelf naar het verhaal, in dezelfde toon.
- Stemmen zijn er nog niet. Zet elke gesproken zin in `spel/verhaal/zinnen.json` (`wie`, `tekst`, `kijk`) zoals Los dat doet; een zin zonder opname blijft gewoon even in beeld staan (zorg dat dat werkt: zonder fout, ongeveer 60 ms per letter). Geen online stemmen, geen geluid van internet.

## Regels die altijd gelden
- Vingers op een telefoon van 360 x 640 zijn de maat; het moet ook op een tablet (liggend en staand) en met een muis goed staan. Alles wat je aanraakt is minstens 44 x 44.
- Niets is fout, niemand zit vast, er loopt geen klok, geen punten, geen sterren, geen toets. Verder kom je door te lezen en te doen, niet door het goede antwoord aan te tikken. Blijft het kind stil, dan komt er vanzelf een hint.
- Kijk vanuit het kind: een dier zegt alleen iets over wat er op dat moment te zien of te horen is, en het spel wijst het aan.
- Geen romantiek en geen hartjes, geen varkens, geen kerst, geen verjaardagen. Geen vragen over een tekst, geen Engels of vaktaal in beeld.
- Wat een kind leest past bij zijn groep. Een lettertype dat goed leest staat in `spel/letters/`.
- Kunstje en spelletjes zijn van dit spel alleen; niets lenen uit de lijst van een ander spel (`0-de-rivier.md`).

## Hoe je werkt
- **Raak alleen jouw deel aan.** De bouwer van het kunstje is baas over `spel/` behalve `spel/spelletjes/`. De bouwer van de spelletjes werkt alleen in `spel/spelletjes/` (een map per spelletje, met een eigen scene), `spel/schermen/spelletjes/` (het menuutje) en `gereedschap/kunst/spelletjes/`. Het beginscherm laat de knop "spelletjes" zien zodra `res://schermen/spelletjes/spelletjes.gd` bestaat. Mis je iets in het deel van de ander, los het op in je eigen map.
- Geen git (dat doet de hoofdagent), niets installeren, niets online, niets veranderen buiten `spellen/<spel>/`. Losse proeven in `spellen/<spel>/tmp/`.
- Controleren: `godot --headless --path spel --import`, dan een proef zonder beeld die het hele hoofdstukje speelt (`spel/tests/speel.gd` van Los is het voorbeeld), dan `gereedschap/spel/bouw.sh` en `node gereedschap/spel/speel.mjs --foto tmp/foto/x` (browser zonder scherm, met foto's). **Kijk naar je foto's**, op 360 x 640, 360 x 780 en 1024 x 768. Vraag je af: snapt een kind zonder uitleg wat het hier kan doen? Zo niet, laat het dan zien in plaats van het te zeggen.
- De computer is gedeeld met meer dan twintig andere agents: een zware opdracht tegelijk, zet er `nice -n 10` voor, sluit browsers af, en laat niets draaien. Een opdracht die lang duurt knip je in stukken die naast elkaar kunnen, hoogstens twee tegelijk. De videokaart is bezet: niet gebruiken.
- Wat af is moet blijven werken: liever een ding dat heerlijk voelt dan vier halve.
- **Stop om 03:25** (`date`). Zorg dat het dan bouwt en speelt. Schrijf in `spellen/<spel>/STAND.md` (kunstje) of `STAND-spelletjes.md`: wat er is, hoe je het start, wat nog niet goed is, en welke beslissingen de eigenaar moet nemen.

## Je laatste bericht (dat is alles wat de hoofdagent ziet)
Hoogstens vijftien regels: wat er speelbaar is, wat je zelf gezien hebt dat het werkt (welke proeven, welke foto's), wat niet af is, en het pad van drie tot vijf foto's die het het best laten zien.
