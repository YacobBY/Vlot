# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Punt die zijn kleur kwijt is (Los, zomer, hoofdstukje 19 en 20), en hem in vier stappen terugkrijgt. `bak.sh los_punt` -> beeld/dieren/egel@grijs0.png t/m egel@grijs3.png, en dezelfde namen in beeld/portretten/.
##   egel@grijs0  alles grijs, alleen zijn sjaal heeft kleur      egel@grijs1  zijn neus (E)      egel@grijs2  ook zijn stekels (G)      egel@grijs3  ook zijn buik (E)      en met zijn poten (L) is hij weer egel@punt
## Uitgerekend uit het vel van egel@punt: verandert dat, bak dit dan opnieuw. Alleen de houdingen die hij dan nodig heeft.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "zit", "schrikA", "schrikB", "juichA", "juichB", "wuifA", "wuifB", "lig", "loopA", "loopM", "loopB"]
const OOK := {"praat": "praatA", "juich": "juichA", "schrik": "schrikA", "wuif": "wuifA"}

enum {SJAAL, OOG, STEKEL, BUIK, POOT}

static func _soort(c: Color) -> int:
	if c.v > 0.97 and c.s < 0.02: return OOG
	var h := c.h * 360.0
	if c.s > 0.48 and h < 24.0 and c.r > 0.40: return SJAAL
	if h > 80.0 and h < 230.0: return SJAAL
	if c.v < 0.34: return OOG
	if c.v > 0.74 and (h < 16.0 or h > 340.0) and c.s > 0.17: return POOT
	if c.v > 0.80 and c.s < 0.26: return BUIK
	return STEKEL

static func _grijs(c: Color) -> Color:
	var l := c.r * 0.30 + c.g * 0.59 + c.b * 0.11
	l = lerpf(l, 0.72, 0.18)
	return Color(l * 0.985, l * 0.985, l * 1.03, c.a)

const NEUS := ["#634a43", "#6b5147", "#7d645b", "#8b756d", "#5a4240"]      ## die vijf bruinen heeft alleen zijn neus
static func _neus(c: Color) -> bool:
	for k: String in NEUS:
		var n := Color(k)
		if absf(c.r - n.r) + absf(c.g - n.g) + absf(c.b - n.b) < 0.02: return true
	return false

## `straal` boven 0: de neus is alles wat bruin is rond dat punt (portret); anders gaat het op zijn kleur.
static func _verf(img: Image, stap: int, neus: Vector2, straal: float) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a == 0.0: continue
		var s := _soort(c)
		var bij := _neus(c) if straal <= 0.0 else Vector2(x + 0.5, y + 0.5).distance_to(neus) < straal and s in [STEKEL, OOG]
		if s == SJAAL or (s == OOG and not bij): continue
		if bij and stap >= 1: continue
		if s == STEKEL and not bij and stap >= 2: continue
		if s in [BUIK] and stap >= 3: continue
		uit.set_pixel(x, y, _grijs(c))
	return uit

static func bak(uit: String) -> void:
	for map: String in ["dieren", "portretten"]:
		DirAccess.make_dir_recursive_absolute(uit + "/" + map)
		var pad := Basis_.map_() + "beeld/%s/egel@punt" % map
		var js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))
		var bron := Image.load_from_file(pad + ".png")
		bron.convert(Image.FORMAT_RGBA8)
		for stap in 4:
			var id := "egel@grijs%d" % stap
			var platen := {}
			var anker := {}
			for n: String in js["platen"]:
				var d := n.split("/")
				if map == "dieren" and not (d[1] in HEEFT): continue
				var q: Dictionary = js["platen"][n]
				var img := bron.get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
				var neus := Vector2(44, 69)
				platen["%s/%s/%s" % [id, d[1], d[2]]] = Art.Plaat.new(_verf(img, stap, neus, 5.6 if map == "portretten" else 0.0), q["dx"], q["dy"])
			var at := Teken.atlas(platen)
			var namen: Dictionary = at[1]
			var erbij := {}
			if map == "dieren":
				for n: String in OOK: for r in 4:
					if namen.has("%s/%s/%d" % [id, OOK[n], r]): namen["%s/%s/%d" % [id, n, r]] = namen["%s/%s/%d" % [id, OOK[n], r]]
				for n: String in js["anker"]: if n.get_slice("/", 1) in HEEFT: anker[id + "/" + n.get_slice("/", 1)] = js["anker"][n]
				erbij = {"rollen": {id: {"dier": "egel", "pak": "", "loop": js["rollen"].values()[0]["loop"]}}, "anker": anker}
			Teken.bewaar(at[0], "%s/%s/%s.png" % [uit, map, id])
			load("res://kern/bak.gd")._schrijf("%s/%s/%s.json" % [uit, map, id], erbij.merged({"platen": namen}))
