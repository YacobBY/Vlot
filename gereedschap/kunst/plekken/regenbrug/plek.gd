# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De brug van vijftig jaar geleden, in een regennacht. Een oude stenen brug loopt schuin door het beeld; midden op de verre leuning brandt een lantaarn, onder de boog staat zwart water, en heel ver weg
## rijdt de laatste tram. Het is hier altijd nacht: achter.png en avond.png zijn hetzelfde, en de losse dingen zijn al nachtkleurig. Zet de plek in het spel op avond, dan krijgen ook de dieren het licht van de lamp.
## Standen: `lantaarn#aan` en `lantaarn#uit` (met de lamp gaat ook zijn licht op de stenen uit: die plaat neemt de donkere straat mee; zet dan ook `jas#donker`, `dagboek#donker` en `kikker#donker`). `tramlicht#0` tot `#2`: de tram rijdt weg, daarna `niets`.
## De jas is rood, zoals die van schildpad@rood; `jas_blauw#0`, `#1` en `#donker` is die van zijn broer.
const Weer := preload("res://plekken/gracht/weer.gd")
const Gev := preload("res://plekken/gracht/gevels.gd")
const Tex := preload("res://plekken/regenbrug/texturen.gd")

const O := Vector2i(135, 110)
const EINDER := 116
const X0 := 50                      ## de verre kant van de brug
const X1 := Tex.X1                  ## de kant waar je de boog ziet
const DIEP := Tex.DIEP
const PIJLER := 52                  ## hier staat de lantaarn, langs z
const LAMP := Vector3(X0 - 2, 12 + 33, PIJLER)

var lamp_aan := true
var _proef := false

func gegevens() -> Dictionary:
	return {
		"naam": "De regenbrug", "gebied": "monding", "geluid": "regen", "grond": "steen", "avond": true, "vloer_op_water": true,
		"vloer": [[56, 16], [86, 16], [86, 128], [56, 128]],
		# het maatje is Enzo: hij hangt aan de arm van de lantaarn (zijn poten zitten 56 pixels boven zijn voetpunt); `naast` is voor iemand die loopt
		"staan": {"speler": [76, 90, 2], "maatje": [40, 54, 0], "gast": [70, 46, 3], "naast": [68, 112, 0], "broer": [60, 62, 0], "leuning": [60, 90, 2]},
		"eigen_zit": ["maatje", "broer", "leuning", "naast"],
		"uitgangen": [
			{"id": "gracht", "naar": "gracht", "vlak": [234, 150, 36, 62], "loop": [68, 20], "richting": "rechts"},
			{"id": "links", "naar": "", "vlak": [0, 262, 36, 62], "loop": [64, 124], "richting": "links"}],
		"grapjes": [
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [106, 88, 44, 90], "geluid": "zoem", "doet": [{"beeld": "lantaarn#uit", "ms": 90}, {"beeld": "lantaarn#aan", "ms": 120}, {"beeld": "lantaarn#uit", "ms": 160}, {"beeld": "lantaarn#aan", "ms": 60}, {"beeld": "lantaarn#uit", "ms": 420}, {"beeld": "lantaarn#aan", "ms": 100}]},
			{"id": "tram", "ding": "tramlicht", "vlak": [14, 92, 76, 40], "geluid": "belletje", "doet": [{"beeld": "tramlicht#1", "ms": 700}, {"beeld": "tramlicht#2", "ms": 700}, {"beeld": "niets", "ms": 1400}, {"beeld": "tramlicht#0", "ms": 100}]},
			{"id": "jas", "ding": "jas", "geluid": "druppel", "doet": [{"beeld": "jas#1", "ms": 260}, {"beeld": "jas#0", "ms": 260}, {"beeld": "jas#1", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "jas#0", "ms": 100}]},
			{"id": "dagboek", "ding": "dagboek", "vlak": [152, 156, 38, 36], "geluid": "ritsel", "doet": [{"beeld": "dagboek#1", "ms": 360}, {"beeld": "dagboek#2", "ms": 260}, {"beeld": "dagboek#1", "ms": 700}, {"geluid": "klap"}, {"beeld": "dagboek#0", "ms": 100}]},
			{"id": "raam", "ding": "raampje", "vlak": [196, 60, 38, 44], "geluid": "klik", "doet": [{"beeld": "raampje#1", "ms": 600}, {"beeld": "raampje#2", "ms": 1400}, {"beeld": "raampje#1", "ms": 300}, {"beeld": "raampje#0", "ms": 100}]},
			{"id": "kikker", "ding": "kikker", "vlak": [165, 228, 38, 36], "geluid": "kwaak", "doet": [{"beeld": "kikker#kwaak", "ms": 420}, {"beeld": "kikker#rust", "ms": 260}, {"beeld": "kikker#kwaak", "ms": 420}, {"beeld": "kikker#knipper", "ms": 200}, {"beeld": "kikker#rust", "ms": 100}]}],
		"verstop": [
			{"id": "onder_de_lamp", "x": 58, "z": 50, "y": 0, "achter": ""},
			{"id": "onder_de_jas", "x": 58, "z": 76, "y": 0, "achter": ""},
			{"id": "bij_de_plas", "x": 80, "z": 70, "y": 0, "achter": ""},
			{"id": "aan_het_eind", "x": 74, "z": 24, "y": 0, "achter": ""},
			{"id": "vooraan", "x": 80, "z": 116, "y": 0, "achter": ""}],
	}

