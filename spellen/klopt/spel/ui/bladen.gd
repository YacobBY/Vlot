# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bladen
extends Control
## De bladen van de machine liggen onder elkaar op de keien. Het kind sleept ze op volgorde, en draait aan de slinger: dan typt de machine van elk blad zijn stuk van de zin. Ligt een blad op zijn plek, dan komt zijn
## stuk er heel uit; ligt het verkeerd, dan hapert het, en vallen er drie letters weg. (Het zijn altijd dezelfde drie: u, i en t. De machine zegt zelf wat er mis is.)
##   var b := Bladen.maak(["bakker", "meeuwen", "wolf", "specht", "schildpad"], 170.0)      b.gedraaid.connect(f(heel))      b.wil_lezen.connect(f(id))      b.viel.connect(f(nr))
signal gedraaid(heel: int)               ## de machine is klaar met typen; zoveel stukken waren heel
signal wil_lezen(id: String)             ## het kind wil dit blad helemaal lezen
signal viel(nr: int)                     ## er viel een letter uit de strook: de eerste, de tweede of de derde

const GOED: Array[String] = ["bakker", "wolf", "specht", "meeuwen", "schildpad"]
const WIE := {"bakker": "hamster", "wolf": "wolf", "specht": "specht", "meeuwen": "meeuw", "schildpad": "schildpad@tram"}
const REGEL := {"bakker": "Wacht tot hij zoemt, en begin dan pas.", "wolf": "Til de klep op. Leg er een nieuw lint in.", "specht": "Doe daarna de klep dicht. Geef hem een vers vel.", "meeuwen": "Zit alles erin? Sla dan de toetsen aan.", "schildpad": "Na de bel schuift de wagen vanzelf terug."}
const STUK := {
	"bakker": ["eerst word ik rustig warm tot ik zoem", "eerst word ik r-st-g warm -ot ik zoem"], "wolf": ["dan duw je mijn klep open voor een lint", "dan d-w je m-jn klep open voor een lin-"],
	"specht": ["daarna een vel erin en druk je mijn klep dicht", "daarna een vel erin en dr-k je m-jn klep dich-"], "meeuwen": ["nu sla je mijn toetsen aan tot de bel", "n- sla je m-jn -oetsen aan tot de bel"],
	"schildpad": ["en na de bel schuift mijn wagen terug", "en na de bel sch-ift m-jn wagen -erug"]}
const LETTERS: Array[String] = ["u", "i", "t"]
const SLEEP := 9.0

var volgorde: Array = []
var onder := 0.0                         ## van hier af liggen de keien; erboven is de plek te zien
var bezig := false
var gevallen := 0                        ## zoveel letters vielen er al uit
var _kaarten := {}                       ## id -> Blad
var _druk := {}
var _vinger := Vinger.new()
var _slinger := Control.new()
var _hand := Sprite2D.new()
var _vinger_s := Vinger.new()
var _hoek := 0.0                         ## zo ver is de slinger gedraaid, in radialen
var _s_druk := {}
var _t := 0.0
var _val: Array = []                     ## letters die vallen: {"l", "p", "naar", "t"}
var _en := 0                             ## zoveel letters van "en" staan er al bij de zesde steen

static func maak(rij: Array, onder_: float) -> Bladen:
	var b := Bladen.new()
	b.volgorde = rij.duplicate()
	b.onder = onder_
	return b

func _ready() -> void:
	name = "bladen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in volgorde:
		var k := Blad.new()
		k.id = id
		k.gui_input.connect(_op_blad.bind(k))
		_kaarten[id] = k
		add_child(k)
	_slinger.name = "slinger"
	_slinger.add_to_group("tikbaar")
	_slinger.mouse_filter = Control.MOUSE_FILTER_STOP
	_slinger.draw.connect(_teken_slinger)
	_slinger.gui_input.connect(_op_slinger)
	add_child(_slinger)
	_hand.texture = Platen.plaat("gemeen", "klein/hand").tex
	_hand.scale = Vector2(3.2, 3.2)
	_hand.z_index = 8
	_hand.centered = false
	_hand.hide()
	add_child(_hand)
	resized.connect(_leg.bind(true))
	_leg(true)
	Vinger.doof()
	Geluid.speel("papier")
	if Hoofd.rust: return
	for i in volgorde.size():
		var k: Blad = _kaarten[volgorde[i]]
		k.position.y += 420.0 + i * 40.0

