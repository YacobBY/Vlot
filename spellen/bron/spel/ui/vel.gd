# SPDX-License-Identifier: GPL-3.0-or-later
class_name Vel
extends Control
## Een stuk om te lezen en uit te knippen: een brief, een verklaring, de achterkant van een foto. Elk soort papier heeft zijn eigen letter en zijn eigen kop.
##   var v := Vel.open("hotel")     v.leg(maat)          zet de woorden neer; past het niet op een blad, dan slaat het om (v.pagina, v.paginas())
##   v.woord_op(p)                  welk woord ligt daar (-1 = geen)        v.zin_van(nr) -> [eerste, laatste]
##   v.kies(van, tot)               deze woorden liggen onder de schaar     v.knip() -> Strook       v.terug(strook): het past weer in het gat
##   v.links(lijn)                  de eerste letters van de regels (de advertentie van Meeuw)
var id := ""
var stuk := {}
var soort := "brief"
var pagina := 0
var woorden: Array = []                 ## {"t", "r": Rect2, "p": pagina, "regel": nr, "al": alinea, "weg": null of de Strook}
var van := -1                           ## wat er nu onder de schaar ligt
var tot := -1
var gloei := ""                         ## dit woord licht op: een hint
var punten := false                     ## de punten lichten op: daar knip je een hele zin
var fs := 18.0
var hoogst := 20.0                     ## zo groot mogen de letters worden als er plaats is
var laagst := 16.4                     ## en zo klein, voor het op een tweede blad verdergaat
var merk := -1                         ## deze alinea is aangestreept
var merk_op := 1.0                     ## zo fel
var zwart := {}                         ## stiftgedicht: deze woorden zijn zwart gemaakt
var _paginas := 1
var _regelhoog := 24.0
var _rand := PackedVector2Array()
var _t := 0.0
var _kop_op := 0.0
var eerste := []                        ## van een advertentie: de eerste letter van elke regel, [letter, Rect2]
var letters_aan := 0                    ## zoveel daarvan lichten op

static func stukken() -> Dictionary:
	var uit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["stukken"]
	uit.merge(Staat.weet("eigen_stukken", {}))                    # wat het kind zelf schreef: zijn verklaring (verhaal 2, hoofdstuk 7)
	return uit
static func los() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["los"]
static func open(id_: String, stuk_ := {}) -> Vel:
	var v := Vel.new()
	v.id = id_
	v.stuk = stuk_ if not stuk_.is_empty() else stukken()[id_]
	v.soort = str(v.stuk["soort"])
	v.name = "vel_" + id_
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var al := 0
	for regel: String in v.stuk["tekst"]:
		for w in regel.split(" ", false): v.woorden.append({"t": w, "r": Rect2(), "p": 0, "regel": 0, "al": al, "weg": null})
		al += 1
	return v

## Wiens letter is dit? Een stuk kan door twee mensen geschreven zijn, om en om (`handen`: per alinea een soort papier).
func soort_van(i: int) -> String:
	var h: Array = stuk.get("handen", [])
	return h[woorden[i]["al"]] if int(woorden[i]["al"]) < h.size() else soort

func paginas() -> int: return _paginas
func voorkant() -> bool: return stuk.has("foto") and pagina == 0      ## de foto zelf; omgedraaid staat er tekst

const KOP_HOOG := {"brief": 66.0, "stadhuis": 50.0, "boek": 44.0, "menu": 46.0, "advertentie": 10.0, "krat": 14.0, "foto": 10.0, "briefje": 8.0, "plank": 44.0, "blok": 40.0, "nat": 46.0, "behang": 12.0, "schrift": 10.0, "bon": 22.0, "krant": 46.0,
	"huib": 12.0, "siem": 12.0, "siemnat": 10.0, "moeder": 12.0, "kaartje": 46.0, "stempel": 20.0, "knipsel": 46.0, "verklaring": 44.0, "gevraagd": 10.0, "vals": 50.0, "groen": 12.0, "meeuw": 10.0, "krijt": 30.0}

