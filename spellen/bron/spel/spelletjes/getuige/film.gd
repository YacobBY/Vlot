# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De film van Erbij geweest: acht tellen op de kade, elke keer anders. Een film is een lijstje van wat er gebeurt; delen(film, t) zegt waar alles op tel t is.
## Wat jij vertelt is net zo'n lijstje: zo kan jouw versie naast de echte spelen. Wat je niet weet is "" (of 0), en dat wordt een schim.
const DUUR := 8.0
const WIE := {"vos": "Vos", "das": "Das", "geit": "Geit", "haas": "Haas", "beer": "Beer", "wezel": "Wezel", "ezel": "Ezel", "konijn": "Konijn", "haan": "Haan", "leeuw": "Leeuw"}
const KLEUR := {"rood": "rode", "blauw": "blauwe", "geel": "gele", "groen": "groene"}
const SOORT := {"eend": "eenden", "muis": "muizen", "kip": "kippen", "schildpad": "schildpadden", "mier": "mieren"}
const VALT := {"vis": "een vis", "hoed": "een hoed", "taart": "een taart", "ring": "een ring", "brief": "een brief", "ijs": "een ijsje", "sok": "een sok"}
## Wat niemand vraagt: het loopt er dwars doorheen, en bijna niemand ziet het.
const VERRASSING := {"krab": "een krab met een sok op zijn kop", "kast": "een kast die zelf wegliep", "pinguin": "een pinguïn die de hele tijd danste", "krokodil": "een krokodil die heel rustig voorbijkwam"}
## vakje -> [soort oog, de vraag als zin met ... waar het antwoord komt]
const VRAGEN := [["wie1", "wie", "... liep voorbij met een koffer."], ["kleur1", "kleur", "Die koffer was ..."], ["kleur2", "kleur", "Er was ook een paraplu. Die was ..."], ["tal", "tal", "Er kwam een rijtje langs van ..."], ["eerst", "wie", "... was er het eerst."], ["valt", "ding", "En er viel ... uit de lucht."]]

static func maak(r: RandomNumberGenerator) -> Dictionary:
	var wie: Array = WIE.keys()
	var a: String = wie.pop_at(r.randi() % wie.size())
	var b: String = wie.pop_at(r.randi() % wie.size())
	var k: Array = KLEUR.keys()
	return {"wie1": a, "wie2": b, "kleur1": k[r.randi() % 4], "kleur2": k[r.randi() % 4], "tal": r.randi_range(2, 6), "soort": SOORT.keys()[r.randi() % SOORT.size()], "eerst": a if r.randf() < 0.5 else b, "valt": VALT.keys()[r.randi() % VALT.size()], "raar": VERRASSING.keys()[r.randi() % VERRASSING.size()]}

## Wat jij zag, voor je iets verteld hebt: alleen wat de vragen zelf al verklappen.
static func leeg(f: Dictionary) -> Dictionary: return {"wie1": "", "wie2": f["wie2"], "kleur1": "", "kleur2": "", "tal": 0, "soort": f["soort"], "eerst": "", "valt": "", "raar": ""}

static func keuzes(vak: String, f: Dictionary, r: RandomNumberGenerator) -> Array:
	match vak:
		"kleur1", "kleur2": return KLEUR.keys()
		"tal": return [1, 2, 3, 4, 5, 6, 7]
		"eerst": return [f["wie1"], f["wie2"]] if r.randf() < 0.5 else [f["wie2"], f["wie1"]]
	var alles: Array = (WIE if vak == "wie1" else VALT).keys()
	var uit: Array = [f[vak]] + ([f["wie2"]] if vak == "wie1" else [])
	while uit.size() < 4:
		var w: String = alles[r.randi() % alles.size()]
		if not w in uit: uit.append(w)
	for i in range(3, 0, -1):
		var j := r.randi() % (i + 1)
		var h: Variant = uit[i]
		uit[i] = uit[j]
		uit[j] = h
	return uit

static func woord(vak: String, w: Variant, f: Dictionary) -> String:
	if str(w) in ["", "0"]: return "?"
	match vak:
		"wie1", "eerst": return WIE[w]
		"kleur1", "kleur2": return w
		"tal": return "%s %s" % [["geen", "een", "twee", "drie", "vier", "vijf", "zes", "zeven"][w], SOORT[f["soort"]] if int(w) != 1 else f["soort"]]
	return VALT[w]

# ------------------------------------------------------------------ waar alles is op tel t

static func _wie(w: String, id: String, x: float, y: float, k: int, meer := {}) -> Dictionary:
	if w == "": return {"id": id, "dier": "poes", "h": "loop", "x": x, "y": y, "k": k, "schim": true, "uit": "vraag"}.merged(meer, true)
	return {"id": id, "dier": w, "h": "loop", "x": x, "y": y, "k": k}.merged(meer, true)

