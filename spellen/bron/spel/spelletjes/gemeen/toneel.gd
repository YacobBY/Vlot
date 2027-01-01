# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een tafereel uit losse delen: dieren en spullen op een decor. Geef een andere lijst, en wat er al stond loopt of valt naar zijn nieuwe plek.
##   t.decor = {"plaat": "zeekant"}                       met "x" en "y": dat stuk van een groter decor
##   t.zet([{"id": "b", "dier": "olifant", "h": "schrik", "x": 110, "y": 120, "draai": 14}, {"ding": "kast", "x": 60, "y": 90}])
## Maten zijn kunstpixels van het tafereel; (x, y) is waar de voeten staan. Een deel mag hebben:
##   id, z (diepte; gewoon y), k (kant 0-3), h (houding; "praat", "loop" ... bewegen vanzelf), draai (graden) en as (draaipunt boven de voet), s of sx/sy (grootte), kleur, diep (zoveel staat er onder water),
##   hop, wieg, tril (hoe hard), ga ([dx, dy, tellen, "heen" of "weer"]), zegt / denkt / roept (tekst in een wolk), uit ("zzz" "noten" "vraag" "schrik" "zweet" "sterren"), plat (geen schaduw), schim (een donkere vorm)
const Vel := preload("res://spelletjes/gemeen/vel.gd")
const INKTKLEUR := Color("2b2833")
const DRUK := preload("res://spelletjes/gemeen/druk.gdshader")
const WISSEL := 0.42

signal plonst()

var maat := Vector2(252, 168)
var decor := {}
var weer := ""                     ## "regen", "nacht", "storm"
var inkt := 0.0:                   ## 0 = een gewone foto, 1 = gedrukt op krantenpapier
	set(w):
		inkt = w
		if material != null: (material as ShaderMaterial).set_shader_parameter("inkt", w)
var tijd := 0.0
var stil := false                  ## alles blijft staan zoals het nu staat: zo wordt het een foto in de krant
var vast := false                  ## niets beweegt uit zichzelf: een foto
var kijk := Rect2()                ## welk stuk je ziet; leeg = alles
var _delen := {}                   ## id -> {"d": deel, "van": stand, "nu": stand, "t": s, "weg": bool}
var _spat: Array = []
var _volgorde: Array = []

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var m := ShaderMaterial.new()
	m.shader = DRUK
	material = m

func schaal() -> float: return size.x / (kijk.size.x if kijk.size.x > 0.0 else maat.x)

## Van een plek in het tafereel naar een plek op dit vak.
func waar(p: Vector2) -> Vector2: return (p - kijk.position) * schaal()

static func _stand(d: Dictionary) -> Dictionary:
	var s: float = d.get("s", 1.0)
	return {"x": float(d["x"]), "y": float(d["y"]), "draai": float(d.get("draai", 0.0)), "sx": float(d.get("sx", s)), "sy": float(d.get("sy", s)), "a": float(d.get("a", 1.0)), "diep": float(d.get("diep", 0.0))}

func zet(delen: Array, vlug := false) -> void:
	var nieuw := {}
	var tel := {}
	for d: Dictionary in delen:
		var naam := str(d.get("id", d.get("dier", d.get("ding", "deel"))))
		tel[naam] = int(tel.get(naam, 0)) + 1
		if tel[naam] > 1: naam += "#%d" % tel[naam]
		nieuw[naam] = d
	for id: String in _delen.keys():
		if nieuw.has(id): continue
		if vlug: _delen.erase(id)
		elif not _delen[id]["weg"]:
			var q: Dictionary = _delen[id]
			q["weg"] = true
			q["van"] = q["nu"].duplicate()
			q["doel"] = q["nu"].duplicate()
			q["doel"]["a"] = 0.0
			q["t"] = 0.0
	for id: String in nieuw:
		var d: Dictionary = nieuw[id]
		var doel := _stand(d)
		if _delen.has(id) and not vlug:
			var q: Dictionary = _delen[id]
			q["nat"] = doel["diep"] > 0.0 and q["nu"]["diep"] <= 0.0
			q.merge({"d": d, "van": q["nu"].duplicate(), "doel": doel, "t": 0.0, "weg": false}, true)
		else:
			var van := doel.duplicate()
			if not vlug:
				van["a"] = 0.0
				van["y"] += -10.0 if doel["diep"] <= 0.0 else 6.0
			_delen[id] = {"d": d, "van": van, "nu": van.duplicate() if not vlug else doel.duplicate(), "doel": doel, "t": 0.0 if not vlug else 9.0, "weg": false, "nat": doel["diep"] > 0.0 and not vlug}
	queue_redraw()

