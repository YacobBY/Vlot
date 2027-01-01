# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/spul3.gd"
## De huisjes van het beginscherm van Hup: een per hoofdstukje, en het dak is wat er in dat hoofdstukje gebeurt. Een kind in groep 2 leest nog niets: aan het dak zie je welk verhaaltje het is.
## stand: 0 slaapt (grijs: nog niet aan de beurt), 1 gewoon, 2 het licht brandt (uit). (0, 0) = het midden van de drempel; een huisje is ongeveer 46 breed en 56 hoog.
## Verhaal 1: soep (een kom), pet (een pan), boot (van papier), maan, das. Verhaal 2: mmm (een mat), meer mmm (een muts), binnen (een lamp), mier (een koffer), haltes (een paddenstoel).
## Verhaal 3: hees (een haan), vier stukken (een kom met brokken), lekukeku (een scheve zon), vijf uur (Koe, in slaap), kraai maar (de zon).

const MUUR := {"soep": "room_w", "pan": "blauw", "boot": "mint", "maan": "lila", "das": "panrood", "mat": "room_w", "muts": "lila", "lamp": "roze", "koffer": "", "paddo": "", "haan": "geel", "brokken": "room_w", "scheef": "blauw", "koe": "nacht", "zon": "groen"}

static func _muur(v: T7.Vat, k: String, licht: bool, hoog := 4.9) -> void:
	v.doos(Vector3(0, hoog, 0), Vector3(6.4, hoog, 4.2), k, "muur", {"rond": 0.9, "toon": -1})
	v.doos(Vector3(0, 0.5, 0.2), Vector3(7.0, 0.6, 4.8), "steen", "stoep", {"rond": 0.3, "toon": -1})
	# een ronde deur, en twee raampjes
	v.doos(Vector3(0, 2.9, 4.0), Vector3(1.9, 2.9, 0.7), "hout_d", "deur", {"rond": 0.5})
	v.bol(Vector3(0, 5.4, 4.0), Vector3(1.9, 1.7, 0.7), "hout_d", "deur", {"vloei": 0.3})
	v.stempel(Vector3(1.0, 3.2, 4.9), ["g"], {"g": ["goud", 1]}, {"diep": 3.0})
	for x: float in [-4.3, 4.3]:
		v.doos(Vector3(x, 5.2, 4.0), Vector3(1.55, 1.75, 0.55), "room_w", "kozijn%d" % int(x), {"rond": 0.3, "toon": -1})
		v.doos(Vector3(x, 5.2, 4.3), Vector3(1.05, 1.25, 0.5), "licht" if licht else "water", "ruit%d" % int(x), {"rond": 0.1, "toon": -1})
		v.stempel(Vector3(x, 5.2, 5.0), ["..d..", "..d..", "ddddd", "..d..", "..d.."], {"d": ["room_w", 3]}, {"diep": 3.0})

static func _zadel(v: T7.Vat, k: String, y: float, h: float, pannen := true) -> void:
	v.plaat(Vector3(0, y, 0), [[-8.0, 0], [8.0, 0], [7.4, 1.0], [0.6, h], [-0.6, h], [-7.4, 1.0]], 4.9, k, "dak", {"rond": 0.3, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if pannen and absf(fposmod(q.y + 0.3, 1.9) - 0.9) < 0.22 else (-1 if n.y > 0.5 else 0)})

