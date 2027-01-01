# SPDX-License-Identifier: GPL-3.0-or-later
class_name Mondje
extends RefCounted
## De mond die bij een klank hoort, zoals groep 2 hem in de spiegel ziet: de lippen dicht bij mmm, een tuitje bij oe, de tanden op elkaar bij sss. Elke klank heeft altijd dezelfde mond en dezelfde kleur;
## een letter staat er nooit. De plaatjes worden getekend, niet geladen:  Mondje.plaat("oe", 3) = de mond in stand 3 van 0 (rust) tot STAPPEN - 1 (klinkt).   Mondje.kleur("oe")

const STAPPEN := 4
const GROOT := 1.55                     ## een kind van vijf moet het zien: de mond vult de halve bol
const B := 51                           ## kunstpixels breed
const H := 39
const VEL := "res://beeld/mondjes.png"
const LIP := Color("d9607b")
const LIP_LICHT := Color("f08ba0")
const LIP_DONKER := Color("9c3a55")
const DIEP := Color("4a1f30")
const TAND := Color("fffaf2")
const TAND_DOF := Color("e3d6da")
const TONG := Color("f2909f")
const TONG_DONKER := Color("cf6a7f")

## klank -> [half zo breed en half zo hoog in rust, en als hij klinkt, hoe dik de lippen zijn, tanden boven, tanden onder (0 = geen, 1 = een rand, 2 = op elkaar), waar de tong is]
const VORM := {
	"m": [9.0, 0.0, 10.0, 0.0, 2.2, 0, 0, ""], "p": [6.0, 0.0, 4.0, 3.6, 2.6, 0, 0, ""], "b": [6.5, 0.0, 5.0, 3.4, 2.6, 0, 0, ""],
	"t": [7.0, 2.2, 7.0, 3.6, 1.7, 1, 1, "op"], "d": [6.5, 2.4, 7.0, 4.0, 1.7, 1, 1, "op"], "n": [7.0, 2.6, 7.5, 4.2, 1.7, 1, 0, "op"], "l": [7.0, 3.0, 7.5, 5.0, 1.7, 1, 0, "punt"],
	"s": [9.0, 2.4, 10.0, 3.2, 1.6, 2, 2, ""], "z": [8.5, 2.4, 9.5, 3.4, 1.6, 2, 2, ""], "f": [7.5, 1.6, 7.5, 2.2, 1.9, 1, 0, "lip"], "v": [7.5, 1.6, 7.5, 2.4, 1.9, 1, 0, "lip"], "w": [7.0, 1.4, 7.0, 2.4, 2.0, 1, 0, "lip"],
	"k": [6.0, 2.6, 6.5, 4.6, 1.8, 1, 0, "achter"], "g": [6.5, 2.8, 7.0, 4.6, 1.8, 1, 0, "achter"], "ch": [6.5, 2.8, 7.0, 4.6, 1.8, 1, 0, "achter"], "ng": [6.0, 2.4, 6.5, 3.4, 1.8, 1, 0, "achter"],
	"r": [7.0, 2.8, 7.5, 4.6, 1.8, 1, 0, "punt"], "h": [5.5, 2.6, 6.0, 5.0, 1.8, 0, 0, "laag"], "j": [8.5, 2.0, 9.0, 2.8, 1.6, 1, 1, "laag"],
	"aa": [7.0, 4.0, 8.5, 7.6, 1.8, 1, 0, "laag"], "a": [6.5, 3.4, 7.5, 6.0, 1.8, 1, 0, "laag"], "oo": [4.4, 3.4, 4.6, 5.0, 3.0, 0, 0, ""], "o": [5.0, 3.8, 5.4, 6.0, 2.4, 0, 0, "laag"],
	"oe": [2.4, 1.8, 2.8, 2.8, 3.4, 0, 0, ""], "uu": [3.0, 1.6, 3.4, 2.4, 3.2, 0, 0, ""], "eu": [3.8, 2.6, 4.2, 3.8, 3.0, 0, 0, ""], "u": [5.0, 2.6, 5.4, 3.8, 2.4, 0, 0, "laag"],
	"ee": [9.0, 2.2, 10.0, 3.6, 1.6, 1, 1, "laag"], "ie": [9.5, 1.6, 10.5, 2.6, 1.6, 1, 1, ""], "e": [7.5, 3.0, 8.5, 4.8, 1.7, 1, 0, "laag"], "i": [7.5, 2.2, 8.5, 3.6, 1.7, 1, 1, "laag"],
	"ij": [8.0, 3.0, 9.5, 4.4, 1.7, 1, 1, "laag"], "ei": [8.0, 3.0, 9.5, 4.4, 1.7, 1, 1, "laag"], "ui": [5.5, 3.0, 6.5, 4.6, 2.4, 0, 0, "laag"], "ou": [5.0, 3.2, 5.6, 5.0, 2.8, 0, 0, "laag"], "au": [5.0, 3.2, 5.6, 5.0, 2.8, 0, 0, "laag"],
}
## Zacht en goed uit elkaar te houden, zeker binnen een woord.
const KLEUR := {                        ## binnen een woord moeten ze uit elkaar te houden zijn: de r is donkerbruin, want naast de aa (zwaar) leek hij er sprekend op
	"s": "7cc9f2", "oe": "b08df0", "p": "ffab5c", "e": "ffdc5e", "t": "6fd9b4", "n": "8fa8ff", "a": "ff88a2", "oo": "ff9ed8", "b": "e0ab7c", "m": "86d67f", "aa": "ff8a6b", "d": "58bfc9", "k": "d9bf58", "o": "ee94e0",
	"l": "b5e070", "i": "fff08a", "r": "a8744f", "z": "96e6ee", "v": "c3aefc", "w": "a2d49a", "h": "e4e6fb", "j": "ffc894", "ee": "ffc53d", "ie": "ffe27a", "u": "d79cc4", "uu": "c9a0e6", "eu": "e8a0b8", "ij": "f5bd8e", "ei": "f5bd8e",
	"f": "a9c6e8", "g": "c8b27e", "ch": "c8b27e", "ng": "a7b6f2", "ui": "dcb37a", "ou": "e39ab6", "au": "e39ab6",
}
static var _kas := {}

