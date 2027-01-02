# SPDX-License-Identifier: GPL-3.0-or-later
class_name Blad
extends Control
## Een papier voor je neus: een briefje, een bladzij uit een register, een formulier. `inhoud` is een lijst regels:
##   {"t": "Register van gevonden voorwerpen", "kop": true}    {"t": "Naam:", "vul": "naam"}   stippeltjes waar je iets op kunt leggen of stempelen
##   {"t": "...", "plaatje": "ladder"}   een tekeningetje rechts ernaast
##   {"t": "13 - een sleutel - van:", "vlek": true}            {"t": "...", "klein": true}     {"hok": "paraplu", "t": "{paraplu}"}  een vakje dat aangekruist kan worden
## Een {woord} met een stippellijn werkt zoals op een bord.
var inhoud: Array = []
var stempels := {}                      ## vul -> wat erop gestempeld is
var kruis := {}                         ## hok -> true (aangekruist) of false (doorgestreept)
var open: Array[String] = []
var inkt := 0.0                         ## hoe nat de vlek nog is
var breed := 320.0
var bovenaan := false                   ## bovenin in plaats van onderaan: dan blijf je jezelf zien terwijl je iets doet
var _regels := []                       ## [dict, Zetsel, y]
var _t := 0.0
var _bonk := 0.0
var verder := false                     ## hier hoef je alleen te lezen: rechtsonder knippert waar het verder gaat

func _init() -> void:
	name = "blad"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func toon(l: Array) -> void:
	inhoud = l
	bovenaan = false
	verder = false
	stempels = {}
	kruis = {}
	open.clear()
	show()
	leg()

## Het schuift op zijn plaats: pas roepen als de regie gezegd heeft waar dat is.
func verschijn() -> void:
	Geluid.speel("papier")
	if Hoofd.rust: return
	var naar := position
	position = naar + Vector2(0, 60)
	modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(self, "position", naar, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.15)

func weg() -> void:
	hide()
	inhoud = []

func leg() -> void:
	_regels.clear()
	var y := 18.0
	for d: Dictionary in inhoud:
		var maat := 21 if d.get("kop", false) else 16 if d.get("klein", false) else 19
		if breed > 400.0: maat += 3
		var inspring := 30.0 if d.has("hok") else 0.0
		var z := Zetsel.zet([[str(d.get("t", "")), false]], breed - 36.0 - inspring - (44.0 if d.has("plaatje") else 0.0), maat, d.get("kop", false))
		var eind: float = z.woorden[-1]["x"] + z.woorden[-1]["b"] if not z.woorden.is_empty() else 0.0
		var los := d.has("vul") and breed - (18.0 + inspring + eind + 8.0) - 20.0 < 124.0      # achter de zin past geen stempel meer (een lange naam): dan krijgen de stippeltjes een eigen regel, anders valt het stempel over de naam
		_regels.append([d, z, y, inspring, los])
		y += maxf(z.hoog + (z.rij if los else 0.0), 34.0 if d.has("plaatje") else 0.0) + (8.0 if d.get("kop", false) else 3.0)
		for id: String in z.ids(): if id in open:
			var o := Zetsel.zet(Regels.stukjes(id), breed - 60.0, maat - 2)
			_regels.append([{"uitleg": id}, o, y + 5.0, 18.0])
			y += o.hoog + 14.0
	size = Vector2(breed, y + 16.0)
	queue_redraw()

func tik(p: Vector2) -> String:
	for q: Array in _regels:
		var id: String = q[1].woord_op(p - Vector2(18.0 + q[3], q[2]))
		if id == "" or not Regels.alles()["woorden"].has(id): continue
		if id in open: open.erase(id)
		else:
			if not q[0].has("uitleg"): open.clear()                 # een tegelijk, anders ligt het papier over je heen; wat in een omschrijving zelf staat komt er wel bij
			open.append(id)
		Geluid.speel("papier")
		leg()
		return id
	return ""

## Het vlak van de stippeltjes (of van het hokje), op het scherm.
func vlak(naam: String) -> Rect2:
	for q: Array in _regels:
		if q[0].get("vul", "") == naam:
			var x := _vul_x(q)
			return Rect2(global_position + Vector2(x, q[2] + _vul_y(q) - 3.0), Vector2(maxf(70.0, breed - x - 20.0), 34.0))
		if q[0].get("hok", "") == naam: return Rect2(global_position + Vector2(14, q[2] - 4.0), Vector2(breed - 28.0, 32.0))
		if q[0].get("vlek", false) and naam == "vlek": return Rect2(global_position + Vector2(_vul_x(q) - 4.0, q[2] + _vul_y(q) - 6.0), Vector2(100, 36))
	return Rect2()
## De laatste regel van de zin: daar staan de stippeltjes, of de vlek.
func _vul_y(q: Array) -> float: return (q[1].woorden[-1]["y"] if not q[1].woorden.is_empty() else 0.0) + (q[1].rij if q.size() > 4 and q[4] else 0.0)
func _vul_x(q: Array) -> float:
	if q.size() > 4 and q[4]: return 18.0 + q[3] + 28.0
	var w: Dictionary = q[1].woorden[-1] if not q[1].woorden.is_empty() else {"x": 0.0, "b": 0.0}
	return 18.0 + q[3] + w["x"] + w["b"] + 8.0

