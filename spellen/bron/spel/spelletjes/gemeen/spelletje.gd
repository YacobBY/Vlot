# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De basis van de vier spelletjes: een krantenpagina met een balk boven, en onderaan Enzo, die nooit een zin afmaakt...
##   func begin()          het spel begint          func leg()      zet alles op zijn plek (ook na draaien)
##   enzo.zeg("Dit past niet in het...")            knop("druk", "Drukken", true)
signal terug()                       ## terug naar de pagina met advertenties

const PAPIER := Color("f4ecd9")
const PAPIER_D := Color("e6dac0")
const INKT := Color("2b2833")
const GRIJS := Color("8a8175")
const ROOD := Color("c23b3f")
const BLAUW := Color("2f6396")
const BALK := 46.0

const Vel := preload("res://spelletjes/gemeen/vel.gd")
const Toneel := preload("res://spelletjes/gemeen/toneel.gd")
const Enzo := preload("res://spelletjes/gemeen/enzo.gd")
const Klank := preload("res://spelletjes/gemeen/klank.gd")

static var _letters := {}
## De krantenletters: "kop", "vet", "gewoon" of "schuin".
static func letter(soort: String) -> Font:
	if _letters.has(soort): return _letters[soort]
	var pad: String = {"kop": "res://letters/Kop-Bold.ttf", "vet": "res://letters/Krant-Bold.ttf", "gewoon": "res://letters/Krant-Regular.ttf", "schuin": "res://spelletjes/letters/Krant-Italic.ttf"}[soort]
	_letters[soort] = load(pad) if ResourceLoader.exists(pad) else Stijl.LEES_VET if soort in ["kop", "vet"] else Stijl.LEES
	return _letters[soort]

var titel := ""
var enzo := Enzo.new()
var _terug := Button.new()
var _bladen: Array = []              ## de vlekjes in het papier

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_terug.name = "terug"
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.flat = true
	_terug.custom_minimum_size = Vector2(48, 44)
	_terug.draw.connect(func() -> void:
		var c := _terug.size * 0.5
		_terug.draw_polyline(PackedVector2Array([c + Vector2(4, -9), c + Vector2(-6, 0), c + Vector2(4, 9)]), INKT, 4.0))
	_terug.pressed.connect(func() -> void:
		Geluid.speel("blad")
		if not ga_terug(): terug.emit())
	add_child(_terug)
	add_child(enzo)
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 90: _bladen.append([Vector2(r.randf(), r.randf()), r.randf_range(2, 9), r.randf()])
	begin()
	resized.connect(_leg)
	if Hoofd.nu != null: Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func begin() -> void: pass
func leg() -> void: pass
## De terugknop binnen het spel: true = afgehandeld (een blad ging dicht).
func ga_terug() -> bool: return false
## Wat er te tikken is zonder dat het een knop is, voor de proefspeler.
func vlakken() -> Dictionary: return {}
func stand() -> Dictionary: return {}

func veilig() -> Rect2:
	var r := Hoofd.randen
	return Rect2(r[0], r[1], size.x - r[0] - r[2], size.y - r[1] - r[3])

func ruim() -> bool: return size.x >= 470.0
## Zo breed is een vel krant op dit scherm.
func breed() -> float: return minf(size.x - 24.0, 560.0)

func _leg() -> void:
	if size.x < 10.0: return
	var v := veilig()
	_terug.position = v.position + Vector2(2, 1)
	_terug.size = Vector2(48, 44)
	leg()
	queue_redraw()

func _draw() -> void:
	papier(self, Rect2(Vector2.ZERO, size), _bladen)
	var v := veilig()
	var l := letter("kop")
	draw_string(l, v.position + Vector2(52, 32), titel, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INKT)
	draw_rect(Rect2(12, v.position.y + BALK - 2.0, size.x - 24.0, 2.0), INKT)
	draw_rect(Rect2(12, v.position.y + BALK + 2.0, size.x - 24.0, 1.0), INKT)

