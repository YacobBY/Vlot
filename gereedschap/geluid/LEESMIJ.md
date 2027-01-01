# Het geluid van Vlot

Alles wat klinkt behalve de stemmen: geluidjes, het geluid van een plek, en een titeldeuntje per spel. Alles is uitgerekend: geen opnames, niets van anderen. Het staat klaar in `kast/geluid/`; een spel neemt over wat het gebruikt. Nodig: Python 3 met numpy, scipy en matplotlib, en ffmpeg met libvorbis.

    python3 maak.py                 alles wat er nog niet is, daarna lijst.json en luister.html (elke keer)
    python3 maak.py boink hal       deze opnieuw
    python3 maak.py mist            welke geluiden noemen de plekken, en welke zijn er nog niet
    python3 keur.py [naam …]        meet de bestanden na en tekent ze (tmp/geluid/); laatste regel GELUID GOED of GELUID FOUT
    ./oren.sh [naam …]              twee modellen die geluid herkennen zeggen wat ze horen; een hint, geen oordeel
    verstaat.py [naam …]            zit er per ongeluk een woord in het gefluister? (zie bovenin welke python)
    node proefpagina.cjs            werkt luister.html in een browser

**Luisteren:** dubbelklik op `kast/geluid/luister.html`. Het geluid zit in de pagina zelf.

| bestand | wat |
|---|---|
| `kunstjes.py` | de geluidjes bij de kunstjes, per spel (`k = voor("hup")`) |
| `plekgeluid.py`, `extra.py` | wat plekken noemen en wat er nog niet was |
| `lagen.py` | hoe een plek klinkt: hal, straat, haven, toren, … |
| `titels.py` | de titeldeuntjes in notenschrift; bovenaan staat waar het riviertje verstopt zit |
| `bouwsteen.py` | bouwstenen: papier, water, gefluister, een tik op iets echts |
| `klank.py`, `effecten.py`, `sfeer.py`, `muziek.py` | overgenomen uit Leesspel, niet veranderd |
| `luister.py`, `maak.py`, `keur.py`, `oren.py`, `verstaat.py` | de luisterpagina, het maken, het meten, het meeluisteren, woorden zoeken |

## In een spel zetten
- **Een geluidje:** kopieer `kast/geluid/<naam>.ogg` (of `_1`, `_2` …) naar `spel/geluid/`, en neem de regel uit `geluiden` over in `spel/geluid/lijst.json`: `"schaar": ["zacht", 2]` is soort en hoeveel soorten.
- **Het geluid van een plek:** `kast/geluid/sfeer/<naam>.ogg` naar `spel/geluid/sfeer/`, en de regel uit `sfeer`: `"hal": 17.0` is de ronde in tellen. Het bestand duurt 1,5 tel langer: het spel begint elke ronde opnieuw terwijl de vorige nog uitklinkt (`Band` in `spel/kern/geluid.gd`). Een gewone `loop` geeft in de browser een gat.
- **Het titeldeuntje:** loopt net zo rond. In een spel met de motor van Los: zet `kast/geluid/muziek/titel_<spel>_a.ogg` in `spel/geluid/sfeer/titel.ogg`, zet onder `sfeer` `"titel": <duur>` (de duur staat onder `muziek`), en speel `Geluid.lus("titel", 3.0)`. Op een plek klinkt nooit muziek, alleen op de titel.

## Een nieuwe plek
Noemt een plek een geluid dat er niet is, dan zegt `maak.py` dat. Kent hij de naam half (`deur_kraakt`), dan neemt hij het dichtstbijzijnde. Anders: een recept in `plekgeluid.py` of `lagen.py`, dan `maak.py`, `keur.py <naam>`.

**Zonder woorden is ook echt zonder woorden.** Het gefluister is toevallig, en in twee van de eerste vier hoorde Whisper een zin, een ervan met een scheldwoord. De zaadjes die nu in `ZADEN` staan (`kunstjes.py`) zijn stil. Verander je iets aan het gefluister, draai dan `verstaat.py` opnieuw.

## De regels (keur.py meet ze)
Niets is schel, niets is harder dan een pratend dier, een laag heeft geen ritme en geen toon die blijft hangen (behalve waar iets werkt: de drukkerij, de redactie en de klokkenmaker), en je hoort niet waar hij opnieuw begint.