static func delen(f: Dictionary, t: float) -> Array:
	var d: Array = []
	var een := 2.5 if f["eerst"] == f["wie2"] else 0.5            # was het niet die met de paraplu, dan was het die met de koffer, hoe je hem ook noemt
	var twee := 0.5 if f["eerst"] == f["wie2"] else 2.5
	if str(f["eerst"]) == "": een = 1.4; twee = 1.5
	var grijs := Color(0.55, 0.55, 0.6)
	# de een loopt met een koffer van links naar rechts
	var u := (t - een) / 3.2
	if u > 0.0 and u < 1.0:
		var x := lerpf(-34.0, 286.0, u)
		d.append(_wie(f["wie1"], "een", x, 84.0 + u * 14.0, 0))
		d.append({"id": "koffer", "ding": "koffer_" + (str(f["kleur1"]) if f["kleur1"] != "" else "blauw"), "x": x + 22.0, "y": 88.0 + u * 14.0 - absf(sin(t * 9.0)) * 2.0, "z": 90.0 + u * 14.0, "plat": true}.merged({"kleur": grijs} if f["kleur1"] == "" else {}, true))
	# de ander met een paraplu van rechts naar links
	u = (t - twee) / 3.2
	if u > 0.0 and u < 1.0:
		var x := lerpf(288.0, -36.0, u)
		d.append(_wie(f["wie2"], "twee", x, 124.0 + u * 8.0, 3))
		d.append({"id": "paraplu", "ding": "paraplu_" + (str(f["kleur2"]) if f["kleur2"] != "" else "blauw"), "x": x - 2.0, "y": 108.0 + u * 8.0 - absf(sin(t * 9.0)) * 2.0, "z": 126.0 + u * 8.0, "plat": true}.merged({"kleur": grijs} if f["kleur2"] == "" else {}, true))
	# een rijtje kleine beesten, vooraan langs
	u = (t - 3.4) / 4.4
	if u > 0.0:
		var n: int = f["tal"] if int(f["tal"]) > 0 else 1
		for i in n:
			var x := lerpf(-20.0, 270.0 + n * 27.0, u) - i * 27.0
			if x > -30.0 and x < 282.0: d.append({"id": "rij%d" % i, "dier": f["soort"], "h": "loop", "x": x, "y": 158.0, "k": 0, "s": 0.8}.merged({"uit": "vraag", "kleur": Color(0.3, 0.3, 0.4)} if int(f["tal"]) == 0 else {}, true))
	# een meeuw laat iets vallen
	u = (t - 3.6) / 3.0
	if u > 0.0 and u < 1.0: d.append({"id": "meeuw", "dier": "meeuw", "h": "vlieg", "x": lerpf(-30.0, 290.0, u), "y": 44.0 + sin(u * 9.0) * 4.0, "k": 0, "plat": true, "z": 400})
	u = clampf((t - 4.9) / 0.55, 0.0, 1.0)
	if t > 4.9: d.append({"id": "valt", "ding": f["valt"] if f["valt"] != "" else "krat", "x": 150.0, "y": lerpf(40.0, 112.0, u * u) - absf(sin(minf(1.0, maxf(0.0, t - 5.45) / 0.3) * PI)) * 8.0, "z": 112, "plat": u < 1.0}.merged({"kleur": Color(0.3, 0.3, 0.4), "uit": "vraag"} if f["valt"] == "" else {}, true))
	# en waar niemand naar vraagt
	u = (t - 0.9) / 6.4
	if u > 0.0 and u < 1.0:
		match f["raar"]:
			"krab":
				var x := lerpf(262.0, -20.0, u)
				d.append({"id": "raar", "dier": "krab", "h": "loop", "x": x, "y": 66.0, "k": 3, "s": 0.8})
				d.append({"id": "raar2", "ding": "sok", "x": x - 3.0, "y": 52.0, "z": 67, "s": 0.8, "plat": true})
			"kast": d.append({"id": "raar", "ding": "kast", "x": lerpf(196.0, 292.0, u), "y": 62.0 + u * 20.0, "s": 0.62, "draai": sin(t * 8.0) * 4.0, "plat": true})
			"pinguin": d.append({"id": "raar", "dier": "pinguin", "h": "juich", "x": 214.0 + sin(t * 2.0) * 6.0, "y": 62.0, "k": 3, "s": 0.8, "hop": 4.0})
			"krokodil": d.append({"id": "raar", "ding": "krokodil_echt", "x": lerpf(-44.0, 300.0, u), "y": 60.0 + u * 6.0, "s": 0.8, "plat": true})
	return d