func stempel(naam: String, tekst: String) -> void:
	stempels[naam] = tekst
	_bonk = 1.0
	Geluid.speel("stempel_bonk")
	queue_redraw()

func _process(delta: float) -> void:
	if not visible: return
	_t += delta
	_bonk = maxf(0.0, _bonk - delta * 3.0)
	queue_redraw()

func _draw() -> void:
	if inhoud.is_empty(): return
	draw_rect(Rect2(5, 8, size.x, size.y), Color(0.15, 0.1, 0.2, 0.25))
	draw_rect(Rect2(Vector2.ZERO, size), Color("b9a07e"))
	draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), Color("fffaf0"))
	draw_rect(Rect2(2, 2, size.x - 4, 5), Color("d9574c"))
	_teken_verder()
	for q: Array in _regels:
		var d: Dictionary = q[0]
		var z: Zetsel = q[1]
		var op := Vector2(18.0 + q[3], q[2])
		if d.has("uitleg"): draw_rect(Rect2(op - Vector2(8, 4), Vector2(breed - 52.0, z.hoog + 8.0)), Color("f1e6cf"))
		z.teken(self, op, Stijl.INKT, {}, {}, _t)
		if d.has("plaatje"):                                       # een tekeningetje ernaast, voor wie de woorden niet leest
			var q2: Platen.Plaat = Platen.ding("gevonden", str(d["plaatje"]).get_slice("/", 1)) if str(d["plaatje"]).contains("/") else Spullen.plaat(d["plaatje"])
			var s := 34.0 / maxf(q2.maat().x, q2.maat().y)
			draw_texture_rect(q2.tex, Rect2(Vector2(size.x - 52.0, op.y - 6.0), q2.maat() * s), false)
		if d.get("kop", false): draw_rect(Rect2(18, q[2] + z.hoog + 2.0, size.x - 36.0, 1.5), Color("c9b48f"))
		if d.has("vul"):
			var x := _vul_x(q)
			var y := op.y + _vul_y(q) + z.rij - 6.0
			while x < size.x - 20.0:
				draw_rect(Rect2(x, y, 2.5, 2.5), Color("8a7a6a"))
				x += 7.0
			if stempels.has(d["vul"]): _teken_stempel(Vector2(minf(_vul_x(q) + 4.0, size.x - 138.0), op.y + _vul_y(q) + z.rij * 0.5 + (5.0 if q[4] else 0.0)), stempels[d["vul"]], _vul_x(q) + 4.0 > size.x - 138.0)      # past hij niet achter de regel, dan valt hij eroverheen: dun, zodat je de naam eronder nog leest
		if d.get("vlek", false): _teken_vlek(Vector2(_vul_x(q) + 42.0, op.y + _vul_y(q) + z.rij * 0.5 + 1.0))
		if d.has("hok"):
			var r := Rect2(18, op.y + 2.0, 20, 20)
			draw_rect(r, Color("6c5b4c"))
			draw_rect(r.grow(-2.5), Color("fffaf0"))
			if kruis.has(d["hok"]):
				draw_line(r.position + Vector2(3, 3), r.end - Vector2(3, 3), Color("a33226"), 3.5)
				draw_line(r.position + Vector2(17, 3), r.position + Vector2(3, 17), Color("a33226"), 3.5)
				if not kruis[d["hok"]]: draw_line(Vector2(14, r.get_center().y), Vector2(op.x + 110.0, r.get_center().y), Color("a33226"), 3.0)

func _teken_verder() -> void:
	if not verder or fmod(_t, 0.9) > 0.55: return
	var c := size - Vector2(20, 16)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -5), c + Vector2(7, -5), c + Vector2(0, 5)]), Color("c05a2a"))

func _teken_stempel(p: Vector2, tekst: String, dun := false) -> void:
	var b := Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_set_transform(p, -0.05, Vector2.ONE * (1.0 + _bonk * 0.35))
	draw_rect(Rect2(-2, -15, b + 12, 30), Color("b8322a", 0.5 if dun else 0.9), false, 3.0)
	draw_string(Stijl.KNOP, Vector2(4, 7), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("b8322a", 0.42 if dun else 1.0))
	draw_set_transform(Vector2.ZERO)

## Een dikke inktvlek, met spetters.
func _teken_vlek(c: Vector2) -> void:
	var k := Color("23233a")
	for q: Array in [[-26, 1, 11], [-12, -3, 14], [4, 2, 15], [20, -2, 12], [32, 3, 8], [-36, -6, 4], [41, -8, 3], [10, -15, 4], [-8, 16, 4], [27, 13, 3]]: draw_circle(c + Vector2(q[0], q[1]), q[2], k)
	draw_circle(c + Vector2(-8, -7), 3.0, Color("6a6a8c"))
	draw_circle(c + Vector2(8, -4), 2.0, Color("6a6a8c"))