static func huisje(wat: String, stand: int) -> Art.Plaat:
	var v := _vat()
	v.T = Transform3D(RECHT, Vector3.ZERO)
	var licht := stand == 2
	var boven: Array = []
	match wat:
		"koffer":                                                    # de koffer van Mier is zelf het huisje
			v.doos(Vector3(0, 5.6, 0), Vector3(8.2, 5.4, 4.4), "bruin", "koffer", {"rond": 1.3, "kl": func(q: Vector3, _n: Vector3) -> Variant:
				if absf(absf(q.x) - 4.6) < 0.7: return ["hout_d", 4]
				if absf(q.x) > 6.9 and (q.y > 3.4 or q.y < -3.4): return ["zongeel", 3]
				return ["hout_d", 3] if absf(q.y - 2.2) < 0.32 else 0})
			v.draad([Vector3(-2.4, 11.0, 0), Vector3(-2.0, 13.2, 0), Vector3(2.0, 13.2, 0), Vector3(2.4, 11.0, 0)], 0.75, "hout_d", "hengsel")
			_deurtje(v, licht)
		"paddo":
			v.draai(Vector3.ZERO, lijn_([[0, 0], [6.0, 0], [6.3, 1.0], [5.2, 4.0], [4.6, 8.0], [4.8, 11.0]]) + [[0, 11.0]], "steel_w", "steel", {"rond": 0.3, "toon": -1})
			var r := Vector3(10.6, 8.2, 9.4)
			v.bol(Vector3(0, 10.0, 0), r, "hoedrood", "hoed", {"kl": func(q: Vector3, n: Vector3) -> Variant:
				if n.y < -0.5: return ["lamel", 4]
				for s: Array in [[0, 0.8, 0.7, 2.2], [0.75, 0.5, 0.5, 1.9], [-0.75, 0.55, 0.5, 1.9], [0.35, 0.25, 0.95, 1.4], [-0.4, 0.3, 0.9, 1.4], [0.9, 0.15, 0.2, 1.3]]: if q.distance_to(Vector3(s[0], s[1], s[2]).normalized() * r) < float(s[3]): return ["stip_w", 3]
				return 0})
			v.doos(Vector3(0, 1.0, 0), Vector3(20, 9.2, 20), "", "hoed", {"weg": true, "rond": 0.0})
			_deurtje(v, licht)
		_:
			_muur(v, MUUR[wat], licht)
			_dak(v, wat, boven, licht)
	var p := v.klaar()
	for b: Array in boven: p = stapel([[p, 0, 0], b]) if not b.size() > 3 else stapel([b.slice(0, 3), [p, 0, 0]])
	p = op_grond(p, -4, 1, 25, 8)
	return p if stand > 0 else _slaapt(p)

static func _deurtje(v: T7.Vat, licht: bool) -> void:
	v.doos(Vector3(0, 2.9, 4.6), Vector3(1.9, 2.9, 1.2), "hout_d", "deur", {"rond": 0.5, "toon": 1})
	v.bol(Vector3(0, 5.4, 4.6), Vector3(1.9, 1.7, 1.2), "hout_d", "deur", {"vloei": 0.3, "toon": 1})
	v.stempel(Vector3(1.0, 3.2, 6.2), ["g"], {"g": ["goud", 1]}, {"diep": 4.0})
	v.doos(Vector3(0, 5.3, 5.6), Vector3(0.9, 0.9, 0.4), "licht" if licht else "water", "ruit", {"rond": 0.3, "toon": -1})