func _laag() -> float: return 37.0       ## onderaan: de zesde steen, met niets eronder
func _hoog() -> float: return (size.y - onder - Hoofd.randen[3] - _laag() - 12.0) / 5.0
func _breed() -> float: return minf(size.x - 12.0, 560.0)
func _y(i: int) -> float: return onder + 7.0 + i * _hoog()

func _leg(meteen := false) -> void:
	for id: String in _kaarten:
		var k: Blad = _kaarten[id]
		k.size = Vector2(_breed(), _hoog() - 5.0)
		k.pivot_offset = k.size * 0.5
		if meteen: k.position = Vector2((size.x - k.size.x) * 0.5, _y(volgorde.find(id)))
	_slinger.size = Vector2(104, 104)
	_slinger.position = Vector2(size.x - 112.0, onder - 108.0)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	for i in volgorde.size():
		var k: Blad = _kaarten[volgorde[i]]
		if _druk.get("id", "") == k.id and _druk.get("sleept", false): continue
		var naar := Vector2((size.x - k.size.x) * 0.5, _y(i))
		k.position = naar if Hoofd.rust else k.position.lerp(naar, minf(1.0, delta * 13.0))
	if _doet >= 0.0:
		_doet += delta
		if _doet > 2.6 or ooit: _doet = -1.0
	var k2: Blad = _kaarten[volgorde[2]]
	k2.z_index = 4 if _doet >= 0.0 and _druk.is_empty() else k2.z_index if not _druk.is_empty() else 0
	if _doet >= 0.0 and _druk.is_empty(): k2.position.y = _y(2) - sin(smoothstep(0.3, 2.3, _doet) * PI) * _hoog() * 0.9
	_hand.visible = _doet >= 0.0
	if _hand.visible: _hand.position = k2.position + Vector2(k2.size.x * 0.62, k2.size.y * 0.45)
	for v: Dictionary in _val: v["t"] = minf(1.0, v["t"] + delta * 1.9)
	if not _val.is_empty() or _en > 0: queue_redraw()
	_slinger.queue_redraw()

# ------------------------------------------------------------------ de keien en de zesde steen

func zesde() -> Rect2: return Rect2((size.x - _breed()) * 0.5, size.y - Hoofd.randen[3] - _laag() - 2.0, _breed(), _laag() - 4.0)

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("e7cb9a"))
	var toeval := RandomNumberGenerator.new()
	toeval.seed = 7
	for y in int((size.y - onder) / 21.0) + 1: for x in int(size.x / 38.0) + 2:
		var q := Rect2(x * 38.0 - (19.0 if y % 2 else 0.0) + 2.0, onder + y * 21.0 + 2.0, 34.0, 17.0)
		draw_rect(q, Color("edd5a8") if toeval.randf() < 0.5 else Color("e2c38e"))
	draw_rect(Rect2(0, onder, size.x, 3.0), Color("8a6a48"))
	var z := zesde()
	for i in int(z.size.x / 14.0): for q: float in [z.position.y, z.end.y - 2.0]: draw_rect(Rect2(z.position.x + i * 14.0, q, 8.0, 2.0), Color("a5845c"))      # hier hoort nog een blad
	for i in int(z.size.y / 12.0): for q: float in [z.position.x, z.end.x - 2.0]: draw_rect(Rect2(q, z.position.y + i * 12.0, 2.0, 7.0), Color("a5845c"))
	var s := Platen.plaat("klopt_ding", "steen")
	if s != null: draw_texture_rect(s.tex, Rect2(z.position + Vector2(12.0, (z.size.y - s.maat().y * 1.7) * 0.5), s.maat() * 1.7), false)
	if _en > 0: draw_string(Stijl.TYP, Vector2(z.position.x + 60.0, z.get_center().y + 6.0), "en".left(_en) + ("_" if fmod(_t, 0.8) < 0.4 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("41357a"))
	for v: Dictionary in _val:
		var p: Vector2 = (v["p"] as Vector2).lerp(v["naar"], v["t"])
		p.y -= sin(v["t"] * PI) * 26.0 * (1.0 - v["t"]) + absf(sin(v["t"] * PI * 2.0)) * 6.0
		draw_string(Stijl.TYP, p + Vector2(1.5, 2.0), v["l"], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.3, 0.2, 0.1, 0.3))
		draw_string(Stijl.TYP, p, v["l"], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("41357a"))

