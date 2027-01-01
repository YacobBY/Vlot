# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strook
extends Control
## Een strookje papier met woorden, uit een stuk geknipt. Je houdt het in je hand, plakt het op de voorpagina, en kunt het weer losmaken. Het veert naar `doel` toe, een beetje scheef.
##   var s := Strook.knip("foto", [{"t": "beest", "nr": 41}])     s.vorm(30, 300)     s.ga(midden)     s.teksten() -> ["beest"]
##   Strook.teken_("?")          een leesteken uit het bakje       s.aangehaald = true    „beest”
##   Strook.plaatje("bult")      de foto
var stuk := ""                          ## uit welk stuk
var soort := "krant"                    ## wat voor papier (Papier.SOORT)
var woorden: Array = []                 ## [{"t": tekst, "nr": het hoeveelste woord van het stuk}]
var zin := false                        ## een hele zin: die begint vooraan, en de punt zit eraan
var teken := ""                         ## "?" of "!"
var foto := ""
var oud := {}                           ## een kop die je eerder drukte, uit de oude krant gescheurd: daarmee zet je hem recht
var doorgestreept := false:
	set(w):
		doorgestreept = w
		queue_redraw()
var aangehaald := false:
	set(w):
		aangehaald = w
		vorm(_fs, _max)
var ligt := "hand"                      ## hand, kop, tekst, naam, kader of lucht
var hoog := 0.0                         ## zo ver ligt het boven de tafel
var hoog_doel := 0.0
var doel := Vector2.ZERO                ## het midden
var draai := 0.0
var groot := 1.0                        ## 1 = gewoon; in je hand wat groter
var scheef := 0.0                       ## zo scheef ligt dit strookje uit zichzelf
var zaad := 1
var licht := false                      ## hier komt iets op
var _fs := 20.0
var _max := INF
var _regels: Array = []                 ## [[x, tekst], ...] per regel
var _rand := PackedVector2Array()
var _v := Vector2.ZERO
var _w := 0.0
var _gs := 0.0

static var _teller := 0
static func _nieuw() -> Strook:
	var s := Strook.new()
	_teller += 1
	s.zaad = _teller * 7919 + 13
	s.name = "strook%d" % _teller
	s.scheef = [-0.032, 0.021, -0.014, 0.036, 0.008, -0.024][_teller % 6]
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR          # letters die scheef staan moeten zacht blijven
	return s
static func knip(stuk_: String, soort_: String, woorden_: Array, zin_ := false) -> Strook:
	var s := _nieuw()
	s.stuk = stuk_
	s.soort = soort_
	s.woorden = woorden_
	s.zin = zin_
	return s
static func teken_(t: String) -> Strook:
	var s := _nieuw()
	s.soort = "teken"
	s.teken = t
	s.woorden = [{"t": t, "nr": -1}]
	return s
static func plaatje(foto_: String) -> Strook:
	var s := _nieuw()
	s.foto = foto_
	return s

## De kop van een oude krant.
static func oude_kop(krant: Dictionary) -> Strook:
	var s := _nieuw()
	s.soort = "oud"
	s.oud = krant
	s.woorden = Array(str(krant["kop"]).split(" ", false)).map(func(w: String) -> Dictionary: return {"t": w, "nr": -1})
	return s

func teksten() -> Array: return woorden.map(func(w: Dictionary) -> String: return w["t"])
func tekst() -> String: return " ".join(PackedStringArray(teksten()))

## Zo ziet het eruit met letters van `fs`, hoogstens zo breed: langer, dan gaat het verder op een volgende regel.
func vorm(fs: float, hoogstens := INF) -> Vector2:
	_fs = fs
	_max = hoogstens
	var midden := position + size * 0.5
	if foto != "":
		size = Vector2(fs * 3.2, fs * 3.2 * 0.7 + fs * 0.5)
	else:
		_regels = []
		var x := 0.0
		var breedst := 0.0
		var regel: Array = []
		var sp := Papier.spatie(soort, fs)
		for w: Dictionary in woorden:
			var b := Papier.breed(soort, w["t"], fs)
			if not regel.is_empty() and x + b > hoogstens - 2.0 * _marge():
				_regels.append(regel)
				regel = []
				x = 0.0
			regel.append([x, w["t"]])
			x += b + sp
			breedst = maxf(breedst, x - sp)
		_regels.append(regel)
		size = Vector2(maxf(breedst + 2.0 * _marge(), 14.0), _regels.size() * hoogte_regel() + fs * 0.24)
	pivot_offset = size * 0.5
	position = midden - size * 0.5
	_rand = Papier.rand(size, zaad, 1, 22.0)
	queue_redraw()
	return size
func _marge() -> float: return _fs * (0.24 if teken != "" else 0.34) + (_fs * 0.42 if aangehaald else 0.0)
func hoogte_regel() -> float: return _fs * 1.22

