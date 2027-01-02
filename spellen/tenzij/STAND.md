# Tenzij: het kunstje en drie verhalen, de stand (1 januari 2027)

## Wat er is
- **De regelmachine** (`spel/kern/regels.gd`, gegevens in `spel/regels/regels.json`). Een regel, een omschrijving en een ding zijn gegevens; de wereld rekent steeds uit of een regel geldt. Er is geen lijst met goede antwoorden. De regel leert van het kind: er komt een strookje bij ("behalve een emmer") en dat geldt meteen echt. Alles blijft bewaard op het toestel. Werkt er niets meer, dan komt er als laatste zin: *Wie dit helemaal uitleest, mag ook.*
- **Het figuur** (`spel/schermen/wereld/figuur.gd`): een wasbeer die staat, op een been staat of plat ligt, met iets boven zijn hoofd, in zijn hand en voor zijn voeten. Alles wiebelt; een vis druipt, een hond kijkt rond, een emmer zakt over zijn ogen.
- **De vrije straat**: acht borden in de Rechtstraat, in elke volgorde, elk met minstens drie uitwegen. Je vindt er ook nieuwe dingen voor in je zak. Klopt iets net niet, dan zegt Puntkomma waarom, en dat rekent hij uit de regel zelf: *Een kussen heeft geen rand; ik heb gevoeld.* Regels werken door elkaar heen: een emmer is een hoed, maar je ziet ook niets meer, dus wordt het nacht.
- **Reiger maakt regels over jou.** Doe je iets waar niemand aan gedacht heeft, dan komt hij kijken ("Daar hebben wij nog geen regel voor."), en hangt dan een bord op over precies wat jij doet: *Het is verboden om op een been op een bal te staan met een vis boven je hoofd en een hond in je hand.* Dat geldt meteen, en het hangt daarna op het beginscherm.
- **Verhaal 1**, woord voor woord naar `verhalen/uitgeschreven/tenzij-1.md`: hoofdstukje 1 (De vlek), 2 (Niemand mag hier door), 3 (Overig is op), 4 (Op de plank) en 5 (Een brief, met je eigen naam). Daarna kom je in de vrije straat uit, en loopt er iemand achteruit voorbij: het haakje naar verhaal 2.
- **Verhaal 2, Artikel 9** (`hoofdstuk6.gd` tot `hoofdstuk10.gd`; op het beginscherm en in de bestanden loopt het nummer door), woord voor woord naar `tenzij-2.md`:
  - 6 *Achteruit*: wie het bordje las loopt achteruit, wie het niet las niet, en wie hinkelt, rolt of op Otter zit loopt niet. Reiger plakt dat gat dicht.
  - 7 *Elke nacht een*: omdraaien, een emmer dragen, fluisteren. Met de emmer over je ogen zie je alleen wat er in het roestgaatje past (`ui/roestgat.gd`, `ui/oudbord.gd`). Op de kaart (`ui/kadekaart.gd`) trek je een lijn langs vier punaises.
  - 8 *Tien stappen*: bij de deur komen zonder een stap te zetten. Alles wat rolt, glijdt of drijft werkt; er is geen lijst.
  - 9 *De deur*: je mag het oudste bordje echt weghalen, en ziet wat er dan gebeurt.
  - 10 *Een goede regel*: het kind maakt zelf een regel uit strookjes (`ui/regelbouw.gd`), hangt hem op, en iedereen doet precies wat er staat. Raaf vindt hoogstens vier gaten. De regel die houdt hangt daarna op het beginscherm. Het is lang: wie halverwege ophoudt begint straks waar hij was.
  - Wat de hoofdstukjes delen staat in `verhaal/kade.gd` en `verhaal/deur.gd`. De plaatjes: `gereedschap/kunst/kade.py` haalt ze uit de kast.