# ------------------------------------------------------------------ slepen en lezen

func _op_blad(e: InputEvent, k: Blad) -> void:
	var w := _vinger.wat(e)
	if bezig and _druk.is_empty(): return
	if w == "neer": _druk = {"id": k.id, "p": e.position, "sleept": false}
	elif w == "sleep" and _druk.get("id", "") == k.id:
		if not _druk["sleept"] and absf(e.position.y - (_druk["p"] as Vector2).y) > SLEEP:
			_druk["sleept"] = true
			ooit = true
			k.scale = Vector2(1.03, 1.03)
			k.z_index = 5
			Geluid.speel("blad")
		if _druk["sleept"]:
			k.position.y = clampf(k.position.y + e.position.y - (_druk["p"] as Vector2).y, onder - 10.0, _y(4) + 20.0)
			k.position.x = (size.x - k.size.x) * 0.5 + 6.0
			var nr := clampi(roundi((k.position.y - onder - 7.0) / _hoog()), 0, volgorde.size() - 1)
			if nr != volgorde.find(k.id):
				volgorde.erase(k.id)
				volgorde.insert(nr, k.id)
				Geluid.speel("schuif", -8.0)
				for id: String in _kaarten: _kaarten[id].oud = true      # wat er getypt staat hoort bij de vorige volgorde
				verlegd = true
	elif w == "op" and _druk.get("id", "") == k.id:
		var sleept: bool = _druk["sleept"]
		_druk = {}
		k.scale = Vector2.ONE
		k.z_index = 0
		if sleept: Geluid.speel("plof", -10.0)
		elif k.hapert and k.getypt > 0 and not k.oud and e.position.y > k.size.y * 0.5 and gevallen < LETTERS.size(): _laat_vallen(k)
		else: wil_lezen.emit(k.id)
	k.accept_event()

var verlegd := false                     ## het kind veranderde iets sinds de laatste keer draaien
var ooit := false                        ## het kind heeft al eens een blad versleept: dan hoeft niemand het meer voor te doen

## Een hand doet voor dat je een blad kunt verslepen: het derde gaat een plaats omhoog, en weer terug.
var _doet := -1.0
func doe_voor() -> void:
	if ooit or bezig or Hoofd.rust: return
	_doet = 0.0
	queue_redraw()

## Uit een strook die hapert valt de letter die daar hoort. Hij blijft onderaan liggen.
func _laat_vallen(k: Blad) -> void:
	var z := zesde()
	_val.append({"l": LETTERS[gevallen], "p": k.position + k.plek_van(gevallen), "naar": Vector2(z.end.x - 104.0 + gevallen * 32.0, z.get_center().y + 10.0), "t": 0.0})
	gevallen += 1
	Geluid.speel("plop")
	get_tree().create_timer(0.45).timeout.connect(func() -> void: Geluid.speel("tik", -2.0))
	viel.emit(gevallen)

# ------------------------------------------------------------------ de slinger

func _op_slinger(e: InputEvent) -> void:
	var w := _vinger_s.wat(e)
	if bezig: return
	var c := _slinger.size * 0.5
	if w == "neer": _s_druk = {"h": (e.position - c).angle(), "som": 0.0}
	elif w == "sleep" and not _s_druk.is_empty():
		var h: float = (e.position - c).angle()
		var d := wrapf(h - float(_s_druk["h"]), -PI, PI)
		_s_druk["h"] = h
		_s_druk["som"] += absf(d)
		_zet_hoek(_hoek + d)
		if _s_druk["som"] > TAU * 0.92:
			_s_druk = {}
			draai(false)
	elif w == "op" and not _s_druk.is_empty():
		_s_druk = {}
		draai(true)                                           # getikt, of een half rondje: hij draait zelf verder
	_slinger.accept_event()

