# SPDX-License-Identifier: GPL-3.0-or-later
class_name Erf
extends RefCounted
## Verhaal 3: op het erf. Haan is hees, en zijn lied ligt in vier stukken (verhalen/uitgeschreven/hup-3.md; waar elke tekening staat: productie/gaten-hup.md).
## Wat de vijf hoofdstukjes samen hebben: de zon, het licht, de kom en de brokken, en de kleine dingen om te vinden.
##   Erf.klaar([...])                voor r.begin("erf"): alleen de grapjes die bij dit verhaal horen, en wat dit hoofdstukje erbij zet
##   e.zet_klaar("avond")            erin: de zon staat waar hij hoort
##   await e.zon("scheef")           hij komt op: recht, scheef, om (ondersteboven), half, rolt. "weg" = hij zakt, en het wordt weer schemer
##   e.leg("sok#0", waar)            een los ding uit het vel van de tekenaar
##   await e.in_de_kom("ke_eend")    een brok rolt de kom in, tok, en zegt wat hij is
const VEL := "hup_spul3"
const LIED := ["ku_koe", "ke_eend", "le_schaap", "ku_geit"]
const ZON := Vector2(209, 99)            ## hier staat hij als hij op is
const ZAKT := 84.0                       ## zoveel lager is hij achter de heuvel
const HEUVEL := 189.0                    ## tot hier loopt de strook met de heuvel (`einder`) waar hij achter zakt
const PAAL := Vector2(141, 195)          ## boven op de paal: daar staat Haan
const KOM := Vector2(135, 366)
const NEUS := Vector2(66, 250)           ## op de neus van Koe, als de staldeur openstaat
const IN_KOM := {"ku_koe": Vector2(104, 343), "ke_eend": Vector2(138, 336), "le_schaap": Vector2(165, 345), "ku_geit": Vector2(126, 352)}
const PLAAT := {"recht": "zon#0", "half": "zon#0", "scheef": "zon#1", "om": "zon#2", "rolt": "zon#0"}
const KNIPPER := {"recht": "zon_knipper", "half": "zon_knipper", "scheef": "zon_knipper_scheef", "om": "zon_tong"}

var r: Regie
var stand := "weg"                       ## van de zon
var brok := {}                           ## brok -> zijn plaatje op het erf
var kom: Array = []
var randje: Sprite2D
var _op := Vector2(0, ZAKT)
var _draai := 0.0

func _init(regie: Regie) -> void: r = regie

