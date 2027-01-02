# Klopt: waar het staat (alle drie de zaken)

1 januari 2027. Gemaakt door de bouwer van het kunstje. De spelletjes staan in `STAND-spelletjes.md`.

## Wat er te spelen is
Zaak 1, alle vijf de hoofdstukken, van begin tot eind, met de tekst uit `verhalen/uitgeschreven/klopt-1.md`:
1. **De bekentenissen**: de klok zwijgt, de brief van Luiaard, de rij, en de eerste versie (drie meeuwen, een wijzer die overal tegelijk ligt). Die versie scheurt vanzelf; zo leert het kind het vel schuiven.
2. **Geit**: het doorgebeten touw dat er nog hangt, en haar mond vol tanden (raar, maar geen leugen). Het kind kiest de zin die niet kan.
3. **Bever**: het witte gat op de trap. Uitknippen (en dan kijk je door het gat naar wie er echt hangt), passen op Luiaard, en dan de zin.
4. **Luiaard en de dichter**: een getuige die niet liegt, dus zijn vel scheurt niet, wat je ook kiest. Luisteren: naar boven niets, naar beneden *tik, stil, tik, stil*. Dan het gedicht van Nachtegaal: een woord rijmt niet en valt van het blad, en het kind zegt of schrijft wat er hoort.
5. **De klok**: de sok om de klepel. **Zo was het**: negen stroken, zes vakjes; elke strook speelt meteen, en de film laat precies zien wat er ligt (Geit loopt dwars door het touw). Dan het lange smalle knipsel passen op iedereen, de verklaring van de burgemeester ("nooit iets aan de grote klok gehangen"), zijn blote poot, wet 2 en de taart.

**Het kunstje:** een verklaring is een vel papier dat over de echte plek ligt. Met een veeg schuif je de rafelrand heen en weer. Tik op wat wringt, en de zinnen komen terug als losse stroken; pak er een, lees hem hardop (met de microfoon) of veeg hem omhoog. Klopt je keus, dan scheurt het hele beeld; anders veert de strook terug en zegt Haak iets dat helpt. Niets is fout. Houdt een kind halverwege op, dan begint het hoofdstuk straks weer waar het was.

Zaak 2, **Zet hem nooit uit**, ook vijf hoofdstukken (`hoofdstuk6.gd` tot en met `hoofdstuk10.gd`, tekst uit `verhalen/uitgeschreven/klopt-2.md`):
1. **Een bladzij per persoon**: er staat iets groots onder een zeil. Bakker heeft een blad waarop staat dat het een oven is, de meeuwen hebben een blad waarop staat dat het een orgel is. Het getypte blad ligt onder de tekening; het kind knipt uit de versie wat er echt op het blad staat, en wat de getuige erbij bedacht verkreukelt. Dan voelt het aan het echte zeil, en kiest de zin die niet kan.
2. **Iedereen gelijk**: Wolf (luister), Specht (kijk onder de rand) en Schildpad (kijk naar de grond), in de volgorde die het kind kiest. Daarna liggen er zes knipsels in het bakje, en die leg je op het zeil: samen zijn ze een typemachine.
3. **De volgorde**: vijf bladen op de keien, en een slinger. Draai, en de machine typt wat er ligt; een blad op de verkeerde plek hapert. Op de bladen staat wat eerst kwam (*daarna*, *na de bel*, *zit alles erin?*). Uit elk stuk dat hapert vallen dezelfde drie letters: u, i, t.
4. **De laatste bladzij**: het witte lijntje dat in elke versie zat is een snoer. De stekker ligt eruit, in het stof staan sporen, en aan het eind daarvan ligt Luiaard. Zijn versie speelt als een film, en scheurt niet: hij zegt erbij wat hij niet weet. Op zijn buik plakt het zesde blad.
5. **Aan**: de stekker erin, de zin komt af, het zeil valt op Haak. De machine schrijft voor iedereen een uitleg, en het kind mag zelf typen (dat blad gaat in het dossier). Voor Schildpad is er alleen een kop: dat is het begin van zaak 3.

