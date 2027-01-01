# SPDX-License-Identifier: GPL-3.0-or-later
extends "../gedeeld/spelbasis.gd"
## De sluizenvaart: je vaart, maar je stuurt niet. Bij elke sluis staat een bord; je zet je vlag, je lamp en je mast, toetert, en dan beslist de regel waar je heen gaat.
##   regels.gd   maakt de borden en rekent uit wat ze betekenen      rivier.gd   de rivier en de boot      einden.gd   de zes plekken waar je uit kunt komen
## De rivier is een netwerk: op stap 0 is er een sluis, op stap 1 twee, op stap 2 drie, en dan zes plekken. Links houdt je nummer, rechts doet er een bij. Elke tocht is nieuw.
const Rivier := preload("rivier.gd")
const Regels := preload("regels.gd")
const Einden := preload("einden.gd")
const STUKKEN := ["vaart_stad", "vaart_land", "vaart_bos"]

var rivier: Node2D
var bord := ZinBord.new()
var fase := "kies"                       ## kies, vaart, wacht, einde
var stap := 0
var plek := 0                            ## het nummer van de sluis op deze stap
var doel := -1                           ## waar het kind heen wil; -1 = het maakt niet uit
var volgorde: Array = []                 ## welke plek achter welke tak zit
var regel := {}
var boot := {"vlag": "droog", "lamp": "uit", "mast": "omhoog"}
var knoppen := {}
var toeval := RandomNumberGenerator.new()
var _toet: Button
var _kaarten: Array[Button] = []
var _vraag := Label.new()
var _nog: Button
var _pijlen: Array = []
var _tocht := 0
var _stil_s := 0.0
var _bever_zei := false
var _in := 1.0                            ## het bord zakt in beeld

func bouw(g: Dictionary) -> void:
	toeval.seed = int(g.get("zaad", randi()))
	rivier = Rivier.new()
	kunst.add_child(rivier)
	Geluid.sfeer("water")
	bord.rand = Color("c5555b")
	bord.lijn = 27.0
	paneel.add_child(bord)
	for wat: String in ["vlag", "lamp", "mast"]:
		var b := knop("zet_" + wat, _om.bind(wat), "", "Zacht")
		b.draw.connect(_teken_knop.bind(b, wat))
		knoppen[wat] = b
	_toet = knop("toeter", _op_toeter, "Toet!", "Button")
	_toet.add_theme_font_size_override("font_size", 24)
	_nog = knop("nog_eens", _begin_kies, "Nog een tocht", "Button")
	_vraag.text = "Waar wilt u naartoe?"
	_vraag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vraag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_vraag.add_theme_font_size_override("font_size", 24)
	paneel.add_child(_vraag)
	_briefje.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_briefje.draw.connect(_teken_doel)
	laag.add_child(_briefje)
	for i in 6:
		var k := knop("naar_" + str(Einden.LIJST[i]["id"]), _vertrek.bind(i), "", "Zacht")
		k.draw.connect(_teken_kaart.bind(k, i))
		_kaarten.append(k)
	_begin_kies()

# ------------------------------------------------------------------ kiezen waarheen

func _begin_kies() -> void:
	stil()
	_tocht += 1
	fase = "kies"
	stap = 0
	plek = 0
	boot = {"vlag": ["nat", "droog"][toeval.randi() % 2], "lamp": ["aan", "uit"][toeval.randi() % 2], "mast": ["omhoog", "omlaag"][toeval.randi() % 2]}
	volgorde = range(6)
	for i in 6:
		var j := toeval.randi_range(i, 5)
		var q: Variant = volgorde[i]
		volgorde[i] = volgorde[j]
		volgorde[j] = q
	rivier.begin(boot)
	rivier.lichten = []
	rivier.leg_bij("", STUKKEN[0])
	_pijlborden()
	_toon()
	leg()

func _vertrek(i: int) -> void:
	doel = i
	var waar := volgorde.find(i)                      # de middelste twee plekken liggen langs allebei de kanten: dan hoef je bij de eerste sluis niet te lezen
	if waar in [2, 3]:
		var met: int = [0, 1, 4, 5][toeval.randi() % 4]
		volgorde[waar] = volgorde[met]
		volgorde[met] = i
	_kwijt = false
	_vragen = 0
	_gezegd = -1
	_nieuw_bord()
	fase = "vaart"
	_toon()
	leg()
	_vaar()