static func _dak(v: T7.Vat, wat: String, boven: Array, licht: bool) -> void:
	match wat:
		"soep":                                                      # een kom soep, met damp
			v.draai(Vector3(0, 9.4, 0), lijn_([[0, 0], [5.4, 0], [8.0, 2.2], [9.4, 5.2]]) + [[8.5, 5.4], [7.2, 2.8], [0, 1.4]], "email", "kom", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["blauw", 3] if q.y > 4.9 else (["blauw", 2] if absf(q.y - 2.9) < 0.45 else 0)})
			v.bus(Vector3(0, 13.9, 0), 0.25, 8.2, 8.2, "soep", "soep", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
				for b: Array in [[-3.4, 1.4, "wortel"], [3.0, -1.0, "wortel"], [0.2, 3.0, "kruid"], [4.6, 2.6, "kruid"], [-1.0, -3.2, "kruid"]]: if Vector2(q.x - b[0], q.z - b[1]).length() < 1.15: return [b[2], 3]
				return 0})
			boven.append([_damp(), 0, 0])
		"pan":                                                       # de pan van Krul, op zijn kop
			v.draai(Vector3(0, 8.6, 0), [[0, 7.6], [6.6, 7.6], [7.4, 6.8], [8.3, 1.2], [9.1, 0.9], [9.1, 0.0], [0, 0.0]], "pan", "pan", {"rond": 0.25, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["pan", 1] if q.y < 1.3 or (n.y > 0.7 and Vector2(q.x, q.z).length() > 5.2) else 0})
			v.staf(Vector3(8.0, 11.4, -1.5), Vector3(9.6, 11.8, -1.6), 0.7, 0.7, "pan", "hals")
			v.staf(Vector3(9.4, 11.8, -1.6), Vector3(13.4, 13.0, -2.0), 0.95, 1.25, "pansteel", "steel")
		"boot":
			v.bus(Vector3(0, 9.9, 0), 0.5, 6.4, 6.4, "hout", "balk", {"rond": 0.2})
			boven.append([load("res://onderdelen/hup/boot.gd")._maak("", 0, 0.37, 0.0), 0, -19])
		"maan":
			v.draai(Vector3(0, 9.2, 0), [[0, 0], [8.6, 0], [8.2, 1.0], [5.0, 4.4], [2.4, 8.4], [0.5, 12.4], [0, 12.6]], "paars", "dak", {"rond": 0.2, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["maangeel", 2] if Vector2(q.x - 3.0, q.y - 3.0).length() < 0.7 or Vector2(q.x + 2.4, q.y - 5.2).length() < 0.7 or Vector2(q.x + 4.8, q.y - 1.8).length() < 0.6 else (1 if absf(fposmod(q.y, 2.4) - 1.2) < 0.2 else 0)})
			var om: Array = []
			for i in 13: om.append([cos(PI * 0.58 + i * PI * 1.24 / 12.0) * 3.6, sin(PI * 0.58 + i * PI * 1.24 / 12.0) * 3.6])
			for i in 11: om.append([cos(PI * 1.72 - i * PI / 10.0) * 2.8 + 1.6, sin(PI * 1.72 - i * PI / 10.0) * 2.8 + 0.3])
			v.plaat(Vector3(0.6, 24.2, 0), om, 0.5, "maangeel", "maan", {"rond": 0.15, "toon": -2})
		"das":                                                       # het dak is zijn eigen kop: wit, met twee strepen en ronde oren
			v.bol(Vector3(0, 9.2, 0), Vector3(8.8, 8.6, 6.4), "email", "kop", {"kl": func(q: Vector3, n: Vector3) -> Variant:
				if n.y < -0.5: return 2
				return ["nacht", 3] if absf(absf(q.x) - 3.9 - q.y * 0.10) < 1.35 else 0})
			v.doos(Vector3(0, 0.4, 0), Vector3(20, 8.8, 20), "", "kop", {"weg": true, "rond": 0.0})
			for k: float in [-1.0, 1.0]:
				v.bol(Vector3(7.0 * k, 16.0, 0), Vector3(2.5, 2.5, 1.5), "email", "oor%d" % k)
				v.bol(Vector3(7.0 * k, 16.0, 1.0), Vector3(1.5, 1.5, 1.2), "nacht", "oor%d" % k)
				v.stempel(Vector3(3.9 * k, 12.4, 6.6), [".ww.", "wXXw", "wXXw", ".ww."] if not licht else [".ww.", "wLXw", "wXXw", ".ww."], {"w": ["email", 1], "X": Color("#2F2327"), "L": Color("#FFFFFF")}, {"diep": 4.0})
			v.bol(Vector3(0, 10.6, 6.2), Vector3(1.6, 1.1, 1.0), "nacht", "neus")
		"mat":                                                       # een gestreepte mat met franje
			v.plaat(Vector3(0, 9.3, 0), [[-8.6, -0.6], [0, 6.0], [8.6, -0.6], [8.6, 0.6], [0, 7.4], [-8.6, 0.6]], 5.2, "room_w", "mat", {"rond": 0.2, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant:
				if absf(n.z) > 0.7: return ["mat_b", 4]
				return ["mat_b", 3] if posmod(floori(q.z * 0.5 + 0.5), 2) == 0 else 0})
			for k: float in [-1.0, 1.0]: for i in 6: v.staf(Vector3(8.6 * k, 9.0, -4.6 + i * 1.85), Vector3(9.9 * k, 8.0, -4.6 + i * 1.85), 0.42, 0.34, "room_w", "franje")
			v.doos(Vector3(4.6, 14.2, -1.0), Vector3(0.9, 2.4, 0.9), "steen", "schoorsteen", {"rond": 0.2})
		"muts":
			v.bol(Vector3(0, 10.0, 0), Vector3(7.8, 9.2, 6.4), "muts", "muts", {"toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room_w", 3] if absf(q.y - 3.0) < 0.45 else (1 if absf(fposmod(q.x, 2.0) - 1.0) < 0.2 else 0)})
			v.doos(Vector3(0, 1.0, 0), Vector3(20, 8.4, 20), "", "muts", {"weg": true, "rond": 0.0})
			v.bus(Vector3(0, 10.4, 0), 1.3, 8.5, 8.3, "lila", "boord", {"rond": 0.7, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(fposmod(atan2(q.z, q.x) * 6.0, 1.2) - 0.6) < 0.2 else 0})
			v.bol(Vector3(0, 20.2, 0), Vector3(2.6, 2.6, 2.6), "bol", "bolletje")
		"lamp":                                                      # de kap van het lampje
			v.draai(Vector3(0, 9.0, 0), [[0, 9.6], [2.2, 9.6], [2.6, 8.8], [5.2, 4.6], [8.6, 0.4], [8.3, 0], [0, 0.4]], "licht" if licht else "roze", "kap", {"rond": 0.3, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(fposmod(atan2(q.z, q.x) * 3.0, 1.0) - 0.5) < 0.1 else (-1 if q.y < 1.2 else 0)})
			v.draai(Vector3(0, 18.2, 0), [[0, 0], [2.4, 0], [2.0, 1.6], [0, 1.8]], "hout_d", "dop", {"rond": 0.2})
			v.staf(Vector3(0, 19.6, 0), Vector3(0, 23.0, 0), 0.4, 0.4, "hout_d", "draad")
		"haan":
			_zadel(v, "stof_r", 9.2, 7.4)
			v.bol(Vector3(0, 17.6, 0), Vector3(3.4, 3.0, 2.8), "geel", "haan", {"toon": -1})
			v.bol(Vector3(0.4, 21.2, 0.3), Vector3(2.2, 2.2, 2.2), "geel", "haan", {"vloei": 1.0, "toon": -1})
			for q: Array in [[-1.0, 23.4, 1.1], [0.5, 24.0, 1.3], [1.9, 23.2, 1.1]]: v.bol(Vector3(q[0], q[1], 0.3), Vector3(1.0, q[2], 0.9), "rood", "kam", {"vloei": 0.4})
			v.staf(Vector3(2.0, 21.0, 1.0), Vector3(4.2, 20.4, 1.4), 1.0, 0.2, "oranje", "snavel")
			for q: Array in [["rood", 2.4], ["mint", 1.2], ["paars", 0.0]]: v.draad([Vector3(-2.6, 17.8, -0.4), Vector3(-5.4, 19.6 + q[1], -0.4), Vector3(-7.0, 18.0 + q[1], -0.4)], 0.95, q[0], "staart" + str(q[0]))
			v.stempel(Vector3(1.0, 21.6, 2.9), ["X"], {"X": Color("#3A2A26")}, {"diep": 3.0})
		"brokken":
			v.draai(Vector3(0, 9.4, 0), lijn_([[0, 0], [5.4, 0], [8.0, 2.2], [9.4, 5.2]]) + [[8.5, 5.4], [7.2, 2.8], [0, 1.4]], "blauw_d", "kom", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["geel", 3] if q.y > 4.7 else 0})
			for q: Array in [[-4.0, 15.0, 0.6, "room_w"], [0.6, 15.8, -2.0, "b_eend"], [4.2, 15.2, 0.4, "b_geit"], [0.2, 15.2, 2.8, "hoedrood"]]: v.doos(Vector3(q[0], q[1], q[2]), Vector3(2.3, 2.2, 1.7), q[3], "b" + str(q[3]), {"rond": 0.9, "toon": -1, "hoek": Vector3(0, 0, float(q[0]) * -0.06)})
		"scheef", "zon":
			_zadel(v, "hoedrood" if wat == "scheef" else "oranje", 9.2, 6.4)
			boven.append([_zonnetje(0.5 if wat == "scheef" else 0.0), 0, -44 if wat == "scheef" else -50, "achter"])
		"koe":                                                       # het dak is de kop van Koe, en die slaapt
			var vlek := func(q: Vector3, n: Vector3) -> Variant:
				if n.y < -0.5: return 2
				return ["bruin", 3] if Vector2((q.x + 4.6) / 3.6, (q.y - 4.2) / 4.0).length() < 1.0 or Vector2((q.x - 2.2) / 1.9, (q.y - 7.6) / 2.2).length() < 1.0 else 0
			v.bol(Vector3(0, 9.2, 0), Vector3(8.4, 8.4, 6.2), "room_w", "kop", {"kl": vlek})
			v.doos(Vector3(0, 0.4, 0), Vector3(20, 8.8, 20), "", "kop", {"weg": true, "rond": 0.0})
			for k: float in [-1.0, 1.0]:
				v.bol(Vector3(9.6 * k, 13.4, 0), Vector3(3.2, 1.6, 1.3), "room_w" if k > 0.0 else "bruin", "oor%d" % k, {"hoek": Vector3(0, 0, -0.35 * k)})
				v.draad([Vector3(4.0 * k, 16.4, 0), Vector3(5.2 * k, 18.4, 0), Vector3(4.8 * k, 20.6, 0)], 0.95, "papier", "hoorn%d" % k)
				v.stempel(Vector3(3.4 * k, 12.6, 6.4), ["X...X", ".XXX."], {"X": Color("#4F3D37")}, {"diep": 4.0})
			v.bol(Vector3(0, 10.2, 4.4), Vector3(4.6, 2.0, 2.6), "roze", "snuit")
			v.stempel(Vector3(0, 10.6, 7.2), ["n....n"], {"n": ["roze", 7]}, {"diep": 4.0})

