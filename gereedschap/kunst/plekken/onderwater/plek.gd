# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bodem van het meer. Het licht valt in strepen van boven, en midden op het zand ligt een gezonken roeiboot, met de boeg omhoog. In het gat in zijn zij woont Snoek.
## Rechts hangt een ladder aan de steiger: de weg naar boven. Verder een kist, een laars waar iemand in woont, een anker, en boven aan het water de buik van een eend.
##   diep.gd  het water en de bodem     modellen.gd  boot, kist, planten, vissen, bellen     beesten.gd  Snoek, de rivierkreeft, het anker     kwast.gd, vel.gd  penselen (ook van de andere wilde plekken)
## Standen (zet_beeld): `schat` "schat#dicht" "schat#kier" "schat#open"; `snoek` "snoek#loert" "snoek#kijkt" "snoek#hapt" "snoek#lacht"; `laars` "laars#leeg" "laars#ogen" "laars#kijkt" "laars#zwaait" "laars#zwaait2".
const Diep := preload("res://plekken/onderwater/diep.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Modellen := preload("res://plekken/onderwater/modellen.gd")
const O := Vector2i(135, 104)

const BOOT := Vector2(122, 198)
const KIST := Vector2(228, 250)
const LAARS := Vector2(226, 316)
const ANKER := Vector2(46, 280)
const LADDER := Vector2(232, 190)
const EEND := Vector2(160, 21)

static func v(px: float, py: float) -> Array: return K.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q: Array) -> Array: return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De bodem van het meer", "gebied": "wild", "geluid": "onderwater",
		"vloer": vv([[28, 300], [70, 262], [120, 250], [176, 244], [204, 214], [244, 208], [250, 226], [204, 262], [196, 300], [240, 332], [232, 348], [34, 348]]),
		"staan": {"speler": v(112, 306) + [0], "maatje": v(164, 334) + [0], "gast": v(50, 334) + [0], "snoek": v(168, 268) + [2], "trap": v(208, 218) + [2]},
		"eigen_zit": ["trap"],
		"uitgangen": [{"id": "omhoog", "naar": "", "vlak": [202, 60, 66, 130], "loop": v(212, 216), "richting": "achter"}],
		"grapjes": [
			{"id": "snoek", "ding": "snoek", "vlak": [128, 176, 64, 52], "geluid": "hap", "doet": b_("snoek", [["kijkt", 500], ["hapt", 260], ["kijkt", 160], ["hapt", 260], ["kijkt", 500], ["loert", 100]]), "derde": b_("snoek", [["kijkt", 400], ["lacht", 1300], ["loert", 100]])},
			{"id": "schat", "ding": "schat", "geluid": "kist", "doet": b_("schat", [["kier", 420]]) + [{"deeltjes": "druppel"}] + b_("schat", [["open", 1500]]) + [{"deeltjes": "ster"}] + b_("schat", [["kier", 200], ["dicht", 100]])},
			{"id": "laars", "ding": "laars", "vlak": [204, 276, 44, 46], "geluid": "plop", "doet": b_("laars", [["ogen", 500], ["kijkt", 420], ["zwaait", 220], ["zwaait2", 220], ["zwaait", 220], ["zwaait2", 220], ["kijkt", 360], ["ogen", 300], ["leeg", 100]])},
			{"id": "eend", "ding": "eend", "vlak": [130, 2, 60, 50], "geluid": "eend_kwak", "doet": b_("eend", [["kop", 1300]]) + [{"deeltjes": "druppel"}] + b_("eend", [["A", 100]])},
			{"id": "vissen", "ding": "vissen", "geluid": "bubbel", "doet": [{"schuif": [30, -8], "ms": 420}, {"schuif": [26, 6], "ms": 420}, {"wacht": 300}, {"terug": true}]},
			{"id": "anker", "ding": "anker", "geluid": "klonk", "doet": [{"schud": 2}, {"deeltjes": "stof"}]},
			{"id": "haak", "ding": "haak", "vlak": [6, 66, 44, 56], "geluid": "giechel", "doet": [{"schud": 2}, {"wacht": 160}, {"hop": 8}, {"hop": 4}]}],
		"verstop": [plekje("bij_anker", 74, 282), plekje("bij_kist", 190, 256), plekje("bij_laars", 196, 322), plekje("vooraan", 60, 334), plekje("onder_ladder", 236, 220)],
	}