static func klaar(extra: Array = []) -> void:
	var p := Platen.plek("erf")
	p["grapjes"] = p["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] == "luik") + extra

func zet_klaar(zon_nu := "weg") -> void:
	for d: String in ["nest", "emmer"]: r.wereld.toon_ding(d, false)      # waar de emmer staat zit Eend
	r.vak = Rect2(0, 192, 270, 74)       # de bollen hangen voor de paal, onder Haan: zo blijft de zon vrij
	stand = zon_nu
	_op = Vector2(0, ZAKT if zon_nu == "weg" else 40.0 if zon_nu == "half" else 0.0)
	if zon_nu != "weg": r.wereld.zet_beeld("zon", PLAAT[zon_nu])
	_zet_zon()
	r.wereld.toon_ding("zon", zon_nu != "weg")

# ------------------------------------------------------------------ de zon en het licht

func _zet_zon() -> void:
	if not r.op_plek(): return
	var d: Dictionary = r.wereld.ding("zon")
	d["schuif"] = _op
	r.wereld.schuif_op(d)
	var s: Sprite2D = d["s"]
	s.rotation = _draai
	var hoog := HEUVEL - (ZON.y + _op.y - 78.0)                # de strook met de heuvel is maar smal: wat daar onderuit zou steken gaat eraf
	s.region_enabled = _draai == 0.0 and hoog < 156.0
	s.region_rect = Rect2(0, 0, 156, clampf(hoog, 1.0, 156.0))

## dag, avond (net voor de zon) of nacht. Het vloeit in elkaar over.
func licht(soort: String) -> void:
	if not r.op_plek() or r.wereld.licht == soort: return
	var z: Sprite2D = r.wereld.ding("zon")["s"]                 # de wereld maakt van alles wat er staat een schim die wegvloeit: niet van de zon, die is al ergens anders
	var was := z.visible
	z.visible = false
	r.wereld.zet_licht(soort)
	z.visible = was
	for s: Variant in _donkert.keys(): if is_instance_valid(s): verf(s)

## Wat wij er zelf bij zetten en bij het erf hoort (het stro, de kromme paal) wordt net zo donker als de rest. Wat je kunt aantikken blijft helder.
var _donkert := {}
func verf(s: Sprite2D) -> void:
	_donkert[s] = true
	s.material = r.wereld.licht_voor(false)

func _ga(naar: Vector2, s: float, hoe := Tween.TRANS_BACK, kant := Tween.EASE_OUT) -> void:
	if Hoofd.rust:
		_op = naar
		_zet_zon()
		return
	var van := _op
	var t := r.wereld.create_tween()
	t.tween_method(func(g: float) -> void:
		_op = van.lerp(naar, g)
		_zet_zon(), 0.0, 1.0, s).set_trans(hoe).set_ease(kant)
	await t.finished
	if r.gestopt or not r.op_plek(): await r._nooit

func zon(hoe: String, s := 0.9) -> void:
	if r.gestopt or not r.op_plek(): return
	_weg_randje()
	if hoe == "weg":
		if stand != "weg": await _zakt()
		return
	if stand != "weg": await _zakt(0.35, false)
	stand = hoe
	_op = Vector2(0, ZAKT)
	_draai = 0.0
	licht("dag" if hoe != "half" else "avond")                # eerst het licht, dan de zon: wat er al staat vloeit als een schim door het nieuwe heen
	r.wereld.zet_beeld("zon", PLAAT[hoe])
	_zet_zon()
	r.hoor("glinster", -8.0)
	if hoe == "rolt":
		await _rolt()
		return
	await _ga(Vector2(0, 40.0 if hoe == "half" else 0.0), s)

func _zakt(s := 0.7, donker := true) -> void:
	r.hoor("zwiep", -14.0)
	await _ga(Vector2(_op.x, ZAKT), s, Tween.TRANS_QUAD, Tween.EASE_IN)
	stand = "weg"
	if r.op_plek(): r.wereld.toon_ding("zon", false)
	if donker: licht("avond")

## Als een bal over de heuvel, van links naar rechts, en er aan de andere kant af.
func _rolt() -> void:
	if Hoofd.rust:
		stand = "weg"
		r.wereld.toon_ding("zon", false)
		licht("avond")
		return
	r.hoor("schuif", -6.0)
	var t := r.wereld.create_tween()
	t.tween_method(func(g: float) -> void:
		_op = Vector2(lerpf(-250.0, 110.0, g), 2.0 - sin(g * PI) * 26.0 + absf(sin(g * PI * 3.0)) * -10.0)
		_draai = g * TAU * 1.5
		_zet_zon(), 0.0, 1.0, 2.1)
	await t.finished
	if r.gestopt or not r.op_plek(): await r._nooit
	r.hoor("plof", -4.0)
	stand = "weg"
	_draai = 0.0
	r.wereld.toon_ding("zon", false)
	licht("avond")

## Tik op de zon: hij knippert. Hangt hij ondersteboven, dan steekt hij zijn tong uit, en die gaat dan omhoog.
func knipper() -> void:
	if not KNIPPER.has(stand) or stand == "weg" or not r.op_plek(): return
	var s: Sprite2D = r.wereld.ding("zon")["s"]
	Regie.wissel(s, VEL, KNIPPER[stand])
	r.hoor("plop", -10.0)
	var nu := stand
	await r.pauze(0.5 if nu != "om" else 1.1)
	if r.op_plek() and stand == nu: r.wereld.zet_beeld("zon", PLAAT[nu])

## Het randje licht achter de heuvel: de zon is er nog niet. 0 = een streepje, 1 en 2 = hij komt bijna.
func zet_randje(hoe: int) -> void:
	if not r.op_plek(): return
	if randje == null or not is_instance_valid(randje):
		randje = Regie.beeld(VEL, "zon_randje#0")
		randje.position = Vector2(209, 137)
		r.wereld.toneel().add_child(randje)
		r.wereld.toneel().move_child(randje, r.wereld.ding("zon")["s"].get_index() + 1)
	Regie.wissel(randje, VEL, "zon_randje#%d" % hoe)
func _weg_randje() -> void:
	if randje != null and is_instance_valid(randje): randje.queue_free()
	randje = null

## Iedereen wil de zijne, en de zon tolt de hele lucht door.
func tolt() -> void:
	if Hoofd.rust or not r.op_plek(): return
	r.hoor("zwiep")
	var t := r.wereld.create_tween()
	t.tween_method(func(g: float) -> void:
		_op = Vector2(sin(g * TAU) * -72.0 - sin(g * PI) * 30.0, -sin(g * TAU * 2.0) * 22.0)
		_draai = g * TAU * 3.0
		_zet_zon(), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	await t.finished
	if r.gestopt or not r.op_plek(): await r._nooit
	_draai = 0.0
	_op = Vector2.ZERO
	_zet_zon()

# ------------------------------------------------------------------ losse dingen

## Een ding uit het vel van de tekenaar, ergens op het erf. Met `id` kun je het aantikken (Regie.erbij).
func leg(naam: String, waar: Vector2, id := "", vel := VEL) -> Sprite2D:
	if not r.op_plek(): return null
	var s := Regie.beeld(vel, naam)
	s.position = waar
	s.z_index = r.wereld.laag(waar)
	r.wereld.toneel().add_child(s)
	if id != "": r.erbij(id, s)
	return s

func haal(id: String) -> void:
	var s: Variant = r.spul.get(id, brok.get(id))
	r.eraf(id)
	if s != null and is_instance_valid(s): s.queue_free()

## Het plaatje van een brok: gewoon, "_roze" (half geoefend) of "_rood" (weer van Haan); hij zingt of is stil.
static func brokplaat(b: String, kleur := "", zingt := false) -> String: return "%s%s#%d" % [Regie.BROK[b], kleur, int(zingt)]

func zet_brok(b: String, waar: Vector2, kleur := "") -> Sprite2D:
	if brok.has(b) and is_instance_valid(brok[b]): haal(b)
	var s := leg(brokplaat(b, kleur), waar, b)
	if s != null: brok[b] = s
	return s

## Een brok zegt wat hij is, met zijn mond open, en hupst ervan.
func zing(b: String, kleur := "", wacht := true, klank := "", db := 0.0) -> void:
	var s: Sprite2D = brok.get(b)
	if r.gestopt: return
	var pad := "woord/" + (klank if klank != "" else b)
	if s != null and is_instance_valid(s):
		Regie.wissel(s, VEL, brokplaat(b, kleur, true))
		if not Hoofd.rust:
			s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.3).from(Vector2(1.12, 0.86)).set_trans(Tween.TRANS_BACK)
	var duur := 0.0
	if not Hoofd.rust and not Hoofd.vlug:
		Geluid.stem(pad, db)
		duur = Geluid.stem_duur()
	if wacht: await r.pauze(clampf(duur - 0.05, 0.62, 2.4))      # hij zegt het helemaal: het *kuuu* van Koe duurt ruim twee tellen, en rolde hij meteen door dan brak hij zichzelf af
	else: await r.pauze(0.45)                                    # vlug achter elkaar, op de maat van kukeleku: van elk alleen het begin
	if s != null and is_instance_valid(s): Regie.wissel(s, VEL, brokplaat(b, kleur))

## Hij rolt of hupst over de grond, van punt naar punt, en draait onderweg.
func rolt(s: Sprite2D, punten: Array, hoog := 12.0, s_per := 0.4, draait := true) -> void:
	for p: Vector2 in punten:
		if s == null or not is_instance_valid(s) or r.gestopt: return
		if Hoofd.rust:
			s.position = p
			continue
		var van := s.position
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void:
			s.position = van.lerp(p, g) - Vector2(0, sin(g * PI) * hoog)
			if draait: s.rotation = g * TAU * signf(p.x - van.x + 0.01), 0.0, 1.0, s_per)
		await t.finished
		if not is_instance_valid(s): return
		s.rotation = 0.0
		if r.op_plek(): s.z_index = r.wereld.laag(s.position)
		r.hoor("plof", -12.0)