Zaak 3, **Gisteren is er niets gebeurd**, het slot (`hoofdstuk11.gd` tot en met `hoofdstuk15.gd`, tekst uit `verhalen/uitgeschreven/klopt-3.md`):
1. **Precies hetzelfde**: iedereen zegt hetzelfde, met dezelfde hik, en heeft hetzelfde blad. Het kind legt de vijf bladen op elkaar. De versie van Geit scheurt, en ze doet gewoon stap zes. Wat blijft liggen is wit: een recht stuk straat.
2. **Het gat**: in elke versie ligt zo'n wit stuk voor de eigen deur. Wolf liet een briefje hangen. Luiaard kan niet liegen, en zette haakjes om wat niet waar is: tik erop, en ze klappen dicht. De vijf witte stukken passen met hun gescheurde randen aan elkaar: er lopen rails door de straat, tot onder de deuren van een schuur op slot.
3. **De fontein**: de natte sporen komen uit een steegje. Onder het mos staat een versje (het kind veegt het schoon), en op de bodem liggen tramkaartjes.
4. **De schuur**: Schildpad verzwijgt niets, en haar voeten zijn droog. Het kind leest haar dienstboek. Ze is de draad kwijt, al elf jaar.
5. **Klopt**: een briefje aan Bever (wat mag erop, en wat niet?), 's nachts de draad van haak naar haak, de tram poetsen, het zand uit de rails vegen, en 's ochtends vertrekt de tram van kwart over zes. In het rapport komt een zin. Dan zegt Haak zijn ene woord zonder haakjes.

De drie zaken staan op het beginscherm; een tik op het oor van een map haalt die naar voren.

## Starten
- In de browser: `gereedschap/spel/bouw.sh`, dan `node gereedschap/spel/serveer.js` en http://localhost:8655/ openen. Met `--lan` erachter ook op een telefoon.
- Proeven: `gereedschap/spel/test.sh` (ongeveer een halve minuut), en `gereedschap/spel/test_begin.sh` (elk hoofdstuk vanaf elk punt waar een kind kan ophouden). Foto's zonder browser: `gereedschap/spel/foto.sh 2 tmp/foto/x`. In de browser: `node gereedschap/spel/speel.mjs --hoofdstuk 2 --foto tmp/foto/x`. Ergens middenin beginnen: `?vanaf=2` achter het adres.

## Hoe het in elkaar zit
| bestand | wat |
|---|---|
| `spel/kern/toneel.gd` | een plek met alles erop; er zijn er twee: echt en versie |
| `spel/ui/doek.gd`, `doek.gdshader` | het vel eroverheen: schuiven, scheurrand, wit gat, kapot scheuren |
| `spel/kern/regie.gd` | wat een hoofdstuk kan: `zeg`, `tik`, `lees_vel`, `in_versie`, `veeg`, `zoek`, `probeer`, `knip`, `pas`, `rijm`, `film` |
| `spel/verhaal/vellen/*.json` | een bestand per verklaring: de zinnen, welke niet klopt, wat Haak bij de andere zegt, en hoe de plek er dan uitziet |
| `spel/verhaal/zaak2.gd`, `plein2.gd` | wat de hoofdstukken van zaak 2 delen: hoe het met een getuige gaat (`getuige({...})`), en het plein met het ding onder het zeil |
| `Regie.knip_delen`, `verkreukel`, `leg`, `leg_bladen`, `sleep_ding`, `typ` | zaak 2: uitknippen wat er staat, knipsels ergens op leggen, de bladen op volgorde, een ding verslepen, zelf typen |
| `spel/ui/onderblad.gd`, `bladen.gd`, `typen.gd`, `buik.gd` | het getypte blad onder de tekening, de bladen met de slinger, de toetsen, en de buik van Luiaard in spiegelschrift |
| `spel/verhaal/plein3.gd`, `remise.gd` | zaak 3: het plein met de natte sporen, en de tram met zijn haken |
| `Regie.leg_op_elkaar`, `klap_haakjes`, `leg_baan`, `veeg_schoon`, `veeg_weg`, `schrijf_briefje`, `knip_los` | zaak 3: de stapel, de haakjes, de stukken straat, mos en stof wegvegen, een briefje schrijven |
| `spel/ui/stapel.gd`, `haakjes.gd`, `baanstuk.gd`, `mos.gd`, `briefje.gd`, `raam.gd` | wat daarvoor in beeld komt |
| `gereedschap/kunst/klopt/tram.py` | haalt de plekken `schuur`, `remise`, `fonteinhof`, `beverwerk` en het vel `klopt_tram` uit de kast |
| `gereedschap/kunst/klopt/zeil.py` | haalt de tekeningen van zaak 2 uit de kast (`kast/beeld/klopt_ding`, getekend in `gereedschap/kunst/onderdelen/klopt_ding.gd`) |
| `spel/ui/stroken.gd`, `film.gd`, `rijm.gd`, `bakje.gd`, `kijkje.gd` | de losse stroken, de film, het rijm, het bakje, en door een raam kijken |
| `spel/verhaal/hoofdstuk<nr>.gd` | wat er na elkaar gebeurt |
| `gereedschap/tekst/neem_over.py` | neemt alle gesproken zinnen over uit het verhaal: **verander een zin daar**, en draai dit dan |

