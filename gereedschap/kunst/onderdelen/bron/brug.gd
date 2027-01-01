# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het uitzicht uit het raam van de redactie: de oude stenen brug, met aan elk eind een huis met een raam, en daar de twee broers (Bron, het slot van verhaal 1 en heel verhaal 2). Recht van voren, 270 x 360.
## Platen: achter_nacht achter_dag; lantaarn#uit #aan #zwak; links#donker #licht #gordijn #krant #open, rechts#... (het raam, en `open` = de deur gaat open);
## huib/... en siem/...: water (hij kijkt naar het water), weg (met zijn rug naar de ander), naar (naar de ander toe), loopA, loopB, leest, omhoog; boot#0 #1 (de roeiboot met de strik); map (op de leuning); lijst (het raam zelf, erover).
## Alles staat al op zijn plek: (0, 0) = linksboven. Alleen de broers hebben hun voetpunt op de bovenkant van de leuning: zie PLEK.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const WATERLIJN := 266

## Waar de broers staan, op de leuning: aan hun eigen eind, halverwege, en samen onder de lantaarn.
const PLEK := {"huib": [[70, 197], [98, 193], [121, 191]], "siem": [[200, 197], [172, 193], [149, 191]], "lantaarn": [135, 140], "raam_links": [31, 150], "raam_rechts": [239, 150]}

const N := {
	"lucht": ["#20234A", "#272B57", "#303566", "#3C4176", "#4B4F87", "#5E5F96"], "ver": ["#262A52", "#2E3260"],
	"steen": ["#8D88A8", "#77729A", "#625E88", "#504C76", "#403D64", "#322F53"], "water": ["#4A5A92", "#3B4980", "#2E3A6C", "#242D59", "#1C2349"],
	"rood": ["#8B5A74", "#744B69", "#5F3E5D", "#4C3251", "#3B2743"], "blauw": ["#6A7BAA", "#586896", "#485682", "#3A466E", "#2D375A"], "dak": ["#565B86", "#474B74", "#3A3E63", "#2E3152"],
	"wit": ["#B3B1CE", "#9996BA", "#7E7BA3"], "donker": ["#2A2B50", "#21224225"],
}
const D := {
	"lucht": ["#A9CDE4", "#BBD8E6", "#CDE0E3", "#DFE6DA", "#F1E6CB", "#FBE0BE"], "ver": ["#B9C3CF", "#A9B5C5"],
	"steen": ["#E6DACB", "#D2C3B5", "#BBABA2", "#A08F8D", "#857579", "#6A5C66"], "water": ["#D6EBE4", "#B7DAD8", "#98C6CA", "#7CB0BA", "#6698A8"],
	"rood": ["#DDA891", "#C78674", "#AF6F64", "#8E5A57", "#704A4C"], "blauw": ["#C3D2DE", "#A5B8CB", "#889DB6", "#6D829F", "#556884"], "dak": ["#8894AF", "#717E9C", "#5E6A88", "#4D5874"],
	"wit": ["#FFFDF7", "#EEE8DD", "#D3CBCB"], "donker": ["#5A5470", "#4A4560"],
}
const LICHT := ["#FFF6CC", "#FFEBAA", "#FFD27A", "#F2B266", "#C98B62"]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func _dek(x: float) -> float: return 224.0 - 18.0 * maxf(0.0, 1.0 - pow((x - 135.0) / 104.0, 2))

static func achter(nacht: bool) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var K: Dictionary = N if nacht else D
	for y in 360: for x in 270: img.set_pixel(x, y, _pixel(x, y, K, nacht))
	return Art.Plaat.new(img, 0, 0)