const WOLK := [Color("#161B36"), Color("#1B213F"), Color("#212848"), Color("#293153"), Color("#333C60"), Color("#3F496E"), Color("#4E587C"), Color("#5E688A")]

## Een laag, zwaar wolkendek: liggende banken, naar de einder toe lichter door de stad eronder. y onder nul is boven het beeld.
static func _dek(x: int, y: int) -> Color:
	var t := 1.0 + 4.3 * pow(clampf((y + 120.0) / (EINDER + 120.0), 0.0, 1.0), 2.4)
	var schaal := 1.0 + 1.4 * clampf((EINDER - y) / 200.0, 0.0, 1.0)            # boven je zijn ze groter
	t += (Ruis.wolk((x + y * 0.35) / schaal, y * 2.7 / schaal, 44.0, 5) - 0.5) * 4.6
	t += (Ruis.vlek((x - y * 0.2) / schaal, y * 3.6 / schaal, 13.0, 8) - 0.5) * 1.1
	var heel := floori(t)
	if t - heel > 0.80 and (x + y) % 2 == 0: heel += 1
	return WOLK[clampi(heel, 0, 7)]

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, _dek(x, y - BOVEN))

func bouw() -> void:
	avond = true                                                         # hier is het altijd nacht
	Gev.slaapt = true
	maat(270, 360, O)
	tint = Vector3(0.38, 0.44, 0.68)
	lucht(Weer.NACHT, EINDER + 3, {"avond": Weer.NACHT})
	for y in range(0, EINDER + 3): for x in b: punt(x, y, _dek(x, y))
	_stad()
	# --- het water, de brug en de kade rechts
	grond("eigen/keien", EINDER + 1 - DIEP, {"zij": "eigen/brugmuur"})
	var dek := vak(X0 - 3.5, -90, X1 - 0.5, 400)
	var kade := vak(8.5, -90, X0, -7.5)
	water(zonder(overal(), samen(dek, kade)), {"soort": "eigen/water", "diep": DIEP, "oever": ""})
	var km := _stof("eigen/kademuur")
	_elke(kade, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void: _zy[i] = km)
	for x0: int in [X0, X1 - 12]: vlak(vak(x0, -90, x0 + 8, 400), "eigen/platen")
	for q: Array in [[74, 64, 9, 6], [66, 100, 6, 8], [84, 30, 6, 5]]: vlak(ovaal(q[0], q[1], q[2], q[3]).ruw(2.0), "eigen/plas")
	na_grond(_water_ver)
	zet("huis", 13, -16, {"los": false, "schaduw": false, "spiegel": false, "p": {"breed": 24, "hoog": 40, "top": "klok", "muur": Gev.ROOD_STEEN, "dak": Gev.LEI, "luik": Gev.GROEN, "nacht": true, "zaad": 3}})
	zet("huis", 37, -16, {"los": false, "schaduw": false, "spiegel": false, "p": {"breed": 22, "hoog": 46, "top": "trap", "muur": Gev.OKER_STEEN, "dak": Gev.LEI, "luik": Gev.BORDEAUX, "nacht": true, "zaad": 5, "schoorsteen": true}})
	zet("leuning", X0 - 4, -36, {"los": false, "blok": false, "schaduw": false, "p": {"lang": 190, "eerste": 88}, "spiegel": false})
	zet("leuning", X1 - 4, -36, {"los": false, "blok": false, "schaduw": false, "p": {"lang": 190, "eerste": 88}, "spiegel": false})
	# --- het licht
	if lamp_aan:
		lichtje(LAMP.x, LAMP.z, LAMP.y, 74)
		lichtje(X0 + 12, PIJLER + 8, 0, 112)
	# --- wat los is
	_los_ding("lantaarn", "lantaarn#aan", LAMP.x, LAMP.z, {"y": 12, "d": -80})
	beeldje("lantaarn#aan", "lantaarnkop", {"aan": true})
	beeldje("lantaarn#uit", "lantaarnkop", {"aan": false})
	for k in 2:
		beeldje("jas#%d" % k, "jas", {"beeld": k})
		beeldje("jas_blauw#%d" % k, "jas", {"beeld": k, "kleur": "blauw"})
	_los_ding("jas", "jas#0", X0 - 3, 76, {"y": 10, "d": 2})
	for k in 3: beeldje("dagboek#%d" % k, "dagboek", {"beeld": k})
	_los_ding("dagboek", "dagboek#0", X0 - 3, 33, {"y": 10, "d": 2})
	for d: String in ["rust", "kwaak", "knipper"]: beeldje("kikker#" + d, "kikker", {"doet": d})
	_los_ding("kikker", "kikker#rust", X1 - 2, 70, {"y": 10, "d": 2})
	for k in 3: beeldje("raampje#%d" % k, "raampje", {"beeld": k, "zonder_rand": true})
	_los_ding("raampje", "raampje#0", 13 + 10, -15, {"y": 28, "ver": true})
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	_nacht_dingen()
	# --- het weer, en de tram: die zijn al in nachtkleuren getekend
	var m := voxel(0, 98)
	for k in 2: beeldje("mist#%d" % k, "mist", {"beeld": k})
	_los_ding("mist", "mist#0", m.x, m.y, {"ver": true})
	var t := voxel(22, EINDER + 1)
	for k in 3: beeldje("tramlicht#%d" % k, "tram", {"beeld": k})
	_los_ding("tramlicht", "tramlicht#0", t.x, t.y, {"ver": true})
	var r := voxel(0, 0)
	_los_ding("regen", "regen#0", r.x, r.y, {"d": 900})
	dingen[-1].merge({"beeld": ["regen#0", "regen#1", "regen#2", "regen#3"], "ms": 110, "lus": true}, true)
	for k in 4: beeldje("regen#%d" % k, "regen", {"beeld": k})
	for d in dingen: d["avond"] = d.beeld[0]                              # al nachtkleurig: het spel kleurt ze niet nog eens

