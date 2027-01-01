# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los in de hal staat en hangt: de lift, de balie met de bel, de sleutels, het bord, de koffers, de klokken en het schilderij. Alles is op zijn plek getekend, in pixels van de plek,
## in hetzelfde licht als de hal (Hal.licht): het voetpunt van elke plaat is pixel (0, 0).
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Hal := preload("hal.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const BALIE := Rect2i(194, 198, 90, 56)         ## de bovenkant begint op rij 198, hij staat op rij 254
const BORD := Rect2i(203, 213, 60, 28)          ## het lege bord aan de balie
const SLEUTELBORD := Rect2i(199, 90, 66, 50)

static func _licht(x: int, y: int) -> float: return Hal.licht(x, y)

static func tabel() -> Dictionary:
	return {"lift": lift, "balie": balie, "bel": bel, "sleutels": sleutels, "bord": bord, "koffers": koffers, "koffertje": koffertje, "kar": kar, "klokken": klokken, "schilderij": schilderij,
		"bureaulamp": bureaulamp, "stof": stof, "palm": palm, "kapstok": kapstok}

# ------------------------------------------------------------------ de lift

## "dicht": een hek van koper voor een donkere schacht. "open": het hek is opzij, en de kooi staat er, met licht, een spiegel en rood fluweel. Ook de pijl van de wijzerplaat hoort erbij. "kier": half.
static func lift(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var q := Hal.LIFT
	var v := Vel.new(q.position.x - 2, q.position.y - 24, q.size.x + 4, q.size.y + 26)
	var open := {"dicht": 0.0, "kier": 0.45, "open": 1.0}[stand] as float
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, q.end.x):
			var u := x - q.position.x
			var w := y - q.position.y
			if stand == "dicht":                                            # de schacht, met kabels
				v.zet(x, y, R.IJZER, 8.4 if u not in [17, 18, 26, 27] else 7.0)
				continue
			var af := mini(u, q.size.x - 1 - u)
			if w < 6: v.zet(x, y, R.GOUD, 3.0 if w < 4 else 5.0)
			elif w > 80: v.zet(x, y, R.LOPER, 4.0 + (w - 80) * 0.12)
			elif af < 5: v.zet(x, y, R.HOUT, 4.4 - af * 0.2)
			elif w > 50:                                                    # een bankje van fluweel
				v.zet(x, y, R.LOPER, 2.6 if w < 56 else (3.6 + (0.9 if posmod(u, 8) == 0 else 0.0) if w < 64 else 6.0))
			elif af > 9 and w > 12 and w < 44:                                # de spiegel
				var rand := mini(af - 10, mini(w - 13, 43 - w))
				if rand < 1: v.zet(x, y, R.GOUD, 2.0)
				else: v.kleur(x, y, Color("#DDEAE0") if posmod(u - w, 19) in [0, 1, 2, 5] else Color("#B9D0CB"))
			else: v.zet(x, y, R.LOPER, 3.4 + (0.8 if posmod(u + w, 8) == 0 or posmod(u - w, 8) == 0 else 0.0))
	if open > 0.0:                                                        # de lamp in de kooi
		for y in range(5, 10): for x in range(-5, 5): if Vector2(x + 0.5, (y - 5) * 1.3).length() < 5.2: v.kleur(q.get_center().x + x, q.position.y + y, Color("#FFF3CC"))
	# het hek: ruitjes van koper, dat als een harmonica opzij schuift
	var half_ := q.size.x / 2.0
	for kant: int in [-1, 1]:
		var breed := lerpf(half_, 6.0, open)
		var maat := lerpf(11.0, 3.0, open)
		for y in range(q.position.y, q.end.y):
			for a in ceili(breed):
				var x := q.position.x + a if kant < 0 else q.end.x - 1 - a
				var f := fposmod(a / maat, 1.0)
				var g := fposmod((y - q.position.y) / 14.0, 1.0)
				var lijn := absf(absf(f - 0.5) * 2.0 - absf(g - 0.5) * 2.0) < 0.16 + 0.2 * open
				if lijn or a >= breed - 2.0 or y < q.position.y + 2 or y >= q.end.y - 2: v.zet(x, y, R.GOUD, 2.4 if kant > 0 else 3.2)
	if stand == "dicht": for y in range(q.position.y + 40, q.position.y + 50): for x in range(-3, 3): v.zet(q.get_center().x + x, y, R.GOUD, 1.6 if x > 0 else 3.0)      # de greep
	# de pijl
	var m := Vector2(q.get_center().x, q.position.y - 7)
	var hoek: float = {"dicht": 2.5, "kier": 1.9, "open": 0.62}[stand]
	v.lijn([[m.x, m.y], [m.x + cos(hoek) * 11.0, m.y - sin(hoek) * 11.0]], 2.0, R.LOPER, 3.4, 0.4)
	v.bol(m.x, m.y - 1, 2.6, 2.6, R.GOUD, 2.4)
	return v.klaar(_licht, false)

# ------------------------------------------------------------------ de balie

## De balie: een blad van marmer, panelen van mahonie, een koperen stang voor je poten. Op het blad een gastenboek en een pen.
static func balie(_p := {}) -> Art.Plaat:
	var q := BALIE
	var v := Vel.new(q.position.x - 2, q.position.y - 12, 270 - q.position.x + 2, q.size.y + 16)
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, 270):
			var u := x - q.position.x
			var w := y - q.position.y
			if w < 11:                                                      # het blad
				if u < 3 and (w < 3 - u or w > 8 + u): continue
				var ader := absf(Ruis.wolk(x * 1.3, y * 3.0, 13.0, 9) - 0.5)
				v.zet(x, y, R.MARMER, (1.6 if w < 7 else (0.8 if w == 7 else 3.4)) + (0.9 if ader < 0.03 and w < 7 else 0.0))
				continue
			if u < 4: continue
			var t := 3.2
			if w < 14: t = 5.6 - (w - 11) * 0.5
			elif w > 51: t = 5.0
			elif u < 8: t = 2.2 if u > 5 else 4.0                             # de hoekstijl
			elif u > 9 and w > 15 and w < 48:
				var k := posmod(u - 10, 34)
				var rand := mini(mini(k, 32 - k), mini(w - 16, 47 - w))
				t = 4.8 if rand < 0 else (5.2 if rand == 0 and (k == 0 or w == 16) else (1.9 if rand == 0 else (2.8 if rand == 1 else 3.6)))
			if Ruis.punt(x / 2, y / 5, 23) < 0.14: t += 0.35
			v.zet(x, y, R.HOUT, t)
	v.lijn([[q.position.x + 3, 247], [272, 247]], 2.6, R.GOUD, 2.8)
	for x0: int in [204, 236, 266]: for y in range(244, 251): v.zet(x0, y, R.GOUD, 4.0)
	# het gastenboek, open, met een lint
	v.veelhoek([[224, 200], [246, 200], [249, 206], [221, 206]], R.LOPER, 5.0)
	v.veelhoek([[225, 198], [235, 199], [235, 205], [222, 204]], R.PAPIER, 1.4)
	v.veelhoek([[235, 199], [245, 198], [248, 204], [235, 205]], R.PAPIER, 0.8)
	for y: int in [200, 202]: for x in range(226, 245): if x not in [234, 235, 236] and posmod(x + y, 5) != 0: v.zet(x, y, R.PAPIER, 5.2)
	v.lijn([[249, 196], [243, 203]], 1.4, R.BLAUW, 4.0, 0.2)
	return v.klaar(_licht)