## Welke plekken kun je nog bereiken als je hier deze kant op gaat?
func bereik(s: int, p: int) -> Array:
	if s >= 3: return [volgorde[p]] if p < 6 else []
	var uit := []
	for k in 2: for q in bereik(s + 1, _volgend(s, p, k)): if not q in uit: uit.append(q)
	return uit
func _volgend(s: int, p: int, k: int) -> int: return p + k if s < 2 else p * 2 + k

func _liever() -> String:
	var l := doel in bereik(stap + 1, _volgend(stap, plek, 0))
	var r := doel in bereik(stap + 1, _volgend(stap, plek, 1))
	return "" if l == r else "links" if l else "rechts"

func _nieuw_bord() -> void:
	regel = Regels.maak(stap, boot, _liever(), toeval, regel.get("tekst", ""))
	bord.zet([{"t": regel["tekst"]}])
	_in = 0.0

func _pijlborden() -> void:
	for p in _pijlen: if is_instance_valid(p): p.queue_free()
	_pijlen.clear()
	for k in 2:
		var p := Spelbasis_plaatje("pijl_links" if k == 0 else "pijl_rechts", Vector2(150 if k == 0 else 280, 222))
		p.z_index = 222
		rivier.straks.add_child(p)
		_pijlen.append(p)
		var wat := bereik(stap + 1, _volgend(stap, plek, k))
		var n := wat.size()
		p.scale.x = 1.0
		for i in n:
			var q := Spelbasis_plaatje("prent%d" % wat[i], Vector2((-24.0 if k == 0 else -32.0) + (i + 0.5) * (56.0 / n), -31))
			q.scale = Vector2.ONE * (1.0 if n < 3 else 0.75)
			if wat[i] == doel:                                # waar je heen wilt springt eruit
				q.set_meta("doel", true)
				q.scale = Vector2.ONE * 1.25
				q.z_index = 1
			elif doel >= 0: q.modulate.a = 0.5
			p.add_child(q)
static func Spelbasis_plaatje(n: String, w: Vector2) -> Sprite2D: return plaatje(n, w)

# ------------------------------------------------------------------ varen

func _vaar() -> void:
	var nr := _tocht
	_pijlborden()
	while stap < 3:
		await rivier.vaar_tot(Rivier.WACHT)
		if nr != _tocht or not is_inside_tree(): return
		fase = "wacht"
		_stil_s = 0.0
		if not _bever_zei:
			_bever_zei = true
			zeg(rivier.bever, "Leest u eerst het bord. Is uw boot klaar? Toeter dan maar.", 18, 210.0)
		elif doel >= 0 and not _kwijt and not doel in bereik(stap, plek):
			_kwijt = true
			zeg(rivier.gast, _hoe_het_ervoor_staat(), 18, 220.0)
		await _mag
		if nr != _tocht or not is_inside_tree(): return
		fase = "vaart"
		stil()
		if regel["wacht"] and boot["lamp"] == "aan":
			zeg(rivier.gast, "Uw lamp is aan. Dus wachten wij op de eenden.", 18, 220.0)
			await rivier.eenden()
			if nr != _tocht or not is_inside_tree(): return
		await rivier.deur(true)
		if nr != _tocht or not is_inside_tree(): return
		rivier._door = true
		await rivier.vaar_tot(210.0)
		if nr != _tocht or not is_inside_tree(): return
		var kant := Regels.kant(regel, boot)
		zeg(rivier.gast, Regels.waarom(regel, boot), 18, 230.0)
		plek = _volgend(stap, plek, 0 if kant == "links" else 1)
		stap += 1
		var wie: Array = []
		if stap < 3:
			rivier.leg_bij(kant, STUKKEN[stap])
			_pijlborden()
		else:
			rivier.leg_bij(kant, Einden.LIJST[volgorde[plek]]["beeld"], false)
			wie = Einden.zet(volgorde[plek], rivier.straks, rivier)
		await rivier.sla_af(kant)
		if nr != _tocht or not is_inside_tree(): return
		rivier.verder()
		if stap < 3:
			_nieuw_bord()
			_toon()
			leg()
		else: await _kom_aan(wie, nr)

signal _mag()
var _kwijt := false                       ## Puntkomma heeft al gezegd dat we er zo niet meer komen
var _vragen := 0

