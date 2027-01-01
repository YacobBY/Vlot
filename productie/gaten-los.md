# Gaten in Los: wat verhaal 2, 3 en 4 nodig hebben (1 januari 2027)
`er al` = staat in de kast (waar). `komt eraan` = op de lijst van een tekenaar die nog bezig is. `nieuw` = mij gelukt, staat in de kast. **mist** = nog niet getekend.
Het losse vel is `kast/beeld/los_spul.png/.json` (bron `gereedschap/kunst/onderdelen/los_spul.gd` en `onderdelen/los/`). In de .json staat onder `plek` waar elk ding hoort: plek, punt in kunstpixels, en voor of achter wie.

**Overnemen in Los:** `kast/beeld/los_*.{png,json}` naar `spel/beeld/`, `kast/beeld/dieren/<id>.*` naar `spel/beeld/dieren/`, `kast/beeld/portretten/<id>.*` naar `spel/beeld/portretten/`. Neem per hoofdstukje alleen wat je gebruikt: een dier is 15 tot 65 kB, een vel met losse dingen 2 tot 45 kB.
**Zo gaat iemand iets anders aanhebben:** het is een ander dier op dezelfde plek (`das` wordt `das@bil` wordt `das@bril`). Een houding die een variant niet heeft, valt terug op stilstaan.
**Gecontroleerd (03:05):** elk ding met een plek in de json is op dat punt gelegd en bekeken, en wat in de kast ligt is gelijk aan wat de bron nu bakt. **Niet geprobeerd:** in het spel zelf, en de avondkleur van de losse dingen (die legt het spel eroverheen).

**Hangt aan andermans vel:** een paar platen zijn gemaakt uit platen in de kast. Verandert zo'n vel, bak dan het mijne mee: `erf` -> `los_spul3`, `waslijntuin` -> `los_spul`, `nachtdak` -> `los_spul4`, `zomerstoep` of `dorpskermis` -> `los_spiegel` en `los_punt_ding`.

**Wat nog mist:** niets uit de tekst dat ik gevonden heb. Wel iets om te weten: het dorpsplein is er alleen in de winter, dus hoofdstukje 16 speelt op de zomerstoep.

