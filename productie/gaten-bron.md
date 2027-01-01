# Gaten van Bron (1 januari 2027)
Wat in `verhalen/uitgeschreven/bron-1.md` tot en met `bron-3.md` en in de spelletjes te zien moet zijn. **er al** = staat in `kast/`; **nieuw** = nu getekend (vel en naam erbij); **mist** = nog niet.
Nieuwe vellen in `kast/beeld/`: `bron_mussen`, `bron_luifel`, `bron_raampje`, `bron_ruiten`, `bron_spul` (verhaal 1), `bron_broers`, `bron_tekening` en `bron_brug` (verhaal 2, en het slot van 1), `bron_straat` (de straat na een kop, en verhaal 3), `bron_fles` (het slot), `bron_kleur` (erbij geweest), `bron_mussen2` (het gerucht), `bron_papier` (briefhoofden, stempels, sporen). De bron staat in `gereedschap/kunst/onderdelen/bron_*.gd` en `onderdelen/bron/`. Nieuwe dieren: `otter@petaf`, `otter@zwemt`, `zeehond@water`, `zeehond@mand`, `reiger@lintje`, `schildpad@jas`, `papegaai@wind`. Nieuwe plek: `stadhuis`. Punten zijn in kunstpixels van de plek; (0, 0) van een plaat valt op dat punt. Dingen op de grond hebben (0, 0) in het midden onderaan, zoals `r.spul()` ze neerzet.

## Verhaal 1, hoofdstukje 1: de foto
| wat | stand |
|---|---|
| redactie met lamp, prikbord, stapel, pers, raam, schaar, camera | er al: `plekken/redactie` |
| Enzo hangend, met een groot oor | er al: `vleermuis` (`luistert`) |
| Meeuw met camera, glijdt over het bureau, laat de foto zien | er al: `meeuw@foto` (`glijdt`, `toont`) |
| krantenjongen die roept | er al: `krantenmuis` (`roept`, `geeft`) |
| de foto van de bult | er al: `krantfoto` (`bult`, `boomstam`, `hele_foto`; kleinspul2) |
| drie enveloppen op het bureau: hotel, stadhuis, een stuk viskist | **nieuw**: `bron_spul` `envelop_hotel#dicht/#open`, `envelop_stadhuis#dicht/#open`, `envelop_krat#dicht`; op het bureau van `redactie` rond (150, 210), (176, 208), (120, 210) |
| gracht: hekken, bootjes, kraam, vlaggen, kranten, bult, boomstam | er al: `plekken/gracht` |
| hoed achter het bruggetje (tik: hij zakt; hij schudt nee) | **nieuw**: `bron_spul` `hoed_brug#0` tot `#3` (hij zakt) en `#links`, `#rechts` (hij schudt nee), op `gracht` pixel (152, 139), vlak boven de achtergrond (`ver`); de spijlen zijn er al uitgesneden |
| roeispaan uit de deur van het hotel, klapstoel, fietsen met wier, haken, broodjes | **nieuw**: `bron_straat` `roeispaan`, `klapstoel`, `fiets` en `fiets#1` (met wier en een plas), `haak`, `broodje`, `krantje`, `handdoek`, `verrekijker`, `bord_leeg` (voor een woord erop), `emmer_munten`, `thermos`, `tak_strik`; zelfde namen als `krant/spul_*`, dus zo te verwisselen |
| verlichte ramen waar iets op de ruit verschijnt (*... krokodil?*) | **nieuw**: `bron_ruiten`, 176 x 132, (0, 0) = het midden, elk `#donker` en `#aan`: `hotel`, `pakhuis`, `dak`, `wulp` (weduwe Wulp), `stuurhut` (Otter), `stadhuis` (Reiger), `kamer7` (met de tekening), `enzo`. De tekst past in `glas`. Ook voor de ruiten van hoofdstukje 4 en het stiftgedicht |
| publiek langs het hek | er al: de dieren uit de kast, van achteren |

