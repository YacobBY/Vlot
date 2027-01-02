# Klopt: de spelletjes, stand van 1 januari 2027

## Wat er is
Een **prikbord** (`spel/schermen/spelletjes/`) met een kaartje per spelletje dat af is. Het beginscherm laat de knop "spelletjes" vanzelf zien. Een spelletje ligt als blad over het prikbord, dus de terugknop van de telefoon brengt je weer bij het prikbord.

1. **De machine van Bever** (`spel/spelletjes/machine/`): af. Zeven bouwvellen van makkelijk naar lastig, en een lege werkbank. Je sleept onderdelen aan de kist, laat er dingen in vallen, draait met je vinger aan het wiel en haalt de hendel over. Wat eruit komt wordt uitgerekend (`rekenaar.gd`): welke kop erin zit, hoe ver het wiel draait, of de lamp al brandde, en aan welke kant een pijp, toeter, veer of trechter zit. Er is geen lijst met fouten. Komt er iets anders uit, dan zegt Bever wat het is, en springt op het vel het kleine woordje op waar het om ging ("behalve"). Op de lege werkbank schrijft Bever op wat je doet; met "Laat nabouwen" wordt dat een opdracht voor een ander kind.
2. **De tekening van de dader** (`spel/spelletjes/dader/`, `figuur/`): af. Een getuige vertelt waar hij op leek ("oren als natte sokken aan de lijn"), **een zin tegelijk**: bij elk tabje (vorm, kleur, oren, neus, hoed, staart, loopt) hoort een zin, en met de pijl komt de volgende. 207.360 verschillende daders. Wat je maakt loopt echt door de straat, op zijn eigen manier (zes soorten lopen), en elke bewoner zegt iets over wat jij gekozen hebt. Klopt het niet, dan was hij het niet, zegt de getuige een ding nog eens in andere woorden, en woont de ander voortaan ook in Praatum (je komt hem later weer tegen). "Zelf verzinnen": dan schrijft het spel de beschrijving.
3. **Alibi** (`spel/spelletjes/alibi/`): af. Jij kiest drie zinnen uit vijf; Geit schoof die van haar onder de deur door, met een hap eruit. Uit wat er overblijft ("De maan ... boven de toren") leid je af wat ze zegt. Dan spelen beide verhalen over elkaar heen, dat van jou blauw en dat van haar roze: wie op twee plekken was loopt er twee keer, Geit loopt dwars door je heen, en het regent op de halve stad. Wat botst wordt uitgerekend uit feiten per zin (`zinnen.gd`, 22 zinnen), ook wat er niet letterlijk staat: wie slaapt hoort geen klok. Er past altijd minstens een drietal (500 rondes nagerekend). Botst het, dan liggen die twee stroken onder elkaar op tafel met BOTS ertussen, is haar strook weer heel, en blijft bij "Andere zinnen" liggen wat niet botste.
4. **Valse sporen** (`spel/spelletjes/sporen/`): af. **Haak fluistert wie de getuige moet geloven** ("een kip met laarzen, die moest dansen"); lukt het, dan vraagt hij daarna ook om lange of korte benen, en later om een staart. Je trekt met je vinger een spoor door de sneeuw (zes pootjes, drie stapgroottes, een slepende staart) en maakt een briefje van losse woorden. Een getuige meet wat er echt in de sneeuw staat, denkt hardop na, tekent groot wie het geweest moet zijn, en die loopt daarna precies over jouw spoor. Haak zegt of het gelukt is ("Gefopt!") of wat hij bedoelde; iets anders maken mag altijd. Wie je eerder maakte sluit achteraan: de optocht wordt elke keer langer.

## Hoe je het start
- Bouwen: `gereedschap/spel/bouw.sh tmp/uit-spelletjes`. Naspelen in een browser zonder scherm en zonder videokaart, vanaf het beginscherm, met foto's: `node gereedschap/kunst/spelletjes/speel.mjs --spel machine` (of `dader`, `alibi`, `sporen`).
- Wat de proefspeler tegenkwam, met echte tikken nagespeeld: `godot --headless --path spel --script res://spelletjes/tests/proefkind.gd` (een halve minuut; `-- alibi` voor een spelletje).
- Rekenproeven zonder beeld: `godot --headless --path spel --script res://spelletjes/tests/rekenproef.gd` (elk bouwvel lukt als je doet wat er staat, en elke stap die je anders doet geeft iets anders) en `.../alibiproef.gd`.
- Het beeld komt uit `gereedschap/kunst/spelletjes/machine.py` en `dader.py` (een eigen klein penseel, `penseel.py`; een paar tellen).

## Na de proefspeler (1 januari 2027, 02:10 tot 03:15)
Zijn verslag staat in `PROEFVERSLAG-spelletjes.md`. Dit is eraan gedaan:

