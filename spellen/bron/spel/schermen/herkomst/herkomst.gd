# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Naast elkaar leggen (verhaal 3, hoofdstuk 3). Boven ligt de valse krant, in regels; eronder de regels uit jouw oude kranten. Sleep een regel naar waar hij vandaan komt: dan klikt hij vast, en het woord dat anders is
## wordt rood. Als alles vastligt is de valse krant leeg: er staat geen woord in dat niet van jou is.
##   await Hoofd.nu.vraag("herkomst", {"kop": "Beest in gracht!", "dag": "donderdag"})
const HOUT := preload("res://beeld/krant/bureau.png")
var _rijen: Array = []                   ## [vals, toen, [rode woorden]]
var _onder: Array = []                   ## de volgorde van de oude regels
var _vast := {}                          ## rij -> hoe ver hij vastgeklikt is, 0 tot 1
var _sleept := -1
var _vinger := Vector2.ZERO
var _begin := Vector2.ZERO
var _gekozen := -1
var _terug := {}                         ## een regel die terugveert
var _t := 0.0
var _stil := 0.0
var _hint := 0
var _klaar := false
var _sluit := false
var _enzo := EnzoZegt.new()
var _weg := Button.new()

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var kop := str(g.get("kop", "Beest in gracht!"))
	_rijen = [["vandaag - " + kop, str(g.get("dag", "donderdag")) + " - " + kop, ["vandaag"]], ["Reiger bleef vier dagen aan wal", "Otter bleef vier dagen aan wal", ["Reiger"]], ["haalde zelf de burgemeester uit de gracht", "haalde zelf de boomstam uit de gracht", ["burgemeester"]],
		["Zeehond stond al klaar met brood", "De bakker stond al klaar met brood", ["Zeehond"]], ["Weer blijft wisselvallig", "Weer blijft wisselvallig", []], ["Vergadering verplaatst naar dinsdag", "Vergadering verplaatst naar donderdag", ["dinsdag"]], ["Lantaarn op de brug gemaakt", "Lantaarn op de kade gemaakt", ["brug"]]]
	_onder = [3, 5, 0, 6, 1, 4, 2]
	_weg.name = "weg"
	_weg.text = "verder"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_leg_weg)
	_weg.hide()
	add_child(_weg)
	add_child(_enzo)
	_enzo.alleen_even = true                                      # de regels lopen door tot de rand
	resized.connect(_leg)
	_leg()

func _b() -> float: return minf(size.x - 16.0, 540.0)
func _blad() -> Rect2:
	var v := veilig()
	return Rect2((size.x - _b()) * 0.5, v.position.y + 8.0, _b(), v.size.y * 0.40)
func _rijhoog() -> float: return (_blad().size.y - 34.0) / 7.0
func _boven(i: int) -> Rect2: return Rect2(_blad().position + Vector2(10, 30 + i * _rijhoog()), Vector2(_b() - 20.0, _rijhoog() - 3.0))
func _ondertop() -> float: return _blad().end.y + 12.0
func _onderhoog() -> float: return (veilig().end.y - _ondertop() - 6.0) / 7.0
func _plek(i: int) -> Rect2: return Rect2((size.x - _b()) * 0.5, _ondertop() + _onder.find(i) * _onderhoog(), _b(), _onderhoog() - 3.0)

