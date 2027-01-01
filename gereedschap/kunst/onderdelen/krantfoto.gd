# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Foto's voor de krant van De Bron, in beeld/krantfoto.png + .json. `bak.sh krantfoto`. Een foto is 120 x 90 met een wit randje van drie; (0, 0) = linksboven.
##   hele_foto (262 x 196) is de gracht op dinsdagavond, zoals Meeuw hem nam. `bult` en `boomstam` zijn er letterlijk uitsneden van, met dezelfde korrel: het kind schuift in hoofdstukje 4 zelf
##   een kader over de hele foto. Waar je kunt snijden staat in `UITSNEDE`, en in krantfoto.json bij `uitsnede` als [x, y, b, h] op de plaat: bult boomstam verrekijker hoed eend.
##   achterkant: 120 x 90, leeg (hoofdstukje 1: het kind draait de foto om).   rol: de hele foto, opgerold, in kleur (hoofdstukje 4)
##   de lijst:      brug_regen pont_vol broers reiger_microfoon rij_kiosk otter_roer lege_steiger papegaai_raam fles vuurtoren_meeuwen
##   uit verhaal 1: hotel_vlaggen kraampje mussen (hoofdstukje 2), pont_touwen brood_doek donkere_overkant otter_pet (3), onder_de_stam (5: de laatste foto van Meeuw, met iets lichts onder de stam)
##   uit verhaal 2: brug_dag twee_ramen twee_pakjes, en `broers`
## Ze zijn genomen in Monding zelf: de plekken, de dingen en de dieren komen uit kast/. Verandert daar iets, bak dan opnieuw.
## Een foto is een Doek: teken er in kleur op, zo groot als je wilt (`maal`); `grijs()` maakt hem klein en grijs, `_afdruk()` korrelig. Vlug kijken: FOTO=fles BAK_UIT=<map> ./bak.sh krantfoto
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dingen := preload("res://onderdelen/tas7.gd")
const Penseel := preload("res://tas/penseel.gd")

const B := 114
const H := 84
const RAND := 3
const WIT := Color("#FAF7F0")
const GROOT := Vector2i(262, 196)
## Waar je kunt snijden in de hele foto (zonder randje), en wat een lezer daar dan in ziet.
const UITSNEDE := {"bult": Rect2i(74, 56, 114, 84), "boomstam": Rect2i(148, 56, 114, 84), "verrekijker": Rect2i(0, 0, 114, 84), "hoed": Rect2i(148, 0, 114, 84), "eend": Rect2i(0, 112, 114, 84)}
const GRIJZEN := 14

class Doek extends RefCounted:
	static var bestand := {}

	static func kast(pad: String) -> Variant:
		if not bestand.has(pad):
			var echt := ProjectSettings.globalize_path("res://").path_join("../../kast").path_join(pad).simplify_path()
			if pad.ends_with(".png"):
				var img := Image.load_from_file(echt)
				img.convert(Image.FORMAT_RGBA8)
				bestand[pad] = img
			else: bestand[pad] = JSON.parse_string(FileAccess.get_file_as_string(echt))
		return bestand[pad]

	static func stuk(vel: String, naam: String) -> Art.Plaat:
		var q: Dictionary = kast(vel + ".json")["platen"][naam]
		return Art.Plaat.new((kast(vel + ".png") as Image).get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

	var img: Image
	var b := 0
	var h := 0
	var na := Callable()               ## (x, y, licht) -> licht, op de kleine foto
	var van := 0.03                    ## de donkerste en de lichtste grijzen worden op deze twee gezet (zoals in een donkere kamer)
	var tot := 0.97
	var gamma := 1.0                   ## onder de 1 worden de middentinten lichter
	var vignet := 0.35
	var korrel := 0.055
	var vaag := 0.0
	var scherp := 0.0

	var fb := B                        ## hoe groot de foto wordt, zonder randje
	var fh := H

	func _init(maal := 1.0, breed := B, hoog := H) -> void:
		fb = breed
		fh = hoog
		b = roundi(fb * maal)
		h = roundi(fh * maal)
		img = Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

	## Een stuk van een plek, met linksboven (x0, y0), en de dingen [id, plaat] die er staan.
	func plek(id: String, x0: int, y0: int, dingen: Array = [], welke := "achter") -> void:
		img.blit_rect(kast("plekken/%s/%s.png" % [id, welke]), Rect2i(x0, y0, b, h), Vector2i.ZERO)
		for d: Array in dingen: plek_ding(id, x0, y0, d[0], d[1])

	func plek_ding(id: String, x0: int, y0: int, ding: String, naam: String) -> void:
		var p: Dictionary = kast("plekken/%s/plek.json" % id)
		for q: Dictionary in p["dingen"]:
			if q["id"] != ding: continue
			var v := Vector2(p["oorsprong"][0] + (q["x"] - q["z"]) * 2.0, p["oorsprong"][1] + q["x"] + q["z"] - 2.0 * q["y"]).round()
			plaat(stuk("plekken/%s/dingen" % id, naam), int(v.x) - x0, int(v.y) - y0)

	func plaat(p: Art.Plaat, x: int, y: int, kleur := Color.WHITE, maat := 1.0) -> void:
		var i := p.img
		if maat != 1.0:
			i = i.duplicate()
			i.resize(maxi(1, roundi(i.get_width() * maat)), maxi(1, roundi(i.get_height() * maat)), Image.INTERPOLATE_BILINEAR if maat > 1.0 else Image.INTERPOLATE_LANCZOS)
			p = Art.Plaat.new(i, roundi(p.dx * maat), roundi(p.dy * maat))
		if kleur != Color.WHITE:
			i = i.duplicate()
			for yy in i.get_height(): for xx in i.get_width(): i.set_pixel(xx, yy, i.get_pixel(xx, yy) * kleur)
		img.blend_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), Vector2i(x + p.dx, y + p.dy))

	func dier(wie: String, houding: String, kijkt: int, x: int, y: int, kleur := Color.WHITE, maat := 1.0) -> void: plaat(stuk("beeld/dieren/" + wie, "%s/%s/%d" % [wie, houding, kijkt]), x, y, kleur, maat)
	func portret(wie: String, gevoel: String, mond: String, x: int, y: int, kleur := Color.WHITE) -> void: plaat(stuk("beeld/portretten/" + wie, "%s/%s/%s" % [wie, gevoel, mond]), x, y, kleur)

	## f(x, y) geeft een grijs (0..1), of een Color, of null.
	func vul(f: Callable, vak := Rect2i()) -> void:
		if vak.size == Vector2i.ZERO: vak = Rect2i(0, 0, b, h)
		vak = vak.intersection(Rect2i(0, 0, b, h))
		for y in range(vak.position.y, vak.end.y):
			for x in range(vak.position.x, vak.end.x):
				var k: Variant = f.call(x, y)
				if k == null: continue
				img.set_pixel(x, y, Color(k, k, k) if k is float else k)

	## De foto in grijzen van 0 tot 1, nog zonder korrel.
	func grijs() -> PackedFloat32Array:
		var i := img.duplicate() as Image
		if b != fb: i.resize(fb, fh, Image.INTERPOLATE_LANCZOS)
		var l := PackedFloat32Array()
		l.resize(fb * fh)
		for y in fh:
			for x in fb:
				var k := i.get_pixel(x, y)
				l[y * fb + x] = k.r * 0.32 + k.g * 0.57 + k.b * 0.11
		if vaag > 0.0: l = wazig(l, vaag, fb, fh)
		if scherp > 0.0:
			var w := wazig(l, 1.0, fb, fh)
			for j in l.size(): l[j] += (l[j] - w[j]) * scherp
		var op := l.duplicate()
		op.sort()
		var lo := op[int(op.size() * 0.012)]
		var hi := op[int(op.size() * 0.985)]
		for y in fh:
			for x in fb:
				var j := y * fb + x
				var v := lerpf(van, tot, pow(clampf((l[j] - lo) / maxf(hi - lo, 0.01), 0.0, 1.0), gamma))
				if na.is_valid(): v = na.call(x, y, v)
				var d := Vector2((x - fb * 0.5) / (fb * 0.5), (y - fh * 0.5) / (fh * 0.5))
				l[j] = v * (1.0 - vignet * clampf(d.length_squared() * 0.5 - 0.18, 0.0, 1.0))
		return l

	static func wazig(l: PackedFloat32Array, r: float, bb: int, hh: int) -> PackedFloat32Array:
		var uit := l
		for _i in maxi(1, roundi(r)):
			var w := PackedFloat32Array()
			w.resize(bb * hh)
			for y in hh:
				for x in bb:
					var s := 0.0
					for o: Array in [[0, 0, 4], [1, 0, 2], [-1, 0, 2], [0, 1, 2], [0, -1, 2], [1, 1, 1], [-1, 1, 1], [1, -1, 1], [-1, -1, 1]]: s += uit[clampi(y + o[1], 0, hh - 1) * bb + clampi(x + o[0], 0, bb - 1)] * o[2]
					w[y * bb + x] = s / 16.0
			uit = w
		return uit

## Otter van de pont zonder pet, en zijn pet los: voor de foto waarop hij hem in zijn handen heeft.
class Blootshoofds extends "res://kern/dieren/otter@pont_portret.gd":
	var los := false
	func _kapiteinspet() -> void:
		if los: super()
		else: for q: Array in [[38, 33, 31, 28], [44, 31, 43, 25], [50, 32, 55, 27]]: d.lijn(q[0], q[1], q[2], q[3], C["b"], 2)      # zijn haar staat nog overeind
	func teken(g: String, alleen_pet: bool) -> Image:
		los = alleen_pet
		C = load("res://kern/dier.gd").laad("otter@pont").C
		kind = "otter@pont"
		trek = maten()["trek"]
		d = load("res://kern/portret_doek.gd").new()
		gevoel = g
		oor = STAND[g]["oor"]
		if alleen_pet: _kapiteinspet()
		else: _bouw([[]], float(STAND[g]["dy"]))
		return d.beeld()

