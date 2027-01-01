# SPDX-License-Identifier: GPL-3.0-or-later
class_name Handen
extends Control
## Alles wat een vinger doet, op een plek: dingen slepen uit de tas, van het figuur of van de straat, een woord op het bord aantikken, je figuur op een been zetten, of ergens heen lopen.
## Tijdens het slepen zie je drie kringen waar het ding kan komen: boven je hoofd, in je hand, voor je voeten.
signal getikt(wat: String)              ## "figuur", "gesprek", "terug", "woord:<id>", "bord", "blad", "ding:<id>" of "dier:<id>"
signal gelegd(id: String, waar: String) ## losgelaten: op "boven", "hand" of "voet", of op een van de `doelen`
signal opgepakt(id: String)

const DREMPEL := 8.0
const BIJ := 100.0                      ## eenheden: zo ver van je figuur telt loslaten nog als "bij hem"
const TIL := 26.0                       ## zoveel hangt een ding boven je vinger; wat je ziet telt, niet waar je vinger is
const NAAM := {"boven": "boven je hoofd", "hand": "in je hand", "voet": "voor je voeten"}

var wereld: Scherm
var figuur: Figuur
var tas: Tas
var bord: RegelBord
var blad: Blad
var gesprek: Gesprek
var los := {}                           ## dingen van de plek die je kunt pakken: id op de plek -> id in Regels ("plant": "plant", "dier:puntkomma": "puntkomma")
var mee := {}                           ## wie er op zo'n ding zit en dus meegaat: "doos" -> "puntkomma"
var vind: Array = []                    ## kleine dingen die iets te vertellen hebben, ook als je niet mag lopen
var doelen := {}                        ## nog meer plekken om iets neer te leggen: naam -> Callable die een Rect2 op het scherm geeft
var mag_slepen := true
var mag_lopen := true
var sleept := ""                        ## dit ding hangt nu aan je vinger
var til := ""                           ## dit ding is met een tik opgetild: het hangt boven je zak, en de kringen laten zien waar het heen kan. Nog een tik legt het neer
var wil := ""                           ## hier wacht het verhaal op: laat je iets midden op je figuur los, dan komt het daar
var enig := ""                          ## er is maar een plek waar dit heen kan (de brief naar Reiger): dan geeft een tweede tik het meteen
var overal_blad := false                ## er is een papier om te lezen: dan is elke tik een tik op het papier
var overal := false                     ## er hangt een bord om te lezen: waar je ook tikt, het gaat weg (behalve op een woord met een stippellijn)
var figuur_tik := Callable()            ## een tik op je figuur doet nu dit, en zet hem niet op een been
var vangt := Callable()                 ## f(punt) -> bool: iets dat eroverheen ligt wil deze tik zelf (de kaart, het oude bordje)
var veeg := Callable()                  ## f(punt, ver): een vinger veegt over het beeld (mos krabben, een lijn trekken)
var _til_t := 0.0
var _van := ""                          ## "tas", "boven", "hand", "voet" of "los:<id>"
var _druk := {}
var _bij := ""
var _s := Sprite2D.new()
var _hoek := 0.0
var _v := 0.0
var laatste := Vector2.ZERO             ## waar de laatste tik was
var _t := 0.0
var _wijst := {}                        ## het handje dat iets voordoet: {van, naar, t}

func _init() -> void:
	name = "handen"
	mouse_filter = Control.MOUSE_FILTER_STOP
	_s.centered = false
	_s.z_index = 50
	_s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_s)
	_s.hide()

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	var vinger: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			if not _druk.is_empty() and _druk["vinger"] == vinger:       # het loslaten van de vorige keer kwam nooit aan (een melding, of de muis buiten het venster)
				var was := _druk
				_druk = {}
				if sleept != "": _laat_los(_s.get_meta("p", was["p"]))
			if _druk.is_empty(): neer(e.position, vinger)
		elif not _druk.is_empty() and _druk["vinger"] == vinger: op(e.position)
	elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and not _druk.is_empty() and _druk["vinger"] == vinger: schuif(e.position)

# ------------------------------------------------------------------ neer, schuiven, los