func _process(dt: float) -> void:
	if not vast and not stil: tijd += dt
	for id: String in _delen.keys():
		var q: Dictionary = _delen[id]
		if q["t"] > WISSEL:
			if q["weg"]: _delen.erase(id)
			continue
		q["t"] += dt
		var u := clampf(q["t"] / WISSEL, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - u, 3.0)
		var af := Vector2(q["doel"]["x"] - q["van"]["x"], q["doel"]["y"] - q["van"]["y"]).length()
		for k: String in q["nu"]: q["nu"][k] = lerpf(q["van"][k], q["doel"][k], e)
		q["nu"]["diep"] = q["doel"]["diep"] if u > 0.7 else q["van"]["diep"]
		if af > 14.0 and not q["weg"]: q["nu"]["y"] -= sin(u * PI) * minf(30.0, af * 0.35)
		if u > 0.7 and q.get("nat", false):
			q["nat"] = false
			spat(Vector2(q["doel"]["x"], q["doel"]["y"] - q["doel"]["diep"]), 26 if q["d"].get("dier", "") in ["olifant", "beer"] else 14)
			plonst.emit()
	for s: Dictionary in _spat:
		s["t"] += dt
		s["p"] += s["v"] * dt
		s["v"].y += 190.0 * dt
	_spat = _spat.filter(func(s: Dictionary) -> bool: return s["t"] < s["duur"])
	if is_visible_in_tree(): queue_redraw()

func spat(p: Vector2, n := 14, kleuren := [Color("f4fbf6"), Color("bfe0e2"), Color("86bcc6")]) -> void:
	for i in n: _spat.append({"p": p + Vector2(randf_range(-12, 12), 0), "v": Vector2(randf_range(-55, 55), randf_range(-120, -40)), "t": 0.0, "duur": randf_range(0.5, 0.9), "k": kleuren[i % kleuren.size()], "g": 1 + i % 3})

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	var f := schaal()
	draw_set_transform(-kijk.position * f, 0.0, Vector2(f, f))
	var t := Vel.beeld(decor.get("plaat", ""))
	if t != null: draw_texture_rect_region(t, Rect2(Vector2.ZERO, maat), Rect2(Vector2(decor.get("x", 0), decor.get("y", 0)), maat))
	elif decor.has("kleur"): draw_rect(Rect2(Vector2.ZERO, maat), decor["kleur"])
	_volgorde = _delen.keys()
	_volgorde.sort_custom(func(a: String, b: String) -> bool:
		var da: Dictionary = _delen[a]["d"]
		var db: Dictionary = _delen[b]["d"]
		var za := float(da.get("z", da["y"]))
		var zb := float(db.get("z", db["y"]))
		return za < zb if za != zb else a < b)
	for id: String in _volgorde: _deel(_delen[id], f)
	for s: Dictionary in _spat: draw_rect(Rect2((s["p"] as Vector2).round(), Vector2(s["g"], s["g"])), s["k"])
	_weer()
	for id: String in _volgorde: _erbij(_delen[id], f)
	draw_set_transform(Vector2.ZERO)

## Waar een deel nu staat, met alles wat vanzelf beweegt erbij.
func plek(q: Dictionary) -> Vector2:
	var d: Dictionary = q["d"]
	var p := Vector2(q["nu"]["x"], q["nu"]["y"] + q["nu"]["diep"])            # in het water is (x, y) de waterlijn
	if vast: return p
	var eigen := float(hash(str(d.get("id", d.get("dier", d.get("ding", ""))))) % 100) * 0.063
	if d.has("hop"): p.y -= absf(sin((tijd + eigen) * 7.0)) * float(d["hop"])
	if d.has("wieg"): p.y += sin((tijd + eigen) * 2.1) * float(d["wieg"])
	if d.has("tril"): p.x += sin(tijd * 41.0) * float(d["tril"])
	if d.has("ga"):
		var g: Array = d["ga"]
		var u := fmod(tijd / float(g[2]) + eigen * 0.3, 1.0)
		if g[3] == "weer": u = 1.0 - absf(1.0 - 2.0 * u)
		p += Vector2(g[0], g[1]) * u
	return p

