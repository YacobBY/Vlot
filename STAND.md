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

## Het eerste voor de volgende keer
- Alles wat nieuw is laten proefspelen: Hup verhaal 2 en 3, Tenzij verhaal 2 en 3, Bron verhaal 2 en 3, Los hoofdstukje 16 tot en met 20, en de andere spellen met stemmen.
- Klopt: zaak 2 en 3 speelde nog geen proefspeler. De lange lijsten met zinnen in zaak 1 zijn korter: er komen alleen nog de zinnen terug die over die plek gaan.
- Bron: het eerste hoofdstukje legt veel tegelijk uit, en de brieven zijn lang (`spellen/bron/PROEFVERSLAG-tweede.md`).
