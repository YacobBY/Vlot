# SPDX-License-Identifier: GPL-3.0-or-later
class_name Toneel
extends Node2D
## Een plek met alles wat erop staat, in kunstpixels. Er zijn er twee tegelijk (ui/doek.gd): de plek zoals hij echt is, en dezelfde plek zoals een getuige hem vertelt.
##   t.zet("praatplein", true)                          leeg de plek in, bij avondlicht of overdag
##   t.toon("touw", false)   t.beeld("cel", "cel#1")    een ding weg, of een ander plaatje ervan
##   t.zet_dier("geit", "geit@cafe", Vector2(46, 66), 0, "slaapt")      t.dier("geit").doe("schrik")
##   t.zet_gat("gat", {...})                            een wit gat met precies de vorm van een dier of een ding
##   t.wie_op(p)                                        "gat:luiaard", "dier:geit", "ding:touw" of "": wat ligt er op deze kunstpixel bovenop?
## De plaat is 270 x 360, met 120 rijen lucht erboven; (0, 0) is linksboven in de plaat, dus de lucht is negatief.

const Dier := preload("res://schermen/wereld/dier.gd")
const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const GAT := preload("res://ui/gat.gdshader")
const MAAT := Vector2(270, 480)
const LUCHT := 120.0
const RUIM := 7                          ## kunstpixels: zo ver naast iets kleins telt een vinger nog als raak

var plek := {}
var avond := false
var dingen := {}                         ## id -> {g, s: Sprite2D, px, lus, ms, naam, bezig}
var dieren := {}                         ## id -> Dier
var gaten := {}                          ## id -> {s: Sprite2D, uit: bool, past: String}
var deel := Deeltjes.new()
var bui: Bui
var klok: Klok
var _achter: Sprite2D
var _boven: Sprite2D
var _voor: Sprite2D
var _tijd := 0.0
var _licht: ShaderMaterial               ## voor dingen, 's avonds
var _licht_dier: ShaderMaterial          ## dieren zijn dan minder donker

func _init() -> void:
	position = Vector2(0, LUCHT)
	_boven = _plaat(-1)
	_boven.position = Vector2(0, -LUCHT)
	_achter = _plaat(-1)
	_voor = _plaat(Dier.VOOR)
	deel.z_index = Dier.VOOR + 2
	add_child(deel)