## De bel op de balie. beeld 1: hij gaat, met streepjes geluid eromheen.
static func bel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(196, 178, 32, 26)
	for x in range(-7, 7): for y in 2: v.zet(209 + x, 202 + y, R.HOUT, 5.0 + y)
	for y in range(-7, 1):
		var w := 6.4 * sqrt(1.0 - pow(-y / 7.6, 2.0))
		for x in range(-7, 7): if absf(x + 0.5) < w: v.zet(209 + x, 201 + y, R.GOUD, 2.6 - (x + 0.5) / w * 1.5 + y * -0.12 if y < 0 else 4.4)
	var op := 1 if k == 1 else 0
	for y in range(-10 + op, -7): v.zet(208, 201 + y, R.GOUD, 3.0)
	for x in range(-2, 2): v.zet(208 + x, 190 + op, R.GOUD, 1.4)
	if k == 1:
		for q: Array in [[198, 192, 202, 194], [199, 185, 203, 189], [209, 180, 209, 185], [219, 185, 215, 189], [220, 192, 216, 194]]: v.lijn([[q[0], q[1]], [q[2], q[3]]], 1.3, R.PAPIER, 0.0, 0.0)
	return v.klaar(_licht)

## Een lampje met een groene kap. beeld 1: uit.
static func bureaulamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("beeld", 0) == 0
	var v := Vel.new(246, 172, 24, 34)
	v.bol(259, 203, 6.5, 2.2, R.GOUD, 3.0)
	v.lijn([[259, 202], [259, 186]], 2.2, R.GOUD, 3.0)
	for y in range(0, 9):
		var w := 5.0 + y * 0.62
		for x in range(-11, 11): if absf(x + 0.5) < w: v.zet(258 + x, 178 + y, R.GROEN, (1.6 if aan else 3.6) - (x + 0.5) / w * 0.8 + (0.0 if y < 8 else 1.4))
	if aan: for y in 2: for x in range(-8, 8): v.kleur(258 + x, 187 + y, Color("#FFF3C4") if y == 0 else Color("#FFE29A"))
	return v.klaar(_licht)