## Overal: het stadhuis
| wat | stand |
|---|---|
| stadhuis: rijen, Reiger op een been, bloemen, broden op de stoep, een zaal vol | **nieuw**: plek `plekken/stadhuis` (GOED, ook avond). `bord#0` tot `#4` (zoveel verklaringen), `deur#dicht/#kier/#open`, `zaal#dicht/#licht/#vol`, `koord#dicht/#los`; beginnen als niets: `hoed` (`#op #half #laag #links #rechts`), `broden#zes`, `bloemen#berg`. Staplekken `reiger` (voor de deur), `rij1` tot `rij3`, `bord`, `maatje` (Enzo onder het balkon) |

## Verhaal 1, hoofdstukje 2: vol
| wat | stand |
|---|---|
| hotelhal met koffers, sleutels, bel, lift, bord, balie | er al: `plekken/hotelhal`. **nieuw** erbij, in `bron_spul`: `koffer_open#sokken`, `#wekker`, `#meer_sokken` (het gerucht) en `#verrekijkers` (de bovenste koffer) |
| kroonluchter waar Enzo aan hangt | **nieuw**: `bron_spul` `kroonluchter#0` tot `#3` (glinstert), op `hotelhal` pixel (126, 40); (0, 0) is het haakje onderaan, Enzo (`vleermuis/rust`) hangt er met zijn voetpunt op (127, 103). De ketting loopt door tot in de bovenste rijen |
| gastenboek, havenboek aan een touwtje, foldertje, hand met schort die het naar binnen steekt | **nieuw**: `bron_spul` `boek_gasten#dicht/#open`, `boek_haven#dicht/#open` (met touwtje), `folder#0` tot `#3` (dwarrelt) en `folder` (ligt), `hand#folder` en `hand#leeg` (van links; (0, 0) = de rand van de deur). In `hotelhal` op de balie rond (222, 206) en (250, 206) |
| zes mussen op de luifel, van dichtbij en klein | **nieuw**: `bron_mussen` `mus1/<houding>` tot `mus6/<houding>` (22 houdingen, recht van voren; wie wie is staat in `onderdelen/bron/mus.gd`) en klein `mus1_klein/rust` ... op `gracht`, voetpunten in `plek.gracht`: (55, 156) (63, 152) (71, 148) (79, 144) (87, 140) (95, 136). Nummer 3, met het krantenhoedje, is het kind |
| luifelrand van dichtbij | **nieuw**: `bron_luifel` `achter`, 270 x 480 (de bovenste 120 rijen zijn voor hoge telefoons); voetpunten van de mussen in `plek.mussen` |
| Zeehond in het water, en zijn pet aan de bel | **nieuw**: dier `zeehond@water` (met portret zonder petje; voetpunt op het water), en `bron_spul` `pet_bel` op `hotelhal` (209, 203): zijn petje over de bel |
| rode draad op een klos | **nieuw**: `bron_spul` `klos#0` tot `#3` |

## Verhaal 1, hoofdstukje 3: de overkant
| wat | stand |
|---|---|
| pontkade met pont, luik, bank, lichtjes, paal | er al: `plekken/pontkade` |
| drie touwen waar er anders een zit | **nieuw**: `bron_spul` `touwen#1` (zoals altijd), `#2`, `#3`, op `pontkade` pixel (0, 0), voor de pont en achter de bank (laag van rij 240) |
| Otter met zijn pet in zijn handen; zet hem op en weer af | **nieuw**: dier `otter@petaf` (met portret), ook zittend: `zit`, `zit_kijk`, `zit_sip`, `zit_praatA/B`, `zit_knipper`, `buigtA/B` (hij buigt zich over de brief), `zetop` (tussen op en af), `groet`. Pet op = `otter@pont` in dezelfde houding |
| manden brood onder een doek (drie hoogtes), doek opgetild | **nieuw**: `bron_spul` `mand#dicht/#open`, `mand_hoog#dicht/#open`, `broodberg` (hoofdstukje 5: de stapel is hoger) |
| advertentie op de paal van Meeuw, recht en scheef | **nieuw**: `bron_spul` `advertentie#recht` en `#scheef`, op `pontkade` tegen de paal, midden (236, 312) |
| mandje van Enzo | **nieuw**: `bron_spul` `mandje`; (0, 0) = het hengsel. Als Enzo vliegt hangt het op (-4, -20) vanaf zijn voetpunt (kijkt hij de andere kant op: (4, -20)), achter hem langs |
| bakje groene friet dat uit het luik schuift, groene vlag | **nieuw**: `bron_spul` `friet#groen`, `friet#geel`, en een los `frietje#0` tot `#3` dat valt; `vlag_groen#0` tot `#3` (voet van de stok op (0, 0); op `pontkade` bij de hoek van het dak, (108, 158)) |

