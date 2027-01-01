# Gaten van Tenzij: wat er te zien moet zijn, en waar het staat (kleinspul2, 1 januari 2027)
Verhaal 1 is al gebouwd; hier staat alleen wat daar beter kan. Verhaal 2 en 3 zijn nog dicht. Geschreven als `vel: id`. `vel` is een bestand in `kast/beeld/`, `dieren/` zit in `kast/beeld/dieren/`, en een plek is een map in `kast/plekken/`.
Overzichten: `productie/foto/sluisdeur.png` en `tenzij_deur.png` (hoofdstukje 4 en 5 van verhaal 2 in zes beelden), `tenzij_spul.png` (onderaan alles in de plek), `dier-duwt.png`, `tas7.png`, `tas7b.png`, `tas7c.png`, `straat7.png`. Wat elk plaatje doet en waar (0, 0) zit staat boven in `gereedschap/kunst/onderdelen/<vel>.gd`.

**Zo teken je een ding uit de tas:** op de grond met zijn eigen dx en dy op het punt; boven iemands hoofd het plaatje `#boven` met (0, 0) op de bovenkant van zijn hoofd; in een poot het gewone plaatje, met `anker.<ding>.hand` op de poot; in de tas `#tas`. Is er een `#boven2`, wissel dan om en om.

## Verhaal 1 (al gebouwd)
| wat | waar |
|---|---|
| het naambordje dat valt en klettert (1) | `tenzij_spul: naambordje#staat`, `#valt`, `#ligt` |
| het koperen bordje op de zijdeur, groen uitgeslagen (1, 5) | `tenzij_spul: koperbord#klein`; om te lezen `koperbord` |
| de twee tegeltjes (2) | `tenzij_spul: tegeltje#klein`; om te lezen `tegeltje#groot` |
| de regel in een lijst, het rek met kaartjes (3) | `tenzij_spul: regellijst`, `kaartrek#5`, en `kaartrek#4` als er een af is |
| het koperen plaatje voor je plank (4) | `tenzij_spul: plaatje#klein`; om te lezen `plaatje` |
| formulieren, paperclip, doos, neus, laars | `tas7c: formulieren`, `tas7c: paperclip`, `tas7b: doos`, `tas7c: neus`, `tas7b: laars` |

## Verhaal 2
| wat | waar |
|---|---|
| **1** de stenen plaat, met artikel 9 | `tenzij_spul: steenplaat#mos`; de tekst in `anker.steenplaat.tekst` |
| **2** de kaart van de kade met vier punaises in een boog | `tenzij_spul: kaart`, en `punaise#rood`, `#geel`, `#blauw`, `#groen` op `anker.kaart.punaise`. Het midden van de kring is `anker.kaart.deur`, en hoe groot hij is `anker.kaart.straal` |
| **2** de opgerolde kaart, het doosje punaises | `tas7c: kaartrol`, `tas7c: punaises` |
| **2, 4** de emmer over je ogen: een rond gaatje | `tenzij_spul: roestgat`; vul de rest van het scherm met `kleur.roestgat` |
| **2, 3** emmers op koppen en schilden | `tas7: emmer#boven`, voor Puntkomma `tas7c: emmertje#boven`. Raaf heeft `dieren/raaf@emmer` |
| **2** de putjes van dichtbij: het zijn tanden | `tenzij_spul: putjes` |
| **2, 3** de zuidwester | `tas7c: zuidwester` |
| **3** mos van de plaat krabben, daaronder artikel 10 | `tenzij_spul: steenplaat#half`, dan `steenplaat#schoon`; de tekst in `anker.steenplaat.tekst2` |
| **4, 5** de sluisdeur van dichtbij (in `sluiskade` staat hij achter het water, dus daar kun je er niet met je rug tegenaan) | een eigen plek: `kast/plekken/sluisdeur`, met nacht en `boven`. Dingen: `scheur`, `straal` (`#klein0` en `#klein1` lopen vanzelf; `#0` `#1` `#2` als ze loslaten), `oudbord` (letters in `schrijfvak`; `oudbord#weg` als Bever het losbijt), `plank` (van Raaf), `lap#1` tot en met `lap#6` (Bever timmert), `kijkgat`, `lantaarn`, `emmer`. Dezelfde tekeningen staan los in het vel `tenzij_deur` |
| **5** iedereen duwt, met zijn rug tegen de deur | `dieren/wezel@duwt`, `dieren/otter@duwt`, `dieren/raaf@duwt`, `dieren/reiger@duwt`, `dieren/schildpad@duwt`, `dieren/bever@duwt` (rust, praat en `duwt`), op de staplekken `duw1` tot en met `duw6` van de plek `sluisdeur` |
| **4** het oude bordje met twee tanden, de bundel | `tas7c: bordje_oud`, `tas7c: bundel` |
| **5** Puntkomma met zijn jasje open | `dieren/wezel@open` (rust, praat, wijs, blij, sip; `dicht` als hij het dichtslaat), met eigen portret |
| **5** de voering van dichtbij | `tenzij_spul: voering#leeg`; hang `strook#kort`, `#middel` of `#lang` op `anker.voering.strook`. Op `voering#vol` hangen er al twaalf |
| **5** het lege bordje, de hamer, de planken van Bever | `tas7c: bordje`, `tas7b: hamer`, `tenzij_spul: planken#3`, `#2`, `#1` |
| **5** van ver, in `sluiskade`: Raaf zet een plank voor de scheur, en erachter gorgelt het | `tenzij_spul: plank_scheur#0`, dan `#lekt0` en `#lekt1`; waar op de deur: `anker.plank_scheur.op_deur` |
| **5** van ver, in `sluiskade`: Bever timmert de deur dicht | `tenzij_spul: deurplanken#1` tot en met `deurplanken#5`; `anker.deurplanken.op_deur` |
| **5** het briefje *Goed.*, geprikt met een veer van Reiger | `tenzij_spul: briefje_veer#voor`, `#wieg`, `#draai`, `#achter` |
| **5** het aanplakbiljet, ondersteboven | `tenzij_spul: biljet#klein`; om te lezen `biljet#groot` |