## Wat de proefspeler vond, en wat er nu aan gedaan is (`PROEFVERSLAG-zaak1.md`)
- Hints kwamen twee keer en hielden dan op. Nu komen ze steeds terug; is het praatvak leeg, dan zegt Haak bijna meteen wat je kunt doen; een tik op het praatvak of op Haak vraagt om hulp; en tikt een kind ergens anders, dan is de hint na vier tellen terug.
- Na de tweede hint doet een **hand** het voor op het ding zelf, en ligt dat onder het vel, dan schuift het vel opzij. Bij de dichter gaat het blad daarna vanzelf open; bij Geit, Bever en de burgemeester komen de stroken dan vanzelf.
- Het knipsel: een hand sleept het vanaf het begin steeds opnieuw naar Luiaard. In hoofdstuk 5 doet hij het voor bij Geit, Bever en een meeuw, zodat hij de dader niet verklapt. Tik op het knipsel en dan op een dier mag ook.
- Een tik op het goede terwijl Haak nog praat werkt nu meteen (eerst pas als zijn zin uit was).
- Bij de film staan het mapje en het kruisje nu in beeld.
- Niet veranderd: "zij" en "hij" in een hint van Haak (`hint_wat_schrijft_zij`) bracht hem in de war, en *Klokstiller*, *achtentachtig* en *klepel* waren lastig te lezen. Dat is tekst, voor de schrijver.

**De tweede proefspeler** (`PROEFVERSLAG-zaak1-tweede.md`) kwam door hoofdstuk 1 tot en met 3. Daarna veranderd:
- Het lopende witte gat (hoofdstuk 4): een tik ruim ernaast telt ook, en het staat dan meteen stil.
- Het knipsel: een kring om wie het gaat en een spoor van stippen erheen; "Veeg eens terug" verdwijnt zodra het kind dat deed.
- Een tik om een ballon weg te krijgen kiest niet meer per ongeluk een strook: na een ballon telt een tik ruim een halve tel niet.
- Een tik op het praatvak haalt een oude zin nu weg, en bij de burgemeester gaat het verhaal dan door.
- Lange lijsten met zinnen sloeg hij over. Sinds zaak 2 komen er van een lange verklaring alleen de zinnen terug die over die plek gaan (`"stroken": [4, 5, 6, 7]` in het vel); de rest staat in het dossier.
- Niet veranderd: de brief las hij niet. Ook begreep hij "een poot die tikt en een poot die zwijgt" niet. Dat is aan de schrijver en de eigenaar.
- Na deze laatste wijzigingen heeft geen proefspeler het nog gespeeld.

## Proefspel van 2 januari 2027 (in de browser, alles van begin tot eind)
Alle vijftien hoofdstukken en de vier spelletjes gespeeld op 360 x 640, 320 x 568 en 1024 x 768; daarna dom (bij elke stap ernaast tikken en twintig tellen niets doen: `speel.mjs --dom`), en in zes hoofdstukken halverwege gestopt met het kruisje en teruggekomen (`--terug <stap>`). Hoofdstuk 11 ook op echt tempo met de stemmen. Nergens een fout of een plek waar je vastzit; elke zin heeft geluid, en in alle twaalf hik-zinnen zit het hikje.
Gevonden en hersteld:
- Hoofdstuk 7: een fout in het bakje (de hand die het voordoet werd nog een keer getekend nadat hij weg was).
- Het beginscherm legde altijd zaak 1 vooraan tot die uit was. Nu ligt vooraan waar het kind mee bezig was, of het volgende hoofdstukje.
- De vouw in een vel liep dwars door een regel (het dienstboek): hij ligt nu tussen twee regels.
- Zaak 3, de vijf bladen: op een telefoon staken ze buiten beeld en lagen de plaatjes van wie ze zijn onder elkaar. Nu is van elk blad het plaatje te zien.
- De stukken straat: de hulp was steeds dezelfde zin. Nu lichten om en om twee randen op die passen.
- Het briefje aan Bever: wie met "vraag niets" begon kreeg "Stap 1" op de tweede regel, met een lege erboven.
- De naam KLOPT lag op een telefoon onder de knop voor volledig scherm.
- De proef met het nagespeelde kind (Alibi) ging een op de vijf keer mis: niet elke ronde heeft een drietal dat twee keer botst.
Gezien en zo gelaten:
- Op een liggend scherm staat het spel als een smalle kolom in het midden.