static func _damp() -> Art.Plaat:
	var img := _leeg(28, 20)
	for i in 3: for j in 13:
		var x := 5 + i * 8 + roundi(sin(j * 0.7 + i * 1.4) * 1.6)
		if j > 10 and (i + j) % 2 == 0: continue
		img.set_pixel(x, 17 - j, Color("#FFFFFF"))
		img.set_pixel(x + 1, 17 - j, Color("#DAD5EC"))
	return Art.Plaat.new(img, -13, -47)

static func _zonnetje(om: float) -> Art.Plaat:
	var v := _vat(0.95)
	v.T = Transform3D(Basis(RECHT.x, RECHT.y * 1.414, RECHT.z) * Basis(Vector3.BACK, -om), Vector3.ZERO)
	for i in 11:
		var a := TAU * i / 11.0 + PI / 2.0
		v.plaat(Vector3(cos(a) * 5.4, sin(a) * 5.4, -0.4), [[-1.2, -0.8], [1.2, -0.8], [0, 2.4]], 0.3, "oranje", "straal%d" % i, {"hoek": Vector3(0, 0, a - PI / 2.0), "rond": 0.1, "toon": -1}).straal *= 1.5
	v.bus(Vector3.ZERO, 0.5, 5.0, 5.0, "zongeel", "zon", {"as": Basis(Vector3.RIGHT, PI / 2.0), "rond": 0.2, "toon": -2}).straal *= 1.5
	v.stempel(Vector3(0, 0.6, 1.0), ["X...X", "X...X", ".....", "lrrrl", ".lll."] if om == 0.0 else ["..X...", ".....X", "l.....", ".rl.X.", "..ll.."], {"X": Color("#4F3D37"), "r": Color("#F08E86"), "l": Color("#9C3A45")}, {"diep": 4.0})
	return v.klaar()

## Nog niet aan de beurt: alle kleur eruit, en licht, als een tekening in de mist.
static func _slaapt(p: Art.Plaat) -> Art.Plaat:
	var img := p.img.duplicate() as Image
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a < 0.9: continue
		var l := floorf(k.get_luminance() * 9.0) / 9.0
		img.set_pixel(x, y, Color("#8490A8").lerp(Color("#EEF2F7"), l))
	return Art.Plaat.new(img, p.dx, p.dy)