## Verhaal 3
De boten, de tribune en de vlag in het water staan al in de plek `startsteiger`, de laan zonder e is `letterpad`, en Uil met zijn naald is `dieren/oudeuil` (houding `naait`).
| wat | waar |
|---|---|
| **1** wat je rijmt: pet, trompet, raket, krijt, geit, tomaat, soldaat | `tas7b: pet`, `tas7: trompet`, `tas7: raket`, `tas7: krijt`, `tas7c: geitenbel`, `tas7: tomaat`, `tas7c: soldaatje` |
| **1, 3** de advocaat, en *Bezwaar!* | `dieren/meeuw@toga` (houding `krijst`), met eigen portret |
| **1** het schilderij, startnummers | `tas7c: schilderij`, `tenzij_spul: startnummer` |
| **2, 3** je vlag, droog en nat | `tas7c: vlag`, `tas7c: vlag_nat` |
| **3** de vlag van Reiger bij de start | `tenzij_spul: startvlag#0`, `#1` |
| **3** zakdoek in een pakje, touw | `tas7c: pakje`, `tas7c: zakdoek`, `tas7: touw` |
| **4** de sok, de trui van Otter, het meetlint van Bever | `tas7c: sok`, `tas7c: trui`, `tas7c: meetlint` |
| **5** regel 1 onder de badkuip | `tas7b: badkuip#boven`, `tas7c: regel_een` |
| **5** driehonderd bordjes die omklappen, tak-tak-tak | `tenzij_spul: klapbord1#voor`, `#half`, `#achter`, `#scheef` (ook `klapbord2` en `klapbord3`); verderop in de rij `klapbord1_midden#voor` en `klapbord1_ver#voor` |
| **5** Raaf legt zijn bril op zijn boekje en springt | `tas7c: brilletje`, `tas7c: boekje`, `dieren/raaf@zonderbril`, met eigen portret |
| **5** Reiger legt zijn petje op de paal | `tas7c: petje` |
| **5** Reiger stapt het water in en staat voor het eerst op twee benen | `dieren/reiger@tweebenen` (houdingen `stapt` en `geniet`) |
| **5** iedereen in het water | knip het dier af op de waterlijn, en leg `tenzij_spul: waterkring#0` en `#1` (of `waterkring_breed#0`, `#1`) op die lijn |

## De straat met veertig borden
Wat je vasthoudt zit in `tas7`, `tas7b` en `tas7c`. Wat op straat staat zit in `straat7`: `straat7: standbeeld#0`, `straat7: ijskar`, `straat7: winkeldeur#dicht`, `straat7: deur_luik#dicht`, `straat7: deur_bel#dicht`, `straat7: liftdeur#dicht`, `straat7: raam#dicht`, `straat7: schommel#0`, `straat7: bord_pijl#rechts`, `straat7: bord_rond`, `straat7: hinkelbaan`, `straat7: hek#dicht`, `straat7: hekstuk`, `straat7: plas#0`. In `anker` staat waar de letters, de streep en de opening zitten.

## Wat nog mist
- De streep op de kade die een kind met krijt trekt (3.4): die tekent het spel zelf, want hij volgt de vinger.
- Jij (de wasbeer van de bouwer) heeft nog geen houding om met je rug te duwen; de zes anderen wel.
- Raaf die de emmer in zijn snavel houdt (2.2): `dieren/raaf@emmer` heeft hem op zijn kop.