static func _pixel(x: int, y: int, K: Dictionary, nacht: bool) -> Color:
	if y >= WATERLIJN or _onder_de_boog(x, y): return _water(x, y, K, nacht)
	var h: Variant = _huis(x, y, K, nacht)
	var dek := _dek(x)
	# de brug: leuning, rand, stenen, en een krans van stenen om de boog
	if y >= dek - 16.0:
		if y < dek - 13.0: return _uit(K["steen"], [0.0, 0.3, 2.6][clampi(int(y - dek + 16.0), 0, 2)], x, y)
		if y < dek:
			var v := posmod(x - 135 + 6, 12)
			if v > 2 and v < 10 and y > dek - 11.0 and y < dek - 2.0:                    # kijkgaten in de leuning
				if Vector2((v - 6.0) / 3.6, (y - dek + 6.5) / 4.6).length() < 1.0: return _uit(K["steen"], 5.0, x, y)
			return _uit(K["steen"], 1.2 + (0.8 if v in [0, 1] else 0.0), x, y)
		if y < dek + 3.0: return _uit(K["steen"], 0.2 if y < dek + 1.0 else 3.2, x, y)
		var r := Vector2((x - 135.0) / 64.0, (y - 268.0) / 40.0).length()
		if r < 1.17:
			var a := atan2(y - 268.0, (x - 135.0) * 0.64)
			return _uit(K["steen"], 0.9 + (1.6 if fposmod(a * 7.4, 1.0) < 0.10 else 0.0) + (1.0 if r < 1.03 else 0.0), x, y)
		var rij := floori((y - 180.0) / 8.0)
		var vx := posmod(x + (9 if posmod(rij, 2) == 0 else 0), 18)
		var t := 2.1 + (Ruis.punt(rij, (x + (9 if posmod(rij, 2) == 0 else 0)) / 18, 4) - 0.5) * 1.3 + (y - 224.0) / 60.0
		if posmod(y - 180, 8) == 0 or vx == 0: t += 1.2
		if y > WATERLIJN - 9: t += 0.9
		return _uit(K["steen"], t, x, y)
	if h != null: return h
	return _lucht(x, y, K, nacht)

static func _onder_de_boog(x: int, y: int) -> bool: return Vector2((x - 135.0) / 64.0, (y - 268.0) / 40.0).length() < 1.0 and y < WATERLIJN

static func _lucht(x: int, y: int, K: Dictionary, nacht: bool) -> Color:
	# masten en daken van de haven, heel ver
	var ver := 190.0 - 5.0 * Ruis.punt(x / 9, 1, 8) - 3.0 * Ruis.punt(x / 23, 2, 8)
	for q: Array in [[82, 150, 9], [94, 162, 7], [173, 146, 10], [187, 158, 7]]:
		if x == q[0] and y > q[1] and y < 196: return _uit(K["ver"], 1.0, x, y)
		if absi(x - q[0]) <= q[2] - (y - q[1]) / 4 and posmod(y - q[1], 12) == 6 and y < 190 and y > q[1]: return _uit(K["ver"], 0.6, x, y)
	if y > ver:
		if nacht and posmod(x, 9) == 4 and posmod(y, 5) == 1 and Ruis.punt(x, y, 3) < 0.5: return Color("#F2C77E")
		return _uit(K["ver"], 0.5, x, y)
	if nacht:
		var m := Vector2(x - 190.0, y - 52.0)
		if m.length() < 11.0 and (m - Vector2(5.0, -3.4)).length() > 9.6: return Color("#FFF3C8") if m.x < -5.0 else Color("#F5DFA4")
		for i in 64:
			var s := Vector2i(int(Ruis.punt(i, 5, 31) * 270.0), int(pow(Ruis.punt(i, 9, 31), 1.25) * 172.0))
			if s.x == x and s.y == y: return Color("#FFFBE6") if i % 3 == 0 else Color("#B9BCE0")
			if i % 11 == 0 and absi(s.x - x) + absi(s.y - y) == 1: return Color("#8E93C4")
	elif _wolk(x, y): return _uit(["#FFFDF6", "#F6EFE4", "#E3E0E2"], 0.2 + (y % 40) / 26.0, x, y)
	return _uit(K["lucht"], y / 190.0 * 5.0, x, y)

static func _wolk(x: int, y: int) -> bool:
	for q: Array in [[70, 62, 34, 10], [92, 52, 22, 13], [196, 96, 40, 9], [214, 86, 20, 12], [140, 128, 46, 6]]: if Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() < 1.0 and y < q[1] + 5: return true
	return false

