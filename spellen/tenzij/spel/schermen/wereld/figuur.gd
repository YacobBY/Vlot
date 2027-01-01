# SPDX-License-Identifier: GPL-3.0-or-later
class_name Figuur
extends "res://schermen/wereld/dier.gd"
## De speler: een dier dat dingen kan vasthouden en op een been kan staan. Wat het doet staat in `t` (de toestand waar Regels mee rekent); het beeld volgt vanzelf.
##   f.zet("boven", "vis")     boven zijn hoofd, in zijn hand ("hand") of voor zijn voeten ("voet"); geeft wat daar eerst was
##   f.haal("boven")           weer weg; geeft wat het was
##   f.draai_stand()           van twee benen op een been, dan plat, dan weer staan
##   f.plek_van("hand")        waar dat is, in kunstpixels op de plek
## Alles wiebelt: elk ding hangt aan een veer. Een vis druipt, een hond kijkt om zich heen, een bel rinkelt als je loopt, en op een bal blijf je niet stil staan.

signal veranderd()

const VEER := 62.0                 ## hoe hard een ding terug wil naar recht
const REM := 4.6                   ## en hoe vlug het uitwiebelt
const ZINKT := 17.0                ## kunstpixels: een emmer zakt over zijn ogen

var t := Regels.LEEG.duplicate()
var licht_gouden := false          ## het gouden randje van "niemand is volmaakt"
var houdt_vast := true             ## false: wat hij heeft blijft waar het is (hij ligt op een plank)
var _ding := {}                    ## slot -> Sprite2D
var _wieg := {}                    ## slot -> [hoek, snelheid]
var _til := 0.0                    ## zoveel staat hij hoger door wat er onder zijn voeten ligt
var _vorige := Vector2.ZERO
var _tel := 0.0
var _druppel := 0.0
var _kijk := 1.5

static func nieuw(plek: Dictionary, wie_: String, plaat_: String, waar: Vector2, kijkt_: int) -> Node2D:
	var f := Figuur.new()
	f._begin(plek, wie_, plaat_, waar, kijkt_)
	f._vorige = f.position
	return f

# ------------------------------------------------------------------ vasthouden

func zet(slot: String, id: String) -> String:
	var was := haal(slot, false)
	if id == "": return was
	t[slot] = id
	var s := Sprite2D.new()
	s.centered = false
	s.set_meta("id", id)
	_ding[slot] = s
	_wieg[slot] = [0.34 if slot != "voet" else 0.0, 0.0]
	if slot == "voet":
		add_child(s)
		if not "kuip" in Regels.ding(id)["is"]: move_child(s, 1)    # na zijn schaduw, voor zijn lijf; waar hij in staat (een badkuip, twee emmers) hoort over zijn benen heen
	else:
		s.show_behind_parent = slot == "boven" and not _over(id)      # zijn handen houden het aan de zijkant vast
		_lijf.add_child(s)
	_kleed(slot)
	_toon_houding()
	_hang()
	if Regels.ding(id).has("klinkt"): Geluid.speel(Regels.ding(id)["klinkt"], -4.0)
	veranderd.emit()
	return was

func haal(slot: String, meld := true) -> String:
	var was: String = t[slot]
	if was == "": return ""
	t[slot] = ""
	_ding[slot].queue_free()
	_ding.erase(slot)
	_wieg.erase(slot)
	_toon_houding()
	if meld: veranderd.emit()
	return was

func stand(benen: int) -> void:
	if int(t["benen"]) == benen: return
	t["benen"] = benen
	_rij.clear()
	_toon_houding()
	_hang()
	for k: String in _wieg: _wieg[k][1] += 5.0
	Geluid.speel({2: "boing", 1: "een_voet", 0: "plof"}[benen], -6.0)
	veranderd.emit()

func draai_stand() -> void: stand({2: 1, 1: 0, 0: 2}[int(t["benen"])])

func heeft_iets() -> bool: return Regels.PLEKKEN.any(func(p: String) -> bool: return t[p] != "")
func _over(id: String) -> bool: return "over" in Regels.ding(id)["is"] and int(t["benen"]) != 0

# ------------------------------------------------------------------ hoe hij eruitziet

func _pose() -> String:
	var a := ("b" if t["boven"] != "" else "") + ("h" if t["hand"] != "" else "")
	return {2: "rust", 1: "been", 0: "plat"}[int(t["benen"])] + ("_" + a if a != "" else "")

func _stil() -> String: return houding if houding != "" and heeft(houding) else _pose()