## Grijzen naar een plaat: korrel erover, afronden op veertien tinten inkt, en het witte randje.
static func _afdruk(l: PackedFloat32Array, korrel: float, zaad: int, b := B, h := H) -> Art.Plaat:
	var inkt := Color("#2B2931")
	var papier := Color("#F3EFE6")
	var img := Image.create_empty(b + 2 * RAND, h + 2 * RAND, false, Image.FORMAT_RGBA8)
	img.fill(WIT)
	for y in h:
		for x in b:
			var v := clampf(l[y * b + x], 0.0, 1.0)
			v += (Ruis.punt(x, y, zaad) - 0.5) * korrel * (0.7 + 0.6 * (1.0 - absf(v * 2.0 - 1.0)))      # het meest in het midden van de grijzen
			if Ruis.punt(x, y, zaad + 9) < 0.012: v += 0.07 if Ruis.punt(x, y, zaad + 5) < 0.5 else -0.07      # en hier en daar een stofje
			img.set_pixel(x + RAND, y + RAND, inkt.lerp(papier, roundf(clampf(v, 0.0, 1.0) * (GRIJZEN - 1)) / (GRIJZEN - 1)))
	return Art.Plaat.new(img, 0, 0)

## De achterkant van een foto, 120 x 90: leeg, met wat vlekjes en een vingerafdruk. Het spel schrijft er zelf op.
static func _achterkant() -> Art.Plaat:
	var b := B + 2 * RAND
	var h := H + 2 * RAND
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var tint := [Color("#F7F1E4"), Color("#F1E9D9"), Color("#E9DFCC"), Color("#DDD0B9")]
	for y in h:
		for x in b:
			var i := 1
			var rand := mini(mini(x, b - 1 - x), mini(y, h - 1 - y))
			if rand == 0: i = 3
			elif rand < 3: i = 2
			elif Ruis.wolk(x + 30.0, y + 12.0, 22.0, 5) > 0.60: i = 0
			var a := Vector2(x - b + 15, (y - h + 15) * 0.82).length()                       # waar Meeuw hem vasthield
			if a < 8.0 and fposmod(a + 0.8 * sin(atan2(y - h + 15, x - b + 15) * 2.0), 2.0) < 0.8: i = 2
			if x + y < 10 and x + y > 7: i = 3                                                # een ezelsoor
			img.set_pixel(x, y, tint[i])
	return Art.Plaat.new(img, 0, 0)

## De hele foto, opgerold: zo komt Meeuw ermee naar buiten. (0, 0) = het midden van waar hij ligt.
static func _rol() -> Art.Plaat:
	var v := Dingen.Vat.new()
	v.T = Dingen.stel(Vector3(0, 2.0, 0), Vector3(0.88, 0, -0.47), Vector3(0, 1, 0))
	v.bus(Vector3.ZERO, 9.4, 2.0, 2.0, "room", "rol", {"as": Dingen.LANGS, "rond": 0.10, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if absf(q.y) > 9.2: return ["nacht", 3] if fposmod(Vector2(q.x, q.z).length() / 0.66 + atan2(q.z, q.x) / TAU, 1.0) < 0.40 else 0      # van binnen is hij donker: het is nacht op de foto
		return 1 if absf(atan2(q.z, q.x) + 0.5) < 0.10 else 0})
	v.bus(Vector3(0.6, 0, 0), 0.5, 2.25, 2.25, "stof_r", "elastiek", {"as": Dingen.LANGS, "rond": 0.14})
	return v.klaar()

## Een stuk uit een afgedrukte foto, met een eigen randje: dezelfde korrel, want het is dezelfde foto.
static func _knip(p: Art.Plaat, waar: Rect2i) -> Art.Plaat:
	var img := Image.create_empty(waar.size.x + 2 * RAND, waar.size.y + 2 * RAND, false, Image.FORMAT_RGBA8)
	img.fill(WIT)
	img.blit_rect(p.img, Rect2i(waar.position + Vector2i(RAND, RAND), waar.size), Vector2i(RAND, RAND))
	return Art.Plaat.new(img, 0, 0)

static func _vat(d: Doek, v: Dingen.Vat, x: int, y: int) -> void:
	var p := v.klaar()
	d.plaat(Art.Plaat.new(p.img, p.dx, p.dy), x, y)

## Water bij dit grijs: streepjes die naar voren langer worden.
static func _water(x: int, y: int, top: int, basis: float, zaad: int, sterk := 1.0) -> float:
	var d := maxf(y - top, 0.0)
	var s := Ruis.vlek(x * (0.9 - minf(d * 0.006, 0.5)) + 300.0, y * 2.6, 5.0 + d * 0.05, zaad)
	var v := basis - d * 0.0012
	if s > 0.68: v += 0.13 * sterk
	elif s > 0.60: v += 0.06 * sterk
	elif s < 0.30: v -= 0.07 * sterk
	return v

# ------------------------------------------------------------------------------------------ de foto's

static func bak(uit: String) -> void:
	var alle := {"hele_foto": _hele_foto, "brug_regen": _brug_regen, "pont_vol": _pont_vol, "broers": _broers, "reiger_microfoon": _reiger_microfoon, "rij_kiosk": _rij_kiosk, "otter_roer": _otter_roer,
		"lege_steiger": _lege_steiger, "papegaai_raam": _papegaai_raam, "fles": _fles, "vuurtoren_meeuwen": _vuurtoren_meeuwen, "onder_de_stam": _onder_de_stam,
		"hotel_vlaggen": _hotel_vlaggen, "kraampje": _kraampje, "mussen": _mussen, "pont_touwen": _pont_touwen, "brood_doek": _brood_doek, "donkere_overkant": _donkere_overkant, "otter_pet": _otter_pet,
		"brug_dag": _brug_dag, "twee_ramen": _twee_ramen, "twee_pakjes": _twee_pakjes}
	var kies := OS.get_environment("FOTO")
	for n: String in Dingen.STOF: Dingen.Stof.haal(n)
	var platen := {}
	var zaad := 0
	for n: String in alle:
		zaad += 1
		if kies != "" and not n in kies.split(","): continue
		var d: Doek = (alle[n] as Callable).call()
		platen[n] = _afdruk(d.grijs(), d.korrel, zaad * 31, d.fb, d.fh)
		if n == "hele_foto":
			platen["achterkant"] = _achterkant()
			platen["rol"] = _rol()
			for u: String in ["bult", "boomstam"]: platen[u] = _knip(platen[n], UITSNEDE[u])
	Doek.bestand.clear()
	Dingen.Stof.alle.clear()
	var waar := {}
	for u: String in UITSNEDE: waar[u] = [UITSNEDE[u].position.x + RAND, UITSNEDE[u].position.y + RAND, UITSNEDE[u].size.x, UITSNEDE[u].size.y]
	var at := Teken.atlas(platen, 604)
	Teken.bewaar(at[0], uit + "/krantfoto.png")
	load("res://kern/bak.gd")._schrijf(uit + "/krantfoto.json", {"uitsnede": waar, "platen": at[1]})

## Wat er in de gracht drijft, met x langs het scherm. Een bult; dan een stuk net onder water; en dan de stam, met een scheve tak met twee knoesten. `heel` = uit het water.
static func _stam(heel := false) -> Dingen.Vat:
	var v := Dingen.Vat.new()
	v.T = Transform3D(Basis(Dingen.RECHTS, Vector3.UP, Dingen.RECHTS.cross(Vector3.UP)), Vector3.ZERO)
	var bast := func(q: Vector3, n: Vector3) -> Variant:
		var a := atan2(q.y, q.z) * 2.4 + Ruis.vlek(q.x * 0.5 + 50.0, 3.0, 1.3, 6) * 1.5      # schors: lange groeven die af en toe ophouden
		if fposmod(a, 1.0) < 0.34 and Ruis.punt(floori(q.x * 0.55 + floorf(a) * 1.7), floori(a), 6) > 0.22: return 3
		return -2 if n.y > 0.86 else 0
	v.bol(Vector3(-2.4, -0.6, 0), Vector3(7.2, 11.6, 4.4), "hout_d", "stam", {"vloei": 3.0, "kl": bast})
	v.bol(Vector3(5.6, -1.2, 0), Vector3(8.6, 7.4, 3.6), "hout_d", "stam", {"vloei": 4.0, "kl": bast})
	if heel: v.staf(Vector3(-14.5, -1.4, 0), Vector3(26, 0.0, 0), 4.9, 4.4, "hout_d", "stam", {"vloei": 2.0, "kl": bast})
	v.staf(Vector3(24.4, 0.2, 0), Vector3(42.0, 0.8, 0), 2.5 if not heel else 4.4, 3.0 if not heel else 3.9, "hout_d", "stam", {"kl": bast, "vloei": 1.0 if heel else 0.0})
	v.bol(Vector3(43.4, 1.0, 1.2), Vector3(1.4, 2.9, 2.4), "hout", "kop")
	if heel: v.bol(Vector3(-17.6, -1.3, 1.6), Vector3(1.9, 4.3, 3.2), "hout", "kop", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(Vector2(q.y * 0.8, q.z).length(), 1.3) < 0.4 else 0})
	v.staf(Vector3(29.0, 2.0, 0), Vector3(30.2, 8.0, 0), 1.35, 1.05, "hout_d", "tak", {"kl": bast})
	v.staf(Vector3(30.2, 8.0, 0), Vector3(27.6, 13.6, 0), 1.05, 0.85, "hout_d", "tak")
	v.staf(Vector3(27.6, 13.6, 0), Vector3(31.0, 19.6, 0), 0.85, 0.5, "hout_d", "tak")
	for q: Vector3 in [Vector3(30.2, 8.0, 0.4), Vector3(27.6, 13.6, 0.4)]: v.bol(q, Vector3(1.75, 1.9, 1.5), "hout_d", "tak", {"vloei": 0.6})      # de twee knoesten
	v.staf(Vector3(30.4, 8.4, 0), Vector3(35.6, 12.0, 0), 0.62, 0.40, "hout_d", "tak")
	for q: Array in [[31.4, 20.6, 0.5], [32.6, 18.6, -0.4], [36.6, 12.8, 0.4], [36.0, 10.6, -0.5]]: v.bol(Vector3(q[0], q[1], 0.4), Vector3(1.7, 0.95, 0.5), "groen_d", "blad%d" % int(q[0] * 10), {"hoek": Vector3(0, 0, q[2])})
	for g: String in ["stam", "kop"]: v.doos(Vector3(10, -12.0 - (6.6 if heel else 0.0), 0), Vector3(60, 12, 30), "", g, {"weg": true, "rond": 0.0})
	for q: Vector3 in [Vector3(-5.6, 6.6, 3.0), Vector3(-1.6, 7.4, 3.4)]: v.stempel(q, ["ww", "ww"], {"w": ["hout", 1]}, {"diep": 3.0})      # twee kwasten in het hout
	return v

