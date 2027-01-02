# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bakje
extends Control
## Het bakje onder in beeld: wat het kind uitknipte, en de stroken die scheurden. Een knipsel sleep je eruit, om te kijken waar het op past.
##   b.erbij("gat", plaat)            b.sleept.connect(...)   b.losgelaten.connect(func(id, p): ...)   p in schermmaat
signal losgelaten(id: String, p: Vector2)
signal sleept(id: String, p: Vector2)
const VAK := 54.0
var vak := VAK                           ## zo breed is een vakje: liggen er veel, dan worden ze smaller
var spullen: Array = []                  ## {id, plaat: Platen.Plaat} of {id, strook: true}
var schaal := 4.0 / 3.0                  ## eenheden per kunstpixel van de plek: zo groot is het knipsel in je hand
var hand := {}                           ## {id, p}
var terug := {}                          ## {id, van, t}: het glijdt terug
var wiebel := 0.0
signal getikt(id: String)
var voordoen := Callable()               ## f() -> Vector2 (schermmaat): een hand sleept het knipsel daarheen, steeds opnieuw
var voordoen_wat := ""                   ## dit knipsel; leeg = het eerste in het bakje
var gekozen := ""                        ## aangetikt, en niet gesleept: de volgende tik op de plek legt het daar
var _doet := 0.0
const LUS := 4.2                         ## s: zo lang duurt een keer voordoen, met de rust erna
var _t := 0.0
var _vinger := Vinger.new()

func _init() -> void:
	name = "bakje"
	mouse_filter = Control.MOUSE_FILTER_STOP

var bovenaan := false                    ## in zaak 2 staan er vooraan zoveel bewoners dat het bakje bovenaan ligt, tussen de twee knoppen
func leg(vlak: Rect2, schaal_: float) -> void:
	schaal = schaal_
	vak = minf(VAK, floorf((vlak.size.x - (136.0 if bovenaan else 22.0)) / maxf(1, spullen.size())))
	size = Vector2(maxf(1, spullen.size()) * vak + 10.0, (48.0 if bovenaan else VAK) + 6.0)
	position = Vector2(vlak.end.x - size.x - 6.0, vlak.end.y - size.y - 5.0) if not bovenaan else Vector2((vlak.size.x - size.x) * 0.5, 5.0 + Hoofd.randen[1])
	visible = not spullen.is_empty()
	queue_redraw()

func erbij(id: String, plaat: Platen.Plaat = null) -> void:
	for s: Dictionary in spullen: if s["id"] == id: return
	spullen.append({"id": id, "plaat": plaat})
func weg(id: String) -> void: spullen = spullen.filter(func(s: Dictionary) -> bool: return s["id"] != id)
func heeft(id: String) -> bool: return spullen.any(func(s: Dictionary) -> bool: return s["id"] == id)
func vak_van(i: int) -> Rect2: return Rect2(5.0 + i * vak, 3.0, vak, size.y - 6.0)
func vlak_van(id: String) -> Rect2:
	for i in spullen.size(): if spullen[i]["id"] == id: return Rect2(global_position + vak_van(i).position, vak_van(i).size)
	return Rect2()

func _gui_input(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	if w in ["neer", "op"]:
		if w == "neer":
			for i in spullen.size(): if vak_van(i).has_point(e.position) and spullen[i]["plaat"] != null:
				hand = {"id": spullen[i]["id"], "p": e.position, "van": e.position, "plaat": spullen[i]["plaat"]}
				Geluid.speel("blad")
		elif not hand.is_empty():
			var h := hand
			hand = {}
			if (h["van"] as Vector2).distance_to(e.position) < 10.0:      # getikt, en niet gesleept
				gekozen = h["id"] if gekozen != h["id"] else ""
				getikt.emit(h["id"])
				accept_event()
				queue_redraw()
				return
			gekozen = ""
			losgelaten.emit(h["id"], global_position + _midden(h))
			terug = {"plaat": h["plaat"], "van": _midden(h), "t": 0.0, "id": h["id"]}
		accept_event()
		queue_redraw()
	elif w == "sleep" and not hand.is_empty():
		hand["p"] = e.position
		sleept.emit(hand["id"], global_position + _midden(hand))
		accept_event()
		queue_redraw()

## Het midden van het knipsel: net boven de vinger, anders zie je niet waar het ligt.
func _midden(h: Dictionary) -> Vector2: return h["p"] - Vector2(0, 26.0)

func _process(delta: float) -> void:
	_t += delta
	wiebel = maxf(0.0, wiebel - delta)
	if voordoen.is_valid() and hand.is_empty() and gekozen == "" and not Hoofd.rust:
		_doet = fmod(Time.get_ticks_msec() / 1000.0, LUS)
		queue_redraw()
	else: _doet = 0.0
	if gekozen != "": queue_redraw()
	if not terug.is_empty():
		terug["t"] += delta * 3.6
		if terug["t"] >= 1.0: terug = {}
	if wiebel > 0.0 or not terug.is_empty() or not hand.is_empty(): queue_redraw()

func _draw() -> void:
	if spullen.is_empty(): return
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0.08, 0.05, 0.1, 0.3))
	draw_style_box(_hout(), r)
	for i in spullen.size():
		var v := vak_van(i)
		var s: Dictionary = spullen[i]
		if hand.get("id", "") == s["id"] or terug.get("id", "") == s["id"]: continue
		var w := sin(_t * 26.0) * 2.5 if wiebel > 0.0 else 0.0
		if s["plaat"] == null:
			for n in 2: _strookje(v.get_center() + Vector2(-2.0 + n * 3.0, -5.0 + n * 11.0), n)
			continue
		var m: Vector2 = s["plaat"].maat()
		var f := minf((vak - 8.0) / m.x, (size.y - 16.0) / m.y)
		if gekozen == s["id"]:                                 # opgetild: waar moet het heen?
			draw_rect(v.grow(-2.0), Color("ffe9a8"))
			f *= 1.25
			w = 0.0
			_knipsel(s["plaat"], v.get_center() - Vector2(0, 10.0 + sin(_t * 6.0) * 3.0), f)
			continue
		_knipsel(s["plaat"], v.get_center() + Vector2(w, 0), f)
	if not terug.is_empty():
		for i in spullen.size(): if spullen[i]["id"] == terug["id"]:
			var m: Vector2 = terug["plaat"].maat()
			var g := smoothstep(0.0, 1.0, terug["t"])
			_knipsel(terug["plaat"], (terug["van"] as Vector2).lerp(vak_van(i).get_center(), g), lerpf(schaal, minf((vak - 8.0) / m.x, (size.y - 16.0) / m.y), g))
	if not hand.is_empty(): _knipsel(hand["plaat"], _midden(hand), schaal)
	elif _doet > 0.0: _teken_voordoen()

