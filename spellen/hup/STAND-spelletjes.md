# Hup, de spelletjes: hoe het ervoor staat (1 januari 2027)

Er staat nergens een letter in beeld. Alles wat een kind moet weten ziet of hoort het; blijft het stil, dan doet een hand het voor.

## Wat er is
| spelletje | wat je doet | af? |
|---|---|---|
| **stapstenen** | Krul denkt aan een banaan, aan de overkant. Elke klop op zijn huisje is een kiezel. Laat je los, dan gooit hij ze in het water en springt erachteraan: *ba*, *naan*. Precies goed: hij staat droog, en het ding gaat op een blad mee naar het picknickkleed. Een te veel: hij landt op Eend, en elke kiezel extra is nog een stuiter op haar rug. Een te weinig: het stuk dat over was klinkt nog, er komt even een schim van een steen boven, en hij vaart op een blad achter de rabarber langs. Na zes woorden is er picknick, en Eend komt ook. | ja, drie rondjes van zes woorden |
| **waslijn** | De sok aan de lijn zingt zijn naam. In de mand liggen drie dingen die hun naam zeggen als je ze pakt. Rijmt het, dan zingt de hele lijn om de beurt; rijmt het niet, dan eet Geit het op, met een boertje. Is de lijn vol, dan zingt hij het rijtje en danst Geit. | ja, acht rijmfamilies: ok, aan, oek, ant, oot, ak, as, aart |
| **plakspoor** | Krul zoemt *mmm*. Je trekt met je vinger een lijn, hij kruipt hem na, en wat met zijn klank begint plakt aan zijn spoor en rijdt mee. De rest springt opzij en kijkt hem na. Alles mee? Dan gaat de sliert door het gat in de heg. | ja, vijf klanken: m, s, r, z, v |
| **put** | Tik op de microfoon en roep: de put roept het terug, langzaam en laag, met een galm. Roep je hard, dan komt er een kikker kijken. Zonder microfoon roepen de dieren: tik op Geit, Haas, Eend, Kat, Haan of Krul. Haas praat zo vlug dat je hem pas verstaat als de put het langzaam nazegt. | ja |
| **aftellen** (extra) | Elke tik op een dier is een klop van het aftelversje; vijf druppels boven de beek laten zien hoeveel er nog komen. Wie de laatste krijgt springt in het water en vindt dat prachtig. Het gaat door tot iedereen zwemt. | ja |
| **het menuutje** | grote plaatjes die zelf bewegen; het huisje linksboven brengt je terug | ja |

**Na de proefspeler (1 januari, 02:55, door de bouwer van het kunstje):**
- **aftellen**: een ronde is nu vijf kloppen in plaats van zeventien (het eind van het versje). Elke tik laat een dikke druppel in de beek vallen, in de ring zie je wie er straks springt, en het handje doet de eerste ronde echt voor. In `gereedschap/kunst/spelletjes/proef.gd` staat daarom nu vijf kloppen in plaats van zeventien.
- **put**: je ziet de echo nu ook. Wie roept vliegt klein de put in en komt er groot, langzaam en doorzichtig weer uit. Staat de microfoon aan, dan gaat er naast de knop een mond open en dicht; blijft het stil, dan doet Eend het voor.
- **stapstenen**: onder het ding in de denkwolk staan kuiltjes, een voor elk stuk van het woord; elke klop legt er een kiezel in. Zo zie je ook zonder geluid hoeveel kloppen het zijn. (Zijn er stemmen, dan kan dat weg: dan moet je het horen.)
- De terugknop van de telefoon gaat vanuit een spelletje eerst naar het menuutje (`hoofd.gd`).

## Hoe je het start
- Een bouw die werkt staat in `tmp/uit-spelletjes` (`node gereedschap/spel/serveer.js tmp/uit-spelletjes`, of met `--lan` voor een telefoon; zonder https geeft een telefoon geen microfoon). Het dobbelsteentje op het beginscherm opent het menuutje.
- Het beginscherm laat de knop zien zodra `res://schermen/spelletjes/spelletjes.gd` bestaat (die is er). In code: `Hoofd.nu.ga("spelletjes")`, of meteen een spelletje: `Hoofd.nu.ga("spelletjes", {"spel": "waslijn"})`.
- Proef: `gereedschap/kunst/spelletjes/proef.sh` speelt alle spelletjes van begin tot eind, zonder beeld en heel vlug, en zegt `ALLES GOED`.
- Foto's zonder scherm en zonder videokaart, in een paar tellen: `gereedschap/kunst/spelletjes/foto.sh 540x960 waslijn tmp/foto/was Wbezig=false "Vrijmt>lijn" w0.5 f01`. In een echte browser: `speel.mjs` in dezelfde map. De put meten: `putproef.mjs`.
- Beeld en geluid opnieuw maken: `gereedschap/kunst/spelletjes/maak.sh geluid`.

## Waar alles staat
- `spel/spelletjes/<naam>/<naam>.gd`, een bestand per spelletje. `spel/spelletjes/gemeen/`: `veld.gd` (vinger, pixels, gezichtjes, de hand), `stem.gd` (woorden, stukjes, klanken), `beeld.gd` (plaatjes).
- `gereedschap/kunst/spelletjes/`: `dingen.gd` tekent de plaatjes (sok, rok, banaan ...), `dieren.py` zoekt de dieren bij elkaar, `tuin.py` maakt het gras, `geluid.py` de woorden en geluidjes.
- `spel/spelletjes/beeld/geitwei/` is een kopie uit de kast: komt daar een nieuwe versie, kopieer hem dan opnieuw.

## De stem van een kind in de put
Die staat alleen in het geheugen van de pagina, hoogstens 3,5 tel, wordt een keer teruggespeeld en is dan weg. Er wordt niets bewaard en niets verstuurd; het spel zelf krijgt alleen te horen hoe hard het was. De microfoon gaat dicht als je weggaat, als het scherm weg is, of bij een tweede tik op de knop. Alles staat in `JS` in `put/put.gd`. Zegt de browser nee, dan roept Krul, en doen de dieren het.

## Wat nog niet goed is
- **De stemmen zijn proefgeluid.** Een woord met een opname in Los is die opname. Alle andere (`geplakt` in `spel/spelletjes/woorden.json`) zijn geplakt uit de losse klanken van Los. Ik kan ze niet zelf beluisteren. Ze moeten ingesproken worden: `stem/woord/<woord>.ogg` en `stem/stuk/<woord>_<nr>.ogg` (ba, naan). Zet het woord daarna in `ECHT` in `geluid.py`, anders schrijft dat eroverheen.
- **De zinnen** staan in `spel/spelletjes/zinnen.json` (`wie`, `tekst`, `kijk`) en niet in `verhaal/zinnen.json`, want dat bestand is van de andere bouwer. Een opname komt in `spel/spelletjes/stem/zin/<id>.ogg`. Tot die tijd mompelt het dier even en gaat het spel door.
- (De terugknop van de telefoon is gemaakt.) Het menuutje kan het al.

## Wat de eigenaar mag beslissen
1. Mag het geluid van het boertje van Geit blijven?
2. Hoe lang moet Krul wachten na de laatste klop voor hij springt? Nu 1,15 tel (`WACHT_KLOP`); een kind dat langer nadenkt tussen *ba* en *naan* heeft meer nodig.
3. Wie spreekt de losse woorden in: Krul (langzaam), of een verteller?
