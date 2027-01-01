# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/basis.gd"
## Wat er in verhaal 1 uit de bollen ploft, en wat Krul en zijn vrienden vasthouden: pen, nep, nap, pet, pan, kom, stoel, sok. Elk ding is een functie die zijn plaat geeft.
## (0, 0) = midden op de grond, behalve als er `boven` in de naam staat: dan is het de bovenkant van het hoofd van wie het vasthoudt.

static func _vat(maat := 1.0) -> T7.Vat:
	var v := T7.Vat.new()
	v.maat = maat
	return v

# ------------------------------------------------------------------ pet: pen, nep, nap, pet

const PEN_KLEUR := "blauw_d"

static func _penstuk(v: T7.Vat, onder: float) -> void:
	v.staf(Vector3(0, onder + 0.2, 0), Vector3(0, onder + 1.4, 0), 0.25, 0.5, "goud", "punt")
	v.draai(Vector3(0, onder + 1.2, 0), [[0, 0], [0.5, 0], [1.7, 3.0], [1.9, 3.4], [0, 3.4]], "goud", "punt", {"rond": 0.1})
	v.stempel(Vector3(0.9, onder + 2.4, 0.9), ["d", "d", "d"], {"d": ["goud", 6]})
	v.bus(Vector3(0, onder + 5.9, 0), 1.5, 2.0, 2.3, "nacht", "greep", {"rond": 0.2})

## Rechtop in het zand, zo groot als Krul.
static func pen(boven := false, schuin := -0.16, maat := 1.0) -> Art.Plaat:
	var v := _vat(maat)
	if boven: v.T = Transform3D(Basis(VOOR, schuin), Vector3(0, 0.6, 0))
	_penstuk(v, 0.0)
	v.bus(Vector3(0, 13.4, 0), 6.0, 2.5, 2.5, PEN_KLEUR, "huls", {"rond": 0.25})
	v.bus(Vector3(0, 7.7, 0), 0.5, 2.75, 2.75, "goud", "band", {"rond": 0.15})
	v.bus(Vector3(0, 13.6, 0), 0.4, 2.75, 2.75, "goud", "band2", {"rond": 0.15})
	v.bol(Vector3(0, 19.6, 0), Vector3(2.3, 1.7, 2.3), "goud", "dop")
	v.staf(Vector3(1.9, 18.6, -1.9), Vector3(1.9, 13.4, -1.9), 0.45, 0.4, "goud", "clip")
	v.bol(Vector3(1.9, 13.2, -1.9), Vector3(0.75, 0.75, 0.75), "goud", "clip")
	var p := v.klaar()
	return p if boven else op_grond(p, -2, 0.5, 7, 2.6)

## `n · e · p`: dezelfde pen, maar hij buigt slap om, als een sliert. Twee standen: hij zwabbert.
static func nep(n: int) -> Art.Plaat:
	var v := _vat()
	var w := 0.0 if n == 0 else 1.0
	var l := func(u: float, y: float) -> Vector3: return RECHTS * u + Vector3(0, y, 0)
	_penstuk(v, 0.0)
	var boog := [l.call(0, 7.0), l.call(-0.2, 11.0), l.call(0.4 + w * 0.3, 14.4 - w * 0.4), l.call(3.0 + w * 0.3, 16.6 - w * 0.7), l.call(6.6, 16.0 - w), l.call(9.0 + w * 0.4, 12.8 - w * 1.4), l.call(9.8 + w * 1.0, 9.0 - w * 1.4)]
	v.draad(boog, 2.35, PEN_KLEUR, "huls")
	v.bus(Vector3(0, 7.7, 0), 0.5, 2.75, 2.75, "goud", "band", {"rond": 0.15})
	var eind: Vector3 = boog[6]
	v.bol(eind + Vector3(0, -2.2, 0), Vector3(2.2, 1.8, 2.2), "goud", "dop")
	v.stempel(eind + Vector3(0, -4.4 - w * 0.5, 0), ["b", "b"], {"b": ["blauw_d", 5]}, {"vrij": true, "schuif": Vector2i(0, 4 + n * 3)})
	return op_grond(v.klaar(), -2, 0.5, 7, 2.6)