func neer(p: Vector2, vinger := -1) -> void:
	_wijst = {}
	_druk = {"p": p, "vinger": vinger, "wat": _wat(p), "gleed": false}
	var w: String = _druk["wat"]
	if w.begins_with("tas:"): tas.druk = w.get_slice(":", 1)
	tas.queue_redraw()

func schuif(p: Vector2) -> void:
	if veeg.is_valid() and sleept == "":
		veeg.call(p, p.distance_to(_druk.get("v", _druk["p"])))
		_druk["v"] = p
	if sleept != "":
		_v += (p.x - _s.get_meta("p", p).x) * 0.02
		_s.set_meta("p", p)
		_zoek(p)
		return
	if _druk["gleed"] or p.distance_to(_druk["p"]) < DREMPEL: return
	_druk["gleed"] = true
	var w: String = _druk["wat"]
	var id := _ding_van(w)
	if id != "" and mag_slepen: _pak(id, w, p)

func op(p: Vector2) -> void:
	var d := _druk
	_druk = {}
	tas.druk = ""
	tas.queue_redraw()
	if sleept != "": return _laat_los(p)
	if d["gleed"] and p.distance_to(d["p"]) > 24.0: return
	_tik(d["wat"], p)

## Wat er onder je vinger ligt.
func _wat(p: Vector2) -> String:
	if gesprek.visible and gesprek.get_global_rect().has_point(p): return "gesprek"
	if not gesprek.visible and Rect2(tas.global_position + tas.terug().position, tas.terug().size).has_point(p): return "terug"
	if overal and not (bord.visible and bord.get_global_rect().has_point(p)): return "overal"
	if blad != null and blad.visible and (overal_blad or blad.get_global_rect().has_point(p)): return "blad"
	if til != "" and (_s.position.distance_to(p) < 40.0 or Rect2(tas.global_position + tas.vak(til).position, tas.vak(til).size).has_point(p)): return "til"
	if bord.visible and bord.get_global_rect().has_point(p): return "bord"
	if tas.get_global_rect().has_point(p):
		var id := tas.op(p - tas.global_position)
		return "tas:" + id if id != "" else "tas"
	if figuur != null:
		for slot: String in ["boven", "hand", "voet"]:
			var r := figuur.ding_vlak(slot)
			if r.has_area() and _scherm(r.grow(3.0) if _dier_op(p) == "" else r.grow(-5.0)).has_point(p): return slot      # staat er iemand achter, dan moet je het ding echt raken
	var l := _raak_los(p)
	if l != "": return "los:" + l
	if figuur != null and figuur.visible and _scherm(figuur.vlak()).grow(6.0).has_point(p): return "figuur"
	return ""

func _dier_op(p: Vector2) -> String:
	var px: Vector2 = wereld.van_scherm(p)
	for id: String in wereld.dieren(): if id != "speler" and wereld.dier(id).visible and wereld.dier(id).vlak().grow(-3.0).has_point(px): return id
	return ""

## Welk los ding van de plek raakt je vinger? Eerst wat er echt onder ligt (het voorste plaatje), en pas dan wat er vlakbij is: zo krijg je Reiger te pakken, ook al ligt zijn stempel ervoor.
func _raak_los(p: Vector2) -> String:
	var px: Vector2 = wereld.van_scherm(p)
	var beste := ""
	var z := -99999
	for id: String in los:
		if not _vlak_los(id).has_area(): continue
		var d: Node2D = wereld.dier(id.trim_prefix("dier:")) if id.begins_with("dier:") else null
		var s: Sprite2D = d.lijf() if d != null else wereld.ding(id)["s"]
		var laag: int = d.z_index if d != null else s.z_index
		if laag > z and wereld._raakt_plaat(s, px - (d.voet() if d != null else Vector2.ZERO)):
			beste = id
			z = laag
	if beste != "": return beste
	for id: String in los: if _vlak_los(id).grow(5.0).has_point(p): return id
	return ""

func _ding_van(w: String) -> String:
	if w.begins_with("tas:"): return w.get_slice(":", 1)
	if w == "til": return til
	if w in ["boven", "hand", "voet"]: return figuur.t[w] if figuur.houdt_vast else ""
	if w.begins_with("los:"): return los[w.trim_prefix("los:")]
	return ""