# ------------------------------------------------------------------ de kom: die gaat met het kind mee

func zet_kom(vol: Array = [], rood := false) -> void:
	if not r.op_plek(): return
	for naam: String in ["kom_groot", "kom_groot_voor"]:
		var s := Regie.beeld(VEL, naam)
		s.position = KOM
		s.z_index = 3800 if naam == "kom_groot" else 3880
		r.wereld.toneel().add_child(s)
		kom.append(s)
	r.erbij("kom", kom[1])
	for b: String in vol:
		zet_brok(b, IN_KOM[b], "_rood" if rood else "")
		brok[b].z_index = 3800 + int(IN_KOM[b].y - 320.0)

func weg_kom() -> void:
	r.eraf("kom")
	for s: Sprite2D in kom: if is_instance_valid(s): s.queue_free()
	kom.clear()

func tril_kom(hard := 1.0) -> void:
	r.hoor("klonk", -14.0)
	if Hoofd.rust: return
	for s: Sprite2D in kom: if is_instance_valid(s): s.create_tween().tween_method(func(g: float) -> void: s.rotation = sin(g * 46.0) * 0.03 * hard * (1.0 - g), 0.0, 1.0, 0.6)

## Het brok hupst de kom in: tok, en het zegt wat het is.
func in_de_kom(b: String, tussen: Array = []) -> void:
	var s: Sprite2D = brok.get(b)
	if s == null or not is_instance_valid(s): return
	await rolt(s, tussen, 12.0, 0.36)
	if not is_instance_valid(s) or not r.op_plek(): return
	s.z_index = 3800 + int(IN_KOM[b].y - 320.0)
	await rolt(s, [IN_KOM[b]], 46.0, 0.55)
	if not r.op_plek(): return
	s.z_index = 3800 + int(IN_KOM[b].y - 320.0)
	r.hoor("klonk", -2.0)
	tril_kom(0.7)
	await zing(b)