## Verhaal 1, hoofdstukje 4: de hele foto
| wat | stand |
|---|---|
| gracht 's avonds, woonboot, emmer | er al |
| het ronde raampje van dichtbij: Meeuw steekt zijn kop eruit, twee schaduwen, een kaars | **nieuw**: `bron_raampje`: `raampje/donker`, `licht`, `kaars_uit`, `loopt0` tot `loopt3` (Meeuw ijsbeert, Enzo hangt), `meeuw`, `meeuw_praat`, `meeuw_dicht`, `meeuw_sip` (hij steekt zijn kop naar buiten); 129 x 129, (0, 0) = het midden |
| opgerolde foto; de hele foto met raam, bruggetje met hoed, eend, stam | de hele foto: er al (`krantfoto` `hele_foto`, `hoed`, `verrekijker`, `eend` als uitsnede; kleinspul2). Opgerold: **nieuw**, `bron_spul` `fotorol#dicht` en `#half` |

## Verhaal 1, hoofdstukje 5: de kop
| wat | stand |
|---|---|
| Otter in het water met een touw in zijn bek, bellen, touw langs de kant | **nieuw**: dier `otter@zwemt` (met portret; `touwA/B` met het touw in zijn bek, `duikA/B`), `bron_spul` `bellen#0` tot `#3`, `touweind#0` (komt boven), `#1` (tikt tegen de kade), `#2` (strak) op `gracht` rond (150, 236), en het hele touw tot aan de stam: `touw_gracht#los`, `#strak0/#strak1` op pixel (0, 0) van de plek, laag van rij 120 |
| tweede foto van Meeuw: de stam, en iets lichts eronder | er al: `krantfoto` `onder_de_stam` (kleinspul2) |
| de foto's bij het schrappen: hoed scheef met een arm, drijvend, op straat, op de stam | **nieuw**, als losse delen: `bron_spul` `hoed`, `hoed#links/#rechts`, `hoed_scheef#0/#1`, `hoed_drijft#0` tot `#3`, `hoed_straat`, `hoed_groot`, `hoed_ver#0` tot `#2` (bij de vuurtoren), `arm#0/#1` (een mouw met een witte handschoen die zwaait) |
| Reiger valt van zijn ene been, en je ziet de sok | er al: `reiger@sok` (`betraptA/B`, `schrikA/B`) |
| de stam op de kade, met een krabbetje in een knoest | **nieuw**: `bron_spul` `stam_kade#0`, `#1` (oogjes in de knoest), `#2` (het krabbetje kijkt eruit); op `pontkade` rond (150, 318) |
| dikke zwarte stift | **nieuw**: `bron_spul` `stift#0` tot `#3` (rolt), `stift_open` |
| de oude brug uit het raam, met twee schildpadden | **nieuw**: `bron_brug`, 270 x 360: `achter_nacht`/`achter_dag`, en los onder `nacht/` en `dag/`: `lantaarn#uit/#aan/#zwak`, `links#...` en `rechts#...` (het ene raam: `donker licht gordijn krant open`), `huib/...` en `siem/...` (`water weg naar loopA loopB leest omhoog`; voetpunten in `plek`), `boot#0/#1` (met de strik), `map`, `lijst` (het raam van de redactie eromheen) |