## Tweede ronde proefspelen, 2 januari 2027 (nacht)
Gespeeld: hoofdstuk 15 dom tot het eind (bij elke stap ernaast tikken en niets doen); alle vijftien hoofdstukken op 320 x 568 en op 1024 x 768 (liggend: een smalle kolom in het midden, niets valt weg, niets loopt vast); vijf hoofdstukken op echt tempo met de stemmen (`speel.mjs --echt --zegt`: die houdt bij welke stem klinkt, en meldt een zin die wordt afgekapt en een stilte van meer dan vier tellen). Whisper luisterde alle 464 zinnen na (`tmp/stemmen/naluister.py` in Vlot).
Gevonden en hersteld:
- Alibi: drie keer BOINK stond half over elkaar en las als "BBOINK". De geluiden staan nu als een trapje, elk op een eigen regel; zegt iedereen hetzelfde, dan in het midden, anders aan de kant van wie het zegt.
- Alibi: "de klok" en "een meeuw" botsten (en ook als je ze allebei zelf koos). Twee geluiden kun je allebei horen: alleen "doodstil" botst nog met een geluid. En wie zelf zegt "We keken naar de sterren", was wakker: dat botst nu met "Ik lag te slapen".
- Het briefje aan Bever en het rapport: wie niets doet kreeg alleen een zin van Haak. Na twee keer tikt nu een hand op een strook die erop hoort (`"hulp"` in de opdracht).
- Acht zinnen die Whisper anders verstond zijn opnieuw ingesproken, met dezelfde stemmen: `zij_kan_er_wel_langs`, `niet_gaan_slapen`, `half_twaalf_kan`, `eroverheen_kan_ik_niet`, `wanneer` (Haak), `koud` (Haak), `bever_stap_zes` en `specht_rol`. De laatste vier zijn met de hand gekozen uit de nieuwe pogingen; niemand heeft ze beluisterd.
- De proefspeler (`speel.mjs`): legt het uur terug als een tik ernaast het van het briefje haalde (daar bleef de domme ronde hangen), meldt iets om op te tikken dat buiten beeld ligt (BUITEN BEELD: bij een vel of strook die nog binnen komt schuiven is dat loos alarm), en `--zegt`.
Let op met `OVER=... stemmen/neem.sh klopt ""`: de laatste stap kiest voor alle zinnen opnieuw de beste uit alle oude mappen, ook voor de zinnen met een hikje en de zinnen van Bakker, Wolf en Specht. Zet daarna met git terug wat je niet wilde veranderen.

## Wat nog niet goed is
- Zaak 3 heeft stemmen sinds 1 januari 2027, 16:15 (acht zinnen een tweede keer ingesproken). Op echt tempo duren de hoofdstukken 115, 173, 109, 117 en 239 tellen.
- Zaak 2 en 3 zijn alleen door een nagedaan kind gespeeld (in de browser, met echte vingers en met de stemmen op hun eigen tempo), nog niet door een proefspeler of een kind.
- De hik (*ge, hik, gebeurd*) is een echt hikje: de stem zwijgt even, en `stemmen/hik.py` zet het hikje erin (voor iedereen hetzelfde, zoals in het verhaal). De eigenaar vroeg erom; gehoord heeft hij het nog niet.
- Alles is ingesproken (1 januari 2027). Bakker (Hamster 1), Wolf (Wolf 3) en Specht (Specht 2) koos de eigenaar met zijn oren; de andere stemmen zijn voorlopig, gekozen op metingen. Ze staan in `spel/stem/nl/<id>.ogg`.
- De microfoon bij het hardop lezen van een strook is alleen met een nagedaan oor geprobeerd, niet met een echt kind.
- Het is gespeeld zonder videokaart en op een overvolle computer. Of het schuiven van het vel op een echte telefoon zo soepel voelt als bedoeld, moet iemand met een vinger proberen.
- Niet gebouwd uit de tekst: het snijden van de taart (Bever zegt het, je ziet het niet).
- De oren, de knop "Of lees hem voor" en de microfoonvraag van de browser zijn nog van Los; een vraag vooraf door Haak is er niet.

## Wat de eigenaar moet beslissen
1. De stemmen van Haak, Reiger, Geit, Bever, Luiaard, Nachtegaal en de meeuwen, en in zaak 2 die van Bakker, Wolf en Specht (`stemmen/keuze-klopt.html`).
2. Zaak 3: Regelrecht belt pas als de zaak dicht is (tik dan in hoofdstuk 11 op de telefoon), met de stem van Puntkomma uit Tenzij. Goed zo?
3. Een tweede verdachte? De redacteur stelt Ooievaar voor (`verhalen/uitgeschreven/redactie-klopt.md`): dan moet het kind met *tik, stil* kiezen wie het was. Dat maakt van "hoe" ook "wie".
4. Mag een kind dat niet hardop wil lezen een strook altijd stil omhoog vegen? (Nu wel.)
5. Nieuwe kleine woorden in beeld die niet uit het verhaal komen: "Stap in haar verhaal", "Scheur hem kapot", "Of lees hem voor", "In het dossier", "Verder", "Genoeg voor nu", en twee zinnen van Haak (`haak_hint_wet`, `haak_niet_deze`).