## Alle brokken tegelijk, in een boog naar een punt: Haans snavel in, of eruit.
func vliegen(l: Array, naar: Vector2, s := 0.6) -> void:
	r.hoor("zwiep", -2.0)
	for i in l.size():
		var b: Sprite2D = brok.get(l[i])
		if b == null or not is_instance_valid(b) or Hoofd.rust: continue
		var van := b.position
		b.z_index = 3900
		var t := b.create_tween()
		t.tween_interval(i * 0.05)
		t.tween_method(func(g: float) -> void:
			b.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 40.0)
			b.scale = Vector2.ONE * lerpf(1.0, 0.25, g), 0.0, 1.0, s)
	await r.pauze(s + l.size() * 0.05 if not Hoofd.rust else 0.1)
	for b: String in l: haal(b)
	for b: String in l: brok.erase(b)

# ------------------------------------------------------------------ Koe op de paal

const KROM := [Vector2(141, 193), Vector2(144, 195), Vector2(148, 199), Vector2(153, 204)]      ## de top van de paal: recht, en steeds krommer
var paal: Sprite2D
## Koe staat met vier poten op een plek waar er een past. `krom` = hoe ver de paal buigt, 0 tot 3.
func koe_op_de_paal(krom: int, houding := "") -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("paal", false)
	if paal == null or not is_instance_valid(paal):
		paal = leg("paal_krom#0", Vector2(141, 253))
		paal.z_index = r.wereld.laag(Vector2(141, 196)) - 8
		verf(paal)
	Regie.wissel(paal, VEL, "paal_krom#%d" % krom)
	if not "koe" in r.kijkt_niet: r.kijkt_niet.append("koe")
	if r.dier("koe") == null or r.dier("koe").plaat != "koe@paal":
		r.zet("koe", KROM[krom], 0)
		r.kleed("koe", "koe@paal")
	var d := r.dier("koe")
	d.zet_schaduw(false)
	d.houding = houding
	d.zet_neer(r.voxel(KROM[krom]))