func leg(maat: Vector2) -> void:
	size = maat
	_rand = Papier.rand(maat, hash(id) % 1000 + 3, 2 if soort == "krat" else 1, 34.0)
	var g := clampf(maat.x / 336.0, 1.0, 1.35)
	_kop_op = float(KOP_HOOG.get(soort, 10.0)) * g
	if soort in ["moeder", "groen"] and stuk.has("kop"): _kop_op = 44.0 * g
	var goed := false
	var q := (hoogst if soort != "stadhuis" else hoogst - 1.5) * g
	while q >= laagst * g:                                   # eerst proberen of het op een blad past
		if _zet(q) == 1:
			goed = true
			break
		q -= 0.5
	if not goed: _zet(maxf(laagst, minf(17.0, hoogst)) * g)
	if soort == "advertentie":                               # elke regel blijft een regel: om de eerste letters gaat het
		q = fs
		while q > 11.0 and range(woorden.size()).any(func(i: int) -> bool: return i > 0 and woorden[i]["regel"] != woorden[i - 1]["regel"] and woorden[i]["al"] == woorden[i - 1]["al"]):
			q -= 0.5
			_zet(q)
	pagina = mini(pagina, aantal() - 1)
	queue_redraw()

## Zo hoog is het vel als er geen wit onder de laatste regel blijft. Na leg().
func hoog_nodig() -> float: return (woorden[-1]["r"] as Rect2).end.y + 34.0 if not woorden.is_empty() else size.y

## De voorkant van een foto is een afdruk, geen heel vel: zo groot als de foto met een rand.
func _foto_hoog() -> float: return minf(size.y, (size.x - 28.0) * 0.7 + 62.0)
func aantal() -> int: return _paginas + (1 if stuk.has("foto") else 0)

func _zet(q: float) -> int:
	fs = q
	_regelhoog = roundf(q * (1.34 if not soort in ["advertentie", "gevraagd"] else 1.9 if soort == "advertentie" else 1.36))
	var zij := 30.0 if soort in ["boek", "moeder"] else 20.0
	var breed := size.x - zij - (18.0 if soort != "advertentie" else 12.0)
	var x := 0.0
	var y := _kop_op + _regelhoog * 0.9
	var p := 0
	var nr := 0
	var al := 0
	var sp := Papier.spatie(soort, q)
	var laag := size.y - 16.0
	eerste = []
	for i in woorden.size():
		var w: Dictionary = woorden[i]
		var b := Papier.breed(soort_van(i), w["t"], q)
		var erna := sp + Papier.breed(soort_van(i), woorden[i + 1]["t"], q) if str(w["t"]).to_lower() == "'s" and i + 1 < woorden.size() else 0.0      # 's nachts blijft op een regel
		if w["al"] != al or x > 0.0 and x + b + erna > breed:
			y += _regelhoog * (1.0 if w["al"] == al or soort == "advertentie" else 1.34 if soort != "gevraagd" else 1.5)
			x = 0.0
			nr += 1
			al = w["al"]
			if y > laag or p == 0 and _paginas > 1 and y > laag - 22.0:      # onderaan blijft plaats voor de omgeslagen hoek
				p += 1
				y = 16.0 + _regelhoog * 0.9
		w["r"] = Rect2(zij + x, y - q * 0.98, b, q * 1.28)
		w["p"] = p
		w["regel"] = nr
		if soort in ["advertentie", "gevraagd"] and soort_van(i) != "gevraagd" and (i == 0 or woorden[i - 1]["al"] != w["al"]):      # de eerste letter van elke regel (een haakje ervoor telt niet)
			var haak := 1 if str(w["t"])[0] == "(" else 0
			var voor := Papier.breed(soort_van(i), "(", q) if haak == 1 else 0.0
			eerste.append([str(w["t"])[haak], Rect2(zij + voor - 2.0, y - q * 0.98, Papier.breed(soort_van(i), str(w["t"])[haak], q) + 4.0, q * 1.2), soort_van(i)])
		x += b + sp
	_paginas = p + 1
	return _paginas

func _blad() -> int: return pagina - (1 if stuk.has("foto") else 0)
func zichtbaar(i: int) -> bool: return woorden[i]["p"] == _blad()

