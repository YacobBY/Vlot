# SPDX-License-Identifier: GPL-3.0-or-later
extends "../gedeeld/spelbasis.gd"
## Dubbelzin: een zin die twee dingen kan betekenen. Je geeft het ding aan een van de twee, en ziet wat de zin dan zegt; daar komt een foto van. Zijn er twee foto's, dan is het allebei waar.
##   zinnen.gd   de zinnen, en wat ze betekenen. Na de laatste bouw je er zelf een: tik op een woord, en er staat een ander.
const Zinnen := preload("zinnen.gd")
const Hoekman := preload("../gedeeld/puntkomma.gd")
const Plek := preload("../gedeeld/plek.gd")
const PLEK := [82.0, 188.0]
const GROND := 394.0

var bord := ZinBord.new()
var plek := Plek.new("rechtstraat", 70.0)
var hoek := Hoekman.new()
var lijst := Control.new()                 ## de twee foto's
var wie: Array = [null, null]
var ding: Sprite2D
var nr := 0
var z: Array = []                          ## de zin die er nu staat
var eigen := ["reiger", "kietelde", "raaf", "taart"]
var fotos: Array = [null, null]
var bij := -1                              ## bij wie het ding nu is
var bezig := false
var _extra: Array = []                     ## ladder of badkuip
var _sleept := false
var _waar := Vector2(135, 410)
var _beurt := 0
var _flits := 0.0
var _vorige: Button
var _volgende: Button
var _nummer := Label.new()
var _hints := 0
var _opdracht := -1                        ## om de drie zinnen beschrijft Puntkomma een van de twee foto's, en maak jij die eerst
var _stempel := 0.0                        ## s sinds de stempel op de foto's kwam; 0 = nog niet
var _niets := 0.0
var _stilte := 0.0

func bouw(g: Dictionary) -> void:
	nr = int(g.get("zin", 0))
	plek.leg(kunst, 0)
	for q: Array in [["gras", 1], ["boom", 2], ["tram", 2], ["snackbar", 2], ["scherm", 3], ["lantaarn", 3], ["toonbank", 4], ["friet", 5], ["hekje", 6]]: plek.zet(kunst, q[0], q[1])
	bord.name = "bord"
	bord.rand = Color("5d9e8d")
	bord.getikt.connect(_op_bord)
	paneel.add_child(bord)
	lijst.gui_input.connect(_op_foto)
	lijst.draw.connect(_teken_fotos)
	hoek.getikt.connect(_hint)
	_nummer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nummer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nummer.add_theme_font_size_override("font_size", 16)
	_nummer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paneel.add_child(_nummer)
	paneel.add_child(lijst)
	laag.add_child(hoek)
	_vorige = knop("vorige", func() -> void: _naar(nr - 1))
	_vorige.draw.connect(func() -> void: pijl(_vorige, -1))
	_volgende = knop("volgende", func() -> void: _naar(nr + 1))
	_volgende.draw.connect(func() -> void: pijl(_volgende, 1))
	_zet_zin()

func zelf() -> bool: return nr >= Zinnen.LIJST.size()
func _naar(n: int) -> void:
	if n < 0 or n > Zinnen.LIJST.size(): return
	nr = n
	Geluid.speel("papier", -4.0)
	_zet_zin()
	leg()

func _zet_zin() -> void:
	_beurt += 1
	_hints = 0
	_opdracht = -1
	_stempel = 0.0
	_vorige.visible = nr > 0
	_volgende.visible = not zelf()
	_nummer.text = "%d / %d" % [nr + 1, Zinnen.LIJST.size() + 1]
	bezig = false
	bij = -1
	fotos = [null, null]
	stil()
	z = eigen if zelf() else Zinnen.LIJST[nr]["z"]
	if zelf():
		bord.zet([{"t": "De"}, {"t": z[0], "id": "0"}, {"t": z[1], "id": "1"}, {"t": "de"}, {"t": z[2], "id": "2"}, {"t": Zinnen.STAART[z[3]]["t"] + ".", "id": "3"}])
		hoek.zeg("Nu maakt u er zelf een. Tik op een woord met stippeltjes, dan komt er een ander.")
	else:
		bord.zet([{"t": Zinnen.zin(z)}])
		if nr % 3 == 2: _opdracht = (nr / 3 + 1) % 2
		hoek.zeg(Zinnen.LIJST[nr]["vraag"] if _opdracht < 0 else "Maak eerst deze foto eens: %s" % Zinnen.LIJST[nr]["uit"][_opdracht])
	_zet_op()
	lijst.queue_redraw()

