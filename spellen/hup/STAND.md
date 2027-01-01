# Hup, het kunstje en verhaal 1: hoe het ervoor staat (1 januari 2027)

Een kind van vijf kan nu heel verhaal 1 spelen, van de dauwdruppel op Kruls huisje tot de soep bij Das. Er staat nergens een letter in beeld.

## Wat er is
- **De trekharmonica** (`spel/ui/harmonica.gd`, los van het verhaal te gebruiken; bovenin staat hoe).
  - De klanken hangen als zeepbellen in de lucht, elk met zijn eigen kleur en zijn eigen mondje (`ui/mondje.gd`, 36 klanken), nooit met een letter. Een tik op een bol, en hij zegt zijn klank.
  - De afstand is de tijd: ver uit elkaar duurt *soep* 2,4 tellen, halverwege 1,0 en tegen elkaar 0,4. Een vonkje loopt van bol naar bol, zodat je de tijd ook ziet.
  - Raken ze elkaar: plop, en het hele woord klinkt. Vlug langs elkaar schuiven mag ook.
  - Een geplakt woord pak je aan een eind en draai je om als een stokje: soep is dan poes. Recht naar buiten trekken maakt los.
- **Van Haas**: een dichte harmonica van drie of vier brokken met een plaatje erop (Haas, huis, Das, soep), veel te vlug. Veeg of tik, en hij wordt langzamer, tot ze los hangen. Bij Das gaat het verder: tot hij zo langzaam praat als Krul.
- **Verhaal 1**: Soep, Pet, Boot, Maan en Das, naar de tekst van `verhalen/uitgeschreven/hup-1.md` (met de redactie erin). Elke volgorde doet iets: soep, poes en oeps; pen en nep; pan en nap; maan en naam.
- **Los spelen met de bollen** (`spel/verhaal/hoofdstuk0.gd`, de knop met drie bollen): Krul zegt steeds een ander woord, het kind plakt het, en het ding valt in het gras. Eend draait het om: kat wordt tak. Elke vierde keer zoeft Haas langs met een dichtgeknepen woord dat je eerst open moet trekken (s - o - k). Wat er ligt zegt zijn naam als je het aantikt. Ook erin: pot en top, lip en pil, maan en naam, en het geheim: *poep* achterstevoren is nog steeds poep. Hier voel je het kunstje het vlugst.
- **Het beginscherm** zonder woorden: vijf huisjes langs het paadje, Krul is de speelknop, rechts de spelletjes (sok en bal), links los spelen met de bollen. Kom je terug van een hoofdstukje, dan gaat in dat huisje het licht aan en kruipt het zilveren spoor een huisje verder. Na twee hoofdstukjes kruipt Krul in zijn huisje; een tik maakt hem wakker.
- **Zonder geluid te snappen** (na een proefspeler die een kind van vijf deed en niets hoorde, `PROEFVERSLAG-kind.md`): Krul houdt een denkballon met wat hij wil (soep, een pet) tot het er is. De allereerste keer plakt het handje de eerste twee bollen echt voor, de laatste is voor het kind. Daarna doet het voor wat er kan: schuiven, omdraaien, trekken, tikken, vegen.
- **Niemand zit vast**: werd de klont iets anders, dan hangen de bollen daarna weer in de volgorde waarin Krul het zei. Wie alleen maar tikt komt er ook: een getikte bol hupst naar zijn buur, en de harmonica van Haas springt bij elke tik en elke veeg verder open, waar je hem ook raakt.
- **Zonder stemmen**: wie praat krijgt een ballon met plaatjes en mompelt (Krul heel traag, Haas razendsnel). Zodra `spel/stem/nl/<id>.ogg` bestaat klinkt de echte stem. Bij "Voor grote mensen" zet je "Ik lees voor" aan: dan staat klein onderaan wat de dieren zeggen, om voor te lezen.

## Starten
- Bouwen: `gereedschap/spel/bouw.sh` (naar `tmp/uit`, een halve minuut). Laden de spelletjes even niet, dan bouwt hij zonder en zegt dat erbij.
- Bekijken: `node gereedschap/spel/serveer.js`. Met een nagedaan vingertje in een echte browser, met foto's: `node gereedschap/spel/speel.mjs --hoofdstuk 3 --foto tmp/foto/x [--vanaf 3] [--maat 360x780]`.
- Proeven zonder beeld: `gereedschap/spel/test.sh` (of `test.sh 2` voor een hoofdstukje). Los: `tests/tikkind.gd` (een kind dat alleen tikt) en `tests/kluns.gd` (wild trekken met twee vingers).
- In het adres: `?vanaf=3` begint halverwege een hoofdstukje.

