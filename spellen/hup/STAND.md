# Hup, het kunstje en verhaal 1, 2 en 3: hoe het ervoor staat (1 januari 2027)

Een kind van vijf kan nu verhaal 1 spelen, van de dauwdruppel op Kruls huisje tot de soep bij Das, verhaal 2: er woont iemand in Krul, en verhaal 3: het lied van Haan ligt in vier stukken. Er staat nergens een letter in beeld, op een na: de *o* die aan het eind wegwaait.

## Erbij sinds 2 januari, tweede ronde (op echt tempo, met de stemmen)
Gemeten met `speel.mjs --echt --praat --stappen` en `gereedschap/spel/klinkt.py`: het spel meldt in de browser elk geluid dat begint, ook een bol (`bol/s`) en wat een spelletje zegt (`spel/banaan`), met de tel erbij.
- **Een woord of een brok mag uitklinken.** De volgende zin brak het af: van het *kuuu* van Koe (ruim twee tellen) hoorde je een halve tel (`_zeg_een` in `kern/regie.gd`, `zing` in `verhaal/erf.gd`). Vlug achter elkaar, op de maat van kukeleku, mag nog wel (`kraait`, en het rijtje na "Waar zijn ze?").
- **Het aftelversje in hoofdstukje 3**: wie vlugger tikte dan het versje hoorde van elk stukje alleen het begin, en nooit het woord dat rijmt. De tik telt meteen (het dier wipt), het stukje komt als het vorige uit is.
- **De spelletjes: nooit twee stemmen door elkaar** (`spelletjes/gemeen/stem.gd`). Ze waren gemaakt toen de dieren nog mompelden: Krul praatte dwars door het woord heen dat het spel al na een tel zei, en bij aftellen klonken de stukjes van het versje door elkaar, ook als het handje het voordeed. Een zin wacht nu tot wat er klinkt uit is, en wat het spel daarna zelf zegt wacht op de zin. Een vinger gaat voor: het antwoord op een tik klinkt meteen, en de zin houdt op. Een versje komt stukje na stukje, en een stukje van een woord breekt het vorige af (ba-naan).
- **Een bol onder een zin klinkt zacht mee** (de bollen gaan door de kraan `rest`): tikt het kind terwijl Krul nog praat, dan praatten er twee even hard.
- **Het oog van de poes** kijkt je vinger na (links, midden, rechts), en geeft zelf licht: het was weg zodra de bult doofde, terwijl het de derde keer juist open blijft.
- **Mier, "Kijk dan! Hier!"**: er zat nog een half woord achter. Dat is eraf.
- Hoofdstukje 13: Koe en Geit staan iets hoger, ze vielen half onder de rand.
- Nagelopen: elk van de 745 gesproken bestanden is er en is niet leeg; Whisper en de klankenherkenner luisterden alle zinnen en stukjes na (`tmp/nakijk/`). Losse uitroepen van Eend en de stukjes van het lied verstaat Whisper niet, dat zegt weinig. Wat overblijft voor oren staat onderaan.

## Erbij sinds 2 januari (na het proefspelen in de browser)
- **De kleine dingen uit verhaal 1** zijn er: de kikker op het dak van de put (Boot: hij kwaakt, en de derde keer springt hij in het meer), het groene oog van de poes (Maan: open en weer dicht, de derde keer blijft het open), de lepels aan de muur (Das: vijf op een rij, en Geit tikt er eentje mee) en het raam (Das: heel ver weg komt de pissebed aan over het spoor). 
- **Hoofdstukje 14**: de nachtlucht boven het beeld is nu even donker als de rest. Op een hoog scherm liep er een rechte streep door de lucht (`lucht_tint` in `schermen/wereld/wereld.gd`).
- **Los spelen met de bollen**: na een onzinwoord hangen de bollen weer zoals Krul het zei, en na Eend komt er na drie klonten vanzelf een nieuw woord. Wie bleef schuiven maakte eerst eindeloos hetzelfde onzinwoord.
- **Plakspoor**: Krul kruipt niet meer tot achter het huisje linksboven.
- **Haas in hoofdstukje 13** had geen geluid als hij voorbij zoefde (`haas_nacht_of_dag_vlug`). De zin is nu uit zijn eigen drie stukjes aan elkaar gezet, en daar is de vlugge van gemaakt. Wordt Haas opnieuw ingesproken, zet dan in `stem/brokken.json` bij `haas_nacht_of_dag` ook `"heel": "stem/nl/haas_nacht_of_dag"`.

## Erbij sinds de ochtend van 1 januari
- **Verhaal 3** (`hoofdstuk11.gd` tot `hoofdstuk15.gd`, met `erf.gd`), woord voor woord uit `verhalen/uitgeschreven/hup-3.md`. Nieuw: brokken, hele stukken van een lied met een eigen mond en een eigen dier (`ui/harmonica.gd`, `r.brokken`, `r.leg_lied`); wat er ligt zingt Haan, en de zon doet wat hij hoort. Twee brokken die verkeerd aan elkaar zitten trek je gewoon los.
- **Haan, Koe en Schaap** hebben een voorlopige stem. De tussenstappen van dier naar Haan (`ku_koe_1`, `ku_koe_2` ...) en het fluitje van Geit maakt `gereedschap/stem/klank.py`.
- **Verhaal 2** (`hoofdstuk6.gd` tot `hoofdstuk10.gd`, met `huisje.gd` voor alles wat uit Krul steekt), woord voor woord uit `verhalen/uitgeschreven/hup-2.md`. Nieuw om te doen: je vinger op het huisje houden en meebrommen (`r.hou`), en een zwaar ding slepen (`r.sleep`). Binnen in het huisje klinken de stemmen van buiten hol (`r.hol`).
- **Alles heeft een stem**, ook de losse woorden en de stukjes van Haas. Voorlopig gekozen: `../../stemmen/LEESMIJ.md`.
- **Hulp bij een verkeerde volgorde** komt meteen, en steeds een beetje meer (`_help_mee` in `kern/regie.gd`).
- **Waar het spel op wacht is altijd te raken**, ook als er iemand voor staat, en er klopt een ring omheen (`_vang` en `_klop_ring`).
- **Het beginscherm** heeft de huisjes van de tekenaar, en een pijl naar de huisjes van verhaal 2.

