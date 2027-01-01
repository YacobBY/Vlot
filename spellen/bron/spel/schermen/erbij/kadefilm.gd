# SPDX-License-Identifier: GPL-3.0-or-later
class_name KadeFilm
extends Control
## De acht tellen van "erbij geweest" (verhaal 2, hoofdstuk 7): de pont komt aan, Otter gooit het touw, en wie er afstapt. Wat er gebeurt staat in `d`; wat het kind zich herinnert is net zo'n lijstje, en dan speelt
## precies dat. Ze zien er allebei even echt uit.
##   f.d = KadeFilm.ECHT       f.t = 3.2 (tellen)       f.kijk = Rect2(0, 70, 270, 250)   welk stuk van de kade je ziet, in kunstpixels
const ECHT := {"eerst": "bakker", "koffers": 2, "kinderen": 3, "vlag": "groen", "meeuw": "bank", "poot": "links", "vuurtoren": "hoed"}
const DUUR := 8.0
const WEG := [Vector2(196, 206), Vector2(160, 246), Vector2(96, 292), Vector2(20, 338), Vector2(-40, 372)]      ## van de pont af, en de kade op
const LANDT := {"paal": Vector2(235, 276), "bank": Vector2(194, 272), "dak": Vector2(74, 150)}
const GELUID := [[0.3, "toeter", -8.0], [2.2, "touw", -4.0], [2.9, "hout", -8.0], [3.2, "stap_steen_1", -10.0], [3.9, "stap_steen_2", -10.0], [4.6, "vleugels", -8.0], [4.9, "stap_steen_1", -12.0], [5.7, "stap_steen_2", -14.0]]
var d := ECHT
var t := -1.0
var kijk := Rect2(0, 0, 270, 360)
var _vast: Array = []                    ## wat altijd op de kade staat: [textuur, stuk, plek, diepte]
var _klok := 0.0

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var p := Platen.plek("pontkade")
	for q: Dictionary in p["dingen"]:
		if q["id"] in ["pont", "fles", "meeuwtje", "lichtjes", "vogel", "golven", "krabje", "rook", "luik"]: continue
		_erbij(p, q, q["plaat"])
	_erbij(p, {"x": 37.0, "z": 69.0, "y": 10}, "luik#open")
func _erbij(p: Dictionary, q: Dictionary, naam: String) -> void:
	var g := Platen.ding("pontkade", naam)
	if g == null: return
	var voet := Platen.op_plek(p, q["x"], q["z"], q["y"])
	_vast.append([g.tex.atlas, g.tex.region, voet + g.schuif, voet.y if not q.get("ver", false) else -1.0])

func _process(delta: float) -> void:
	_klok += delta
	queue_redraw()

static func _pad(u: float) -> Vector2:
	var n := WEG.size() - 1
	var i := clampi(int(u * n), 0, n - 1)
	return (WEG[i] as Vector2).lerp(WEG[i + 1], clampf(u * n - i, 0.0, 1.0))