static func _huis(x: int, y: int, K: Dictionary, nacht: bool) -> Variant:
	for s: int in [0, 1]:
		var m := 31 if s == 0 else 239
		var q := Vector2(x - m, y)
		var steen: Array = K["rood"] if s == 0 else K["blauw"]
		var breed := 27.0
		# schoorsteen en dak: links een trapgevel, rechts een klokgevel
		if absf(q.x - (14.0 if s == 0 else -14.0)) < 4.0 and y > 84 and y < 112: return _uit(steen, 2.6 + (1.0 if y < 87 else 0.0) - 0.06 * q.x, x, y)
		var top := 0.0
		if s == 0: top = 92.0 + floorf(absf(q.x) / 6.0) * 8.0
		else: top = 90.0 + (absf(q.x) * 0.35 if absf(q.x) < 9.0 else (3.0 + pow((absf(q.x) - 9.0) / 18.0, 2.0) * 34.0))
		if absf(q.x) > breed or y < top: continue
		if y < top + 2.5: return _uit(K["wit"], 0.3 if q.x > 0 else 1.2, x, y)
		if absf(q.x) > breed - 1.5: return _uit(steen, 3.8, x, y)
		if Vector2(q.x / 4.0, (y - 114.0) / 4.0).length() < 1.0: return _uit(K["donker"], 0.0, x, y) if Vector2(q.x / 2.9, (y - 114.0) / 2.9).length() < 1.0 else _uit(K["wit"], 0.6, x, y)
		# het raam is een los ding; hier alleen de sponning en de dorpel
		if absf(q.x) < 11.0 and y >= 136 and y < 166: return _uit(K["wit"], 0.4 if absf(q.x) > 9.0 or y < 138 or y > 163 else 2.0, x, y) if absf(q.x) > 9.0 or y < 138 or y > 163 else Color(K["donker"][0])
		if absf(q.x) < 13.0 and y >= 166 and y < 169: return _uit(K["wit"], y - 166.0, x, y)
		if absf(q.x) < 9.0 and y > 184 and y < 224:                                    # de deur
			if absf(q.x) > 7.0 or y < 187: return _uit(K["wit"], 0.8, x, y)
			var deur: Array = (["#8E3E50", "#73324A", "#5A2A42"] if nacht else ["#D2594F", "#B84A48", "#963E45"]) if s == 0 else (["#3F5C96", "#334B80", "#283C69"] if nacht else ["#5C8CC2", "#4A76AC", "#3B6092"])
			if Vector2(q.x - 4.0, y - 207.0).length() < 1.2: return Color("#E8C06A") if not nacht else Color("#B79A66")
			return _uit(deur, 0.4 + (1.2 if absf(absf(q.x) - 3.5) < 0.6 or y in [204, 205] else 0.0) + (0.8 if q.x < -4.0 else 0.0), x, y)
		var rij := y / 4
		var bx := posmod(x + (4 if rij % 2 == 0 else 0), 8)
		return _uit(steen, 1.6 - q.x * 0.018 + (0.9 if y % 4 == 0 or bx == 0 else 0.0) + (Ruis.punt(rij, x / 8, 6) - 0.5) * 0.8, x, y)
	return null

static func _water(x: int, y: int, K: Dictionary, nacht: bool) -> Color:
	var boog := _onder_de_boog(x, y)
	var t := 1.6 + (y - 262.0) / 60.0
	if boog: return _uit(K["water"], 3.4 - clampf((y - 232.0) / 26.0, 0.0, 1.6), x, y) if y > 246 else _uit(K["steen"], 4.4, x, y)
	# de spiegel van de brug: donker tot een eind naar voren
	var spiegel := 2.0 * WATERLIJN - y
	if spiegel > _dek(x) - 12.0 and not Vector2((x - 135.0) / 64.0, (spiegel - 268.0) / 40.0).length() < 1.0: t += 1.0
	var golf := Ruis.vlek(x * 0.30 + 20.0, y * 1.0, 3.4, 12)
	if golf > 0.66: t -= 1.3
	elif golf < 0.30: t += 0.7
	if y < WATERLIJN + 2: t = 0.4
	if nacht and absf(x - 190.0) < 6.0 + (y - 262) * 0.05 and posmod(y + int(Ruis.punt(y, 2, 2) * 3.0), 4) < 2 and Ruis.punt(x / 3, y, 15) < 0.55: return Color("#8C90BC")
	return _uit(K["water"], t, x, y)