func _scherm(r: Rect2) -> Rect2: return Rect2(wereld.op_scherm(r.position), r.size * wereld.maat())
func _vlak_los(id: String) -> Rect2:
	if id.begins_with("dier:"):
		var d: Node2D = wereld.dier(id.trim_prefix("dier:"))
		return _scherm(d.vlak()) if d != null and d.visible else Rect2()
	var g: Dictionary = wereld.ding(id)
	if g.is_empty() or g.get("weg", false): return Rect2()
	return wereld.ding_vlak(id)

func _pak(id: String, van: String, p: Vector2) -> void:
	if til != "": _til_terug(til != id)
	sleept = id
	if van == "til": van = "tas:" + id
	_van = van.get_slice(":", 0) if van.begins_with("tas:") else van
	if van.begins_with("tas:"): tas.weg[id] = true
	elif van in ["boven", "hand", "voet"]: figuur.haal(van)
	else: _toon_los(van.trim_prefix("los:"), false)
	tas.queue_redraw()
	_toon_sleep(id, p)
	Geluid.speel("plop", -8.0)
	opgepakt.emit(id)

func _toon_sleep(id: String, p: Vector2) -> void:
	var q := Spullen.plaat(id)
	_s.texture = q.tex
	_s.offset = Vector2(-q.tex.region.size.x * 0.5, -q.tex.region.size.y * 0.5)
	_s.scale = Vector2.ONE * wereld.maat()
	_s.set_meta("p", p)
	_s.show()
	_hoek = 0.3

func _toon_los(id: String, ja: bool) -> void:
	if id.begins_with("dier:"): wereld.dier(id.trim_prefix("dier:")).visible = ja
	else: wereld.toon_ding(id, ja)
	if mee.has(id) and wereld.dier(mee[id]) != null: wereld.dier(mee[id]).visible = ja

## De dichtstbijzijnde kring, of een ander doel waar hij boven hangt.
func _zoek(p: Vector2) -> void:
	_bij = ""
	if enig in Regels.PLEKKEN and figuur != null and figuur.visible:      # het hoort bij jou: dan gaat je eigen hand voor, ook als er iemand vlak achter staat
		var q := p - Vector2(0, TIL if sleept != "" else 0.0)
		if p.distance_to(_kring(enig)) < 44.0 or q.distance_to(_kring(enig)) < 44.0 or _scherm(figuur.vlak()).has_point(p):
			_bij = enig
			return
	for n: String in doelen:
		var r: Rect2 = doelen[n].call()
		if r.has_area() and (r.grow(14.0).has_point(p) or r.has_point(p - Vector2(0, TIL))): _bij = n
	if _bij == "" and doelen.size() == 1:                     # er is maar een die het kan krijgen: dan is ernaast ook raak. (Een proefspeler liet de friet net naast Otter los, en er gebeurde niets.)
		var n: String = doelen.keys()[0]
		var r: Rect2 = doelen[n].call()
		if r.has_area() and r.grow(46.0).has_point(p): _bij = n
	if _bij != "" or figuur == null or not figuur.visible: return
	for slot: String in Regels.PLEKKEN: if p.distance_to(_kring(slot)) < 30.0: _bij = slot      # je vinger op een kring is altijd die kring
	if _bij == "": _bij = _slot_op(p - Vector2(0, TIL if sleept != "" else 0.0))

## Waar komt het terecht als het hier hangt? Ruim, want een kind laat los als het er ongeveer is: boven zijn schouders is boven zijn hoofd, bij zijn benen is voor zijn voeten, ernaast is in zijn hand, en
## midden op zijn buik is waar het verhaal op wacht (of anders boven zijn hoofd).
func _slot_op(q: Vector2) -> String:
	var r := _scherm(figuur.vlak())
	if not r.grow(BIJ).has_point(q): return ""
	if int(figuur.t["benen"]) == 0:                                  # plat: dan is alles naast elkaar
		var beste := ""
		for slot: String in Regels.PLEKKEN: if beste == "" or q.distance_to(_kring(slot)) < q.distance_to(_kring(beste)): beste = slot
		return beste
	var f: Vector2 = wereld.op_scherm(figuur.position)
	var hoog := (f.y - q.y) / maxf(1.0, f.y - r.position.y)          # 0 is de grond, 1 is boven op zijn hoofd
	var opzij := absf(q.x - f.x) / maxf(1.0, f.y - r.position.y)
	if opzij > 0.5 and hoog > 0.1 and hoog < 1.25: return "hand"
	if hoog > 0.62: return "boven"
	if hoog < 0.26: return "voet"
	return wil if wil != "" else "boven"