## De gracht op dinsdagavond, zoals Meeuw hem echt nam. Links het hotel, met iemand achter een verlicht raam die door een verrekijker kijkt; rechts het bruggetje, en daarachter, net erboven uit,
## een hoed; op de kant een eend die slaapt, met haar rug naar het water; en in het midden de bult.
static func _hele_foto() -> Doek:
	var d := Doek.new(1.0, GROOT.x, GROOT.y)
	var wal := 58
	var lampen := [[131.0, 25.0, 1.0], [205.0, 22.0, 0.9], [88.0, 50.0, 0.42], [57.0, 31.0, 0.7]]        # waar licht vandaan komt: [x, y, sterk]
	var boven := func(x: float, y: float) -> float:
		var v := 0.17 + y * 0.0022 + 0.08 * (Ruis.wolk(x + 40.0, y * 2.2, 26.0, 9) - 0.5)
		if Ruis.punt(int(x), int(y), 61) < 0.0016 and y < 26.0: v = 0.7
		var gloed := 0.0
		for q: Array in [lampen[0], lampen[1]]: gloed += exp(-Vector2(x - q[0], (y - q[1]) * 1.1).length_squared() / (210.0 if q == lampen[0] else 420.0)) * q[2]
		if x < 106.0:                                        # het hotel
			v = 0.30 + 0.03 * sin(x * 0.2)
			if y < 3.0: return 0.46
			if absf(y - 20.5) < 0.8 or absf(y - 41.0) < 1.0: return 0.45
			if fposmod(x + 3.0, 17.0) < 2.0 and y < 41.0: v = 0.36
			for rij in 2:
				var top := 5.0 + rij * 19.0
				if y >= top and y < top + 13.0:
					var i := floori((x - 1.0) / 17.0)
					var u := fposmod(x - 1.0, 17.0)
					if u >= 4.0 and u < 14.0 and not (rij == 1 and i in [2, 3, 4]):
						if u < 5.0 or u >= 13.0 or y < top + 1.0 or y >= top + 12.0: return 0.50
						if absf(u - 9.0) < 0.6 or absf(y - top - 5.0) < 0.6: return 0.34
						return 0.82 if [i, rij] in [[0, 0], [4, 0], [0, 1]] else 0.11
			if x >= 40.0 and x < 74.0 and y >= 21.5 and y < 41.0:                                          # het grote raam, met het licht aan, en iemand met een verrekijker
				if x < 41.0 or x >= 73.0 or y < 22.5: return 0.55
				var m := Vector2(absf(x - 57.0), y - 32.0)
				var lens := Vector2(m.x - 3.7, m.y + 0.2).length()
				if lens < 2.1: return 0.98 if Vector2(m.x - 3.2, m.y + 0.8).length() < 1.2 else 0.66
				if lens < 3.5 or (m.x < 2.0 and absf(m.y + 0.6) < 1.2): return 0.05
				if Vector2(m.x / 7.6, (m.y + 1.0) / 6.6).length() < 1.0 or Vector2(m.x - 5.4, m.y + 7.0).length() < 2.6: return 0.22      # een kop met ronde oren
				if Vector2(m.x / 12.0, (m.y - 10.5) / 7.0).length() < 1.0 or (absf(m.x - 8.6 + m.y * 0.25) < 1.9 and m.y > 0.5): return 0.14      # schouders, en twee armen omhoog
				return 0.95
			if y > 42.0:
				if x >= 78.0 and x < 98.0: return 0.14 if y < 47.0 or x < 79.0 or x >= 97.0 else (0.50 if absf(x - 88.0) < 0.7 else 0.88)      # de deur, onder de luifel
				if Vector2(x - 72.5, y - 50.0).length() < 4.6 or Vector2(x - 103.0, y - 50.0).length() < 4.6: return 0.13
				return 0.24
			return v
		if x < 150.0:                                        # donkere huisjes erachter
			for q: Array in [[106, 119, 30], [119, 127, 36], [136, 150, 32]]:
				if x >= q[0] and x < q[1] and y > q[2] + absf(x - (q[0] + q[1]) * 0.5) * 0.7 - 2.0: v = 0.13 + (0.5 if int(x - q[0]) % 6 == 3 and int(y) % 8 in [3, 4] and Ruis.punt(int(x), int(y) / 8, 3) > 0.60 else 0.0)
		v += gloed * 0.60
		for q: Array in [lampen[0], lampen[1]]:             # twee straatlantaarns
			var m := Vector2(x - q[0], y - q[1])
			if absf(m.x) < 1.0 and m.y > 3.0: v = 0.07
			if absf(m.x) < 3.6 and absf(m.y) < 3.6: v = 0.99 if absf(m.x) < 2.6 and absf(m.y) < 2.8 else 0.08
		if x >= 146.0:                                       # het bruggetje
			var dek := 43.0 - 7.0 * sin(clampf((x - 146.0) / 116.0, 0.0, 1.0) * PI)
			if y >= dek:
				var t := y - dek
				var licht := 0.62 + gloed * 0.8
				if t < 1.2: return 0.62 * licht + 0.10
				var a := Vector2((x - 206.0) / 30.0, (y - 58.5) / 15.0).length()
				if a < 1.0: return 0.16 if a > 0.86 - (x - 206.0) * 0.003 else 0.27 + 0.05 * sin(y * 1.9 + x * 0.1)
				if a < 1.16: return (0.20 if fposmod(atan2(y - 58.5, x - 206.0) * 8.0, 1.0) < 0.16 else 0.50) * licht
				var rij := int(t / 4.0)
				return (0.24 if fposmod(t, 4.0) < 1.0 or fposmod(x + rij * 4.5, 9.0) < 1.0 else 0.40) * licht
			if y >= dek - 9.0 and (y < dek - 7.6 or fposmod(x, 5.0) < 1.0): return 0.09
		return v
	d.vul(func(x: int, y: int) -> Variant:
		if y < wal - 4: return clampf(boven.call(x, y), 0.0, 1.0)
		if y < wal: return (0.34 if y == wal - 4 else (0.15 if (x + (y / 2) * 5) % 10 == 0 else 0.22)) if x < 176 or x > 236 else clampf(boven.call(x, y), 0.0, 1.0)
		var t := y - float(wal)
		var v: float = boven.call(x + sin(y * 1.7) * (0.8 + t * 0.03), wal - 5.0 - t * 0.40)               # het spiegelbeeld, lang en gebroken
		v = lerpf(minf(v, 0.62) * 0.60 + 0.09, 0.24, clampf(t / 110.0, 0.12, 0.85))
		v += 0.17 * exp(-pow((x - 210.0) / 27.0, 2.0)) * clampf(1.0 - t / 70.0, 0.0, 1.0) + 0.10 * exp(-pow((x - 131.0) / 40.0, 2.0)) * clampf(1.0 - t / 70.0, 0.0, 1.0)
		v += _water(x, y, wal, 0.0, 12, 0.42)
		for q: Array in lampen:                             # en de strepen licht
			var rij := y / 2
			var breed := 3.2 * (0.5 + Ruis.punt(0, rij, int(q[0])) * 1.1) + t * 0.05
			if absf(x - q[0] - (Ruis.punt(1, rij, int(q[0])) - 0.5) * (4.0 + t * 0.06)) < breed and Ruis.punt(2, rij, int(q[0])) > 0.24: v += 0.50 * q[2] * clampf(1.0 - t / 112.0, 0.0, 1.0)
		return clampf(v, 0.0, 1.0))
	d.vul(func(x: int, y: int) -> Variant:                  # net boven de leuning uit: een hoge hoed, en verder niemand
		var u := x - 227.0
		if absf(u) < 7.6 + absf(y - 17.0) * 0.06 and y >= 8 and y < 25:
			if y >= 20 and y < 23: return 0.66
			if u < -5.8 or y < 9: return 0.46                 # het licht van de lantaarn op zijn rand
			return 0.05
		if Vector2(u / 13.5, (y - 25.5) / 2.9).length() < 1.0: return 0.40 if y < 24 or u < -11.5 else 0.05
		return null, Rect2i(210, 6, 36, 24))
	d.vul(func(x: int, y: int) -> Variant:                  # de leuning staat ervoor
		var dek := 43.0 - 7.0 * sin(clampf((x - 146.0) / 116.0, 0.0, 1.0) * PI)
		if y < dek - 9.0: return null
		return clampf(boven.call(x, y), 0.0, 1.0) if y >= dek or y < dek - 7.6 or x % 5 < 1 else null, Rect2i(210, 16, 44, 38))
	_drijft(d, _stam(), 131, 98, Color(0.27, 0.27, 0.30))
	# het stuk van de stam dat net onder water ligt
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).darkened(0.34) if absf(y - 100.0 - sin(x * 0.3)) < 2.6 and Ruis.punt(x / 4, y, 15) > 0.25 else null, Rect2i(164, 94, 32, 12))
	# de kant vooraan, met de eend
	d.vul(func(x: int, y: int) -> Variant:
		var rand := 152.0 + x * 0.46
		if y < rand: return null
		if y < rand + 1.6: return 0.56
		var u := (y - rand) * 0.9 + x * 0.1
		return (0.24 if fposmod(u, 9.0) < 1.0 or fposmod(x - y * 0.7 + floorf(u / 9.0) * 8.0, 17.0) < 1.0 else 0.36 + 0.05 * (Ruis.punt(int((x - y * 0.7 + floorf(u / 9.0) * 8.0) / 17.0), int(u / 9.0), 4) - 0.5)) - 0.04 * clampf((y - rand) / 40.0, 0.0, 1.0), Rect2i(0, 150, 98, 46))
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).darkened(0.40) if Vector2((x - 33) / 17.0, (y - 186) / 5.0).length() < 1.0 else null, Rect2i(14, 180, 40, 12))
	d.dier("eend", "slaaptA", 3, 34, 185, Color(0.74, 0.74, 0.78))
	d.vaag = 1.0
	d.scherp = 0.35
	d.korrel = 0.085
	d.van = 0.0
	d.tot = 0.93
	d.gamma = 0.90
	d.vignet = 0.28
	return d