# ------------------------------------------------------------------ wat er verandert

static func _leeg() -> Image: return Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
static func _knip(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y) if r.size.x > 0 else Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## De lantaarn midden op de leuning: uit, aan (met licht op de stenen en in het water) of zwak (hij flikkert).
static func lantaarn(stand: String, nacht: bool) -> Art.Plaat:
	var img := _leeg()
	var aan := stand != "uit"
	if aan and nacht:
		var sterk := 1.0 if stand == "aan" else 0.55
		for y in range(96, 226): for x in range(84, 187):
			var d := Vector2(x - 135.0, (y - 148.0) * 0.94).length() / (48.0 * sterk)
			if d < 1.0 and (1.0 - d) * 0.9 > (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0: img.set_pixel(x, y, Color(1.0, 0.86, 0.55, 0.26 if d > 0.5 else 0.36))
		for y in range(WATERLIJN + 3, 356):
			var w := 3.0 + (y - WATERLIJN) * 0.09
			for x in range(roundi(135 - w), roundi(135 + w) + 1):
				if Ruis.punt(x / 4, y / 2, 17) < 0.60 * sterk and posmod(y, 3) != 0: img.set_pixel(x, y, Color("#FFDC8E") if absf(x - 135) < w * 0.5 else Color("#D9A877"))
	var ijzer: Array = ["#6E6F98", "#54557F", "#3E3F66", "#2C2D4E"] if nacht else ["#7E8496", "#636A7E", "#4E556A", "#3E4459"]
	for y in range(156, 192): for x in range(-2, 3): img.set_pixel(135 + x, y, Color(ijzer[clampi(1 - x + (1 if y > 186 else 0), 0, 3)]) if absi(x) < 2 or y > 186 or y in [158, 159, 172, 173] else img.get_pixel(135 + x, y))
	for y in range(132, 157):
		var w := 0.0
		if y < 138: w = (y - 131) * 1.5
		elif y < 140: w = 9.0
		elif y < 153: w = 7.0 - (y - 140) * 0.16
		else: w = 4.0
		for x in range(-10, 11):
			if absf(x) > w: continue
			var k := Color(ijzer[clampi(2 - x / 4, 0, 3)])
			if y >= 140 and y < 153 and absf(x) < w - 1.0 and x != 0:
				k = _uit(LICHT, 0.3 + Vector2(x, y - 147).length() * 0.28 + (1.6 if stand == "zwak" else 0.0), x + 135, y) if aan else Color("#565B86" if nacht else "#C6D5DA")
			img.set_pixel(135 + x, y, k)
	img.set_pixel(135, 130, Color(ijzer[1])); img.set_pixel(135, 131, Color(ijzer[1]))
	return _knip(img)

## Het ene raam van een huis. stand: donker licht gordijn (het beweegt: er keek iemand) krant (er hangt een knipsel achter) open (licht, en de deur staat open).
static func raam(s: int, stand: String, nacht: bool) -> Art.Plaat:
	var img := _leeg()
	var m := 31 if s == 0 else 239
	var K: Dictionary = N if nacht else D
	var aan := nacht and stand != "donker"
	for y in range(138, 164): for x in range(-9, 10):
		var k: Color
		if aan: k = _uit(LICHT, 0.5 + Vector2(x, y - 146).length() / 11.0, x + m, y)
		else: k = _uit(["#4A4D80", "#3B3E6C", "#2E305A"] if nacht else ["#CFE0E4", "#A9C3D0", "#839FB8"], 0.7 + (y - 138) / 20.0 - (0.8 if posmod(x + y, 17) < 3 else 0.0), x + m, y)
		var open := 4.0 if stand != "gordijn" else 1.5                                # het gordijn: aan twee kanten, en het schuift als er iemand keek
		var scheef := (1.6 * sin((y - 138) * 0.25) if stand == "gordijn" else 0.0)
		if absf(x + scheef) > open + 1.5 + (y - 138) * 0.07: k = _uit((["#F6D9A6", "#E0B483", "#B98A6C"] if aan else (["#6C6E9C", "#585A88", "#474974"] if nacht else ["#F7EFE2", "#DDD3CE", "#BDB3BC"])), 0.5 + 1.1 * absf(sin(x * 1.2 + (0.8 if stand == "gordijn" else 0.0))), x + m, y)
		if stand == "krant" and absf(x + 0.5) < 4.6 and y > 144 and y < 158:
			k = Color("#FFFBEF") if not aan else Color("#FFF8E0")
			if y in [146, 147] and absf(x) < 4: k = Color("#5B5468")
			elif y > 148 and y % 2 == 1 and absf(x) < 4: k = Color("#A69CA4")
		if y in [150] or x == 0: k = Color(K["wit"][0]) if not aan else Color("#8A6A6C")
		if stand == "krant" and absf(x + 0.5) < 4.6 and y > 144 and y < 158 and x == 0: k = Color("#E9E0CE")
		img.set_pixel(m + x, y, k)
	if aan:                                                                          # het licht in het water
		for y in range(WATERLIJN + 4, 340): for x in range(-6, 7): if Ruis.punt((x + m) / 3, y / 2, 23 + s) < 0.5 and posmod(y, 3) != 0 and absf(x) < 3.0 + (y - WATERLIJN) * 0.05: img.set_pixel(m + x, y, Color("#E8B473") if absi(x) < 3 else Color("#A98273"))
	if stand == "open":
		for y in range(187, 224): for x in range(-7, 8):
			if y >= _dek(m + x) - 16.0: continue                                      # de rest zit achter de leuning
			img.set_pixel(m + x, y, _uit(LICHT, 0.4 + absf(x) / 7.0 + (y - 187) / 30.0, m + x, y) if x < 4 else Color(["#73324A", "#5A2A42"][x % 2] if s == 0 else ["#334B80", "#283C69"][x % 2]))
	return _knip(img)

const BROER := {"huib": ["#E07062", "#C24E4C", "#99404A", "#F3A08A"], "siem": ["#6F9FD6", "#4B7ABA", "#3A5E95", "#A5C6EA"]}
## Een broer, klein, tot aan de leuning. Voetpunt: het midden op de bovenkant van de leuning.
static func broer(wie: String, stand: String, nacht: bool) -> Art.Plaat:
	var img := Image.create_empty(44, 44, false, Image.FORMAT_RGBA8)
	var j: Array = BROER[wie]
	var naar := 1.0 if wie == "huib" else -1.0                                        # de kant waar de ander staat
	var kijk := 0.0
	match stand:
		"weg": kijk = -naar
		"naar", "loopA", "loopB": kijk = naar
		"leest": kijk = naar * 0.5
	var op := 1 if stand == "loopA" else 0
	var knik := 2 if stand == "leest" else (-2 if stand == "omhoog" else 0)
	var o := Vector2(22, 36 - op)
	for y in 44: for x in 44:
		if y > 36: continue
		var q := Vector2(x + 0.5, y + 0.5) - o
		var k: Variant = null
		if Vector2((q.x + kijk * 3.4) / 9.0, (q.y + 5.5) / 9.4).length() < 1.0: k = _uit(j, 1.3 - q.x * 0.10 + (q.y + 6.0) * 0.07, x, y)        # de jas, bol over zijn schild
		if Vector2((q.x - kijk * 2.0) / 6.0, (q.y + 2.0) / 7.0).length() < 1.0: k = _uit(j, 1.0 - q.x * 0.10, x, y)
		if kijk != 0.0 and absf(q.x - kijk * 3.0) < 0.6 and q.y > -7.0: k = Color(j[2])
		if kijk == 0.0 and absf(q.x) < 0.6 and q.y > -6.0: k = Color(j[2])
		var h := q - Vector2(kijk * 4.0, -15.0 + knik)
		if Vector2(h.x / 5.0, h.y / 4.8).length() < 1.0: k = _uit(["#C8D2A4", "#A9B98C", "#889C7A"], 0.9 - h.x * 0.12 + h.y * 0.08, x, y)
		if Vector2((h.x - kijk * 3.8) / 2.5, (h.y - 1.4) / 2.0).length() < 1.0: k = Color("#E9A99A") if h.y < 1.8 else Color("#CF8A80")           # zijn neus
		if h.y > -3.0 and h.y < -1.2 and (absf(h.x - kijk * 2.0) < 4.4): k = Color("#FFFDF4")                                          # wenkbrauwen
		for z: float in ([-2.0, 2.0] if kijk == 0.0 else [kijk * 1.2]): if absf(h.x - z) < 0.9 and h.y > -1.3 and h.y < 1.0: k = Color("#3A3038")
		if h.y > 3.6 and absf(h.x + kijk) < 4.6 and h.y < 5.6: k = Color(j[3])                                                     # kraag
		if stand == "leest" and absf(q.x - kijk * 9.0) < 4.0 and q.y > -7.0 and q.y < 0.0: k = Color("#FFF8E4") if posmod(y, 2) == 0 or absf(q.x - kijk * 9.0) > 2.8 else Color("#B9AEB0")
		if k != null: img.set_pixel(x, y, k)
	var uit := img.duplicate() as Image
	for y in 44: for x in 44:
		if img.get_pixel(x, y).a > 0.0 or y > 36: continue
		for w: Vector2i in [Vector2i(x, y + 1), Vector2i(x, y - 1), Vector2i(x + 1, y), Vector2i(x - 1, y)]:
			if w.x >= 0 and w.y >= 0 and w.x < 44 and w.y < 44 and img.get_pixelv(w).a > 0.0:
				uit.set_pixel(x, y, Color("#33304F") if nacht else Color("#5A4A58"))
				break
	if nacht:
		for y in 44: for x in 44:
			var k := uit.get_pixel(x, y)
			if k.a > 0.0: uit.set_pixel(x, y, Color(k.r * 0.66, k.g * 0.64, k.b * 0.84, 1.0))
	var u := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(u), u.position.x - 22, u.position.y - 36)