## De sleutels aan het bord. "weinig": er hangen er nog vijf; "weg": geen een; "alle": het bord vol.
static func sleutels(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "weinig")
	var q := SLEUTELBORD
	var v := Vel.new(q.position.x, q.position.y, q.size.x, q.size.y)
	for i in 18:
		if stand == "weg" or stand == "weinig" and not i in [1, 6, 9, 14, 17]: continue
		var x := q.position.x + 9 + i % 6 * 10
		var y := q.position.y + 8 + i / 6 * 14
		var kwast: Array = [R.LOPER, R.LOPER, R.BLAUW, R.OKER][i % 4]
		v.lijn([[x, y - 1], [x, y + 7]], 1.3, R.GOUD, 1.6, 0.2)                     # de sleutel
		for a: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(1, 6), Vector2i(2, 6), Vector2i(1, 4)]: v.zet(x + a.x, y + a.y, R.GOUD, 1.8)
		for a in 4: for c in 3: v.zet(x - 4 + c, y + 2 + a, kwast, 2.4 + a * 0.3)          # het kaartje eraan
	return v.klaar(_licht) if stand != "weg" else Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Het lege bord: room, met een smalle gouden lijst, aan een koordje aan de balie.
static func bord(_p := {}) -> Art.Plaat:
	var q := BORD
	var v := Vel.new(q.position.x - 1, q.position.y - 8, q.size.x + 2, q.size.y + 10)
	v.lijn([[q.position.x + 14, q.position.y], [q.get_center().x, q.position.y - 6], [q.end.x - 14, q.position.y]], 1.4, R.GOUD, 3.0, 0.2)
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, q.end.x):
			var rand := mini(mini(x - q.position.x, q.end.x - 1 - x), mini(y - q.position.y, q.end.y - 1 - y))
			if rand < 2: v.zet(x, y, R.GOUD, 2.0 if x > q.get_center().x or y < q.position.y + 2 else 3.4)
			elif rand == 2: v.zet(x, y, R.PAPIER, 3.6)
			else: v.zet(x, y, R.PAPIER, 1.0)
	return v.klaar(_licht)

# ------------------------------------------------------------------ koffers

