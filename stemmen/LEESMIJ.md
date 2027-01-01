# Stemmen voor de nieuwe spellen

Gemaakt op 1 januari 2027 met Humaneness Voice Large 1.7 (LAION, CC BY 4.0: noem LAION en het programma bij "Voor grote mensen"). Het programma bedenkt elke stem zelf uit een beschrijving. Er is geen mens nagedaan, en er is niets online gegaan.

**Voor de eigenaar:** open `keuze-hup.html`, `keuze-klopt.html`, `keuze-tenzij.html` en `keuze-bron.html` in een browser. Het geluid zit erin. Kies per figuur een stem en kopieer de regel onderaan. (In T3 tonen: `tmp/stemmen/keuze-<spel>.html`, hetzelfde menu met het geluid in de png ernaast.)

**Voorlopig gekozen** (1 januari 2027, op de maten en niet op het gehoor, zodat Hup te proefspelen is): `keuze.json`, met Krul 3, Haas 1, Geit 2, Eend 1, Mier 3, en voor de kikker Eend 3. Das is Das 1 uit Los, en de losse woorden zegt de leesstem uit Los; die twee koos de eigenaar al met zijn oren. Kiest hij een andere, dan vervangt `neem.sh` alles van dat figuur (zie onderaan).

**Waar de programma's staan** zegt `lokaal/paden.sh` (niet in git, bovenin `basis.sh` staat wat erin moet).

## Hoe het werkt
| bestand | wat |
|---|---|
| `rollen.py` | de rolverdeling: wie, welke zinnen, drie beschrijvingen per figuur, en een label per stem (`TOON`) |
| `plan.py` | maakt er een lijst opnamen van; een zin met een r na een klinker in zes spellingen |
| `motor.py` | zegt een hele lijst, zoveel opnamen tegelijk als er op de videokaart passen |
| `oor.py` | luistert alles na: de woorden (Whisper), de uitspraak en de r (klankoor van Los), toonhoogte, tempo, ruis, en of het dezelfde stem blijft (CAM++) |
| `kies.py` | kiest de stemmen en de beste opnamen, en maakt de menu's |
| `alles2.sh`, `basis.sh` | doen alles achter elkaar |
| `brok.py` | zinnen die in stukjes uit elkaar moeten kunnen (Haas), losse woorden en lettergrepen: `spellen/<spel>/spel/stem/brokken.json` |
| `keuzemenu.py` | maakt van een lijst vragen met geluid een menu om in te klikken |
| `keus.json` | (mag) wat een mens met zijn oren koos: `{"krul-1": 27, "krul-1-gevoel": 1203}` gaat altijd voor |
| `gekozen.json`, `metingen.json` | de maten van elke stem en van elke zin in de menu's |
| `wie.json`, `ankers/` | per kandidaat (`krul-2`) de beschrijving en zijn voorbeeld |
| `neem.py`, `neem.sh` | een gekozen stem overnemen (zie onderaan) |

Ruwe opnamen staan in `tmp/stemmen/` en gaan niet in git.

## Wat ik onderweg leerde
- Het programma luistert meer naar het gevoel in de regie dan naar de beschrijving: een schorre man met haast werd een piepstem. Daarom staat er voor elk stukje regie een vast label, wordt een stem bedacht met rustige regie, en volgt een lage stem de regie minder sterk (cfg 1,6 in plaats van 1,9).
- De gewone spelling en die met een Russische er (`р`) geven de beste r.
- De maten zeggen of een stem verstaanbaar, heel en anders is. Of hij mooi is, hoort alleen een mens.

## "Geen van deze, maak er meer"
Schrijf in `rollen.py` drie nieuwe beschrijvingen voor dat figuur, met een label in `TOON`. Dan, met `M=tmp/stemmen/<nieuwe naam>` en zoals in `alles2.sh`: `plan.py bedenk $M/plan.json 41 48 krul`, `motor.py`, `oor.py`, `kies.py anker hup <nieuwe naam>`, en hetzelfde met `plan.py zeg` en `kies.py menu`.

## Een gekozen stem overnemen
De eigenaar plakt een regel zoals `Stemmen voor Hup: krul = Krul 2; haas = Haas 1; geit = Geen van deze, maak er meer`. Dan is het een opdracht:

```bash
stemmen/neem.sh hup "Stemmen voor Hup: krul = Krul 2; haas = Haas 1; geit = Geen van deze, maak er meer"
```

Die onthoudt de keuze in `stemmen/keuze.json`, haalt weg wat dat figuur met een andere stem zei, pakt alle zinnen van die figuren uit `spellen/hup/spel/*/zinnen.json`, zegt ze met de regie die daar al bij staat, luistert ze na, en zet van elke zin de beste opname in `spellen/hup/spel/stem/nl/<id>.ogg`. Dat is de plek waar het spel zoekt. Het wacht op het slot van de videokaart; reken op een minuut of tien voor een verhaal.
- **KIJK** bij een zin betekent: Whisper verstond iets anders. Luister daar even naar.
- **Nieuwe zinnen in het spel?** `stemmen/neem.sh hup ""` doet alleen wat er nog niet is.
- **Klinkt een zin niet goed?** `OVER=hup,nat stemmen/neem.sh hup ""` zegt die zinnen nog eens, vier keer zo vaak, en kiest de beste van alles.
- **In een zin** (`zinnen.json`) mag staan: `keer` = zoveel keer zo lang; `van` en `vlug` = dezelfde opname als een andere zin, maar zo vlug; `brok` = wordt in stukjes gezegd.
- **Een losse klank kan de stem niet zeggen** ("aan mijn mmm" werd "aan mijn oom"). Die mengt `brok.py` er zelf in (`meng`). En een trage stem rekt een korte klinker uit: *hup* werd "hoop". Geef zo'n woord een kleine `keer`.
- **Met de hand, zoals bij Los:** zet het blok `krul-2` uit `wie.json` in de `wie.json` van dat spel, kopieer `ankers/krul-2.flac` mee, en zet het label van die stem (`TOON` in `rollen.py`) voor elk stukje regie. Zonder dat label zakt de stem terug naar het gemiddelde.
- Figuren die in meer spellen zitten (Reiger, Otter, Bever, Geit) hebben een keuze nodig, niet een per spel: `keuze.json` geldt voor alle spellen.

## Knippen (1 januari 2027, avond)
De eigenaar hoorde in Hup "ka" voor kat. Een los woord en een zin in stukjes worden in een keer ingesproken en daarna geknipt. Eerst gebeurde dat bij elke stilte van een vijfde tel, maar voor een p, t of k zit ook zo'n stilte. Nu:
- `brok.py` legt wat de klankenherkenner hoort naast wat er moet staan, en knipt tussen twee stukjes in de langste stilte (`knip_op_klank`); lukt dat niet, dan in de langste stiltes (`knip`). Elk stukje wordt nageluisterd (`mist`): begint en eindigt het zoals het moet? De poging met de minste missers wint.
- `stukkijk.py <spel>` en `woordkijk.py <map>` lopen achteraf alles na. Wat ze melden is een vermoeden: de herkenner mist vaak een l of een n aan het eind.
- Hup haalt zijn woorden uit Los (`spellen/hup/gereedschap/stem/klank.py` en `kunst/spelletjes/geluid.py`); daar viel een zachte laatste klank er nog eens af bij het bijknippen. Die drempel is nu lager.