## De roeiboot met de strik, aan de brug, en twee knopen in het touw. Hij schommelt.
static func boot(n: int, nacht: bool) -> Art.Plaat:
	var img := _leeg()
	var o := Vector2(190, 282 + n)
	var hout: Array = ["#8A6E86", "#6E5876", "#564766", "#413752"] if nacht else ["#E2C094", "#C99A6B", "#A67B56", "#7A5B45"]
	for y in range(262, 304): for x in range(150, 236):
		var q := Vector2(x, y) - o
		var b := 30.0 - maxf(0.0, q.y) * 1.1
		var rand := -3.0 - pow(absf(q.x) / 30.0, 2) * 5.0
		if absf(q.x) < b and q.y > rand and q.y < 9.0:
			var k := _uit(hout, 1.0 + (q.y - rand) * 0.13 - q.x * 0.012 + (1.2 if int(q.y - rand) % 4 == 3 else 0.0), x, y)
			if q.y < rand + 2.0: k = Color("#F4ECDC") if not nacht else Color("#A9A7C6")
			elif q.y < rand + 2.0 + 4.0 * sqrt(maxf(0.0, 1.0 - pow(q.x / 25.0, 2))): k = Color(hout[3])
			img.set_pixel(x, y, k)
		if q.y >= 8.0 and q.y < 11.0 and absf(q.x) < 24.0 and Ruis.punt(x / 3, y, 4) < 0.7: img.set_pixel(x, y, Color("#8FA0CC") if nacht else Color("#EAF6F2"))
	for s: float in [-1.0, 1.0]:                                                       # de strik op de boeg
		for y in range(-5, 6): for x in range(0, 9):
			if absf(y) <= 1.0 + x * 0.55: img.set_pixel(roundi(o.x - 25.0 + s * x), roundi(o.y - 9.0 + y), Color("#E26A5E") if y < 1 else Color("#BE5050"))
	for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]: img.set_pixel(roundi(o.x) - 25 + q.x, roundi(o.y) - 9 + q.y, Color("#F6A79B"))
	var l := [Vector2(164, 272 + n), Vector2(158, 274), Vector2(150, 268), Vector2(144, 258), Vector2(142, 250)]
	for i in l.size() - 1: for t in 9:
		var q: Vector2 = (l[i] as Vector2).lerp(l[i + 1], t / 8.0)
		img.set_pixel(roundi(q.x), roundi(q.y), Color("#F0DEB4") if not nacht else Color("#C7B394")); img.set_pixel(roundi(q.x), roundi(q.y) + 1, Color("#A98559") if not nacht else Color("#7E6B72"))
	for q: Vector2i in [Vector2i(151, 268), Vector2i(145, 259)]: for w: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1)]: img.set_pixel(q.x + w.x, q.y + w.y, Color("#FBEFC9") if not nacht else Color("#DCC9A4"))
	return _knip(img)