## Zet iets dat drijft op (x, y): zijn donkere spiegelbeeld eronder, een licht randje waar het water begint, en kringen eromheen.
static func _drijft(d: Doek, v: Dingen.Vat, x0: int, y0: int, kleur := Color(0.50, 0.50, 0.54)) -> void:
	var p := v.klaar()
	d.plaat(p, x0, y0, kleur)
	for x in range(maxi(0, x0 + p.dx), mini(d.b, x0 + p.dx + p.img.get_width())):
		var onder := -1
		var top := -1
		for y in p.img.get_height():
			if p.img.get_pixel(x - x0 - p.dx, y).a < 0.5: continue
			onder = y + y0 + p.dy
			if top < 0: top = onder
		if onder < y0 - 4: continue                            # een blaadje dat boven het water hangt
		var hoog := mini(onder - top, 30)
		for i in hoog + 3:
			var y := onder + 1 + i
			if y >= d.h: break
			var k := d.img.get_pixel(x, y)
			if i == 0: k = Color(0.62, 0.62, 0.64) if Ruis.punt(x / 3, 1, 4) > 0.34 else k
			elif Ruis.punt(x / 4, y, 8) > i / float(hoog + 6): k = k.lerp(Color(0.07, 0.07, 0.09), 0.74 - 0.5 * i / float(hoog + 3))
			d.img.set_pixel(x, y, k)

static func _brug_regen() -> Doek: return _brug(false)

static func _pont_vol() -> Doek:
	var d := Doek.new()
	var hor := 30
	d.plek("pontkade", 100, 120 - hor)
	d.vul(func(x: int, y: int) -> Variant: return _water(x, y, hor, 0.74, 3) if y >= hor else d.img.get_pixel(x, y).lerp(Color(0.97, 0.97, 0.96), 0.55))
	var wit := [Color("#FFFFFF"), Color("#F2EEE8"), Color("#DAD5D0"), Color("#BDB7B6"), Color("#9B9599")]
	var donker := [Color("#7A7682"), Color("#605C69"), Color("#4B4755"), Color("#393643"), Color("#2C2935")]
	# achter staan er vijf, onscherp en in de schaduw; voor vier, tegen de reling. Zo zie je in grijs toch wie wie is
	for q: Array in [["vos", "kijk", 3, 2, 54], ["haas", "rust", 0, 27, 60], ["wezel", "rust", 3, 57, 58], ["geit", "rust", 0, 83, 56], ["ezel", "rust", 3, 113, 58]]: d.dier(q[0], q[1], q[2], q[3], q[4], Color(0.60, 0.60, 0.64))
	var l := d.img.duplicate() as Image
	l.resize(B / 2, H / 2, Image.INTERPOLATE_LANCZOS)
	l.resize(B, H, Image.INTERPOLATE_BILINEAR)
	d.img = l
	for q: Array in [["bever", "rust", 0, 14, 73, 0.95], ["das", "rust", 3, 97, 70, 1.0], ["eend", "blijA", 0, 42, 66, 1.12], ["hamster", "rust", 3, 69, 70, 1.05]]: d.dier(q[0], q[1], q[2], q[3], q[4], Color(q[5], q[5], q[5]))
	var r := Penseel.new(B, H)                              # de reling en de romp, zo dichtbij dat hij aan twee kanten van de foto af loopt
	for x in range(5, B, 15): r.bk(x - 1.0, 60, x + 1.0, 70, wit, {"toon": 2})
	r.bk(-3, 58, B + 3, 61, wit, {"toon": 1})
	r.bk(-3, 67, B + 3, 78, wit, {"toon": 1})
	r.bk(-3, 71, B + 3, 77, donker, {"toon": 2, "lijn": false})
	for x: int in [20, 57, 94]:
		r.ring(x, 74, 6.5, 6.0, 2.8, donker, {"toon": 3})
		r.st([[x, 61], [x, 69]], 1.2, donker, {"toon": 1, "lijn": false})
	d.img.blend_rect(r.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	d.vul(func(x: int, y: int) -> Variant:                  # schuim langs de romp
		var g := 78.0 + sin(x * 0.21) * 1.2 + sin(x * 0.53) * 0.7
		if y < g: return null
		return 0.96 if y < g + 1.6 else _water(x, y, hor, 0.56, 3))
	return d

static func _broers() -> Doek:
	var d := Doek.new()
	d.plek("gracht", 78, 150)
	var l := d.img.duplicate() as Image                     # de gracht erachter is onscherp
	l.resize(B / 3, H / 3, Image.INTERPOLATE_LANCZOS)
	l.resize(B, H, Image.INTERPOLATE_CUBIC)
	d.img = l
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).lerp(Color(0.93, 0.92, 0.90), 0.52) if y < 66 else _steen(x, y))
	for x: int in [37, 77]: d.vul(func(a: int, c: int) -> Variant: return d.img.get_pixel(a, c).darkened(0.34) if Vector2((a - x) / 21.0, (c - 77) / 5.0).length() < 1.0 else null, Rect2i(x - 22, 70, 44, 13))
	# in grijs zijn rood en blauw hetzelfde. Dus: de ene jas donker, de andere licht, en hun gezicht en poten gewoon. De rechter kijkt stiekem om
	for q: Array in [["schildpad@blauw/mokt/3", 37, 0.72], ["schildpad@rood/moktB/0", 77, 1.55]]:
		var pl := Doek.stuk("beeld/dieren/" + (q[0] as String).get_slice("/", 0), q[0])
		for y in pl.img.get_height():
			for x in pl.img.get_width():
				var k := pl.img.get_pixel(x, y)
				if k.a > 0.0 and absf(k.r - k.b) > 0.22 and k.g < maxf(k.r, k.b) - 0.14 and k.get_luminance() < 0.62: pl.img.set_pixel(x, y, Color(k.r * q[2], k.g * q[2], k.b * q[2]))
		d.plaat(pl, q[1], 77)
	d.gamma = 0.95
	return d

static func _steen(x: int, y: int) -> float:               # de klinkers van de kade, naar voren breder
	var rij := floori(pow((y - 66) / 18.0, 0.8) * 5.0)
	var b := 11.0 + rij * 2.0
	var naad := fposmod(x + rij * 5.5, b) < 1.0 or floori(pow((y - 67) / 18.0, 0.8) * 5.0) != rij
	return (0.56 if naad else 0.70 + 0.05 * (Ruis.punt(floori((x + rij * 5.5) / b), rij, 2) - 0.5)) - (0.10 if y < 68 else 0.0)

static func _microfoon(v: Dingen.Vat, van: Vector3, naar: Vector3, dik: float, k: String) -> void:
	v.draad([van, van.lerp(naar, 0.5) + Vector3(0, 0.8, 0), naar], dik * 0.34, "ijzer", "arm%d" % int(van.x * 7 + naar.y))
	var as_ := (naar - van).normalized()
	v.staf(naar, naar + as_ * dik * 1.6, dik * 0.62, dik * 0.74, k, "kop%d" % int(van.x * 7 + naar.y))
	v.bol(naar + as_ * dik * 2.6, Vector3(dik * 1.2, dik * 1.35, dik * 1.2), "staal", "gaas%d" % int(van.x * 7 + naar.y), {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if (floori(q.x * 3.0 + 40.0) + floori(q.y * 3.0 + 40.0) + floori(q.z * 3.0 + 40.0)) % 2 == 0 else 0})

static func _reiger_microfoon() -> Doek:
	var d := Doek.new()
	d.vul(func(x: int, y: int) -> Variant:                  # een gordijn in een zaal, met de lamp erop
		var v := 0.30 + 0.11 * sin(x * 0.52 + sin(x * 0.11) * 1.6) + 0.04 * sin(x * 1.3)
		return v + 0.26 * clampf(1.0 - Vector2((x - 54) / 46.0, (y - 30) / 40.0).length(), 0.0, 1.0))
	d.portret("reiger", "neutraal", "1", 57, 89)
	d.vul(func(x: int, y: int) -> Variant: return (0.66 if y < 77 else 0.42 - 0.03 * float((x / 9) % 2)) if y >= 74 and x > 12 + (y - 74) / 3 and x < 101 - (y - 74) / 3 else null)      # het spreekgestoelte, leeg
	var v := Dingen.Vat.new()
	_microfoon(v, Vector3(-4.6, 0, 6.6), Vector3(-2.6, 5.2, 4.2), 0.98, "nacht")
	_microfoon(v, Vector3(6.0, 0, -5.0), Vector3(3.6, 5.6, -3.4), 0.98, "nacht")
	_microfoon(v, Vector3(8.0, 0, -8.0), Vector3(6.6, 3.6, -5.8), 0.82, "ijzer")
	_vat(d, v, 56, 78)
	return d

static func _rij_kiosk() -> Doek:
	var d := Doek.new(1.5)
	d.plek("marktplein", 20, 78)
	var l := d.img.duplicate() as Image                     # het plein erachter is licht en onscherp
	l.resize(d.b / 4, d.h / 4, Image.INTERPOLATE_LANCZOS)
	l.resize(d.b, d.h, Image.INTERPOLATE_CUBIC)
	d.img = l
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).lerp(Color(0.97, 0.96, 0.95), 0.66))
	var k := Doek.stuk("plekken/marktplein/dingen", "kiosk#leeg").img.duplicate() as Image
	var vol := Doek.stuk("plekken/marktplein/dingen", "kiosk#vol").img
	k.blend_rect(vol, Rect2i(0, 70, 53, 38), Vector2i(0, 70))      # de stapels op de toonbank; in het rek een paar kranten, elk groot genoeg om er een te zijn
	for q: Array in [[63, 79], [75, 73], [87, 67], [63, 92], [75, 86], [87, 80], [63, 105], [75, 99]]:
		for y in 9:
			for x in 9: k.set_pixel(q[0] + x, q[1] + y - x / 2, Color("#4A4655") if (y == 2 or y == 3) and x > 0 and x < 8 else (Color("#B9B4BC") if x == 8 or (y > 4 and y % 2 == 1 and x > 0 and x < 7) else Color("#FFFDF6")))
	d.plaat(Art.Plaat.new(k, 0, 0), 92, 2)
	# de rij loopt van de toonbank naar links de foto uit, en iedereen kijkt naar de kiosk
	for q: Array in [["hamster", "rust", 0, 97, 107, 1.06], ["haas", "rust", 0, 69, 112, 0.90], ["kip", "rust", 0, 43, 115, 1.04], ["schaap", "rust", 0, 6, 120, 1.06]]:
		d.vul(func(a: int, c: int) -> Variant: return d.img.get_pixel(a, c).darkened(0.30) if Vector2((a - q[3] + 2) / 17.0, (c - q[4]) / 4.5).length() < 1.0 else null, Rect2i(q[3] - 20, q[4] - 6, 38, 12))
		d.dier(q[0], q[1], q[2], q[3], q[4], Color(q[5], q[5], q[5]))
	d.scherp = 0.8
	return d

