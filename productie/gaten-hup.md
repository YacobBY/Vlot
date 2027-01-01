# Wat Hup nog miste (1 januari 2027, tekenaar "gaten-hup")
Per hoofdstukje alles wat in `verhalen/uitgeschreven/hup-1.md`, `-2.md` en `-3.md` te zien moet zijn. **er al** = stond er al (waar), **nieuw** = nu getekend, **komt** = iemand anders is ermee bezig, **mist** = er is nog niets.

## Zo gebruik je het
- **Losse dingen** staan in `kast/beeld/`: `hup_spul` (verhaal 1, in je poten), `hup_weg` en `hup_put` (verhaal 1, op het weggetje en voor het raam van Das), `hup_spul2` (verhaal 2), `hup_bus` (verhaal 2, de bus), `hup_spul3` en `hup_schaduw` (verhaal 3), `hup_titel` (het beginscherm), `hup_woord` en `hup_woord2` (plaatjes voor in een ballon). Een overzicht met namen: `productie/foto/vel-hup_*.png`. Halen met `Platen.plaat("hup_spul", "pen")`.
- **Punten** staan ook in de .json van het vel, onder `plek`: `"eilandje": ["beekweg", 92, 276, true]`. Het zijn kunstpixels (270 x 360) van de plek: leg (0, 0) van de plaat daar. `boven` = zet hem op de bovenkant van de kop. Wat `ver` is ligt plat op de grond, onder de dieren.
- **In de nacht** kleurt het spel alles mee. Deze platen zijn al nachtkleurig of geven zelf licht, dus zonder tint: `maan_*`, `bult_*`, `donker_*`, `raam_nacht`, `zon_randje`, `hek_hap_nacht`, `raam_*` van de bus, `koplamp`, `ooglicht`.
- **Varianten van dieren** hebben een eigen vel in `kast/beeld/dieren/`, en doen alles onder dezelfde namen als het gewone dier (rust, praat, loop, hupje ...): verwissel gewoon het id.
- **In een ballon en in een bol:** `hup_woord` en `hup_woord2`, op ballonmaat (hoogstens 60 breed en 48 hoog). Zet `"hup_woord", "hup_woord2"` vooraan in `VELLEN` van `ui/plaatje.gd`, dan ziet het kind in de ballon hetzelfde ding als in het verhaal (anders is de pan daar rood, de pet blauw en de sok mintgroen). In `hup_woord`: papierboot, pan, pan_om, pen, nap, pet, soep, stoel, sok, zeef, volle_maan; mat, muts, mand, lamp, koffer, halte; kom, mok, o. In `hup_woord2`: huis (dat van Das, zoals het ver weg staat), weg, regen, drup, water, muziek, hup, slaap, stapjes, lip, pil, top en naam voor het losse spelen, en palm en riem voor verhaal 2. Voor de bus neem je `krul@bus/rust/0`. De gewone `papierboot#0` en `kom#1` zijn voor op de plek zelf: de boot is te groot voor een ballon, en `soep` is te groot voor in een poot.
- **De poes:** `hup_poes` in plaats van `poes@speler` (die heeft de tas en de halsdoek van de speler van Leesspel). Zelfde rode vacht, groene ogen, en ze kan likken, een poot afschudden, drinken, duwen en met een oog gluren.

## Voor wie verhaal 1 bouwt: wat er nu als stand-in in het spel zit, en wat ervoor klaarligt
**Geproefd in het echte spel, op een kopie** (`productie/foto/hup-spel-pan.png`, `-boot.png`, `-deur.png`, `-keuken.png`): `productie/gaten-hup-wissel.py <map van spel>` doet deze ruil voor hoofdstuk 2, 3, 4 en 5 en voor de ballonnen (ook `hup-spel-maan.png`, `-pet.png` en `-vouwen.png`); lees hem als voorbeeld, of draai hem met `--echt`.

Kopieer eerst `kast/beeld/hup_spul.*`, `hup_weg.*`, `hup_titel.*`, `hup_woord.*`, `hup_woord2.*` en de vellen van de dieren naar `spel/beeld/`. Een andere dracht van een dier is alleen een andere `plaat`: `wereld.zet_dier({"id": "krul", "plaat": "krul@onder", ...})`. Een ding leg je neer met `tex` en `schuif` (dat is dx, dy) van `Platen.plaat("hup_spul", "...")`, dan staat (0, 0) goed.