## Het woord onder deze plek; `dichtst` = anders het dichtstbijzijnde op de dichtstbijzijnde regel (tijdens het vegen).
func woord_op(p: Vector2, dichtst := false) -> int:
	if voorkant(): return -1
	var best := -1
	var af := INF
	for i in woorden.size():
		if not zichtbaar(i): continue
		var r: Rect2 = woorden[i]["r"]
		var hoog := absf(p.y - r.get_center().y)
		var opzij := maxf(0.0, maxf(r.position.x - p.x, p.x - r.end.x))
		if not dichtst and (hoog > _regelhoog * 0.62 or opzij > 9.0): continue
		var d := hoog * 4.0 + opzij
		if d < af:
			af = d
			best = i
	return best

## Zit hier de punt van een zin? Dan het woord waar die punt aan zit, anders -1. De punt is klein, dus ruim eromheen; maar wie midden op het woord tikt wil het woord.
func punt_op(p: Vector2) -> int:
	for i in woorden.size():
		if not zichtbaar(i) or woorden[i]["weg"] != null or not _einde(i): continue
		var r: Rect2 = woorden[i]["r"]
		var q := Vector2(r.end.x - 2.0, r.end.y - r.size.y * 0.3)
		if absf(p.x - q.x) < 13.0 + maxf(0.0, p.x - q.x) * 0.4 and absf(p.y - q.y) < 17.0 and p.x > r.get_center().x + minf(7.0, r.size.x * 0.2): return i
	return -1

func _einde(i: int) -> bool: return str(woorden[i]["t"])[-1] in [".", "?", "!"]
func _begint(i: int) -> bool: return i == 0 or _einde(i - 1) or woorden[i - 1]["al"] != woorden[i]["al"]

func zin_van(i: int) -> Array:
	var a := i
	while not _begint(a): a -= 1
	var b := i
	while b + 1 < woorden.size() and not _einde(b) and woorden[b + 1]["al"] == woorden[b]["al"]: b += 1
	return [a, b]

## Wat er nog in het papier zit, aan een stuk, rond het eerste woord.
func kies(a: int, b: int) -> void:
	van = -1
	tot = -1
	if a >= 0 and b >= 0 and woorden[a]["weg"] == null:
		var s := 1 if b >= a else -1
		var e := a
		while e != b and woorden[e + s]["weg"] == null and zichtbaar(e + s): e += s
		van = mini(a, e)
		tot = maxi(a, e)
	queue_redraw()

func is_zin(a: int, b: int) -> bool: return _begint(a) and _einde(b) and b > a

## Wie een hele zin veegt schiet makkelijk een woord door. Hangt er aan het eind (of het begin) een los woord van een andere zin aan, dan blijft dat zitten.
func netjes() -> void:
	if van < 0 or tot - van < 2: return
	if not _einde(tot) and _einde(tot - 1) and _begint(tot) and tot - van >= 3: tot -= 1
	if _einde(van) and not _begint(van) and _begint(van + 1) and tot - van >= 3: van += 1

func knip() -> Strook:
	if van < 0: return null
	var heel := is_zin(van, tot)
	var w := []
	for i in range(van, tot + 1):
		var t: String = woorden[i]["t"]
		if not heel:                                         # een los woord zonder zijn komma of punt
			if i == tot: t = t.rstrip(".,:;!?\"”")
			if i == van: t = t.lstrip("„\"“(")
		w.append({"t": t if t != "" else str(woorden[i]["t"]), "nr": i})
	var s := Strook.knip(id, soort_van(van), w, heel)
	for i in range(van, tot + 1): woorden[i]["weg"] = s
	van = -1
	tot = -1
	queue_redraw()
	return s

## Terug in het gat. Geeft waar het lag, als midden.
func terug(s: Strook) -> Vector2:
	var m := Vector2.ZERO
	var n := 0
	for w: Dictionary in woorden: if w["weg"] == s:
		w["weg"] = null
		m += (w["r"] as Rect2).get_center()
		n += 1
	queue_redraw()
	return m / n if n > 0 else size * 0.5

