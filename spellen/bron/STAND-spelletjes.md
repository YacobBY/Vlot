# Bron, de spelletjes: hoe het ervoor staat (1 januari 2027)

## Wat er is
- **Het menuutje** (`spel/schermen/spelletjes/spelletjes.gd`): een pagina met kleine advertenties. De advertenties met een plaatje zijn de spelletjes, de andere zijn grapjes. Een spelletje dat er nog niet is, staat er vanzelf niet bij.
- **Schrappen** (`spel/spelletjes/schrappen/`): vijftien koppen. Veeg een woord weg, en de foto rekent uit wat er nu gebeurt (`koppen.gd`, een functie per kop; alle 4081 grepen uit de woorden zijn nagerekend). Weggestreepte woorden liggen als strookjes onder de foto: een tik en ze staan er weer. Past de kop, dan kun je drukken, en iemand uit de stad vindt er iets van.
- **De uitsnede** (`spel/spelletjes/uitsnede/`): drie grote foto's (kade, gracht, markt). Schuif het kader, trek aan een hoek, of knijp met twee vingers; kop en bijschrift veranderen meteen mee (`fotos.gd`: regels per verhaal, en anders beschrijft het spel zelf wie er staan en hoe). Na "In de krant" schrijven er lezers, en schuift de foto open: dit stond er net buiten.
- **Het gerucht** (`spel/spelletjes/gerucht/`): zes snavels op een lijn, en jij bent de derde. Elke snavel heeft een vaste gewoonte (Eend verstaat het verkeerd, Gans maakt er eten van, Papegaai zegt alles dubbel ...); jij verandert een woord. `roddel.gd` rekent dat echt uit, met ruim zestig dingen, en zoekt op klank wat op elkaar lijkt (boot, brood). Reiger zegt het deftig, en de stad gelooft het: het plaatje wordt opgebouwd uit de laatste zin. Duizend geruchten nagerekend met `foto.sh reken proef_roddel.gd`.
- **Erbij geweest** (`spel/spelletjes/getuige/`): een film van acht tellen die het spel zelf verzint (`film.gd`: wie, welke kleur, hoeveel, wie eerst, wat er viel). Je vertelt wat je zag, met losse woorden en een schuifje, en dan spelen jouw versie en de echte tegelijk. Geen cijfer, wel een zin over waar jouw ogen naar keken, en een pijl bij wat niemand vroeg (een kast die zelf wegloopt, een krab met een sok).

## Hoe je het start
- In het spel: `Hoofd.nu.ga("spelletjes")`, of meteen een spelletje: `Hoofd.nu.ga("spelletjes", {"spel": "schrappen"})`. In de browser kan het ook met `?spelletje=schrappen` zodra dit scherm opengaat.
- Foto's zonder browser: `gereedschap/kunst/spelletjes/foto.sh kopie`, dan `gereedschap/kunst/spelletjes/foto.sh schrappen 720x1280 wacht:1 foto:a` (staat in `tmp/sp/foto/`).
- Alle koppen narekenen: `gereedschap/kunst/spelletjes/foto.sh reken proef_koppen.gd`; een vel met alle taferelen: `foto.sh vel proef_koppen.gd <naam> water brood`.

- In de echte browser doorspelen, met een vinger: `gereedschap/spel/bouw.sh tmp/uit-sp`, dan `node gereedschap/kunst/spelletjes/speel.mjs --dpr 1 --spel schrappen,uitsnede` (foto's in `tmp/sp/web/`). Traag op een volle computer; doe hoogstens twee tegelijk.
- Passen de mooiste koppen? `foto.sh reken proef_passen.gd`. Een nieuwe kop: zet hem in `koppen.gd` met `mooi` (een vondst die je makkelijk mist) en `tip` (wat Enzo daar na het drukken over laat vallen).
- Alle geruchten: `foto.sh reken proef_roddel.gd`. Of elk verhaal in de grote foto's te vinden is: `foto.sh reken proef_foto.gd`.
- Let op bij slepen: gebruik `vinger(e)` uit `gemeen/spelletje.gd`. Op een laptop met aanraakscherm maakt Godot van de muis geen vinger.

## Beeld, letters en geluid
- Alles in `spel/spelletjes/beeld/` komt uit code: `gereedschap/kunst/spelletjes/bak.sh spul`, `bak.sh breed <naam>`, en dan `vel.py`. Dieren en deeltjes komen uit `kast/` en uit Leesspel (GPL-3.0, zelfde eigenaar). Geluid: `geluid.py`, uitgerekend.
- De krantenletters zijn die van het kunstje (`spel/letters/Kop-Bold`, `Krant-Bold`, `Krant-Regular`); alleen de schuine staat in `spel/spelletjes/letters/`.

## Wat ik gezien heb
- In de echte browser op 360 x 640: alle vier de spelletjes, zonder fouten in de console. Slepen met een echte vinger en knijpen met twee werkt (`gereedschap/kunst/spelletjes/vinger.mjs`), en slepen met de muis ook.
- Op 1024 x 768 in de browser: alleen het menuutje en Schrappen. De andere drie zag ik op tabletmaat alleen zonder browser (1080 x 1440); op 360 x 780 zag ik Schrappen, De uitsnede en het menuutje, ook zonder browser.
- Nagerekend: 4081 grepen uit de koppen, of elke hele kop te lang is en elke mooie vondst wel past, 208 zinnen in de ballon van Enzo, duizend geruchten, en 16050 kaders op de drie foto's (elk verhaal is te vinden, samen ruim 180 verschillende koppen).
- Een speelbare webversie staat in `tmp/uit-sp` (`node gereedschap/spel/serveer.js` laat zien hoe je hem opent). De mooiste foto's staan in `tmp/sp/mooi/`.

## Nog niet
- Geen stemmen: alles wordt gelezen. De terugknop van de telefoon gaat vanuit een spelletje meteen naar het beginscherm (`hoofd.gd` vraagt het niet eerst aan het scherm; `spelletjes.gd` heeft er wel al een `terug()` voor).

## Wat de eigenaar mag beslissen
1. De burgemeester van Monding is in de spelletjes een **olifant** met een hoge hoed (uit Leesspel). Goed, of wordt het iemand anders?
2. "Geit eet buurman op" en "Wezel tilt een poot op" (bij de lantaarn) zijn een tikje ondeugend. Mag dat?
3. Bij Het gerucht kun je alleen uit woorden kiezen die het spel aanbiedt. Wil je ook zelf een woord kunnen typen?
