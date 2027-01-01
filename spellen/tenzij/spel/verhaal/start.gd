# SPDX-License-Identifier: GPL-3.0-or-later
class_name Start
extends Race
## De startsteiger, in verhaal 3: hoofdstukje 3 (de start, overdag), 4 (de streep, 's avonds) en 5 (regel 1, met de maan). Wie waar ligt, de vlaggen, het water dat terugslaat, en de bordjes die omklappen.
const KADE_JIJ := Vector2(126, 330)
const KADE_MAATJE := Vector2(86, 336)
const KADE_REIGER := Vector2(206, 334)
const KADE_BEVER := Vector2(238, 346)
var naambord: Race.Naambord
var borden := {}                        ## bord2 en bord3 -> Opschrift
var schildpad: Node2D
var vlag_eraf := false

## Iedereen op zijn plaats. `in_boot`: jij en Puntkomma zitten in het bad, Raaf in zijn band, Otter op zijn plank.
func klaar(in_boot := true, avond := false) -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] in ["tribune", "molen", "boeien"])}, true)
	Opschrift.hang_in(w, Rect2(76, 58, 120, 34), "De Grote Race", 22.0, Color("7d3329")).z_index = w.ding("bord1")["s"].z_index + 1
	borden["bord2"] = Opschrift.hang_in(w, Rect2(7, 260, 46, 24), "88", 24.0, Color("7d3329"))
	borden["bord3"] = Opschrift.hang_in(w, Rect2(213, 260, 46, 24), "212" if not avond else "300", 24.0, Color("1d3f45"))
	for b: String in borden: borden[b].z_index = w.ding(b)["s"].z_index + 1
	if avond:
		w.zet_beeld("lantaarn", "lantaarn#aan")
		w.toon_ding("streep", false)
	naambord = Race.Naambord.hang(w, Vector2(136, 265), naam(), w.ding("badkuip")["s"].z_index + 1, 52.0)
	erbij["jij"].append(naambord)
	_vlagnaam = Opschrift.hang_in(w, Rect2(170, 183, 21, 13), LaanBallon.zonder(naam()), 10.0, Color("2f6e73"))      # zoals Uil hem borduurde
	_vlagnaam.z_index = w.ding("vlag")["s"].z_index + 1
	erbij["jij"].append(_vlagnaam)
	w.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	w.zet_dier({"id": "otter", "plaat": "otter", "staplek": "otter", "houding": "zit"})
	w.zet_dier({"id": "raaf", "plaat": "raaf", "staplek": "raaf", "houding": "leest"})
	if in_boot: aan_boord()
	else:
		aan_wal = {"speler": true, "puntkomma": true}
		r.figuur.zet_neer(px(KADE_JIJ))
	if rijmde("soldaat") and not avond: w.zet_beeld("soldaatje", "soldaatje#staat")
	if rijmde("tomaat"): w.zet_beeld("tomaat", "tomaat", true)

## Jouw vlag aan de stang van de douche: "droog", "nat", "zakdoek", of "" (weg).
var _vlagnaam: Opschrift
func vlag(hoe: String) -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("vlag", hoe != "")
	if hoe != "": r.wereld.zet_beeld("vlag", "vlag#" + hoe, true)
	if is_instance_valid(_vlagnaam): _vlagnaam.visible = hoe == "droog"

func aan_boord() -> void:
	var w := r.wereld
	aan_wal = {}
	w.haal_weg("maatje")
	w.zet_dier({"id": "puntkomma", "plaat": "wezel", "staplek": "voorin_bad"})
	r.figuur.draai(0)
	r.figuur.zet_neer(w.staplek("in_bad"))
	w.til_op(r.figuur, "in_bad")

## Schildpad drijft op zichzelf: je ziet haar schild, haar kop, en de naam die er met krijt op staat.
func zet_schildpad(waar: Vector2) -> void:
	schildpad = zet("schildpad", "schildpad", waar, 0)
	if schildpad == null: return
	schildpad.z_index = r.wereld.ding("badkuip")["s"].z_index - 2
	schildpad.scale = Vector2.ONE * ver_weg(waar.y)
	drijft(schildpad, false, 7.0)

## Hoe verder op de rivier, hoe kleiner.
func ver_weg(y: float) -> float: return clampf(lerpf(0.76, 1.0, (y - 165.0) / 80.0), 0.72, 1.0)

## Iemand ligt in het water: onder de waterlijn zie je hem niet, en daar ligt een kring omheen. `diep`: zoveel kunstpixels van hem zitten eronder.
func drijft(n: Node2D, breed := false, diep := 16.0) -> void:
	uit_het_water(n)
	var q := Kring.new()
	q.naam = "r_waterkring_breed" if breed else "r_waterkring"
	q.position = Vector2(0, 1.0 - diep)
	n.add_child(q)
	var d := Duik.new()
	d.n = n
	d.diep = diep
	n.add_child(d)
	n._schaduw.visible = false
func uit_het_water(n: Node2D) -> void:
	for c: Node in n.get_children(): if c is Kring or c is Duik: c.queue_free()
	n.lijf().region_enabled = false
	n._schaduw.visible = true