## Waar Haan staat als hij boven op haar kop staat.
func op_koe() -> Vector2:
	var d := r.dier("koe")
	if d == null: return PAAL
	var a := Platen.anker("dieren", "koe@paal/" + ("slaaptA" if d.houding == "slaapt" else "rust"), "kop", 0)
	return d.voet() + (a if a != Vector2.INF else Vector2(16, -46))

# ------------------------------------------------------------------ de dieren en het stro

## Een bosje stro om in te liggen, op een andere plek dan het stro dat er al ligt.
func stro(waar: Vector2) -> void:
	if not r.op_plek(): return
	var q := Platen.ding("erf", "strooi#0")
	for i in 2:
		var s := Sprite2D.new()
		s.texture = q.tex
		s.centered = false
		s.offset = q.schuif
		s.position = waar + Vector2(i * 7 - 3, i * 5)
		s.flip_h = i == 1
		s.z_index = 1
		r.wereld.toneel().add_child(s)
		verf(s)

## Haan haalt adem: zijn borst wordt twee keer zo groot. Dan gaat zijn snavel open, en er komt bijna niets: k... k...
func probeer(keer: int, groot := 1.14) -> void:
	var d := r.dier("haan")
	if d == null: return
	d.houding = "borst"
	r.hoor("blaas", -6.0)
	groei("haan", groot, 0.7)
	await r.pauze(0.85)
	if not is_instance_valid(d): return
	d.houding = "open"
	for i in keer:
		if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("klank/k")
		if randje != null: zet_randje(mini(2, i + 1))
		await r.pauze(0.34)
	groei("haan", 1.0, 0.25)
	if randje != null: zet_randje(0)
	if is_instance_valid(d): d.houding = ""

func groei(wie: String, naar: float, s: float) -> void:
	var d := r.dier(wie)
	if d == null: return
	if Hoofd.rust: d.lijf().scale = Vector2.ONE * naar
	else: d.create_tween().tween_property(d.lijf(), "scale", Vector2.ONE * naar, s).set_trans(Tween.TRANS_SINE)

## Het lied klinkt uit Haans snavel, stuk voor stuk, met de stemmen van wie ze vond; of met zijn eigen stem.
func kraait(lied: Array, s := 0.42) -> void:
	var d := r.dier("haan")
	for b: String in lied:
		if d != null and is_instance_valid(d): d.doe("kraait", int(s * 1000.0))
		if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("woord/" + b)
		await r.pauze(s)

## De schaduwen van de zon: lang en schuin, onder het dier, en ze lopen mee. Aantikken kan ook: "schaduw_koe".
var schim := {}
func schaduwen(wie: Array, grond := {}) -> void:           # grond = waar hij op de grond valt, van wie ergens bovenop staat
	for id: String in wie:
		var d := r.dier(id)
		if d == null: continue
		var s := Regie.beeld("hup_schaduw", id + "#rust")
		s.z_as_relative = false
		s.z_index = 1
		if grond.has(id): s.position = (grond[id] as Vector2) - d.voet()
		d.add_child(s)
		d.move_child(s, 0)
		d.zet_schaduw(false)
		schim[id] = s
		r.erbij("schaduw_" + id, s, 0.0)
		if not Hoofd.rust: s.create_tween().tween_property(s, "modulate:a", 1.0, 0.8).from(0.0)

func geen_schaduwen() -> void:
	for id: String in schim:
		r.eraf("schaduw_" + id)
		if is_instance_valid(schim[id]): schim[id].queue_free()
		if r.dier(id) != null: r.dier(id).zet_schaduw(true)
	schim.clear()

## Hij schiet recht, blijft even zo, en zakt weer scheef.
func recht(id: String) -> void:
	var s: Sprite2D = schim.get(id)
	if s == null or not is_instance_valid(s) or Hoofd.rust: return
	r.hoor("boing", -10.0)
	var t := s.create_tween()
	t.tween_property(s, "rotation", 1.25, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.7)
	t.tween_property(s, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

## Iedereen houdt zijn kop net zo scheef als de zon.
func koppen(wie: Array, hoek: float) -> void:
	for id: String in wie:
		var d := r.dier(id)
		if d == null: continue
		if Hoofd.rust: d.lijf().rotation = hoek
		else: d.create_tween().tween_property(d.lijf(), "rotation", hoek, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