func _draw() -> void:
	var f := size.x / kijk.size.x
	draw_set_transform(-kijk.position * f, 0.0, Vector2(f, f))
	draw_texture(Platen.beeld("pontkade", "achter"), Vector2.ZERO)
	var l: Array = _vast.duplicate()
	var s := maxf(0.0, t)
	# de pont schuift aan, van de overkant
	var g := clampf(s / 2.1, 0.0, 1.0)
	var aan := Vector2(-34, -58) * (1.0 - (1.0 - (1.0 - g) * (1.0 - g)))
	var pont := Platen.ding("pontkade", "pont#" + str(int(_klok * 1.6) % 2))
	var pv := Vector2(205, 193) + aan
	l.append([pont.tex.atlas, pont.tex.region, pv + pont.schuif, 205.0 + aan.y])
	_dier(l, "otter@pont", "wijs" if s > 2.1 and s < 3.3 else "rust", 0 if d["poot"] == "links" else 3, Vector2(206, 200) + aan, 206.0 + aan.y)
	# wie er afstapt, en in welke volgorde
	var rij: Array = ["bakker", "zeehond"]
	var kinderen := int(d["kinderen"])
	if d["eerst"] == "zeehond": rij = ["zeehond", "bakker"]
	if d["eerst"] == "kind": rij = ["kind0", "bakker", "zeehond"]
	for i in kinderen: if not "kind%d" % i in rij: rij.append("kind%d" % i)
	var start := 3.0
	for wie: String in rij:
		var u := (s - start) / 3.1
		start += 0.72 if not wie.begins_with("kind") else 0.46
		if u <= 0.0 or u >= 1.0: continue
		var p := _pad(u)
		var h: String = ["loopA", "loopM", "loopB", "loopM"][int(s * 8.0 + start * 3.0) % 4]
		if wie == "bakker":
			_dier(l, "bever", h, 3, p, p.y)
			_plaat(l, "bron_spul", "mandje", p + Vector2(-15, -24), p.y + 0.1)
		elif wie == "zeehond":
			_dier(l, "zeehond", h, 3, p, p.y)
			var wip := absf(sin(s * 9.0)) * 1.5
			for k in int(d["koffers"]): _plaat(l, "klein", "koffer/" + ["rood", "blauw", "geel"][k], p + [Vector2(-19, -2), Vector2(19, -4), Vector2(0, -46)][k] - Vector2(0, wip), p.y + (0.2 if k != 1 else -0.2))
		else:
			var n := int(wie.trim_prefix("kind"))
			var naam: String = ["geit", "haas", "das", "krantenmuis"][n] if n < kinderen - 1 else "hamster"      # de kleinste loopt achteraan
			_klein(l, naam, h, 3, p, p.y)
	# de vlag op de snackbar, Meeuw, en wat er achter de vuurtoren zit
	_plaat(l, "klein", "vlag/%s#%d" % [d["vlag"], int(_klok * 6.0) % 4], Vector2(108, 158), 240.0)
	var m: Vector2 = LANDT[d["meeuw"]]
	if s > 4.4:
		var w := clampf((s - 4.4) / 1.1, 0.0, 1.0)
		if w < 1.0: _dier(l, "meeuw@foto", "vliegA" if fmod(s, 0.26) < 0.13 else "vliegB", 3, (m + Vector2(90, -130)).lerp(m, 1.0 - (1.0 - w) * (1.0 - w)), 900.0)
		else: _dier(l, "meeuw@foto", "kijk" if fmod(s, 1.4) < 0.7 else "rust", 3, m, 900.0)
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
	if d["vuurtoren"] != "niets" and s > 5.9 and s < 7.6:
		var zak := clampf((s - 6.3) / 1.2, 0.0, 1.0) * 9.0
		if d["vuurtoren"] == "hoed":
			var h := Platen.plaat("bron_spul", "hoed_ver#0")
			var r := h.tex.region
			r.size.y = maxf(0.0, r.size.y - maxf(0.0, zak - 2.0))
			draw_texture_rect_region(h.tex.atlas, Rect2(Vector2(134, 110.0 + zak), r.size), r)
		else:
			draw_rect(Rect2(138, 100.0 + zak, 1, 18.0 - zak), Color("4a3b52"))
			draw_rect(Rect2(139, 101.0 + zak, 5, minf(4.0, 17.0 - zak)), Color("c9564a"))
	for q: Array in l: draw_texture_rect_region(q[0], Rect2((q[2] as Vector2).round(), (q[1] as Rect2).size), q[1])
	# het touw: uit zijn linker- of zijn rechterpoot, en dan om de bolder
	if s > 2.2:
		var hand := Vector2(206, 200) + aan + Vector2(15 if d["poot"] == "links" else -15, -22)
		var naar := Vector2(211, 226)
		var w := clampf((s - 2.2) / 0.7, 0.0, 1.0)
		var punt := hand.lerp(naar, w) - Vector2(0, sin(w * PI) * 26.0)
		if w >= 1.0: hand = Vector2(197, 212)
		var lijn := PackedVector2Array()
		for i in 9: lijn.append(hand.lerp(punt, i / 8.0) + Vector2(0, sin(i / 8.0 * PI) * (4.0 - 9.0 * sin(w * PI) if w < 1.0 else 3.0)))
		draw_polyline(lijn, Color("3a2a24"), 2.6)
		draw_polyline(lijn, Color("dcb983"), 1.4)
	draw_set_transform(Vector2.ZERO)

func _dier(l: Array, wie: String, h: String, k: int, p: Vector2, diep: float) -> void:
	var q := Platen.dier(wie.get_slice("@", 0), h, k, wie.get_slice("@", 1) if wie.contains("@") else "")
	if q != null: l.append([q.tex.atlas, q.tex.region, p + q.schuif, diep])
func _klein(l: Array, wie: String, h: String, k: int, p: Vector2, diep: float) -> void:
	var n := "%s/%s/%d" % [wie, h, k]
	_plaat(l, "klein", n if Platen.heeft("klein", n) else "%s/rust/%d" % [wie, k], p, diep)
func _plaat(l: Array, vel: String, naam: String, p: Vector2, diep: float) -> void:
	var q := Platen.plaat(vel, naam)
	if q != null: l.append([q.tex.atlas, q.tex.region, p + q.schuif, diep])