## Wat er is
- **De trekharmonica** (`spel/ui/harmonica.gd`, los van het verhaal te gebruiken; bovenin staat hoe).
  - De klanken hangen als zeepbellen in de lucht, elk met zijn eigen kleur en zijn eigen mondje (`ui/mondje.gd`, 36 klanken), nooit met een letter. Een tik op een bol, en hij zegt zijn klank.
  - De afstand is de tijd: ver uit elkaar duurt *soep* 2,4 tellen, halverwege 1,0 en tegen elkaar 0,4. Een vonkje loopt van bol naar bol, zodat je de tijd ook ziet.
  - Raken ze elkaar: plop, en het hele woord klinkt. Vlug langs elkaar schuiven mag ook.
  - Een geplakt woord pak je aan een eind en draai je om als een stokje: soep is dan poes. Recht naar buiten trekken maakt los.
- **Van Haas**: een dichte harmonica van drie of vier brokken met een plaatje erop (Haas, huis, Das, soep), veel te vlug. Veeg of tik, en hij wordt langzamer, tot ze los hangen. Bij Das gaat het verder: tot hij zo langzaam praat als Krul.
- **Verhaal 1**: Soep, Pet, Boot, Maan en Das, naar de tekst van `verhalen/uitgeschreven/hup-1.md` (met de redactie erin). Elke volgorde doet iets: soep, poes en oeps; pen en nep; pan en nap; maan en naam.
- **Los spelen met de bollen** (`spel/verhaal/hoofdstuk0.gd`, de knop met drie bollen): Krul zegt steeds een ander woord, het kind plakt het, en het ding valt in het gras. Eend draait het om: kat wordt tak. Elke vierde keer zoeft Haas langs met een dichtgeknepen woord dat je eerst open moet trekken (s - o - k). Wat er ligt zegt zijn naam als je het aantikt. Ook erin: pot en top, lip en pil, maan en naam, en het geheim: *pop* achterstevoren is nog steeds pop. Hier voel je het kunstje het vlugst.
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
- **Niemand heeft de stemmen beluisterd.** Ze zijn nagemeten (elke zin verstaan, elke klank herkend), meer niet.
- De klanken *ie*, *ui* en *g* zijn nieuw (1 januari 2027) en nog niet met oren gekozen.
- Meeluisteren bij *mmm* zit er niet in: dat wacht op de eigenaar. Het gaat nu met een vinger op het huisje.
- Nog niet op een echte telefoon geprobeerd, en er speelde nog geen kind mee.

## Voor oren (2 januari, na het naluisteren)
Dit verstaat Whisper of de klankenherkenner niet goed, en ik kan het niet horen:
- `stem/nl/kussen.ogg` (Eend, "Kussen!"): nieuw gekozen, de duidelijkste van 54; de oude staat in `tmp/nakijk/kussen-oud.ogg`.
- Eend zegt *ei* misschien als "eej": `stem/nl/een_ei_ik_heb_een_ei.ogg`, `dag_ei.ogg`, `ei.ogg` (Whisper schrijft "A", "hey", "Ey").
- `stem/nl/kijk_dan_hier.ogg` (Mier): bijgeknipt.
- `stem/woord/weg.ogg` (uit Los, met de nieuwe w): de klankenherkenner hoort er een klinker voor.
- In de spelletjes slikt de stem de r in: `taart`, `vork`, `wortel`, `krul`; en de stukjes `olifant_2` ("lie") en `olifant_3` ("fant") zijn onduidelijk.
- De stukken van het lied klinken na "Waar zijn ze?" en als Haan ze kraait vlug achter elkaar, elk een halve tel: zo staat het in het verhaal (op de maat van kukeleku), maar van het lange *kuuu* van Koe hoor je dan alleen het begin.

## Wat de eigenaar moet beslissen
1. **De losse klanken** komen van Los. Klinken de *p* en de *t* in deze bollen goed, zonder "uh"? En de *d*: die duurt een halve tel.
2. **De stemmen** van Krul, Eend, Haas, Geit en Das (`zinnen.json` heeft bij elke zin hoe hij gespeeld wordt).
3. (Het gemompel is weg: alles heeft nu een stem.)
4. **De denkballon** verklapt al wat het woord wordt voor het kind het hoort. Zonder stemmen moet dat; mag hij weg (of later komen) als de stemmen er zijn?
5. **Omdraaien als een stokje** heb ik erbij bedacht, omdat het verhaal "draai je ze om" zegt. Losse bollen langs elkaar schuiven kan ook.