func _houding(d: Dictionary) -> String:
	var h: String = d.get("h", "rust")
	var wie: String = d["dier"]
	var eigen := float(hash(str(d.get("id", wie))) % 100) * 0.07
	if h == "rust":
		return "knipper" if not vast and fmod(tijd + eigen, 3.4) < 0.13 and Vel.kan(wie, "knipper") else "rust"
	if Vel.kan(wie, h + "A") and h != "schrik":
		var ms: float = d.get("ms", {"loop": 0.13, "vlieg": 0.14, "slaapt": 0.9, "praat": 0.17, "juich": 0.22, "krijst": 0.2}.get(h, 0.26))
		var rij: Array = {"loop": ["A", "M", "B", "M"], "praat": ["A", "", "B", ""], "draagt": ["A", "M", "B", "M"]}.get(h, ["A", "B"])
		var n: int = 0 if vast else int((tijd + eigen) / ms) % rij.size()
		if rij[n] == "": return "rust"
		return h + rij[n] if Vel.kan(wie, h + rij[n]) else "rust" if h == "loop" else h + "A"
	return h

static func plaat_van(d: Dictionary, houding: String) -> Array:
	if d.has("dier"): return Vel.dier(d["dier"], houding, int(d.get("k", 0)))
	return Vel.ding(d.get("ding", ""))

## Hoe groot een deel is in het tafereel, zonder te draaien (voor de uitsnede: wat staat er in beeld?).
static func vak(d: Dictionary) -> Rect2:
	var p := plaat_van(d, d.get("h", "rust") if not Vel.kan(d.get("dier", ""), str(d.get("h", "")) + "A") else d["h"] + "A")
	if p.is_empty(): return Rect2(d["x"], d["y"], 0, 0)
	var s := Vector2(d.get("sx", d.get("s", 1.0)), d.get("sy", d.get("s", 1.0)))
	var r := Rect2(Vector2(d["x"], d["y"]) + (p[2] as Vector2) * s, (p[1] as Rect2).size * s)
	r.size.y -= float(d.get("diep", 0.0))
	return r

func _deel(q: Dictionary, f: float) -> void:
	var d: Dictionary = q["d"]
	var nu: Dictionary = q["nu"]
	if d.has("teken"):
		(d["teken"] as Callable).call(self, q)
		return
	var p := plaat_van(d, _houding(d) if d.has("dier") else "")
	if p.is_empty(): return
	var bron: Rect2 = p[1]
	var schuif: Vector2 = p[2]
	var voet := plek(q)
	var diep: float = nu["diep"]
	var recht := absf(nu["draai"]) < 0.5
	if recht: voet = voet.round()
	var kleur: Color = d.get("kleur", Color.WHITE)
	if d.get("schim", false): kleur = d.get("kleur", Color(0.17, 0.18, 0.25))
	kleur.a *= nu["a"]
	if diep <= 0.0 and not d.get("plat", false) and recht: _schaduw(Vector2(nu["x"], nu["y"]), bron.size.x * nu["sx"] * (0.34 if d.has("dier") else 0.42), nu["a"])
	var as_: Vector2 = Vector2(0, d.get("as", 0.0))
	draw_set_transform((voet + as_ - kijk.position) * f, deg_to_rad(nu["draai"]), Vector2(f * nu["sx"], f * nu["sy"]))
	var doel := Rect2(schuif - as_ / Vector2(nu["sx"], nu["sy"]), bron.size)
	if diep > 0.0:
		var weg := minf(bron.size.y - 2.0, diep / nu["sy"] + schuif.y + bron.size.y)
		bron.size.y -= weg
		doel.size.y -= weg
	if d.get("helft", "") == "onder":                          # alleen de onderste helft: de voorkant van een zwemband om iemand heen
		bron = Rect2(bron.position + Vector2(0, bron.size.y * 0.5), bron.size * Vector2(1, 0.5))
		doel = Rect2(doel.position + Vector2(0, doel.size.y * 0.5), doel.size * Vector2(1, 0.5))
	draw_texture_rect_region(p[0], doel, bron, kleur)
	draw_set_transform(-kijk.position * f, 0.0, Vector2(f, f))
	if diep > 0.0: _kring(Vector2(voet.x, voet.y - diep), bron.size.x * nu["sx"] * 0.5, nu["a"])