func gat_op(p: Vector2) -> Strook:
	var i := woord_op(p)
	return woorden[i]["weg"] if i >= 0 else null

## De woorden a tot en met b als rechthoeken, een per regel.
func vlakken_van(a: int, b: int) -> Array[Rect2]:
	var uit: Array[Rect2] = []
	var regel := -1
	for i in range(a, b + 1):
		if not zichtbaar(i): continue
		var r: Rect2 = woorden[i]["r"]
		if woorden[i]["regel"] == regel: uit[-1] = uit[-1].merge(r)
		else: uit.append(r)
		regel = woorden[i]["regel"]
	return uit

func _process(delta: float) -> void:
	_t += delta
	if van >= 0 or gloei != "" or punten: queue_redraw()

func _draw() -> void:
	if _rand.size() < 3: return
	var s := Papier.van(soort)
	if voorkant():
		var b := size.x - 28.0
		var h := minf(b * 0.7, size.y - 62.0)
		Papier.leg(self, Papier.rand(Vector2(size.x, _foto_hoog()), 17, 1, 40.0), Color("f7f2e4"), 3.0)
		draw_rect(Rect2(14, 14, b, h).grow(1.5), Color("2a2730"))
		draw_texture_rect(Strook.foto_van(stuk["foto"]), Rect2(14, 14, b, h), false)
		_hoek(_foto_hoog())
		return
	Papier.leg(self, _rand, s["papier"], 3.0)
	_versier()
	if merk >= 0:
		var al := range(woorden.size()).filter(func(n: int) -> bool: return int(woorden[n]["al"]) == merk)
		if not al.is_empty(): for r in vlakken_van(al[0], al[-1]): draw_rect(r.grow_individual(4.0, 1.0, 4.0, 2.0), Color(1.0, 0.85, 0.25, 0.62 * merk_op))
	var i := 0
	while i < woorden.size():                                # de gaten: daar zie je het bureau door het papier
		var w: Dictionary = woorden[i]
		if w["weg"] == null or not zichtbaar(i):
			i += 1
			continue
		var j := i
		while j + 1 < woorden.size() and woorden[j + 1]["weg"] == w["weg"] and zichtbaar(j + 1): j += 1
		for r in vlakken_van(i, j):
			var g := r.grow_individual(3.0, 0.0, 3.0, 1.0)
			draw_rect(g, Color("4a3330"))
			draw_rect(Rect2(g.position, Vector2(g.size.x, 2.5)), Color("2a1c22"))
			draw_rect(Rect2(g.position, Vector2(2.0, g.size.y)), Color("2a1c22"))
			draw_rect(Rect2(g.position.x, g.end.y - 1.0, g.size.x, 1.0), (s["papier"] as Color).lightened(0.3))
		i = j + 1
	for n in woorden.size():
		var w: Dictionary = woorden[n]
		if not zichtbaar(n) or w["weg"] != null: continue
		var r: Rect2 = w["r"]
		if zwart.has(n):
			draw_rect(Rect2(r.position.x - 3.0, r.position.y + 1.0, r.size.x + 6.0, r.size.y - 1.0), Color("1b1920"))
			continue
		if gloei != "" and Papier and Stad.kaal(w["t"]) == gloei: draw_rect(r.grow(3.0), Color(1.0, 0.86, 0.3, 0.45 + 0.25 * sin(_t * 5.0)))
		Papier.schrijf(self, soort_van(n), w["t"], Vector2(r.position.x, r.position.y + fs * 0.98), fs)
		if punten and _einde(n):
			var q := Vector2(r.end.x - 2.0, r.end.y - r.size.y * 0.27)
			draw_arc(q, 7.0 + sin(_t * 4.0) * 1.2, 0.0, TAU, 20, Color("c4362f", 0.85), 1.6)
	if van >= 0: for r in vlakken_van(van, tot): _stippel(r.grow_individual(3.0, 0.5, 3.0, 1.5))
	for n in mini(letters_aan, eerste.size()):
		var r: Rect2 = eerste[n][1]
		draw_rect(r.grow(2.0), Color("c4362f"))
		Papier.schrijf(self, eerste[n][2], eerste[n][0], Vector2(r.position.x + 2.0, r.position.y + fs * 0.98), fs, Color("fff6df"))
	if aantal() > 1: _hoek(size.y)