## Wie op Puntkomma tikt krijgt een duwtje.
func _hint() -> void:
	_niets = 0.0
	if bezig: return
	_hints += 1
	var st: String = Zinnen.STAART[z[3]]["t"]
	if fotos[0] != null and fotos[1] != null: hoek.zeg("Een zin die twee dingen zegt; dat is net iets voor mij.")
	elif _hints % 2 == 1: hoek.zeg("Lees de zin nog eens. Bij wie hoort het stukje: %s?" % st)
	else: hoek.zeg("Tik op iemand, of sleep het naar hem toe. Het is allebei goed.")

## Een tik op een foto: wat was hier ook weer te zien? Op een lege: die moet nog komen.
func _op_foto(e: InputEvent) -> void:
	if not is_tik(e): return
	var i := int(e.position.x > lijst.size.x * 0.5)
	_niets = 0.0
	if fotos[i] != null:
		Geluid.speel("papier", -6.0)
		_flits = 0.6
		if not bezig: hoek.zeg(Zinnen.uitleg(z, i, [] if zelf() else Zinnen.LIJST[nr]["uit"]))
	elif not bezig:
		Geluid.toon("plop", 2, -12.0)
		hoek.zeg("Hier is nog plaats voor een foto. %s" % _geef_aan(i))

func _geef_aan(i: int) -> String: return str(Zinnen.STAART[z[3]]["anders"]) % z[i * 2]

## Een tik op het ding zelf: ze willen het allebei wel.
func _vraag_wie() -> void:
	_niets = 0.0
	Geluid.toon("plop", 4, -8.0)
	for p: Node2D in wie:
		p.spring(7.0)
		p.doe("wuif", 1100)
	hoek.zeg("Bij wie hoort dat? Tik op de %s of op de %s." % [z[0], z[2]])

## Iedereen weer op zijn plaats, en het ding los in het midden.
func _zet_op() -> void:
	for i in 2:
		if wie[i] != null: wie[i].queue_free()
		wie[i] = Pop.maak(Zinnen.WIE[z[i * 2]], Vector2(PLEK[i], GROND), 0 if i == 0 else 3)
		kunst.add_child(wie[i])
	for e in _extra: e.queue_free()
	_extra.clear()
	if ding != null: ding.queue_free()
	ding = plaatje(Zinnen.STAART[z[3]]["ding"])
	ding.z_index = 600
	kunst.add_child(ding)
	_waar = Vector2(135, 412)
	bij = -1

# ------------------------------------------------------------------ het ding geven

func _gui_input(e: InputEvent) -> void:
	if bezig:
		if is_tik(e): _verder = true               # wie ongeduldig is hoeft niet te wachten op de foto
		return
	if is_tik(e):
		_niets = 0.0
		var p := naar_kunst(e.position)
		if bij < 0 and p.distance_to(_waar + Vector2(0, -12)) < 34.0:
			_sleept = true
			Geluid.speel("blad", -6.0)
			accept_event()
			return
		for i in 2: if wie[i].vlak().grow(8.0).has_point(p):
			geef(i)
			return
		super(e)