## Waar wat staat
- `spel/kern/regie.gd`: hoe elk ding gaat (zeggen, bollen, hints, Krul die huppelt, Haas die langs zoeft). `spel/verhaal/hoofdstuk<nr>.gd`: wat er gebeurt. `spel/verhaal/zinnen.json`: wat er gezegd wordt, met de plaatjes in de ballon.
- `spel/ui/plaatje.gd`: alle plaatjes; eerst uit `beeld/woorden1` van de tekenaar, en wat daar niet in zit tekent hij zelf.
- `gereedschap/stem/klank.py`: klanken en woorden uit Los, bijgeknipt, en woorden die geplakt zijn. `gereedschap/geluid/maak.py`: de eigen geluidjes en het gemompel.

## Wat nog niet goed is
- De proefspeler speelde een versie van voor deze verbeteringen. Laat hem, of liever een echt kind, het nog eens proberen.
- **Ik kan het niet zelf horen.** Lengte en sterkte zijn nagemeten, meer niet. Het luisterprogramma van Los verstond *poes*, *pet* en *sok* alleen met een lijstje van twaalf woorden erbij; *soep* hoorde het als "snoep", en de klanken vlak achter elkaar in de harmonica verstond het niet. Iemand moet luisteren voor een kind dit krijgt.
- **Woorden die geplakt zijn uit losse klanken** (soep, poes, pet, en bijna alles wat Haas zegt): `spel/stem/klanken.json`, "geplakt". Het is geen stem. Leg een echte opname in de map `stem/woord` van Los en draai `klank.py` opnieuw: dan neemt hij die.
- De *g* (van *weg*) is nagemaakt met ruis; een goede opname ontbreekt.
- Een paar kleine dingen uit de tekst ontbreken: het groene oog van de poes (Maan), de kikker op het dak van de put (Boot), de lepels en het raam (Das).
- Nog niet op een echte telefoon geprobeerd.
- De plaatjes zijn van de tekenaar (`beeld/hup_spul`, `hup_weg`, `hup_woord`, `woorden1`, en dieren als `krul@onder` en `das@pyjama`), met `productie/gaten-hup-wissel.py` op hun plek gezet. Wat daar niet in zit tekent `ui/plaatje.gd` zelf. De huisjes op het beginscherm zijn nog van mij; `hup_titel` ligt klaar in de kast.
- **Wat waar geprobeerd is.** Zonder beeld: elk hoofdstukje van begin tot eind, met drie soorten kinderen en met weglopen (`test.sh`). In een echte browser, in stukken: Soep vanaf Haas, Boot vanaf het aftellen en Maan vanaf "is het al morgen" tot het eind, op de versie van 03:05, vlak voor de nieuwe platen; Maan van de slapende dieren tot het licht ook. Het begin van Soep op een versie van vlak daarvoor. Das vanaf de keuken tot het eind met de nieuwe platen (03:20). Pet, het begin van Boot en het begin van Das alleen op een oudere versie, van voor de denkballon en de nieuwe platen. De spelletjes heb ik na mijn veranderingen alleen zonder beeld en met foto's nagekeken, niet in een browser, en de put niet met een echte microfoon.
- Uit de kopie van Los zijn dertien bestanden weg die met letters en lezen te maken hadden (`kern/schrijver.gd`, en `ui/leeskaart`, `leeszin`, `letter*`, `naambord`, `paneel`, `tekenvlak`, `veegwijzer`, `woordbord`). In Los staan ze nog.

## Wat de eigenaar moet beslissen
1. **De losse klanken** komen van Los. Klinken de *p* en de *t* in deze bollen goed, zonder "uh"? En de *d*: die duurt een halve tel.
2. **De stemmen** van Krul, Eend, Haas, Geit en Das (`zinnen.json` heeft bij elke zin hoe hij gespeeld wordt).
3. **Het gemompel** tot er stemmen zijn: leuk genoeg, of liever stil?
4. **De denkballon** verklapt al wat het woord wordt voor het kind het hoort. Zonder stemmen moet dat; mag hij weg (of later komen) als de stemmen er zijn?
5. **Omdraaien als een stokje** heb ik erbij bedacht, omdat het verhaal "draai je ze om" zegt. Losse bollen langs elkaar schuiven kan ook.