func _beeld(naam: String) -> void:
	if naam.begins_with("loop"): naam = naam + _pose().trim_prefix("rust") if int(t["benen"]) == 2 else _pose()      # op een been hupt hij; plat schuift hij als een rups
	super(naam)
	_hang()

func _toon_houding() -> void:
	if not _loopt: _beeld(_stil())

func doe(naam: String, ms := 900) -> void:
	if _loopt or _druk or Hoofd.rust: return
	_rij.clear()
	_rij_t = 0.0
	if naam in ["blij", "juich", "schrik"] and not heeft_iets() and int(t["benen"]) == 2 and houding == "":
		for i in maxi(1, ms / 170): _rij.append([("schrik" if naam == "schrik" else "juich") + "AB"[i % 2], 170, 4.0])
	else: for i in maxi(1, ms / 300): _rij.append([_stil(), 300, 5.0 if naam != "kijk" else 0.0])

func _iets() -> void: if heeft(_stil() + "_k"): _rij.append([_stil() + "_k", 130, 0.0])

func anker(naam: String) -> Vector2:
	var q := Platen.anker("dieren", "jij/" + (_lijf.get_meta("beeld", "rust0") as String).left(-1), naam, kant())
	return q if q != Vector2.INF else Platen.anker("dieren", "jij/" + _pose(), naam, kant())

## Waar een slot is op de plek. `vrij`: waar het ding zou komen, ook als er nu niets is.
func plek_van(slot: String) -> Vector2:
	if slot == "voet": return position + Vector2(0, -2)
	var n := _pose()
	if t[slot] == "": n = n.get_slice("_", 0) + "_" + {"boven": "b", "hand": "h"}[slot]
	var q := Platen.anker("dieren", "jij/" + n, slot, kant())
	return position + q + Vector2(0, -_til - (12.0 if slot == "boven" and int(t["benen"]) != 0 else 8.0))

## Het vlak van wat hij daar heeft, in kunstpixels; leeg als er niets is.
func ding_vlak(slot: String) -> Rect2:
	if not _ding.has(slot) or _ding[slot].texture == null: return Rect2()
	var s: Sprite2D = _ding[slot]
	var b: Vector2 = position + s.position + (_lijf.position if slot != "voet" else Vector2.ZERO)
	return Rect2(b + Vector2(-s.texture.get_width() * 0.5, -s.texture.get_height()), s.texture.get_size())

func _kleed(slot: String, houding_ := "rust") -> void:
	var s: Sprite2D = _ding[slot]
	var id: String = t[slot]
	var q := Spullen.plaat(id, houding_, 3 if slot == "hand" and kant() == 3 else 0, slot == "boven")
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif if Regels.ding(id).has("dier") else Vector2(-floorf(q.tex.region.size.x * 0.5), -q.tex.region.size.y)
	s.flip_v = slot == "boven" and id in ["emmer", "laars"] and _over(id)      # die gaan op hun kop over de zijne
	if Regels.ding(id).has("zit_op") and s.get_child_count() == 0:      # er zit iemand op, en die gaat mee omhoog
		var w := Sprite2D.new()
		var p := Platen.dier(Regels.ding(id)["zit_op"], "zit", 0)
		w.texture = p.tex
		w.centered = false
		w.offset = p.schuif
		w.position = Vector2(0, -q.tex.region.size.y + 6.0)
		s.add_child(w)

## Zet elk ding waar het hoort bij het plaatje van nu.
func _hang() -> void:
	if _ding.is_empty():
		_til = 0.0
		return
	if _ding.has("voet"):
		var id: String = t["voet"]
		var hoog: float = _ding["voet"].texture.get_height() if _ding["voet"].texture != null else 0.0
		_til = roundf(hoog * {"rolplank": 0.72, "puntkomma": 0.96, "hond": 0.66, "vis": 0.8, "kussen": 0.55, "slee": 0.6, "koekenpan": 0.55, "bord": 0.6, "boek": 0.8, "badkuip": 0.3, "emmers": 0.35}.get(id, 0.9))
		_ding["voet"].position = Vector2(0, 3 if not Regels.ding(id).has("dier") else 0)
	else: _til = 0.0
	if _ding.has("hand"): _ding["hand"].position = anker("hand") + Vector2(0, 8 if not Regels.ding(t["hand"]).has("dier") else 18)
	if _ding.has("boven"):
		var id: String = t["boven"]
		_ding["boven"].position = anker("boven") + Vector2(0, 3) if not _over(id) else anker("kop") + Vector2(-1 if kant() == 3 else 1, ZINKT if id != "sjaal" else ZINKT + 8.0)
		_ding["boven"].show_behind_parent = not _over(id)