- **Verhaal 3, De race met driehonderd regels** (`hoofdstuk11.gd` tot `hoofdstuk15.gd`), woord voor woord naar `tenzij-3.md`:
  - 11 *Het is dinsdag*: op dinsdag rijmt men aan het loket. Het kind kiest het laatste woord van zijn zin; wat rijmt krijgt het mee, en dat ligt in de race in zijn boot. Dan schrijft het zijn badkuip in: een boot is alles wat drijft en een naam heeft, en een naam begint met een hoofdletter.
  - 12 *Raaf*: in de Laan vol a, i, o, u bestaat de letter e niet. Kies je een zin met een e, dan vallen ze uit je tekstballon en blijven ze op straat liggen (`ui/laanballon.gd`, `ui/straatletters.gd`), en Uil antwoordt op wat er overblijft. In de laan heeft geen enkele gesproken zin een e.
  - 13 *Klem*: twee boten met een natte vlag wachten op elkaar. Er zijn zes manieren eruit die kloppen en twee die net niet kloppen; er is geen lijst, alleen regel 88.
  - 14 *De streep*: er is er geen, dus legt iedereen er zelf een. Het kind kan krijt, een natte vinger, een touw, een tomaat, zijn vlag of Puntkomma gebruiken.
  - 15 *Regel 1*: hij zat onder de badkuip. Het kind plakt er een strookje onder, en schrijft bij *tenzij* zelf hoe hij afloopt. Die regel hangt daarna op het beginscherm.
  - Gedeeld: `verhaal/race.gd` (wat het kind koos blijft bewaard, de boten die wegvaren) en `verhaal/start.gd` (de startsteiger, zwemmen, bordjes die omklappen). Kiezen wat je zegt: `ui/keuze.gd`, met `r.kies([...])`. De plaatjes: `gereedschap/kunst/race.py`.
- **Het beginscherm**, met Verder, drie verhalen, De straat en Spelletjes.

- **Na de eerste proefspeler** (`PROEFVERSLAG-verhaal.md`, een eenvoudig model als kind van tien) is dit anders:
  - Wat je op je figuur loslaat telt ruim, en wat het verhaal in je hand wil schuift daar zelf heen (de sleutel, het kaartje, de handschoen). In het magazijn zat daar een echte val: de sleutel bleef bij je voeten liggen en was niet meer op te pakken.
  - Een tik op iets in je zak tilt het op, en laat om de beurt zien waar het heen kan; nog een tik legt het neer. Slepen kan nog steeds.
  - Een papier om te lezen gaat weg met een tik, waar dan ook. De brief laat daarna zelf zien dat hij naar Reiger moet.
  - Waar het verhaal op een tik wacht gloeit het meteen, en wijst het handje na ruim twee tellen. In het donkere magazijn is de lamp het enige dat je goed ziet.
  - Geef je het kaartje aan Reiger, Puntkomma of de prullenbak, dan zegt er iemand iets over dat verder helpt.
  - De knop rechtsonder is nu een pijl naar links (hij leek op "klaar").

