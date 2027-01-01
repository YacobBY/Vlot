# Werken aan Vlot

(Tot 1 januari 2027 heette dit de Leesreeks; de map heet nog zo.)

Lees eerst `verhalen/0-de-rivier.md`, en dan het verhaal van het spel waar je aan werkt.

## Wat vaststaat (de eigenaar)
- Een eigen spel per groep, met een eigen webadres; een kind laadt alleen zijn eigen spel. Het startblad laat plaatsen aan de rivier zien.
- **Elk spel een eigen kunstje en eigen spelletjes** die nergens anders voorkomen. Woordgrappen, gedichten en taaltrucjes horen erbij.
- Geen romantiek, geen varkens, geen kerstmutsen, geen verjaardagen, en geen poep of mest (ook niet als grapje).
- **Het originele Leesspel blijft staan zoals het is**, in zijn eigen map op GitHub en online. Kopiëren mag; een aangepaste versie komt ernaast, nooit eroverheen.
- Kijk vanuit het kind: een dier zegt alleen iets over wat er op dat moment te zien of te horen is. Niets is fout, niemand zit vast, geen klok, geen toets.
- Een verhaal is klaar voor er getekend of gebouwd wordt, en wordt besproken met een Fable-agent.
- Stemmen: Humaneness (LAION, CC BY 4.0), geen ElevenLabs voor het Nederlands; de eigenaar kiest elke stem met zijn oren, en let op de Nederlandse r en w (`spellen/los/gereedschap/stem/`).
- Keuzes leg je voor als een klikbaar menu met afspeelknoppen.
- Geluid van een kind blijft op het toestel. Deze map staat openbaar op GitHub (ja van de eigenaar, 1 januari 2027); alle spellen staan sinds de avond van 1 januari 2027 ook online te spelen, op de eigen pagina van Vlot (https://yacobby.github.io/Vlot/, los van Leesspel). Opnieuw online zetten: van elk spel de proeven, vastleggen en versturen, dan `gereedschap/zet-online.sh`. Een heel nieuw verhaal of spel dat hij nog niet zag: vraag eerst.
- **Openbaar dus.** Geen paden, namen of adressen van een computer of een mens in een bestand. Wat alleen hier iets doet staat in `lokaal/` (niet in git). `gereedschap/openbaar.sh` kijkt het na, en git weigert een push als er iets in staat.

## Hoe het werkt
- **Los** en **Leesspel** hebben hun eigen git: commit daar, niet hier. Hun `AGENTS.md` of `README.md` gaat voor in hun eigen map. Baab (`spellen/baab`) hoort er nog niet bij: alleen lezen.
- **Tekenen:** `productie/OPDRACHT.md`. Een nieuwe plek komt in `kast/`; een spel neemt over wat het gebruikt (`kast/plekken/<id>` naar `spel/plekken/<id>`, `kast/beeld/dieren/<id>.*` naar `spel/beeld/dieren/`).
- Wat een kind leest hoort bij het niveau van zijn groep; bij Los bewaakt `spel/kern/klanken.gd` dat.