## `n · a · p`: een houten nap. 0 leeg, 1 er staat water in, 2 en 3 vol, met een kring (regen, of de tong van de poes).
static func nap(n: int) -> Art.Plaat:
	var v := _vat(1.06)
	var hoog: float = [0.0, 3.4, 5.0, 5.0][n]
	var nerf := func(q: Vector3, nn: Vector3) -> Variant:
		if nn.y < 0.2 and Vector2(q.x, q.z).length() < 5.0 + q.y * 0.35 - 0.6: return 1
		return 1 if absf(fposmod(q.y + sin(atan2(q.z, q.x) * 3.0) * 0.5, 2.2) - 1.1) < 0.2 else 0
	v.draai(Vector3.ZERO, lijn_([[0, 0], [3.4, 0], [6.0, 1.6], [7.5, 4.4], [7.9, 6.4]]) + [[7.1, 6.5], [6.4, 4.6], [5.0, 2.4], [3.0, 1.2], [0, 1.1]], "hout", "nap", {"rond": 0.14, "kl": nerf})
	if n > 0:
		var r := 5.7 if n == 1 else 6.6
		v.bus(Vector3(0, hoog, 0), 0.2, r, r, "water", "water", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			var a := Vector2(q.x + 0.6, q.z - 0.4).length()
			if n == 2 and absf(a - 2.0) < 0.42: return -2
			if n == 3 and absf(a - 4.2) < 0.42: return -2
			return -1 if q.x - q.z > 6.0 else 0})
	return op_grond(v.klaar(), -3, 2, 17, 6.5)

static func lijn_(p: Array) -> Array: return T7.lijn(p)

## De pet, als hij niet meer nodig is: hij valt boven op de pan. (0, 0) = de onderkant, dus zet hem op een hoofd of op de bodem van de pan.
static func pet(groot := 1.0) -> Art.Plaat:
	var v := _vat(groot)
	var d := Basis(Vector3.UP, -0.18)
	var naad := func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x) / TAU * 6.0
		return 1 if absf(a - roundf(a)) * Vector2(q.x, q.z).length() < 0.34 and q.y > 1.6 else 0
	v.bol(Vector3(0, 1.0, 0), Vector3(6.6, 6.6, 6.6), "rood", "pet", {"kl": naad, "as": d})
	v.doos(Vector3(0, -5.0, 0), Vector3(9, 5.2, 9), "", "pet", {"weg": true, "rond": 0.0})
	v.bol(Vector3(7.6, 0.7, 1.6), Vector3(5.8, 0.9, 5.6), "geel", "klep", {"as": d * Basis(Vector3.BACK, -0.10)})
	v.bus(Vector3(0, 0.9, 0), 0.7, 6.8, 6.7, "stof_r", "rand", {"rond": 0.15})
	v.bol(Vector3(0, 7.7, 0), Vector3(1.1, 0.8, 1.1), "geel", "knoop")
	return v.klaar()

# ------------------------------------------------------------------ bij Das

## Een kom van wit email met een blauwe rand. 0 leeg, 1 vol soep, 2 vol met een ander bubbeltje, 3 leeggegeten (een lik en een lepel).
static func kom(n: int, maat := 0.76) -> Art.Plaat:
	var v := _vat(maat)
	var band := func(q: Vector3, nn: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 4.4 + q.y * 0.42 - 0.5 and q.y > 0.9 and nn.y > -0.2 and q.y < 6.1: return 1
		if q.y > 6.0: return ["blauw", 3]
		return ["blauw", 2] if absf(q.y - 3.4) < 0.42 else 0
	v.draai(Vector3.ZERO, lijn_([[0, 0], [3.0, 0], [3.2, 0.7], [5.4, 2.2], [6.7, 4.6], [7.1, 6.4]]) + [[6.3, 6.5], [5.8, 4.8], [4.4, 2.6], [2.6, 1.6], [0, 1.5]], "email", "kom", {"rond": 0.14, "kl": band})
	if n in [1, 2]:
		v.bus(Vector3(0, 5.3, 0), 0.2, 6.1, 6.1, "soep", "soep", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			if Vector2(q.x - 2.4, q.z + 1.2).length() < 1.15: return ["wortel", 3]
			if Vector2(q.x + 2.6, q.z - 0.6).length() < 1.0: return ["wortel", 4]
			if Vector2(q.x + 0.2, q.z + 3.4).length() < 0.8 or Vector2(q.x - 0.4, q.z - 2.9).length() < 0.8: return ["kruid", 3]
			if absf(Vector2(q.x - (1.0 if n == 1 else -1.4), q.z - (1.4 if n == 1 else 2.0)).length() - 0.9) < 0.3: return -2
			return -1 if q.x - q.z > 5.6 else 0})
	if n == 3: v.bus(Vector3(0, 1.9, 0), 0.15, 3.0, 3.0, "soep", "lik", {"rond": 0.05})
	if maat > 1.0: return v.klaar()
	return op_grond(v.klaar(), -2, 1.2, 11, 4.2)

