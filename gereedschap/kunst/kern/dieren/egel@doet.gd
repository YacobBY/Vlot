# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/maatjes.gd"
## PUNT DOET WAT ER IN HET VERHAAL STAAT (Los): de egel van het maatje (kern/klein/maatjes.gd) met zijn oranje sjaal, op een paar beeldpunten na dezelfde als egel@punt. Alles heeft een A en een B, om en om.
##   knijpt    hij knijpt zijn neus dicht: en het ruikt (hoofdstukje 11); knijpt_praat (A en B) hij praat erbij
##   proest    hij houdt zijn poten voor zijn mond en giechelt: er staat bil (7)
##   luistert  hij ligt met zijn oor op de grond: dit spoor zegt geen au (17)
##   plat      het waait: al zijn stekels liggen plat naar achteren (15)
##   tong      hij steekt zijn tong uit (20)
const ORANJE := Color("#D26E49")
## De sjaal van egel@punt is ooit omgekleurd: deze tinten worden precies die van daar.
const TINT := {"bd6243": "c16644", "cc6b47": "d26e49", "ac5840": "ad5c3f", "934936": "904f37", "6e3927": "703b27", "643325": "643624", "d77d5b": "e07f5c", "db8b6d": "e68f6e", "7f513f": "855240", "5a2d22": "5b3121", "763e29": "7a402b", "9b4e3b": "9d5338", "7d4835": "814934"}

func _init() -> void:
	naam = "egel"
	groot = 1.04

func gegevens() -> Dictionary:
	return {"kleuren": PAL["egel"], "loop": [1.2, 0.30, 1.2], "staat": "twee", "plek": "erf",
		"eigen": {"knijptA": {}, "knijptB": {}, "knijpt_praatA": {}, "knijpt_praatB": {}, "proestA": {}, "proestB": {}, "luistertA": {}, "luistertB": {}, "platA": {}, "platB": {}, "tongA": {}, "tongB": {}},
		"ook": {"knijpt": "knijptA", "knijpt_praat": "knijpt_praatA", "proest": "proestA", "luistert": "luistertA", "plat": "platA", "tong": "tongA"}}

func plaat(h: String, rot: int) -> Art.Plaat:
	var pl := super(h, rot)
	var img: Image = pl.img
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0 and TINT.has(c.to_html(false)): img.set_pixel(x, y, Color(TINT[c.to_html(false)]))
	return pl

func houdingen() -> Array: return ["rust", "knipper"] + gegevens()["eigen"].keys()

func houding(h: String) -> Dictionary:
	var a := h.ends_with("A")
	var zit := Gasten.pose_van("zit") as Dictionary
	match h.trim_suffix("A").trim_suffix("B"):
		"knijpt": return zit.merged({"oog": 3 if a else 0, "mond": 2, "oor": "hang", "hy": 0}, true)
		"knijpt_praat": return zit.merged({"oog": 0, "mond": 3 if a else 2, "oor": "hang", "hy": 1 if a else 0}, true)
		"proest": return zit.merged({"oog": 1, "mond": 1, "oor": "perk" if a else "rust", "hy": 1 if a else -1}, true)
		"luistert": return (Gasten.pose_van("slaaptA") as Dictionary).merged({"oog": 0 if a else 1, "oor": "perk", "adem": 0 if a else 1}, true)
		"plat": return (Gasten.pose_van("rust") as Dictionary).merged({"oog": 3, "mond": 2, "oor": "hang", "hx": 0 if a else -1, "hy": 0}, true)
		"tong": return zit.merged({"oog": 1 if a else 0, "mond": 1, "oor": "perk", "hy": 0 if a else 1}, true)
	return Gasten.pose_van(h)

func vorm() -> void:
	super()
	geg = gegevens()                                    # de vorm van het maatje maakt hem leeg, en dier_bak wil hem nog lezen
	var wat := doet.trim_suffix("A").trim_suffix("B")
	for w: Dictionary in _vorm: if (w["k"] as Color).is_equal_approx(Doek.MINT): w["k"] = ORANJE
	_ruim.append(Vector3(-4.0, 20.0, 0))
	if wat in ["knijpt", "knijpt_praat", "proest"]:
		# zijn voorpoten ergens anders dan bij zitten: die twee gaan eraf en komen terug bij zijn neus of zijn mond
		_vorm = _vorm.filter(func(w: Dictionary) -> bool: return str(w["g"]) != "arm")
		_terug()
		var bek: Vector3 = _punt["bek"]
		for s: float in [-1.0, 1.0]:
			if wat != "proest" and s < 0.0:
				_staf(Vector3(0.6, 9.7, -4.0), Vector3(2.4, 7.2, -5.0), 1.35, 1.25, C["l"], "arm")
				continue
			var h := bek + (Vector3(0.9, 2.1, 1.2) if wat != "proest" else Vector3(0.7, 0.6, 0.6 + s * 1.9))
			var e := Vector3(3.4, 8.4, s * 6.2) if s > 0.0 else Vector3(5.4, 9.0, -4.6)
			_staf(Vector3(0.6, 9.9, s * 4.0), e, 1.4, 1.3, C["l"], "arm")
			_staf(e, h, 1.3, 1.25, C["l"], "arm", 0.4)
			_bol(h, Vector3(1.5, 1.4, 1.5), C["e"], "arm", 0.4)
	if wat == "tong": _stip(_punt["bek"], ["ttt", "tTt", "tTt", ".t."], {"t": Color("#F08A94"), "T": Color("#D9646F")}, Vector2i(0, 2), true)
