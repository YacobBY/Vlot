# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een zin terug (verhaal 3, hoofdstuk 5). Het briefje moet door de hals van de fles: woorden van meer dan vijf letters blijven steken en vallen eraf, en er passen er hoogstens zes op. Zo schrijft een kind van twaalf vanzelf iets
## dat een kind van zes kan lezen.       var u := await Hoofd.nu.vraag("fles")       u = {"zin": "hoi. wie ben jij?"}
const HOUT := preload("res://beeld/krant/bureau.png")
const KORT := ["hoi", "ik", "was", "erbij", "wie", "ben", "jij", "ook", "zes", "het", "is", "niet", "weg", "de", "pont", "vaart", "weer", "een", "tak", "heb", "boot", "kom", "je", "er", "en", "nat", "brug", "brood", "nog", "waar", "groot", "wat", "zit", "bang", "twee", "wil", "sok", "fles", "water", "eend", "goed", "mooi"]
const LANG := ["burgemeester", "hoogachting", "wisselvallig", "terugreis", "verklaring", "schildpad", "boomstam", "overkant", "vergadering", "kletsnat"]
const MAX := 6
const LETTERS := 5
var _zin: Array = []                     ## gekozen woorden, en "." of "?"
var _nu: Array = []                      ## wat er nu op tafel ligt
var _bladzij := 0
var _vlucht := {}                        ## een woord dat blijft steken
var _rol := 0.0                          ## 0 = open, 1 = opgerold en in de fles
var _t := 0.0
var _melding := ""
var _melding_t := 0.0
var _sluit := false
var _knoppen: Array[Button] = []
var _klaar := Button.new()
var _meer := Button.new()

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for q: Array in [[_klaar, "klaar", "rol het op"], [_meer, "meer", "andere woorden"]]:
		q[0].name = q[1]
		q[0].text = q[2]
		q[0].focus_mode = Control.FOCUS_NONE
		q[0].add_theme_font_size_override("font_size", 18)
		add_child(q[0])
	_meer.theme_type_variation = "Zacht"
	_klaar.pressed.connect(_rol_op)
	_meer.pressed.connect(func() -> void:
		_bladzij += 1
		Geluid.speel("blaadjes", -8.0)
		_deel_uit())
	resized.connect(_leg)
	_deel_uit()