## De lepel die in een kom staat.
static func lepel() -> Art.Plaat:
	var v := _vat(0.9)
	v.staf(Vector3(0, 0, 0), Vector3(3.6, 8.6, -2.6), 0.5, 0.62, "hout", "steel")
	v.bol(Vector3(3.8, 9.2, -2.8), Vector3(0.9, 0.9, 0.9), "hout", "steel")
	return v.klaar()

## Een stoel bij de tafel van Das: daar zit Eend op, en dat vindt ze heel bijzonder. De zitting is op 7 voxels hoog (14 pixels boven de grond).
static func stoel(draai := 0, om := 0.0, maat := 1.0) -> Art.Plaat:
	var v := _vat(maat)
	v.T = Transform3D(Basis(RECHTS if om == 0.0 else VOOR, om) * Basis(Vector3.UP, [0.0, -PI / 2, PI, PI / 2][draai]), Vector3.ZERO)
	for q: Array in [[-3.4, -3.4, 16.0], [-3.4, 3.4, 16.0], [3.4, -3.4, 6.4], [3.4, 3.4, 6.4]]: v.staf(Vector3(q[0], 0.4, q[1]), Vector3(q[0] * (0.94 if q[2] < 9 else 1.16), q[2], q[1]), 0.72, 0.72, "hout_d", "poot%d%d" % [int(q[0]), int(q[1])])
	v.doos(Vector3(0, 7.0, 0), Vector3(4.5, 0.75, 4.5), "hout", "zit", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.7 and absf(fposmod(q.z + 0.4, 2.2) - 1.1) < 0.18 else 0})
	for y: float in [11.0, 14.4]: v.doos(Vector3(-3.95, y, 0), Vector3(0.45, 1.15, 3.6), "hout", "leun%d" % int(y), {"rond": 0.3})
	v.bol(Vector3(-4.0, 16.6, -3.4), Vector3(0.95, 0.95, 0.95), "rood", "bol1")
	v.bol(Vector3(-4.0, 16.6, 3.4), Vector3(0.95, 0.95, 0.95), "rood", "bol2")
	return v.klaar()

static func _streep(q: Vector3) -> Variant:
	var k := posmod(floori(q.y * 0.55 + 0.2), 2)
	return ["sok_b", 3] if k == 0 else 0

## De sok van Geit wordt een zeef: Das houdt hem boven de pan, en de soep loopt er schoon doorheen. n: 0 leeg (hangt), 1 en 2 er loopt soep door. (0, 0) = waar de soep terechtkomt.
static func sok_zeef(n: int) -> Art.Plaat:
	var v := _vat()
	var l := func(u: float, y: float) -> Vector3: return RECHTS * u + Vector3(0, y, 0)
	var dik := 2.9 if n == 0 else 3.9
	v.T = Transform3D(Basis.IDENTITY, Vector3(0, 3.2, 0))
	var kl := func(q: Vector3, _n: Vector3) -> Variant: return _streep(q)
	v.staf(l.call(0, 15.4), l.call(0, 7.6), 3.4, dik, "sok_o", "sok", {"kl": kl})
	v.staf(l.call(0, 7.0), l.call(3.4, 4.4), dik, dik * 0.92, "sok_o", "sok", {"vloei": 2.0, "kl": kl})
	v.bol(l.call(5.0, 3.8), Vector3(2.9, 2.5, 2.9), "sok_b", "teen", {"vloei": 1.0})
	v.bol(l.call(-1.6, 5.6), Vector3(2.5, 2.5, 2.5), "sok_b", "hiel")
	v.bus(Vector3(0, 17.0, 0), 1.9, 3.5, 3.9, "sok_o", "boord", {"rond": 0.4, "kl": func(q: Vector3, nn: Vector3) -> Variant:
		if nn.y > 0.7: return ["soep", 3] if n > 0 and Vector2(q.x, q.z).length() < 3.0 else (["sok_o", 7] if Vector2(q.x, q.z).length() < 2.9 else 0)
		return 2 if absf(fposmod(atan2(q.z, q.x) * 3.2, 1.2) - 0.6) < 0.22 else 0})
	v.T = Transform3D.IDENTITY
	if n > 0:
		v.draad([l.call(3.6, 5.0), l.call(3.8 + (0.2 if n == 2 else -0.1), 3.0), l.call(3.7, 0.2)], 0.9, "soep", "straal")
		v.draad([l.call(0.4, 6.4), l.call(0.3, 3.0), l.call(0.4, 0.4)], 0.5, "soep", "straal2")
		T7.druppels(v, l.call(3.7, 0.4), [[-5 - n, 1 - n * 2], [5 + n, 0 - n], [1, 3]], "soep")
		v.stempel(l.call(5.2, 7.4), [["s.", ".s"], [".s", "s."]][n - 1], {"s": ["soep", 2]}, {"vrij": true, "rand": false})
	return v.klaar()

