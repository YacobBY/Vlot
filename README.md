# Vlot

Zes gratis leesspellen in het Nederlands, een per groep van de basisschool. **Spelen: https://yacobby.github.io/Vlot/** Ze liggen samen aan een rivier: van het weggetje langs de beek (groep 2) tot de stad aan zee (groep 8). *Vlot*, omdat je zo leert lezen, en omdat je op een rivier een vlot nodig hebt.

![Het startblad: de rivier met het huisje van Hup, en verderop het dorp van Los](productie/overzicht/startblad.jpg)

| groep | spel | wat een kind doet | stand (1 januari 2027) |
|---|---|---|---|
| 2 | **[Hup](https://yacobby.github.io/Vlot/hup/)** (`spellen/hup`) | losse klanken tegen elkaar schuiven tot het een woord is: s, oe, p wordt soep. Er staat nergens een letter | drie verhalen (vijftien hoofdstukjes) en vijf spelletjes te spelen, met stemmen; online |
| 3 | **[Los](https://yacobby.github.io/Vlot/los/)** ([eigen map](https://github.com/YacobBY/Los)) | een letter verandert het ding: van boom maak je boot. Lezen, vangen en schrijven | vier verhalen (twintig hoofdstukjes) en vier spelletjes, met stemmen; online |
| 4 en 5 | **[Leesspel](https://yacobby.github.io/Leesspel/spel/)** ([eigen map](https://github.com/YacobBY/Leesspel)) | hardop voorlezen: de zin die je kiest en voorleest, gebeurt | af, zes verhalen, online |
| 6 | **[Klopt](https://yacobby.github.io/Vlot/klopt/)** (`spellen/klopt`) | begrijpen wat er staat: je loopt rond in wat iemand vertelt, en merkt wat er niet klopt | zaak 1, 2 en 3 (vijftien hoofdstukken) en vier spelletjes te spelen, met stemmen; online |
| 7 | **[Tenzij](https://yacobby.github.io/Vlot/tenzij/)** (`spellen/tenzij`) | precies lezen: elke regel doet wat er staat, ook het kleine woordje *tenzij* | drie verhalen (vijftien hoofdstukjes), een vrije straat en vier spelletjes te spelen, met stemmen; online |
| 8 | **[Bron](https://yacobby.github.io/Vlot/bron/)** (`spellen/bron`) | een krant plakken uit echte berichten, en zien wat een kop met een stad doet | drie verhalen (vijftien hoofdstukken) en vier spelletjes te spelen, met stemmen; online |

Elk spel is een probeerversie. Er heeft nog geen kind mee gespeeld. Waar een spel meeluistert, gebeurt dat op het toestel zelf: de stem van een kind gaat nergens heen. Er is geen klok, geen toets en geen reclame, en niemand doet iets fout.

## Zelf proberen
Nodig: [Godot 4.7.2](https://godotengine.org/) als `godot`, Node en bash.

```
gereedschap/oor/haal-modellen.sh                      # een keer: het luistermodel (40 MB)
cd spellen/hup
gereedschap/spel/bouw.sh                              # de webversie, in tmp/uit
node gereedschap/spel/serveer.js                      # en die in je browser
gereedschap/spel/test.sh                              # de proeven
```

| map | wat |
|---|---|
| `verhalen/` | per spel het kunstje, de spelletjes en de verhalen; begin bij `0-de-rivier.md` |
| `spellen/` | de vier spellen die hier gebouwd worden. Los en Leesspel hebben hun eigen map op GitHub |
| `startblad/` | de kaart van de rivier, met een bord bij elk spel |
| `kast/` | getekende plekken en dieren, en geluiden, voor alle spellen samen |
| `gereedschap/kunst/` | het tekenprogramma: alles is uit blokjes en pixels gerekend, met de bron van elke plek en elk dier |
| `stemmen/` | hoe de stemmen gemaakt worden |
| `productie/` | wie wat tekende, en overzichten |

## Licentie
GPL-3.0-or-later, net als Los en Leesspel. De stemmen komen uit de computer: [Humaneness Voice Large 1.7](https://huggingface.co/laion/Humaneness-Voice-Large-1.7) van LAION ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)); er is geen mens nagedaan. Het luisteren: tinyasr (GPL-3.0). Gemaakt met Godot (MIT). De letters hebben hun eigen vrije licentie (OFL), die staat erbij.
