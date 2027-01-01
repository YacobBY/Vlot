# SPDX-License-Identifier: GPL-3.0-or-later
class_name Haakjes
extends Control
## Het blad van Luiaard. Hij kan niet liegen, dus heeft hij met potlood haakjes gezet om elke n die niet waar is. Een tik op een paar haakjes, en ze klappen dicht als een snavel, met wat ertussen stond erin.
##   var h := Haakjes.maak(boven)      h.dicht.connect(f(nr))      nr = de stap: 1, 2, 3 of 5      h.klepper()
signal dicht(nr: int)
const REGELS: Array[String] = ["Stap 1: Gisteren is er (n)iets", "        ge gebeurd.", "Stap 2: Ik ben (n)ergens geweest.", "Stap 3: Ik heb (n)iemand gezien.", "Stap 4: Mijn voeten zijn droog.", "        Allebei.",
	"(Stap 5: Dit heb ik helemaal", "         zelf bedacht.)", "Stap 6: Vraag je door, zeg dan", "        stap 1 nog een keer."]
const PAREN := {1: [0, 23], 2: [2, 15], 3: [3, 15], 5: [6, 0]}      ## stap -> [regel, kolom van het eerste haakje]
var onder := 0.0
var weg_ := {}                           ## stap -> zo ver is het dicht, van 0 tot 1
var bezig := false
var _klep := 0.0
var _t := 0.0
var _vinger := Vinger.new()

static func maak(onder_: float) -> Haakjes:
	var h := Haakjes.new()
	h.onder = onder_
	return h

func _ready() -> void:
	name = "haakjes"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	gui_input.connect(_op)
	Geluid.speel("papier")
	Vinger.doof()
	mouse_filter = Control.MOUSE_FILTER_STOP

func _blad() -> Rect2:
	var b := minf(size.x - 14.0, 560.0)
	return Rect2((size.x - b) * 0.5, onder + 7.0, b, size.y - onder - Hoofd.randen[3] - 14.0)
func _maat() -> int:
	var b := _blad()
	return int(minf((b.size.x - 34.0) / 33.0 / 0.6, (b.size.y - 20.0) / 10.0 / 1.28))
func _rij() -> float: return minf((_blad().size.y - 18.0) / 10.0, _maat() * 2.05)
func _letter() -> float: return _maat() * 0.6
func _bij(regel: int, kolom: float) -> Vector2: return _blad().position + Vector2(24.0 + kolom * _letter(), 12.0 + (regel + 0.72) * _rij())

func vlak(nr: int) -> Rect2:
	var q: Array = PAREN[nr]
	if nr == 5: return Rect2(_bij(6, 0) - Vector2(4, _rij() * 0.72), Vector2(_letter() * 30.0, _rij() * 2.0))
	return Rect2(_bij(q[0], q[1]) - Vector2(0, _rij() * 0.74), Vector2(_letter() * 3.0, _rij()))

func open_() -> Array: return PAREN.keys().filter(func(n: int) -> bool: return not weg_.has(n))

func _op(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	if w != "neer" or bezig: return
	accept_event()
	var p: Vector2 = e.position
	for nr: int in [1, 2, 3, 5]:                               # de kleine eerst: die zijn lastiger te raken
		if not weg_.has(nr) and vlak(nr).grow(16.0 if nr != 5 else 2.0).has_point(p):
			klap(nr)
			return

## Deze haakjes klappen dicht.
func klap(nr: int) -> void:
	if weg_.has(nr): return
	bezig = true
	weg_[nr] = 0.0
	Geluid.speel("klapper")
	if Hoofd.rust: weg_[nr] = 1.0
	else:
		var t := create_tween()
		t.tween_method(func(g: float) -> void: weg_[nr] = g, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		await t.finished
		Geluid.speel("klik")
	bezig = false
	dicht.emit(nr)

func klepper() -> void:
	_klep = 1.0
	Geluid.speel("klapper", -10.0)

func _process(delta: float) -> void:
	_t += delta
	_klep = maxf(0.0, _klep - delta * 0.9)
	queue_redraw()

func _potlood(p: Vector2, t: String, draai: float) -> void:
	draw_set_transform(p, draai)
	for d: Vector2 in [Vector2.ZERO, Vector2(0.9, 0.4)]: draw_string(Stijl.TYP, d, t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(_maat() * 1.18), Color("5f6f9c", 0.85))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Praat.NACHT)
	var b := _blad()
	draw_rect(Rect2(b.position + Vector2(3, 5), b.size), Color(0.05, 0.03, 0.1, 0.35))
	draw_rect(b.grow(1.5), Color("8d8798"))
	draw_rect(b, Color("fdfcf5"))
	for i in int(b.size.y / 30.0): draw_circle(b.position + Vector2(8.0, 16.0 + i * 30.0), 2.2, Color("c9c4d2"))
	var l := _letter()
	var m := _maat()
	for i in REGELS.size():
		var s := REGELS[i]
		var nr := 0
		for n: int in [1, 2, 3]: if PAREN[n][0] == i: nr = n
		if i in [6, 7]:                                        # de hele regel staat tussen haakjes: dicht, en hij is weg
			var g: float = weg_.get(5, 0.0)
			if g >= 1.0: continue
			var kern := s.trim_prefix("(").trim_suffix(")")
			draw_string(Stijl.TYP, _bij(i, 1 if i == 6 else 0) + Vector2(l * 14.0 * g, 0), kern, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("2b2733", 1.0 - g))
			if i == 6: _potlood(_bij(6, 0) + Vector2(l * 14.0 * g - 3.0, 0), "(", sin(_t * 30.0) * 0.16 * _klep)
			else: _potlood(_bij(7, 22) + Vector2(-l * 8.0 * g, 0), ")", -sin(_t * 30.0) * 0.16 * _klep)
			continue
		if nr == 0:
			draw_string(Stijl.TYP, _bij(i, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("2b2733"))
			continue
		var k: int = PAREN[nr][1]
		var g2: float = weg_.get(nr, 0.0)
		draw_string(Stijl.TYP, _bij(i, 0), s.left(k), HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("2b2733"))
		draw_string(Stijl.TYP, _bij(i, k + 3.0 * (1.0 - g2)), s.substr(k + 3), HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("2b2733") if g2 < 1.0 else Color("1d5fae"))
		if g2 >= 1.0: continue
		var c := _bij(i, k + 1.5 - 1.5 * g2)
		draw_set_transform(c - Vector2(l * 0.5, 0), 0.0, Vector2(1.0 - g2, 1.0))
		draw_string(Stijl.TYP, Vector2.ZERO, "n", HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color("2b2733", 1.0 - g2))
		draw_set_transform(Vector2.ZERO)
		var knip := sin(_t * 30.0) * 0.2 * _klep
		_potlood(_bij(i, k + 1.5 * g2 * 0.6) + Vector2(-1, 0), "(", knip + 0.3 * g2)
		_potlood(_bij(i, k + 2.0 - 2.0 * g2 * 0.8) + Vector2(-1, 0), ")", -knip - 0.3 * g2)