func zet_materiaal(m: Material) -> void:
	super(m)
	for s: Sprite2D in _ding.values(): s.material = m

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	super(delta)
	if Hoofd.rust: return
	delta = minf(delta, 0.05)
	_tel += delta
	var gaat := position - _vorige
	_vorige = position
	_lijf.position.y -= _til
	var wankel := 0.0
	if _ding.has("voet"): wankel = 0.085 if "rolt" in Regels.ding(t["voet"])["is"] else 0.045
	if int(t["benen"]) == 1: wankel += 0.05
	_lijf.rotation = sin(_tel * 3.1) * wankel + sin(_tel * 7.3) * wankel * 0.25
	if wankel > 0.0: _lijf.position.x += roundf(sin(_tel * 3.1) * wankel * 26.0)
	if t["boven"] == "ballon" or t["hand"] == "ballon": _lijf.position.y -= 7.0 + roundf(sin(_tel * 1.7) * 3.0)
	if licht_gouden:                                              # niemand is volmaakt
		_lijf.self_modulate = Color(1.22, 1.12, 0.8).lerp(Color(1.05, 1.0, 0.9), 0.5 + 0.5 * sin(_tel * 2.0))
		if fmod(_tel, 0.5) < delta: for c: Node in get_parent().get_children(): if c.has_method("glans"): c.glans(vlak().position + vlak().size * Vector2(randf(), randf()))
	for slot: String in _ding:
		var s: Sprite2D = _ding[slot]
		if s.material != _lijf.material: s.material = _lijf.material
		var w: Array = _wieg[slot]
		var duw := -gaat.x * 2.2 / maxf(delta, 0.01) * 0.05 + sin(_tel * 2.3 + slot.length()) * 1.5 + wankel * sin(_tel * 3.1) * 60.0
		w[1] += (-VEER * w[0] - REM * w[1] + duw) * delta
		w[0] = clampf(w[0] + w[1] * delta, -0.7, 0.7)
		var id: String = t[slot]
		if slot == "voet":
			if "rolt" in Regels.ding(id)["is"] and id == "bal": s.rotation = 0.0
			s.position.x = roundf(sin(_tel * 3.1) * (2.5 if "rolt" in Regels.ding(id)["is"] else 0.6))
		else: s.rotation = snappedf(w[0], 0.045)
		_leeft(slot, id, s, delta, gaat.length() > 0.2)

## Wat een ding uit zichzelf doet.
func _leeft(slot: String, id: String, s: Sprite2D, delta: float, loopt_nu: bool) -> void:
	var d := Regels.ding(id)
	if "nat" in d["is"]:
		_druppel -= delta
		if _druppel < 0.0:
			_druppel = randf_range(0.18, 0.5)
			_spat("druppel", ding_vlak(slot).get_center() + Vector2(randf_range(-9, 9), 8), 1)
			if randf() < 0.22: _wieg[slot][1] += 9.0 * signf(randf() - 0.5)      # hij spartelt
	if id == "plant" and loopt_nu:
		_druppel -= delta
		if _druppel < 0.0:
			_druppel = 0.22
			_spat("kruimel", ding_vlak(slot).get_center(), 3)
			Geluid.speel("ritsel", -16.0)
	if id in ["bel", "wekker"] and absf(_wieg[slot][1]) > 2.6:
		_druppel -= delta
		if _druppel < 0.0:
			_druppel = 0.34
			Geluid.speel("ting", -13.0)
	if d.has("dier"):
		_kijk -= delta
		if _kijk < 0.0:
			_kijk = randf_range(0.7, 1.9)
			_kleed(slot, ["rust", "kijk", "rust", "knipper", "kijk"].pick_random() if id != "hond" or randf() < 0.75 else "kwispelA")
			if id == "hond" and randf() < 0.4: s.flip_h = not s.flip_h

func _spat(soort: String, px: Vector2, n: int) -> void:
	var p := get_parent()
	for c: Node in p.get_children(): if c.has_method("strooi"):
		c.strooi(soort, px, n, 3.0)
		return

func _loop(delta: float) -> void:
	super(delta)
	if int(t["benen"]) == 1: _lijf.position.y = -roundf(absf(sin(_gang * PI)) * 9.0)
	if int(t["benen"]) == 0:
		_lijf.position.y = -roundf(absf(sin(_gang * PI)) * 3.0)
		_lijf.scale.x = 1.0 - 0.1 * absf(sin(_gang * PI))
	elif _lijf.scale.x != 1.0: _lijf.scale.x = 1.0

func _stop() -> void:
	_lijf.scale.x = 1.0
	super()