static func _lege_steiger() -> Doek:
	var d := Doek.new(1.25)
	d.plek("overkant", 127, 124)
	d.img.blit_rect(d.img, Rect2i(26, 0, 18, 66), Vector2i(0, 0))      # links stond nog net een huisje in beeld
	var was := d.img.duplicate() as Image                   # en linksonder een oever: nu loopt de stoep gewoon langs het water
	d.vul(func(x: int, y: int) -> Variant:
		var rand := 75.0 + (33 - x) * 0.484
		if y > rand + 1.0: return null
		if x < 35 and y > rand - 2.0: return Color("#F1E7DA") if y > rand - 1.0 else Color("#3E5F74")
		return was.get_pixel(x, y).lerp(was.get_pixel(x + 30, y - 36), clampf((36 - x) / 11.0, 0.0, 1.0) * clampf((y - 42) / 12.0, 0.0, 1.0)), Rect2i(0, 42, 36, 63))
	d.scherp = 0.6
	d.na = func(_x: int, y: int, v: float) -> float: return lerpf(v, 0.92, clampf(0.66 - y * 0.012, 0.0, 0.66))      # mist boven het water
	return d

static func _papegaai_raam() -> Doek:
	var d := Doek.new()
	var ver := (Doek.kast("plekken/overkant/achter.png") as Image).get_region(Rect2i(54, 40, 200, 110))
	ver.resize(100, 55, Image.INTERPOLATE_LANCZOS)
	d.vul(func(x: int, y: int) -> Variant: return 0.26 + (0.03 if (y / 9) % 2 else 0.0) + 0.02 * sin(x * 0.4))      # een donkere muur
	d.img.blit_rect(ver, Rect2i(0, 0, 100, 55), Vector2i(7, 6))
	d.vul(func(x: int, y: int) -> Variant:
		if y > 63 and y < 68: return 0.74
		if y >= 68 and y < 70: return 0.14
		if x >= 7 and x < 107 and y >= 6 and y < 61:
			if absi(x - 57) < 2 or absi(y - 33) < 1: return 0.66
			return d.img.get_pixel(x, y).lerp(Color(1.0, 0.99, 0.97), 0.30)
		if x >= 4 and x < 110 and y >= 3 and y < 64: return 0.62
		return null)
	d.portret("papegaai", "neutraal", "0", 46, 97, Color(0.88, 0.88, 0.90))
	return d

static func _fles() -> Doek:
	var d := Doek.new()
	var golf := func(x: float, top: float, hoog: float, fase: float) -> float: return top + hoog * sin(x * 0.085 + fase) + 0.9 * sin(x * 0.31 + fase * 2.0)
	d.vul(func(x: int, y: int) -> Variant:                  # golven achter elkaar, elk met een licht randje
		var v := 0.62
		for i in 6:
			var g: float = golf.call(x, -2.0 + i * i * 2.4 + i * 4.0, 1.4 + i * 0.5, i * 2.1)
			if y >= g: v = 0.84 if y < g + 1.0 and Ruis.punt(x / 3, i, 7) > 0.25 else 0.60 - i * 0.035 - clampf((y - g) * 0.012, 0.0, 0.16)
		return v + (0.10 if Ruis.vlek(x * 0.45 + 30.0, y * 2.3, 4.0, 21) > 0.70 else 0.0))
	var v := Dingen.Vat.new()
	v.maat = 1.72
	v.T = Dingen.stel(Vector3(-1.4, 2.0, 1.4), Vector3(0.78, 0.44, -0.46), Vector3(0.5, 0.6, 0.6))
	var glas := func(q: Vector3, n: Vector3) -> Variant:
		if absf(q.y + 1.2) < 3.9 and absf(q.x + 0.1) < 1.5 and q.z > 0.0:                     # het briefje erin, opgerold
			if absf(absf(q.y + 1.2) - 3.5) < 0.3: return ["papier", 5]
			return ["papier", 5] if absf(fposmod(q.x + 0.3, 1.0) - 0.5) < 0.17 and absf(q.y + 1.2) < 2.4 + sin(floorf(q.x + 0.3) * 9.0) else ["papier", 1]
		return -2 if n.dot(Dingen.GLIM) > 0.93 else (1 if q.y < -5.6 else 0)
	v.draai(Vector3.ZERO, [[0, -6.6]] + Dingen.lijn([[2.5, -6.6], [3.2, -5.9], [3.3, 2.0], [2.8, 4.0], [1.5, 5.8], [1.15, 8.6]]) + [[1.5, 8.7], [1.5, 9.5], [0, 9.5]], "mint", "fles", {"as": Dingen.LANGS, "kl": glas})
	v.bus(Vector3(10.2, 0, 0), 0.9, 1.0, 1.15, "hout", "kurk", {"as": Dingen.LANGS})
	_vat(d, v, 55, 44)
	d.vul(func(x: int, y: int) -> Variant:                  # de golf ervoor: hij ligt er half in, en eronder zie je hem nog een beetje
		var g: float = golf.call(x, 52.0 - (x - 55) * 0.10, 2.4, 0.9)
		var t := y - g
		if t < 0.0: return null
		if t < 1.6: return 0.97
		if t < 3.0 and Ruis.punt(x / 2, y, 5) > 0.5: return 0.88
		var w := 0.44 - t * 0.004 + (0.11 if Ruis.vlek(x * 0.45 + 30.0, y * 2.3, 4.0, 22) > 0.68 else 0.0)
		for i in 2:
			var h: float = golf.call(x, 66.0 + i * 11.0, 2.6, 2.0 + i * 2.4)
			if absf(y - h) < 0.7 and Ruis.punt(x / 4, i, 9) > 0.3: w = 0.80
		return Color(w, w, w).lerp(d.img.get_pixel(clampi(x + roundi(sin(y * 1.3) * 1.5), 0, B - 1), y), clampf(0.50 - t * 0.04, 0.0, 0.5) if t < 12.0 else 0.0))
	return d

static func _vuurtoren_meeuwen() -> Doek:
	var d := Doek.new(1.25)
	d.img.blit_rect(Doek.kast("plekken/pontkade/achter.png"), Rect2i(60, 20, 143, 80), Vector2i.ZERO)
	d.vul(func(x: int, y: int) -> Variant: return _water(x, y, 76, 0.50, 4) if y >= 76 else d.img.get_pixel(x, y).lerp(Color(0.62, 0.63, 0.66), 0.62))
	var v := Dingen.Vat.new()
	v.maat = 1.08
	v.doos(Vector3(0, 0, 0), Vector3(9.5, 3.0, 9.5), "steen", "rots", {"rond": 2.4, "hoek": Vector3(0, 0.3, 0)})
	v.doos(Vector3(6, -0.6, 4), Vector3(5.6, 2.4, 5.0), "steen", "rots", {"rond": 1.8, "vloei": 1.0, "hoek": Vector3(0, 0.8, 0)})
	v.draai(Vector3(0, 2.4, 0), [[0, 0], [4.8, 0], [3.2, 24.0], [0, 24.0]], "wit", "toren", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["rood", 5] if (q.y > 4.5 and q.y < 9.5) or (q.y > 14.5 and q.y < 19.5) else -1})
	v.bus(Vector3(0, 26.8, 0), 0.6, 4.6, 5.0, "nacht", "rand")
	v.ring(Vector3(0, 29.0, 0), 4.7, 0.24, "nacht", "reling")
	for i in 10: v.staf(Vector3(cos(TAU * i / 10.0) * 4.7, 27.0, sin(TAU * i / 10.0) * 4.7), Vector3(cos(TAU * i / 10.0) * 4.7, 29.0, sin(TAU * i / 10.0) * 4.7), 0.2, 0.2, "nacht", "reling")
	v.bus(Vector3(0, 29.6, 0), 2.2, 2.5, 2.5, "licht", "lamp")
	v.draai(Vector3(0, 31.8, 0), [[0, 0], [3.3, 0], [2.6, 1.6], [0.6, 3.0], [0, 3.1]], "nacht", "dak")
	_vat(d, v, 58, 97)
	# [houding, kant, x, y, maat]: op alles waar je kunt zitten zit er een, de rest wacht in de lucht, en een komt even kijken wie daar een foto maakt
	for q: Array in [["vliegA", 0, 22, 40, 0.56], ["vliegB", 3, 106, 26, 0.56], ["vliegA", 3, 100, 54, 0.46], ["vliegB", 1, 24, 64, 0.40],
			["rust", 3, 58, 24, 0.50], ["rust", 3, 40, 44, 0.50], ["kijk", 0, 77, 44, 0.50],
			["rust", 0, 34, 92, 0.54], ["zit", 3, 80, 90, 0.54], ["rust", 3, 46, 101, 0.54], ["krijstA", 3, 66, 103, 0.54], ["rust", 3, 119, 121, 1.30]]:
		d.dier("meeuw", q[0], q[1], q[2], q[3], Color(1.08, 1.08, 1.08), q[4])
	d.scherp = 0.9
	d.gamma = 1.1
	return d

