# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De rivier waar je over vaart: stukken van 430 x 430 die aan elkaar gelegd worden terwijl je vaart, en de boot. Hij weet niets van de regels: het scherm zegt welke kant het op gaat.
##   r.begin(boot)      r.leg_bij("links", "vaart_land")      await r.vaar_tot("sluis")      await r.door()      await r.vaar_tot("einde")
const Pop := preload("../gedeeld/pop.gd")
const Spelbasis := preload("../gedeeld/spelbasis.gd")
const S := 430.0
const STAM := [[215, 440], [209, 372], [214, 300], [215, 232], [215, 206]]
const LINKS := [[215, 206], [207, 176], [176, 136], [145, 92], [135, 44], [135, -12]]
const WACHT := 344.0                    ## hier ligt de boot voor de sluis
const KUNST := "res://spelletjes/beeld/"

var wereld := Node2D.new()
var hoog := 260.0                       ## zoveel kunstpixels is het toneel hoog
var bootje := Node2D.new()
var gast: Node2D                        ## Puntkomma
var bever: Node2D
var stuk: Node2D                        ## waar de boot nu is
var staat := {}                         ## {"vlag", "lamp", "mast"}
var avond := 0.0                        ## 0 dag, 1 nacht
var vaart := 0.0
var haast := false                      ## onderweg getoeterd: dan varen we door
var t := 0.0
var _pad := PackedVector2Array()
var _ver := 0.0                         ## hoe ver langs het pad
var _lengte := 0.0
var _stop := 0.0
var _deinen := 0.0
var _mast: Sprite2D
var _vlag: Sprite2D
var _lamp: Sprite2D
var _deur: Sprite2D
var _gloed := Node2D.new()
var _golf := Node2D.new()
var _cam := Vector2(215, 300)
var _deel: Array = []
var _mastdraai := 0.0
signal _er()

func _ready() -> void:
	add_child(wereld)
	wereld.add_child(bootje)
	_bouw_boot()
	_golf.z_index = 1
	_golf.draw.connect(_teken_golf)
	wereld.add_child(_golf)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_gloed.material = m
	_gloed.z_index = 900
	_gloed.draw.connect(_teken_gloed)
	add_child(_gloed)

func _bouw_boot() -> void:
	bootje.add_child(Spelbasis.plaatje("boot"))
	_mast = Spelbasis.plaatje("mast_op", Vector2(-4, 0))
	_vlag = Spelbasis.plaatje("vlag_droog#0")
	bootje.add_child(_mast)
	bootje.add_child(_vlag)
	gast = Pop.maak("wezel", Vector2(6, 6), 0)
	gast.schaduw = false
	bootje.add_child(gast)
	var voor := Spelbasis.plaatje("boot_voor")
	voor.z_index = 30
	bootje.add_child(voor)
	_lamp = Spelbasis.plaatje("lamp_uit", Vector2(-21, -20))
	_lamp.z_index = 31
	bootje.add_child(_lamp)