## Een tik tilt een ding op. Het blijft hangen, en laat om de beurt zien waar het heen kan.
func til_op(id: String) -> void:
	if til != "": _til_terug()
	if figuur == null or not mag_slepen or not id in tas.spullen: return
	til = id
	_til_t = 0.0
	tas.weg[id] = true
	tas.queue_redraw()
	_toon_sleep(id, Vector2.ZERO)
	_s.position = tas.global_position + tas.vak(id).get_center()
	Geluid.speel("plop", -8.0)
	opgepakt.emit(id)

func _til_terug(ook_in_de_tas := true) -> void:
	if ook_in_de_tas: tas.weg.erase(til)
	til = ""
	_s.hide()
	tas.queue_redraw()

func _til_plek() -> Vector2: return Vector2(clampf(tas.global_position.x + tas.vak(til).get_center().x, 46.0, size.x - 46.0), tas.global_position.y - 30.0)
func _waarheen() -> Array: return [enig] if enig in Regels.PLEKKEN else doelen.keys() if not doelen.is_empty() else Regels.PLEKKEN

## Leg neer wat opgetild is, op deze plek.
func _til_neer(waar: String) -> void:
	var id := til
	til = ""
	_van = "tas"
	sleept = ""
	_leg_neer(id, waar)
func _kring(slot: String) -> Vector2: return wereld.op_scherm(figuur.plek_van(slot))

func _laat_los(p: Vector2) -> void:
	_zoek(p)
	var id := sleept
	var waar := _bij
	sleept = ""
	_bij = ""
	_leg_neer(id, waar)

func _leg_neer(id: String, waar: String) -> void:
	if _van.begins_with("los:"): _herkomst[id] = _van.trim_prefix("los:")      # dan weet het ook de weg terug, waar je het ook neerlegt
	if waar in Regels.PLEKKEN and figuur != null:
		_s.hide()
		var was := figuur.zet(waar, id)
		if was != "": terug_naar(was)
		gelegd.emit(id, waar)
	elif waar != "":
		_s.hide()
		gelegd.emit(id, waar)
	else: _vlieg_terug(id)

var _herkomst := {}                     ## wat van de plek kwam gaat daar ook weer heen

## Dit ding gaat terug naar zijn vakje, of naar waar het stond.
func terug_naar(id: String) -> void:
	if _herkomst.has(id):
		_toon_los(_herkomst[id], true)
		_herkomst.erase(id)
	else: tas.weg.erase(id)
	tas.queue_redraw()

func _vlieg_terug(id: String) -> void:
	if _van.begins_with("los:"): _herkomst[id] = _van.trim_prefix("los:")
	if Hoofd.rust:
		_s.hide()
		return terug_naar(id)
	var naar := _vlak_los(_herkomst[id]).get_center() if _herkomst.has(id) else tas.global_position + tas.vak(id).get_center()
	if _herkomst.has(id):
		_toon_los(_herkomst[id], true)
		naar = _vlak_los(_herkomst[id]).get_center()
		_toon_los(_herkomst[id], false)
	var van: Vector2 = _s.position
	var t := create_tween()
	t.tween_method(func(g: float) -> void: _s.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 24.0), 0.0, 1.0, 0.2)
	t.tween_callback(func() -> void:
		if sleept == "": _s.hide()
		terug_naar(id))