## Kruls pan op het vuur bij Das, rechtop nu, met soep erin. Hoort waar de ketel stond. 4 beeldjes: bubbels.
static func pan_vuur(n: int) -> Art.Plaat:
	var v := _vat(1.0)
	v.draai(Vector3.ZERO, [[0, 0], [7.2, 0], [7.9, 0.7], [8.6, 8.2], [9.4, 8.6], [9.3, 9.4], [8.0, 9.2], [7.2, 1.4], [0, 1.2]], "pan", "pan", {"rond": 0.16, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if Vector2(q.x, q.z).length() < 7.9 and q.y > 1.0 and q.y < 9.0 and Vector2(q.x, q.z).length() < 7.0 + q.y * 0.1 else 0})
	v.bus(Vector3(0, 7.6, 0), 0.2, 7.7, 7.7, "soep", "soep", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		for b: Array in [[-2.5, 2.0, 1.2, "wortel"], [3.2, -0.5, 1.2, "wortel"], [0.2, -4.0, 1.0, "kruid"], [-4.6, -1.4, 0.9, "kruid"], [1.6, 4.2, 0.9, "kruid"]]:
			if Vector2(q.x - b[0] - sin(n * 1.57 + b[1]) * 0.6, q.z - b[1]).length() < b[2]: return [b[3], 3]
		var bel: Array = [[-0.4, 0.4], [3.0, 3.0], [-3.6, 4.0], [4.4, -3.6]][n]
		return -2 if absf(Vector2(q.x - bel[0], q.z - bel[1]).length() - 1.2) < 0.34 else (-1 if q.x - q.z > 7.0 else 0)})
	v.staf(Vector3(6.4, 8.0, -6.4), Vector3(8.6, 8.8, -8.6), 0.7, 0.7, "pan", "hals")
	v.staf(Vector3(8.4, 8.7, -8.4), Vector3(14.0, 10.4, -14.0), 0.95, 1.25, "pansteel", "steel")
	return v.klaar()

# ------------------------------------------------------------------ wat Eend bedenkt: een wolkje boven haar kop

## Een denkwolk met twee belletjes eronder. (0, 0) = de bovenkant van haar kop.
static func wolk() -> Art.Plaat:
	var img := Image.create_empty(68, 64, false, Image.FORMAT_RGBA8)
	var bollen := [[34, 26, 20, 17], [18, 28, 13, 12], [50, 28, 13, 12], [25, 15, 12, 10], [43, 15, 12, 10], [24, 38, 12, 9], [44, 38, 12, 9]]
	var in_ := func(x: float, y: float, m: float) -> bool:
		for q: Array in bollen: if pow((x - q[0]) / (q[2] + m), 2) + pow((y - q[1]) / (q[3] + m), 2) <= 1.0: return true
		return false
	for y in 64: for x in 68:
		if in_.call(x + 0.5, y + 0.5, 0.0):
			var k := Color("#FFFFFF")
			if not in_.call(x + 2.5, y + 5.5, 0.0) or not in_.call(x - 0.5, y + 4.5, 0.0): k = Color("#E4DFF0")
			elif not in_.call(x - 2.5, y + 2.5, 0.0): k = Color("#F3F0F8")
			img.set_pixel(x, y, k)
		elif in_.call(x + 0.5, y + 0.5, 1.15): img.set_pixel(x, y, Color("#A79CC0"))
	for q: Array in [[33, 52, 3.6, 2.8], [35, 59, 2.0, 1.7]]:
		for y in 64: for x in 68:
			var d := pow((x + 0.5 - q[0]) / (q[2] + 1.0), 2) + pow((y + 0.5 - q[1]) / (q[3] + 1.0), 2)
			if d <= 1.0: img.set_pixel(x, y, Color("#FFFFFF") if pow((x + 0.5 - q[0]) / q[2], 2) + pow((y + 0.5 - q[1]) / q[3], 2) <= 1.0 else Color("#A79CC0"))
	return Art.Plaat.new(img, -34, -64)

