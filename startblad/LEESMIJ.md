# Het startblad

Een gewone webpagina: `index.html`, `stijl.css`, `kaart.js`, `plaatsen.json`, en de plaatjes in `beeld/`. Geen bouwstap, niets van internet. Alles samen is ongeveer 1 MB; een bezoeker laadt er een kwart van (een kaart, staand of liggend, bij dag of in de avond).

## Een spel is klaar
Zet in `plaatsen.json` bij die plaats het `adres`, en `"klaar": "ja"`. Dan wappert er een vlag bij het bord, en gaat een tik naar het spel. Zet hetzelfde adres ook in `index.html` (die lijst is er voor wie geen script heeft).

## Wat Haak roept
Staat in `plaatsen.json` bij `haak`, zonder haakjes: die tekent de pagina. Elke tik geeft de volgende zin. Laat hem alleen iets zeggen over wat er op dat moment te zien is. Is er later een stem: zet bij de plaats `"stem": "stem/hup.ogg"`, dan klinkt die tegelijk met de ballon.

## De kaart opnieuw tekenen
`startblad/maak/bak.sh` (een minuut; `WEBP=6` ervoor maakt de bestanden het kleinst). De tekening staat in `gereedschap/kunst/onderdelen/`: `rivier_kaart.gd` (waar alles staat), `rivier_modellen.gd` (de huisjes, schepen en bomen) en `rivier_leven.gd` (wat beweegt, en de maatjes uit `kast/beeld/dieren/`). Verandert een maatje in de kast, draai dan `startblad/maak/bak.sh leven`.

## Kijken
`node startblad/maak/foto.mjs tmp/startblad 390x844@3 1440x900 --naar 0,0.5 --licht avond --tik klopt`. In een browser: zet `?licht=avond` of `?licht=dag` achter het adres.

Letters: Leesletter (OFL, zie `letters/`). De rest: GPL-3.0-or-later.