static func _otter_roer() -> Doek:
	var d := Doek.new()
	d.vul(func(x: int, y: int) -> Variant:                  # door de ramen van de stuurhut: lucht en zee
		if y < 46: return 0.80 - y * 0.002 + (0.12 if Ruis.wolk(x + 20.0, y * 2.4, 20.0, 5) > 0.58 else 0.0)
		return _water(x, y, 46, 0.56, 8))
	d.vul(func(x: int, y: int) -> Variant:                  # de spijlen en de onderkant
		if y > 58: return 0.30 + (0.05 if (x / 8) % 2 else 0.0)
		if y < 4 or y > 55: return 0.24
		for s: int in [3, 37, 78, 110]: if absi(x - s) < 2: return 0.24
		return null)
	d.portret("otter@pont", "blij", "0", 57, 90)
	var p := Penseel.new(B, H)                              # het stuurwiel, groot en dichtbij
	var hout := [Color("#B9B4AE"), Color("#9A958F"), Color("#7D7873"), Color("#625D5B"), Color("#4A4648")]
	var m := Vector2(57, 88)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var r := Vector2(cos(a), sin(a))
		p.st([[m.x + r.x * 6, m.y + r.y * 6], [m.x + r.x * 30, m.y + r.y * 30]], 3.2, hout)
		p.st([[m.x + r.x * 30, m.y + r.y * 30], [m.x + r.x * 38, m.y + r.y * 38]], 4.4, hout, {"toon": 1})
	p.ring(m.x, m.y, 29, 29, 5.5, hout, {"toon": 1})
	p.ring(m.x, m.y, 27, 27, 1.2, hout, {"toon": 3, "lijn": false, "glad": true})
	p.ov(m.x, m.y, 7, 7, hout, {"bol": true})
	d.img.blend_rect(p.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	var q := Penseel.new(B, H)                              # zijn twee poten op het wiel
	var bont := [Color("#8A6A58"), Color("#6E5244"), Color("#58402F"), Color("#463226"), Color("#33251E")]
	for k: int in [-1, 1]:
		q.st([[57 + k * 38, 84], [57 + k * 30, 74]], 9, [Color("#F4EFE6"), Color("#E8E2DA"), Color("#DAD4CE")], {"toon": 1})
		q.st([[57 + k * 36, 81], [57 + k * 35, 80]], 9, [Color("#4A64A0")], {"toon": 0, "lijn": false, "glad": true})
		q.ov(57 + k * 27, 70, 5.4, 4.8, bont, {"bol": true})
	d.img.blend_rect(q.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	return d

## De laatste foto van Meeuw (verhaal 1, hoofdstukje 5), scherp dit keer: de stam, de tak, het touw, Otter. En onder de stam, in het donkere water, twee vlekken naast elkaar, en een lange lijn die geen tak is.
static func _onder_de_stam() -> Doek:
	var d := Doek.new()
	d.vul(func(x: int, y: int) -> Variant:
		if y < 13: return (0.44 if fposmod(x + (y / 5) * 6.0, 12.0) < 1.0 or y % 5 == 0 else 0.56 + 0.06 * (Ruis.punt((x + (y / 5) * 6) / 12, y / 5, 3) - 0.5))      # de kademuur
		if y < 15: return 0.80 if y == 13 else 0.36
		var v := _water(x, y, 15, 0.60, 31, 0.8)
		v -= 0.42 * clampf(1.15 - Vector2((x - 54.0 + sin(y * 1.2)) / 60.0, (y - 66.0) / 17.0).length(), 0.0, 0.62)      # onder de stam is het water donker
		# twee vlekken naast elkaar, en een lange lijn die geen tak is
		for q: Array in [[35.0, 64.0], [45.5, 63.0]]:
			var a := Vector2((x - q[0]) / 4.0, (y - q[1]) / 2.9).length()
			v = maxf(v, lerpf(0.92, 0.30, clampf((a - 0.55) / 1.1, 0.0, 1.0)) if a < 1.65 else v)
		var lijn := 74.0 + 3.0 * sin((x - 58.0) * 0.12)
		if x > 50 and absf(y - lijn) < 1.5 - (x - 50) * 0.008 and Ruis.punt(x / 5, 2, 73) > 0.10: v = maxf(v, 0.84)
		return v)
	# het touw: om de stam heen, en dan strak naar de kant
	for i in 46:
		var q := Vector2(51.0 - i * 0.62, 31.0 - i * 0.70)
		for w in 2: if q.y > 0.0: d.img.set_pixel(int(q.x) + w, int(q.y), Color(0.90, 0.88, 0.83) if (i + w) % 3 else Color(0.48, 0.46, 0.44))
	var v := _stam(true)
	v.maat = 0.62
	v.draad([Vector3(14.0, -4.4, 2.8), Vector3(14.6, 0.0, 5.2), Vector3(14.0, 4.2, 3.0)], 0.62, "room", "touw")
	v.draad([Vector3(16.0, -4.4, 2.8), Vector3(16.6, 0.0, 5.2), Vector3(16.0, 4.2, 3.0)], 0.62, "room", "touw")
	v.kantel(5.0)
	_vat(d, v, 32, 41)
	d.dier("otter@pont", "kijk", 3, 101, 87)                   # Otter, tot zijn middel in het water
	d.vul(func(x: int, y: int) -> Variant:
		var rand := 64.0 + sin(x * 0.5) * 0.9
		if y < rand: return null
		if y < rand + 1.3: return 0.95
		return maxf(lerpf(_water(x, y, 15, 0.40, 31, 0.8), d.img.get_pixel(x, y).get_luminance(), 0.22), 0.80 if absf(y - 74.0 - 3.0 * sin((x - 58.0) * 0.12)) < 1.0 else 0.0), Rect2i(78, 60, 36, 24))
	for q: Array in [[14, 48, 4], [27, 49, 9], [44, 46, 3], [58, 45, 8], [72, 43, 5]]:      # hij druipt
		for i in 3: d.img.set_pixel(q[0], q[1] + q[2] + i, Color(0.97, 0.97, 0.96))
		for w: Array in [[-2, 0], [2, 0], [-1, 1], [0, 1], [1, 1]]: if q[2] > 5: d.img.set_pixel(q[0] + w[0], q[1] + 15 + w[1], Color(0.90, 0.90, 0.90))
	d.scherp = 0.3
	d.korrel = 0.05
	d.van = 0.03
	return d

static func _achtergrond(d: Doek, vaag: int, licht: float, sterk: float) -> void:      # wat er al staat wordt onscherp, en schuift naar een grijs
	var l := d.img.duplicate() as Image
	l.resize(maxi(1, d.b / vaag), maxi(1, d.h / vaag), Image.INTERPOLATE_LANCZOS)
	l.resize(d.b, d.h, Image.INTERPOLATE_CUBIC)
	d.img = l
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).lerp(Color(licht, licht, licht), sterk))

static func _hotel_vlaggen() -> Doek:
	var d := Doek.new(1.22)
	d.plek("gracht", 0, 58, [["luifel", "luifel#0"]])
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).lerp(Color(0.95, 0.94, 0.92), 0.20))
	for q: Array in [[16, 72, 0], [44, 58, 1], [72, 44, 2]]:      # drie vlaggen aan de gevel, met een bult erop
		for i in 30:                                         # de stok, schuin omhoog
			for w in 2: if q[1] - i + w >= 0: d.img.set_pixel(q[0] + int(i * 0.42) + w, q[1] - i, Color(0.20, 0.19, 0.22) if w else Color(0.55, 0.53, 0.52))
		d.vul(func(x: int, y: int) -> Variant:
			var u: float = x - q[0] - 11.0
			var golf := 1.8 * sin(u * 0.30 + q[2] * 2.1)
			var t: float = y - (q[1] - 29.0) - golf - u * 0.10
			if u < 0.0 or u > 27.0 or t < 0.0 or t > 17.0: return null
			if u < 1.0 or u > 26.0 or t < 1.0 or t > 16.0: return 0.16
			if t > 11.0 and t < 13.0: return 0.34
			if Vector2((u - 13.0) / 7.0, (t - 11.0) / 6.0).length() < 1.0 and t <= 11.0: return 0.96 if Vector2(u - 9.6, t - 8.0).length() < 1.1 else 0.16
			return 0.90 - 0.14 * sin(u * 0.30 + q[2] * 2.1 + 1.2), Rect2i(q[0] + 9, maxi(0, q[1] - 36), 32, 28))
	d.scherp = 0.5
	return d

static func _kraampje() -> Doek:
	var d := Doek.new(1.3)
	d.plek("gracht", 122, 206)
	_achtergrond(d, 2, 0.93, 0.34)
	d.plek_ding("gracht", 122, 206, "kraam", "kraam#0")
	for q: Array in [["ezel", "rust", 0, 6, 78, 0.9], ["das", "rust", 0, 28, 88, 0.8], ["eend", "blijA", 0, 47, 99, 1.12]]:
		d.vul(func(a: int, c: int) -> Variant: return d.img.get_pixel(a, c).darkened(0.28) if Vector2((a - q[3] + 2) / 16.0, (c - q[4]) / 4.5).length() < 1.0 else null, Rect2i(q[3] - 20, q[4] - 6, 36, 12))
		d.dier(q[0], q[1], q[2], q[3], q[4], Color(q[5], q[5], q[5]))
	d.scherp = 0.6
	return d

static func _mussen() -> Doek:                              # op de rand van de luifel: de een vertelt, de rest luistert
	var d := Doek.new()
	d.plek("gracht", 8, 84)
	_achtergrond(d, 3, 0.92, 0.50)
	var n := 0
	for q: Array in [["mus6/kijkR", 12, 1.0], ["mus3/luistert", 98, 1.05], ["mus1/fluistertA", 41, 0.92], ["mus2/luistert", 70, 0.95]]:
		d.plaat(Doek.stuk("beeld/bron_mussen", q[0]), q[1], 66 + n % 2, Color(q[2], q[2], q[2]))
		n += 1
	d.vul(func(x: int, y: int) -> Variant:                  # de luifel, met een geschulpte rand
		if y < 64: return null
		var baan := floori((x + 6) / 13.0)
		var rand := 79.0 + 3.2 * sqrt(maxf(0.0, 1.0 - pow((fposmod(x + 6, 13.0) - 6.5) / 6.5, 2.0)))
		if y < 66: return 0.90
		if y > rand: return 0.16 if y < rand + 1.5 else null
		var v := 0.88 if baan % 2 else 0.36
		return v - (0.14 if y > 75 else 0.0) - (0.08 if y == 75 else 0.0))
	return d