## Waar gaan we heen als we nu toeteren? Of maakt het hier niet uit?
func _hoe_het_ervoor_staat() -> String:
	if doel >= 0 and not doel in bereik(stap, plek): return "Naar %s komen we zo niet meer. Maar ergens komen we altijd." % Einden.LIJST[doel]["de"]
	if doel >= 0 and _liever() == "": return "Hier maakt het niet uit. Naar %s kan het links en rechts." % Einden.LIJST[doel]["de"]
	return "Zoals wij er nu bij liggen, gaan we naar %s." % Regels.kant(regel, boot)

## Puntkomma helpt je lezen: eerst het bord, dan de boot, en dan pas waar dat op uitkomt.
func antwoord(p: Node2D) -> String:
	if p == rivier.gast and fase in ["vaart", "wacht"] and not regel.is_empty():
		_vragen += 1
		match _vragen % 3:
			1: return "Leest u het bord eens voor? Dan kijk ik of het over onze boot gaat."
			2: return " ".join(["vlag", "lamp", "mast"].map(func(w: String) -> String: return Regels._w([w, boot[w]], "nu")))
		return _hoe_het_ervoor_staat()
	return p.grapje()

## Ook op de boot zelf kun je tikken: op de vlag, de lamp en de mast.
func raak(p: Vector2, mag_praten := true) -> void:
	if fase in ["vaart", "wacht"] and toneelvlak.has_point(p):
		var q: Vector2 = rivier.bootje.get_global_transform().affine_inverse() * (get_global_transform() * p)
		for d: Array in [["vlag", Rect2(rivier._vlag.position + Vector2(-2, -16), Vector2(36, 32))], ["lamp", Rect2(-36, -28, 24, 30)], ["mast", Rect2(-14, -80, 22, 42) if boot["mast"] == "omhoog" else Rect2(-16, -34, 14, 14)]]:
			if d[1].has_point(q):
				_om(d[0])
				return
	super(p, mag_praten)

func _kom_aan(wie: Array, nr: int) -> void:
	var waar: int = volgorde[plek]
	var e: Dictionary = Einden.LIJST[waar]
	fase = "einde"
	_uitgepraat = false
	_stil_s = 0.0
	regel = {}
	_toon()
	leg()
	Geluid.sfeer(e["sfeer"])
	await rivier.vaar_tot(e["y"])
	if nr != _tocht or not is_inside_tree(): return
	Geluid.speel("gelukt")
	if e["id"] == "feest": _muziek(nr)
	if doel >= 0 and doel != waar: await _praat(rivier.gast, "Dit is niet %s. Dit is %s. Ook mooi." % [Einden.LIJST[doel]["de"], e["de"]] if not e["id"] in ["eenden", "kikkers"] else "Dit is niet %s. Dit zijn %s. Ook mooi." % [Einden.LIJST[doel]["de"], e["de"]], nr)
	else:
		rivier.gast.doe("juich", 1800)
		await _praat(rivier.gast, "Kijk eens aan. Precies waar u heen wilde!", nr)
	for z: Array in e["zegt"]:
		if nr != _tocht or not is_inside_tree(): return
		await _praat(rivier.gast if z[0] is String else wie[z[0]], z[1], nr)
	if nr == _tocht: _uitgepraat = true

var _uitgepraat := false
func _gui_input(e: InputEvent) -> void:
	if is_tik(e) and fase == "einde": _stil_s = 0.0
	super(e)

## Voor proeven: meteen naar stap i, met een bord waarbij je op de eenden moet wachten.
func proef_stap(i: int) -> void:
	_tocht += 1
	stap = i
	plek = i
	doel = 0
	boot["lamp"] = "aan"
	rivier.leg_bij("links", STUKKEN[i])
	rivier.verder()
	rivier._cam = rivier.bootje.position
	rivier.avond = [0.0, 0.5, 0.78][i]
	while not regel.get("wacht", false): _nieuw_bord()
	fase = "vaart"
	_toon()
	leg()
	_vaar()

## Voor proeven: meteen naar plek nummer i.
func proef_einde(i: int) -> void:
	_tocht += 1
	stap = 3
	plek = volgorde.find(i)
	doel = i
	rivier.leg_bij("links", Einden.LIJST[i]["beeld"], false)
	var wie := Einden.zet(i, rivier.straks, rivier)
	rivier.verder()
	rivier.avond = Einden.LIJST[i]["avond"]
	rivier._cam = rivier.bootje.position
	_kom_aan(wie, _tocht)

