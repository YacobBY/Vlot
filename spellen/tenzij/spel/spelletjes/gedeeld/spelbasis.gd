# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De basis van de spelletjes van Tenzij: een toneel in kunstpixels boven, een paneel onder, een pijl terug, en ballonnen.
##   kunst            Node2D waar alles van het toneel in hangt; 1 eenheid daarin = 1 kunstpixel
##   zet_toneel(y0, hoog, bodem)     legt het toneel in het scherm: rij `bodem` van de tekening komt op y0 + hoog
##   zeg(pop, "Hoi.")                een ballon boven een dier; wacht(s). Een tik op het toneel haalt de ballon weg, en dan gaat het meteen verder
##   antwoord(pop)                   wat een dier zegt als je het aantikt       tik_ding(p)   of er iets anders staat dat iets doet
const Pop := preload("pop.gd")
const Ballon := preload("ballon.gd")
const ZinBord := preload("zinbord.gd")
const Tegel := preload("tegel.gd")
const SPUL := Pop.SPUL
signal weg()                                    ## terug naar de wegwijzer

var kunst := Node2D.new()
var laag := Control.new()                        ## ballonnen en zo, boven het toneel
var paneel := Control.new()
var f := 4.0 / 3.0
var toneelvlak := Rect2()
var t := 0.0
var _ballon: Control
var _terug := Button.new()
var _vak := Control.new()

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_vak.clip_contents = true
	_vak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vak)
	_vak.add_child(kunst)
	laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paneel)
	paneel.z_index = 1000                          # het toneel gebruikt zelf lagen tot een paar honderd
	laag.z_index = 1100
	paneel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(laag)
	_terug = knop("terug", func() -> void: weg.emit())
	_terug.draw.connect(func() -> void: wegwijzer(_terug))
	bouw(g)
	resized.connect(_opnieuw)
	Hoofd.nu.randen_veranderd.connect(_opnieuw)
	leg()

## Bij een ander formaat.
func _opnieuw() -> void: if size.x > 100.0: leg()
func bouw(_g: Dictionary) -> void: pass
func leg() -> void: pass
func terug() -> bool:
	weg.emit()
	return true

func zet_toneel(y0: float, hoog: float, bodem: float) -> void:
	f = size.x / 270.0
	toneelvlak = Rect2(0, y0, size.x, hoog)
	_vak.position = toneelvlak.position
	_vak.size = toneelvlak.size
	kunst.scale = Vector2(f, f)
	kunst.position = Vector2(0, hoog - bodem * f)
	laag.position = Vector2.ZERO
	laag.size = size

## Van een punt op het toneel naar het scherm, en terug.
func naar_scherm(p: Vector2) -> Vector2: return toneelvlak.position + kunst.position + p * f
func naar_kunst(p: Vector2) -> Vector2: return (p - toneelvlak.position - kunst.position) / f

func knop(naam: String, doe: Callable, tekst := "", soort := "Rond") -> Button:
	var b := Button.new()
	b.name = naam
	b.text = tekst
	b.theme_type_variation = soort
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(48, 48)
	b.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	paneel.add_child(b)
	return b

## Een pijl op een knop: -1 terug, 1 verder.
static func pijl(b: Button, kant: int) -> void:
	var c := b.size * 0.5 + Vector2(0, -1)
	var k := Stijl.RAND if not b.disabled else Color(Stijl.RAND, 0.4)
	for i in 5: b.draw_rect(Rect2(c + Vector2(kant * (9 - i * 2.7) - 1.5, -i * 2.7 - 1.5), Vector2(3.6, 3.6)), k)
	for i in 5: b.draw_rect(Rect2(c + Vector2(kant * (9 - i * 2.7) - 1.5, i * 2.7 - 1.5), Vector2(3.6, 3.6)), k)
	b.draw_rect(Rect2(c + Vector2(-9, -1.5), Vector2(18, 3.6)), k)

