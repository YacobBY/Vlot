# Bron: de stand (het kunstje, en drie verhalen)

Bijgewerkt op 2 januari 2027. De spelletjes staan in `STAND-spelletjes.md` (andere bouwer).

## Starten
- Bouwen: `gereedschap/spel/bouw.sh` (ongeveer een halve minuut), het resultaat staat in `tmp/uit`.
- Spelen: `node gereedschap/spel/serveer.js` en dan het adres openen dat hij noemt. Meteen naar het bureau: `?vanaf=2`. Meteen naar de stad met een eigen kop: `?vanaf=3&kop=Beest in gracht?`.
- Nakijken zonder beeld: `gereedschap/spel/test.sh` (elk script laadt, het rekenwerk, en elk hoofdstuk van begin tot eind).

## Wat er is
- **De krant** (`spel/schermen/krant/krant.gd`): mappen met stukken (en een la met alles wat je eerder las), knippen door te vegen, te tikken, of op de punt te tikken voor een hele zin; er blijft een gat in het papier. Strookjes houden de letter en het papier van waar ze vandaan komen. Plakken door te slepen of te tikken, alles kan weer los. Leestekens uit een bakje met loodletters. Een woord te veel glijdt eraf. De hendel, de inktrol, en dan de gedrukte krant. Enzo hangt aan het blad; aan zijn oren zie je al een beetje wat de stad ervan gaat vinden.
- **De stad gelooft het** (`spel/kern/stad.gd`, woordenlijst in `spel/verhaal/woorden.json`): leest de kop (woorden, volgorde, leestekens, geen, niet, bijna, misschien, wie doet wat met wie) en rekent uit hoe bang, hoe nieuwsgierig, wie beledigd is, wat dicht en wat op is.
- **De volgende ochtend** (`spel/kern/tafereel.gd`): de gracht in twaalf soorten: dicht, kraampje, rij met broodjes, iemand beledigd, eenden, fietsen, de hoed achter de brug, stil luisteren, gewoon, schouders ophalen, half, vrije dag. Vanaf hoofdstuk 3 ook de pontkade: een berg brood, een deken voor Otter, een rij voor een pont die niet vaart. Op het bord "vandaag" staat in woorden wat er die dag gebeurt: dat van de schrijver als hij deze kop bedacht (ruim 80 koppen), anders iets met de woorden van het kind erin.
- **Verhaal 1, hoofdstuk 1 tot en met 5**, met de tekst van de schrijver woord voor woord (`gereedschap/tekst/uit_verhaal.py` haalt hem uit `verhalen/uitgeschreven/bron-1.md`; verbetert de schrijver iets, draai dat dan opnieuw). Met de draad op het prikbord, de advertentie waarvan de eerste letters iets zeggen, de uitsnede van de grote foto, het touw, en de pont die weer vaart.
- **Verhaal 2, hoofdstuk 6 tot en met 10: Twaalf uur op de brug**, met de tekst van de schrijver woord voor woord (`verhalen/uitgeschreven/bron-2.md`) en stemmen. Twee broers, Huib en Siem, schreven dezelfde zin in hun dagboek. Nieuw om te doen:
  - twee bladzijden naast elkaar, en de zin aantikken die er twee keer staat (`schermen/naast/`);
  - *erbij geweest* in het verhaal zelf: acht tellen uit het raam kijken, je eigen verklaring invullen, en dan de twee films naast elkaar (`schermen/erbij/`). Uit je verklaring kun je daarna knippen, ook als hij niet klopt;
  - het tramkaartje tegen de lantaarn houden (`schermen/tegenlicht/`);
  - de broers als kartonnen poppetjes in een nacht zetten: de tekening wordt die nacht, en wat niet klopt valt van het bord. En een speld die op allebei de randen van dinsdag past (`schermen/nachten/`);
  - kiezen wat eerst gebeurt, de broers of de krant; een advertentie met iets in de kantlijn waar niemand iets over zegt; en een tweede stiftgedicht.
- **Verhaal 3, hoofdstuk 11 tot en met 15: Dit heb ik niet geschreven**, met de tekst van de schrijver woord voor woord (`verhalen/uitgeschreven/bron-3.md`) en stemmen. Er ligt een krant op de mat met jouw naam eronder en jouw best verkochte kop erboven, en jij hebt hem niet gemaakt. Nieuw om te doen:
  - de valse krant nagaan: negen zinnen, bij elke zin de plek waar hij over gaat, en drie bakjes: waar, niet waar, waar geworden (`schermen/nagaan/`). Er is geen goed of fout;
  - de valse krant naast je eigen oude kranten leggen, zin voor zin: het woord dat anders is wordt rood, en er blijft niets over (`schermen/herkomst/`). Daarna houd je hem tegen de lamp;
  - drie stempels: WIE ZAG HET? HOE LAAT? WAAR STOND HIJ? Op de valse krant blijft het vakje leeg (`schermen/stempels/`);
  - op zolder: halve zinnen voor Aanhaal de papegaai, en het stof van het raam vegen tot je de zee ziet (`schermen/stofraam/`);
  - een zin terug in een fles: woorden van meer dan vijf letters blijven in de hals steken, en er passen er zes op (`schermen/fles/`). Zo schrijft een kind van twaalf iets dat een kind van zes kan lezen;
  - en in de laatste krant is een hoek vrij, voor de eerste zin die Aanhaal zelf bedacht.