class Duik extends Node:
	var n: Node2D
	var diep := 16.0
	func _process(_delta: float) -> void:
		if is_queued_for_deletion() or not is_instance_valid(n): return
		var l: Sprite2D = n.lijf()
		if l.texture == null: return
		l.region_enabled = true
		l.region_rect = Rect2(0, 0, l.texture.get_width(), clampf(-diep - l.offset.y - l.position.y, 0.0, l.texture.get_height()))
class Kring extends Sprite2D:
	var naam := "r_waterkring"
	var _t := randf()
	var _nr := -1
	func _init() -> void:
		centered = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 1
	func _process(delta: float) -> void:
		_t += delta
		var nr := int(_t * 2.2) % 2
		if nr == _nr: return
		_nr = nr
		var q := Platen.plaat("spul", "%s#%d" % [naam, nr])
		texture = q.tex
		offset = q.schuif

func letters(b: String, t: String) -> void: if borden.has(b) and is_instance_valid(borden[b]): borden[b].zet(t)

## Zijn vleugel in het water, en een klap: het water komt op jouw vlag (of op wat je erboven houdt).
func spat() -> void:
	r.doe("raaf", "wijs", 700)
	r.hoor("plonsje")
	r.deeltjes("druppel", Vector2(66, 246), 6, 10.0)
	await r.pauze(0.25)
	r.hoor("golf", -2.0)
	await film("spat", ["spat#0", "spat#1", "spat#2", "spat#3"], 0.13)

## Regel 212: het water bij zijn band komt uit zichzelf omhoog, over zijn eigen vlaggetje heen.
func golf() -> void:
	r.hoor("golf")
	await film("golf", ["golf#0", "golf#1", "golf#2", "golf#3"], 0.15)
	if not r.op_plek(): return
	r.wereld.zet_beeld("vlagraaf", "vlagraaf#nat", true)
	r.deeltjes("druppel", Vector2(78, 214), 8, 12.0)

func plons(waar: Vector2, sterk := 0.0) -> void:
	if not r.op_plek(): return
	r.hoor("plons", sterk)
	r.deeltjes("druppel", waar - Vector2(0, 12), 12, 18.0)
	var s := plaatje_van("startsteiger", "plons#0", waar, r.wereld.laag(waar) + 6)
	for i in 5:
		if not is_instance_valid(s) or r.gestopt: break
		var q := Platen.ding("startsteiger", "plons#%d" % i)
		s.texture = q.tex
		s.offset = q.schuif
		await r.pauze(0.09)
	if is_instance_valid(s): s.queue_free()

# ------------------------------------------------------------------ de bordjes die omklappen

## De bordjes langs de kade en langs de oevers, van dichtbij naar ver. "voor", "achter" (leeg) of "scheef".
const KLAP := [["r_klapbord1_midden", Vector2(78, 196)], ["r_klapbord2_midden", Vector2(207, 198)], ["r_klapbord3_ver", Vector2(97, 172)], ["r_klapbord1_ver", Vector2(192, 174)], ["r_klapbord2_ver", Vector2(113, 156)], ["r_klapbord3_ver", Vector2(176, 157)]]
var _klap: Array = []
var kant := "voor"
func hang_borden() -> void:
	for q: Array in KLAP:
		var s := plaatje(q[0] + "#voor", q[1], r.wereld.ding("tribune")["s"].z_index + 1)
		_klap.append([s, q[0]])

## Tak-tak-tak, langs de hele kade.
func klap(naar: String, snel := 1.0) -> void:
	if r.gestopt or naar == kant: return
	kant = naar
	var nummers := {"bord2": "88", "bord3": "300"}
	for b: String in ["bord2", "bord3"]:
		if not r.op_plek(): return
		r.wereld.zet_beeld(b, b + "#half")
		letters(b, "")
		r.hoor("klapper", -2.0)
		await r.pauze(0.09 / snel)
		if not r.op_plek(): return
		if naar != "scheef": r.wereld.zet_beeld(b, b)
		if naar == "voor": letters(b, nummers[b])
	for i in _klap.size():
		var s: Sprite2D = _klap[i][0]
		if r.gestopt or not is_instance_valid(s): return
		Race.wissel(s, _klap[i][1] + "#half")
		r.hoor("klapper", -6.0 - i * 2.5)
		await r.pauze(0.08 / snel)
		if is_instance_valid(s): Race.wissel(s, _klap[i][1] + "#" + naar)

## Iemand springt van de kade (of uit zijn boot) in het water, en drijft daar.
func spring_erin(n: Node2D, waar: Vector2, breed := false, diep := 16.0) -> void:
	if r.gestopt or n == null: return
	n.hoogte = 0.0
	n.diep = 0.0
	await schuif(n, waar, 0.55, 46.0)
	if r.gestopt or not is_instance_valid(n): return
	r.dan(func() -> void: await plons(waar))
	n.scale = Vector2.ONE * ver_weg(waar.y)
	drijft(n, breed, diep)