| nu (`verhaal/`, `Plaatje`) | in de plaats |
|---|---|
| `PLAAT` en `DIER`: `"poes": "poes@speler"` | `"hup_poes"` |
| hoofdstuk 2, `pan_hoed`, `pan_hoed4` over een verborgen Krul | het dier `krul@onder`, en `krul@onder4` met de poes; voor het vallen de plaat `krul@onder/slaaptA/0` |
| hoofdstuk 2, `pen`, `nap`, `pet`, `paraplu` | `pen`, `pen_nep#0 #1`, `nap#1` tot `#3`, `pet`, `denk_paraplu#0 #1 #2` |
| hoofdstuk 3 en 5, `pan_om` op Kruls kop | het dier `krul@pan` |
| hoofdstuk 3, `boot_achter`, `boot_voor` (`offset` -62, -62) | `papierboot_achter`, `papierboot_voor#0 #1`, met hun eigen `schuif`; `BOOT` op (160, 212): verder naar voren zit Haas achter het rabarberblad. `ZIT`: haas (-48, -9), poes (-18, -6), krul (16, -3), eend (42, -11). Wie eruit springt: eend (174, 264), `haas@water` (126, 262), `krul@panboot` (158, 266). Varen: 6 naar rechts en 14 omhoog. `diep` mag dan weg: neem `papierboot_laag_*` en `papierboot_zacht_*` |
| hoofdstuk 3, `_vouw_open` (schaal) | `papier#0 #1 #2 #3`, en dan de boot |
| hoofdstuk 4, de nacht | `maan_weg`, `maan_vol`, `maan_voor`, `bult_*`, `donker_krul`, `donker_poes`, `boot_tak` (op (270, 140), zijn vlak is [186, 134, 74, 62]) |
| hoofdstuk 5, `das` aan de deur, en in de keuken | `das@pyjama`, en `das@lepel` |
| hoofdstuk 5, `papierboot` op de kop van Haas | het dier `haas@hoed` |
| hoofdstuk 5, een `sok` bij Geit | `geit/hapA B`: daar zit hij al in haar bek; daarna `sok_zeef#0 #1 #2` |
| hoofdstuk 5, `stoel`, `soep` | `stoel#1` (Eend 12 pixels hoger), `kom#1` op ware grootte (bij Krul 30 naar rechts, anders staat hij voor zijn neus), en leeggegeten `kom#3` |
| hoofdstuk 5, de keuken overdag | het is nacht: `dashuis` met `avond`, en `raam_nacht#0` voor het raam |
| het beginscherm, `_plaat_huis` | `hup_titel` `huis1_1` tot `huis1_5` |

## Het beginscherm
| wat | | waar |
|---|---|---|
| vijf huisjes, een per hoofdstukje, zonder letters: het dak is wat er in dat hoofdstukje gebeurt | **nieuw** | `hup_titel` `huis1_1` (kom soep), `huis1_2` (pan), `huis1_3` (boot van papier), `huis1_4` (maan), `huis1_5` (Das); elk `#slaapt` (grijs, nog niet aan de beurt), `#open`, `#licht` (uit). (0, 0) = de drempel; ze zijn 46 tot 60 breed, en staan goed op de plekken die `titel.gd` al heeft |
| dezelfde rij voor de twee andere verhalen | **nieuw** | `huis2_1` mat, `huis2_2` muts, `huis2_3` lamp, `huis2_4` koffer, `huis2_5` paddenstoel; `huis3_1` haan, `huis3_2` kom met brokken, `huis3_3` scheve zon, `huis3_4` slapende koe, `huis3_5` zon |

## Verhaal 1