static func kleur(k: String) -> Color: return Color(KLEUR.get(k, "d8c8e8"))

## Alle mondjes staan al getekend in beeld/mondjes.png (tests/mondjes.gd maakt dat vel, na elke verandering hierboven). Is het er niet, dan tekent hij ze nu: dat hapert even op een telefoon.
static func plaat(k: String, stap: int) -> Texture2D:
	var sleutel := "%s%d" % [k, stap]
	if not _kas.has(sleutel):
		var i := VORM.keys().find(k if VORM.has(k) else "a")
		if ResourceLoader.exists(VEL):
			var t := AtlasTexture.new()
			t.atlas = load(VEL)
			t.region = Rect2(stap * B, i * H, B, H)
			_kas[sleutel] = t
		else: _kas[sleutel] = teken(k, stap)
	return _kas[sleutel]
static func teken(k: String, stap: int) -> ImageTexture: return ImageTexture.create_from_image(beeld(k, stap))
static func beeld(k: String, stap: int) -> Image: return _teken(VORM.get(k, VORM["a"]), float(stap) / (STAPPEN - 1))

static func _teken(v: Array, open: float) -> Image:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var m := Vector2(B, H) * 0.5
	var a := lerpf(v[0], v[2], open) * GROOT
	var h := lerpf(v[1], v[3], open) * GROOT
	var dik: float = v[4] * 1.35
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5, y + 0.5) - m
			var c := _punt(q, a, h, dik, v, open)
			if c.a > 0.0: img.set_pixel(x, y, c)
	return img

## De kleur op een plek van de mond; doorzichtig is ernaast.
static func _punt(q: Vector2, a: float, h: float, dik: float, v: Array, open: float) -> Color:
	var buiten := (q.x / (a + dik)) ** 2 + (q.y / (h + dik)) ** 2
	if h < 0.6:                                                # de lippen op elkaar: twee bogen met een streep ertussen
		if absf(q.x) > a + 1.5 or buiten > 1.0: return Color.TRANSPARENT
		var bocht := 1.6 * (1.0 - (q.x / (a + 1.0)) ** 2)      # de streep lacht een beetje
		if absf(q.y - bocht * 0.5) < 0.9: return LIP_DONKER
		return LIP_LICHT if q.y > 0.0 and absf(q.x) < a * 0.45 and q.y < dik * 0.8 else LIP
	if buiten > 1.0: return Color.TRANSPARENT
	var binnen := (q.x / a) ** 2 + (q.y / h) ** 2
	if binnen > 1.0:
		if q.y > h * 0.4 and absf(q.x) < a * 0.5 and buiten < 0.85: return LIP_LICHT
		return LIP_DONKER if buiten > 0.86 and q.y > 0.0 and dik > 2.3 else LIP
	# in de mond
	var tong: String = v[7]
	var boven := -h * sqrt(maxf(0.0, 1.0 - (q.x / a) ** 2))      # de rand van de bovenlip op deze plek
	var onder := -boven
	if int(v[5]) == 2:                                         # de tanden op elkaar
		if absf(q.y) < 0.9: return LIP_DONKER if open > 0.5 else TAND_DOF
		return TAND_DOF if int(floorf(q.x + 102.0)) % 6 == 0 else TAND
	if tong == "lip" and q.y > onder - 2.0: return LIP_LICHT      # de onderlip onder de tanden
	if int(v[5]) == 1 and q.y < boven + minf(3.4, h * 0.8): return TAND_DOF if int(floorf(q.x + 102.0)) % 6 == 0 else TAND
	match tong:
		"op":                                                  # de punt van de tong achter de tanden
			if (q.x / (a * 0.62)) ** 2 + ((q.y - 0.6) / (h * 0.75)) ** 2 < 1.0: return TONG_DONKER if absf(q.x) < 0.8 and q.y > 0.0 else TONG
		"punt":                                                # de tong omhoog, je ziet de onderkant
			if (q.x / (a * 0.36)) ** 2 + ((q.y + h * 0.1) / (h * 0.72)) ** 2 < 1.0: return TONG_DONKER if absf(q.x) < 0.8 else TONG
		"laag": if (q.x / (a * 0.74)) ** 2 + ((q.y - h * 0.95) / (h * 0.62)) ** 2 < 1.0: return TONG_DONKER if absf(q.x) < 0.8 else TONG
		"achter": if (q.x / (a * 0.8)) ** 2 + ((q.y - h * 0.55) / (h * 0.6)) ** 2 < 1.0: return TONG_DONKER
	if int(v[6]) == 1 and q.y > onder - 1.9: return TAND_DOF
	return DIEP
