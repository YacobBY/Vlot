# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De dorpskermis (Los, verhaal 4, hoofdstukje 3): een kleine kermis op het gras, op een zomeravond. Dwars door het beeld loopt de kegelbaan: acht kegels op een rij, en op de negende plek
## staat Punt (`kegelpunt`). Achteraan de kraam met wafels, het lege bord, en ver weg de draaimolen. Waar alles staat: maten.gd.
## Op de plank van de kraam staan vier prijzen met een woord waar Punt in zit, of net niet: `regel vlegel zegel vogel`. De opgerolde `vlag` begint als `niets`: vlag#0 staat tegen de kraam, vlag#1 ligt in het gras (daar valt hij aan het eind).
## Hun bordjes kunnen op de toonbank hangen, rond rij 214, met het midden op x = 187, 208, 229 en 249.
## `tafel` en `wafel` staan op dezelfde plek, met hetzelfde kleedje; `kopje` staat erop, en zakt in een wafel weg (kopje#1, kopje#2). Wat Vos opeet is `tafel_hap` of `wafel_hap`. `slinger#0` is uit, `slinger#1` is aan. `kegels#1` tot en met `kegels#8`: zoveel zijn er al om.
const M := preload("maten.gd")
const Kermis := preload("kermis.gd")
const Spul := preload("spul.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [snappedf((s + q) / 2.0, 0.01), snappedf((s - q) / 2.0, 0.01)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 190, 314, 2], ["maatje", 238, 341, 3], ["vos", 160, 334, 3], ["bij_bal", 40, 300, 1], ["bij_kraam", 206, 300, 1], ["das", 236, 306, 3], ["punt", 241, 265, 3]]: staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "De kermis", "gebied": "dorp", "geluid": "kermis_ver", "grond": "gras", "avond": true,
		"vloer": [[8, 294], [262, 294], [262, 346], [136, 346], [136, 304], [8, 302]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["vos", "bij_bal", "bij_kraam", "punt", "das"],
		"uitgangen": [{"id": "dorp", "naar": "zomerstoep", "vlak": [232, 292, 38, 56], "loop": _v(250, 320), "richting": "rechts"}],
		"grapjes": [
			{"id": "bal", "ding": "bal", "vlak": [14, 240, 40, 40], "geluid": "plof", "doet": b_("bal", [[1, 140], [2, 140], [0, 140], [2, 140], [1, 140], [0, 100]])},
			{"id": "kegels", "ding": "kegels", "vlak": [82, 226, 144, 42], "geluid": "wiebel", "doet": b_("kegels_wiebel", [[0, 160], [1, 160], [0, 160], [1, 160]]) + [{"beeld": "kegels#0", "ms": 100}]},
			{"id": "kegelpunt", "ding": "kegelpunt", "vlak": [230, 214, 38, 56], "geluid": "plop", "doet": b_("kegelpunt", [[1, 900], [0, 260], [2, 900], [0, 100]])},
			{"id": "draaimolen", "ding": "draaimolen", "vlak": [8, 100, 66, 80], "geluid": "orgel", "doet": [{"deeltjes": "noot"}, {"wacht": 400}, {"deeltjes": "noot"}]},
			{"id": "luchtballon", "ding": "luchtballon", "vlak": [186, 20, 42, 58], "geluid": "windvlaag", "doet": [{"hop": 6}, {"wacht": 200}, {"hop": 3}],
				"derde": [{"schuif": [-50, -90], "ms": 1600}, {"weg": true}, {"wacht": 1200}, {"terug": true}]},
			{"id": "vlegel", "ding": "vlegel", "vlak": [178, 146, 40, 30], "geluid": "boing", "doet": b_("vlegel", [[1, 260], [0, 140], [1, 700], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [222, 146, 40, 30], "geluid": "tjilp", "doet": b_("vogel", [[1, 200], [0, 140], [1, 260]]) + [{"deeltjes": "noot"}] + b_("vogel", [[0, 100]])}],
		"verstop": [
			{"id": "bij_tafel", "x": _v(140, 306)[0], "z": _v(140, 306)[1], "y": 0, "achter": ""},
			{"id": "bij_baan", "x": _v(70, 298)[0], "z": _v(70, 298)[1], "y": 0, "achter": ""},
			{"id": "voor_rechts", "x": _v(240, 342)[0], "z": _v(240, 342)[1], "y": 0, "achter": ""},
			{"id": "voor_kraam", "x": _v(168, 300)[0], "z": _v(168, 300)[1], "y": 0, "achter": ""}],
	}

const GOUDUUR := [Color("#8DB4E6"), Color("#A6BBE9"), Color("#C2C3E8"), Color("#DEC9E1"), Color("#F3CDD0"), Color("#FBD3B8"), Color("#FFE0A8")]

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [GOUDUUR[0], Color("#7EA8E0"), Color("#6F9CD9"), Color("#6291D1")] if not avond else [Palet.LUCHT["nacht"][0], Color("#1F2650"), Color("#1B2148"), Color("#181D40")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	if avond:
		for i in 26: punt(Ruis.heel(i, 3, 8) % b, Ruis.heel(i, 4, 8) % BOVEN, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	else:
		wolk(70, BOVEN - 46, 44, 6)
		wolk(204, BOVEN - 84, 34, 3)

func bouw() -> void:
	Doek.glad = true
	maat(270, 360, M.NUL)
	lucht(GOUDUUR, M.EINDER + 4, {"zon": Vector2i(96, 62), "maan": Vector2i(110, 44), "avond": "nacht"})
	if not avond:                                                 # roze wolken: wolk() heeft die kleuren voor de avond
		avond = true
		for q: Array in [[34, 84, 40, 2], [150, 96, 62, 7], [250, 60, 30, 4], [168, 26, 34, 5]]: wolk(q[0], q[1], q[2], q[3])
		avond = false
	var w := {"nevelkleur": Color("#F7D0BC")} if not avond else {}
	verte("bergen/groen", M.EINDER - 4, 26, {"nevel": 0.55, "zaad": 5, "schuif": 20}.merged(w))
	verte("heuvels/ver", M.EINDER, 22, {"nevel": 0.34, "zaad": 14}.merged(w))
	verte("huizen/toren", M.EINDER + 4, 26, {"zaad": 11, "schuif": 150, "nevel": 0.14}.merged(w))
	verte("bos", M.EINDER + 7, 12, {"zaad": 5, "schuif": 40, "nevel": 0.08}.merged(w))
	grond("gras", M.EINDER + 1, {"golf": 2.0})
	var mid := _v(150, 330)
	vlak(ovaal(mid[0], mid[1], 84, 84).ruw(8.0), "gras/confetti", {"rafel": 0.9})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem", "klaver"], overal(), 26, {"op": ["gras"], "groep": 3})
	na_grond(_bouwsels)
	# --- wat los is, van ver naar dichtbij
	_los("luchtballon", 2, Spul.ballon, {"ver": true, "ms": 700, "rij": [0, 1]})
	_los("vlaggetjes", 4, Kermis.vlaggetjes, {"ver": true, "ms": 320, "rij": [0, 1, 2, 3]})
	_los("draaimolen", 4, Spul.draaimolen, {"ver": true, "ms": 240, "rij": [0, 1, 2, 3]})
	_los("bord1", 1, Spul.bord, {"voet": 238})
	_los("damp", 4, Kermis.damp, {"voet": 240, "ms": 220, "rij": [0, 1, 2, 3]})
	_los("regel", 1, Kermis.regel, {"voet": 235})
	_los("vlegel", 2, Kermis.vlegel, {"voet": 235})
	_los("zegel", 1, Kermis.zegel, {"voet": 235})
	_los("vogel", 2, Kermis.vogel, {"voet": 235})
	_los("vlag", 2, Kermis.vlag, {"voet": 236})
	_los("slinger", 2, Spul.slinger, {"voet": 241})
	_los("kegels", 9, Spul.kegels, {"voet": M.STA})
	if not avond: for k in 2: _plaat_erbij("kegels_wiebel#%d" % k, Spul.wiebel(k), M.STA)
	_los("bal", 3, Spul.bal, {"voet": M.STA + 2})
	_los("kegelpunt", 3, Spul.kegelpunt, {"voet": M.STA + 1})
	_los("tafel", 1, Spul.tafel, {"voet": int(M.TAFEL.y)})
	_los("wafel", 1, Spul.wafel, {"voet": int(M.TAFEL.y)})
	beeldje("niets", "niets")
	for q in dingen: if q.id == "vlag": q.merge({"plaat": "niets", "beeld": ["niets"]}, true)
	_los("kopje", 3, Spul.kopje, {"voet": int(M.TAFEL.y) + 1})
	_los("tafel_hap", 1, func(_k: int) -> Art.Plaat: return Spul.hap(0), {"voet": 334})
	_los("wafel_hap", 1, func(_k: int) -> Art.Plaat: return Spul.hap(1), {"voet": 334})
	# --- 's avonds
	for x: int in [34, 82, 135, 188, 236]:
		var q := _v(x, M.slinger_y(x) + 6)
		lichtje(q[0], q[1], 0, 44)
	var k_ := _v(M.KRAAM.x, M.KRAAM.y - 64)
	lichtje(k_[0], k_[1], 0, 78)
	var d_ := _v(M.MOLEN.x, M.MOLEN.y - 30)
	lichtje(d_[0], d_[1], 0, 46)
	var v_ := _v(140, 236)
	lichtje(v_[0], v_[1], 0, 158)

## Het late licht maakt het gras goud; dan de schaduwen, en alles wat vast op het gras staat.
func _bouwsels() -> void:
	for i in b * h:
		if _laag[i] != GROND: continue
		var c := _kl[i]
		_kl[i] = mini(255, int((c >> 16 & 255) * 1.06 + 7)) << 16 | int((c >> 8 & 255) * 0.975) << 8 | int((c & 255) * 0.80)
	var boom := _plaat("loofboom", {"zaad": 3, "maat": 0.9})
	_plak(boom.img, 262 + boom.dx, 176 + boom.dy, SPUL)
	var struik := _plaat("struik", {"zaad": 7, "maat": 0.9})
	_plak(struik.img, 2 + struik.dx, 206 + struik.dy, SPUL)
	_schaduw_px(M.MOLEN.x - 3, M.MOLEN.y, 40, 7)
	_schaduw_px(M.KRAAM.x - 8, M.KRAAM.y + 2, 58, 8)
	_schaduw_px(118, 238, 50, 6)
	_schaduw_px(130, 292, 150, 9)
	_schaduw_px(M.TAFEL.x - 6, M.TAFEL.y + 1, 52, 8)
	for q: Art.Plaat in Kermis.alles(): _plak(q.img, q.dx, q.dy, SPUL)
	for i in 9:                                                       # de schaduwen van de kegels op het hout
		var x := M.KEGEL + i * M.TUSSEN + (5 if i == 8 else 0)
		for y in range(M.STA - 2, M.STA + 4): for px in range(x - 16, x + 4): if Vector2((px + 0.5 - x + 5) / 10.0, (y + 0.5 - M.STA) / 2.6).length() < 1.0: _kl[y * b + px] = Art._donker(_kl[y * b + px], SCHADUW)
	for y in range(268, 276): for px in range(6, 46): if Vector2((px + 0.5 - 27) / 17.0, (y + 0.5 - 272) / 3.4).length() < 1.0: _kl[y * b + px] = Art._donker(_kl[y * b + px], SCHADUW)

func _schaduw_px(cx: float, cy: float, rx: float, ry: float) -> void:
	for y in range(maxi(0, floori(cy - ry)), mini(h, ceili(cy + ry) + 1)):
		for x in range(maxi(0, floori(cx - rx)), mini(b, ceili(cx + rx) + 1)):
			var r := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length()
			if _laag[y * b + x] == GROND and (r < 0.88 or r < 1.0 and (x + y) % 2): _kl[y * b + x] = Art._donker(_kl[y * b + x], SCHADUW)

func _plaat_erbij(naam: String, q: Art.Plaat, voet: int) -> void:
	var w := voxel(M.NUL.x, voet)
	var p := pixel(w.x, w.y)
	platen[naam] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben. `voet`: de rij waarop het staat (voor de diepte); `rij`: deze beeldjes om de beurt.
func _los(id_: String, hoeveel: int, maak: Callable, op := {}) -> void:
	if avond: return                                             # van de tweede keer telt alleen de achtergrond
	var w := voxel(M.NUL.x, op.get("voet", 300))
	var namen: Array = []
	for i in hoeveel:
		_plaat_erbij("%s#%d" % [id_, i], maak.call(i), op.get("voet", 300))
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