func _tik(w: String, p: Vector2) -> void:
	laatste = p
	if vangt.is_valid() and not w in ["gesprek", "terug"] and vangt.call(p): return
	if til != "" and w == "til":                                       # nog een tik op wat er hangt: geven, of terug in de zak
		if enig != "": _til_neer(enig)
		else: _til_terug()
		return
	if til != "" and not w.get_slice(":", 0) in ["gesprek", "terug", "tas", "bord"] and not (w == "blad" and not _op_een_doel(p)):
		_zoek(p)
		var waar := _bij
		_bij = ""
		if enig != "" and (waar == "" or waar in Regels.PLEKKEN): waar = enig      # er valt niets te kiezen: dan is elke tik goed, behalve een op iemand die er ook iets van vindt
		if waar != "": return _til_neer(waar)
		_til_terug()
	match w.get_slice(":", 0):
		"gesprek", "terug", "overal": getikt.emit(w)
		"blad": getikt.emit("blad")
		"bord":
			var id := bord.tik(p - bord.global_position)
			getikt.emit("woord:" + id if id != "" else "bord")
		"tas":
			var id := w.get_slice(":", 1) if w.contains(":") else ""
			if id != "":
				if mag_slepen: til_op(id)
				else: tas.schud[id] = 1.0
			elif til != "": _til_terug()
		"boven", "hand", "voet":
			if figuur_tik.is_valid(): figuur_tik.call()               # wat hij vasthoudt hoort dan bij hem
			elif figuur.houdt_vast:
				var id := figuur.haal(w)
				Geluid.speel("plop", -8.0)
				terug_naar(id)
		"figuur":
			if figuur_tik.is_valid(): figuur_tik.call()
			elif mag_slepen: figuur.draai_stand()
			getikt.emit("figuur")
		"los": getikt.emit("los:" + w.trim_prefix("los:"))
		_:
			_tik_plek(p)

func _op_een_doel(p: Vector2) -> bool: return doelen.values().any(func(f: Callable) -> bool: return (f.call() as Rect2).grow(14.0).has_point(p))

## Een tik op de plek zelf. Mag je niet lopen, dan kun je nog wel aantikken waar het verhaal om vraagt, en de kleine dingen die iets te vertellen hebben.
func _tik_plek(p: Vector2) -> void:
	for id: String in vind: if _vlak_los(id).grow(4.0).has_point(p):
		wereld._schok(wereld.ding(id))
		getikt.emit("ding:" + id)
		return
	if mag_lopen:
		wereld.tik(p)
		return
	var wie := _dier_op(p)                                         # wie er staat kun je altijd aantikken
	if wie != "":
		wereld.dier(wie).doe("kijk", 700)
		getikt.emit("dier:" + wie)
		return
	var d: String = str(wereld._wat(p)).trim_prefix("ding:")
	if not d in wereld.gegevens.get("tikbaar", []): return
	wereld.ding(d)["g"]["blijf"] = true
	wereld.tik(p)

# ------------------------------------------------------------------ voordoen

## Een handje sleept het een keer voor: van hier naar daar.
func doe_voor(van: Vector2, naar: Vector2, id := "") -> void:
	if not Hoofd.rust: _wijst = {"van": van, "naar": naar, "t": 0.0, "id": id}
func wijs_tik(waar: Vector2) -> void:
	if not Hoofd.rust: _wijst = {"van": waar, "naar": waar, "t": 0.0, "id": ""}

func _process(delta: float) -> void:
	_t += delta
	if sleept != "":
		_v += (-50.0 * _hoek - 5.0 * _v) * delta
		_hoek = clampf(_hoek + _v * delta, -0.8, 0.8)
		_s.rotation = snappedf(_hoek, 0.05)
		var p: Vector2 = _s.get_meta("p")
		_s.position = _s.position.lerp(p - Vector2(0, 26.0), 1.0 - exp(-26.0 * delta)) if _s.position.distance_to(p) < 160.0 else p - Vector2(0, 26.0)
	if til != "":
		_til_t += delta
		_s.position = _s.position.lerp(_til_plek() + Vector2(0, sin(_t * 3.0) * 4.0), 1.0 - exp(-12.0 * delta))
		_s.rotation = snappedf(sin(_t * 2.2) * 0.12, 0.05)
	if not _wijst.is_empty():
		_wijst["t"] += delta
		if _wijst["t"] > 2.3: _wijst = {}
	queue_redraw()

