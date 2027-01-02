# Hoe het ervoor staat (1 januari 2027, avond)

**Online:** https://yacobby.github.io/Vlot/ (het startblad met Hup, Los, Klopt, Tenzij en Bron; Leesspel staat op zijn eigen adres). Opnieuw online zetten: `gereedschap/zet-online.sh`.


**Alles proberen:** `gereedschap/speelhoek.sh` bouwt alle spellen met het startblad bij elkaar in `tmp/speel/`; dan `node spellen/hup/gereedschap/spel/serveer.js tmp/speel 8700` en http://localhost:8700/ (met `--lan` erachter ook op een telefoon of tablet in huis).

| spel | speelbaar | nog niet |
|---|---|---|
| **Hup** (2) | verhaal 1, 2 en 3 helemaal (hoofdstukje 1 tot en met 15), vijf spelletjes, overal stemmen | meeluisteren bij *mmm* en meekraaien (kan nu met een vinger) |
| **Los** (3) | hoofdstukje 1 tot en met 20 (vier verhalen) en vier spelletjes, overal stemmen | - |
| **Klopt** (6) | zaak 1, 2 en 3 helemaal (vijftien hoofdstukken), vier spelletjes, overal stemmen | - |
| **Tenzij** (7) | verhaal 1, 2 en 3 helemaal (vijftien hoofdstukjes), een vrije straat, vier spelletjes, overal stemmen | - |
| **Bron** (8) | verhaal 1, 2 en 3 helemaal (vijftien hoofdstukken), vier spelletjes, overal stemmen | een naam onder de valse krant (er staat nu "jij") |

- **De stemmen:** Punt, Vos en Das (Los) en Bakker, Wolf en Specht (Klopt) koos de eigenaar met zijn oren. De andere zijn voorlopig, gekozen op metingen (`stemmen/keuze.json`).
- **Verhalen:** van Hup, Los, Klopt, Tenzij en Bron zijn drie verhalen helemaal uitgeschreven (`verhalen/uitgeschreven/`, met `redactie-*.md`), en er liggen er vijftien voor later (`verhalen/later/`: drie per spel, ook voor Leesspel).
- **Tekeningen:** `kast/` (overzichten in `productie/overzicht/`, wat waarbij hoort in `productie/UITKOMST.md` en `productie/gaten-*.md`).
- **Geluid en muziek:** `kast/geluid/luister.html`. **Startblad:** `startblad/`.
- **Hoe de stemmen gemaakt worden:** `stemmen/LEESMIJ.md`.
- **Proefspelers:** een eenvoudig model speelt als kind (`spellen/PROEFSPELER.md`), de verslagen heten `PROEFVERSLAG-*.md`.
- **Wat de eigenaar moet beslissen:** `BESLISSINGEN.md`.
- Er speelde nog geen kind mee. De eigenaar gaat eerst zelf spelen; de meeste voorlopige stemmen en de geluiden hoorde nog niemand.

## Opgelost op 1 januari 2027, na de laatste proefspelers
- **Los, het lege bord:** vegen leest nu voor en verschuift niets meer; na het lezen komt het wolkje naar het bord toe om het leeg te blazen. Het kleine bordje in hoofdstukje 11 klopt.
- **Hup:** wie klanken in een verkeerde volgorde plakt krijgt meteen hulp (de volgorde in gekleurde mondjes, dan het handje, dan plakt het handje mee). Waar je moet tikken klopt een ring. De stapstenen en de plassen doen het nu echt.
- **Tenzij:** op straat klopt er een ring om de borden die je nog niet las, Puntkomma en de duif wijzen er een aan, en iets net naast Otter loslaten telt ook.

## Andere browsers, 2 januari 2027
Alles was alleen in Chromium gespeeld. Nu ook in WebKit (de browser van een iPad) en Firefox, met de speelbots (`speel.mjs --browser webkit|firefox`; Firefox krijgt een nagedaan scherm, zonder scherm heeft hij geen WebGL).
- **Gespeeld:** van elk spel hoofdstukje 1 en een hoofdstukje in het midden, op telefoonmaat (390x844) en iPad-maat (768x1024 en 1024x768), en van Los en Hup een spelletje. Alles loopt uit zonder fouten; lettertypen, slepen en vegen kloppen.
- **WebKit meldt bij elk spel** `glBlitFramebuffer: Read and write color attachments cannot be the same image`. Dat komt uit Godot zelf, het beeld is goed, en de speelbots slaan die melding over. Op een echte iPad is dit niet nagekeken.
- **Het geheel** (`gereedschap/web/geheel.mjs blad|bezoek`, na `gereedschap/speelhoek.sh`): het startblad op telefoon, iPad en laptop in de drie browsers; elk spel opent vanaf het startblad en de terugknop van de browser brengt je terug. Eerste bezoek 20 tot 27 MB per spel, 23 tot 30 tellen op een lijn van 8 Mbit, met een wachtscherm waarop de letters een voor een oplichten. Een tweede bezoek zonder internet speelt.
- **Geluid en bewaren** (`gereedschap/web/geluid.mjs`): het geluid loopt na de eerste tik, zonder foutmelding; de stand blijft bewaard als het tabblad herladen wordt (Bron, in beide browsers). De browsers van Playwright houden geluid niet tegen voor de eerste tik, een echte iPad wel: dat is hier niet na te doen.
- **De microfoon in Los:** weigert de browser, dan gaat het spel door (WebKit). Blijft de vraag van de browser openstaan (Firefox), dan kan het kind op "Nee, ik lees met mijn vinger" tikken.
- **Hersteld:** de proefserver (`serveer.js` in elk spel) gaf de opmaak van het startblad niet als `text/css` mee, zodat het thuis in Firefox en Safari kaal bleef. Twee speelbots bleven hangen door hun eigen veeg (Hup: vier bollen op 390 breed; Bron: de hendel onder de rand van het scherm).
- **Nog niet:** in de spellen zelf is geen knop terug naar het startblad; op een iPad die het spel als app op het beginscherm heeft staat er dan geen terugknop.

## Het eerste voor de volgende keer
- Alles wat nieuw is laten proefspelen: Hup verhaal 2 en 3, Tenzij verhaal 2 en 3, Bron verhaal 2 en 3, Los hoofdstukje 16 tot en met 20, en de andere spellen met stemmen.
- Klopt: zaak 2 en 3 speelde nog geen proefspeler. De lange lijsten met zinnen in zaak 1 zijn korter: er komen alleen nog de zinnen terug die over die plek gaan.
- Bron: het eerste hoofdstukje legt veel tegelijk uit, en de brieven zijn lang (`spellen/bron/PROEFVERSLAG-tweede.md`).