## Een koffer, recht van voren: `mx` het midden, `voet` de onderste rij, `b` breed, `h` hoog, `hoek` in graden. `soort`: "" (met riemen), "hut" (een hutkoffer met latten), "tas" (een dokterstas), "hoed" (een hoedendoos).
static func koffer(v: Vel, mx: float, voet: float, b: float, h: float, rij: Array, hoek := 0.0, soort := "", plak := []) -> void:
	var a := deg_to_rad(hoek)
	var half := b / 2.0
	for y in range(floori(voet - h - 12.0 - absf(sin(a)) * half), ceili(voet + absf(sin(a)) * half) + 2):
		for x in range(floori(mx - half - 8.0), ceili(mx + half + 8.0) + 1):
			var d := (Vector2(x + 0.5, y + 0.5) - Vector2(mx, voet)).rotated(-a)
			var u := d.x
			var w := -d.y
			if w < 0.0: continue
			if soort == "hoed":
				if absf(u) > half: continue
				var rond := sqrt(maxf(0.0, 1.0 - pow(u / half, 2.0)))
				if w < 2.0 * (1.0 - rond) or w > h + 3.0 * rond: continue
				if w > h - 2.5 * rond - 0.5: v.zet(x, y, rij, 1.2 if w > h - 2.5 * rond + 0.6 else 2.4)          # de bovenkant van het deksel
				elif w > h - 6.0: v.zet(x, y, rij, 2.2 - u / half * 0.9)
				elif w > h - 7.2: v.zet(x, y, rij, 5.4)
				else: v.zet(x, y, R.PAPIER if int((u + half) / (b / 7.0)) % 2 else rij, 3.0 - u / half * 1.1)
				continue
			if w >= h:                                                        # de bovenkant, en het handvat
				var s := w - h
				var greep := Vector2(u / 6.0, (s - 2.0) / 4.4).length()
				if greep < 1.0 and greep > 0.56 and s > 1.5: v.zet(x, y, R.LEER, 5.2)
				elif s < 3.0 and absf(u) < half - s * 0.9: v.zet(x, y, rij, 1.0 if s < 2.0 else 2.0)
				continue
			if soort == "tas" and absf(u) > half - maxf(0.0, w - h * 0.55) * 0.5: continue
			if absf(u) > half: continue
			var hx := half - absf(u)
			var hy := minf(w, h - w)
			if hx < 3.0 and hy < 3.0 and Vector2(3.0 - hx, 3.0 - hy).length() > 3.0: continue            # ronde hoeken
			var rand := minf(hx, hy)
			var t := 3.3 - u / half * 0.55 + (0.5 - w / h) * 0.9
			var r := rij
			if rand < 1.2: t += 1.5
			elif rand < 2.2: t -= 0.6
			if soort == "hut":
				if absf(fposmod(u + half, b / 4.0) - b / 8.0) < 1.6:
					r = R.HOUT
					t = 2.6
				if absf(w - h * 0.62) < 1.0:
					r = R.GOUD
					t = 3.4
			elif soort == "tas":
				if absf(w - h * 0.56) < 1.0: t += 1.4
			else:
				if absf(w - h * 0.70) < 0.7: t += 1.8                              # waar hij opengaat
				if absf(absf(u) - half * 0.56) < 1.9:                            # de riemen
					r = R.LEER if rij != R.LEER else R.IJZER
					t = 5.0 - u / half * 0.4
					if absf(w - h * 0.42) < 1.3:
						r = R.GOUD
						t = 2.0
			if hx + hy < 5.5 and soort != "tas":                                  # koperen hoekjes
				r = R.GOUD
				t = 2.8 if u > 0.0 else 3.8
			if absf(w - h * 0.70) < 1.9 and absf(u) < 2.4:
				r = R.GOUD
				t = 1.8
			v.zet(x, y, r, t)
			for q: Array in plak:                                               # plakplaatjes van verre hotels, zonder woorden
				var e := Vector2(u - q[0] * half, w - q[1] * h)
				if (e.length() < q[2] if q[3] else absf(e.x) < q[2] * 1.3 and absf(e.y) < q[2] * 0.8): v.zet(x, y, q[4], 2.0 if (e.length() < q[2] * 0.5) != bool(q[3]) else 3.4)

## De bagagekar van het hotel: twee koperen bogen op een plankje met wielen.
static func kar(_p := {}) -> Art.Plaat:
	var v := Vel.new(0, 212, 62, 88)
	for x0: int in [8, 54]: v.lijn([[x0, 286], [x0, 232], [x0 + (6 if x0 < 30 else -6), 224], [31, 221]], 2.6, R.GOUD, 3.0)
	koffer(v, 31, 285, 40, 24, R.LEER, 0.0, "", [[-0.1, 0.3, 4.0, true, R.BLAUW]])
	koffer(v, 29, 258, 30, 17, R.BLAUW, -2.0, "", [[0.15, 0.4, 3.0, false, R.OKER]])
	v.vak(4, 285, 59, 289, R.HOUT, func(_x: int, y: int) -> float: return 2.4 + (y - 285) * 1.0)
	for x0: int in [12, 50]:
		v.bol(x0, 292, 4.2, 4.2, R.IJZER, 5.6)
		v.bol(x0, 292, 1.6, 1.6, R.GOUD, 2.4)
	return v.klaar(_licht)