func _zet_hoek(h: float) -> void:
	if int(floorf(h / (PI * 0.25))) != int(floorf(_hoek / (PI * 0.25))): Geluid.speel("ratel", -12.0)
	_hoek = h

## Een rondje aan de slinger, en dan typt hij wat er ligt.
func draai(zelf := true) -> void:
	if bezig: return
	bezig = true
	if zelf and not Hoofd.rust:
		var t := create_tween()
		t.tween_method(_zet_hoek, _hoek, _hoek + TAU, 0.3 if Hoofd.vlug else 0.7).set_trans(Tween.TRANS_SINE)
		await t.finished
	for id: String in _kaarten: _kaarten[id].leeg()
	var heel := 0
	for i in volgorde.size():
		if not is_inside_tree(): return
		var k: Blad = _kaarten[volgorde[i]]
		var goed := GOED.find(k.id) == 0 if i == 0 else GOED.find(k.id) == GOED.find(volgorde[i - 1]) + 1
		await k.typ(goed)
		if goed: heel += 1
	verlegd = false
	bezig = false
	gedraaid.emit(heel)

## Alles klopt: een bel, en dan nog een woordje. En dan niets meer.
func bijna() -> void:
	bezig = true
	Geluid.speel("ting")
	for id: String in _kaarten: _kaarten[id].goud = true
	if Hoofd.rust: return
	await get_tree().create_timer(0.7).timeout
	for i in 2:
		_en = i + 1
		Geluid.speel("tik")
		await get_tree().create_timer(0.16).timeout
	for i in 3:                                              # hij draait door, maar er komt niets meer
		var t := create_tween()
		t.tween_method(_zet_hoek, _hoek, _hoek + PI, 0.35)
		await t.finished
	await get_tree().create_timer(0.5).timeout

func wenk_slinger() -> void:
	if Hoofd.rust: return
	var t := create_tween()
	t.tween_method(_zet_hoek, _hoek, _hoek - PI * 0.5, 0.5).set_trans(Tween.TRANS_BACK)
	Geluid.speel("piept", -6.0)
	await t.finished

## Een grote slinger: een wiel met een rode knop, zoals die aan de machine.
func _teken_slinger() -> void:
	var c := _slinger.size * 0.5
	_slinger.draw_circle(c + Vector2(2, 4), 46.0, Color(0.1, 0.06, 0.14, 0.35))
	_slinger.draw_circle(c, 46.0, Color("fff4dc") if not bezig else Color("e8dcc4"))
	_slinger.draw_arc(c, 46.0, 0.0, TAU, 48, Color("3d3245"), 3.0)
	_slinger.draw_arc(c, 38.0, 0.0, TAU, 40, Color("c9b48a"), 2.0)
	var v := Vector2.from_angle(_hoek + PI * 0.5)
	_slinger.draw_line(c, c + v * 32.0, Color("3d3245"), 11.0)
	_slinger.draw_line(c, c + v * 32.0, Color("a7a3b8"), 6.0)
	_slinger.draw_circle(c, 9.0, Color("3d3245"))
	_slinger.draw_circle(c, 6.0, Color("e0b060"))
	_slinger.draw_circle(c + v * 32.0, 13.0, Color("3d3245"))
	_slinger.draw_circle(c + v * 32.0, 10.0, Color("d9534a"))
	_slinger.draw_circle(c + v * 32.0 + Vector2(-3, -3), 3.0, Color("f4a59c"))
	if not bezig and verlegd:                                # er ligt iets anders: draai maar
		var g := fmod(_t, 1.3) / 1.3
		_slinger.draw_arc(c, 46.0 + g * 10.0, 0.0, TAU, 48, Color(1.0, 0.93, 0.6, 1.0 - g), 4.0)

func slinger_vlak() -> Rect2: return _slinger.get_global_rect()
func blad_vlak(id: String) -> Rect2: return _kaarten[id].get_global_rect()

# ------------------------------------------------------------------ een blad

