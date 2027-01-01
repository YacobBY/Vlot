# Pluis: de beestjes van het lege bord

Legt een kind in Los letters neer die geen woord zijn, dan komt er een pluizig beestje dat zo heet: een *miep*, een *zoot*. Er zijn duizenden verzonnen woorden, dus een beestje is geen tekening maar een **recept**: uit
de letters volgt hoe hij eruitziet, en bij hetzelfde woord is dat altijd hetzelfde.

Alles staat in een bestand, `pluis.gd` (`class_name Pluis`). Het hangt nergens van af: zet het in een spel en het werkt. Foto's: `productie/foto/pluis.png` (zestig woorden), `pluis-namen.png`, `pluis-familie.png` (woorden
die op elkaar lijken), `pluis-houdingen.png`, `pluis-plas.png` (naast Punt en Vos), en `pluis-beweegt.gif`.

## Een pluisje spelt zichzelf

Hoe een vorm, een kleur of een paar oren heet, begint met de letter waar hij bij hoort. De klinker zit midden in het woord voor zijn kleur. Dat hoef je niemand te vertellen: een kind dat drie pluisjes gemaakt heeft kan het
zelf ontdekken (*hé, met oo is hij altijd rood*).

*zoot*: **z**ak, r**oo**d, **t**akjes. *miep*: **m**uffin, b**ie**t, **p**luimstaart. *boek* zou een **b**ol zijn, gr**oe**n, met **k**onijnenoren.

**De eerste letter is zijn lijf.**

| a | b | c | d | e | f | g | h | i | j | k | l | m |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| appel | bol | citroen | doos | ei | framboos | graspol | hooiberg | iglo | jurk | kussen | lat | muffin |

| n | o | p | q | r | s | t | u | v | w | x | y | z |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| nest | oliebol | peer | kwal | rups | sliert | ton | ufo | vaas | wolk | x-benen | yeti | zak |

Bij het lijf hoort ook zijn haar: dons, krullen, lang haar, sprieten, fluweel. En soms een eigen trekje: de oliebol heeft krenten en poedersuiker, de ufo lampjes, de jurk twee stroken, de kwal sliertjes, de rups zes pootjes.

**De klinker is zijn kleur, zijn ogen en zijn mond.** De mond staat in de stand van die klank: bij *aa* open, bij *oo* rond, bij *ie* breed. Een korte klinker geeft een neusje erbij.

| kort | kleur | ogen | lang | kleur | ogen |
|---|---|---|---|---|---|
| a | z**a**lm | groot | aa | p**aa**rs | groot |
| e | m**e**lk | dromerig | ee | g**ee**l | dromerig |
| i | m**i**nt | kraaltjes, met een stip erboven | ie | b**ie**t | kraaltjes, met een stip erboven |
| o | v**o**s (oranje) | rond, met een ring | oo | r**oo**d | rond, met een ring |
| u | p**u**rper | kijkt omhoog, als een jong hondje | uu | az**uu**r | kijkt omhoog |

| twee tekens | kleur | en verder |
|---|---|---|
| oe | gr**oe**n | een lichte vlek om een oog |
| ui | br**ui**n | wimpers, en stipjes op zijn rug als een hertenkalfje |
| au | bl**au**w | een pleister op zijn kop (au!) |
| ou | g**ou**d | hij glinstert |
| ij | gr**ij**s | een stip boven elk oog, want de i en de j hebben er allebei een |
| ei | **ei**erschaal | spikkels |
| eu | kl**eu**rig | elk plukje een andere kleur |
| geen | stil: bleek lila | geen mond, want zo'n woord kun je niet zeggen (*zzz*, *pst*) |

- In *mi-la* klinkt de i als ie. Dat telt: een open lettergreep geeft de lange klinker (`klanken()`). Een trema of accent begint een nieuwe lettergreep: *Zoë* en *Chloé* zijn rood, en niet groen.
- Heeft een woord meer klinkers, dan geeft de **laatste** de kleur van zijn buik, de binnenkant van zijn oren, zijn kuif of zijn staartpunt. Mila is biet met paars.