| wat hij tegenkwam | nu |
|---|---|
| Alibi: geen uitleg, en na een botsing zag hij niet welke zin fout was; hij gaf het op | "Geit zegt:" en "jij" staan erbij, "Kies er drie die passen", en de twee zinnen die botsen liggen op tafel. Geit zegt "de kat" en niet meer "de onderzoeker" |
| Alibi: lang wachten, je kunt niet door | overal gaat een tik naar de volgende zin (een pijltje zegt dat), in alle vier de spelletjes |
| Dader: tien regels tekst, en tabjes zonder woord | een zin tegelijk, en een woord onder elk tabje |
| Dader: "zijn neus wees naar links" ging over lopen; twee minuten vast | "Hij liep met zijn rug vooruit. Daarom botste hij tegen de lantaarn." En een tik op een snavel is nu echt een tik op zijn neus |
| Machine: "Volgende" bleef over het menu staan, en een oude ballon bij de nieuwe machine | weg |
| Machine: een tik na afloop wiste alles, ook "Volgende" (zelf gevonden) | alleen wie iets pakt ruimt op |
| Machine: de trechter deed niets | hij ging er met de tweede tik weer af. Nu rammelt hij bij de eerste tik, pas de tweede trekt hem los, en je ziet hem vliegen |
| Machine: "de blauwe bol" was een pinguin | nu een blauwe bol wol die, als je goed kijkt, slaapt (er komt een z uit) |
| Machine op een tablet: het raam hing achter het vel, en "Kijk uit het raam" is een stap (zelf gevonden) | het raam zakt mee |
| Sporen: geen doel, knopjes zonder woorden | Haak geeft een opdracht, en elk knopje heeft een woord |
| Sporen: een tweede veeg deed niets | waar hij veegde is niet bewaard. Drie oorzaken gevonden en weggehaald: twee knoppen lagen over de sneeuw, na 90 afdrukken hield het op (nu 260), en een veeg die net onder de sneeuw begon telde niet |
| Sporen: na drie keer hetzelfde | de opdrachten worden moeilijker, en de optocht langer |
| Overal: twee keer vlug op een knop (zelf gevonden) | de tweede tik op dezelfde plek telt niet meer: hij pakte iets bij de volgende machine, of bracht je van een spelletje door naar het beginscherm |

Verder doet bijna alles iets als je erop tikt (dieren, raam, meter, de kist), staat er op het prikbord wie je het laatst maakte, en komen er geluiden uit de kast van Vlot bij (`spel/spelletjes/geluid/`), zoals de machine die het doet, of hapert.

## Wat er nagekeken is
- In een echte browser (zonder videokaart) van het beginscherm tot het eind gespeeld: machine, dader, alibi en sporen, 360 x 640, geen fouten.
- `godot --headless --path spel --script res://spelletjes/tests/speelproef.gd -- machine` (of `dader`, `alibi`, `sporen`): speelt alles af zoals bedoeld (alle zeven machines), en laat daarna een aap willekeurig tikken en slepen. Met `geluid` kijkt hij of elk geluid bestaat.
- Na het herstel (03:00): de vier spelletjes opnieuw van het beginscherm tot het eind in de browser (`speel.mjs`), zonder fouten; alle proeven hieronder en de nieuwe `proefkind.gd` goed; gekeken op 360 x 640, 360 x 780, 768 x 1024 en 1024 x 768. Foto's: `tmp/foto/best/hersteld-*.png`.
- Foto's van de eerste versie: `tmp/foto/best/` (0-prikbord, 1-machine, 2-dader, 3-alibi, 4-sporen); gekeken op 360 x 640, 360 x 780 en een tablet.

## 2 januari 2027: het Alibi
- De woorden van de geluiden in de film (BOINK, TOET, KRIEE!) staan als een trapje: ze vielen over elkaar.
- Twee geluiden botsen niet meer met elkaar (je kunt de klok en een meeuw horen), alleen "doodstil" botst met een geluid. De zin "De een hoorde ..., de ander ..." van Reiger komt daardoor niet meer voor.
- Een zin kan een vijfde stuk hebben: feiten die er alleen bij komen als jij hem zegt (`sterren`: dan was de kat ook wakker).

## Wat nog niet goed is
- Er zijn geen stemmen. De dieren praten in tekst die het spel zelf samenstelt; die kun je niet van tevoren inspreken. Dat hoeft bij groep 6 misschien ook niet: het kind leest hier alles zelf.
- Het oor doet in de spelletjes nog niet mee: alles is stil lezen.
- De proefspeler heeft de herstelde versie nog niet gezien. Het Alibi was het moeilijkst: laat dat als eerste aan een kind zien.
- De geluiden zijn gekozen op hun naam en beschrijving, niet beluisterd.
- "Zelf verzinnen" heeft nog steeds alle zinnen tegelijk (zes tot negen regels). De proefspeler vond dat juist leuk, dus het is zo gebleven.
- Niet op een echte telefoon gevoeld: slepen en draaien zijn alleen nagespeeld. Let daar op of het wiel lekker draait en of de trechter makkelijk te raken is.
- Er kwam nog geen echt kind aan te pas, alleen een nagespeeld kind.

## Wat de eigenaar mag beslissen
- Mag in de spelletjes alles stil gelezen worden, of moet er iets hardop (bijvoorbeeld het woordje dat opspringt)?
- In het alibi ben jij de kat uit Los, want in Klopt heeft de speler nog geen gezicht. Mag dat zo blijven? (Geit noemt je daar nu "de kat", in `alibi/zinnen.gd`.)
- Is een blauwe bol die een slapende vogel blijkt te zijn grappig genoeg als reden voor "behalve de blauwe"?