func _los_ding(id_: String, plaat: String, x: float, z: float, op := {}) -> void:
	dingen.append({"id": id_, "plaat": plaat, "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [plaat], "ms": 0, "lus": false})

## Geef alle platen tot nu toe hun nachtkleur, met het licht van de lamp erop.
func _nacht_dingen() -> void:
	for d in dingen:
		for naam: String in platen.keys():
			if not (naam.begins_with(d.id + "#") or d.id == "jas" and naam.begins_with("jas_blauw#")): continue
			var gewoon: Art.Plaat = platen[naam]
			platen[naam] = nachtplaat(gewoon, pixel(d.x, d.z, d.y))
			if d.id in ["jas", "dagboek", "kikker"] and (naam == d.beeld[0] or naam == "jas_blauw#0"):      # hoe hij eruitziet als de lamp uit is: "jas#donker"
				var l := lichtjes
				lichtjes = []
				platen[naam.split("#")[0] + "#donker"] = nachtplaat(gewoon, pixel(d.x, d.z, d.y))
				lichtjes = l

# ------------------------------------------------------------------ ver weg

## De stad aan de overkant: twee rijen daken in het donker, hier en daar een raam of een lantaarn.
func _stad() -> void:
	for rij in 2:
		var kl: Color = [Color("#2C3459"), Color("#20274A")][rij]
		var rand: Color = [Color("#3A4369"), Color("#2C345A")][rij]
		var x := -6 - rij * 7
		var i := 0
		while x < 270:
			var hh := Ruis.heel(i, rij, 12)
			var br := 13 + hh % 9
			var hoog := ([21, 11][rij] as int) + (hh >> 5) % 9
			var soort := (hh >> 9) % 4
			for px in range(x, x + br):
				var r := mini(px - x, x + br - 1 - px)
				var top := hoog
				match soort:
					0: top += mini(r, br / 2)
					1: top += mini(r / 3, 2) * 3
					2: top += roundi(6.0 * sqrt(clampf(r / (br * 0.42), 0.0, 1.0)))
					3: top += 2 if r > 1 else 0
				for y in top:
					punt(px, EINDER + 2 - y, rand if y >= top - 1 or px == x + br - 1 else kl)
			if soort != 1: for y in 6: for a in 2: punt(x + br - 5 + a, EINDER + 2 - hoog - 3 - y, kl)
			for a in 3:
				var w := Ruis.heel(i * 5 + a, rij, 31)
				if w % 9 == 0: for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: punt(x + 3 + a * 4 + q.x, EINDER - 5 - (w >> 4) % 3 * 5 + q.y, Palet.LICHT_D if q.y else Palet.LICHT)
			x += br
			i += 1
	for y in 46:                                                         # een kerktoren
		var half := 4.0 if y < 32 else 4.0 * (1.0 - (y - 32) / 14.0)
		for x in range(-4, 5): if absf(x) <= half: punt(170 + x, EINDER + 2 - y, Color("#20274A") if x < 3 else Color("#323B63"))
	for a in 2: for c in 2: punt(169 + a, EINDER - 25 + c, Palet.LICHT_D)
	for x in range(0, 270): punt(x, EINDER + 1, Color("#353D63"))              # de kade
	for x in range(0, 270): punt(x, EINDER + 2, Color("#1A2040"))
	for x: int in LAMPJES:
		for y in range(3, 9): punt(x, EINDER - y + 2, Color("#4A5378"))
		punt(x, EINDER - 7, Palet.LICHT)
		punt(x, EINDER - 8, Palet.LICHT_D)

const LAMPJES := [8, 76, 104, 150, 196]

## Op het verre water liggen de streepjes van de straatlantaarns daar.
func _water_ver() -> void:
	for x0: int in LAMPJES:
		for y in range(EINDER + 4, EINDER + 40, 2):
			var t := float(y - EINDER) / 40.0
			if Ruis.punt(x0, y, 6) < 0.25 + t * 0.55: continue
			var x := x0 + int(Ruis.punt(x0, y, 7) * 3.0) - 1
			for a in 1 + int(t * 3.0): if _laag[y * b + clampi(x + a, 0, b - 1)] == WATER: punt(x + a, y, Palet.LICHT_D if t < 0.4 else Palet.VUUR)

# ------------------------------------------------------------------ de lamp

## Zoals in plekbouw.gd, maar op het water schijnt de lamp niet: daar hangt alleen zijn gloed boven, en die zit in de plaat van de lantaarn.
func _maak_avond() -> void:
	var l := lichtjes
	lichtjes = []
	for i in b * h: if _laag[i] == WATER: _kl[i] = _avondkleur(_kl[i], i % b, i / b)
	lichtjes = l
	for i in b * h: if _laag[i] != LUCHT and _laag[i] != WATER: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

func maak_af() -> Image:
	var img: Image = super()
	if lamp_aan:
		_weerschijn()
		img = _naar_image()
	if _proef or not lamp_aan: return img
	# dezelfde brug zonder lamp: waar die anders is, hoort dat bij de plaat van de lantaarn die uit is
	var q = get_script().new()
	q.id = id
	q.map = map
	q._proef = true
	q.lamp_aan = false
	q.bouw()
	var donker: Image = q.maak_af()
	var vak_ := Rect2i()
	for y in h:
		for x in b:
			if img.get_pixel(x, y) != donker.get_pixel(x, y): vak_ = Rect2i(x, y, 1, 1) if vak_.size == Vector2i.ZERO else vak_.merge(Rect2i(x, y, 1, 1))
	var voet := pixel(LAMP.x, LAMP.z, 12)
	var uit: Art.Plaat = q.platen["lantaarn#uit"]
	vak_ = vak_.merge(Rect2i(voet + Vector2i(uit.dx, uit.dy), uit.img.get_size()))
	var lap := Image.create_empty(vak_.size.x, vak_.size.y, false, Image.FORMAT_RGBA8)
	for y in vak_.size.y:
		for x in vak_.size.x:
			var c := donker.get_pixel(vak_.position.x + x, vak_.position.y + y)
			if img.get_pixel(vak_.position.x + x, vak_.position.y + y) != c: lap.set_pixel(x, y, c)
	lap.blend_rect(uit.img, Rect2i(Vector2i.ZERO, uit.img.get_size()), voet + Vector2i(uit.dx, uit.dy) - vak_.position)
	platen["lantaarn#uit"] = Art.Plaat.new(lap, vak_.position.x - voet.x, vak_.position.y - voet.y)
	platen["lantaarn#aan"] = _met_gloed(platen["lantaarn#aan"])
	return img

## De gloed om de lamp in de natte lucht: half doorzichtig, in trapjes, achter de lantaarn.
func _met_gloed(kop: Art.Plaat) -> Art.Plaat:
	const R := 74
	var m := pixel(LAMP.x, LAMP.z, LAMP.y)
	var voet := pixel(LAMP.x, LAMP.z, 12)
	var img := Image.create_empty(R * 2 + 1, 150, false, Image.FORMAT_RGBA8)
	for y in 150:
		for x in R * 2 + 1:
			var px := m.x - R + x
			var py := m.y - R + y
			var d := Vector2(x - R, y - R).length() / 72.0
			if d >= 1.0 or px < 0 or py < 0 or px >= b or py >= h: continue
			if _laag[py * b + px] in [GROND, SPUL] and d > 0.30: continue
			var t := ceilf((1.0 - d) * 6.0 + ((px + py) % 2) * 0.45 - 0.2) / 6.0
			if t > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, snappedf(0.52 * t * t, 0.01)))
	img.blend_rect(kop.img, Rect2i(Vector2i.ZERO, kop.img.get_size()), voet + Vector2i(kop.dx, kop.dy) - m + Vector2i(R, R))
	return Art.Plaat.new(img, m.x - R - voet.x, m.y - R - voet.y)

## Zijn weerschijn op de natte keien.
func _weerschijn() -> void:
	var m := pixel(LAMP.x, LAMP.z, LAMP.y)
	for y in range(m.y + 92, m.y + 176):
		var s := float(y - m.y - 92) / 84.0
		var half := 5.0 + s * 12.0
		for x in range(m.x - 26, m.x + 40):
			var d := absf(x - m.x - 6.0 - s * 6.0) / half
			if d > 1.0 or _laag[y * b + clampi(x, 0, b - 1)] != GROND: continue
			if Ruis.punt(x / 3, y / 2, 15) < 0.30 + d * 0.45 + s * 0.42: continue
			punt(x, y, Palet.LICHT if s < 0.45 and d < 0.5 else Palet.LICHT_D, 0.85 if s < 0.5 else 0.5)