- **De ochtend in verhaal 3** (`spel/kern/ochtend3.gd`, met `spel/kern/stad3.gd`): de stad gaat doen wat er in de krant staat. Tweeëntwintig taferelen aan de gracht, op de pontkade, bij het stadhuis en op de brug. De eerste drie keer dat er staat dat iets *gemaakt* is, gaat er iemand heen met een ladder; de vierde keer kijkt de stad eerst zelf.
- **De ochtend in verhaal 2** (`spel/kern/brugochtend.gd`, met `spel/kern/stad2.gd` voor wat de stad en de broers ervan vinden): uit het raam van de redactie zie je de brug. Achter het rode raam en het blauwe raam hangt je krant, of het gordijn gaat dicht; op de brug loopt de stad (rij, paraplu's, tellen, wijzen); op de vensterbank liggen briefjes van de broers en zit iemand die er iets van vindt. Bij elk van de 73 koppen van de schrijver hoort iets eigens, en voor alle andere koppen zijn er ruim 70 berichten.
- **Rechtzetten**: drukte je eerder iets dat niet klopte, dan ligt die kop in hoofdstuk 5 (en bij "zomaar een krant" de dag erna) nog op je bureau. Leg je hem op het blad, dan komt hij er met een rode streep door te staan, met je nieuwe kop eronder in hetzelfde kader. De volgende dag hangt die krant achter de ramen.
- **Het stiftgedicht** (`spel/schermen/stift/stift.gd`): woorden zwart vegen; welke er blijven staan bepaalt voor wiens raam het hangt.
- **Zomaar een krant**: geen verhaal, alleen knippen, drukken en kijken, zo vaak je wilt. Hier voel je het kunstje het snelst.
- **Het beginscherm**: de redactie bij avond, met je laatste kranten aan een lijn (tik erop en je ziet hem groot). Alle kranten blijven bewaard op het toestel.

## Proeven
`gereedschap/spel/test.sh`: elk script laadt; `tests/stad.gd` rekent de koppen van de schrijver na en 6000 willekeurige; `tests/stad2.gd` en `tests/stad3.gd` doen dat voor verhaal 2 en 3; `tests/koppen.gd` laat zien of je elke kop van de schrijver echt kunt knippen (ja, op een na, en die krijg je als strookje), en wat de stad ermee doet; `tests/vinger.gd` knipt, sleept, plakt en drukt met echte vingerbewegingen; `gereedschap/spel/tik.sh` tikt door het hele venster heen op een onzichtbaar scherm; `tests/speel.gd` speelt elk hoofdstuk vier keer uit (een enge kop, een eerlijke, een lege krant, een kind dat bijna niets doet), en nog een keer met alle beweging. `gereedschap/spel/foto.sh` maakt snel foto's zonder browser, `gereedschap/spel/speel.mjs` speelt in de echte browser.

## Na het proefverslag van het kind van twaalf (`PROEFVERSLAG-kind.md`)
- De stad zegt niet meer twee keer hetzelfde: meer berichten, en hij onthoudt de laatste. Een krant zonder kop, met alleen een foto, of met een onaffe kop ("Monster mag!") heeft nu eigen gevolgen.
- Waar Enzo stilvalt doet een hand het voor: omdraaien, vegen, slepen, aan de hendel trekken (`spel/ui/voordoen.gd`). Wie op de lege balk tikt ziet meteen waar hij wel moet zijn.
- Een tik haalt niets meer uit de krant: het knipsel wiebelt en krijgt even een rood kruisje, en dat kruisje haalt het los. Een leesteken blijft achter het woord waar je het neerlegt. Een lang eerste knipsel mag gewoon in de kop (tot acht woorden; dan haken er lezers af). Wie een woord te ver veegt, krijgt toch alleen de zin.
- Spelletjes: de ballon van Enzo ligt niet meer over de foto of over de laatste zin, een lange kop valt niet over de foto, en de titels heten nu zoals in het menuutje. De terugknop van de telefoon gaat eerst naar het menuutje.
- De tekeningen uit `productie/gaten-bron.md` staan erin waar eerst een tijdelijk plaatje stond, en hoofdstuk 2 heeft nu het gerucht met de zes mussen (`spel/schermen/mussen/`).

### En na de tweede proefspeler (`PROEFVERSLAG-tweede.md`)
- Wat je kunt pakken gloeit en wipt meteen, een hand wijst het aan, en blijft het stil, dan staat het in de balk ("Tik op het gastenboek."). Het raakvlak is nergens kleiner dan 60 bij 60.
- Een krant met maar een woord en geen foto: de eerste keer trekken laat zien wat er nog bij kan, de tweede keer drukt hij gewoon.
- Ballonnen blijven altijd in beeld: een lange zin krijgt kleinere letters.
- Op de lege krant staat in elk vak wat er hoort (*hier komt de kop*, *de foto*, *het bericht*), tot er iets ligt. En *verder op het volgende blad »* staat er groter en donkerder.
- Nog open uit dat verslag: de brieven van het stadhuis zijn lang en moeilijk (dat is aan de schrijver).

### En na de proefronde van 2 januari 2027
Alle vijftien hoofdstukken in de echte browser gespeeld op een telefoon (360 x 640), een klein toestel (320 x 568) en een liggend scherm (1024 x 768), en elke foto bekeken. Hersteld:
- **Liggend en op een tablet bleef je in hoofdstuk 7 steken**: de twee koorden hingen boven het scherm. Wat je nu moet aantikken (`Regie.kies`) blijft in beeld als het toneel schuift (`wereld.zet_raakvlak`).
- Prikbord: de ballon van Enzo lag half onder de knop *verder*. Twee bladzijden naast elkaar: de aanwijzing liep achter Enzo van het scherm af. De nachten: *woensdag* stond in piepkleine letters, en het opschrift viel achter Enzo weg.
- Onder een stuk dat je leest schemerden de ballon en de knop van de plek door; daar ligt nu een donkere band. De bloemetjes van het behang liepen onder de brief van Wulp door.
- Een lang stiftgedicht stond in letters van 11 punten: lange regels breken nu af en springen in. Het woord dat in de hals van de fles blijft steken viel half van het scherm.
- De twee mappen van het havenboek heetten allebei *deel 31*; de tweede heet nu *duim*.
- Aan het bureau hielden de aanwijzingen na vier keer op. Blijft het stil, dan doet de hand het nu om de veertien tellen nog eens voor.
- Spelletje *Wie was erbij?*: de rode slotzin liep op een telefoon van het scherm af; hij breekt nu in twee regels. Alle vier de spelletjes zijn op de drie schermmaten gespeeld, zonder fouten.
- De proefspeler (`speel.mjs`) vindt de kantlijn nu ook op een liggend scherm, en kan *zomaar een krant* spelen (`--hoofdstuk 0`).

### En na de tweede ronde van 2 januari 2027
- **Verder waar je was.** Elk hoofdstuk bestaat uit genummerde delen (de hal, het prikbord, het bureau, de ochtend ...; bovenin `speel` van elk hoofdstuk staat welke). `Regie.deel(n)` bewaart bij welk deel het kind is (`Staat`: `deel_van`, `deel`). Wie ophoudt met de pijl terug, of het spel sluit, en terugkomt met de knop *verder*, begint bij dat deel; na het drukken is dat de ochtend van de krant die hij drukte (`Regie.krant_van`). Kiest het kind zelf een ander hoofdstuk uit het rijtje, dan begint dat vooraan; *zomaar een krant* laat de plek in het verhaal staan. Wat een later deel nodig heeft staat in `Staat`: de keuze map of pers (hoofdstuk 10), de hoek (hoofdstuk 15), en wat er al stond (uitsnede, verklaring, eigen stukken). Aan het bureau begin je opnieuw met knippen: wat je al in je hand had blijft niet bewaard.
- **Een gestopt verhaal staat echt stil** (`Regie.tot` wacht dan voorgoed): wat na een wachten kwam greep soms naar een plek die er niet meer was (een scriptfout in hoofdstuk 8).
- **Het prikbord**: een goede tegenspraak krijgt geen slappe draad meer, zoals de schrijver het wilde. In hoofdstuk 2 staan nu alle paren uit zijn tabel (ook de visser en de eerste verklaring tegen de foto), en andere paren die elkaar bijten houden de draad vast met een leeg kaartje (`bijten`, ook in hoofdstuk 3; `tests/draad.gd`).
- **De brieven van het stadhuis** zijn korter en helderder, in `verhalen/uitgeschreven/bron-1.md` en `bron-3.md` (en dan `uit_verhaal.py`): de eerste verklaring van 97 naar 76 woorden, en moeilijke woorden weg (*kennisgenomen*, *spoedig*, *op gepaste afstand*, *met instemming*). Wat later terugkomt of in een kop van de schrijver staat is gebleven: *voor zover van gevaar sprake kan zijn*, *met medeweten*, *geen uitspraken*. `tests/koppen.gd` geeft hetzelfde als ervoor.
- **Het bureau**: zijn de aanwijzingen op en blijft het stil, dan doet de hand om de veertien tellen voor wat er nu het eerst te doen is (een stuk pakken, een woord knippen, naar de krant, het woord op de kop, drukken), ook in hoofdstuk 2 en verder (`krant.doe_wat_nu`). Op de foto gezien, net als "Maak een pakje open." in hoofdstuk 6.
- **Een laag scherm** (een laptop of liggende tablet met een scherp scherm: 480 bij 640 eenheden): in de ochtend op de brug hing Enzo boven de rand van het scherm, en je kon hem niet aantikken. Op de redactie hing hij aan de rand van het prikbord en zag je hem hele stukken niet. Valt de plek waar hij hangt boven het scherm, dan hangt hij nu aan de rand van het scherm (`Regie._hang_enzo`). De proefspeler meldt wat te tikken is en buiten beeld valt (`BUITEN BEELD`).
- **Vast op een laag scherm in hoofdstuk 10**: de knipsels die je van het prikbord in de map moet doen hingen boven de rand. Wat je moet pakken (`Regie.pak`) blijft nu in beeld, net als waar je uit moet kiezen. Alle vijftien hoofdstukken, *zomaar een krant* en de vier spelletjes zijn op 1280 x 800 met een scherp scherm gespeeld (de lage indeling), en daarna nog hoofdstuk 7, 9, 10 en 13 op 1280 x 800, 1366 x 768 en 1024 x 768: niets wat je moet lezen of aantikken valt nog weg.
- **Echt tempo met de stemmen** (hoofdstuk 1, 6, 9 en 13, met een kind dat wacht tot een zin uit is): geen lange stiltes. Eén zin werd door het spel zelf afgekapt: wie aan het bureau vlug de post openmaakte, hoorde "Er ligt ook nog post van" en dan de volgende zin eroverheen. Aan het bureau wacht een volgende zin nu tot de vorige uit is (`krant.zeg`). Stemmen door elkaar kan niet: er is één stem tegelijk.
- Proeven: `test.sh` speelt elk hoofdstuk ook met ophouden en terugkomen bij elk deel (`hervat`), en hoofdstuk 10 ook langs de pers. `speel.mjs` kent `--hervat <stap>` (met `--hervathoe sluit`: het tabblad herladen), `--luier <stap> --luiertijd 5,9` (niets doen, en foto's), en zet met `--praat` de tijd voor elke regel; `gereedschap/spel/tempo.py` zoekt daarin afgekapte zinnen en lange stiltes.

## Wat nog niet goed is
- Alles is ingesproken (1 januari 2027), met voorlopige stemmen: gekozen op metingen, niet met oren. Een tik op de ballon gaat verder.
- Verhaal 2 en 3 zijn alleen door een nagedaan kind gespeeld (vlug en op echt tempo, telefoon en tablet, zonder fouten). Zonder te lezen duurt een hoofdstuk anderhalf tot drie minuten; met lezen naar schatting vijf tot acht.
- De eigen zinnen en de berichten van verhaal 2 en 3 (`gereedschap/tekst/zinnen_bouwer.json`, `TEKST` in `spel/kern/stad2.gd` en `stad3.gd`) moet de schrijver nog nalezen.
- Onder de valse krant staat "Gemaakt door: jij." Het spel vraagt nergens een naam.
- Uit hoofdstuk 5 ontbreekt het schrappen met Reiger (dat is ook een spelletje). De ruiten van dichtbij en het raampje van Meeuw zijn getekend maar nog niet gebruikt.
- De balans van het rekenwerk is op het oog gedaan. De stad kent ongeveer 600 woorden; een woord dat hij niet kent telt niet mee.
- Alle vijftien hoofdstukken zijn in de echte browser van begin tot eind uitgespeeld (360 x 640, met een nagedaan kind), zonder fouten. Op een echte telefoon is nog niets geprobeerd, en het geluid heb ik niet kunnen horen.

## Wat de eigenaar moet beslissen
1. **De stemmen zijn voorlopig:** Enzo, Meeuw, Zeehond, Reiger, Otter, Huib, Siem, Aanhaal en de stad. Kiezen kan met het menu. Enzo valt steeds stil en zegt dan "enzo".
2. Mag er onder een krant staan hoeveel er verkocht zijn? Het is grappig en het hoort bij het verhaal, maar het lijkt een beetje op punten. Nu staat het alleen bij de oude kranten, zoals de schrijver het bedacht.
3. Ik heb 44 eigen zinnen toegevoegd voor wie er op de kade staat (`gereedschap/tekst/zinnen_bouwer.json`). En zo'n 60 korte berichten voor op het bord (`EIGEN` en `GEWOON` in `spel/kern/stad.gd`). Die moet de schrijver nog nalezen.