func _schaduw(p: Vector2, half: float, a: float) -> void:
	p = p.round()
	for i in range(-3, 4): 
		var w := roundf(half * sqrt(1.0 - i * i / 14.0))
		draw_rect(Rect2(p.x - w, p.y + i - 1, w * 2.0, 1), Color(0.16, 0.13, 0.25, 0.16 * a))

## Kringen om iets dat in het water ligt.
func _kring(p: Vector2, half: float, a: float) -> void:
	p = p.round()
	var g := 0.0 if vast else sin(tijd * 3.0)
	for i in 3:
		var w := roundf(half * (0.92 + i * 0.16) + g * (1.0 + i))
		var k := Color(0.95, 0.99, 0.97, (0.75 - i * 0.22) * a)
		draw_rect(Rect2(p.x - w, p.y + i * 2 - 1, w * 0.7, 1), k)
		draw_rect(Rect2(p.x + w * 0.3, p.y + i * 2 - 1, w * 0.7, 1), k)
		if i == 0: draw_rect(Rect2(p.x - w * 0.8, p.y - 1, w * 1.6, 2), Color(0.42, 0.62, 0.68, 0.8 * a))

func _weer() -> void:
	if weer == "nacht":
		draw_rect(Rect2(Vector2.ZERO, maat), Color(0.07, 0.08, 0.26, 0.55))
	elif weer in ["regen", "storm"]:
		draw_rect(Rect2(Vector2.ZERO, maat), Color(0.2, 0.25, 0.4, 0.28))
		var schuin := 0.25 if weer == "regen" else 1.1
		for i in 70:
			var x := fposmod(i * 61.7 - tijd * 260.0 * schuin, maat.x + 20.0) - 10.0
			var y := fposmod(i * 37.3 + tijd * (230.0 + i % 5 * 20.0), maat.y + 12.0) - 6.0
			for n in 4: draw_rect(Rect2(roundf(x - n * schuin * 1.6), roundf(y + n * 2.0), 1, 2), Color(0.86, 0.93, 1.0, 0.55))

# ------------------------------------------------------------------ wolkjes en tekens

func _erbij(q: Dictionary, f: float) -> void:
	var d: Dictionary = q["d"]
	if q["weg"] or q["nu"]["a"] < 0.5 or d.has("teken"): return
	var tekst := ""
	var soort := ""
	for s: String in ["zegt", "denkt", "roept"]: if d.has(s):
		tekst = d[s]
		soort = s
	if tekst == "" and not d.has("uit"): return
	var p := plaat_van(d, d.get("h", "rust"))
	if p.is_empty(): return
	var kop := plek(q) + Vector2(0, (p[2] as Vector2).y * q["nu"]["sy"])
	if d.has("wolkje"): kop = plek(q) + Vector2(d["wolkje"][0], d["wolkje"][1])
	if d.has("uit"): _tekens(d["uit"], kop)
	if tekst != "": wolk(kop, tekst, soort, f)