### 1. Soep
| wat | | waar |
|---|---|---|
| het weggetje, rabarber, busje, put met emmer en kikker, stapstenen, vis, damp | er al | `beekweg` |
| Krul (binnen, een oog, hupje), Eend (duwt, drijft, duikt), Haas (ren, ratel, hijg) | er al | `krul`, `eend`, `haas` |
| de damp in de vorm van een kom | **nieuw** | `hup_weg` `damp_kom#0` (hij komt), `#1 #2` (kom met sliertjes); punt (201, 76), ver; zet `damp` zolang uit |
| een pissebed die uit het busje kijkt | **nieuw** | `hup_weg` `busje_pissebed#0 #1` (kijkt), `#2` (kiertje, en dan dicht); punt (98, 290), in plaats van `busje` |
| de pissebed zelf | **nieuw** | dier `pissebed` |
| de stoel in een wolkje, en hij valt om | **nieuw** | `hup_spul` `denk_stoel#0 #1 #2`, boven de kop van Eend. Een lege wolk is `denkwolk` |
| de poes | **nieuw** | dier `hup_poes` |
| de dauwdruppel, de regen, de bollen, de harmonica | er al | tekent het spel zelf |

### 2. Pet
| wat | | waar |
|---|---|---|
| plassen op het weggetje (Eend staat in de grote) | **nieuw** | `hup_weg` `regenplas1` (168, 308), `regenplas2` (70, 318), `regenplas3` (108, 272), elk `#0` stil en `#1 #2` een kring; ver |
| de pen, rechtop naast Krul, en boven zijn kop | **nieuw** | `hup_spul` `pen` op de grond, `pen_boven` (boven) |
| de pen die nep is | **nieuw** | `hup_spul` `pen_nep#0 #1`: hij zwabbert |
| de pan die valt, en over Krul heen blijft staan, met twee ogen eronder | **nieuw** | dier `krul@onder`; om hem te laten vallen neem je houding `slaaptA` (alleen de pan). De ogen zie je van alle kanten, ook als hij van je af hupt; zijn bollen komen onder de rand vandaan. `tilt` = hij tilt de rand op en kijkt naar buiten. Anker `bodem` = bovenop, voor de regen en de pet |
| vier ogen, als de poes erbij schuift | **nieuw** | dier `krul@onder4` (haar staart paste er niet onder) |
| de nap die volloopt, en de poes drinkt | **nieuw** | `hup_spul` `nap#0` leeg, `#1` half, `#2 #3` vol met een kring; `hup_poes/drinktA B`, met haar bek op het midden van de nap |
| de paraplu in een wolkje, en hij klapt om | **nieuw** | `hup_spul` `denk_paraplu#0 #1 #2` |
| de pet die boven op de pan valt | **nieuw** | `hup_spul` `pet`, op anker `bodem` |
| de poes onder het dakje van de put | er al + nieuw | `hup_poes/sip`, `schudtA B`; zet haar op (226, 272) |
| Krul op een eilandje, en het huis van Das ondersteboven in het water | **nieuw** | `hup_weg` `eilandje#0 #1` (92, 276) en `spiegelhuis#0 #1` (208, 166), allebei ver, boven op `plas` |