func _plaat(z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.z_index = z
	add_child(s)
	return s

func zet(id: String, avond_ := false) -> void:
	leeg()
	plek = Platen.plek(id)
	avond = avond_ and Platen.beeld(id, "avond") != null
	_achter.texture = Platen.beeld(id, "avond" if avond else "achter")
	_boven.texture = Platen.beeld(id, "boven_avond" if avond else "boven")
	_voor.texture = Platen.beeld(id, "voor")
	_licht = Avondlicht.materiaal(plek, true) if avond else null
	_licht_dier = Avondlicht.materiaal(plek, false, 0.55) if avond else null
	_voor.material = Avondlicht.materiaal(plek, false) if avond else null
	for d: Dictionary in plek.get("dingen", []):
		var s := _plaat(0 if d.get("ver", false) else Dier.laag(Platen.diepte(d["x"], d["z"], d.get("d", 0))))
		s.position = Platen.op_plek(plek, d["x"], d["z"], d["y"])
		dingen[d["id"]] = {"g": d, "s": s, "px": s.position, "lus": d["beeld"] if d.get("lus", false) else [d["plaat"]], "ms": maxf(30.0, d.get("ms", 200)), "naam": "", "bezig": false}
		_beeld(dingen[d["id"]], dingen[d["id"]]["lus"][0])

func leeg() -> void:
	for id: String in dingen: dingen[id]["s"].queue_free()
	for id: String in dieren: if is_instance_valid(dieren[id]): dieren[id].queue_free()
	for id: String in gaten: gaten[id]["s"].queue_free()
	dingen.clear()
	dieren.clear()
	gaten.clear()
	if klok != null and is_instance_valid(klok): klok.queue_free()
	klok = null
	regen("")

# ------------------------------------------------------------------ dingen

func heeft(id: String) -> bool: return dingen.has(id) and dingen[id]["s"].visible and dingen[id]["naam"] != "niets"

func toon(id: String, ja := true) -> void:
	if not dingen.has(id): return
	var d: Dictionary = dingen[id]
	d["s"].visible = ja
	if ja and str(d["naam"]).begins_with("niets"):       # in plek.json staat het er nog niet: dan zijn eerste eigen plaatje
		for n: String in [id + "#0", id + "#dicht", id]: if Platen.heeft_ding(plek["id"], n):
			beeld(id, n)
			break

func beeld(id: String, naam: String) -> void:
	if not dingen.has(id): return
	dingen[id]["lus"] = [naam]
	_beeld(dingen[id], naam)

func _beeld(d: Dictionary, naam: String) -> void:
	if d["naam"] == naam or d.get("los", false): return
	if not Platen.heeft_ding(plek["id"], naam): return
	d["naam"] = naam
	var s: Sprite2D = d["s"]
	var nacht := naam + "@avond"
	if avond and d["g"].has("avond") and naam == d["g"]["beeld"][0]: nacht = str(d["g"]["avond"])
	var eigen := avond and Platen.heeft_ding(plek["id"], nacht)
	var q := Platen.ding(plek["id"], nacht if eigen else naam)
	s.texture = q.tex
	s.offset = q.schuif
	s.material = _licht if avond and not eigen else null

## Het plaatje van een ding schuift zo ver van zijn plek (kunstpixels).
func schuif(id: String, v: Vector2) -> void: if dingen.has(id): dingen[id]["s"].position = dingen[id]["px"] + v.round()

func px(id: String) -> Vector2:
	if dieren.has(id): return dieren[id].position
	return dingen[id]["px"] if dingen.has(id) else Vector2.INF

## Waar het te zien is, in kunstpixels. Leeg als het er niet is.
func vlak_van(id: String) -> Rect2:
	if gaten.has(id): return _vlak(gaten[id]["s"])
	if dieren.has(id) and is_instance_valid(dieren[id]): return dieren[id].vlak()
	if heeft(id): return _vlak(dingen[id]["s"])
	return Rect2()

static func _vlak(s: Sprite2D) -> Rect2: return Rect2(s.position + s.offset, s.texture.get_size()) if s.texture != null else Rect2(s.position, Vector2.ZERO)

## Een los ding krijgt een ander plaatje uit zijn vel (de slinger draait, het zeil bolt op).
func wissel(id: String, naam: String) -> void:
	if not dingen.has(id) or not dingen[id].get("los", false): return
	var q := Platen.plaat(str(dingen[id]["vel"]), naam)
	if q == null: return
	dingen[id]["naam"] = naam
	dingen[id]["s"].texture = q.tex
	dingen[id]["s"].offset = q.schuif

## Iets wat niet bij de plek hoort: een plaatje uit een vel in beeld/ (zet_ding("taart", "klopt", "taart", Vector2(44, 212), 1400)).
func zet_ding(id: String, vel: String, naam: String, waar: Vector2, laag := -1) -> Sprite2D:
	weg_ding(id)
	var q := Platen.plaat(vel, naam)
	if q == null: return null
	var s := _plaat(laag if laag >= 0 else Dier.laag(waar.y - (plek["oorsprong"][1] as float)))
	s.texture = q.tex
	s.offset = q.schuif
	s.position = waar
	s.material = _licht_dier if avond else null
	dingen[id] = {"g": {}, "s": s, "px": waar, "lus": [naam], "ms": 200.0, "naam": naam, "bezig": true, "los": true, "vel": vel}
	return s
## Hetzelfde, met een plaat die al in de hand ligt (een knipsel dat op de keien blijft liggen).
func zet_plaat(id: String, q: Platen.Plaat, waar: Vector2, laag: int) -> Sprite2D:
	weg_ding(id)
	var s := _plaat(laag)
	s.texture = q.tex
	s.offset = q.schuif
	s.position = waar
	s.material = _licht_dier if avond else null
	dingen[id] = {"g": {}, "s": s, "px": waar, "lus": [id], "ms": 200.0, "naam": id, "bezig": true, "los": true, "vel": ""}
	return s
func weg_ding(id: String) -> void:
	if not dingen.has(id): return
	dingen[id]["s"].queue_free()
	dingen.erase(id)

## De wijzers van de torenklok, op elk tijdstip: de plaat heeft er maar twee.
func zet_klok(uur: int, minuut: float, waar: Vector2, laag: int) -> Klok:
	if klok == null or not is_instance_valid(klok):
		klok = Klok.new()
		add_child(klok)
	klok.position = waar
	klok.z_index = laag
	klok.uur = uur
	klok.minuut = minuut
	return klok

class Klok extends Node2D:
	const R := Vector2(15.5, -8.3)       ## naar de drie, op de scheve muur
	const OP := Vector2(0, -15.5)        ## naar de twaalf
	const KLEUR := Color("4b4568")
	var uur := 3
	var grote := true                    ## is de grote wijzer er nog?
	var minuut := 0.0:
		set(w):
			minuut = w
			queue_redraw()
	func _wijzer(deel: float, lang: float, dik: float) -> void:
		var h := deel * TAU
		var p := (R * sin(h) + OP * cos(h)) * lang
		draw_line(-p * 0.18, p, KLEUR, dik)
	func _draw() -> void:
		_wijzer((uur % 12 + minuut / 60.0) / 12.0, 0.66, 4.0)
		if grote: _wijzer(minuut / 60.0, 1.0, 2.6)
		draw_rect(Rect2(-2, -2, 4, 4), KLEUR)
		draw_rect(Rect2(-1, -1, 2, 2), Color("f0c060"))

# ------------------------------------------------------------------ dieren

func zet_dier(id: String, plaat: String, waar: Variant, kijkt := 0, houding := "", hoogte := 0.0) -> Node2D:
	haal_weg(id)
	var v: Vector2 = waar if waar is Vector2 else sta(str(waar))
	var d := Dier.maak(plek, id, plaat, v, kijkt)
	add_child(d)
	d.hoogte = hoogte
	d.zet_neer(v)
	if avond: d.zet_materiaal(_licht_dier)
	d.houding = houding
	dieren[id] = d
	return d

func dier(id: String) -> Node2D: return dieren[id] if dieren.has(id) and is_instance_valid(dieren[id]) else null
func haal_weg(id: String) -> void:
	if dier(id) != null: dieren[id].queue_free()
	dieren.erase(id)

## Een staplek van de plek, als voxel.
func sta(naam: String) -> Vector2:
	var s: Array = plek.get("staan", {}).get(naam, [0, 0, 0])
	return Vector2(s[0], s[1])

func loop(id: String, naar: Variant) -> void:
	var d := dier(id)
	if d == null: return
	var v := PackedVector2Array()
	for q: Variant in (naar if naar is Array else [naar]): v.append(q if q is Vector2 else sta(str(q)))
	await d.ga(v)

# ------------------------------------------------------------------ het witte gat

## Een gat in het papier, in de vorm van {"dier": "luiaard", "houding": "hangt", "kijkt": 0}, {"ding": "zeil"} of {"vel": "klopt_ding", "plaat": "snoer"}, met zijn voet op "px" (kunstpixels) of
## "waar" (een staplek). Zonder "laag" ligt het voor alles.
func zet_gat(id: String, g: Dictionary) -> void:
	var q: Platen.Plaat
	if g.has("dier"):
		var p := str(g["dier"])
		q = Platen.dier(p.get_slice("@", 0), str(g.get("houding", "rust")), int(g.get("kijkt", 0)), p.get_slice("@", 1) if p.contains("@") else "")
	elif g.has("vel"): q = Platen.plaat(str(g["vel"]), str(g["plaat"]))
	else: q = Platen.ding(plek["id"], str(g["ding"]))
	if q == null: return
	if gaten.has(id): gaten[id]["s"].queue_free()
	var s := _plaat(int(g.get("laag", Dier.VOOR - 1)))
	s.texture = q.tex
	s.offset = q.schuif
	if g.has("px"): s.position = Vector2(g["px"][0], g["px"][1])
	else:
		var v := sta(str(g["waar"]))
		s.position = Platen.op_plek(plek, v.x, v.y)
	s.material = ShaderMaterial.new()
	s.material.shader = GAT
	gaten[id] = {"s": s, "uit": false, "past": str(g.get("past", "")), "plaat": q}

func haal_gat(id: String) -> void:
	if not gaten.has(id): return
	gaten[id]["s"].queue_free()
	gaten.erase(id)

## Uitgeknipt: nu is het een echt gat, en zie je erdoorheen hoe het werkelijk is.
func knip_uit(id: String) -> void:
	if not gaten.has(id): return
	gaten[id]["uit"] = true
	gaten[id]["s"].material.set_shader_parameter("kleur", Color(0, 1, 0))

static var _knipsels := {}
## Het stuk dat uit een gat komt: dezelfde vorm in wit papier, met een rafelrandje. `getekend` = de tekening staat er nog op, met een randje papier eromheen.
static func knipsel(q: Platen.Plaat, getekend := false) -> Platen.Plaat:
	var k := str(q.tex.atlas.resource_path) + str(q.tex.region) + ("+" if getekend else "")
	if _knipsels.has(k): return _knipsels[k]
	var bron := _uit_bestand(q.tex.atlas).get_region(Rect2i(q.tex.region))
	bron.convert(Image.FORMAT_RGBA8)
	var b := bron.get_width()
	var h := bron.get_height()
	if getekend: return _met_tekening(k, q, bron, b, h)
	var uit := Image.create_empty(b + 2, h + 2, false, Image.FORMAT_RGBA8)
	var dekt := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and bron.get_pixel(x, y).a > 0.5
	for y in h + 2: for x in b + 2:
		if dekt.call(x - 1, y - 1):
			var rand: bool = not (dekt.call(x - 2, y - 1) and dekt.call(x, y - 1) and dekt.call(x - 1, y - 2) and dekt.call(x - 1, y))
			uit.set_pixel(x, y, Color("e9dcc0") if rand else Color("fffefa") if (x * 7 + y * 13) % 29 else Color("f4ecd8"))
		elif dekt.call(x - 2, y - 1) or dekt.call(x, y - 1) or dekt.call(x - 1, y - 2) or dekt.call(x - 1, y): uit.set_pixel(x, y, Color("7d5c3e"))
	var p := Platen.Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = ImageTexture.create_from_image(uit)
	p.tex.region = Rect2(0, 0, b + 2, h + 2)
	p.schuif = q.schuif - Vector2.ONE
	_knipsels[k] = p
	return p

static func _met_tekening(k: String, q: Platen.Plaat, bron: Image, b: int, h: int) -> Platen.Plaat:
	var uit := Image.create_empty(b + 6, h + 6, false, Image.FORMAT_RGBA8)
	var dekt := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and bron.get_pixel(x, y).a > 0.5
	for y in h: for x in b: if dekt.call(x, y) and not (dekt.call(x - 1, y) and dekt.call(x + 1, y) and dekt.call(x, y - 1) and dekt.call(x, y + 1)):      # eerst de rand, dan het papier, dan de tekening
		for d in range(3, 0, -1): for v: Vector2i in [Vector2i(d, 0), Vector2i(-d, 0), Vector2i(0, d), Vector2i(0, -d), Vector2i(d - 1, 1), Vector2i(1 - d, 1), Vector2i(d - 1, -1), Vector2i(1 - d, -1)]:
			var p := Vector2i(x + 3, y + 3) + v
			var was := uit.get_pixelv(p)
			if d == 3 and was.a < 0.5: uit.set_pixelv(p, Color("7d5c3e"))
			elif d < 3: uit.set_pixelv(p, Color("fffefa"))
	for y in h: for x in b: if bron.get_pixel(x, y).a > 0.5: uit.set_pixel(x + 3, y + 3, bron.get_pixel(x, y))
	var p := Platen.Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = ImageTexture.create_from_image(uit)
	p.tex.region = Rect2(0, 0, b + 6, h + 6)
	p.schuif = q.schuif - Vector2(3, 3)
	_knipsels[k] = p
	return p

func plaat_van_gat(id: String) -> Platen.Plaat: return gaten[id]["plaat"] if gaten.has(id) else null

# ------------------------------------------------------------------ wat ligt hier?

static var _dekt := {}

static func _dekking(vel: Texture2D) -> BitMap:
	var k := vel.resource_path if vel.resource_path != "" else str(vel.get_instance_id())
	if not _dekt.has(k):
		_dekt[k] = BitMap.new()
		_dekt[k].create_from_image_alpha(_uit_bestand(vel), 0.5)
	return _dekt[k]

## Het beeld zoals het in het bestand zit (een .ctex: 56 bytes, en dan een webp): teruglezen uit de grafische kaart houdt een browser op.  (Uit wereld.gd van Baab.)
static func _uit_bestand(vel: Texture2D) -> Image:
	if vel is CompressedTexture2D:
		var b := FileAccess.get_file_as_bytes((vel as CompressedTexture2D).load_path)
		var i := Image.new()
		if b.size() > 60 and b.slice(56, 60).get_string_from_ascii() == "RIFF" and i.load_webp_from_buffer(b.slice(56)) == OK: return i
	return vel.get_image()

static func raakt(s: Sprite2D, p: Vector2) -> bool:
	if s.texture == null or not s.texture is AtlasTexture: return false
	var q := (p - s.position - s.offset).floor()
	if not Rect2(Vector2.ZERO, s.texture.get_size()).has_point(q): return false
	return _dekking((s.texture as AtlasTexture).atlas).get_bitv(Vector2i((s.texture as AtlasTexture).region.position + q))

## Wat er bovenop ligt op deze kunstpixel; ligt er niets, dan wat er vlak naast ligt. `alleen` = kijk alleen hiernaar.
func wie_op(p: Vector2, alleen: Array = []) -> String:
	for ruim: int in [0, 3, RUIM, RUIM * 2]:
		var beste := ""
		var z := -100
		for naam: String in _alles():
			var id := naam.get_slice(":", 1)
			if not alleen.is_empty() and not id in alleen: continue
			if ruim > RUIM and alleen.is_empty(): continue
			var laag := 0
			var raak := false
			for k: Vector2 in ([Vector2.ZERO] if ruim == 0 else [Vector2(ruim, 0), Vector2(-ruim, 0), Vector2(0, ruim), Vector2(0, -ruim)]):
				if naam.begins_with("dier:"):
					var d: Node2D = dieren[id]
					raak = raak or d.visible and raakt(d.lijf(), p + k - d.position)
					laag = d.z_index
				else:
					var s: Sprite2D = (gaten if naam.begins_with("gat:") else dingen)[id]["s"]
					raak = raak or s.visible and raakt(s, p + k)
					laag = s.z_index
			if raak and laag > z:
				z = laag
				beste = naam
		if beste != "": return beste
	return ""

func _alles() -> Array[String]:
	var uit: Array[String] = []
	for id: String in gaten: if not gaten[id]["uit"]: uit.append("gat:" + id)
	for id: String in dieren: if dier(id) != null: uit.append("dier:" + id)
	for id: String in dingen: if heeft(id): uit.append("ding:" + id)
	return uit

# ------------------------------------------------------------------ leven

func _process(delta: float) -> void:
	_tijd += delta * 1000.0
	for id: String in dingen:
		var d: Dictionary = dingen[id]
		if d["lus"].size() > 1 and not d["bezig"]: _beeld(d, d["lus"][int(_tijd / d["ms"]) % d["lus"].size()])

## Een grapje van de plek: kleine dingen die iets doen als je ze aantikt (plek.json). true = er was er een.
func grapje(id: String, p := Vector2.INF) -> bool:
	for g: Dictionary in plek.get("grapjes", []):
		var vak: Array = g.get("vlak", [])
		if g.get("ding", "") != id and not (id == "" and vak.size() == 4 and p != Vector2.INF and Rect2(vak[0], vak[1], vak[2], vak[3]).has_point(p)): continue
		var d: Dictionary = dingen.get(g.get("ding", ""), {})
		if not d.is_empty() and (d["bezig"] or not d["s"].visible): return true
		_grapje(g, d)
		return true
	return false

func _grapje(g: Dictionary, d: Dictionary) -> void:
	if not d.is_empty(): d["bezig"] = true
	if Geluid.bestaat(str(g.get("geluid", ""))): Geluid.speel(str(g["geluid"]), -4.0)
	for s: Dictionary in g.get("doet", []):
		if not is_inside_tree(): return
		var ms := float(s.get("ms", s.get("wacht", 0)))
		if s.has("geluid") and Geluid.bestaat(str(s["geluid"])): Geluid.speel(str(s["geluid"]), -4.0)
		if s.has("deeltjes"): deel.strooi(str(s["deeltjes"]), _vlak(d["s"]).get_center() if not d.is_empty() else Vector2(g["vlak"][0] + g["vlak"][2] * 0.5, g["vlak"][1] + g["vlak"][3] * 0.5), 8, 12.0)
		if d.is_empty():
			if ms > 0.0: await _wacht(ms)
			continue
		if s.has("beeld"): _beeld(d, str(s["beeld"]))
		if s.has("weg"): d["s"].visible = false
		if s.has("terug"):
			d["s"].position = d["px"]
			d["s"].visible = true
		if s.has("schud"):
			for i in 8:
				d["s"].position = d["px"] + Vector2(roundf(sin(i * 2.2) * float(s["schud"])), 0)
				await _wacht(40)
			d["s"].position = d["px"]
		if s.has("schuif"):
			var van: Vector2 = d["s"].position
			for i in 12:
				d["s"].position = (van + Vector2(s["schuif"][0], s["schuif"][1]) * smoothstep(0.0, 1.0, (i + 1) / 12.0)).round()
				await _wacht(ms / 12.0)
			ms = 0.0
		if ms > 0.0: await _wacht(ms)
	if not d.is_empty():
		d["bezig"] = false
		_beeld(d, d["lus"][0])

func _wacht(ms: float) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	await get_tree().create_timer(ms / 1000.0).timeout

# ------------------------------------------------------------------ het regent pijpenstelen

func regen(wat: String) -> void:
	if bui != null and is_instance_valid(bui): bui.queue_free()
	bui = null
	if wat == "": return
	bui = Bui.new()
	bui.z_index = Dier.VOOR + 1
	add_child(bui)

## Lange witte pijpen die uit de lucht vallen, stuiteren en blijven liggen: zo gaat dat als het pijpenstelen regent.
class Bui extends Node2D:
	const AANTAL := 26
	var _p: Array = []                   ## [x, y, hoek, v, draai, stuitert]
	var _beeld: Texture2D
	func _init() -> void:
		_beeld = Dier.teken([
			".............................KK.", "............................KWWK", ".KKKKKKKKKKKKKKKKKKKKKKKKKKKKWWK", "KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWsK",
			".KKKKKKKKKKKKKKKKKKKKKKKKKKKsssK", "............................KsK.", ".............................K.."], {"K": Color("5a3d2e"), "W": Color("fffdf2"), "s": Color("d8c49a")})
		for i in AANTAL: _p.append([randf() * 300.0 - 10.0, randf() * 560.0 - 260.0, 0.0, 0.0, 0.0, 0])
		for q: Array in _p: _nieuw(q, q[1])
	func _nieuw(q: Array, y := -170.0) -> void:
		q[0] = randf() * 300.0 - 10.0
		q[1] = y
		q[2] = PI * 0.5 + randf_range(-0.25, 0.1)
		q[3] = randf_range(230.0, 320.0)
		q[4] = 0.0
		q[5] = 0
		q.resize(7)
		q[6] = randf_range(150.0, 350.0)        # tot deze rij valt hij
	func _process(delta: float) -> void:
		for q: Array in _p:
			q[1] += q[3] * delta
			q[2] += q[4] * delta
			if q[5] > 0: q[3] += 620.0 * delta
			if q[1] > q[6]:
				if q[5] == 0:
					q[5] = 1
					q[1] = q[6]
					q[3] = -120.0
					q[4] = randf_range(-9.0, 9.0)
				elif q[3] > 0.0: _nieuw(q)
		queue_redraw()
	func _draw() -> void:
		for q: Array in _p:
			draw_set_transform(Vector2(q[0], q[1]).round(), snappedf(q[2], PI / 16.0))
			draw_texture(_beeld, Vector2(-16, -4))
		draw_set_transform(Vector2.ZERO)