static func papier(doek: Control, r: Rect2, vlekjes: Array) -> void:
	doek.draw_rect(r, PAPIER)
	for q: Array in vlekjes: doek.draw_rect(Rect2((r.position + (q[0] as Vector2) * r.size).round(), Vector2(q[1], 1.0)), Color(0.55, 0.45, 0.3, 0.05 + 0.10 * float(q[2])))

## Een knop: donker als drukinkt (de eerste keus), of van papier.
func knop(naam: String, tekst: String, donker := false, maat := 19) -> Button:
	var b := Button.new()
	b.name = naam
	b.text = tekst
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(48, 48)
	b.add_theme_font_size_override("font_size", maat)
	verf(b, donker)
	return b

static func verf(b: Button, donker: bool) -> void:
	var vul := INKT if donker else Color("fffaf0")
	var tekst := Color("fff8ea") if donker else INKT
	for w: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: b.add_theme_color_override(w, tekst)
	b.add_theme_color_override("font_disabled_color", Color(INKT, 0.4))
	var gewoon := PixelVak.maak(vul, INKT, Vector2(14, 8), 3, 3)
	if donker:
		gewoon.licht = Color("57505f")
		gewoon.donker = Color("15131a")
	for w: String in ["normal", "hover", "focus"]: b.add_theme_stylebox_override(w, gewoon)
	var in_ := PixelVak.maak(vul.lerp(GRIJS, 0.25), INKT, Vector2(14, 8), 0, 3)
	in_.content_margin_top += 3.0
	b.add_theme_stylebox_override("pressed", in_)
	b.add_theme_stylebox_override("disabled", PixelVak.maak(PAPIER_D, Color(INKT, 0.35), Vector2(14, 8), 0, 3))

## Een vinger of de muis, als {"doet": "neer" "sleep" of "op", "nr": welke vinger, "p": waar}; {} = iets anders. Godot maakt van een muis ook een namaakvinger, en van een vinger een
## namaakmuis, maar niet op elk toestel (met een aanraakscherm is de eerste er niet). Dus: alleen de echte tellen.
static func vinger(e: InputEvent) -> Dictionary:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return {}
	if e is InputEventScreenTouch: return {"doet": "neer" if e.pressed else "op", "nr": e.index, "p": e.position}
	if e is InputEventScreenDrag: return {"doet": "sleep", "nr": e.index, "p": e.position}
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: return {"doet": "neer" if e.pressed else "op", "nr": 0, "p": e.position}
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: return {"doet": "sleep", "nr": 0, "p": e.position}
	return {}

## Even wachten; in een proef zonder rust gaat het meteen door.
func wacht(s: float) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	await get_tree().create_timer(s).timeout

## Kolommen met kleine lettertjes, als streepjes: zo is een leeg stuk pagina toch krant. `zaad` bepaalt waar een alinea ophoudt.
func kolommen(r: Rect2, zaad := 1, aantal := 2) -> void:
	if r.size.y < 26.0: return
	var g := 14.0
	var b := (r.size.x - g * (aantal - 1)) / aantal
	for k in aantal:
		var x := r.position.x + k * (b + g)
		if k > 0: draw_rect(Rect2(x - g * 0.5 - 0.5, r.position.y, 1, r.size.y), Color(INKT, 0.25))
		var i := 0
		var y := r.position.y + 3.0
		while y < r.end.y - 2.0:
			var w := b
			var n := hash(zaad * 131 + k * 17 + i) % 100
			if i % 7 == 6: w = b * (0.35 + n * 0.004)
			var links := 8.0 if i % 7 == 0 else 0.0
			draw_rect(Rect2(x + links, y, w - links, 2), Color(INKT, 0.20 + (n % 5) * 0.015))
			y += 6.0 if i % 7 != 6 else 9.0
			i += 1