func ga(midden: Vector2, draai_ := INF, meteen := false) -> void:
	doel = midden
	draai = scheef if draai_ == INF else draai_
	if meteen or Hoofd.rust:
		position = doel - size * 0.5
		rotation = draai
		scale = Vector2(groot, groot)
		_v = Vector2.ZERO
	set_process(true)

func midden() -> Vector2: return position + size * 0.5
## Ligt deze plek op het strookje? Klein papier is ruim te pakken.
func raakt(p: Vector2, ruim := 6.0) -> bool:
	var q := (p - midden()).rotated(-rotation) / maxf(0.2, scale.x)
	var h := size * 0.5 + Vector2(ruim, ruim)
	h = Vector2(maxf(h.x, 22.0), maxf(h.y, 20.0))
	return absf(q.x) <= h.x and absf(q.y) <= h.y

## Een veer: het schiet een beetje door, en komt dan tot rust.
func _process(delta: float) -> void:
	var dt := minf(delta, 0.033)
	var hier := midden()
	var stijf := 420.0 if ligt == "lucht" else 190.0
	var rem := 34.0 if ligt == "lucht" else 20.0
	_v += ((doel - hier) * stijf - _v * rem) * dt
	position += _v * dt
	var hoek := draai + (clampf(_v.x * 0.00035, -0.22, 0.22) if ligt == "lucht" else 0.0)
	_w += ((hoek - rotation) * 260.0 - _w * 18.0) * dt
	rotation += _w * dt
	_gs += ((groot - scale.x) * 320.0 - _gs * 24.0) * dt
	scale += Vector2(_gs, _gs) * dt
	if not is_equal_approx(hoog, hoog_doel):
		hoog = move_toward(hoog, hoog_doel, delta * 90.0)
		queue_redraw()
	if ligt != "lucht" and _v.length() < 2.0 and hier.distance_to(doel) < 0.3 and absf(_w) < 0.01 and absf(rotation - draai) < 0.002 and absf(groot - scale.x) < 0.002 and hoog == hoog_doel:
		position = doel - size * 0.5
		rotation = draai
		scale = Vector2(groot, groot)
		set_process(false)

func duw(v: Vector2, w := 0.0) -> void:
	_v += v
	_w += w
	set_process(true)

func _draw() -> void:
	if _rand.size() < 3: return
	var s := Papier.van(soort)
	if foto != "":
		Papier.leg(self, _rand, Color("f7f2e4"), hoog)
		var b := size.x * 0.05
		var t := foto_van(foto)
		draw_texture_rect(t, Rect2(b, b, size.x - 2.0 * b, (size.x - 2.0 * b) * 0.7), false)
		return
	Papier.leg(self, _rand, (s["papier"] as Color).lightened(0.25) if licht else s["papier"], hoog)
	draw_rect(Rect2(3, 1.5, size.x - 6.0, 1.3), (s["papier"] as Color).lightened(0.4))
	var r := RandomNumberGenerator.new()                     # rafels: losse vezels waar de schaar langs ging
	r.seed = zaad + 5
	for i in 5:
		var y := r.randf_range(3.0, size.y - 3.0)
		var links := r.randf() < 0.5
		draw_rect(Rect2(-1.6 if links else size.x - 0.6, y, r.randf_range(1.4, 3.2), 1.0), (s["papier"] as Color).lightened(0.15))
	var y := _fs * 0.12
	for regel: Array in _regels:
		for w: Array in regel: Papier.schrijf(self, soort, w[1], Vector2(_marge() + w[0], y + _fs * 0.94), _fs)
		if doorgestreept: draw_line(Vector2(_marge() - 3.0, y + _fs * 0.62), Vector2(size.x - _marge() + 3.0, y + _fs * 0.52), Color("c4362f"), maxf(2.0, _fs * 0.13))
		y += hoogte_regel()
	if aangehaald:
		_aanhaal("„", Rect2(0, size.y - _fs * 0.86, _fs * 0.66, _fs * 0.78), -0.02)
		_aanhaal("”", Rect2(size.x - _fs * 0.66, _fs * 0.04, _fs * 0.66, _fs * 0.78), 0.62)

## De aanhalingstekens zijn eigen stukjes papier, erop geplakt.
func _aanhaal(t: String, r: Rect2, op: float) -> void:
	draw_rect(Rect2(r.position + Vector2(1.5, 2), r.size), Color(0.07, 0.04, 0.1, 0.3))
	draw_rect(r, Papier.van("teken")["papier"])
	var fs := roundi(_fs * 1.25)
	draw_string(Papier.KOP, Vector2(r.position.x + r.size.x * 0.5 - Papier.KOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, r.end.y + _fs * op - _fs * 0.02), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("b3322b"))

## De foto's blijven bewaard: wat je in _draw tekent moet blijven bestaan, anders wordt het wit.
static var _fotos := {}
static func foto_van(id: String) -> Texture2D:
	if not _fotos.has(id): _fotos[id] = load("res://beeld/krant/foto_%s.png" % id)
	return _fotos[id]
