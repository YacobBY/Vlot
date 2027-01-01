# De speler en het kleine spul van Tenzij

`kern`, `texturen`, `voorwerpen` en `tas` zijn koppelingen naar het tekenprogramma van Vlot (`gereedschap/kunst/`); daar verandert hier niets.

| bestand | wat |
|---|---|
| `jij.gd` | de wasbeer: op twee benen, op een been, plat, lopend, zittend, en elke stand met lege handen, iets in zijn hand (`_h`), iets boven zijn hoofd (`_b`) of allebei (`_bh`). `_k` = ogen dicht |
| `bak_jij.gd` | bakt losse plaatjes: `godot --headless --path . --script res://bak_jij.gd -- <map> 0 3` (deel 0 van 3; of noem de houdingen) |
| `vel.py` | maakt er een vel van: `python3 vel.py <map> ../../../spel/beeld/dieren/jij` |
| `spul.py` | de dingen in de tas: `python3 spul.py spellen/leesspel/spel/beeld ../../../spel/beeld` |

Een nieuw ding: teken het in `spul.py` (of noem het in `VAN_LEESSPEL`), zet het met zijn eigenschappen in `spel/regels/regels.json`, en zet zijn naam daar in `zak`. Meer hoeft niet: de regels rekenen zelf uit wat je ermee kunt.
