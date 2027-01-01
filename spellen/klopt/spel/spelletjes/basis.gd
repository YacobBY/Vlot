# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Wat de vier spelletjes gemeen hebben: een toneel in kunstpixels, een vinger die pakt, sleept en loslaat, ballonnen bij een dier, en hints als het stil blijft.
##   _neer(p) _sleep(p) _los(p)        wat de vinger doet, in eenheden op dit scherm; maak ze in het spelletje
##   _hint(nr)                          het kind doet HINT_S lang niets: wijs iets aan (nr telt op)
##   op_scherm(q)   op_toneel(p)        van kunstpixels naar eenheden, en terug
##   zeg("bever", waar, "Stap 1.")      een ballon boven dat punt (eenheden); zwijg("bever") of zwijg() haalt hem weg
##   await wacht(0.4)                   false = het scherm is weg: stop dan meteen
##   await lees(3.0)                    net zo, maar een tik gaat sneller: voor alles waar een kind op een tekst wacht
##   schrik_op(p)                       staat daar een dier, dan doet het iets terug; de derde keer iets anders
const Vel := preload("res://spelletjes/vel.gd")
const DierScript := preload("res://schermen/wereld/dier.gd")
const HINT_S := 11.0
## Het dak van zijn kop, in kunstpixels vanaf zijn voet, als hij naar rechts kijkt: daar landt iets op, en daar begint zijn ballon.
const KOP := {"bever": Vector2(6, -46), "reiger@ketting": Vector2(6, -72), "reiger": Vector2(6, -72), "geit@cafe": Vector2(15, -41), "geit": Vector2(15, -41), "meeuw": Vector2(7, -39), "ekster": Vector2(8, -41), "eend": Vector2(4, -38), "haas": Vector2(4, -50),
	"kip": Vector2(8, -40), "das": Vector2(2, -43), "vos": Vector2(14, -40), "poes@speler": Vector2(8, -44), "haan": Vector2(4, -52), "luiaard": Vector2(4, -42)}

var toneel := Node2D.new()
var schaal := 4.0 / 3.0
var terugknop := Button.new()
var stil := 0.0
var hintnr := 0
var t := 0.0
var _vast := false
var _getikt := false
## Wie twee keer vlug op een knop tikt, raakt met de tweede tik wat er onder die knop vandaan kwam. Die tik telt niet; een vlugge tik ergens anders wel.
const DUBBEL_S := 0.4
var _knop_t := -9.0
var _knop_vak := Rect2()
var _terug_t := -9.0
func knop_in(b: Control) -> void:
	_knop_t = t
	_knop_vak = (get_global_transform().affine_inverse() * b.get_global_rect()).grow(10.0)
var _tikken := {}                          ## hoe vaak dit dier al aangetikt is
var _ballonnen := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Geluiden uit de kast van Vlot die alleen de spelletjes gebruiken: hierna kent Geluid ze ook.
const GELUID_ERBIJ: Array[String] = ["hendel", "machine_goed", "machine_fout", "bonk", "klonk", "blaat", "meeuw_1", "eend_kwak_1", "giechel_1", "stift_1", "stift_2", "stift_3", "regen", "hout"]
static func laad_geluid() -> void:
	var kas: Variant = Geluid.get("_kas")
	var lijst: Variant = Geluid.get("_lijst")
	if not kas is Dictionary or not lijst is Dictionary or not lijst.has("geluiden"): return
	for n in GELUID_ERBIJ: if not lijst["geluiden"].has(n):
		lijst["geluiden"][n] = ["ding", 1]
		kas[n] = load("res://spelletjes/geluid/%s.ogg" % n)