## De bovenste koffer op de kar, die een grapje heeft: 0 dicht, 1 een kier met twee oogjes, 2 er steekt een gestreepte sok uit.
static func koffertje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(8, 212, 46, 34)
	koffer(v, 32, 240, 23, 12, R.OKER, 3.0)
	if k > 0:
		for x in range(21, 44): for y in range(224, 231): v.wis(x, y)
		for x in range(22, 43): for y in 3: v.zet(x, 229 - y - (x - 32) / 20, R.HOUT, 8.0)
		for x in range(21, 44): for y in 5: v.zet(x, 226 - y - (43 - x) / 6, R.OKER, [3.6, 2.8, 2.6, 2.0, 1.2][y])       # het deksel staat open
		if k == 1: for x0: int in [28, 35]: for a in 3: for c in 3: v.kleur(x0 + a, 227 + c, Color("#FFFDF2") if a != 1 or c == 0 else Color("#3E3440"))
		else: for a in 12: for c in 4: v.zet(38 + a / 3 + c, 228 + a, R.PAPIER if a / 2 % 2 else R.LOPER, 2.2)
	return v.klaar(_licht)

## Een berg koffers, want het hotel zit vol: van klein tot reusachtig, met een vlindernet, een paraplu en een verrekijker ertussen.
static func koffers(_p := {}) -> Art.Plaat:
	var v := Vel.new(0, 132, 116, 176)
	# wat erachter uit steekt: een net, en een paraplu
	v.lijn([[58, 262], [74, 160]], 2.4, R.HOUT, 3.0)
	for a in 40:
		var h := TAU * a / 40.0
		v.bol(77 + cos(h) * 9.0, 149 + sin(h) * 11.0, 1.2, 1.2, R.GOUD, 2.6)
	for y in range(139, 160): for x in range(69, 86): if Vector2((x + 0.5 - 77) / 8.0, (y + 0.5 - 149) / 10.0).length() < 1.0 and (posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0): v.zet(x, y, R.PAPIER, 1.8)
	# de achterste stapel
	koffer(v, 34, 266, 60, 42, R.LEER, 0.0, "hut")
	koffer(v, 36, 222, 48, 28, R.BLAUW, -1.5, "", [[-0.05, 0.34, 5.0, true, R.OKER], [0.78, 0.5, 3.0, false, R.ROZE]])
	koffer(v, 30, 192, 36, 20, R.ROZE, 3.0, "", [[0.0, 0.36, 3.4, false, R.GROEN]])
	koffer(v, 32, 169, 25, 15, R.OKER, 0.0, "hoed")
	koffer(v, 31, 150, 17, 10, R.GROEN, -7.0)
	# de stapel ernaast
	koffer(v, 84, 278, 50, 32, R.GROEN, 1.0, "", [[0.0, 0.32, 5.0, false, R.PAPIER], [-0.76, 0.5, 3.0, true, R.LOPER]])
	koffer(v, 80, 243, 38, 23, R.OKER, -3.0, "", [[0.05, 0.36, 3.6, true, R.BLAUW]])
	koffer(v, 84, 217, 26, 17, R.LEER, 4.0, "tas")
	# vooraan
	koffer(v, 26, 300, 48, 30, R.LOPER, 0.0, "", [[0.0, 0.34, 4.6, true, R.PAPIER]])
	koffer(v, 22, 267, 26, 15, R.GROEN, 2.0)
	koffer(v, 70, 302, 34, 21, R.BLAUW, -2.5, "", [[0.0, 0.36, 3.2, false, R.ROZE]])
	koffer(v, 99, 303, 20, 13, R.ROZE, 9.0)
	koffer(v, 68, 279, 20, 12, R.LEER, 0.0, "hoed")
	# de verrekijker, aan zijn riem over de hutkoffer
	v.lijn([[60, 226], [66, 244], [62, 250]], 1.4, R.LEER, 5.4, 0.2)
	for x0: int in [57, 64]:
		v.vak(x0, 249, x0 + 6, 258, R.IJZER, func(x: int, y: int) -> float: return 5.4 - (x - x0) * 0.35 + (1.2 if y in [251, 256] else 0.0))
		v.bol(x0 + 3, 258, 3.0, 1.6, R.BLAUW, 2.0)
	return v.klaar(_licht)