static func _touwlijn(d: Doek, a: Vector2, b: Vector2, zak: float) -> void:
	var n := int(a.distance_to(b) * 1.3)
	for i in n + 1:
		var t := float(i) / n
		var q := a.lerp(b, t) + Vector2(0, zak * 4.0 * t * (1.0 - t))
		for w: Array in [[0, 2, 0.16], [0, -1, 0.20], [0, 0, 0.94], [0, 1, 0.78]]:
			var p := Vector2i(int(q.x) + w[0], int(q.y) + w[1])
			if p.x < 0 or p.y < 0 or p.x >= d.b or p.y >= d.h: continue
			var v: float = w[2] if w[2] < 0.5 else w[2] - (0.24 if i % 4 == 0 else 0.0)
			d.img.set_pixelv(p, Color(v, v, v))

static func _pont_touwen() -> Doek:                         # waar er altijd een touw was, zitten er nu drie
	var d := Doek.new(1.24)
	d.plek("pontkade", 126, 136, [["pont", "pont#0"]])
	d.vul(func(x: int, y: int) -> Variant: return d.img.get_pixel(x, y).lerp(Color(0.80, 0.80, 0.80), 0.16))
	# drie meerpalen vooraan, en om elke paal een touw dat strak naar de pont loopt
	for q: Array in [[26, 92, 44, 62], [66, 98, 74, 74], [112, 92, 102, 64]]:
		d.vul(func(x: int, y: int) -> Variant:
			var u: float = (x - q[0]) / 7.0
			if absf(u) > 1.0: return null
			var top: float = q[1] - 13.0 - 2.4 * sqrt(1.0 - u * u)
			if y < top: return null
			if absf(u) > 0.88 or y < top + 1.0: return 0.10
			return 0.62 if y < q[1] - 11.0 + 2.0 * sqrt(1.0 - u * u) else 0.44 - 0.20 * u, Rect2i(q[0] - 8, q[1] - 18, 17, 40))
		_touwlijn(d, Vector2(q[2], q[3]), Vector2(q[0], q[1] - 4), 2.5)
		_touwlijn(d, Vector2(q[2] + 1, q[3] + 1), Vector2(q[0] + 1, q[1] - 2), 2.5)
		for i in 3: d.vul(func(x: int, y: int) -> Variant:
			var u: float = (x - q[0]) / 8.5
			if absf(u) > 1.0: return null
			var t: float = y - (q[1] - 6.0 + i * 3.0 + 2.2 * sqrt(1.0 - u * u))
			return null if t < 0.0 or t >= 3.0 else (0.14 if t >= 2.0 else 0.93 - 0.28 * float((x + i) % 3 == 0)), Rect2i(q[0] - 9, q[1] - 8, 19, 16))
	d.scherp = 0.4
	return d

static func _brood_doek() -> Doek:                          # al drie dagen klaar voor de overkant
	var d := Doek.new()
	d.plek("pontkade", 130, 150)
	_achtergrond(d, 3, 0.86, 0.40)
	d.vul(func(x: int, y: int) -> Variant: return (0.20 if y in [64, 74] or y == 83 else 0.50 + 0.05 * sin(x * 0.21 + y * 0.9) - 0.04 * float(y > 74)) if y >= 64 else null)      # een bank
	var v := Dingen.Vat.new()
	v.maat = 1.02
	v.T = Transform3D(Basis(Dingen.RECHTS, Vector3.UP, Dingen.RECHTS.cross(Vector3.UP)), Vector3.ZERO)
	var snee := func(q: Vector3, _n: Vector3) -> Variant: return -2 if fposmod(q.x + q.z * 0.5, 2.3) < 0.7 and q.y > 0.9 else 0
	var i := 0
	for q: Array in [[-10.4, 2.3, 0.4], [-3.4, 2.3, 1.0], [3.7, 2.3, 0.8], [10.6, 2.3, 0.2], [-7.0, 6.4, -0.2], [0.2, 6.5, 0.2], [7.4, 6.3, -0.4], [-3.0, 10.2, -0.6], [4.0, 10.0, -0.8]]:
		v.bol(Vector3(q[0], q[1], q[2]), Vector3(4.0, 2.5, 3.2), "korst", "brood%d" % i, {"kl": snee, "hoek": Vector3(0, q[2] * 0.3, 0)})
		i += 1
	var op: Array = []                                      # de doek, aan de rechterkant een stukje opgetild
	var onder: Array = []
	for j in 19:
		var t := j / 18.0
		var x := lerpf(-15.2, 7.6, t)
		var y := 13.4 - 0.052 * pow(x + 1.0, 2.0) + 0.5 * sin(x * 1.1) + 2.4 * maxf(0.0, t - 0.82) / 0.18
		op.append([x, y])
		onder.push_front([x, y - 0.5])
	v.plaat(Vector3(0, 0, 0.4), op + onder, 4.2, "wit", "doek", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var a := fposmod(q.x * 1.15 + absf(q.x) * 0.25, 2.6) < 1.3
		var b_ := fposmod(q.z, 2.6) < 1.3
		return ["stof_r", 4] if a and b_ else (["stof_r", 2] if a or b_ else -1)})
	_vat(d, v, 60, 68)
	return d

static func _donkere_overkant() -> Doek:
	var d := Doek.new()
	d.plek("pontkade", 148, 66, [], "avond")
	d.vul(func(x: int, y: int) -> Variant:                  # alle ramen zijn uit
		var k := d.img.get_pixel(x, y)
		var f := clampf((y - 32.0) / 8.0, 0.0, 1.0) * clampf((x - 14.0) / 14.0, 0.0, 1.0)
		return k.lerp(Color(0.10, 0.10, 0.15) if k.get_luminance() < 0.36 or y > 44 else Color(0.24, 0.24, 0.32), f * 0.86), Rect2i(14, 30, 100, 25))
	for q: Array in [[74, 48], [74, 49], [75, 48], [75, 49]]: d.img.set_pixel(q[0], q[1], Color(1, 0.97, 0.9))         # op een na
	for y in range(56, 74): if Ruis.punt(1, y, 3) > 0.45: for x in range(73, 77): d.img.set_pixel(x + int(Ruis.punt(2, y, 3) * 3.0) - 1, y, Color(0.72, 0.70, 0.66))
	d.van = 0.0
	d.gamma = 1.05
	return d