class Blad extends Control:
	var id := ""
	var getypt := 0                      ## zoveel letters van zijn stuk staan er
	var hapert := false
	var oud := false                     ## het hoort bij een vorige volgorde
	var goud := false
	var _tril := 0.0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP
	func _process(delta: float) -> void:
		_tril = maxf(0.0, _tril - delta * 2.5)
		queue_redraw()
	func leeg() -> void:
		getypt = 0
		oud = false
	func typ(goed: bool) -> void:
		hapert = not goed
		var s: String = STUK[id][1 if hapert else 0]
		if Hoofd.rust or not is_inside_tree():
			getypt = s.length()
			return
		var stap := 3 if Hoofd.vlug else 2
		while getypt < s.length() and is_inside_tree():
			getypt = mini(getypt + stap, s.length())
			if s.substr(getypt - stap, stap).contains("-"):
				Geluid.speel("knars", -12.0)
				_tril = 1.0
			elif getypt % 4 < stap: Geluid.speel("tik", -10.0)
			await get_tree().create_timer(0.03).timeout
		if not is_inside_tree(): return
		Geluid.speel("tinkel" if goed else "ritsel", -10.0)
		await get_tree().create_timer(0.08 if Hoofd.vlug else 0.2).timeout
	static var _maat := 0                ## op alle bladen even groot: de grootste letter waarbij het overal past
	static var _maat_van := Vector2.ZERO
	func _letter() -> int:
		if _maat_van == size: return _maat
		_maat_van = size
		_maat = 12
		var b := size.x - _links() - 9.0
		for m in range(21 if size.x > 420.0 else 17, 11, -1): if REGEL.keys().all(func(q: String) -> bool: return _past(REGEL[q], m, b) + _past(STUK[q][0], m, b) <= size.y - 11.0):
			_maat = m
			break
		return _maat
	func _past(t: String, m: int, b: float) -> float: return Stijl.TYP.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, b, m).y
	func _links() -> float: return 50.0
	func _rij() -> float: return 3.0 + _past(REGEL[id], _letter(), size.x - _links() - 9.0)
	## Waar het zoveelste streepje ongeveer staat.
	func plek_van(nr: int) -> Vector2: return Vector2(_links() + 20.0 + nr * 62.0, _rij() + 20.0)
	func _draw() -> void:
		var m := size
		draw_rect(Rect2(Vector2(3, 4), m), Color(0.2, 0.12, 0.1, 0.28))
		draw_rect(Rect2(Vector2.ZERO, m), Color("8d8798") if not goud else Color("d9a441"))
		draw_rect(Rect2(Vector2(2, 2) if not goud else Vector2(3, 3), m - (Vector2(4, 4) if not goud else Vector2(6, 6))), Color("fdfcf5"))
		var h := Platen.portret(str(WIE[id]).get_slice("@", 0), "neutraal", 0, str(WIE[id]).get_slice("@", 1) if str(WIE[id]).contains("@") else "")
		var f := minf(0.46, (m.y - 6.0) / h.maat().y)
		draw_texture_rect_region(h.tex, Rect2(Vector2(5.0, 4.0), Vector2(h.maat().x, h.maat().y * 0.9) * f), Rect2(0, 0, h.maat().x, h.maat().y * 0.9))
		for i in 3: draw_rect(Rect2(m.x - 12.0, m.y * 0.5 - 7.0 + i * 6.0, 7.0, 2.0), Color("b9b3c4"))      # hier pak je hem
		var l := _letter()
		var b := m.x - _links() - 9.0
		draw_multiline_string(Stijl.TYP, Vector2(_links(), 3.0 + Stijl.TYP.get_ascent(l)), REGEL[id], HORIZONTAL_ALIGNMENT_LEFT, b, l, -1, Color("2b2733"))
		if getypt == 0: return
		var y := _rij() + 2.0
		var r := Rect2(_links() - 6.0 + sin(_tril * 40.0) * 2.5 * _tril, y, b + 8.0, m.y - y - 4.0)
		draw_rect(r, Color("f6ead0") if not oud else Color("f3eee2"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 1.5)), Color("d8c49a"))
		draw_multiline_string(Stijl.TYP, r.position + Vector2(6.0, 2.0 + Stijl.TYP.get_ascent(l)), str(STUK[id][1 if hapert else 0]).left(getypt), HORIZONTAL_ALIGNMENT_LEFT, b, l, -1, Color(Color("41357a") if not hapert else Color("8a5a3c"), 1.0 if not oud else 0.45))