## Een kapstok van koper, met een bolhoed aan de ene kant. De haak rechts (102, 250) is vrij: daar hangt Enzo.
static func kapstok(_p := {}) -> Art.Plaat:
	var v := Vel.new(56, 222, 58, 98)
	for x1: int in [72, 100]: v.lijn([[86, 304], [x1, 315]], 2.4, R.GOUD, 3.6)
	v.lijn([[86, 300], [87, 317]], 2.6, R.GOUD, 3.0)
	v.lijn([[86, 308], [86, 234]], 3.0, R.GOUD, 2.8)
	for y: int in [262, 284, 302]: v.bol(86, y, 2.8, 1.8, R.GOUD, 2.0)
	v.bol(86, 231, 3.6, 3.6, R.GOUD, 2.4)
	v.lijn([[86, 250], [95, 254], [101, 251], [102, 246]], 2.0, R.GOUD, 2.6)
	v.lijn([[86, 250], [77, 254], [71, 251], [70, 246]], 2.0, R.GOUD, 3.4)
	v.lijn([[86, 242], [92, 241], [94, 237]], 1.8, R.GOUD, 2.6)
	v.lijn([[86, 242], [80, 241], [78, 237]], 1.8, R.GOUD, 3.4)
	v.bol(70, 246, 11.0, 2.6, R.IJZER, 6.0, 0.8)                              # de bolhoed
	for y in range(234, 246): for x in range(61, 80): if Vector2((x + 0.5 - 70) / 7.4, (y + 0.5 - 246) / 11.0).length() < 1.0: v.zet(x, y, R.IJZER if y < 243 else R.LOPER, (5.6 if y < 243 else 4.0) - (x - 70) * 0.11)
	return v.klaar(_licht)

# ------------------------------------------------------------------ aan de wand

