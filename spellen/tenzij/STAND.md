# Tenzij: het kunstje en verhaal 1, de stand (1 januari 2027)

## Wat er is
- **De regelmachine** (`spel/kern/regels.gd`, gegevens in `spel/regels/regels.json`). Een regel, een omschrijving en een ding zijn gegevens; de wereld rekent steeds uit of een regel geldt. Er is geen lijst met goede antwoorden. De regel leert van het kind: er komt een strookje bij ("behalve een emmer") en dat geldt meteen echt. Alles blijft bewaard op het toestel. Werkt er niets meer, dan komt er als laatste zin: *Wie dit helemaal uitleest, mag ook.*
- **Het figuur** (`spel/schermen/wereld/figuur.gd`): een wasbeer die staat, op een been staat of plat ligt, met iets boven zijn hoofd, in zijn hand en voor zijn voeten. Alles wiebelt; een vis druipt, een hond kijkt rond, een emmer zakt over zijn ogen.
- **De vrije straat**: acht borden in de Rechtstraat, in elke volgorde, elk met minstens drie uitwegen. Je vindt er ook nieuwe dingen voor in je zak. Klopt iets net niet, dan zegt Puntkomma waarom, en dat rekent hij uit de regel zelf: *Een kussen heeft geen rand; ik heb gevoeld.* Regels werken door elkaar heen: een emmer is een hoed, maar je ziet ook niets meer, dus wordt het nacht.
- **Reiger maakt regels over jou.** Doe je iets waar niemand aan gedacht heeft, dan komt hij kijken ("Daar hebben wij nog geen regel voor."), en hangt dan een bord op over precies wat jij doet: *Het is verboden om op een been op een bal te staan met een vis boven je hoofd en een hond in je hand.* Dat geldt meteen, en het hangt daarna op het beginscherm.
- **Verhaal 1**, woord voor woord naar `verhalen/uitgeschreven/tenzij-1.md`: hoofdstukje 1 (De vlek), 2 (Niemand mag hier door), 3 (Overig is op), 4 (Op de plank) en 5 (Een brief, met je eigen naam). Daarna kom je in de vrije straat uit, en loopt er iemand achteruit voorbij: het haakje naar verhaal 2.
- **Het beginscherm**, met Verder, drie verhalen (2 en 3 zijn nog dicht), De straat en Spelletjes.

- **Na de eerste proefspeler** (`PROEFVERSLAG-verhaal.md`, een eenvoudig model als kind van tien) is dit anders:
  - Wat je op je figuur loslaat telt ruim, en wat het verhaal in je hand wil schuift daar zelf heen (de sleutel, het kaartje, de handschoen). In het magazijn zat daar een echte val: de sleutel bleef bij je voeten liggen en was niet meer op te pakken.
  - Een tik op iets in je zak tilt het op, en laat om de beurt zien waar het heen kan; nog een tik legt het neer. Slepen kan nog steeds.
  - Een papier om te lezen gaat weg met een tik, waar dan ook. De brief laat daarna zelf zien dat hij naar Reiger moet.
  - Waar het verhaal op een tik wacht gloeit het meteen, en wijst het handje na ruim twee tellen. In het donkere magazijn is de lamp het enige dat je goed ziet.
  - Geef je het kaartje aan Reiger, Puntkomma of de prullenbak, dan zegt er iemand iets over dat verder helpt.
  - De knop rechtsonder is nu een pijl naar links (hij leek op "klaar").

## Hoe je het start
- Proeven (ongeveer een halve minuut): `gereedschap/spel/test.sh`
- Bouwen: `gereedschap/spel/bouw.sh`, en dan `node gereedschap/spel/serveer.js tmp/uit` (of een andere webserver op `tmp/uit`).
- Vlug een foto zonder te bouwen: `gereedschap/spel/foto.sh tmp/foto/x 360x640 speel:10 foto:a` (1 = hoofdstukje 1, 10 = de straat; alle opdrachten staan in `spel/tests/foto.gd`).
- Een kind in de browser: `node gereedschap/spel/speel.mjs --hoofdstuk 1 --een --foto tmp/foto/x`; het hele verhaal achter elkaar (drie tot vijf minuten): `--hoofdstuk 1 --tot 10 --max 280`.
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
- Ga je midden in een hoofdstukje weg, dan begint Verder weer vooraan in dat hoofdstukje.
- In de straat ligt het open regelbord over de bovenste borden; het gaat pas weg als je een ander bord kiest.
- Van de "kleine dingen om te vinden" uit de tekst ontbreekt nog de laars in de tas van Otter.
- Er zijn nog geen stemmen: elke zin staat in beeld, een tik en het gaat verder.
- **Niet geprobeerd op een echte telefoon of tablet**, alleen in een browser zonder scherm en in een onzichtbaar venster (360 x 640, 360 x 780, 768 x 1024, 1024 x 768). Slepen met een echte vinger moet iemand dus nog voelen.
- **Of een kind het nu snapt is niet opnieuw bekeken.** Het hele verhaal (hoofdstukje 1 tot en met 5) is om 03:09 achter elkaar in de browser gespeeld, zonder fouten; maar door een nagedaan kind dat weet wat het moet doen. Laat nog een keer een proefspeler los, vooral op het magazijn en de brief.
- `test.sh` slaat de vinger over en zag de val met de sleutel dus niet. Na een verandering aan slepen of tikken: ook `speel.mjs` of `foto.sh` (opdracht `naar:sleutel:150:250` laat iets op een punt los).
- In het register van hoofdstukje 5 valt het stempel AFGEHAALD over je naam heen.
- **Het geluid is niet beluisterd.** Alles wat het spel vraagt bestaat, maar of het te hard, te zacht of te veel is moet met oren bepaald worden.
- Wat de regelmachine zelf schrijft (*Een kussen heeft geen rand; ik heb gevoeld*, en de regels die Reiger over jou maakt) kan niet vooraf ingesproken worden; dat blijft tekst, of moet straks uit losse stukjes.
- Wat van Los was en hier niet gebruikt wordt (letters vangen, schrijven, het oor) staat in `tmp/van-los/`; het mag weg.

## Wat de eigenaar moet beslissen
1. Is de speler goed zo: een wasbeer met een rode trui? (Hij is gekozen omdat hij handen heeft en een masker: slim, en een beetje ondeugend.)
2. Mag *de straat* een eigen knop op het beginscherm houden, los van het verhaal?
3. De stemmen van Puntkomma, Reiger, Otter, Raaf en Schildpad.