## Oppakken, erheen slepen, even laten passen: zo moet het.
func _teken_voordoen() -> void:
	if not voordoen.is_valid(): return                      # net weggehaald, en er wordt nog een keer getekend voor _process het merkt
	var doel: Vector2 = voordoen.call()
	if doel == Vector2.INF: return
	doel -= global_position
	var t2 := Time.get_ticks_msec() / 1000.0                  # de kring om wie het gaat, en een spoor van stippen erheen: zo zie je welke kant op
	draw_arc(doel, 44.0 + 4.0 * sin(t2 * 4.0), 0.0, TAU, 40, Color(0.35, 0.22, 0.18, 0.5), 7.0)
	draw_arc(doel, 44.0 + 4.0 * sin(t2 * 4.0), 0.0, TAU, 40, Color(1.0, 0.95, 0.72, 0.95), 4.0)
	for n in 9:
		var gg := fmod(n / 9.0 + t2 * 0.22, 1.0)
		var b0 := vak_van(0).get_center()
		for i in spullen.size(): if spullen[i]["plaat"] != null and voordoen_wat in ["", spullen[i]["id"]]: b0 = vak_van(i).get_center()
		draw_circle(b0.lerp(doel, gg) - Vector2(0, sin(gg * PI) * 24.0), 3.6, Color(1.0, 0.95, 0.72, 0.9 * sin(gg * PI)))
	for i in spullen.size():
		if spullen[i]["plaat"] == null or not voordoen_wat in ["", spullen[i]["id"]]: continue
		var q: Platen.Plaat = spullen[i]["plaat"]
		var g := smoothstep(0.35, 1.75, _doet)
		var a := clampf(_doet / 0.25, 0.0, 1.0) * clampf((2.9 - _doet) / 0.4, 0.0, 1.0)
		if a <= 0.0: return
		var van := vak_van(i).get_center()
		var p := van.lerp(doel, g) - Vector2(0, sin(g * PI) * 24.0)
		var f := lerpf(minf((vak - 8.0) / q.maat().x, (size.y - 16.0) / q.maat().y), schaal, clampf(g * 2.0, 0.0, 1.0))
		draw_texture_rect(q.tex, Rect2(p - q.maat() * f * 0.5, q.maat() * f), false, Color(1, 1, 1, 0.82 * a))
		if g >= 1.0: draw_arc(p, 30.0 + 26.0 * clampf((_doet - 1.75) / 0.6, 0.0, 1.0), 0.0, TAU, 34, Color(1.0, 0.97, 0.82, a * (1.0 - clampf((_doet - 1.75) / 0.6, 0.0, 1.0))), 4.0)
		var h := Platen.plaat("gemeen", "klein/hand")
		if h != null: draw_texture_rect(h.tex, Rect2(p + Vector2(-4, 8), h.maat() * 2.8), false, Color(1, 1, 1, a))
		return

static var _h: PixelVak
static func _hout() -> PixelVak:
	if _h == null: _h = PixelVak.maak(Color("8a5f44"), Color("54362a"), Vector2.ZERO, 3)
	return _h

func _knipsel(q: Platen.Plaat, midden: Vector2, f: float) -> void:
	var r := Rect2(midden - q.maat() * f * 0.5, q.maat() * f)
	draw_texture_rect(q.tex, Rect2(r.position + Vector2(2, 4), r.size), false, Color(0.0, 0.0, 0.0, 0.30))
	draw_texture_rect(q.tex, r, false)

func _strookje(c: Vector2, n: int) -> void:
	draw_set_transform(c, 0.12 * (1 if n else -1))
	draw_rect(Rect2(-20, -4, 18, 9), Color("fbeccb"))
	draw_rect(Rect2(1, -3, 17, 9), Color("fbeccb"))
	draw_rect(Rect2(-17, -1, 12, 1.5), Color("7d6a5a"))
	draw_rect(Rect2(4, 0, 10, 1.5), Color("7d6a5a"))
	draw_set_transform(Vector2.ZERO)