## De knop terug naar de wegwijzer: een paaltje met twee bordjes.
static func wegwijzer(b: Button) -> void:
	var c := b.size * 0.5 + Vector2(0, -1)
	b.draw_rect(Rect2(c + Vector2(-2, -14), Vector2(4, 29)), Stijl.RAND)
	for q: Array in [[-13, 1, "efd5a6"], [-2, -1, "9dd5bf"]]:
		var y: float = c.y + q[0]
		var k: int = q[1]
		b.draw_colored_polygon(PackedVector2Array([Vector2(c.x - 10 * k, y), Vector2(c.x + 9 * k, y), Vector2(c.x + 15 * k, y + 4.5), Vector2(c.x + 9 * k, y + 9), Vector2(c.x - 10 * k, y + 9)]), Stijl.RAND)
		b.draw_colored_polygon(PackedVector2Array([Vector2(c.x - 8 * k, y + 2), Vector2(c.x + 8 * k, y + 2), Vector2(c.x + 12 * k, y + 4.5), Vector2(c.x + 8 * k, y + 7), Vector2(c.x - 8 * k, y + 7)]), Color(q[2]))

## Een ballon boven een dier. Er hangt er hoogstens een.
func zeg(pop: Node2D, tekst: String, maat := 19, breed := 250.0, hoger := 0.0) -> float:
	stil()
	if pop == null or not is_instance_valid(pop): return 0.0
	_ballon = Ballon.new(tekst, func() -> Vector2:
		if not is_instance_valid(pop): return Vector2(size.x * 0.5, 100)
		var v: Rect2 = pop.vlak()
		return (pop.get_parent() as CanvasItem).get_global_transform() * Vector2(v.get_center().x + (4 if pop.kijkt == 0 else -4), pop.top() if pop.has_method("top") else v.position.y + 6.0), minf(breed, size.x - 24.0), maat)
	_ballon.hoger = hoger
	_ballon.rand = Rect2(0, toneelvlak.position.y + 2.0, size.x, toneelvlak.size.y)
	laag.add_child(_ballon)
	var s := Ballon.duur(tekst)
	pop.doe("praat", int(minf(s, tekst.length() * 0.06) * 1000.0))
	Geluid.toon("plop", randi_range(-3, 3), -14.0)
	return s

func stil() -> void:
	if _ballon != null and is_instance_valid(_ballon): _ballon.queue_free()
	_ballon = null
func praat() -> bool: return _ballon != null and is_instance_valid(_ballon) and not _ballon.is_queued_for_deletion()

## Wacht, tenzij het kind een ballon wegtikt: dan hoeft het niet langer.
func wacht(s: float) -> void:
	if not is_inside_tree(): return
	if Hoofd.rust:
		await get_tree().process_frame
		return
	_verder = false
	while s > 0.0 and not _verder:
		await get_tree().process_frame
		if not is_inside_tree(): return
		s -= get_process_delta_time()
var _verder := false

# ------------------------------------------------------------------ een tik op het toneel

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	var sprak := praat()
	if sprak:
		_verder = true
		stil()
	raak(e.position, not sprak)

## De voorste die daar staat springt op en zegt iets; anders doet een ding iets; en anders een wolkje stof: op elke tik komt iets terug.
func raak(p: Vector2, mag_praten := true) -> void:
	if not toneelvlak.has_point(p): return
	var wie := Pop.onder(self, get_global_transform() * p)
	if wie != null:
		wie.prik()
		var z := antwoord(wie) if mag_praten else ""
		if z != "": zeg(wie, z, 18, 220.0)
	elif not tik_ding(naar_kunst(p)): _stof(naar_kunst(p))

func antwoord(p: Node2D) -> String: return p.grapje()
func tik_ding(_p: Vector2) -> bool: return false

func _stof(p: Vector2) -> void:
	Geluid.toon("plop", randi_range(-9, -5), -20.0)
	if Hoofd.rust: return
	var s := plaatje("stof#0", p)
	s.z_index = 850
	kunst.add_child(s)
	var t_ := create_tween()
	for i in [1, 2]: t_.tween_callback(wissel.bind(s, "stof#%d" % i)).set_delay(0.09)
	t_.parallel().tween_property(s, "position", p + Vector2(0, -6), 0.25)
	t_.tween_callback(s.queue_free)

static func beeld(naam: String) -> Texture2D: return Platen._textuur("res://spelletjes/beeld/%s.png" % naam)

static func plaatje(naam: String, waar := Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var q := Platen.plaat(SPUL, naam)
	if q != null:
		s.texture = q.tex
		s.offset = q.schuif
	s.position = waar
	return s

static func wissel(s: Sprite2D, naam: String) -> void:
	var q := Platen.plaat(SPUL, naam)
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Stijl.ROOM)
func _process(delta: float) -> void: t += delta
func vlakken() -> Dictionary: return {}