### 3. Boot
| wat | | waar |
|---|---|---|
| het meer | er al | `plas` van `beekweg` (stenen uit) |
| Krul met de pan als hoed | er al | `krul@pan` |
| de pan zakt over zijn ogen, en hij zet hem weer recht | **nieuw** | dier `krul@deur` (`zakt` A B, en dan `rust`): dat is `krul@pan` met twee dingen erbij |
| de put is vol, en de kikker zit boven op het dakje | **nieuw** | `hup_put` `put_vol#0 #1`, in plaats van `put`, op (229, 291); `dak_kikker#0` zit, `#1` kwaak, `#2` springt, op (227, 229) |
| het papiertje dat Haas openvouwt: pakje, strook, vel, hoed, boot | **nieuw** | `hup_spul` `papier#0` (in zijn poot: bij `haas/wijs` naar rechts 23 rechts en 25 boven zijn voet), `#1 #2` (op de grond, 44 rechts en 4 onder zijn voet), `#3`, en dan `papierboot#0 #1` |
| de boot waar vier dieren in passen | **nieuw** | `hup_spul` `papierboot_achter`, dan de dieren, dan `papierboot_voor#0 #1` (met een strook water ervoor, dan zie je geen poten onder de romp uit). Vanaf (0, 0) van de boot: Haas (-48, -9), de poes (-18, -6), Krul (16, -3), Eend (42, -11), allemaal `zit`. Aan de kant (150, 250), op het meer (160, 212) |
| te zwaar: het water tot de rand | **nieuw** | `papierboot_laag_achter`, `papierboot_laag_voor#0 #1`; laat de dieren 13 pixels zakken |
| Haas in het water, als hij de laatste tik kreeg: tot zijn buik, en hij trekt de boot aan zijn sjaal | **nieuw** | dier `haas@water` (`trekt`); anker `sjaal`: span van daar een rode lijn (#E05A4A, 2 pixels) naar de punt van de boot |
| Krul in zijn pan, als hij de laatste tik kreeg | **nieuw** | dier `krul@panboot`: hij drijft, met kringen eromheen (`dobber`) |
| de plons, als er iemand uit springt | er al | `plons#0-2` van `stapbeek` |
| hij wordt zacht, een hoek vouwt om | **nieuw** | `papierboot_zacht_achter`, `papierboot_zacht_voor#0 #1` (leeg: `papierboot_zacht`) |
| Haas met de boot als hoed | **nieuw** | dier `haas@hoed`; los: `papierhoed` (boven) |

### 4. Maan
| wat | | waar |
|---|---|---|
| het weggetje in de nacht, zonder maan | **nieuw** | `beekweg` avond met `hup_weg` `maan_weg` erover, op (0, 0) (dat legt een stuk lucht over de maan) |
| de maan die opkomt | **nieuw** | `hup_weg` `maan_vol`: van achter het huis (212, 100) naar (235, 34). Met `maan_voor` erboven, op (0, 0), komt hij echt achter het huis van Das vandaan. Haal `maan_voor` weg zodra ze boven het dak is (hij ligt over het laatste stukje spoor), en laat `maan_weg` en `maan_vol` staan: de gewone maan heeft geen vlekken, en dan verspringt ze |
| vier bulten, een die gloeit | **nieuw** | `hup_weg` `bult_krul`, `bult_eend`, `bult_haas`, `bult_poes`: `#0 #1` ademt, `#licht` gloeit op; het voetpunt is dat van het slapende dier |
| twee ogen op steeltjes, en het groene oog | **nieuw** | `hup_weg` `donker_krul#0` open `#1` dicht `#2` omhoog; `donker_poes#0` streepje `#1` half `#2` open `#3` opzij |
| het zilveren spoor | er al | `spoor` van `beekweg` |
| de lus waar de poes kwam, de kring waar de pan viel | **nieuw** | `hup_weg` `spoor_lus#0-3` (84, 303) en `spoor_kring#0-3` (124, 286), ver, met hetzelfde tempo als `spoor` |
| de pannenkoek in een wolkje, rond en dan dubbel | **nieuw** | `hup_spul` `denk_pannenkoek#0 #1 #2` |
| de natte boot aan een tak, met druppels | **nieuw** | `hup_weg` `boot_tak#0 #1` (drup), `#2` (de hele plens); (270, 140), hij komt rechts het beeld in |

### 5. Das
| wat | | waar |
|---|---|---|
| de deur van Das bij nacht, met bel, lamp en spoor | er al | `dashal` (tekenaar weggetje2) |
| Krul rekt zich uit, zo lang als hij is, en komt tot de onderste plank | **nieuw** | dier `krul@deur` (`rek` A M B, `rekB` is het hoogst) |
| Das in een gestreepte pyjama, met een lamp | **nieuw** | dier `das@pyjama` |
| Das met een lepel (hij wijst ermee) | **nieuw** | dier `das@lepel` |
| Geit met een sok uit haar bek | er al | `geit/hapA B` (oker met blauw) |
| de sok als zeef, met soep die erdoor loopt | **nieuw** | `hup_spul` `sok_zeef#0` leeg, `#1 #2` er loopt soep door; boven een pan: (112, 112) |
| de tweede pan op het vuur | **nieuw** | `hup_spul` `pan_vuur#0-3`; in `dashuis` op (118, 128), `ketel` uit |
| de boot als kom op tafel, leeg en vol | **nieuw** | `hup_spul` `boot_kom#0` leeg, `#1 #2` vol, en hij houdt het net; (52, 238) |
| voor iedereen een kom soep | **nieuw** | `hup_spul` `kom#0` leeg, `#1 #2` vol, `#3` leeggegeten; `lepel_in_kom` |
| een stoel waar Eend op zit | **nieuw** | `hup_spul` `stoel#0-3` (vier kanten); Eend 12 pixels hoger dan de voet van de stoel; bij de tafel (118, 296) met `stoel#1` |
| het raam: het spoor in het maanlicht, en heel ver weg de pissebed | **nieuw** | `hup_weg` `raam_nacht#0`, en `#1 #2 #3` hij komt dichterbij; (0, 0) van `dashuis`, ver |

## Verhaal 2

### 1 en 2. Mmm, en meer mmm
| wat | | waar |
|---|---|---|
| een hoekje van een mat dat onder het huisje uit zwaait | **nieuw** | `hup_spul2` `uit_mat#0-2`. Alles wat eruit steekt ligt onder Krul, aan de achterkant van zijn huisje. Kijkt hij naar rechts, dan hoort de mat 18 pixels links en 12 boven zijn voet |
| de punt van een muts, en dan bijna de hele | **nieuw** | `uit_muts#0 #1` (zwaait), `#2`; 10 links, 4 boven |
| de mand, halverwege blijven steken | **nieuw** | `uit_mand`; 12 links, 2 boven |
| een maan van papier op een stok, en de achterkant is een zon | **nieuw** | `uit_maan#0 #1`, `uit_zon#0 #1`; 14 links, 22 boven |
| mat, muts en mand als ze eruit zijn | er al | `slakkenhuis`: `mat#0`, `muts#0`, `mand#0` (ze zijn net zo groot als Krul, en dat is de grap) |
| Eend met de muts over haar ogen, en ze tilt hem op | **nieuw** | dier `eend@muts` (`tilt`) |
| nu zit de poes in de mand | **nieuw** | `mand_poes` |
| Krul met een vol huisje: doorgezakt, hij rekt zich uit en veert terug, en dan pfff, plat | **nieuw** | dier `krul@zwaar` (`rek` A M B, `plat`, `plat_praat`) |
| het kussen in een wolkje, de veren vliegen eruit | **nieuw** | `hup_spul` `denk_kussen#0 #1 #2` |
| de poes op het dakje van de put | er al + nieuw | `hup_poes/slaapt`, op (234, 236) |
| Eend ondersteboven in een plas | er al | `regenplas1` met een omgekeerde Eend, door het spel |

### 3. Naar binnen
| wat | | waar |
|---|---|---|
| de gang, kapstok, lampje, voetstapjes, mat, muts, mand en maan op een hoop | er al | `slakkenhuis` |
| het schilderijtje met de zee en een parasol, en er rolt een golf doorheen | **nieuw** | `hup_spul2` `zeeschilderij#0`, golf `#1 #2 #3`; (75, 104) in `slakkenhuis`, in plaats van `schilderijtje` (dat was een blaadje sla) |
| de bocht om, en nog een bocht, de natte voetstapjes achterna | **nieuw** | plek `slakkenbocht`: `stap1` tot `stap4`, steeds dieper de krul in, en elk groepje glimt als je het aantikt (`#1`). Overdag de middelste bocht; `avond` is de laatste, bijna donker |
| twee oogjes in het donker | **nieuw** | `oogjes` in `slakkenbocht`, in de donkere stand (verberg ze tot dan), `#0` open `#1` dicht `#2` boos; los in `hup_spul2` |
| de riem die uit het donker valt, en een pootje dat hem weg trekt | **nieuw** | `riem#0 #1 #2` |
| een palm in een pot naast de kapstok, als het kind `p · a · l · m` plakt | **nieuw** | `hup_spul2` `palm#0 #1` (hij wiegt), op (127, 173) in `slakkenhuis`, ver; hij blijft staan |
| een hoedje wipt op, eronder hangt een kleiner hoedje, en daaronder nog een | **nieuw** | `hup_spul2` `kapstok_wip#0 #1`, in plaats van `kapstok`, op (75, 152), ver; daarna gewoon `kapstok#0` |

### 4. Mier
| wat | | waar |
|---|---|---|
| het middelste kamertje, rond, klein en roze | **nieuw** | plek `mierkamer`: `koffer` (dicht, open), `streepjes` (3, 4, half uitgeveegd), `stokmaan` (maan, zon), `lampje / raampje` (zelfde plek, laat er een zien), `voetstapjes`, `plankje`. Mier zit op staplek `mier` (`zit`, `zit_boos`, `zit_wijs`) |
| Mier zwaait met de maan op zijn stok, en met de achterkant: een zon | **nieuw** | dier `mier@maan` (`zwaai`, `zon`); verberg dan `stokmaan` |
| haar kaartje: een blad, met steeds een gaatje meer | **nieuw** | `hup_spul2` `kaartje#0` (een gaatje) tot `#5` (meer gat dan blad); de steel zit in haar hand |
| emmer, schep en zwemband uit de koffer | **nieuw** | `emmertje`, `schepje`, `zwemband#0` (`#1` als hij piept) |
| Mier zonder koffer: ze houdt met twee handen haar hoed vast, en ze kijkt op haar pols, waar niets zit | **nieuw** | dier `mier@reis` (`hoed` A B, `pols`) |
| het lampje wordt een raampje met een gordijntje | **nieuw** | in `mierkamer` `raampje`; in `slakkenhuis` `hup_spul2` `raam_binnen#0` dicht `#1` open `#2` avond, op (191, 50) in plaats van `lampje` |

### 5. Alle haltes
| wat | | waar |
|---|---|---|
| twee paddenstoelen als bushalte, met een bordje met een slakkenhuis en een belletje | **nieuw** | `hup_bus` `halte1#0` (rood) op (112, 276) en `halte2#0` (oranje) op (206, 330); `#1 #2` het belletje slaat |
| wat Eend roept, in een wolkje: een olifant, een fiets, licht | **nieuw** | `hup_bus` `denk_olifant`, `denk_fiets`, `denk_lamp` |
| Krul als bus: een raampje met Mier, ogen als koplampen, en de toeter | **nieuw** | dier `krul@bus` (`toet`, en `vol` als hij scheef hangt) |
| wie er uit het raampje kijkt | **nieuw** | `hup_bus` `raam_mier`, `raam_mier_knipper`, `raam_muis`, `raam_pissebed`, `raam_rups`, `raam_vol`, `raam_dicht` (gordijn), `raam_slaap`, `raam_donker`; op anker `raam` van `krul@bus` |
| zijn ogen als koplampen, in de avond, en hun licht op het weggetje | **nieuw** | `ooglicht` op de ankers `oog` en `oog_ver` van `krul@bus`; `koplamp` van tussen zijn ogen naar rechtsonder, plat op de grond |
| de muis met zijn reistas, en wat erin zit | **nieuw** | dier `hup_muis` (`wijs` = poot uitsteken, `teen` A B = een teen in zee, `gaapt` A B); `hup_bus` `muistas#0` kaas, `#1` met een hap eruit |
| de pissebed, en hij rolt zich op | **nieuw** | dier `pissebed` (`rol`, en `pissebed@bal`); in zee `drijft` |
| de rups | er al | dier `rups` (tekenaar dier10) |
| de rups gaat naar binnen, en gaat naar binnen | **nieuw** | `hup_bus` `rups_staart#0-3` (steeds korter) op anker `raam`, onder het raampje; `rups_kop` voor Krul langs, bij zijn opening |
| de zee | **nieuw** | `hup_weg` `regenplas1`; Eend past er precies in |
| Mier met de muts als zwembroek | **nieuw** | dier `mier@zwem` |
| handdoek, parasol, mand | er al + **nieuw** | `slakkenhuis` `mat#0`, `mand#0`; `hup_spul2` `parasol#0 #1` (`stokmaan` is dezelfde met de maan voor) |
| de bus in de nacht, met de muts over zijn ogen | **nieuw** | dier `krul@busmuts` (`slaapt`, `gluurt`); het pootje dat eraan trekt: `hup_bus` `pootje#0 #1`, op anker `raam` |

## Verhaal 3
| wat | | waar |
|---|---|---|
| het erf, de zon in vier standen, paal, staldeur met neus, drinkbak, stro | er al | `erf` |
| het randje licht achter de heuvel, als de zon er nog niet is | **nieuw** | `hup_spul3` `zon_randje#0` (een streepje), `#1 #2` als Haan het probeert; (209, 137), onder `einder`, net als `zon` |
| Haan (borst, kraai, open) en Geit | er al | `haan`, `geit` |
| Schaap | er al, nu ook in de kast | dier `schaap`, van Leesspel (met twee breipennen in haar wol) |
| wat Eend roept, in een wolkje: een ei, ontbijt, nacht | **nieuw** | `hup_spul3` `denk_ei`, `denk_brood`, `denk_maan` |
| Krul met de muts van Mier, heel het verhaal | **nieuw** | dier `krul@muts` |
| de vier brokken, elk in de trant van wie hem vond, met een mond; ze passen in elkaar | **nieuw** | `hup_spul3` `brok_ku_koe`, `brok_ke`, `brok_le`, `brok_ku_geit` (met een hap eruit): `#0` stil, `#1` zingt. Half geoefend `..._roze`, en rood als de kam van Haan `..._rood`. Op de neus van Koe (staldeur open): (64, 236) |
| Haan, rood van inspanning | **nieuw** | dier `haan@rood` (`borst`, `open`, `kraai`) |
| de kom die met het kind meegaat, leeg en diep | **nieuw** | `kom_groot` (126 breed), en `kom_groot_voor`: leg de brokken ertussen; onder in beeld |
| de mok | **nieuw** | `mok` |
| de veer, de knijper, de sok uit de wol | **nieuw** | `veer#0 #1`, `knijper#0` dicht `#1` hapt, `sok#0 #1` |
| Geit met het halve brok in haar bek | er al + nieuw | `geit/kauwt` A B, met `brok_ku_geit#0` op haar anker `bek`, achter haar |
| Geit slikt in haar slaap, en er zakt iets langs haar hals met de vorm van een knijper | **nieuw** | `hup_spul3` `slik#0 #1 #2`, op `geit/slaaptA`, op haar voetpunt |
| de sterren in de drinkbak | **nieuw** | `ster_bak#0 #1` aan, `#2` uit, `#3` tsss; het water loopt van (26, 302) tot (76, 314) |
| Koe met vier poten op de paal: kraait, gaapt, slaapt staand, en haar staart is een klok | **nieuw** | dier `koe@paal`; anker `kop`: daar staat Haan |
| de paal die krom staat | **nieuw** | `paal_krom#0-3`, in plaats van `paal`, op (141, 253). De top, waar Koe staat: (141, 193), (144, 195), (148, 199), (153, 204) |
| de zon die knippert, en zijn tong uitsteekt als hij ondersteboven hangt | **nieuw** | `zon_knipper`, `zon_knipper_scheef`, `zon_knipper_om`, `zon_tong`; precies op `zon` |
| de schaduwen die zelf iets doen: die van Haan kraait nog eens, die van Krul komt te laat aangekropen, die van Koe ligt over het halve erf | **nieuw** | `hup_schaduw` `krul#rust #loopA #loopB`, `haan#kraaitA #kraaitB`, `eend#juichA`, `koe#rust`, en `schaap`, `geit`, `haas`; (0, 0) = het voetpunt van het dier, leg hem eronder |
| de muts die wegwaait | **nieuw** | `muts_waait#0-3` |
| de o die voorbij rolt | **nieuw** | `o#0-3`, met een gat erin |
| het weggetje van boven, met een heel kleine Krul, de o voor hem uit, en het dorp waar het neerdwarrelt | **nieuw** | plek `wegboven`: `krultje` (2), `otje` (4), `dwarrel` (4). Het is een stuk van de rivierkaart van het startblad |
| het gat in het hek, in de vorm van een hap, en Geit neemt er nog een | **nieuw** | `hek_hap#0 #1`, en in de nacht `hek_hap_nacht#0 #1`; (0, 0) van `erf`, boven `vast_0` (het is een lap gras over het hek) |