## De kartonnen map, klein, op de leuning onder de lantaarn.
static func map_() -> Art.Plaat:
	var img := _leeg()
	for y in range(184, 191): for x in range(125, 146):
		var s := (y - 184) / 3
		if x < 125 + 3 - s or x > 145 - 3 + s: continue
		img.set_pixel(x, y, Color("#8C6A62") if y == 190 else (Color("#B8504E") if x == 141 else Color("#D8B58A") if y < 188 else Color("#F3EAD8")))
	return _knip(img)

## Het raam van de redactie zelf, eroverheen: een witte lijst met een boog en een vensterbank. Het raam staat open, dus er zit geen kruis voor de lantaarn.
static func lijst(nacht: bool) -> Art.Plaat:
	var img := _leeg()
	var W: Array = ["#C9C4DA", "#ABA6C4", "#8A86AC", "#64618A", "#3E3C62"] if nacht else ["#FFFDF7", "#F1EADF", "#DAD0CC", "#B9AEB6", "#8E8396"]
	var muur: Array = ["#39406C", "#323860", "#2A2F54"] if nacht else ["#64759A", "#56678C", "#4A597C"]
	for y in 360: for x in 270:
		var q := Vector2(x - 134.5, y)
		var bui := Vector2(q.x / 133.0, minf(y - 118.0, 0.0) / 116.0).length()
		var bin := Vector2(q.x / 119.0, minf(y - 118.0, 0.0) / 102.0).length()
		if bui > 1.0 and y < 340: img.set_pixel(x, y, _uit(muur, 1.0 + Ruis.vlek(x * 0.2, y * 0.2, 4.0, 3) - 0.5, x, y))
		elif y >= 340: img.set_pixel(x, y, _uit(W, [0.0, 0.2, 0.6, 0.8, 1.0, 1.0, 1.2, 1.4, 2.6, 3.4, 3.6, 3.8][mini(y - 340, 11)], x, y))
		elif bin > 1.0:
			var t := (bin - 1.0) / 0.12
			img.set_pixel(x, y, _uit(W, 0.5 + (2.2 if t < 0.14 else 0.0) + (1.6 if t > 0.9 else 0.0) + (0.9 if q.x < 0.0 else 0.0), x, y))
	return _knip(img)

static func dingen() -> Dictionary:
	var d := {}
	for dn: String in ["nacht", "dag"]:
		var n := dn == "nacht"
		d["achter_" + dn] = achter.bind(n)
		for s: String in ["uit", "aan", "zwak"]: if n or s == "uit": d["%s/lantaarn#%s" % [dn, s]] = lantaarn.bind(s, n)
		for s: String in ["donker", "licht", "gordijn", "krant", "open"]:
			if not n and s in ["licht", "open"]: continue
			d["%s/links#%s" % [dn, s]] = raam.bind(0, s, n)
			d["%s/rechts#%s" % [dn, s]] = raam.bind(1, s, n)
		for w: String in ["huib", "siem"]: for s: String in ["water", "weg", "naar", "loopA", "loopB", "leest", "omhoog"]: d["%s/%s/%s" % [dn, w, s]] = broer.bind(w, s, n)
		for i in 2: d["%s/boot#%d" % [dn, i]] = boot.bind(i, n)
		d["%s/lijst" % dn] = lijst.bind(n)
	d["nacht/map"] = map_
	return d