func _praat(wie: Node2D, tekst: String, nr: int) -> void:
	if nr != _tocht: return
	await wacht(zeg(wie, tekst, 18, 230.0) + 0.3)

func _muziek(nr: int) -> void:
	var wijs := [0, 4, 7, 4, 5, 9, 12, 9, 7, 11, 14, 11, 12, 7, 4, 0]
	var i := 0
	while nr == _tocht and is_inside_tree() and fase == "einde" and i < 96:
		Geluid.toon("noot_1", wijs[i % 16] - 5, -18.0)
		i += 1
		await wacht(0.26)

## Toeteren: Bever doet open. Gaat het de verkeerde kant op, dan zegt Puntkomma dat een keer; wie dan toch toetert, gaat gewoon.
func _op_toeter() -> void:
	_stil_s = 0.0
	rivier.toeter()
	if fase == "vaart": rivier.haast = true
	if fase != "wacht": return
	var liever := _liever()
	var kant := Regels.kant(regel, boot)
	if doel >= 0 and liever != "" and kant != liever and _gezegd != stap:
		_gezegd = stap
		zeg(rivier.gast, "Ho! Zo gaan we naar %s, maar naar %s is het %s. Wat moet er anders aan de boot?" % [kant, Einden.LIJST[doel]["de"], liever], 18, 230.0)
		for k: Button in knoppen.values(): _wip(k)
		return
	_mag.emit()
var _gezegd := -1                         ## bij deze sluis heeft Puntkomma al gewaarschuwd

func _wip(k: Control) -> void:
	if Hoofd.rust: return
	k.pivot_offset = k.size * 0.5
	var t_ := k.create_tween()
	t_.tween_property(k, "scale", Vector2.ONE * 1.07, 0.12)
	t_.tween_property(k, "scale", Vector2.ONE, 0.2)

func _om(wat: String) -> void:
	_stil_s = 0.0
	var s: Array = Regels.STANDEN[wat]
	boot[wat] = s[1 - s.find(boot[wat])]
	rivier.zet(wat, boot[wat])
	knoppen[wat].queue_redraw()

# ------------------------------------------------------------------ leggen en tekenen

func _toon() -> void:
	var v := fase in ["vaart", "wacht"]
	bord.visible = v
	_toet.visible = v
	for k: Button in knoppen.values():
		k.visible = v
		k.queue_redraw()
	for k in _kaarten: k.visible = fase == "kies"
	_vraag.visible = fase == "kies"
	_nog.hide()

func leg() -> void:
	var v := veilig()
	var b := minf(v.size.x - 16.0, 560.0)
	var x0 := (size.x - b) * 0.5
	var onder := v.end.y - 58.0
	_terug.position = Vector2(x0, onder + 4.0)
	_terug.size = Vector2(52, 50)
	_toet.size = Vector2(minf(180.0, b - 64.0), 50)
	_toet.position = Vector2(x0 + b - _toet.size.x, v.end.y - 6.0 - _toet.size.y)
	_nog.size = Vector2(minf(230.0, b - 64.0), 50)
	_nog.position = Vector2(x0 + b - _nog.size.x, v.end.y - 6.0 - _nog.size.y)
	var top := onder - 4.0
	if fase in ["vaart", "wacht"]:
		var kb := (b - 12.0) / 3.0
		for i in 3: 
			var k: Button = knoppen.values()[i]
			k.size = Vector2(kb, 74)
			k.position = Vector2(x0 + i * (kb + 6.0), onder - 88.0)
		bord.maat = 20 if size.x < 430.0 else 23
		bord.lijn = 27.0 if size.x < 430.0 else 31.0
		var bh := bord.hoogte(b)
		bord.size = Vector2(b, bh)
		bord.position = Vector2(x0, onder - 96.0 - bh)
		bord._leg()
		top = bord.position.y + 10.0
	elif fase == "kies":
		var kb := (b - 12.0) / 3.0
		for i in 6:
			_kaarten[i].size = Vector2(kb, 84)
			_kaarten[i].position = Vector2(x0 + (i % 3) * (kb + 6.0), onder - 180.0 + (i / 3) * 88.0)
		_vraag.position = Vector2(x0, onder - 222.0)
		_vraag.size = Vector2(b, 38)
		top = onder - 228.0
	_briefje.position = v.position + Vector2(8, 8)
	_briefje.queue_redraw()
	zet_toneel(0.0, top, 0.0)
	kunst.position = Vector2.ZERO
	rivier.hoog = top / f
	queue_redraw()