func _draw() -> void:
	var toon := ""
	if til != "":                                                    # om de beurt: hier kan het heen
		var l := _waarheen()
		toon = l[int(_til_t / 1.5) % l.size()]
	if (sleept != "" or til != "" and toon in Regels.PLEKKEN) and figuur != null and figuur.visible:
		for slot: String in Regels.PLEKKEN:
			if til != "" and enig != "" and slot != enig: continue
			var c := _kring(slot)
			var aan := (_bij if sleept != "" else toon) == slot
			var r := (25.0 if not aan else 31.0) + sin(_t * 5.0) * 1.5
			draw_circle(c, r, Color(1, 0.98, 0.9, 0.24 if not aan else 0.5))
			for i in 12:
				var a := TAU * i / 12.0 + _t * (0.5 if not aan else 1.6)
				draw_arc(c, r, a, a + 0.3, 4, Stijl.INKT if aan else Color(Stijl.INKT, 0.55), 5.0)
				draw_arc(c, r, a, a + 0.3, 4, Color("ffd668") if aan else Stijl.PAPIER, 3.0)
			if aan: _bijschrift(Regels.een(sleept if sleept != "" else til) + " " + NAAM[slot], c + Vector2(0, -r - 16.0))      # zo staat het straks ook op een bord
	for n: String in doelen: if sleept != "" or til != "" and not toon in Regels.PLEKKEN:
		var v: Rect2 = doelen[n].call()
		if v.has_area(): draw_rect(v.grow(4.0 + sin(_t * 5.0)), Color("ffd668") if (_bij if sleept != "" else toon) == n else Color(1, 0.98, 0.9, 0.8), false, 3.0)
	if til != "":                                                    # het handje gaat er van het ding heen
		var g := fmod(_til_t, 1.5) / 1.5
		var naar: Vector2 = _kring(toon) if toon in Regels.PLEKKEN else (doelen[toon].call() as Rect2).get_center() if doelen.has(toon) else _s.position
		_teken_vinger(_s.position.lerp(naar, clampf((g - 0.15) / 0.6, 0.0, 1.0)), clampf(minf(g * 8.0, (1.0 - g) * 6.0), 0.0, 1.0))
	if not _wijst.is_empty(): _teken_hand()

func _bijschrift(tekst: String, midden: Vector2) -> void:
	var b := Stijl.LEES.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var r := Rect2(clampf(midden.x - b * 0.5 - 8.0, 4.0, size.x - b - 20.0), midden.y - 12.0, b + 16.0, 25.0)
	draw_style_box(PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0, 2), r)
	draw_string(Stijl.LEES, r.position + Vector2(8, 18), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Stijl.INKT)

func _teken_hand() -> void:
	var g := clampf((fmod(float(_wijst["t"]), 2.3) - 0.35) / 1.3, 0.0, 1.0)
	g = g * g * (3.0 - 2.0 * g)
	var tikt: bool = _wijst["van"] == _wijst["naar"]
	var p: Vector2 = (_wijst["van"] as Vector2).lerp(_wijst["naar"], g) - (Vector2(0, sin(g * PI) * 30.0) if not tikt else Vector2(0, -absf(sin(float(_wijst["t"]) * 5.0)) * 9.0))
	var a := clampf(minf(float(_wijst["t"]) * 5.0, (2.3 - float(_wijst["t"])) * 4.0), 0.0, 1.0)
	if _wijst["id"] != "":
		var q := Spullen.plaat(_wijst["id"])
		var s: float = wereld.maat()
		draw_texture_rect(q.tex, Rect2(p - q.maat() * s * Vector2(0.5, 0.9), q.maat() * s), false, Color(1, 1, 1, a * 0.9))
	_teken_vinger(p, a)

func _teken_vinger(p: Vector2, a: float) -> void:
	draw_circle(p + Vector2(2, 9), 12.0, Color("7a5a48", a))
	draw_circle(p + Vector2(2, 9), 10.0, Color("f7cfae", a))
	draw_rect(Rect2(p + Vector2(-10, 9), Vector2(24, 28)), Color("7a5a48", a))
	draw_rect(Rect2(p + Vector2(-8, 9), Vector2(20, 28)), Color("f7cfae", a))
	draw_arc(p + Vector2(2, 7), 6.0, -2.6, -0.5, 8, Color("d9a07a", a), 2.0)