## Verhaal 2 (winter)
| wat | hoofdstukje | staat |
|---|---|---|
| Koe als kok: koksmuts, blauw schort, grote lepel, leeg bordje om haar nek | 6, 10 | nieuw: `dieren/koe@kok` (`roert`, `tikt`, `geeft`, `buigt`), zonder lepel `dieren/koe@kokleeg` (lopen = kar duwen, `duwt`), en twee portretten. `anker.bord` = midden van het bordje per houding en kant, `anker.lepel` = de kom van de lepel |
| Kat doet wat het kind leest: `eet` (met de lepel), `niest`, `trekt`, `hangt`, `klimt`, `aait`, `reikt`, `springt`, `gluurt` ergens in, ligt `languit`, `duwt`, en `zegel` (Punt plakt op haar voorhoofd) | alle verhalen | nieuw: `dieren/poes@doet`, op de beeldpunt dezelfde Kat als `poes@speler` (haar portret blijft dat van `poes@speler`). `anker.hand` = waar ze iets vasthoudt: leg dat op het eind van de staart, op de mouw van de vent, op de sport van de ladder. Klimmen: richting 1 of 2 (van achteren) |
| Vos doet wat er staat: hij rolt om van het lachen (7), tilt om de beurt een poot op (6, 16), slaapt met zijn neus in zijn kom (10), kijkt scheel naar de zegel op zijn neus (16) | 6 tot en met 16 | nieuw: `dieren/vos@doet` en portret (`lacht`, `tilt`, `kom`, `scheel`, `scheel_praat`) |
| Punt doet wat er staat: proest met zijn poten voor zijn mond (7), knijpt zijn neus dicht (11), zijn stekels waaien plat (15), legt zijn oor op het spoor (17), steekt zijn tong uit (20) | 7 tot en met 20 | nieuw: `dieren/egel@doet` (`proest`, `knijpt`, `knijpt_praat`, `plat`, `luistert`, `tong`); portret blijft `egel@punt` |
| Punt opgerold tot een bol: hij rolt achter Kat aan, gluurt tussen zijn stekels door, en prikt (er landen letters op) | 7, 18 | nieuw: `dieren/egel@bol` (`rolA` tot en met `rolF` is een hele slag, `gluurt`, `prikt`) |
| Das met een bil op zijn neus | 6, 7 | nieuw: `dieren/das@bil` en portret, alle houdingen van Das, en `schud` (pffft), `groet` (tikt tegen zijn pet) en `voelt` (hij voelt aan zijn neus). `anker.bril` = waar de bil zit |
| Das met een echte bril | 7 tot en met 10 | nieuw: `dieren/das@bril` en portret, alle houdingen, en `groet` (tikt tegen zijn pet) en `oren` (poten over zijn oren; B = een oor open) |
| Vos met zijn hoed op; met een blauwe snuit van de pen; met soep over zijn oren | 6 | nieuw: `dieren/vos@hoed`, `dieren/vos@inkt` en `dieren/vos@soep`, met portret. Bij die laatste twee is `drinkt` (A en B) het eten zelf: door de pen, of met de hele pan |
| de losse bril: in de poot van Das, op de neus van Kat; en het beeld door twee ronde glazen | 7 | nieuw: `bril_los`, `bril_kat`, en een eigen vel `beeld/los_bril` met `brilkijk` (270 x 360, over de hele plek) |
| de staart krult om Kat heen en tilt hem op | 8 | nieuw: `staartlus_achter#0..1` achter Kat (houding `zit`), `staartlus_voor#0..1` ervoor: samen omhoog en omlaag schuiven |
| de kar van Koe met een pan en een pen | 6, 10 | nieuw: `los_spul` `kar#0..3` (de wielen draaien), `kar_pan` `kar_pen` `kar_leeg` (wat Vos pakte is weg), `kar_soep#0..3` (dampt), `kar_wortel#0..1` (de deksel wipt op) |
| los: pan, pen, lepel, kom, damp | 6, 10 | nieuw: `pan` `pan_soep` `pan_schep`, `pen_riet` `pen_ligt`, `lepel_bek` `lepel_schep` `lepel_ligt`, `kom_soep` `kom_vlok` `kom_leeg`, `damp#0..3` |
| de soep zakt, en dan een kale geul; soep om de enkels van Vos; de wortel; de spat | 6 | nieuw: `soep_laag#0..2`, `geul` (zelfde nulpunt als het ding `soep`), `enkels#0..2`, `wortel#0..2` `wortel_ligt` `wortel_hoed`, `spat` |
| de kaart die dwarrelt, en op de rug van Punt | 6 | nieuw: `kaart#0..3`, `kaart_rug` (op `anker.rug` van egel@punt, 2 px hoger) |
| stoep, soep, borden, lampjes, lantaarn, vlokken, klokken, staart, grote klok | 6 tot en met 10 | er al: `plekken/dorpsplein` |
| de rij kuilen over het plein, zonder tenen | 7 | nieuw: `kuilen` (zelfde nulpunt als het ding `poten`; als Kat door de bril kijkt komt `poten` ervoor in de plaats) |
| de afdruk zo groot als een bad; zonder bril een kuil; de kleine van Punt | 7 | nieuw: `kuil`, `afdruk` (Kat past erin), `afdruk_punt` |
| sneeuw van de lantaarnkap, op de pet van Das, op zijn glas | 7, 8 | nieuw: `kapsneeuw#0..2`, `plukje_pet`, `plukje_glas` |
| wekkers in de sneeuw om op te tikken, en een kleintje op de bril | 7, 8 | nieuw: `wekker#0..2` (ook `_blauw` `_groen`; 2 = hij rinkelt), `wekkertje#0..1` |
| vlok van dichtbij | 8, 10 | nieuw: `vlok`, `vlok_klein` |
| sneeuw op de toren die de staart verbergt en eraf glijdt | 8 | nieuw: `torensneeuw#0..3` (voor de staart; 3 blijft liggen) |
| twee ogen half achter haar in het raam | 8 | nieuw: `luikogen#0..1` (linkerraam), `raamogen#0..1` (rechterraam, als de staart binnen is) |
| Punt onder de sneeuw | 8 | nieuw: `hoop_punt#0..1` |
| de waslijn met sok, rok, muts en een vent of een vest; de vent op zijn kop; een teen door de sok; het vest over drie bulten; Kat en Das erin | 9 | er al: `plekken/waslijntuin` (winter; `vent` 8, `vest` 4, `sok` 3, `vestberg` 3, `vest_kat`, `vest_das`). **Gebruik die, en niet `geitwei`**: daar is het zomer |
| Das uit de mouw met zijn bril op; een mouw die wijst; de muts over Punt | 9 | nieuw: `vest_das_bril#0..1`, `vest_wijst#0..2`, `muts_punt#0..1` |
| Das met het vest in zijn armen, en een mouw zwaait | 9, 10 | nieuw: `dieren/das@vest` en portret (`zwaait`) |
| het gezicht van de vent naast zijn tekstballon | 9 | nieuw: `portretten/vent`, alle gevoelens (bij `sip` hangt zijn snor). Zelf hangt hij in `plekken/waslijntuin` |
| het beest, ook met het vest aan | 10 | er al: `dieren/beest`, `dieren/beest@vest`. Met zijn rug naar ons toe = richting 1 of 2; zo dun als glas: doe dat met doorzichtigheid |
| het vest als nest | 10 | nieuw: eerst `vestnest_achter`, daarop het beest (`slaapt`, 6 px hoger), en daaroverheen `vestnest_voor` en `vestnest_mouw` |
| lange tafel, het verfrommelde blad, de dooi, de schone streep | 10 | nieuw: `feesttafel` `feesttafel_leeg`, `blad#0..2`, `drup#0..3`, `veegstreep` |
| de woordtrap | spelletje | er al: `plekken/torenhal` en `torentrap`; wat boven staat tekent de bouwer van de spelletjes |