## Drie klokken op een rij, allemaal met een andere tijd. beeld 1 tot 3: de wijzers tollen.
static func klokken(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(196, 50, 72, 32)
	for i in 3:
		var m := Vector2(210 + i * 22, 66)
		v.bol(m.x, m.y, 10.2, 10.2, R.GOUD, 3.0, 1.2)
		for y in range(-9, 9):
			for x in range(-9, 9):
				var d := Vector2(x + 0.5, y + 0.5).length()
				if d < 8.2: v.zet(int(m.x) + x, int(m.y) + y, R.PAPIER, 3.4 if d > 7.3 else 1.3)
		for a in 12:
			var h := TAU * a / 12.0
			v.zet(int(floor(m.x + cos(h) * 6.6)), int(floor(m.y + sin(h) * 6.6)), R.PAPIER, 6.0 if a % 3 == 0 else 4.4)
		var uur: float = [0.0, 0.34, 0.66][i] + k * 0.25 * (1 if i != 1 else -1)
		var minuut: float = [0.0, 0.18, 0.75][i] + k * 0.37
		for w: Array in [[uur, 3.8, 1.9], [minuut, 6.0, 1.2]]:
			var h: float = w[0] * TAU - PI / 2.0
			v.lijn([[m.x, m.y], [m.x + cos(h) * w[1], m.y + sin(h) * w[1]]], w[2], R.IJZER, 8.0, 0.0)
		v.zet(int(m.x), int(m.y), R.GOUD, 3.0)
	return v.klaar(_licht)

## Een oud schilderij van de zee, met een golf die wel erg bol is. beeld 1: de bult zakt weg, 2: twee ogen kijken over het water.
static func schilderij(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var q := Rect2i(12, 38, 44, 34)
	var v := Vel.new(q.position.x, q.position.y, q.size.x, q.size.y)
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, q.end.x):
			var rand := mini(mini(x - q.position.x, q.end.x - 1 - x), mini(y - q.position.y, q.end.y - 1 - y))
			if rand < 4:
				v.zet(x, y, R.GOUD, [3.4, 2.0, 3.8, 5.4][rand] + (0.7 if posmod(x + y, 5) == 0 and rand == 1 else 0.0))
				continue
			var u := x - 34.0
			var w := y - 55.0
			var c := Color("#C9B98E").lerp(Color("#8FA79C"), clampf((w + 13.0) / 14.0, 0.0, 1.0))
			if Ruis.wolk(x * 1.0, y * 2.0, 8.0, 3) > 0.60 and w < -3.0: c = c.lerp(Color("#E6DAB4"), 0.5)
			if w > 0.0: c = Color("#4E7377") if posmod(int(y * 2 + sin(x * 0.7) * 2.0), 5) else Color("#87A79F")
			var bult := Vector2((u + 3.0) / 10.0, (w - 3.0 - [0.0, 5.0, 3.0][k]) / 7.0).length()
			if bult < 1.0 and w < 4.0: c = Color("#2E4549") if bult < 0.8 or u < -3.0 else Color("#56736F")
			if k == 2: for ox: float in [-7.0, 1.0]: if Vector2(u - ox, w + 1.0).length() < 1.7: c = Color("#F3E6A8") if Vector2(u - ox, w + 1.0).length() > 0.7 else Color("#22343A")
			if u > 11.0 and u < 15.0 and w > -7.0 and w < 1.0 and u - 11.0 < (w + 8.0) * 0.5: c = Color("#EFE4CB")      # een bootje dat wegvaart
			if u > 9.0 and u < 17.0 and w >= 1.0 and w < 3.0: c = Color("#6B4B42")
			v.kleur(x, y, c)
	return v.klaar(_licht)

# ------------------------------------------------------------------ licht en blad

## Stof dat in de zon zweeft, in de baan licht op de trap. beeld 0 tot 3.
static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(120, 180, false, Image.FORMAT_RGBA8)
	for i in 26:
		var y := 156 + Ruis.heel(i, 1, 5) % 160
		var x := 126 + 4 - (y - 150) * 0.42 + (Ruis.punt(i, 2, 5) - 0.5) * 46.0
		x += sin(k * PI / 2.0 + i * 1.7) * 2.0
		y += roundi(cos(k * PI / 2.0 + i) * 1.4)
		if x < 20.0 or x > 138.0 or (i + k) % 4 == 0: continue
		img.set_pixel(clampi(int(x) - 20, 0, 119), clampi(y - 150, 0, 179), Color("#FFF8DC", 0.85 if i % 3 else 0.55))
	return Art.Plaat.new(img, 20, 150)

## Een palm in een koperen pot, in de hoek vooraan: hij valt over alles heen. Voetpunt: midden onder de pot.
static func palm(_p := {}) -> Art.Plaat:
	var v := Vel.new(-52, -104, 74, 106)
	for q: Array in [[-42, -42, 0.9], [-46, -66, 0.8], [-32, -86, 0.6], [-10, -98, 0.4], [14, -94, 0.3]]:
		var van := Vector2(2, -26)
		var naar := Vector2(q[0], q[1])
		var top := (van + naar) / 2.0 + Vector2(0, -20.0 * q[2] - 4.0)
		for i in 44:
			var t := i / 43.0
			var m := van.lerp(top, t).lerp(top.lerp(naar, t), t)
			var r := (top - van).lerp(naar - top, t).normalized()
			if i % 4 == 0 and i > 11:
				for s: int in [-1, 1]:                                        # losse blaadjes langs de nerf: je kijkt ertussendoor
					var l := 11.0 * sin(PI * clampf(t * 0.90 + 0.08, 0.0, 1.0)) + 2.0
					var uit := (r * 0.70 + Vector2(-r.y, r.x) * s * 0.75 + Vector2(0, 0.34)).normalized()
					v.lijn([[m.x, m.y], [m.x + uit.x * l, m.y + uit.y * l]], 1.9, R.LOOF, 3.6 if s < 0 else 2.4, 0.6)
			for a in 2: v.zet(int(m.x) + a, int(m.y), R.LOOF, 1.6 + a)
	for y in range(-28, 0):
		var w := 10.0 + 3.4 * sin((y + 28) / 28.0 * PI * 0.9) - (2.0 if y > -4 else 0.0)
		for x in range(-15, 15): if absf(x + 0.5) < w: v.zet(x, y, R.GOUD, 3.6 - (x + 0.5) / w * 1.5 + (1.0 if y in [-25, -24, -6] else 0.0) - (0.8 if y in [-27, -28] else 0.0))
	return v.klaar(func(_x: int, _y: int) -> float: return 1.2)
