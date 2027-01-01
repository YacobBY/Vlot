# Tekenen voor Vlot (1 januari 2027)

Zes leesspellen, een per groep van de basisschool, die samen aan een rivier liggen. Lees eerst `verhalen/0-de-rivier.md` en het verhaal van jouw spel (`verhalen/`), dan weet je wat er op jouw plek gebeurt. Jouw eigen lijst staat in `productie/<jouw naam>.md`; werk hem van boven naar beneden af.

**Alles gebeurt in deze map.** Begin met `gereedschap/kunst/LEESMIJ.md`: daar staat hoe het tekenprogramma werkt (blokjes en pixels, met Godot, zonder scherm). `LIJST.md` zegt welke texturen en voorwerpen er al zijn.


## Afspraken
- **Raak alleen je eigen bestanden aan**: `gereedschap/kunst/plekken/<id>/` of `gereedschap/kunst/kern/dieren/<id>*.gd`. `kern/`, `texturen/`, `voorwerpen/`, `tas/`, `bak.sh` en `keur.sh` zijn van iedereen: alleen lezen. Mis je iets, maak het in je eigen `modellen.gd` of `texturen.gd`. Er werken meer dan twintig anderen tegelijk: een zware opdracht tegelijk, met `nice -n 10` ervoor.
- Het resultaat komt vanzelf in `kast/plekken/<id>/` of `kast/beeld/`. Draai nooit `alles`, alleen je eigen id. Geen git, niets installeren, niets online, en niets veranderen buiten deze map. Leesspel (`spellen/leesspel`), Baab (`spellen/baab`) en Los (`spellen/los`) zijn alleen om te lezen; daar mag je wel van leren en modellen uit overnemen (zelfde licentie, GPL-3.0; zet erboven waar het vandaan komt).
- **De lat**: `productie/voorbeeld/plekken.png`. Jouw plek moet daar tussen kunnen hangen zonder dat iemand ziet welke nieuw is. Kijk echt naar je plaatjes (`tmp/keur/<id>.png` en `<id>-telefoon.png`), verbeter, en kijk opnieuw. Drie rondes is gewoon. Vraag je elke keer af: wat valt er als eerste op, is het dat wat het verhaal nodig heeft, is er rust, en zou een kind hier willen rondlopen?
- **Wensen van de eigenaar**: geen varkens, geen kerstmutsen of kerst, geen verjaardagen, niets romantisch (dus ook geen hartjes). Niets engs dat niet bij de leeftijd past. Eigen werk: geen figuren of plekken uit een bestaand boek, spel of film.
- **Geen tekst in beeld.** Borden, briefjes en kranten krijgen streepjes of zijn leeg: het spel zet er zelf letters op. Een bord waar een zin op moet, is groot, licht en rustig in het midden.
- **Wat in het verhaal verandert is een eigen `ding()`** met precies de id uit je lijst, zodat het spel het kan verbergen, verwisselen of laten bewegen. Staat er `a / b`, dan zijn dat twee dingen op dezelfde plek die elkaar vervangen (het spel laat er een zien). Staat er een getal, dan zoveel beeldjes.
- Voor Klopt, Tenzij en Bron (9 tot 12 jaar) mag het iets volwassener: minder snoepkleuren, mooi laag licht, meer kleine dingen om te ontdekken. Wel dezelfde stijl.
- Buiten: maak ook `bouw_boven()` (lucht boven het beeld, voor hoge telefoons); kijk hoe `spellen/baab/gereedschap/kunst/plekken/heuvel/plek.gd` of `strand` dat doet.
- Laat midden vooraan ruimte voor twee dieren en een maatje, en geef in `staan` goede plekken voor `speler`, `maatje` en wie er in het verhaal staat.

## Klaar
Een plek is klaar als `keur.sh <id>` GOED zegt en jij hem met plezier zou laten zien. Zet dan een foto neer: `cp tmp/keur/<id>-telefoon.png productie/foto/<id>.png` (dieren: `cp tmp/keur/dier-<id>.png productie/foto/dier-<id>.png`), en ga door met de volgende.
**Om 03:35 op de klok (`date`) stop je**, ook als je lijst niet af is. Wat half is laat je staan, maar zeg het erbij. Twee mooie plekken zijn meer waard dan vier matige.

## Je laatste bericht (dat is alles wat ik zie)
Per plek of dier een of twee zinnen: wat er te zien is, wat nog niet goed is, en welke ids erin zitten die niet op de lijst stonden. Geen verslag van hoe je het deed.