static func in_wolk(p: Art.Plaat, dx := 0, dy := -26) -> Art.Plaat: return stapel([[wolk(), 0, 0], [p, dx, dy]])

## Wat Eend verder nog roept: een plaatje uit de woordvellen van de andere tekenaar, in een grotere wolk, met het midden in het midden.
static func denk(vel: String, woord: String) -> Art.Plaat:
	var p := uit_kast("beeld/" + vel, woord)
	var i := p.img.duplicate() as Image
	for y in i.get_height(): for x in i.get_width(): if i.get_pixel(x, y).a < 0.9: i.set_pixel(x, y, Color(0, 0, 0, 0))      # zonder schaduw: het zweeft
	i = i.get_region(i.get_used_rect())
	var w := wolk()
	var g := w.img.duplicate() as Image
	var b := maxi(68, i.get_width() + 22)
	var h := maxi(64, i.get_height() + 32)
	var uit := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h: for x in b:                                       # de wolk zelf wordt groter, de belletjes eronder niet
		var bron := Vector2i(int((x + 0.5) * 68.0 / b), int((y + 0.5) * 48.0 / (h - 16))) if y < h - 16 else Vector2i(x - (b - 68) / 2, y - h + 64)
		if bron.x >= 0 and bron.x < 68 and bron.y < 64: uit.set_pixel(x, y, g.get_pixelv(bron))
	uit.blend_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), Vector2i((b - i.get_width()) / 2, (h - 16 - i.get_height()) / 2 + 1))
	return Art.Plaat.new(uit, -b / 2, -h)

## Een stoel, en hij valt om.
static func denk_stoel(n: int) -> Art.Plaat:
	match n:
		0: return in_wolk(stoel(0, 0.0, 0.74), 0, -26)
		1: return in_wolk(stoel(0, 0.50, 0.74), 1, -27)
	return in_wolk(_lig_stoel(), 21, -36)

static func _lig_stoel() -> Art.Plaat:
	var v := _vat(0.74)
	v.T = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)) * Basis(Vector3.UP, PI / 2), Vector3(0, 4.0, 7.0))
	for q: Array in [[-3.4, -3.4, 16.0], [-3.4, 3.4, 16.0], [3.4, -3.4, 6.4], [3.4, 3.4, 6.4]]: v.staf(Vector3(q[0], 0.4, q[1]), Vector3(q[0], q[2], q[1]), 0.72, 0.72, "hout_d", "poot%d%d" % [int(q[0]), int(q[1])])
	v.doos(Vector3(0, 7.0, 0), Vector3(4.5, 0.75, 4.5), "hout", "zit", {"rond": 0.5})
	for y: float in [11.0, 14.4]: v.doos(Vector3(-3.9, y, 0), Vector3(0.45, 1.15, 3.6), "hout", "leun%d" % int(y), {"rond": 0.3})
	v.bol(Vector3(-3.6, 16.6, -3.4), Vector3(0.95, 0.95, 0.95), "rood", "bol1")
	v.bol(Vector3(-3.6, 16.6, 3.4), Vector3(0.95, 0.95, 0.95), "rood", "bol2")
	return v.klaar()

## Een paraplu, en hij klapt om.
static func denk_paraplu(n: int) -> Art.Plaat:
	var v := _vat(0.82)
	v.T = Transform3D(Basis(VOOR, -0.14 if n != 1 else 0.06), Vector3(0, -3.0, 0))
	var t := v.T
	if n < 2:
		v.T = t * Transform3D(Basis.IDENTITY, Vector3(0, 9.6, 0))
		T7._schermdak(v, 8.4, 5.2 if n == 0 else 2.4, "rood")
	else:
		v.T = t * Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 14.6, 0))
		T7._schermdak(v, 7.4, 6.6, "rood")
	v.T = t
	v.staf(Vector3(0, 0.6, 0), Vector3(0, 16.0 if n < 2 else 9.0, 0), 0.36, 0.36, "nacht", "stok")
	if n < 2: v.staf(Vector3(0, 14.6 if n == 0 else 12.2, 0), Vector3(0, 16.4 if n == 0 else 13.6, 0), 0.5, 0.3, "nacht", "punt")
	v.draad([Vector3(0, 2.2, 0), Vector3(0, -0.4, 0), Vector3(0.5, -1.8, -0.5), Vector3(1.5, -2.0, -1.5), Vector3(2.0, -0.8, -2.0)], 0.6, "hout", "haak")
	return in_wolk(v.klaar(), 0, -25)

