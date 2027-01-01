# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zomaar een krant: geen verhaal, alleen het bureau en de stad. Plak wat je wilt, kijk wat ervan komt, en plak er nog een. Uit elk stuk dat je al eens las kun je knippen; het begint met de vier van de eerste avond.
const EERST: Array[String] = ["foto", "hotel", "stadhuis", "krat"]
const DAGEN: Array[String] = ["maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag"]

func speel(r: Regie) -> void:
	var dag := 3
	Stad.verhaal = 0 if Staat.gegevens["stukken"].has("huib_blad") else 1      # kent het kind de broers al, dan gaat een kop over hen ook echt over hen
	while not r.gestopt:
		r.stap("los_%d" % dag)
		var nieuw: Array = Staat.gegevens["stukken"].filter(func(s: String) -> bool: return not s in EERST and Vel.stukken().has(s))
		var k := await r.bureau({"dag": DAGEN[dag % DAGEN.size()], "stukken": EERST + nieuw, "foto": "bult", "nu": "krant" if dag > 3 else "foto"})
		if not r.op_bureau(): return
		if Staat.is_uit(4): k.geef_foto("tak")
		var gisteren := Staat.krant("los")
		if dag > 3 and Stad.klopte_niet(gisteren): k.geef_oude_kop(gisteren)      # wat je gisteren drukte kun je vandaag rechtzetten
		var krant := await r.druk("los", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "map:krant"]])
		if r.gestopt or krant.is_empty(): return
		await r.ochtend(krant, "nog een krant")
		dag += 1