# ------------------------------------------------------------------ bouwen

func los(ding_id: String, naam: String, q: Vector2, beelden := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beelden, {"als": ding_id, "blok": false}.merged(op, true))

## Een ding met eigen namen voor zijn beeldjes: {naam: instellingen}; het eerste staat er.
func standen(ding_id: String, model: String, q: Vector2, beelden: Dictionary, op := {}) -> void:
	for n: String in beelden: beeldje("%s#%s" % [ding_id, n], model, beelden[n])
	var w := v(q.x, q.y)
	var eerste := "%s#%s" % [ding_id, beelden.keys()[0]]
	dingen.append({"id": ding_id, "plaat": eerste, "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [eerste], "ms": op.get("ms", 200), "lus": false})

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Diep.water(x, y - BOVEN))
	# de palen en de ladder gaan door tot aan het water, en daarboven is de onderkant van de steiger
	var pl := _nat(_plaat("ladder_", {"hoog": int(LADDER.y) + BOVEN}), Vector2i(int(LADDER.x), int(LADDER.y)))
	_plak(pl.img, int(LADDER.x) + pl.dx, int(LADDER.y) + BOVEN + pl.dy, SPUL)
	for y in 44:
		for x in range(188, b):
			if x > 190 + y * 0.10: punt(x, y, Color("#3F7C88") if posmod(y, 11) == 0 else Color("#4C8D95") if y < 41 else Color("#2F6678"))
	for y in range(44, BOVEN): punt(28, y, Color("#BFE9EA"))

func bouw() -> void:
	maat(270, 360, O)
	for y in 176: for x in b: punt(x, y, Diep.water(x, y))
	Diep.schimmen(self)
	grond("eigen/bodem", Diep.EIND, {"golf": 2.0})
	strooi(["steen_a", "steen_b", "kiezel"], overal(), 40, {"zaad": 3})
	strooi(["mossel", "slakje"], overal(), 11, {"zaad": 8})
	strooi(["sprietje"], overal(), 26, {"zaad": 5, "groep": 3})
	na_grond(_schaduwen)
	na_grond(_bodemlicht)
	# --- ver weg en boven
	los("vissen", "vissen", Vector2(84, 108), 4, {"ver": true, "ms": 210})
	vast("pompeblad", Vector2(0, 0), {"ver": true})
	for d: String in ["A", "B", "kop"]: beeldje("eend#" + d, "eend_", {"doet": d})
	standen("eend", "eend_", EEND, {"A": {"doet": "A"}, "B": {"doet": "B"}, "kop": {"doet": "kop"}}, {"ver": true})
	dingen[-1].merge({"beeld": ["eend#A", "eend#B"], "lus": true, "ms": 420}, true)
	# --- de steiger met de ladder
	vast("ladder_", LADDER, {"los": true, "p": {"hoog": 200}, "blok": false})
	los("plant_ver", "linten", Vector2(206, 170), 4, {"ms": 300, "p": {"hoog": 92, "breed": 70, "stelen": [[-16, 54, 3.4, -4, 5], [-8, 78, 4.0, 5, 5], [1, 66, 3.6, -6, 4], [9, 44, 3.2, 6, 5]]}})
	# --- de boot
	vast("wrak", BOOT, {"los": true, "schaduw": true})
	los("zand_boot", "zandje", BOOT + Vector2(-50, 41), 1, {"d": 40, "p": {"rx": 46.0, "ry": 10.0, "wx": int(BOOT.x) - 50, "wy": int(BOOT.y) + 41}})
	var gat := BOOT + Modellen.gat_px()
	standen("snoek", "snoek_", gat, {"loert": {"doet": "loert"}, "kijkt": {"doet": "kijkt"}, "hapt": {"doet": "hapt"}, "lacht": {"doet": "lacht"}}, {"d": 40})
	los("bellen", "bellen", gat + Vector2(26, -6), 4, {"ms": 240, "d": 60, "p": {"hoog": 150, "n": 6}})
	# --- links
	los("plant_links", "linten", Vector2(22, 232), 4, {"ms": 280, "p": {"hoog": 150, "breed": 100, "stelen": [[-20, 92, 5.4, -6, 5], [-9, 136, 6.0, 10, 4], [0, 108, 5.2, -8, 5], [10, 122, 5.6, 9, 4], [19, 74, 4.6, 8, 5]]}})
	standen("anker", "anker_", ANKER, {"0": {}})
	los("pest_links", "waterpest", Vector2(8, 262), 4, {"ms": 300, "p": {"zaad": 2}})
	# --- rechts
	standen("schat", "schat", KIST, {"dicht": {"stand": "dicht"}, "kier": {"stand": "kier"}, "open": {"stand": "open"}})
	los("pest_rechts", "waterpest", Vector2(256, 262), 4, {"ms": 320, "p": {"zaad": 5}})
	standen("laars", "laars_", LAARS, {"leeg": {"doet": "leeg"}, "ogen": {"doet": "ogen"}, "kijkt": {"doet": "kijkt"}, "zwaait": {"doet": "zwaait"}, "zwaait2": {"doet": "zwaait2"}})
	los("haak", "haak_", Vector2(28, 92), 4, {"ver": true, "ms": 300, "p": {"hoog": 96}})
	for q: Array in [[KIST, 9], [LAARS, 5], [ANKER, 7]]:                # daar loop je omheen
		var w := voxel(q[0].x, q[0].y)
		blok.append([w.x - q[1], w.y - q[1], w.x + q[1], w.y + q[1]])
	_maak_nat()
	_licht()
	vooraan("linten", 6, 372, {"hoog": 110, "breed": 90, "donker": 2.0, "zwaai": 4.0, "stelen": [[-10, 58, 6.4, -4, 5], [0, 84, 7.0, 6, 5], [11, 50, 6.0, 8, 6], [21, 30, 5.0, 8, 6]]})
	vooraan("linten", 262, 374, {"hoog": 110, "breed": 90, "donker": 2.0, "zwaai": 4.0, "stelen": [[-18, 26, 5.0, -8, 6], [-9, 44, 6.0, -6, 6], [0, 66, 6.6, 5, 5], [10, 52, 6.0, 6, 5]]})

## Alles wat los staat krijgt ook de kleur van het water.
func _maak_nat() -> void:
	for d in dingen:
		if d.id in ["bellen", "licht", "zand_boot"]: continue
		var w := pixel(d.x, d.z, d.y)
		for n: String in platen.keys():
			if n.begins_with(d.id + "#") or n == d.id: platen[n] = _nat(platen[n], w)

func _nat(pl: Art.Plaat, w: Vector2i) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a < 1.0 or _gloeit(c): continue
		img.set_pixel(x, y, Diep.nat(c, w.x + pl.dx + x, w.y + pl.dy + y))
	return Art.Plaat.new(img, pl.dx, pl.dy)

static func _gloeit(c: Color) -> bool: return c.r > 0.97 and c.g > 0.78 and c.b < 0.72 and c.b > 0.42

func naar_voren(vloer: Array, avond_ = null) -> void:
	var al := platen.keys()
	super(vloer, avond_)
	for d in dingen: if d.id.begins_with("vast_") and not d.plaat in al: platen[d.plaat] = _nat(platen[d.plaat], pixel(d.x, d.z, d.y))

func maak_af() -> Image:
	super()
	for i in b * h: if _laag[i] == SPUL: _kl[i] = Art.rgb(Diep.nat(Color.hex((_kl[i] << 8) | 255), i % b, i / b))
	return _naar_image()

## Zachte schaduwen onder wat geen voxels is.
func _schaduwen() -> void:
	for q: Array in [[ANKER.x - 8, ANKER.y, 26, 9], [LAARS.x - 5, LAARS.y, 20, 8], [KIST.x - 7, KIST.y + 2, 36, 13], [22, 232, 26, 8], [LADDER.x - 8, LADDER.y - 2, 34, 8], [8, 262, 22, 7], [256, 262, 22, 7]]: _vlek(q[0], q[1], q[2], q[3])

func _vlek(mx: float, my: float, rx: float, ry: float) -> void:
	for y in range(int(my - ry) - 1, int(my + ry) + 2):
		for x in range(int(mx - rx) - 1, int(mx + rx) + 2):
			var d := Vector2((x + 0.5 - mx) / rx, (y + 0.5 - my) / ry).length() + (Ruis.vlek(x, y * 2.0, 6.0, 3) - 0.5) * 0.3
			if d < 1.0: punt(x, y, Color("#3F6C86"), 0.34 if d < 0.72 else 0.20)

## Het net van licht dat over de bodem danst, een keer stil in de achtergrond.
func _bodemlicht() -> void:
	for y in range(190, h):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var s := _net(x, y, 0.0)
			if s > 0.0: punt(x, y, Color("#FFFDE6"), s * 0.40)

static func _net(x: int, y: int, fase: float) -> float:
	var l := 1.0 - Vector2((x - 150.0) / 132.0, (y - 262.0) / 84.0).length()
	if l <= 0.0: return 0.0
	var ver := 1.0 + (y - 262.0) / 300.0
	var u := x / (25.0 * ver) + (Ruis.vlek(x, y * 2.0, 17.0, 5) - 0.5) * 0.9
	var w := y / (11.5 * ver) + (Ruis.vlek(x, y * 2.0, 15.0, 6) - 0.5) * 0.8
	var n := K.net(u, w, 31, fase)
	var dik := 0.05 + 0.07 * minf(1.0, l * 1.6)
	if Ruis.vlek(x, y * 2.0, 24.0, 13) < 0.36: dik *= 0.4
	return 1.0 if n < dik else (0.5 if n < dik * 1.9 and (x + y) % 2 == 0 else 0.0)

## Strepen licht van boven, over alles heen, in vier beeldjes die zachtjes wiegen.
func _licht() -> void:
	var namen: Array = []
	for k in 4:
		var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in b:
				var q := Vector2(x, y) - Diep.ZON
				var hoek := atan2(-q.x, q.y)
				if hoek < -0.42 or hoek > 1.02: continue
				var s := 0.0
				for i in 5:
					var m: float = [-0.13, 0.10, 0.31, 0.54, 0.79][i] + 0.018 * sin(TAU * (k / 4.0 + i * 0.37))
					var half: float = [0.045, 0.062, 0.038, 0.070, 0.042][i] * (1.0 + 0.16 * cos(TAU * (k / 4.0 + i * 0.61)))
					var sterk := 0.75 + 0.25 * sin(TAU * (k / 4.0 + i * 0.23))
					var af := absf(hoek - m) / half
					if af < 1.0: s = maxf(s, sterk * (1.0 if af < 0.55 else 0.6))
				if s <= 0.0: continue
				var eind := clampf(1.25 - q.length() / 380.0, 0.0, 1.0) * clampf((y + 20.0) / 50.0, 0.3, 1.0)
				var t := floorf(s * eind * 4.0 + (0.5 if (x + y) % 2 else 0.0)) / 4.0
				if t > 0.0: img.set_pixel(x, y, Color(Color("#FDFFE4"), 0.30 * t))
		var n := "licht#%d" % k
		platen[n] = Art.Plaat.new(img, -o.x, -o.y)
		namen.append(n)
	dingen.append({"id": "licht", "plaat": namen[0], "x": 0, "z": 0, "y": 0, "d": 900, "ver": false, "beeld": namen, "ms": 420, "lus": true})