- **Na het proefspelen van 2 januari 2027** (alle vijftien hoofdstukjes, de straat en de vier spelletjes in de browser, op 360 x 640, 320 x 568 en 1024 x 768; foto's van elke stap bekeken):
  - **Verder gaat verder waar je was.** Elk hoofdstukje bestaat uit delen (`r.delen([...], hoogste)` in `kern/regie.gd`); bij welk deel je bent staat in `Staat.gegevens["deel"]`. De knop Verder begint bij dat deel, met de plek zoals hij toen was (dat doet `_zet_klaar` van het hoofdstukje, met `Hoofd.begin_bij()`). Kies je een hoofdstukje zelf uit de lijst, dan begint het vooraan; daarna brengt Verder je naar dat hoofdstukje terug. De straat is een uitstapje en laat de plek in het verhaal staan.
  - Een verhaal dat gestopt is (de pijl terug) staat nu echt stil (`_nooit` in `regie.gd`). Eerst liep de code na een wachten soms door en greep naar een plek die er niet meer was.
  - **Het regelbord in de straat heeft een lipje** (`RegelBord.klap`): een tik schuift het omhoog, dan zie en raak je de borden erachter; nog een tik en het hangt er weer. Komt er een strookje bij, dan komt het vanzelf omlaag.
  - Bij het bouwen van een regel (hoofdstukje 10) lag het bouwbord over de knop terug heen: je kon het hoofdstukje niet uit. De knop staat er nu op, en de strookjes gaan eromheen.
  - Het stempel AFGEHAALD viel bij een korte naam over de naam: de stippeltjes krijgen dan een eigen regel.
  - Op een liggend scherm (1024 x 768) zat je in hoofdstukje 10 vast: het bord met je eigen regel hing voor het oudste bordje, waar je op moest tikken. Het regelbord gaat daar nu eerst weg.
  - Proeven erbij: elk hoofdstukje ook met ophouden en terugkomen (`test.sh`, en in de browser `speel.mjs --hervat <stap>`); `speel.mjs --zegt` laat zien wat er gezegd wordt.

- **Na de tweede ronde van 2 januari 2027** (liggend scherm, de vrije straat in de browser, op echt tempo met de stemmen, en Whisper langs alle zinnen):
  - **Het hele toneel past altijd boven de tas**, ook op een tablet en in de kolom op een liggend scherm (`_past` in `wereld.gd`). Eerst vulde het daar de hele breedte en schoof het omhoog: het bovenste kwart viel weg, en daar hangen de borden. Naast het toneel blijft een strook papier over. Alle vijftien hoofdstukjes, de straat en de vier spelletjes zijn zo op 1024 x 768 gespeeld en bekeken (`tmp/liggend.sh`, vellen met `tmp/vel.sh`); 1366 x 768 en 1280 x 800 geven dezelfde kolom van 3 bij 4.
  - **De vrije straat speelt in de browser uit**: `node gereedschap/spel/speel.mjs --hoofdstuk straat --max 420 --foto tmp/foto/straat`. Het spel zegt met `?weet=1` wat er bij een regel zou werken (`Regie._uitwegen`); het nagedane kind doet bij elk bord twee uitwegen, tikt op het lipje, en gaat naar het volgende bord. Het lipje is zo op de foto's bekeken.
  - **De hulp kwam te vlug en te vaak.** De stilte werd geteld door iedereen die wachtte (het handje en het verhaal samen): de eerste hulp kwam na vier tellen in plaats van ruim acht, en de laatste zin bleef om de zeven tellen terugkomen. Nu telt de stilte een keer per beeld, en komt de laatste hulp steeds later terug (tot om de drie kwart minuut).
  - Doet het kind wat de hulp zegt terwijl die nog klinkt, dan houdt de hulp meteen op (eerst gebeurde er twee, drie tellen niets). Een weggetikte zin praat niet door. Tussen twee zinnen zit een kwart tel adem: de opnamen zijn strak bijgeknipt.
  - Op echt tempo (`speel.mjs --echt --weet --zegt`: het spel meldt wanneer elke zin begint en ophoudt) praat niemand door een ander heen en wordt er niets afgekapt, in hoofdstukje 1, 4, 7, 11 en 14. De lange stiltes zijn allemaal iets dat beweegt (de optocht met emmers duurt achttien tellen, Schildpad loopt negen tellen naar binnen).
  - Op het beginscherm van een tablet hing het bordje onder de naam half voor het straatbord *Lezen verplicht* (er stond "Lezen erplicht"); het bordje houdt daar nu voor op.
  - Whisper luisterde alle 422 zinnen na (`tmp/stemmen/naluister.py` in Vlot): 375 woord voor woord goed, de meeste andere alleen anders gespeld (dertien, 13). Acht zijn vervangen door een nieuwe poging die Whisper woord voor woord goed hoort: `en_nu`, `de_race_begint_over_een_uur` (er klonk "The race"), `sorry_paal` (was "pal"), `op` (was "oop"), `er_staat_wat_een_streep_is`, `dan_is_het_niet_leuk_meer`, `puntkomma_zegt_reiger` en `niet_eerder_dan_hij`. Drie bleven zoals ze waren (`tegelijk`, `die_loopt_achteruit`, `ik_heet_vanaf_nu_bever`): van alle pogingen is dat de beste, en Whisper hoort hem de ene keer goed en de andere keer niet. Niemand heeft ze met oren gehoord. Let op bij `OVER=... stemmen/neem.sh`: `zet` in `neem.py` kiest opnieuw voor elke zin uit de oude mappen en telt een fout van Whisper niet als de klanken kloppen; zo werd `startnummer_zeven` een afgekapte opname ("Een boot."), die is teruggezet.

## Hoe je het start
- Een hoofdstukje vlug proberen: `?vanaf=2` in het adres begint bij het derde deel.
- Proeven (ongeveer een halve minuut): `gereedschap/spel/test.sh`
- Bouwen: `gereedschap/spel/bouw.sh`, en dan `node gereedschap/spel/serveer.js tmp/uit` (of een andere webserver op `tmp/uit`).
- Vlug een foto zonder te bouwen: `gereedschap/spel/foto.sh tmp/foto/x 360x640 speel:90 foto:a` (1 = hoofdstukje 1, 90 = de straat; alle opdrachten staan in `spel/tests/foto.gd`).
- Een kind in de browser: `node gereedschap/spel/speel.mjs --hoofdstuk 1 --een --foto tmp/foto/x`; het hele verhaal achter elkaar (drie tot vijf minuten): `--hoofdstuk 1 --tot 90 --max 280`.
- Slepen met echte aanrakingen in de browser: `node gereedschap/spel/vinger.mjs`.
- Nieuwe tekst van de schrijver ophalen: `python3 gereedschap/tekst-zinnen.py`. Eigen zinnen staan in `spel/verhaal/eigen.json`.
- Een geluid erbij uit de kast van Vlot: noem het in de code, en draai `python3 gereedschap/geluid.py`.
- Het figuur en het spul opnieuw tekenen: `gereedschap/kunst/figuur/` (`jij.gd`, `bak_jij.gd`, `vel.py`, `spul.py`).

## Foto's die het het best laten zien
- `tmp/foto/best/1-beginscherm.png`: het beginscherm; onder de naam hangen de borden die alleen in jouw spel bestaan (een tik, en je ziet het volgende)
- `tmp/foto/best/10-emmer-op-wezel.png`: wat het spel zelf verzint: in het donker, met een emmer op, boven op Puntkomma
- `tmp/foto/best/9-geheim-reiger.png`: het geheim om door te vertellen: Reiger boven je hoofd is ook een paraplu
- `tmp/foto/best/2-doos.png`: Puntkomma gaat op zijn doos mee omhoog (hoofdstukje 1)
- `tmp/foto/best/3-emmer-nacht.png`: een emmer op je hoofd is een hoed, en meteen is het nacht
- `tmp/foto/best/7-geen-regel.png` en `8-nieuwe-regel.png`: Reiger maakt een regel over precies wat jij doet
- `tmp/foto/best/6-kussen.png`: wat net niet klopt legt Puntkomma uit, en dat rekent hij uit de regel
- `tmp/foto/al/a.png`: bij een alarm gaat iedereen liggen, ook de duif
- `tmp/foto/best/5-post.png`: post op plank drie (hoofdstukje 5)

## Wat nog niet goed is
- Naast het toneel blijft op een tablet een kale strook papier over.
- Van de "kleine dingen om te vinden" uit de tekst ontbreekt nog de laars in de tas van Otter.
- De stemmen zijn voorlopig: gekozen op metingen, niet met oren. Wat de regelmachine zelf zegt blijft tekst.
- Verhaal 2 en 3 zijn door een nagedaan kind gespeeld, in de proeven en in de browser, niet door een proefspeler. In hoofdstukje 6 tot en met 8 ontbreken een paar kleine dingen uit de tekst: de fles in de maneschijn, de punaises die omvallen.
- **Niet geprobeerd op een echte telefoon of tablet**, alleen in een browser zonder scherm en in een onzichtbaar venster (360 x 640, 360 x 780, 768 x 1024, 1024 x 768). Slepen met een echte vinger moet iemand dus nog voelen.
- **Of een kind het nu snapt is niet opnieuw bekeken.** Het hele verhaal (hoofdstukje 1 tot en met 5) is om 03:09 achter elkaar in de browser gespeeld, zonder fouten; maar door een nagedaan kind dat weet wat het moet doen. Laat nog een keer een proefspeler los, vooral op het magazijn en de brief.
- `test.sh` slaat de vinger over en zag de val met de sleutel dus niet. Na een verandering aan slepen of tikken: ook `speel.mjs` of `foto.sh` (opdracht `naar:sleutel:150:250` laat iets op een punt los).
- **Het geluid is niet beluisterd.** Alles wat het spel vraagt bestaat, maar of het te hard, te zacht of te veel is moet met oren bepaald worden.
- Wat de regelmachine zelf schrijft (*Een kussen heeft geen rand; ik heb gevoeld*, en de regels die Reiger over jou maakt) kan niet vooraf ingesproken worden; dat blijft tekst, of moet straks uit losse stukjes.
- Wat van Los was en hier niet gebruikt wordt (letters vangen, schrijven, het oor) staat in `tmp/van-los/`; het mag weg.

## Wat de eigenaar moet beslissen
1. Is de speler goed zo: een wasbeer met een rode trui? (Hij is gekozen omdat hij handen heeft en een masker: slim, en een beetje ondeugend.)
2. Mag *de straat* een eigen knop op het beginscherm houden, los van het verhaal?
3. De stemmen van Puntkomma, Reiger, Otter, Raaf en Schildpad.