**De laatste letter draagt hij op zijn kop, of aan zijn staart.**

| | | | |
|---|---|---|---|
| a alpacakuif | h hertenoren, en stipjes | o octopuspootjes | v vleugeltjes |
| b berenoren | i i-stip: een sprietje met een bolletje erboven | p pluimstaart | w wasbeerstaart |
| c cactusbloem | j jakhalsoren | q kwaststaart | x axolotlveertjes |
| d dinokam (zacht) | k konijnenoren | r ramshoorns | y yakhoorns |
| e eekhoornoren | l langoren | s sprieten | z zebramanen |
| f flaporen | m muizenoren | t takjes, met blaadjes | **ng** slangenstaart |
| g geitenhoorntjes | n neushoorntje | u uilenpluimen | **ch** zachte kraag |

**Hoe langer het woord, hoe groter hij is**, tot zeven letters. **Een medeklinker die over is** (de *r* van *bram*, de *l* van *mila*) geeft een tekening in zijn vacht: strepen
(r v z), lichte punten (l j w), stippen (s c f h), sokjes (m n), een licht gezicht (t d), een donkere rug (p b) of een vlek (k g x q). Hoe zijn plukjes precies vallen hangt van het hele woord af: *stoof* en *spoof* zijn een
tweeling, maar niet precies gelijk.

Daarom lijken beestjes op elkaar als hun woorden op elkaar lijken: *miep* en *niep* verschillen alleen in hun lijf, *duut* en *duuk* alleen in wat ze op hun kop hebben.

## In een spel

```gdscript
var v := Pluis.vel("zoot")                    # 256 x 256, alle houdingen: {"img", "platen", "anker", "recept"}
var tex := ImageTexture.create_from_image(v["img"])
var q: Dictionary = v["platen"]["staan#0"]    # {x, y, b, h, dx, dy}: net als in de .json van een dier. dx en dy zijn vanaf zijn voetpunt
Pluis.beeld("zoot", "lopen", 2, 3)            # een los beeldje van 64 x 64 (voetpunt Pluis.VOET), hier naar linksonder
Pluis.recept("zoot")["lijf"]                  # "zak": om iets over hem te zeggen ("zo rond als een zak")
```

`kijkt` is als bij de andere dieren: 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder. Bij 1 en 2 zie je zijn rug, met een klein pluizig staartje als hij van zijn laatste letter geen staart kreeg. Draai een plaatje nooit zelf om: het licht komt altijd van rechts.

| houding | beeldjes | hoe lang elk | |
|---|---|---|---|
| `staan` | 2 | 500 ms | hij ademt |
| `knipper` | 1 | 150 ms, af en toe | extra |
| `lopen` | 4 | 130 ms, 2 beeldpunten per beeldje | |
| `blij` | 2 | 150 en 250 ms | hij zakt door zijn poten en springt; de sprong zit in het plaatje |
| `aaien` | 1 | om en om met `staan#1`, 400 ms | extra: zijn ogen dicht van plezier, en hij leunt tegen je hand |
| `slapen` | 2 | 900 ms | |
| `verlegen` | 2 | 700 ms | hij wordt rood: eerst pootjes voor zijn mond, dan voor zijn ogen |
| `weg` | 2 | 110 ms, 6 beeldpunten per beeldje | extra: rood wegrennen. Zo gaat het bij een scheldwoord: `verlegen#0`, `verlegen#1`, en dan `weg` tot hij uit beeld is. Stof achter zijn voeten doet het spel zelf (`deeltjes`, `stof`) |

In een browser hapert het beeld even als je een heel vel tegelijk tekent. Zo hapert het niet:

```gdscript
var rec := Pluis.recept(woord)
for h in Pluis.alle():                        # "staan#0", "staan#1", "knipper#0" ...
	beeldjes[h] = ImageTexture.create_from_image(Pluis.maak(rec, h))
	await get_tree().process_frame             # een beeldje per beeld; staan is er meteen
```