func _stippel(r: Rect2) -> void:
	draw_rect(r, Color(1, 0.93, 0.5, 0.28) if soort != "menu" else Color(1, 1, 1, 0.14))
	var k := Color("c4362f")
	var om := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = om[i]
		var b: Vector2 = om[(i + 1) % 4]
		var l := a.distance_to(b)
		var s := fmod(_t * 14.0, 8.0) - 8.0
		while s < l:
			draw_line(a.lerp(b, clampf(s / l, 0, 1)), a.lerp(b, clampf((s + 4.5) / l, 0, 1)), k, 1.6)
			s += 8.0

## De hoek rechtsonder: omslaan, of de foto omdraaien.
func _hoek(y: float) -> void:
	var z := 34.0
	var p := Vector2(size.x, y)
	draw_colored_polygon(PackedVector2Array([p, p - Vector2(z, 0), p - Vector2(0, z)]), Color("4a3330"))
	var k: Color = Papier.van(soort)["papier"]
	draw_colored_polygon(PackedVector2Array([p - Vector2(z, 0), p - Vector2(0, z), p - Vector2(z - 2.0, z - 2.0)]), k.darkened(0.2) if soort != "menu" else k.lightened(0.25))
	draw_polyline(PackedVector2Array([p - Vector2(z, 0), p - Vector2(0, z), p - Vector2(z - 2.0, z - 2.0), p - Vector2(z, 0)]), k.darkened(0.45), 1.0)
	var tekst := "draai om" if voorkant() else "verder op het volgende blad" if _blad() < _paginas - 1 else "terug naar het begin"      # een proefspeler zag niet dat er meer was
	var meer := not voorkant() and _blad() < _paginas - 1      # er komt nog een blad: dat mag je niet missen, dus groter, donkerder, en met een pijl
	var fs_ := 15 if meer else 13
	if meer: tekst += " »"
	var b := Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_).x
	if meer: draw_rect(Rect2(p.x - z - 14.0 - b, p.y - 24.0, b + 12.0, 21.0), Color(Papier.van(soort)["papier"], 0.92))
	draw_string(Stijl.KNOP, Vector2(p.x - z - 8.0 - b, p.y - 8.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_, Color("8a6a5a") if voorkant() else Color(Papier.van(soort)["inkt"], 0.95 if meer else 0.62))
func hoek_vlak() -> Rect2: return Rect2(size.x - 58.0, (_foto_hoog() if voorkant() else size.y) - 58.0, 62.0, 62.0) if aantal() > 1 else Rect2()

# ------------------------------------------------------------------ wat er nog meer op het papier staat

func _versier() -> void:
	var s := Papier.van(soort)
	var inkt: Color = s["inkt"]
	var g := clampf(size.x / 336.0, 1.0, 1.35)
	var bovenaan: bool = _blad() == 0
	match soort:
		"foto":                                              # de achterkant van fotopapier
			for i in 5: draw_rect(Rect2(14, 26 + i * size.y / 5.0, size.x - 28, 1), Color(inkt, 0.07))
			draw_rect(Rect2(size.x - 74, size.y - 74 if aantal() < 2 else 12.0, 52, 16), Color("8a6a5a", 0.25), false, 1.0)
		"brief":
			draw_rect(Rect2(7, 7, size.x - 14, size.y - 14), Color("b98a3c", 0.55), false, 1.0)
			if bovenaan: _luifel(Vector2(size.x * 0.5, 15.0 * g), g)
		"stadhuis":
			if bovenaan:
				_midden(str(stuk.get("kop", "")), 30.0 * g, 15.5 * g, inkt)
				draw_rect(Rect2(20, 38.0 * g, size.x - 40, 2), inkt)
				draw_rect(Rect2(20, 42.0 * g, size.x - 40, 1), inkt)
			_stempel(Vector2(size.x - 52, size.y - 60 if _blad() == _paginas - 1 else -200.0), g)
		"krat":
			for i in 3: draw_rect(Rect2(0, size.y * (0.3 + 0.3 * i), size.x, 2.0), Color("b08a5a", 0.5))
			draw_string(Papier.KRANT_VET, Vector2(size.x - 128 * g, size.y - 20), "VERSE VIS", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(20 * g), Color("a5322b", 0.35))
		"boek":
			for i in range(0, int((size.y - _kop_op - 8.0) / _regelhoog - 0.22) + 1): draw_rect(Rect2(8, _kop_op + _regelhoog * (i + 0.22), size.x - 16, 1), Color("7a9bb0", 0.45))
			draw_rect(Rect2(24, 8, 1.5, size.y - 16), Color("c4362f", 0.5))
			if bovenaan: _midden(str(stuk.get("kop", "")), 28.0 * g, 19.0 * g, inkt)
		"menu":
			draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), Color("c79a55"), false, 3.0)
			if bovenaan: _midden(str(stuk.get("kop", "")), 36.0 * g, 24.0 * g, Color("f2c14e"))
		"behang":                                            # een stuk behang: bloemetjes
			for i in range(0, int(size.x / 42.0) + 1): for j in range(0, int(size.y / 46.0) + 1):
				var m := Vector2(i * 42.0 + (21.0 if j % 2 == 1 else 0.0), j * 46.0 + 14.0)
				if m.x < 9.0 or m.x > size.x - 9.0 or m.y > size.y - 9.0: continue      # niet buiten het papier: onder de brief van Wulp stond een rij bloemetjes los in het donker
				for k in 4: draw_rect(Rect2(m + Vector2([3, -3, 0, 0][k], [0, 0, 3, -3][k]) - Vector2(1.5, 1.5), Vector2(3, 3)), Color("b7899a", 0.30))
				draw_rect(Rect2(m - Vector2(1, 1), Vector2(2, 2)), Color("d9b95c", 0.5))
		"schrift":
			for i in range(0, int((size.y - _kop_op - 8.0) / _regelhoog - 0.22) + 1): draw_rect(Rect2(6, _kop_op + _regelhoog * (i + 0.22), size.x - 12, 1), Color("9db7d8", 0.5))
			draw_rect(Rect2(15, 6, 1.5, size.y - 12), Color("c4362f", 0.35))
		"plank":
			for i in 6: draw_rect(Rect2(4, size.y * (0.1 + 0.16 * i), size.x - 8, 1.5), Color("8a5f38", 0.4))
			for m: Vector2 in [Vector2(14, 14), Vector2(size.x - 14, 14), Vector2(14, size.y - 14), Vector2(size.x - 14, size.y - 14)]: draw_circle(m, 3.5, Color("5a3a22"))
			if bovenaan: _midden(str(stuk.get("kop", "")), 34.0 * g, 21.0 * g, inkt)
		"blok":
			for i in int(size.x / 22.0): draw_circle(Vector2(14 + i * 22, 9), 4.0, Color("4a3330"))
			if bovenaan: _midden(str(stuk.get("kop", "")), 35.0 * g, 18.0 * g, inkt)
		"nat":
			for q: Vector3 in [Vector3(0.2, 0.72, 40), Vector3(0.82, 0.3, 30), Vector3(0.6, 0.9, 54)]: draw_circle(Vector2(size.x * q.x, size.y * q.y), q.z, Color("9fb4bf", 0.35))
			if bovenaan: _midden(str(stuk.get("kop", "")), 32.0 * g, 17.0 * g, inkt)
		"bon":
			for i in int(size.x / 12.0): draw_rect(Rect2(6 + i * 12, 12, 7, 1.5), Color(inkt, 0.4))
		"krant":
			if bovenaan:
				_midden(str(stuk.get("kop", "")), 32.0 * g, 21.0 * g, inkt)
				draw_rect(Rect2(20, 42.0 * g, size.x - 40, 2), inkt)
		"advertentie": draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), inkt, false, 2.0)
		"huib":                                              # ruitjes: hij telt alles, ook de regels
			var z := 11.0 * g
			for i in int(size.x / z) + 1: draw_rect(Rect2(i * z, 3, 1, size.y - 6), Color("a9b9c9", 0.32))
			for i in int(size.y / z) + 1: draw_rect(Rect2(3, i * z, size.x - 6, 1), Color("a9b9c9", 0.32))
			if stuk.has("dagboek"): draw_string(Papier.TYP, Vector2(size.x - 40.0 * g, size.y - 14.0), "41", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(15.0 * g), Color(inkt, 0.6))
		"siem":
			for i in range(0, int((size.y - _kop_op - 8.0) / _regelhoog - 0.22) + 1): draw_rect(Rect2(10, _kop_op + _regelhoog * (i + 0.22), size.x - 20, 1), Color("9fb6c4", 0.4))
			if stuk.has("dagboek"):                          # het lint dat de bladzijde aanwijst
				draw_rect(Rect2(size.x - 30.0 * g, 0, 9.0 * g, 46.0 * g), Color("2f5f9a"))
				draw_rect(Rect2(size.x - 30.0 * g, 0, 2.0 * g, 46.0 * g), Color("6f9bcc"))
				draw_colored_polygon(PackedVector2Array([Vector2(size.x - 30.0 * g, 46.0 * g), Vector2(size.x - 21.0 * g, 46.0 * g), Vector2(size.x - 21.0 * g, 53.0 * g), Vector2(size.x - 25.5 * g, 48.0 * g), Vector2(size.x - 30.0 * g, 53.0 * g)]), Color("2f5f9a"))
		"siemnat":                                           # het briefje zat in een natte jas: vier keer gevouwen, en de inkt liep uit
			for q: Vector3 in [Vector3(0.16, 0.66, 46), Vector3(0.86, 0.2, 38), Vector3(0.62, 0.9, 60), Vector3(0.4, 0.1, 26)]: draw_circle(Vector2(size.x * q.x, size.y * q.y), q.z, Color("a5b3b8", 0.35))
			for i in 2:
				draw_rect(Rect2(size.x * (0.34 + 0.33 * i), 4, 1.5, size.y - 8), Color("93a2a8", 0.6))
				draw_rect(Rect2(4, size.y * (0.34 + 0.33 * i), size.x - 8, 1.5), Color("93a2a8", 0.6))
		"moeder":
			for i in range(0, int((size.y - _kop_op - 8.0) / _regelhoog - 0.22) + 1): draw_rect(Rect2(8, _kop_op + _regelhoog * (i + 0.22), size.x - 16, 1), Color("c09a78", 0.4))
			draw_rect(Rect2(24, 8, 1.5, size.y - 16), Color("b5614a", 0.5))
			if bovenaan and stuk.has("kop"): _midden(str(stuk["kop"]), 28.0 * g, 19.0 * g, inkt)
		"kaartje":
			for i in int(size.x / 12.0): draw_circle(Vector2(8 + i * 12, 3), 3.0, Color("4a3330"))
			draw_rect(Rect2(8, 9, size.x - 16, size.y - 18), Color("b23a34"), false, 2.0)
			if bovenaan: _midden(str(stuk.get("kop", "")), 32.0 * g, 15.0 * g, Color("b23a34"))
			_vlek(Vector2(size.x - 70.0, size.y - 46.0))
		"stempel":
			draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), Color("b23a34", 0.5), false, 2.0)
		"knipsel":
			for q: Vector3 in [Vector3(0.1, 0.12, 50), Vector3(0.94, 0.7, 64)]: draw_circle(Vector2(size.x * q.x, size.y * q.y), q.z, Color("c9ae6d", 0.28))
			if bovenaan:
				_midden(str(stuk.get("kop", "")), 31.0 * g, 23.0 * g, inkt)
				draw_rect(Rect2(18, 40.0 * g, size.x - 36, 2), inkt)
				draw_rect(Rect2(18, 43.5 * g, size.x - 36, 1), inkt)
		"verklaring":
			for i in int(size.x / 22.0): draw_circle(Vector2(14 + i * 22, 9), 4.0, Color("4a3330"))
			if bovenaan: _midden(str(stuk.get("kop", "")), 37.0 * g, 19.0 * g, inkt)
		"vals":
			if bovenaan:
				_midden(str(stuk.get("kop", "")), 33.0 * g, 25.0 * g, inkt)
				draw_rect(Rect2(18, 42.0 * g, size.x - 36, 2), inkt)
				draw_rect(Rect2(18, 45.5 * g, size.x - 36, 1), inkt)
		"groen":                                             # groene inkt, en ergens een poot
			if bovenaan and stuk.has("kop"): _midden(str(stuk["kop"]), 30.0 * g, 21.0 * g, inkt)
			var poot := Platen.plaat("bron_papier", "inktpoot")
			if poot != null and size.y > 200.0: draw_texture_rect_region(poot.tex.atlas, Rect2(size.x - 52.0, size.y - 50.0, 39.0, 37.0), poot.tex.region, Color(1, 1, 1, 0.45))
		"meeuw":                                             # een natte kaart, met een veeg
			for q: Vector3 in [Vector3(0.8, 0.2, 34), Vector3(0.2, 0.85, 44)]: draw_circle(Vector2(size.x * q.x, size.y * q.y), q.z, Color("b9ad95", 0.4))
		"gevraagd": draw_rect(Rect2(8, 8, size.x - 16, size.y - 16), inkt, false, 2.0)