func _leg() -> void:
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, _blad().end.y - 66.0)
	_enzo.leg(Vector2(size.x - 36.0, _blad().end.y - 82.0), Rect2(10.0, _blad().position.y + 8.0, size.x - 84.0, 96.0))

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _klaar: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_enzo.verder()
		_stil = 0.0
		if e.pressed:
			_begin = e.position
			_vinger = e.position
			for i in 7: if not _vast.has(i) and _boven(i).grow(1.0).has_point(e.position): _sleept = i
			if _sleept < 0 and _gekozen >= 0:
				for i in 7: if _plek(i).has_point(e.position): _probeer(_gekozen, i, _boven(_gekozen).get_center())
			if _sleept >= 0: Geluid.speel("ritsel", -10.0)
			return
		if _sleept < 0: return
		var n := _sleept
		_sleept = -1
		if e.position.distance_to(_begin) < 9.0:
			_gekozen = n if _gekozen != n else -1                 # tikken mag ook: eerst deze, dan waar hij vandaan komt
			return
		var raak := -1
		for i in 7: if _plek(i).grow(3.0).has_point(e.position - Vector2(0, 14)) or _plek(i).has_point(e.position): raak = i
		_probeer(n, raak, e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept >= 0: _vinger = e.position

func _probeer(n: int, i: int, van: Vector2) -> void:
	_gekozen = -1
	if i != n:
		_terug = {"n": n, "van": van, "t": 0.0}
		Geluid.speel("los", -10.0)
		return
	_vast[n] = 0.0
	_hint = 0
	Geluid.speel("klik", -2.0)
	if Hoofd.rust: _vast[n] = 1.0
	else: create_tween().tween_method(func(g: float) -> void: _vast[n] = g, 0.0, 1.0, 0.5)
	if _vast.size() == 7: _af()

func _af() -> void:
	_klaar = true
	Geluid.speel("vondst", -4.0)
	await get_tree().create_timer(1.2 if not Hoofd.rust else 0.01).timeout
	if is_inside_tree(): _weg.show()

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	if not _terug.is_empty():
		_terug["t"] += delta * 5.0
		if _terug["t"] >= 1.0: _terug = {}
	if not _klaar and _stil > 9.0 and _hint == 0:
		_hint = 1
		if not _vast.has(1): _enzo.zeg("ken_ik")
	queue_redraw()

func _regel(t: String, soort: String, p: Vector2, b: float, rood: Array = [], sterk := 0.0, fs_ := 17.0) -> void:
	var fs := fs_
	while fs > 9.0 and Papier.breed(soort, t, fs) > b: fs -= 0.5
	var x := p.x
	for w in t.split(" "):
		var k: Color = Papier.van(soort)["inkt"]
		if w in rood: k = k.lerp(Color("c8362c"), sterk)
		Papier.schrijf(self, soort, w, Vector2(x, p.y), fs, k)
		if w in rood and sterk > 0.5: draw_rect(Rect2(x - 1.0, p.y + 3.0, Papier.breed(soort, w, fs) + 2.0, 1.6), Color("c8362c", sterk))
		x += Papier.breed(soort, w + " ", fs)

func _draw() -> void:
	draw_texture_rect(HOUT, Rect2(Vector2.ZERO, Vector2(size.x, maxf(size.y, size.x * 2.25))), false, Color(0.82, 0.8, 0.95))
	var bl := _blad()
	draw_rect(Rect2(bl.position + Vector2(3, 5), bl.size), Color(0.08, 0.05, 0.1, 0.4))
	draw_colored_polygon(Papier.schuif(Papier.rand(bl.size, 61, 1, 30.0), bl.position), Papier.van("vals")["papier"])
	draw_string(Papier.KOP, bl.position + Vector2(12, 24), "De Bron", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Papier.van("vals")["inkt"])
	draw_string(Papier.KRANT, bl.position + Vector2(bl.size.x - 70, 22), "vandaag", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Papier.van("vals")["inkt"])
	draw_rect(Rect2(bl.position + Vector2(10, 28), Vector2(bl.size.x - 20, 1.5)), Papier.van("vals")["inkt"])
	var h := _rijhoog()
	for i in 7:
		var r := _boven(i)
		if _vast.has(i):                                          # hier zat hij: een gat
			draw_rect(r.grow_individual(0, -2, 0, -1), Color("4a3330"))
			draw_rect(Rect2(r.position.x, r.position.y + 2, r.size.x, 2), Color("2a1c22"))
			continue
		if _sleept == i and _vinger.distance_to(_begin) > 8.0 or not _terug.is_empty() and _terug["n"] == i:
			draw_rect(r, Color("4a3330", 0.35))
			continue
		var duw := 4.0 * absf(sin(_stil * 5.0)) if i == 0 and _stil > 5.0 and _vast.is_empty() else 0.0      # een regel schuift een stukje naar beneden
		if _gekozen == i: draw_rect(r.grow(1.0), Color("ffe08a"))
		_regel(_rijen[i][0], "vals", r.position + Vector2(8, h * 0.64 + duw), r.size.x - 16.0)
		draw_rect(Rect2(r.position.x, r.end.y, r.size.x, 1), Color(0.1, 0.2, 0.16, 0.15))
	if _klaar:
		var t := "Er staat geen woord in dat niet van jou is."
		var fs := 18
		while fs > 11 and Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 50.0: fs -= 1
		var b := Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var m := Rect2((size.x - b) * 0.5 - 12.0, bl.position.y + bl.size.y * 0.34, b + 24.0, 36.0)
		draw_rect(m, Color("2a1f2b"))
		draw_rect(m.grow(-1.5), Color("fff8e2"))
		draw_string(Stijl.LEES_VET, m.position + Vector2(12, 24), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a1f2b"))
	for i in 7:
		var r := _plek(i)
		var oh := r.size.y
		draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0.08, 0.05, 0.1, 0.35))
		draw_rect(r, Color("f2e6c6"))
		draw_rect(Rect2(r.position, Vector2(4, oh)), Color("b98a5a"))
		if (_sleept >= 0 and (r.has_point(_vinger) or r.has_point(_vinger - Vector2(0, 14)))) or _gekozen >= 0 and not _vast.has(i): draw_rect(r.grow(1.0), Color("ffd668"), false, 2.0)
		if _vast.has(i):
			var g: float = _vast[i]
			_regel(_rijen[i][1], "krant", r.position + Vector2(12, oh * lerpf(0.62, 0.92, g)), r.size.x - 22.0, [], 0.0, lerpf(17.0, 15.0, g))
			draw_rect(Rect2(r.position + Vector2(8, 2), Vector2(r.size.x - 14, oh * 0.5)), Color(Papier.van("vals")["papier"], g))
			_regel(_rijen[i][0], "vals", r.position + Vector2(12, oh * 0.41), r.size.x - 22.0, _rijen[i][2], g, 15.5)
		else: _regel(_rijen[i][1], "krant", r.position + Vector2(12, oh * 0.62), r.size.x - 22.0)
	if _sleept >= 0 and _vinger.distance_to(_begin) > 8.0: _los(_sleept, _vinger - Vector2(0, 14))
	if not _terug.is_empty(): _los(_terug["n"], (_terug["van"] as Vector2).lerp(_boven(_terug["n"]).get_center(), _terug["t"]))

func _los(i: int, m: Vector2) -> void:
	var r := _boven(i)
	var q := Rect2(m - r.size * 0.5, r.size)
	q.position.x = clampf(q.position.x, -r.size.x * 0.3, size.x - r.size.x * 0.7)
	draw_rect(Rect2(q.position + Vector2(4, 8), q.size), Color(0.08, 0.05, 0.1, 0.35))
	draw_rect(q.grow(1.0), Color("2a1f2b"))
	draw_rect(q, Papier.van("vals")["papier"].lightened(0.2))
	_regel(_rijen[i][0], "vals", q.position + Vector2(8, _rijhoog() * 0.64), q.size.x - 16.0)

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	klaar.emit({})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"herkomst": _vast.size(), "af": _klaar}
func vlakken() -> Dictionary:
	var uit := {}
	for i in 7:
		if not _vast.has(i): uit["vals:%d" % i] = Rect2(_boven(i).get_center() - Vector2(8, 5), Vector2(16, 10))
		uit["toen:%d" % i] = Rect2(_plek(i).get_center() - Vector2(8, 5), Vector2(16, 10))
	return uit