- `anker` zegt waar zijn **kruin** is (daar aai je hem) en zijn **bek** (daar komt zijn woord uit).
- Een schaduw zit er niet bij, net als bij de andere dieren.
- **Ergens op de achtergrond gluren** (het geheim van de eigen naam): neem van `staan` alleen het bovenste stuk, tot aan `bek`, en zet dat achter een struik, een raam of de rand van een doos.
- **Snelheid** (gemeten op 1 januari 2027, met de kleine Godot van Los): een beeldje kost op deze pc 5 ms, in een browser 13 ms, en in een browser die vier keer zo traag is (een gewone telefoon) 40 ms. Een heel vel in een keer is
  daar driekwart tel: dat hapert, dus doe het een voor een zoals hierboven. Bewaar een vel dat je hebt.
- **In de browser is hij precies hetzelfde:** 192 beeldjes vergeleken, geen pixel verschil. Bewaar van een pluisje dus alleen zijn woord.
- **Hij blijft bij een kind wonen.** Is het spel eenmaal uit, verander dan niets meer aan hoe een letter eruitziet: dan komt er de volgende dag een ander beestje uit hetzelfde woord. Iets erbij mag wel.
- Elk woord mag: hoofdletters, accenten, een letter uit een ander schrift, alleen medeklinkers, of niets.

## Hoe hij getekend wordt

Gladde bollen vloeien in elkaar over, en daarop liggen plukjes haar. Per pixel telt wat het dichtst bij de kijker is. Kijkhoek, licht, tinten en rand zijn die van `gereedschap/kunst/kern/dier_rond.gd`; daarom horen ze bij de
rest. Wil je iets veranderen:

| wat | waar |
|---|---|
| een vorm | `VORMEN` (bollen in beeldpunten), en `_lijf_<naam>()` voor wat alleen dat lijf heeft |
| het haar | `VACHTEN` |
| een kleur | `VERF`: vacht, licht, pootjes. Neem een tint uit `kunst/kern/palet.gd` |
| oren, hoorns, staart | `_kop_<naam>()` |
| ogen en mond | `KIJKERS`, `SMAL` (smalle koppen), `TOE`, `MONDEN` |
| een houding | `DOE`: alleen wat anders is dan in `STIL` |
| een tekening in de vacht | `_patroon()` |
| iets loopt uit beeld | `KRAP`: dat ene lijf, die ene kop, of die twee samen een tikje kleiner |

Waar op te letten:
- **Geen varken.** Roze met een krulstaart of met roze flaporen wordt er vanzelf een. Daarom golft de slangenstaart, zijn oren van een roze beest van binnen licht, en is een biet dieper van kleur.
- **Geen hartje.** Drie haren naast elkaar op een kruin lijken er sprekend op; `_kuifje()` waait daarom naar een kant.
- **Geen drolletje.** Bruin en taps toelopend: vandaar de lichte tint, de stipjes, en de stroken van de jurk.
- **Nooit iets voor zijn ogen.** Hangoren, ramshoorns en de kraag worden gemeten vanaf de ogen (`_oogplek()`).

## Gereedschap

Vanuit de map van het project:

```bash
godot --headless --path gereedschap/pluis --script res://proef.gd -- $PWD/tmp/a.png staan#0,blij#1/3 6 miep zoot      # beeldjes naast elkaar: houding#nr/kijkt, zoveel per rij, woorden
godot --headless --path gereedschap/pluis --script res://vel.gd -- $PWD/tmp 0 miep                                    # het hele vel, zoals een spel het maakt
godot --headless --path gereedschap/pluis --script res://recept_lijst.gd -- miep zoot                                 # wat er in een woord zit, en welke letters nog missen
gereedschap/pluis/keur.sh                                                                                             # alles nakijken, een halve minuut: uit beeld? ogen bedekt? mond heel? klopt het recept?
python3 gereedschap/pluis/vellen.py                                                                                   # alle foto's in productie/foto/ (nodig: Pillow)
```

Bij `proef.gd` kun je iets uitproberen dat nog geen woord heeft: `miep@lijf=ton+kop=yakhoorns`. Draai na elke verandering `keur.sh` (dat gebruikt `keur.gd` voor de beeldjes en `toets.gd` voor het recept), en kijk daarna zelf.