## Verhaal 2: twaalf uur op de brug
| wat | stand |
|---|---|
| twee pakjes (rood touw, blauw touw), twee belkoorden | **nieuw**: `bron_broers` `pakje_rood`, `pakje_blauw`; `koord_rood#0` tot `#3`, `koord_blauw#0` tot `#3` (recht, links, rechts, getrokken; (0, 0) = het plafond) |
| stijve wollen jas aan de lamp, die draait en zand laat vallen; papier in de zak | **nieuw**: Huib met de jas als een plank over zijn armen is dier `schildpad@jas`. Aan de lamp: `bron_broers` `jas_lamp`, `#draait`, `#wijst` (een mouw naar het raam), `#papier1`, `#papier2` (uit de linkerzak); het haakje op `redactie` (182, 158). `zand#0` tot `#2`, en `jas_schaduw#0/#1` op de muur (een derde schildpad, hij knikt) |
| schrift van moeder, trommeltje dicht en open, tramkaartje, zeven knopen | **nieuw**: `bron_broers` `schrift`, `trommel#dicht/#open` (zelfde blik als `schildpad@trommel`, die er al is), `tramkaart#voor/#achter`, `knoop#0` tot `#6` (nummer 6 is van de wollen jas) |
| kist met havenboeken, lantaarn op de kade | **nieuw**: `bron_spul` `kist_boeken`, en `bron_straat` `lantaarn_kade#uit/#aan` (op `pontkade`, voet rond (110, 268)) |
| kartonnen poppetjes rood en blauw, speld met een vlaggetje, map met elastiek | **nieuw**: `bron_broers` `poppetje_rood`, `poppetje_blauw`, `speld#0/#1`, `map#dicht/#open` |
| de tekening bij het stuk: de brug in de regennacht en in de heldere nacht, een weekstrook | **nieuw**: `bron_tekening` (pen en waterverf, 130 x 168, dus twee passen naast elkaar): `leeg`, `regen`, `helder`, dan `tram#0` tot `#2`, `huib` of `siem` (ook `huib_droog`, `siem_nat`), en `regen_valt#0` tot `#2`. `week` (262 x 30) met `week_gloed`; waar elk vak ligt staat in `week` in de json |
| roeiboot met een strik | **nieuw**: `bron_brug` `boot#0/#1` |
| de broers, de oude brug in regen en helder | er al: `schildpad@rood`, `schildpad@blauw`, `plekken/regenbrug` |

## Verhaal 3: de tweede krant
| wat | stand |
|---|---|
| krant op de mat, groen veertje, drie stempels met kussen, luik in het plafond | **nieuw**: `bron_straat` `krant_mat#dicht/#los`, `veertje#0` tot `#3` en `veertje` (ligt), `stempel_wie`, `stempel_laat`, `stempel_waar` (elk ook `#neer`), `stempelkussen#dicht/#open`, en `luik_plafond#dicht/#kier/#open` op `redactie` pixel (0, 0), boven het raam; Enzo hangt aan het open luik op (236, 50) |
| Zeehond met een mand brood, Reiger met een lintje | **nieuw**: dieren `zeehond@mand` (`bol5` tot `bol0`: zoveel bollen nog) en `reiger@lintje`, allebei met portret; los in `bron_straat`: `bollen#5` tot `#0`, `lintje#0` tot `#3` (draait om) |
| zolder, papegaai op zijn stok | er al: `plekken/drukzolder`, `papegaai@stok`. **nieuw** erbij: dier `papegaai@wind` (al zijn veren de verkeerde kant op; `waaitA/B`), en in `bron_straat`: `handpers#0` (rust), `#1` (hefboom omlaag), `#2` (er ligt een vel) op (118, 242); `lijst_balk#0/#1` (waait op) op (206, 78); `prikbordresten` op (160, 266); `blad_waait#0` tot `#3` |
| fles met een briefje | klein op de kade: er al (`pontkade` `fles`). Van dichtbij: **nieuw**, `bron_fles`: `fles_achter`, dan `rolletje` of `rol_terug` (op `papier`), dan `kurk` (op `hals`), dan `fles_voor`; `briefje` (leeg, voor HOI), `strookje` (voor de zin terug), en `reiger_ver#0` tot `#5` (hij wordt klein) |