func _input(e: InputEvent) -> void:
	if not _sleept: return
	if e is InputEventMouseMotion or e is InputEventScreenDrag: _waar = naar_kunst(e.position) + Vector2(0, 2)
	elif (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed:
		_sleept = false
		var x := naar_kunst(e.position).x
		for i in 2: if absf(x - PLEK[i]) < 44.0:
			geef(i)
			return
		_waar = Vector2(135, 412)
		_vraag_wie()

## Het ding hoort bij de eerste of de tweede: dan gebeurt wat de zin zegt, en er komt een foto van.
func geef(kant: int) -> void:
	if bezig: return
	bezig = true
	_sleept = false
	var n := _beurt
	if bij >= 0: _zet_op()
	bij = kant
	var st: Dictionary = Zinnen.STAART[z[3]]
	var p: Node2D = wie[kant]
	Geluid.speel("vondst", -6.0)
	match st["waar"]:
		"op", "in":
			ding.visible = false
			var s := plaatje(st["ding"], Vector2(p.position.x + (2 if kant == 0 else -2), GROND + 3))
			s.z_index = int(GROND) + (2 if st["waar"] == "in" else -2)
			if st["waar"] == "op":
				s.scale = Vector2(1.3, 1.3)
				p.schaduw = false
				p.hoog = 30.0
			kunst.add_child(s)
			_extra.append(s)
			if st["waar"] == "in": p.position.y -= 6.0
		_:
			ding.visible = false
			p.zet_op(st["ding"], st["waar"])
	p.spring(6.0) if st["waar"] != "op" else p.doe("blij", 600)
	_doe()
	if _opdracht >= 0 and kant != _opdracht and fotos[kant] == null: hoek.zeg("Dat staat er ook! Ik bedoelde alleen de andere foto.")
	else: hoek.zeg(Zinnen.uitleg(z, kant, [] if zelf() else Zinnen.LIJST[nr]["uit"]))
	_opdracht = -1
	await wacht(2.4)
	if n != _beurt or not is_inside_tree(): return
	await _foto(kant)
	if n != _beurt or not is_inside_tree(): return
	bezig = false
	if fotos[0] != null and fotos[1] != null:
		await wacht(1.0)
		if n != _beurt or not is_inside_tree(): return
		hoek.zeg("Het staat er allebei. En het is ook nog eens dezelfde zin.")
		if _stempel <= 0.0:
			_stempel = 0.001
			Geluid.speel("stempel_bonk")
			Geluid.speel("gelukt", -4.0)
		if zelf(): _raaf_leest(n)
		else: _ruzie(n)
	else:
		await wacht(2.2)
		if n != _beurt or not is_inside_tree() or bezig: return
		_zet_op()
		hoek.zeg("Kan het ook anders? %s" % _geef_aan(1 - kant))

## Allebei waar: daar zijn ze het alleen zelf niet over eens.
const RUZIE := [["Van mij!", "Nee, van mij!"], ["Het staat er. Ik was het.", "Ik ook. Dat staat er ook."], ["Zie je wel?", "Wat zie ik wel?"], ["Wij hebben allebei gelijk.", "Dat vind ik ook. Maar ik iets meer."]]
func _ruzie(n: int) -> void:
	var r: Array = RUZIE[nr % RUZIE.size()]
	for i in 2:
		await wacht(1.8 if i == 0 else Ballon.duur(r[0]))
		if n != _beurt or bezig or not is_inside_tree() or not is_instance_valid(wie[i]): return
		wie[i].spring(8.0)
		zeg(wie[i], r[i], 18, 200.0)
	await wacht(Ballon.duur(r[1]))
	if n == _beurt and not bezig and is_inside_tree(): hoek.zeg("Nog zo'n zin? Tik op de pijl." if not zelf() else "Maakt u er nog een?")

## Je eigen zin is voor Raaf: hij komt hem lezen, en weet het ook niet.
const RAAF_ZEGT := ["Ik las hem eerst verkeerd om. Of juist niet. Knap gemaakt.", "Twee keer waar met maar een zin. Mag ik deze lenen?", "Hier kom zelfs ik niet uit. En ik lees alles.", "Ha! Zo een wilde ik altijd al op een bord hangen."]
func _raaf_leest(n: int) -> void:
	var r: Node2D = Pop.maak("raaf", Vector2(300, 416), 3)
	kunst.add_child(r)
	_extra.append(r)
	await r.ga(Vector2(236, 416), 1.3)
	if n != _beurt or not is_instance_valid(r): return
	r.houding = "leest"
	await wacht(1.3)
	if n != _beurt or not is_instance_valid(r): return
	r.houding = "rust"
	zeg(r, RAAF_ZEGT[randi() % RAAF_ZEGT.size()], 18, 220.0)

## Wat de eerste met de tweede doet.
func _doe() -> void:
	var a: Node2D = wie[0]
	var b: Node2D = wie[1]
	match z[1]:
		"zag":
			a.houding = "kijk"
			b.houding = "rust"
		"tekende":
			a.houding = "wijs"
			if a.draagt("hand") == "": a.zet_op("kwast", "hand")
		"volgde":
			b.kijkt = 0
			if Zinnen.STAART[z[3]]["waar"] in ["op", "in"]: a.houding = "wijs"
			else:
				a.ga(a.position + Vector2(26, 0), 0.35)
				b.ga(b.position + Vector2(24, 0), 0.35)
		"riep":
			a.houding = "wuif"
			zeg(a, "Joehoe!", 18, 200.0)
			b.houding = "schrik"
		"kietelde":
			a.houding = "wijs"
			b.houding = "juich"
			zeg(b, "Hihihi! Hou op!", 18, 200.0)
		"vergat":
			a.kijkt = 3
			a.houding = "rust"
			b.houding = "sip"
		"redde":
			a.houding = "juich"
			b.houding = "blij"

func _foto(kant: int) -> void:
	stil()
	if Hoofd.rust or DisplayServer.get_name() == "headless":
		fotos[kant] = PlaceholderTexture2D.new()
		lijst.queue_redraw()
		await get_tree().process_frame
		return
	for p: Node2D in wie: p._beeld(p._naam)
	await RenderingServer.frame_post_draw
	if not is_inside_tree(): return
	var beeld_ := get_viewport().get_texture().get_image()
	if beeld_ != null and not beeld_.is_empty():
		var t_ := get_viewport().get_screen_transform()
		var midden: float = clampf((wie[0].position.x + wie[1].position.x) * 0.5, 91.0, 179.0)      # dichtbij: het gaat om die twee
		var boven := naar_scherm(Vector2(midden - 91.0, 300))
		var onder := naar_scherm(Vector2(midden + 91.0, 404))
		var r: Rect2 = t_ * Rect2(boven, onder - boven)
		beeld_ = beeld_.get_region(Rect2i(r).intersection(Rect2i(Vector2i.ZERO, beeld_.get_size())))
		fotos[kant] = ImageTexture.create_from_image(beeld_)
	else: fotos[kant] = PlaceholderTexture2D.new()
	_flits = 1.0
	Geluid.speel("camera" if Geluid.bestaat("camera") else "klik")
	lijst.queue_redraw()

func _op_bord(id: String) -> void:
	if not zelf(): return
	var i := int(id)
	var l: Array = [Zinnen.WIE.keys(), Zinnen.DOET, Zinnen.WIE.keys(), Zinnen.STAART.keys()][i]
	for keer in 3:
		eigen[i] = l[(l.find(eigen[i]) + 1) % l.size()]
		if eigen[0] != eigen[2]: break
	Geluid.speel("papier", -6.0)
	_zet_zin()
	leg()

func _process(delta: float) -> void:
	super(delta)
	_niets += delta
	if ding != null and ding.visible:
		var d := 0.0 if _sleept else absf(sin(t * 2.6)) * 4.0
		ding.position = _waar + Vector2(0, -d)
		ding.scale = Vector2.ONE * (1.25 if _sleept else 1.0)
		if not _sleept and not bezig and _niets > 7.0: ding.position.x += sin(t * 14.0) * 1.5
	if _flits > 0.0:
		_flits = maxf(0.0, _flits - delta * 2.6)
		lijst.queue_redraw()
		queue_redraw()
	if _stempel > 0.0 and _stempel < 1.0:
		_stempel += delta
		lijst.queue_redraw()
	_volgende.pivot_offset = _volgende.size * 0.5                 # allebei gezien: de pijl naar de volgende klopt
	_volgende.scale = Vector2.ONE * (1.0 + 0.08 * absf(sin(t * 3.0)) * float(fotos[0] != null and fotos[1] != null and not bezig))
	if _niets > 22.0 and not bezig and fotos[1] == null and fotos[0] == null: _hint()

func leg() -> void:
	var v := veilig()
	var b := minf(v.size.x - 16.0, 560.0)
	var x0 := (size.x - b) * 0.5
	var onder := v.end.y - 58.0
	for q: Array in [[_terug, x0, 52.0], [_vorige, x0 + b - 150.0, 48.0], [_nummer, x0 + b - 100.0, 50.0], [_volgende, x0 + b - 48.0, 48.0]]:
		q[0].position = Vector2(q[1], onder + 4.0)
		q[0].size = Vector2(q[2], 50)
	var lb := minf(b, 430.0)                                      # op een tablet blijft er zo genoeg straat over
	var fh := roundf((lb * 0.5 - 18.0) * 104.0 / 182.0) + 14.0 + ONDER
	lijst.position = Vector2((size.x - lb) * 0.5, onder - fh - 2.0)
	lijst.size = Vector2(lb, fh)
	bord.maat = 23 if size.x < 430.0 else 27
	var bh := maxf(70.0, bord.hoogte(b))
	bord.size = Vector2(b, bh)
	bord.position = Vector2(x0, lijst.position.y - bh - 10.0)
	bord._leg()
	hoek.position = v.position + Vector2(8, 8)
	hoek.size = Vector2(v.size.x - 16.0, 66.0)
	zet_toneel(0.0, bord.position.y + 10.0, 430.0)
	lijst.queue_redraw()
	queue_redraw()

const ONDER := 36.0                        ## hoogte van het onderschrift
func _teken_fotos() -> void:
	_teken_kaarten()
	if _stempel <= 0.0: return                                  # de stempel staat over allebei de foto's heen
	var c := Vector2(lijst.size.x * 0.5, (lijst.size.y - ONDER) * 0.5 + 4.0)
	var br := Stijl.KNOP.get_string_size("ALLEBEI WAAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 24.0
	lijst.draw_set_transform(c, -0.09, Vector2.ONE * maxf(1.0, 2.2 - _stempel * 9.0))
	var rood := Color(0.70, 0.14, 0.24, clampf(_stempel * 8.0, 0.0, 0.95))
	lijst.draw_rect(Rect2(-br * 0.5, -18, br, 36), Color(1.0, 0.98, 0.94, 0.95))
	lijst.draw_rect(Rect2(-br * 0.5, -18, br, 36), rood, false, 3.0)
	lijst.draw_string(Stijl.KNOP, Vector2(-br * 0.5, 8), "ALLEBEI WAAR", HORIZONTAL_ALIGNMENT_CENTER, br, 22, rood)
	lijst.draw_set_transform(Vector2.ZERO)

func _teken_kaarten() -> void:
	for i in 2:
		var r := Rect2(i * (lijst.size.x * 0.5 + 4.0), 0, lijst.size.x * 0.5 - 4.0, lijst.size.y)
		if fotos[i] == null:                                    # nog leeg: een stippellijn
			lijst.draw_rect(r, Color("e6d8c4"))
			for k in int(r.size.x / 10.0): for y: float in [r.position.y + 1.0, r.end.y - 3.0]: lijst.draw_rect(Rect2(r.position.x + 3.0 + k * 10.0, y, 6, 2), Color(Stijl.RAND, 0.6))
			for k in int(r.size.y / 10.0): for x: float in [r.position.x + 1.0, r.end.x - 3.0]: lijst.draw_rect(Rect2(x, r.position.y + 3.0 + k * 10.0, 2, 6), Color(Stijl.RAND, 0.6))
			lijst.draw_string(Stijl.KNOP, Vector2(r.position.x, r.get_center().y + 11.0), "?", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 32, Color(Stijl.RAND, 0.5))
			continue
		lijst.draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0.24, 0.2, 0.36, 0.25))
		lijst.draw_rect(r, Stijl.RAND)
		lijst.draw_rect(r.grow(-2.0), Stijl.PAPIER)
		var w := Rect2(r.position + Vector2(7, 7), r.size - Vector2(14, 14.0 + ONDER - 4.0))
		var tekst := Zinnen.onder(z, i)
		var m := 15
		while m > 12 and Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 12.0, m).y > ONDER: m -= 1
		var hoog := Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 12.0, m).y
		lijst.draw_multiline_string(Stijl.LEES, Vector2(r.position.x + 6.0, w.end.y + 1.0 + (ONDER - hoog) * 0.5 + m * 0.86), tekst, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 12.0, m, -1, Stijl.INKT)
		if not fotos[i] is PlaceholderTexture2D: lijst.draw_texture_rect(fotos[i], w, false)
		if _flits > 0.0 and i == bij: lijst.draw_rect(w, Color(1, 1, 1, _flits))

func tik_ding(p: Vector2) -> bool: return plek.tik(p)
func stand() -> Dictionary: return {"spel": "dubbelzin", "zin": nr, "bij": bij, "bezig": bezig, "fotos": [fotos[0] != null, fotos[1] != null]}
func vlakken() -> Dictionary:
	var uit := {}
	for i in 2: if wie[i] != null:
		var v: Rect2 = wie[i].vlak()
		uit["wie%d" % i] = Rect2(naar_scherm(v.position), v.size * f)
	if ding != null and ding.visible: uit["ding"] = Rect2(naar_scherm(_waar + Vector2(-12, -24)), Vector2(24, 24) * f)
	for id: String in ["0", "1", "2", "3"]: if zelf() and bord.stuk(id).size.x > 0.0: uit["stuk" + id] = Rect2(bord.global_position + bord.stuk(id).position, bord.stuk(id).size)
	return uit
func _draw() -> void:
	super()
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, size.y), Color("efe3d2"))
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, 3), Stijl.RAND)