func _process(delta: float) -> void:
	super(delta)
	_in = move_toward(_in, 1.0, delta * 3.0)
	if bord.visible: bord.pivot_offset.y = bord.size.y
	if bord.visible: bord.scale.y = 0.6 + 0.4 * ease(_in, 0.3)
	var wil: float = [0.0, 0.5, 0.78, Einden.LIJST[volgorde[plek]]["avond"] if stap >= 3 and plek < 6 else 0.8][mini(stap, 3)]
	rivier.avond = move_toward(rivier.avond, wil, delta * 0.16)
	if fase == "einde":
		_stil_s += delta
		if _uitgepraat and _stil_s > 1.0 and not _nog.visible:
			_nog.show()
			_wip(_nog)
	if fase == "wacht":
		_stil_s += delta
		if _stil_s > 16.0 and fmod(_stil_s, 24.0) >= 16.0 and fmod(_stil_s - delta, 24.0) < 16.0 and not praat():      # blijft het stil, dan zegt Puntkomma wat er nu zou gebeuren
			zeg(rivier.gast, _hoe_het_ervoor_staat(), 18, 220.0)
		_toet.pivot_offset = _toet.size * 0.5
		_toet.scale = Vector2.ONE * (1.0 + 0.035 * absf(sin(_stil_s * 2.4)) * float(_stil_s > 5.0))
	else: _toet.scale = Vector2.ONE
	for p in _pijlen: if is_instance_valid(p): for q: Node in p.get_children(): if q.has_meta("doel"): q.position.y = -31.0 - absf(sin(t * 3.0)) * 3.0

func _teken_kaart(k: Button, i: int) -> void:
	var q := Platen.plaat(SPUL, "prent%d" % i)
	var m := q.tex.get_size() * 2.2
	k.draw_texture_rect(q.tex, Rect2(Vector2((k.size.x - m.x) * 0.5, 8 + (44 - m.y) * 0.5), m), false)
	k.draw_string(Stijl.KNOP, Vector2(0, k.size.y - 13), Einden.LIJST[i]["naam"], HORIZONTAL_ALIGNMENT_CENTER, k.size.x, 18, Stijl.INKT)

func _teken_knop(b: Button, wat: String) -> void:
	var s: Array = Regels.STANDEN[wat]
	var i := s.find(boot[wat])
	var naam: String = {"vlag": ["vlag_nat#0", "vlag_droog#1"], "lamp": ["lamp_aan", "lamp_uit"], "mast": ["mast_op", "mast_neer"]}[wat][i]
	var q := Platen.plaat(SPUL, naam)
	var hoog := 32.0
	var m := q.tex.get_size() * minf(hoog / q.tex.get_size().y, 1.5 if wat != "mast" else 0.9)
	b.draw_texture_rect(q.tex, Rect2(Vector2((b.size.x - m.x) * 0.5, 4 + (hoog - m.y) * 0.5), m), false)
	b.draw_string(Stijl.LEES, Vector2(0, b.size.y - 27), "de %s is" % wat, HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 14, Stijl.INKT)      # hoe het nu is, niet wat de knop doet
	b.draw_string(Stijl.KNOP, Vector2(0, b.size.y - 11), str(boot[wat]), HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 17, Stijl.INKT)

func stand() -> Dictionary: return {"spel": "sluizenvaart", "fase": fase, "stap": stap, "plek": plek, "doel": doel, "boot": boot, "regel": regel, "liever": _liever() if stap < 3 and doel >= 0 else ""}
## Waar je heen wilt, op een briefje in de hoek.
func _teken_doel() -> void:
	if not fase in ["vaart", "wacht"] or doel < 0: return
	var q := Platen.plaat(SPUL, "prent%d" % doel)
	PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2, 3).draw(_briefje.get_canvas_item(), Rect2(0, 0, 104, 42))
	_briefje.draw_string(Stijl.LEES, Vector2(10, 28), "naar", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stijl.INKT)
	var m := q.tex.get_size() * 1.6
	_briefje.draw_texture_rect(q.tex, Rect2(Vector2(76, 20) - m * 0.5, m), false)
var _briefje := Control.new()

func _draw() -> void:
	super()
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, size.y), Color("efe3d2"))
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, 3), Stijl.RAND)