static func _otter_pet() -> Doek:                            # Otter, met zijn pet in zijn handen
	var d := Doek.new()
	d.plek("pontkade", 120, 120)
	_achtergrond(d, 3, 0.80, 0.42)
	var o := Blootshoofds.new()
	d.plaat(Art.Plaat.new(o.teken("sip", false), -44, -96), 57, 68)
	d.vul(func(x: int, y: int) -> Variant:                  # zijn trui loopt door tot onder de rand van de foto
		if y < 68 or absf(x - 57.0) > 31.0 + (y - 68) * 0.5: return null
		if absf(x - 57.0) > 30.0 + (y - 68) * 0.5: return 0.20
		return 0.36 if fposmod(y - 66.0 - absf(x - 57.0) * 0.06, 7.0) < 3.4 else 0.90 - 0.002 * absf(x - 50.0))
	var pet := o.teken("neutraal", true)
	pet = pet.get_region(pet.get_used_rect())
	var q := Penseel.new(B, H)
	var mouw := [Color("#F4EFE6"), Color("#E8E2DA"), Color("#B9B4B8")]
	for k: int in [-1, 1]: q.st([[57 + k * 35, 84], [57 + k * 30, 74]], 10, mouw, {"toon": 1})
	d.img.blend_rect(q.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	d.img.blend_rect(pet, Rect2i(Vector2i.ZERO, pet.get_size()), Vector2i(57 - pet.get_width() / 2, 81 - pet.get_height()))
	var bont := [Color("#8A6A58"), Color("#6E5244"), Color("#58402F"), Color("#463226"), Color("#33251E")]
	var p := Penseel.new(B, H)
	for k: int in [-1, 1]: p.ov(57 + k * 26, 72, 5.6, 5.0, bont, {"bol": true})
	d.img.blend_rect(p.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	return d

static func _brug_dag() -> Doek: return _brug(true)

static func _twee_ramen() -> Doek:                          # aan elke kant van de brug een raam, en achter elk raam een broer die niet naar de ander kijkt
	var d := Doek.new()
	d.vul(func(x: int, y: int) -> Variant:
		var links := x < 41
		var u := x if links else B - 1 - x
		if u < 41 and y < 72:                                # twee huizen, met de gevel naar elkaar toe
			if u >= 39: return 0.10
			if u >= 8 and u < 34 and y >= 14 and y < 52:
				if u < 10 or u >= 32 or y < 16 or y >= 50: return 0.72
				return 0.93 - 0.10 * Vector2((u - 21) / 12.0, (y - 30) / 17.0).length()
			if u >= 6 and u < 36 and y >= 52 and y < 55: return 0.62
			var rij := y / 4
			var v := 0.27 if (y % 4 == 0 or (u + rij * 4) % 9 == 0) else 0.36 + 0.05 * (Ruis.punt((u + rij * 4) / 9, rij, 8 if links else 9) - 0.5)
			return v if links else v - 0.07
		if y < 50:                                           # ertussen de avond, en ver weg de brug
			var v := 0.44 + y * 0.004 + 0.05 * (Ruis.wolk(x + 10.0, y * 2.0, 14.0, 3) - 0.5)
			var dek := 42.0 - 3.0 * cos((x - 57.0) / 16.0 * PI * 0.5)
			if y >= dek: return 0.13 if Vector2((x - 57.0) / 8.0, (y - 50.0) / 7.0).length() > 1.0 else 0.50
			if y >= dek - 4.0 and (y < dek - 3.0 or x % 3 == 0): return 0.16
			if absi(x - 57) < 1 and y > 27: return 0.14
			if Vector2(x - 56.5, y - 26).length() < 1.8: return 0.98
			return v + 0.34 * exp(-Vector2(x - 57, y - 26).length_squared() / 50.0)
		var w := _water(x, y, 50, 0.40, 5, 0.8)
		if u < 41: return 0.20 if y < 74 else w - 0.05 + (0.34 if u > 10 and u < 32 and Ruis.punt(x / 5, y, 4) > 0.34 else 0.0)
		return w + (0.35 if absi(x - 57) < 2 and Ruis.punt(1, y, 6) > 0.4 else 0.0))
	for q: Array in [["schildpad@blauw/mokt/3", 22, 0.72, 10], ["schildpad@rood/moktB/0", 92, 1.35, 82]]:
		var pl := Doek.stuk("beeld/dieren/" + (q[0] as String).get_slice("/", 0), q[0])
		for y in pl.img.get_height():
			for x in pl.img.get_width():
				var k := pl.img.get_pixel(x, y)
				if k.a == 0.0: continue
				var p := Vector2i(q[1] + pl.dx + x, 71 + pl.dy + y)
				if p.x < q[3] or p.x >= q[3] + 22 or p.y < 16 or p.y >= 50: continue      # alleen wat je door het raam ziet
				var m: float = q[2] if absf(k.r - k.b) > 0.22 and k.g < maxf(k.r, k.b) - 0.14 and k.get_luminance() < 0.62 else 0.92
				d.img.set_pixelv(p, Color(k.r * m, k.g * m, k.b * m))
	d.vul(func(x: int, y: int) -> Variant:                  # de roeden van de ramen ervoor
		for a: int in [21, 92]: if absi(x - a) < 1 and y >= 16 and y < 24: return 0.70
		return 0.70 if y == 24 and ((x > 9 and x < 32) or (x > 81 and x < 104)) else null)
	return d

static func _twee_pakjes() -> Doek:                         # een rood en een blauw: in de krant een licht en een donker
	var d := Doek.new()
	d.vul(func(x: int, y: int) -> Variant:
		if y < 46: return 0.62 + 0.03 * sin(x * 0.9) * float((x / 7) % 2) - 0.10 * (Vector2((x - 57) / 70.0, (y - 30) / 50.0).length())
		if y < 48: return 0.26
		return 0.42 + 0.05 * sin(x * 0.13 + floorf((y - 48) / 9.0) * 2.0) - (0.16 if (y - 48) % 9 == 0 else 0.0))
	for q: Array in [[32, 70, "stof_r", -0.28, 1.35, 0], [82, 72, "blauw_d", 0.34, 0.66, 1]]:
		d.vul(func(a: int, c: int) -> Variant: return d.img.get_pixel(a, c).darkened(0.40) if Vector2((a - q[0] + 3) / 28.0, (c - q[1] - 2) / 9.0).length() < 1.0 else null, Rect2i(q[0] - 34, q[1] - 12, 62, 24))
		var v := Dingen.Vat.new()
		v.maat = 1.16
		v.T = Transform3D(Basis(Vector3.UP, q[3]), Vector3.ZERO)
		v.doos(Vector3(0, 3.8, 0), Vector3(5.6, 3.8, 4.6), q[2], "pak", {"rond": 0.3, "kl": func(p: Vector3, n: Vector3) -> Variant: return 1 if n.y > 0.8 and absf(absf(p.x) + p.z * 0.35 - 3.4) < 0.16 else 0})
		for l: Array in [[Vector3(5.9, 4.1, 0.34), 0.0], [Vector3(0.34, 4.1, 4.9), 0.0]]: v.doos(Vector3(0, 3.8, 0), l[0], "room", "touw", {"rond": 0.1})
		for k: float in [-1.0, 1.0]:
			v.draad([Vector3(0, 7.9, 0), Vector3(1.6 * k, 9.9, 1.6 * k), Vector3(3.2 * k, 9.1, 2.6 * k), Vector3(1.4 * k, 7.9, 1.2 * k)], 0.34, "room", "strik")
			v.draad([Vector3(0, 7.9, 0), Vector3(1.8 * k, 7.9, -1.8 * k), Vector3(3.0 * k, 7.8, -3.4 * k)], 0.34, "room", "strik")
		if q[5] == 1: v.doos(Vector3(2.4, 7.72, 2.6), Vector3(1.9, 0.10, 1.2), "papier", "kaartje", {"rond": 0.04, "hoek": Vector3(0, 0.3, 0)})
		else: v.doos(Vector3(-2.6, 7.72, 2.4), Vector3(1.9, 0.10, 1.2), "papier", "kaartje", {"rond": 0.04, "hoek": Vector3(0, -0.2, 0)})
		var p := v.klaar()
		d.plaat(p, q[0], q[1], Color(q[4], q[4], q[4]))
	return d

static func _brug(dag: bool) -> Doek:                       # dezelfde brug, van dezelfde plek: in de regen bij nacht, of in de zon
	var d := Doek.new()
	var dek := func(x: float) -> float: return 51.0 - 9.0 * cos((x - 57.0) / 62.0 * PI * 0.5)
	var bogen := [[57.0, 20.0, 15.0], [15.0, 13.0, 10.0], [99.0, 13.0, 10.0]]
	var daken := [[-4, 14, 27], [12, 26, 32], [26, 34, 29], [34, 46, 35], [70, 82, 33], [82, 90, 28], [90, 104, 34], [103, 118, 29]]
	var boven := func(x: float, y: float) -> float:        # alles boven het water
		var gloed := 0.0 if dag else exp(-Vector2(x - 57.0, (y - 19.0) * 1.1).length_squared() / 340.0)
		var v := 0.25 + y * 0.0035 + 0.09 * (Ruis.wolk(x + 60.0, y * 2.0, 16.0, 9) - 0.5)
		if dag: v = 0.78 + y * 0.003 + (0.13 if Ruis.wolk(x * 0.7 + 20.0, y * 2.0, 13.0, 4) > 0.56 else 0.0)
		for q: Array in daken:                              # huizen in de verte
			var top: float = q[2] + absf(x - (q[0] + q[1]) * 0.5) * 0.55 - 2.0
			if x >= q[0] and x < q[1] and y > top:
				var raam := int(x - q[0]) % 5 == 2 and int(y) % 7 in [3, 4]
				if dag: v = (0.50 if y < top + 3.0 else 0.66 + 0.10 * Ruis.punt(int(q[0]), 1, 7)) - (0.22 if raam and y > top + 4.0 else 0.0)
				else: v = 0.17 + (0.42 if raam and Ruis.punt(int(x), int(y) / 7, 3) > 0.62 else 0.0)
		v += gloed * 0.62
		if absf(x - 57.0) < 1.0 and y > 23.0: v = 0.06 if x < 57.0 else 0.20
		if absf(x - 57.0) < 2.6 and y > 38.0: v = 0.10
		if absf(x - 57.0) < 4.0 and y >= 14.0 and y <= 23.0: v = (0.99 if not dag else 0.80) if absf(x - 57.0) < 3.0 - (y - 14.0) * 0.1 and y < 22.5 else 0.06
		if absf(x - 57.0) < 5.5 - maxf(0.0, 14.0 - y) * 1.4 and y < 14.0 and y > 9.6: v = 0.07
		var top: float = dek.call(x)
		if y < top: return v
		var t := y - top
		var licht := (0.55 + gloed * 0.9 + 0.35 * exp(-pow((x - 57.0) / 26.0, 2.0))) if not dag else 1.02
		if t < 1.0: return minf(1.0, 0.72 * licht + 0.12)
		if t < 6.0: return (0.34 if fposmod(x + 2.0, 9.0) < 1.0 else 0.56 + 0.08 * (Ruis.punt(int(x + 2.0) / 9, 1, 2) - 0.5)) * licht
		if t < 7.5: return 0.20 * licht
		for q: Array in bogen:
			var a := Vector2((x - q[0]) / q[1], (y - 66.0) / q[2]).length()
			if a < 1.0: return (0.13 + 0.10 * clampf((y - 50.0) / 16.0, 0.0, 1.0)) if not dag else (0.24 if a > 0.80 + (x - q[0]) * 0.006 else 0.60 + 0.012 * (y - 50.0))
			if a < 1.22: return (0.22 if fposmod(atan2(y - 66.0, x - q[0]) * 7.0, 1.0) < 0.16 else 0.52) * licht
		var rij := int(t / 4.0)
		return (0.24 if fposmod(t, 4.0) < 1.0 or fposmod(x + rij * 4.5, 9.0) < 1.0 else 0.38 + 0.06 * (Ruis.punt(int(x + rij * 4.5) / 9, rij, 5) - 0.5)) * licht
	d.vul(func(x: int, y: int) -> Variant:
		if y <= 65: return clampf(boven.call(x, y), 0.0, 1.0)
		var t := y - 65.0                                   # het water: alles nog een keer, op zijn kop en gebroken
		var v: float = boven.call(x + sin(y * 1.9) * (0.6 + t * 0.09), 66.0 - t * 1.9 + Ruis.punt(0, y, 4) * 2.0)
		v = v * 0.62 + (0.05 if not dag else 0.16)
		if Ruis.vlek(x * 0.5 + 9.0, y * 2.4, 4.0, 14) > 0.70: v += 0.10 if not dag else 0.20
		return clampf(v, 0.0, 1.0))
	if dag:
		d.dier("eend", "zit", 0, 86, 76, Color(1.1, 1.1, 1.1), 0.62)      # en een eend die het zich herinnert
		d.vul(func(x: int, y: int) -> Variant:
			var g := 74.0 + sin(x * 0.7) * 0.6
			return (0.95 if y < g + 1.0 else 0.50) if y >= g and y < 79.0 and absf(x - 86.0) < 13.0 - (y - 74.0) * 1.5 else null)
		d.van = 0.08
		return d
	d.na = func(x: int, y: int, v: float) -> float:
		for laag: Array in [[11, 25, 9, 3.4, 0.30], [7, 17, 6, 2.8, 0.14]]:      # regen in twee lagen, schuin
			var u: float = x + y / float(laag[3])
			var kol := floori(u / laag[0])
			var q := Ruis.punt(kol, 3, laag[0])
			if floori(fposmod(u, laag[0])) == int(q * laag[0]) and fposmod(y + q * 97.0, laag[1]) < laag[2] + q * 4.0: v += laag[4]
		var top: float = dek.call(x)                        # en het spat op de leuning
		if y < top and y > top - 3.0 and Ruis.punt(x, y, 41) < 0.10: v += 0.35
		if y > 66 and Ruis.punt(x / 3, y, 43) < 0.035: v += 0.22
		return v
	d.van = 0.02
	d.gamma = 0.86
	return d