## Een pannenkoek in haar slaap: rond en geel (bijna een maan), en dan klapt hij dubbel. Hij geeft een beetje licht.
static func denk_pannenkoek(n: int) -> Art.Plaat:
	var v := _vat()
	var vlekjes := func(q: Vector3, nn: Vector3) -> Variant:
		if absf(nn.y) < 0.4: return ["korst", 3]
		var r := Vector2(q.x, q.z).length()
		if r > 6.5: return ["korst", 3]
		return ["korst", 2] if Ruis.vlek(q.x + 20.0, q.z + 9.0, 2.6, 4) > 0.60 else 0
	if n == 0:
		v.T = Transform3D(Basis(RECHTS, 0.75), Vector3.ZERO)
		v.bus(Vector3.ZERO, 0.55, 7.4, 7.4, "licht", "koek", {"rond": 0.4, "kl": vlekjes})
	elif n == 1:
		v.T = Transform3D(Basis(RECHTS, 0.75), Vector3.ZERO)
		v.bus(Vector3.ZERO, 0.55, 7.4, 7.4, "licht", "koek", {"rond": 0.4, "kl": vlekjes})
		v.doos(Vector3(0, 0, 0) + VOOR * -8.0, Vector3(20, 20, 8), "", "koek", {"weg": true, "as": Basis(RECHTS, Vector3.UP, VOOR)})
		v.T = Transform3D(Basis(RECHTS, 0.75 + 1.25), Vector3.ZERO)
		v.bus(Vector3(0, 0, 0), 0.55, 7.4, 7.4, "licht", "klep", {"rond": 0.4, "kl": vlekjes})
		v.doos(VOOR * 8.0, Vector3(20, 20, 8), "", "klep", {"weg": true, "as": Basis(RECHTS, Vector3.UP, VOOR)})
	else:
		v.T = Transform3D(Basis(RECHTS, 0.75), Vector3.ZERO)
		v.bus(Vector3(0, 0.0, 0), 1.1, 7.4, 7.4, "licht", "koek", {"rond": 0.9, "kl": vlekjes})
		v.doos(VOOR * -8.0, Vector3(20, 20, 8), "", "koek", {"weg": true, "as": Basis(RECHTS, Vector3.UP, VOOR)})
	return in_wolk(v.klaar(), 0, -38)

## Een kussen, en de veren vliegen eruit (verhaal 2).
static func denk_kussen(n: int) -> Art.Plaat:
	var v := _vat(0.94)
	v.T = Transform3D(Basis(VOOR, 0.0 if n == 0 else -0.22), Vector3.ZERO)
	var f := 1.0 if n < 2 else 0.82
	v.doos(Vector3(0, 2.6, 0), Vector3(6.2 * f, 2.3 * f, 6.2 * f), "lila", "kussen", {"rond": 2.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room_w", 3] if absf(fposmod(q.x, 4.2) - 2.1) < 0.5 else 0})
	for k: Array in [[1, 1], [1, -1], [-1, 1], [-1, -1]]: v.bol(Vector3(6.2 * k[0] * f, 2.6, 6.2 * k[1] * f), Vector3(0.9, 0.9, 0.9), "geel", "kwast%d%d" % k)
	var p := v.klaar()
	if n > 0:
		var w := Image.create_empty(60, 50, false, Image.FORMAT_RGBA8)
		for q: Array in ([[14, 12], [40, 8], [47, 20]] if n == 1 else [[6, 14], [18, 4], [32, 2], [46, 6], [53, 18], [10, 28], [50, 30], [26, 12]]):
			for s: Array in [[0, 0], [1, 0], [0, 1], [1, 1], [2, 1], [1, 2], [2, 2], [3, 2], [2, 3], [3, 3], [4, 3], [4, 4]]: w.set_pixel(q[0] + s[0], q[1] + s[1], Color("#F7F1E6"))
			for s: Array in [[2, 0], [3, 1], [4, 2], [5, 3], [0, 2], [1, 3], [2, 4], [3, 4], [5, 5], [6, 6]]: if q[0] + s[0] < 60: w.set_pixel(q[0] + s[0], q[1] + s[1], Color("#8E82A8"))
		p = stapel([[p, 0, 0], [Art.Plaat.new(w, -30, -34), 0, 0]])
	return in_wolk(p, 0, -28)