## De spelletjes
| wat | stand |
|---|---|
| het gerucht: zes snavels op een lijn | **nieuw**: elf mussen, elk een karakter uit `roddel.gd`: `bron_mussen` mus1 (uil: weet een andere plek), mus2 (meeuw: groter), **mus3 = jij**, mus4 (eend: verstaat het verkeerd), mus5 (gans: eten), mus6 (papegaai: dubbel), en `bron_mussen2` mus7 (haan: over hem), mus8 (raaf: geheim), mus9 (ekster: glimt), mus10 (kip: gevaarlijk), mus11 (reiger: deftig). Ze passen op 41,6 pixels uit elkaar; achtergrond `bron_luifel` |
| erbij geweest: steeds iets anders, en in een andere kleur | **nieuw**: `bron_kleur` (`koffer_<kleur>` en `paraplu_<kleur>` heten zoals `film.gd` ze vraagt), acht dingen in rood, geel, groen, blauw en paars: `koffer_`, `bal_`, `emmer_`, `paraplu_`, `ballon_`, `vlaggetje_`, `hoedje_`, en `zeil_<kleur>#0/#1` ver op zee. Waar het nulpunt ligt staat in `onderdelen/bron/kleur.gd` |
| schrappen en de uitsnede | de bouwer heeft eigen beeld; `hoed*` en `arm#0/#1` uit `bron_spul` passen erbij |

## Op het papier (alle verhalen)
| wat | stand |
|---|---|
| een gouden luifel boven de brieven van het hotel, het stempel van het stadhuis, het etiket van de viskist, behang, een scheepswerf | **nieuw**: `bron_papier`: `kop_luifel`, `stempel_stadhuis`, `kop_vis`, `kop_friet`, `kop_werf`, `behang` (tegel van 32 x 32, sluit aan), `krabbel_zeehond`, `krabbel_reiger`, `krabbel_meeuw` |
| het verbleekte stempel op het tramkaartje, en tegen het licht | **nieuw**: `bron_papier` `stempel_tram`, `stempel_tram_licht` |
| het spoor van Aanhaal: drie groene streepjes van een poot | **nieuw**: `bron_papier` `inktpoot` (van dichtbij) en `inktpoot_klein` (op de bovenste krant) |
| de ladder onder de lantaarn, met inkt op de onderste sport | **nieuw**: `bron_papier` `ladder#0/#1` (verschoven), op `pontkade` (118, 278) naast `lantaarn_kade` |
| drie bakjes met een raampje: waar, niet waar, waar geworden | **nieuw**: `bron_papier` `bakje_groen`, `bakje_rood`, `bakje_geel` (het raampje is open, 62 x 34; het bordje is leeg) |
| een krant die terugkomt met een natte poot erop, een koffiekring | **nieuw**: `bron_papier` `natte_poot`, `koffiekring` |
| het vergeelde knipsel van vijftig jaar geleden (*Roeiboot op drift*), ook voor het gedicht; een eind touw met twee knopen | **nieuw**: `bron_papier` `knipsel_oud` (waar de kop en de tekst passen staat in de json onder `knipsel_oud`), `touw_knopen` |
| het raam gaat open en beneden ligt de kade (*erbij geweest*) | er al: `plekken/pontkade`, met de lijst van het raam eromheen: `bron_brug` `dag/lijst` |