static func pad(punten: Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in punten.size():
		var a := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var z := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(Vector2(punten[i][0], punten[i][1]), (a - z) / 6.0, (z - a) / 6.0)
	return c.tessellate(4, 5.0)

static func tak(kant: String) -> Array: return LINKS if kant == "links" else LINKS.map(func(q: Array) -> Array: return [430 - q[0], q[1]])

# ------------------------------------------------------------------ stukken

func begin(boot: Dictionary) -> void:
	staat = boot
	for k in wereld.get_children(): if k != bootje and k != _golf: k.queue_free()
	stuk = null
	avond = 0.0
	_mastdraai = 1.0 if boot["mast"] == "omlaag" else 0.0

## Legt een stuk tegen de kant waar de boot zo heen gaat ("" = het eerste). De boot ligt er pas in na verder().
func leg_bij(kant: String, beeld: String, sluis := true) -> Node2D:
	var n := Node2D.new()
	_beeld(n, beeld, Vector2.ZERO)
	if stuk != null:
		n.position = stuk.position + Vector2(-80.0 if kant == "links" else 80.0, -S)
		if stuk.has_meta("oud") and is_instance_valid(stuk.get_meta("oud")): stuk.get_meta("oud").queue_free()
		n.set_meta("oud", stuk)
	else: _beeld(n, "vaart_begin", Vector2(0, S))
	if stuk != null:                          # de arm waar we niet heen gaan loopt ook door, anders houdt hij met een rechte streep op
		var arm := Sprite2D.new()
		arm.centered = false
		arm.texture = Spelbasis.beeld(beeld if sluis else "vaart_bos")
		arm.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arm.region_enabled = true
		arm.region_rect = Rect2(166, 230, 96, 200)
		arm.position = Vector2((160.0 if kant == "links" else -160.0) + 166.0, 230)
		n.add_child(arm)
	wereld.add_child(n)
	wereld.move_child(n, 0)
	if stuk != null and sluis:                # langs de kant staat iemand te kijken
		var wie := ["haas", "otter", "geit", "raaf", "eend"]
		for q: Array in [[Vector2(215, 92), 0], [Vector2(152, 392), 0]]:
			_kijker = (_kijker + 1) % wie.size()
			var p := Pop.maak(wie[_kijker], q[0], q[1])
			p.houding = "wuif" if p.heeft("wuifA") else "rust"
			n.add_child(p)
	if sluis:
		var d := Spelbasis.plaatje("sluis#0", Vector2(215, 290))
		d.z_index = 290
		n.add_child(d)
		var b := Pop.maak("bever@sluis", Vector2(291, 293), 3)
		n.add_child(b)
		n.set_meta("deur", d)
		n.set_meta("bever", b)
	else:
		n.set_meta("einde", true)
		_beeld(n, "vaart_water" if beeld == "vaart_zee" else "vaart_gras", Vector2(0, -S))
	straks = n
	if stuk == null:
		verder()
		_ver = 30.0
		_plaats()
		_cam = bootje.position
	return n

static func _beeld(n: Node2D, naam: String, waar: Vector2) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = Spelbasis.beeld(naam)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = waar
	n.add_child(s)

var _kijker := randi() % 5
var straks: Node2D                      ## het stuk dat al klaar ligt
## De boot vaart het volgende stuk in.
func verder() -> void:
	stuk = straks
	_deur = stuk.get_meta("deur") if stuk.has_meta("deur") else null
	bever = stuk.get_meta("bever") if stuk.has_meta("bever") else null
	_pad = pad(STAM)
	_lengte = _meet(_pad)
	_ver = 10.0
	_plaats()

static func _meet(p: PackedVector2Array) -> float:
	var som := 0.0
	for i in p.size() - 1: som += p[i].distance_to(p[i + 1])
	return som

func _op(ver: float) -> Vector2:
	for i in _pad.size() - 1:
		var d := _pad[i].distance_to(_pad[i + 1])
		if ver <= d: return _pad[i].lerp(_pad[i + 1], ver / maxf(0.01, d))
		ver -= d
	return _pad[-1]

func _plaats() -> void:
	if stuk == null: return
	var q := _op(_ver)
	bootje.position = stuk.position + q
	bootje.z_index = clampi(int(q.y), 2, 700)

## Vaart tot rij `y` van dit stuk en wordt daar stil.
func vaar_tot(y: float) -> void:
	var som := 0.0
	_stop = _lengte
	for i in _pad.size() - 1:
		if _pad[i + 1].y <= y:
			_stop = som + _pad[i].distance_to(_pad[i + 1])
			break
		som += _pad[i].distance_to(_pad[i + 1])
	if Hoofd.rust:
		_ver = _stop
		_plaats()
		return
	_vaart_aan = true
	await _er

## Na de sluis: de tak op, tot het eind van dit stuk, zonder te stoppen.
func sla_af(kant: String) -> void:
	_pad = pad(tak(kant))
	_lengte = _meet(_pad)
	_ver = 0.0
	_stop = _lengte
	_door = true
	gast.kijkt = 3 if kant == "links" else 0
	if Hoofd.rust:
		_ver = _stop
		_plaats()
		return
	_vaart_aan = true
	await _er
	_door = false

var _vaart_aan := false
var _door := false                      ## aan het eind niet afremmen

func deur(open: bool) -> void:
	if _deur == null: return
	var d := _deur
	for i in ([1, 2] if open else [1, 0]):
		Spelbasis.wissel(d, "sluis#%d" % i)
		Geluid.toon("deur", -6 + i, -12.0)
		if not Hoofd.rust: await get_tree().create_timer(0.3).timeout
		if not is_instance_valid(d): return

## Eenden lopen over de dichte sluisdeur naar de overkant.
func eenden(aantal := 5) -> void:
	var laatste: Node2D
	var s := stuk
	for i in aantal:
		var e := Pop.maak("eend", Vector2(146 - i * 24, 285), 0)
		e.snel = 46.0
		s.add_child(e)
		laatste = e
		_eend(e)
	while not Hoofd.rust and is_instance_valid(laatste) and laatste.position.x < 262.0: await get_tree().process_frame

func _eend(e: Node2D) -> void:
	await e.ga(Vector2(322, 285))
	if is_instance_valid(e) and await e.ga(Vector2(380, 330)) and is_instance_valid(e): e.queue_free()

# ------------------------------------------------------------------ de boot omzetten

func zet(wat: String, stand: String) -> void:
	staat[wat] = stand
	match wat:
		"vlag":
			if stand == "nat":
				Geluid.speel("plonsje_1")
				for i in 12: _deel.append([bootje.position + _vlagplek() + Vector2(randf_range(0, 22), randf_range(-8, 6)), Vector2(randf_range(-22, 22), randf_range(-40, -5)), 0.7])
			else: Geluid.speel("wapper", -4.0)
		"lamp": Geluid.speel("lichtjes" if stand == "aan" else "klik", -6.0)
		"mast": Geluid.speel("zwiep" if stand == "omhoog" else "plof", -6.0)
	gast.doe("blij", 500)
	_deinen = 1.0

func _vlagplek() -> Vector2: return Vector2(-3, -64).lerp(Vector2(24, -17), _mastdraai)
func toeter() -> void:
	Geluid.speel("toeter", -2.0)
	gast.doe("juich", 700)
	_deinen = 1.0

# ------------------------------------------------------------------ beeld

func _process(delta: float) -> void:
	delta = minf(delta, 0.25)
	t += delta
	if _vaart_aan:
		var rest := _stop - _ver
		var top := 150.0 if haast else 64.0
		var wil := top if _door or rest > top * 0.8 else maxf(9.0, rest * 1.25)
		vaart = move_toward(vaart, wil, delta * (220.0 if haast else 90.0))
		_ver += vaart * delta
		if _ver >= _stop:
			_ver = _stop
			_vaart_aan = false
			if not _door:
				vaart = 0.0
				haast = false
			_plaats()
			_er.emit()
		else: _plaats()
	_deinen = move_toward(_deinen, 0.0, delta * 1.2)
	var wieg := sin(t * 1.9) * 0.02 + sin(t * 11.0) * 0.05 * _deinen
	bootje.rotation = wieg
	_mastdraai = move_toward(_mastdraai, 1.0 if staat.get("mast", "omhoog") == "omlaag" else 0.0, delta * 3.5)
	Spelbasis.wissel(_mast, "mast_neer" if _mastdraai > 0.5 else "mast_op")
	_mast.scale.y = lerpf(1.0, 0.55, _mastdraai * 2.0) if _mastdraai <= 0.5 else 1.0
	_vlag.position = _vlagplek() if _mastdraai > 0.5 else Vector2(-3, -64.0 * lerpf(1.0, 0.55, _mastdraai * 2.0))
	Spelbasis.wissel(_vlag, "vlag_nat#%d" % (int(t * 2.0) % 2) if staat.get("vlag", "droog") == "nat" else "vlag_droog#%d" % (int(t * 7.0) % 4))
	Spelbasis.wissel(_lamp, "lamp_aan" if staat.get("lamp", "uit") == "aan" else "lamp_uit")
	var kijk := bootje.position
	if stuk != null and kijk.y - stuk.position.y > 200.0: kijk.x = stuk.position.x + 215.0      # op het rechte stuk blijft het beeld stil liggen
	if stuk != null and stuk.has_meta("einde"): kijk = stuk.position + Vector2(215.0, maxf(hoog, 300.0) * 0.66 - maxf(0.0, hoog - 400.0) * 0.5)
	_cam = _cam.lerp(kijk, 1.0 - exp(-delta * 3.0))
	wereld.position = (Vector2(135.0, hoog * clampf(0.66 + (300.0 - hoog) * 0.0018, 0.66, 0.80)) - _cam).round()
	wereld.modulate = Color.WHITE.lerp(Color(1.0, 0.88, 0.76), clampf(avond * 2.0, 0.0, 1.0)).lerp(Color(0.40, 0.42, 0.72), clampf(avond * 2.0 - 1.0, 0.0, 1.0))
	for d: Array in _deel:
		d[1].y += 190.0 * delta
		d[0] += d[1] * delta
		d[2] -= delta
	_deel = _deel.filter(func(d: Array) -> bool: return d[2] > 0.0)
	_golf.queue_redraw()
	_gloed.queue_redraw()

func naar_toneel(p: Vector2) -> Vector2: return p + wereld.position

func _teken_golf() -> void:
	if stuk == null: return
	var q := bootje.position
	for i in 4:                                       # een spoor achter de boot
		var k := fmod(t * 0.9 + i * 0.25, 1.0)
		if vaart > 3.0 or i == 0: _golf.draw_arc(q + Vector2(0, 9 + k * 26.0), 17.0 + k * 12.0, 0.35, PI - 0.35, 12, Color(1, 1, 1, 0.5 * (1.0 - k)), 1.0)
	for i in 9:                                       # glinsters die met de stroom meegaan
		var l := _lengte * fmod(i * 0.117 + t * 0.045, 1.0)
		var w := _op(l) + stuk.position + Vector2(sin(i * 5.1) * 19.0, 0)
		_golf.draw_rect(Rect2(w.round(), Vector2(5 + i % 4, 1)), Color(1, 1, 1, 0.55 * absf(sin(t * 1.4 + i))))
	for d: Array in _deel: _golf.draw_rect(Rect2(d[0].round(), Vector2(2, 2)), Color("8DBCE4"))

var lichten: Array = []                 ## [plek in de wereld, straal, kleur]: lampions en ramen aan het eind
func _teken_gloed() -> void:
	var n := clampf(0.25 + avond, 0.0, 1.0)
	if staat.get("lamp", "uit") == "aan":
		var c := naar_toneel(bootje.position + Vector2(-21, -10))
		for i in 9: _gloed.draw_circle(c, 7.0 + i * 6.5 + sin(t * 3.0) * 1.5, Color(1.0, 0.74, 0.35, 0.05 * n))
	for l: Array in lichten: for i in 6: _gloed.draw_circle(naar_toneel(l[0]), float(l[1]) * (0.3 + i * 0.5), Color(l[2], 0.021 * clampf(avond * 1.3, 0.0, 1.0)))