func begin(_g: Dictionary) -> void:
	laad_geluid()
	toneel.z_index = -4000                       # de dieren hebben zelf een laag van 2 tot 4000: zo blijft alles van het toneel onder papier en knoppen
	add_child(toneel)
	terugknop.name = "terug"
	terugknop.theme_type_variation = "Rond"
	terugknop.focus_mode = Control.FOCUS_NONE
	terugknop.size = Vector2(48, 46)
	terugknop.z_index = 60
	terugknop.pressed.connect(func() -> void:
		if t - _terug_t < DUBBEL_S: return
		_terug_t = t
		terug())
	terugknop.draw.connect(func() -> void:
		var c := terugknop.size * 0.5
		terugknop.draw_polyline(PackedVector2Array([c + Vector2(4, -9), c + Vector2(-6, 0), c + Vector2(4, 9)]), Stijl.RAND, 4.0))
	add_child(terugknop)
	opzet(_g)
	for b: Button in find_children("*", "Button", false, false): if b != terugknop: b.pressed.connect(knop_in.bind(b))
	resized.connect(_leg)
	if Hoofd.nu != null: Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func opzet(_g: Dictionary) -> void: pass
func leg() -> void: pass
func _neer(_p: Vector2) -> void: pass
func _sleep(_p: Vector2) -> void: pass
func _los(_p: Vector2) -> void: pass
func _hint(_nr: int) -> void: pass
func _tel(_dt: float) -> void: pass

func terug() -> bool:
	klaar.emit({})
	return true

func _leg() -> void:
	var v := veilig()
	terugknop.position = v.position + Vector2(6, 5)
	leg()

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		wakker()
		if e.pressed and t - _knop_t < DUBBEL_S and _knop_vak.has_point(e.position): return
		if e.pressed:
			_vast = true
			_getikt = true
			_neer(e.position)
		elif _vast:
			_vast = false
			_los(e.position)
	elif _vast and (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion):
		wakker()
		_sleep(e.position)

func wakker() -> void:
	stil = 0.0

func _process(dt: float) -> void:
	t += dt
	stil += dt
	if stil > HINT_S:
		stil = 0.0
		_hint(hintnr)
		hintnr += 1
	_tel(dt)

# ------------------------------------------------------------------ maten

func op_scherm(q: Vector2) -> Vector2: return toneel.position + q * schaal
func op_toneel(p: Vector2) -> Vector2: return (p - toneel.position) / schaal

## De grootste maat tot `wens` eenheden per kunstpixel waarbij elke kunstpixel even groot is.
func heel_px(wens: float) -> float:
	var s := maxf(0.01, get_viewport().get_screen_transform().get_scale().x)
	return maxf(1.0, floorf(wens * s + 0.02)) / s

# ------------------------------------------------------------------ dieren en ballonnen

## Een dier op een toneel van voren: `voet` in kunstpixels. Hij loopt met loop_naar().
func zet_dier(id: String, voet: Vector2, kijkt: int, ouder: Node = null) -> Node2D:
	var d: Node2D = DierScript.maak({}, id, id, Platen.van_plek({}, voet), kijkt)
	(ouder if ouder != null else toneel).add_child(d)
	return d
func loop_naar(d: Node2D, voet: Vector2) -> bool: return await d.ga(PackedVector2Array([Platen.van_plek({}, voet)]))

## Waar zijn kop ophoudt, in kunstpixels op het toneel.
func kop(d: Node2D) -> Vector2:
	var q: Vector2 = KOP.get(d.plaat, KOP.get(d.soort, Vector2(0, d.vlak().size.y * -0.85)))
	return d.position + Vector2(q.x if d.kijkt in [0, 1] else -q.x, q.y) + d.lijf().position