## Achttien korte en vier lange, elke keer andere. Alles heb je in dit spel gelezen.
func _deel_uit() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5 + _bladzij
	var n := 15
	var k: Array = []
	for i in n: k.append(KORT[(_bladzij * n + i) % KORT.size()])
	for i in 3: k.append(LANG[(_bladzij * 3 + i) % LANG.size()])
	for i in range(k.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var h: String = k[i]
		k[i] = k[j]
		k[j] = h
	_nu = k + [".", "?"]
	for b in _knoppen:
		b.name = "_weg"
		b.queue_free()
	_knoppen.clear()
	for w: String in _nu:
		var b := Button.new()
		b.name = "w_" + {".": "punt", "?": "vraag"}.get(w, w)
		b.text = w
		b.focus_mode = Control.FOCUS_NONE
		b.theme_type_variation = "Zacht"
		b.add_theme_font_override("font", Papier.KRANT_VET)
		b.add_theme_font_size_override("font_size", 18 if size.x < 470.0 else 22)
		b.pressed.connect(_kies.bind(w, b))
		add_child(b)
		_knoppen.append(b)
	_leg()

func _strook() -> Rect2:
	var b := minf(size.x - 16.0, 480.0)
	return Rect2((size.x - b) * 0.5, veilig().position.y + 18.0, b, b * 0.15)
func _fles() -> Vector2: return Vector2(size.x * 0.5 - 42.0, _strook().end.y + _s() * 48.0 + 14.0)      # rechts is er plaats voor een woord dat blijft steken
func _s() -> float: return clampf((veilig().size.y - 430.0) / 90.0, 1.2, 1.9) if size.x < 470.0 else 2.4
func _leg() -> void:
	var v := veilig()
	var h := 42.0
	_klaar.size = Vector2(150, 52)
	_klaar.position = Vector2(size.x * 0.5 + 10.0, v.end.y - 60.0)
	_meer.size = Vector2(156, 52)
	_meer.position = Vector2(size.x * 0.5 - 166.0, v.end.y - 60.0)
	_klaar.disabled = _aantal() == 0
	var rijen: Array = [[]]
	var x := 0.0
	for b in _knoppen:
		b.reset_size()
		b.size = Vector2(maxf(40.0, b.get_minimum_size().x), h)
		if x + b.size.x > size.x - 16.0:
			rijen.append([])
			x = 0.0
		rijen[-1].append(b)
		x += b.size.x + 6.0
	var y := _klaar.position.y - rijen.size() * (h + 5.0) - 8.0
	for r: Array in rijen:
		var som := -6.0
		for b: Button in r: som += b.size.x + 6.0
		x = (size.x - som) * 0.5
		for b: Button in r:
			b.position = Vector2(x, y)
			x += b.size.x + 6.0
		y += h + 5.0

func _aantal() -> int: return _zin.filter(func(w: String) -> bool: return not w in [".", "?"]).size()
func zin() -> String:
	var uit := ""
	for w: String in _zin: uit += w if w in [".", "?"] else ("" if uit == "" else " ") + w
	return uit

func _kies(w: String, b: Button) -> void:
	if _rol > 0.0 or not _vlucht.is_empty(): return
	if w in [".", "?"]:
		if _zin.is_empty() or _zin[-1] in [".", "?"]: return
		_zin.append(w)
		Geluid.speel("lood", -6.0)
	elif w.length() > LETTERS:                                    # te lang: hij blijft in de hals steken, en valt eraf
		_vlucht = {"w": w, "van": b.position + b.size * 0.5, "t": 0.0}
		Geluid.speel("zwiep", -6.0)
		_meld("Te lang. Die blijft in de hals steken.", "te_lang")
	elif _aantal() >= MAX:
		Geluid.speel("boing", -8.0)
		_meld("Zes woorden. Meer past er niet op.", "")
	else:
		_zin.append(w)
		Geluid.speel("plak", -4.0)
	_leg()

func _meld(t: String, zin_id: String) -> void:
	_melding = t
	_melding_t = 2.6
	if zin_id != "" and not Staat.weet(zin_id, false):
		Staat.onthoud(zin_id, true)
		Geluid.stem("nl/" + zin_id)

func _gui_input(e: InputEvent) -> void:
	if not is_tik(e) or _rol > 0.0: return
	accept_event()
	if _strook().grow(8.0).has_point(e.position) and not _zin.is_empty():      # een tik op het strookje: het laatste woord gaat er weer af
		_zin.pop_back()
		Geluid.speel("los", -6.0)
		_leg()

func _rol_op() -> void:
	if _aantal() == 0 or _rol > 0.0: return
	for b in _knoppen + [_klaar, _meer]: b.hide()
	Geluid.speel("papier")
	if Hoofd.rust: _rol = 1.0
	else:
		var t := create_tween()
		t.tween_property(self, "_rol", 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
		if not is_inside_tree(): return
		Geluid.speel("klots_1")
		await get_tree().create_timer(1.1).timeout
	if is_inside_tree(): _leg_weg()

func _process(delta: float) -> void:
	_t += delta
	_melding_t -= delta
	if not _vlucht.is_empty():
		_vlucht["t"] += delta
		if _vlucht["t"] > 0.35 and not _vlucht.has("b"):
			_vlucht["b"] = true
			Geluid.speel("boing", -6.0)
		if _vlucht["t"] > 1.3: _vlucht = {}
	queue_redraw()

func _p(n: String, m: Vector2, s: float, extra := Vector2.ZERO) -> void:
	var q := Platen.plaat("bron_fles", n)
	draw_texture_rect_region(q.tex.atlas, Rect2(m + (q.schuif + extra) * s, q.tex.region.size * s), q.tex.region)

func _draw() -> void:
	draw_texture_rect(HOUT, Rect2(Vector2.ZERO, Vector2(size.x, maxf(size.y, size.x * 2.25))), false, Color(0.95, 0.9, 0.9))
	var f := _fles()
	var s := _s()
	var hals := f + Vector2(73, -9) * s
	_p("fles_achter", f, s)
	if _rol >= 0.95: _p("rolletje", f + Vector2(-16, 2) * s, s * 0.9)
	_p("fles_voor", f, s)
	if _rol >= 0.99: _p("kurk", hals + Vector2(6, 0) * s, s)
	var r := _strook()
	if _rol < 0.5:                                                # het strookje, met de woorden erop
		var b := r.size.x * (1.0 - _rol * 1.7)
		var q := Platen.plaat("bron_fles", "strookje")
		draw_texture_rect_region(q.tex.atlas, Rect2(r.position.x + (r.size.x - b) * 0.5, r.position.y, b, r.size.y), q.tex.region)
		var t := zin()
		var fs := 27
		while fs > 11 and Papier.KRANT_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 30.0: fs -= 1
		if _rol < 0.15: draw_string(Papier.KRANT_VET, Vector2(r.get_center().x - Papier.KRANT_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, r.get_center().y + fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("3a2f3c"))
		if _zin.is_empty():
			var u := "Wat schrijf je terug?"
			draw_string(Stijl.LEES, Vector2(r.get_center().x - Stijl.LEES.get_string_size(u, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x * 0.5, r.get_center().y + 7), u, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("9a8570"))
		for i in MAX: draw_rect(Rect2(r.get_center().x + (i - 2.5) * 13.0 - 4.0, r.end.y + 5.0, 8, 4), Color("ffd668") if i < _aantal() else Color(0.1, 0.06, 0.1, 0.45))
	elif _rol < 0.95:                                             # opgerold, en de hals in
		var g := (_rol - 0.5) / 0.45
		_p("rolletje", r.get_center().lerp(hals, minf(1.0, g * 1.4)).lerp(f + Vector2(-16, 2) * s, maxf(0.0, g * 2.0 - 1.0)), s * 0.9)
	if not _vlucht.is_empty():
		var g: float = _vlucht["t"]
		var w: String = _vlucht["w"]
		var b := Papier.KRANT_VET.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 16.0
		var uit := minf(hals.x + b * 0.3, size.x - b * 0.5 - 6.0) - hals.x      # het woord blijft in beeld: van burgemeester stond op een telefoon alleen "burgemees" op het scherm
		var m: Vector2 = (_vlucht["van"] as Vector2).lerp(hals + Vector2(uit, 0), minf(1.0, g / 0.35)) if g < 0.75 else hals + Vector2(uit + (g - 0.75) * 40.0, pow((g - 0.75) * 3.0, 2.0) * 120.0)
		draw_set_transform(m, sin(g * 40.0) * 0.06 if g > 0.35 and g < 0.75 else maxf(0.0, g - 0.75) * 2.0)
		draw_rect(Rect2(-b * 0.5 - 1.5, -15.5, b + 3.0, 31), Color("2a1f2b"))
		draw_rect(Rect2(-b * 0.5, -14, b, 28), Color("f6ecd2"))
		draw_string(Papier.KRANT_VET, Vector2(-b * 0.5 + 8.0, 7), w, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("3a2f3c"))
		draw_set_transform(Vector2.ZERO)
	if _melding_t > 0.0 and _rol == 0.0:
		var fs := 17
		while fs > 11 and Stijl.LEES_VET.get_string_size(_melding, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 40.0: fs -= 1
		var b := Stijl.LEES_VET.get_string_size(_melding, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var q := Rect2((size.x - b) * 0.5 - 12.0, _knoppen[0].position.y - 40.0, b + 24.0, 32.0)
		draw_rect(q, Color("2a1f2b"))
		draw_rect(q.grow(-1.5), Color("fff8e2"))
		draw_string(Stijl.LEES_VET, q.position + Vector2(12, 22), _melding, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a1f2b"))

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({"zin": zin() if _aantal() > 0 else "hoi. ik was erbij."})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"fles": zin(), "rol": _rol}