Foto's: `productie/foto/los-6-soep.png`, `los-6-pen.png`, `los-6-eet.png`, `los-7-bil.png`, `los-7-kuilen.png`, `los-7-afdruk.png`, `los-7-bril.png`, `los-7-bril-kat.png`, `los-8-toren.png`, `los-8-staart.png`, `los-8-trekt.png`, `los-9-vent.png`, `los-9-hangt.png`, `los-9-vest.png`, `los-10-feest.png`.

## Verhaal 3 (lente)
Losse dingen staan in `kast/beeld/los_spul3.png/.json` (met `plek` erbij). Plekken: hoofdstukje 11 op `erf`, 12 op **`lentewei`** (daar staan de boem en de bloem, en de molen draait in de verte; `dorpstuin` is herfst en avond), 13 en 15 op `molenberg`, 14 op `spoorlijn`.

| wat | hoofdstukje | staat |
|---|---|---|
| Vos met zijn groene hoed op | alle | nieuw: `dieren/vos@hoed` en portret, alle houdingen |
| het nest met drie eieren, de mest, de zon, de staldeur, de paal, de drinkbak | 11 | er al: `plekken/erf` |
| het nest leeg, en met een ei | 11 | nieuw: `nest_leeg`, `nest_ei` (zelfde nulpunt als het ding `nest`) |
| de mesthoop ernaast, met een spoor van heel kleine pootjes dat ophoudt; een vlieg | 11 | nieuw: `mesthoopje`, `mesthoopje_spoor`, `vlieg#0..1` |
| Kip zakt en wordt twee keer zo breed | 11 | er al: `dieren/kip` (`broed`), `kip@nest` |
| Kip in de drinkbak tot aan haar nek | 11 | nieuw: `bak_voor#0..1` over Kip heen (Kip op 50,318), `spetters#0..1` |
| boem, bloem, knal, mutsje, bloesem, hommel | 12 | er al: `plekken/lentewei` (de bloem is daar geel, zoals in het verhaal) |
| Vos met een zwarte snuit en zijn oren naar achteren; zijn poten over zijn oren | 12 | nieuw: `dieren/vos@roet` en portret (`oren`) |
| Das zwart, op twee ronde plekken na | 12 | nieuw: `dieren/das@roet` en portret |
| Das met geel stof op zijn bril | 12 | nieuw: `dieren/das@stof` en portret |
| de hoed vliegt, en landt op Punt, en Punt kruipt er dieper onder; de gieter; het madeliefje | 12 | nieuw: `hoed#0..3`, `hoed_punt`, `hoed_punt_diep`, `gieter#0..2`, `madelief#0..1` |
| de molen, kast, kwast, wieken, ladder, bord, sokken, lange sjaal, de deur, de verfpot en de sok in geel en groen, drie voetjes verf, het vosje als schaduw, de wagon en de kist | 13, 15 | er al: `plekken/molenberg` |
| Das sleept de kast aan zijn steel | 13 | nieuw: `sleept` in `dieren/das@bril` (`anker.hand` = waar hij hem vasthoudt) |
| Das met de kwast: blauw, geel en groen; en de rare kwast die zijn haren laat hangen | 13 | nieuw: `dieren/das@kwast` (`verft`, `kwastsip`), `das@kwastgeel`, `das@kwastgroen`, met portret |
| een klodder op Punt, een druppel op een neus | 13 | nieuw: `klodder_*`, `neusdruppel_*` (blauw, geel, groen) |
| spook, spoor, trein, wagon, kist, zak, sein, slagboom | 14 | er al: `plekken/spoorlijn` |
| het spook als los figuur, en zijn gezicht naast de tekstballon | 14, zinnenmolen | nieuw: `dieren/spook` (ook `au`, `zingt`, `danst`) en `portretten/spook` |
| rook als een o; de trein en de wagon die rijden | 14 | er al: `plekken/spoorlijn` (`rookring`, `treinrijdt`, `wagonrijdt`) |
| Vos in zijn locomotief | 14 | nieuw: `vos_loco#0..2` (zijn kop door het dak) |
| het vosje | 14, 15 | er al: `dieren/vosje` (`blaast`, `zitblaast`, `kijkop`) |
| het vosje met zijn mutsje op | 15 | nieuw: `dieren/vosje@muts` en portret, alle houdingen |
| bloesem tussen de stekels van Punt | 15 | nieuw: `bloesem_punt` |
| de zinnenmolen | spelletje | er al: dieren en plekken; het spel zet ze samen |