func zeg(wie: String, waar: Vector2, tekst: String, breed := 196.0, letter := 19) -> Ballon:
	zwijg(wie)
	var b := Ballon.maak("", 0.3, false)
	b.z_index = 50
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(b)
	var l: Label = b.get_child(0)
	l.add_theme_font_size_override("font_size", letter)
	l.add_theme_constant_override("line_spacing", -5)
	b.pas(tekst, breed)
	var v := veilig()
	var x := clampf(waar.x - b.size.x * 0.5, v.position.x + 6.0, maxf(v.position.x + 6.0, v.end.x - b.size.x - 6.0))
	b.position = Vector2(x, maxf(v.position.y + 4.0, waar.y - b.size.y - 9.0))
	b.punt = clampf((waar.x - x) / b.size.x, 0.1, 0.9)
	_ballonnen[wie] = b
	if not Hoofd.rust:
		b.pivot_offset = Vector2(b.size.x * b.punt, b.size.y)
		b.scale = Vector2(0.6, 0.6)
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return b

func zwijg(wie := "") -> void:
	for k: String in _ballonnen.keys():
		if wie != "" and k != wie: continue
		if is_instance_valid(_ballonnen[k]): _ballonnen[k].queue_free()
		_ballonnen.erase(k)
func zegt(wie: String) -> String: return _ballonnen[wie].tekst() if _ballonnen.has(wie) and is_instance_valid(_ballonnen[wie]) else ""

## Zo lang heeft een kind nodig om dit te lezen.
static func leestijd(tekst: String) -> float: return 0.9 + tekst.length() * 0.06

func wacht(s: float) -> bool:
	if not is_inside_tree(): return false
	if Hoofd.rust: await get_tree().process_frame
	else: await get_tree().create_timer(s).timeout
	return is_inside_tree()

## Zo lang om iets te lezen; wie klaar is tikt, en dan gaat het door. Het eerste stukje telt een tik niet: wie twee keer vlug tikt slaat niets over.
func lees(s: float) -> bool:
	if not is_inside_tree(): return false
	if Hoofd.rust: return await wacht(s)
	var over := 0.0
	_getikt = false
	while over < s and not _getikt:
		await get_tree().process_frame
		if not is_inside_tree(): return false
		over += get_process_delta_time()
		if over < 0.35: _getikt = false
	_getikt = false
	return true

## Wat een dier terugzegt als je hem aantikt, zonder woorden.
const KLINKT := {"bever": "hout", "reiger": "krijs", "geit": "blaat", "meeuw": "meeuw_1", "ekster": "piep", "kip": "piept", "poes": "miauw", "eend": "eend_kwak_1"}
func schrik_op(p: Vector2, wie: Array) -> Node2D:
	for d: Variant in wie:
		if d == null or not is_instance_valid(d) or not d.visible or not d.has_method("vlak"): continue
		var af: Transform2D = d.get_parent().get_global_transform()
		if not (af * d.vlak().grow(3.0)).has_point(get_global_transform() * p): continue
		_tikken[d.plaat] = _tikken.get(d.plaat, 0) + 1
		d.doe("juich" if _tikken[d.plaat] % 3 == 0 else "schrik" if _tikken[d.plaat] % 3 == 1 else "wuif", 700)
		Geluid.speel(KLINKT.get(d.soort, "plop"), -9.0)
		return d
	return null

static func hoofdletter(z: String) -> String: return z.left(1).to_upper() + z.substr(1)

# ------------------------------------------------------------------ onthouden (bij de instellingen: daar is Staat vrij in)

static func bewaard(wat: String, anders: Variant) -> Variant:
	var d: Variant = Staat.instelling("spelletjes", {})
	return d.get(wat, anders) if d is Dictionary else anders
static func bewaar(wat: String, waarde: Variant) -> void:
	var d: Variant = Staat.instelling("spelletjes", {})
	var n: Dictionary = d.duplicate() if d is Dictionary else {}
	n[wat] = waarde
	Staat.stel_in("spelletjes", n)

static func knop(naam: String, tekst: String, soort := "", letter := 20) -> Button:
	var b := Button.new()
	b.name = naam
	b.text = tekst
	if soort != "": b.theme_type_variation = soort
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", letter)
	b.custom_minimum_size = Vector2(48, 48)
	return b
