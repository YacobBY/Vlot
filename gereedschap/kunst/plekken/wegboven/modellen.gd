# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De heel kleine dingen op het weggetje van boven: Krul (zo groot als een boterbloem), de o die voor hem uit rolt, en wat er boven het dorp neerdwarrelt: te ver om te zien wat het is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const INKT := [Color("#FFFDF6"), Color("#FFF1B8"), Color("#DCEBFB"), Color("#FFE0E4"), Color("#FFFDF6")]      ## licht: dan zie je het op het gras en op de daken

static func tabel() -> Dictionary: return {"krultje_": krultje_, "otje_": otje_, "dwarrel_": dwarrel_, "rook_": rook_}

const KL := {"o": Color("#F2A052"), "O": Color("#FBC383"), "n": Color("#8A4A32"), "c": Color("#F9E8C8"), "C": Color("#DDBF92"), "w": Color("#FFFDF6"), "x": Color("#3A2A26"), "d": Color("#8C7460"), "s": Color(0.36, 0.29, 0.44, 0.26), "z": Color("#E6EEFF")}
## 0 uitgerekt, 1 bijgetrokken. Hij kijkt naar links, want daar ligt het dorp. Voetpunt: middenonder.
static func krultje_(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel([
		".ww.........nnnn...",
		".xw.ww....nnooOOn..",
		"..d.wx...nooonnoOn.",
		"..d..d...nOonoonoon",
		".ddddd...nOonnoonon",
		"dccccCd..nooOnnnoon",
		"dxcccCCddnnooooonnd",
		"dccccccCCCCnnnnnCCd",
		".ddcccccccccCCCCdd.",
		"sssddddddddddddddss"], KL, -9, -8)
	return Teken.vel([
		"..ww......nnnn..",
		"..xw.ww.nnooOOn.",
		"...d.wxnooonnoOn",
		"...d.d.nOonoonon",
		"..dddddnOonnoonn",
		".dccccCnooOnnoon",
		".dxcccCdnnooonn.",
		".dccccccCCnnnCd.",
		"..ddccccccCCCdd.",
		".sssddddddddddss"], KL, -8, -8)

## De o rolt: een ring van een paar pixels, met een lichte plek die meedraait. Voetpunt: waar hij de grond raakt.
static func otje_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	for y in 13: for x in 13:
		var d := Vector2(x - 6.0, y - 5.5)
		var r := d.length()
		if r > 5.6 or r < 2.1:
			if y >= 11 and absf(d.x) < 5.0 and r > 5.6: img.set_pixel(x, y, KL["s"])
			continue
		var c := Color("#4C73B0")
		if r > 4.8 or r < 2.7: c = Color("#2F4A7C")
		elif absf(wrapf(d.angle() - k * TAU / 4.0 + 0.8, -PI, PI)) < 0.6: c = Color("#A9C6EC")
		img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -6, -11)

## Snippers boven het dorp, overal tegelijk: een ringetje, een streepje, een haakje, een boogje. Te ver om te zien wat het is. Voetpunt: linksboven van het vak (190 x 150).
static func dwarrel_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(190, 150, false, Image.FORMAT_RGBA8)
	const VORM := [["###", "#.#", "###"], ["#", "#", "#"], ["#..", "###"], ["##", "#.", "##"], ["###"], [".#.", "###"], ["##", "##"], ["#.", ".#"]]
	for i in 46:
		var t := fposmod(Ruis.punt(i, 3, 5) + k / 4.0 * 0.5 + i * 0.137, 1.0)
		var x := int(Ruis.punt(i, 1, 9) * 176.0 + sin(t * 9.0 + i) * 6.0) + 6
		var y := int(t * 138.0) + 4
		var v: Array = VORM[i % VORM.size()]
		var c: Color = INKT[i % INKT.size()]
		for j in v.size(): for q in (v[j] as String).length():
			if v[j][q] == "#" and x + q < 189 and y + j < 149:
				if img.get_pixel(x + q, y + j + 1).a == 0.0: img.set_pixel(x + q, y + j + 1, Color(0.20, 0.24, 0.40, 0.42))
				img.set_pixel(x + q, y + j, c)
	return Art.Plaat.new(img, 0, 0)

## Rook uit een schoorsteen in het dorp. Voetpunt: de schoorsteen.
static func rook_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(18, 26, false, Image.FORMAT_RGBA8)
	for i in 4:
		var t := (i + k / 4.0) / 4.0
		var m := Vector2(5.0 + t * 6.0 + sin(t * 7.0), 24.0 - t * 21.0)
		var r := 1.2 + t * 2.4
		for y in 26: for x in 18:
			var d := (Vector2(x + 0.5, y + 0.5) - m).length()
			if d <= r and not (t > 0.85 and (x + y) % 2 == 0): img.set_pixel(x, y, Color("#FFFDF6") if y + 0.5 < m.y + r * 0.3 else Color("#D9D3EA"))
	return Art.Plaat.new(img, -5, -24)