Foto's: `productie/foto/los-11-nest.png`, `los-12-lentewei-roet.png`, `los-12-bloem.png`, `los-13-kast.png`, `los-13-molen-verf.png`, `los-14-trein.png`.

## Verhaal 4 (zomer)
Losse dingen staan in `kast/beeld/los_spul4.png/.json` (met `plek` erbij). Plekken: hoofdstukje 16 op **`zomerstoep`** (het dorpsplein is er alleen in de winter), 17 op `beekweg` (met nacht), 18 op `dorpskermis`, 19 op `dashuis` en `nachtdak`, 20 op `plas` (van Los zelf).

| wat | hoofdstukje | staat |
|---|---|---|
| Punt als tegel, als zegel, de losse tegel met de mier, het ijsje, de bol | 16 | er al: `plekken/zomerstoep` (`tegelpunt` 5, `zegelpunt` 5, `lossetegel` 4, `ijsje` 2, `bol`) |
| het gezicht van Punt als hij een tegel, een zegel of een kegel is (hij praat gewoon door) | 16 tot en met 18 | nieuw: `portretten/egel@tegel`, `egel@zegel`, `egel@kegel`, alle gevoelens en monden |
| de brief groot, met Punt als zegel | 17 | er al: `plekken/zomerstoep` `briefpunt#0..2` |
| het aanplakbord in de zomer, met de twee bladen van de winter | 16 | nieuw: `prikbord` (er stond er geen op de zomerstoep) |
| de zegel dwarrelt, klein genoeg voor een neus | 16 | nieuw: `zegeltje#0..3` |
| de z plakt: een draad lijm | 16 | nieuw: `lijm#0..2` |
| Kat duwt de slak | 17 | nieuw: `duwt` in `dieren/poes@doet` |
| Das met de brief: hij draait hem om, en houdt hem vlak voor zijn neus | 17 | nieuw: `dieren/das@brief` en portret (`leest`, `neus`; `anker.zegel`) |
| Krul met de brief op zijn huisje, met en zonder zegel | 16, 17 | nieuw: `dieren/krul@brief` (Punt zit rechtsboven, `anker.zegel`), `dieren/krul@post` (zoekt nog een zegel), met portret |
| de rook van Das krult als een slakkenhuis; het heel kleine briefje van de mier | 17 | nieuw: `rookslak#0..2` (in plaats van het ding `damp`), `minibrief` |
| de tong van de kikker | 17 | nieuw: `tong#0..2` (de kikker zit in `put#3` van `beekweg`) |
| Das met een lamp in de deur | 17 | nieuw: `dieren/das@lamp` en portret (`anker.licht`) |
| Das met Punt als kegel onder zijn arm | 17, 18 | nieuw: `dieren/das@kegel` en portret (`kegel`: de kegel praat) |
| de neus van Punt door een bordje | 18 | nieuw: `neus_door#0..1` (groot, want de bordjes staan dan groot in beeld) |
| kegels, bal, kraam met regel, vlegel, zegel en vogel, tafel, wafel, kopje, opgerolde vlag, draaimolen | 18 | er al: `plekken/dorpskermis` |
| Das zonder pet; met een kamer aan een steel; met de hamer | 19 | nieuw: `dieren/das@kaal`, `das@kamer` en `das@hamer`, met portret. Tegen de muur slaan is `muur` (A = optillen, B = raak; richting 1 of 2, want dan zie je hem van achteren), in de lucht `slaat`. `anker.slag` = waar hij raakt: op `dashuis` staat hij op 176,215 (kamer) of 175,217 (hamer), dan raakt `muurB` precies de kop van de spijker |
| de kamer van dichtbij (lampje aan, uit, gordijntjes dicht, bed springt op), de hamer | 19 | nieuw: `kamer#0..3`, `hamer` |
| het bedje dat uit het raampje vliegt | 19 | nieuw: `bedje#0..1` |
| Punt flitst: plat, dun, lang, en dan iets waar geen woord voor is | 19 | er al: `tegelpunt`, `zegelpunt`, `kegelpunt`; nieuw: `punt_raar#0..1` |
| spijker recht, krom en erin; de pet op tafel en aan de spijker | 19 | nieuw: `spijker#0..2` en `pet_haak0` tot en met `3` op 213,168, in de muur tussen het aanrecht en de deur; `pet_tafel` op 78,256. **Laat op `dashuis` de dingen `ton` en `wafel` weg**: de ton staat voor die muur, en de wafel ligt waar de pet ligt |
| ladder, adder, maan, haan, letters boven de heuvel | 19 | er al: `plekken/nachtdak` |
| de adder doet of hij slaapt, doet een oog open, en krult als een sjaal om Kat | 19 | nieuw: `adder_slaapt`, `adder_oog` (zelfde nulpunt als het ding `adder`), `adder_sjaal#0..1` (over Kat, houding `zit`) |
| de vlag op de schoorsteen | 19 | nieuw: `vlag#0..3` |
| Punt wordt grijs, en krijgt per letter kleur terug | 19, 20 | nieuw: `dieren/egel@grijs0` (alles grijs), `1` (neus), `2` (stekels), `3` (buik), en dan `egel@punt` (poten). Ook als portret |
| wat je in het water ziet: tegel, zegel, negen kegels, Punt met zijn tong, Punt en Kat | 20 | nieuw, in een eigen vel `beeld/los_spiegel`: `spiegel_tegel` `spiegel_zegel` `spiegel_kegels` `spiegel_punt` `spiegel_samen`, elk 2 beeldjes. Goed te zien op 160,122 (achter de boot) |
| Das met de pan vol inkt en de pen | 20 | nieuw: `dieren/das@pan` en portret |
| het briefje van de reiger: het dwarrelt, ligt gevouwen, ligt open | 20 | nieuw: `briefje#0..2`, `briefje_dicht`, `briefje_open` |
| de fles, de pan met inkt, de blauwe bel | 20 | nieuw: `fles#0..2`, `fles_staat` `fles_vol` `fles_ver`, `pan_inkt`, `inktbel#0..2` |
| de reiger met het briefje, lopen, geven, wegvliegen | 20 | er al: `dieren/reiger@brief` (`geeft`), `dieren/reiger` (`vlieg`) |
| letters vissen | spelletje | de bouwer van de spelletjes tekent de vissen zelf |

Foto's: `productie/foto/los-16-zegel.png`, `los-17-duwt.png`, `los-18-bol.png`, `los-19a-kamer.png`, `los-19a-hamer.png`, `los-19b-vlag.png`, `los-19c-adder.png`, `los-19-klimt.png`, `los-20-plas-grijs.png`.

Alle nieuwe portretten bij elkaar: `productie/foto/los-portretten.png` en `los-portretten-nieuw.png`.