func _tekens(soort: String, kop: Vector2) -> void:
	var l: Font = Stijl.KNOP
	match soort:
		"zzz":
			for i in 3:
				var u := fmod(tijd * 0.45 + i / 3.0, 1.0) if not vast else 0.3 + i * 0.25
				draw_string(l, kop + Vector2(6 + u * 14 + sin(u * 9.0) * 3.0, -u * 22.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(7 + u * 7), Color(INKTKLEUR, 1.0 - u * 0.7))
		"vraag", "schrik":
			var h := 0.0 if vast else absf(sin(tijd * 4.0)) * 3.0
			var s := "?" if soort == "vraag" else "!"
			for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: draw_string(l, kop + Vector2(-4, -3 - h) + o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
			draw_string(l, kop + Vector2(-4, -3 - h), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b8323e") if soort == "schrik" else INKTKLEUR)
		"zweet":
			for i in 4:
				var u := fmod(tijd * 1.3 + i * 0.25, 1.0) if not vast else 0.4
				var zij := -1.0 if i % 2 else 1.0
				draw_rect(Rect2((kop + Vector2(zij * (9 + u * 9), 8 - sin(u * PI) * 8.0 + u * 5)).round(), Vector2(2, 3)), Color("8fd0e6"))
		"noten", "sterren", "kruimels", "haren":
			var vel: Array = {"noten": ["deeltje/noot#0", "deeltje/noot#1"], "sterren": ["deeltje/ster#0", "deeltje/ster#1"], "kruimels": ["deeltje/kruimel#0", "deeltje/kruimel#1"], "haren": ["deeltje/stof#0", "deeltje/stof#1"]}[soort]
			for i in 5:
				var u := fmod(tijd * 0.5 + i / 5.0, 1.0) if not vast else i / 5.0
				var q := Vel.ding(vel[i % 2])
				if q.is_empty(): continue
				var w := kop + (Vector2(sin(u * 7.0 + i) * 12.0, -u * 24.0) if soort in ["noten", "haren"] else Vector2.from_angle(u * TAU) * Vector2(16, 5) + Vector2(0, -4) if soort == "sterren" else Vector2((i - 2) * 6, u * 26.0))
				draw_texture_rect_region(q[0], Rect2(w.round(), (q[1] as Rect2).size), q[1], Color(1, 1, 1, 1.0 - u * 0.6 if soort != "sterren" else 1.0))

const WOLK_MAAT := 13
## Een tekstwolk met zijn puntje op `kop`. De letters zijn zo groot als op de rest van het scherm.
func wolk(kop: Vector2, tekst: String, soort := "zegt", f := 1.0) -> void:
	var l: Font = Stijl.LEES_VET
	var px := clampi(int(WOLK_MAAT * maxf(1.0, size.x / 336.0)), 11, 20)
	var breed := minf(l.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, size.x * 0.46)
	var m := l.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_CENTER, breed + 1.0, px)
	m.x = maxf(m.x, 14.0)
	var vak_ := Rect2((kop - kijk.position) * f - Vector2(m.x * 0.5 + 8.0, m.y + 20.0), m + Vector2(16, 9))
	vak_.position.x = clampf(vak_.position.x, 4.0, maxf(4.0, size.x - vak_.size.x - 4.0))
	vak_.position.y = maxf(4.0, vak_.position.y)
	var punt := (kop - kijk.position) * f + Vector2(0, -2)
	draw_set_transform(Vector2.ZERO)
	var rand := INKTKLEUR
	var b := 2.0
	if soort == "denkt":
		for i in 3: draw_circle(punt.lerp(Vector2(clampf(punt.x, vak_.position.x + 10, vak_.end.x - 10), vak_.end.y), i / 3.0) , 2.0 + i, Color.WHITE)
	else:
		var x := clampf(punt.x, vak_.position.x + 12.0, vak_.end.x - 12.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 7, vak_.end.y - 2), Vector2(x + 7, vak_.end.y - 2), punt + Vector2(0, 2)]), rand)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, vak_.end.y - 3), Vector2(x + 4, vak_.end.y - 3), punt + Vector2(0, -3)]), Color.WHITE)
	for o: Array in [[vak_.grow_individual(b, 0, b, 0), rand], [vak_.grow_individual(0, b, 0, b), rand], [vak_.grow_individual(0, -1, 0, -1), Color.WHITE], [vak_.grow_individual(-1, 0, -1, 0), Color.WHITE]]: draw_rect(o[0], o[1])
	draw_multiline_string(l, vak_.position + Vector2(8, 4 + l.get_ascent(px)), tekst, HORIZONTAL_ALIGNMENT_CENTER, m.x + 1.0, px, -1, Color("b8323e") if soort == "roept" else INKTKLEUR)
	draw_set_transform(-kijk.position * f, 0.0, Vector2(f, f))