func _midden(t: String, y: float, maat: float, kleur: Color) -> void:
	while maat > 10.0 and Papier.breed(soort, t, maat) > size.x - 44.0: maat -= 0.5
	var b := Papier.breed(soort, t, maat)
	Papier.schrijf(self, soort, t, Vector2((size.x - b) * 0.5, y), maat, kleur)

## Het briefhoofd van het hotel: een gouden luifel.
func _luifel(m: Vector2, g: float) -> void:
	var p := PixelVak.PX * g
	for i in 9:
		var x := m.x + (i - 4.5) * 8.0 * p
		draw_rect(Rect2(x, m.y, 8.0 * p, 8.0 * p), Color("b98a3c") if i % 2 == 0 else Color("f3e2b2"))
		draw_rect(Rect2(x + p, m.y + 8.0 * p, 6.0 * p, 2.0 * p), Color("b98a3c") if i % 2 == 0 else Color("f3e2b2"))
	draw_rect(Rect2(m.x - 37.0 * p, m.y - p, 74.0 * p, p), Color("7c5a22"))
	var t := str(stuk.get("kop", ""))
	var fs_ := roundi(19.0 * g)
	while fs_ > 10 and Papier.KOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_).x > size.x - 44.0: fs_ -= 1
	draw_string(Papier.KOP, Vector2(m.x - Papier.KOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_).x * 0.5, m.y + 36.0 * g), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_, Color("7c5a22"))

## Het verbleekte stempel op het tramkaartje: een paar vlekken, tot je het tegen het licht houdt.
func _vlek(m: Vector2) -> void:
	for q: Vector3 in [Vector3(-26, 2, 7), Vector3(-12, -3, 9), Vector3(4, 3, 8), Vector3(20, -2, 9), Vector3(33, 4, 6)]: draw_circle(m + Vector2(q.x, q.y), q.z, Color("b23a34", 0.13))

func _stempel(m: Vector2, g: float) -> void:
	var k := Color("3a5f9a", 0.55)
	draw_arc(m, 27.0 * g, 0.0, TAU, 40, k, 2.5)
	draw_arc(m, 21.0 * g, 0.0, TAU, 36, k, 1.2)
	draw_line(m + Vector2(-4, 14) * g, m + Vector2(-4, -3) * g, k, 2.0)          # een reiger op een been
	draw_line(m + Vector2(-9, -3) * g, m + Vector2(5, -3) * g, k, 7.0 * g)
	draw_line(m + Vector2(4, -4) * g, m + Vector2(7, -13) * g, k, 2.5)
	draw_line(m + Vector2(7, -13) * g, m + Vector2(14, -11) * g, k, 2.0)
