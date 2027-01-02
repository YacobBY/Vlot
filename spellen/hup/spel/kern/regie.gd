# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje van Hup. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat.  (Naar de regie van Los, maar zonder lezen: hier klinkt en beweegt alles.)
##   await r.begin("beekweg", {...}, klaarzet)                  naar de plek
##   await r.zeg(["hoi_krul", "ik_ben_krul"])                   iemand zegt iets (verhaal/zinnen.json), met een ballon met plaatjes; verder als de stem klaar is
##   await r.tik("krul", ["tik_op_mijn_huisje"])                wacht op een tik op dit dier of ding
##   await r.bollen(["s", "oe", "p"], "krul")                   de klanken komen uit zijn mond en blijven hangen (ui/harmonica.gd)
##   var w := await r.tot_geplakt(["soep"], hints, anders)      het kind plakt ze; `anders` zegt wat er gebeurt als het iets anders werd. Dat is nooit fout
##   await r.haas_zegt("haas_ik_ga_naar_das", [...])            Haas rent langs; wat hij zei blijft hangen als een dichte harmonica, en het kind trekt hem open
##   await r.hup()                                              Krul een duim verder, met een zilveren spoor achter zich
##   await r.brokken(["ku_koe", "ke_eend", ...], waar_vandaan)  hele stukken van een lied, elk met een eigen mond en een eigen stem; r.leg_lied() wacht tot ze goed liggen
##   r.erbij("sok", plaatje)                                    een los ding dat je kunt aantikken, en met r.breng("sok", "geit", hints) naar iemand toe sleept
## Hints komen vanzelf na HINT_S tellen stilte. Nooit zegt iemand dat iets fout was. Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`).
## Zolang er geen opname is van een zin (stem/nl/<id>.ogg) mompelt het dier hem: een toontje per lettergreep, in zijn eigen tempo. Krul heel traag, Haas razendsnel.

signal _nooit()                         ## komt nooit: wie hierop wacht staat stil. Zo houdt een gestopt verhaal op waar het was, en raakt het niets meer aan van een plek die al weg is

const HINT_S := 5.0
const ADEM_S := 0.28
const LETTER_S := 0.06                  ## een zin zonder opname duurt minstens zo lang per letter
const TEMPO := {"krul": 0.36, "eend": 0.15, "haas": 0.07, "das": 0.17, "geit": 0.30, "mier": 0.14, "haan": 0.2, "koe": 0.3, "schaap": 0.26}      ## s per lettergreep
const KLINKER := "aeiouy"
const VAK := Rect2(0, 112, 270, 100)    ## hier hangen de bollen, in kunstpixels van de plek: boven het weggetje, onder het huis van Das
const WIL := {"soep": "soep", "pen": "pen", "pan": "pan", "pet": "pet", "boot": "papierboot", "weg": "hup", "maan": "volle_maan", "das": "das"}      ## wat er in de denkballon staat als dit woord gemaakt moet worden
## Vanaf verhaal 2 staat het er niet meteen: eerst luisteren. Werd het iets anders, dan laat de ballon het toch zien.
const HELPT := {"mat": "mat", "maan": "volle_maan", "zwaar": "krul", "lamp": "lamp", "mier": "mier", "zee": "water", "bus": "bus", "toet": "muziek", "tuis": "huis", "kom": "kom", "nuu": "haan", "meer": "zon", "blau": "ster", "dag": "zwaai"}
const PLAAT := {"krul": "krul", "eend": "eend", "haas": "haas", "das": "das", "poes": "hup_poes", "muis": "hup_muis"}

var gestopt := false
var nummer := 1
var wereld: Scherm
var harm: Harmonica
var ballon: Ballonnetje
var denk: Ballonnetje                   ## wat iemand wil, als plaatje: dat blijft hangen tot het er is. Zo weet een kind waar het naartoe werkt, ook zonder geluid
var _wil := ""
var _wil_wie := ""
var spoor: Spoor
var stappen: Array[String] = []         ## alles wat al geweest is, voor proeven
var geplakt: Array[String] = []         ## en alles wat het kind plakte
var vak := VAK                          ## waar de bollen nu mogen hangen
var bij_tik := Callable()               ## f(id): iets kleins bij een tik op een dier of ding, los van waar het verhaal op wacht
var _laag := Control.new()
var _lucht := ColorRect.new()
var _spiegel := TextureRect.new()
var _effen := true
var _terug := Button.new()
var _onderschrift := Label.new()
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _spreekt := ""
var _beurt := 0
var _getikt := ""
var _stil := 0.0
var _hupt := false
var _script: RefCounted

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk                                      # 0 = los spelen met de bollen
	if not Platen._mee.has("geen"): Platen.zet_mee(["geen"])      # geen pijlen: in Hup loopt er niemand weg. Hier, en niet in begin(): het vergeet wat een hoofdstukje op zijn plek erbij zette
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Geluid.zwijg()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func stand() -> Dictionary:
	return {"hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zin": _spreekt, "geplakt": geplakt, "bollen": harm.klanken() if _harm_er() else [], "vast": _harm_er() and harm.vol(), "bezig": _harm_er() and harm.bezig}

func _harm_er() -> bool: return harm != null and is_instance_valid(harm) and harm.visible and not harm.bollen.is_empty()

func vlakken() -> Dictionary:
	var uit := {}
	if not op_plek(): return uit
	if _wacht["soort"] in ["tik", "hou", "houvast", "sleep", "breng"]: uit["doel"] = _vlak_van(_wacht["wat"])
	if _wacht["soort"] == "breng": uit["naar"] = _vlak_van(_wacht["naar"])
	if _wacht["soort"] == "sleep": uit["naar"] = Rect2(uit["doel"].position + Vector2(-60, 24) * wereld.maat(), uit["doel"].size)
	if harm != null: uit.merge(harm.vlakken())
	return uit

func _vlak_van(w: String) -> Rect2:
	var px := px_vlak(w)
	return Rect2(wereld.global_position + wereld.op_scherm(px.position), px.size * wereld.maat())

## Waar dit dier, dit losse ding of dit stuk van de plek is, in kunstpixels van de plek. Leeg = het is er niet.
func px_vlak(w: String) -> Rect2:
	if not op_plek(): return Rect2()
	if dier(w) != null: return dier(w).vlak()
	if spul.has(w):
		if not is_instance_valid(spul[w]) or not spul[w].is_inside_tree() or not spul[w].is_visible_in_tree(): return Rect2()
		return wereld.toneel().get_global_transform().affine_inverse() * spul[w].get_global_transform() * spul[w].get_rect()
	return wereld.vlak_van(w)

func op_plek() -> bool: return not gestopt and wereld != null and is_instance_valid(wereld) and wereld.is_inside_tree()

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

# ------------------------------------------------------------------ wachten

## Wacht tot `klaar` waar is, of zoveel tellen. false = te lang. Is het verhaal gestopt, dan komt hij nooit meer terug.
func tot(klaar: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	var op_tijd := true
	while not gestopt and not klaar.call():
		if t >= seconden:
			op_tijd = false
			break
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		was = nu
	if gestopt: await _nooit
	return op_tijd

func pauze(s: float) -> void: await tot(func() -> bool: return false, s if not Hoofd.vlug else s * 0.35)

## Wacht tot `klaar` waar is. Doet het kind HINT_S lang niets, dan komt de volgende hint (een zin, een paar zinnen, of iets om te laten zien), en daarna begint het weer vooraan.
## `vlug` = de eerste hint komt al na zoveel tellen: voor iets wat het kind nog nooit deed.
func met_hints(klaar: Callable, hints: Array, vlug := HINT_S) -> bool:
	var nr := 0
	_stil = 0.0
	while not gestopt and not klaar.call():
		var was := Time.get_ticks_usec()
		await get_tree().process_frame
		_stil += minf((Time.get_ticks_usec() - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		if _harm_er(): _stil = minf(_stil, harm.stil()) if not Hoofd.rust else _stil
		if _stil < (HINT_S if nr > 0 else vlug) or hints.is_empty() or _spreekt != "": continue
		var h: Variant = hints[nr % hints.size()]
		nr += 1
		if h is Callable: await h.call()
		else: await zeg(h)
		_stil = 0.0
		if _harm_er(): harm.rust_even()
	if gestopt: await _nooit
	return true

# ------------------------------------------------------------------ de plek

func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void:
	if gestopt: return
	Staat.plek = plek
	wereld = await Hoofd.nu.ga("wereld", {"plek": plek, "speler": "", "maatje": ""}.merged(gegevens, true))
	if gestopt: await _nooit
	_laag = Control.new()
	_laag.name = "laag"
	_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wereld.hang_op(_laag)
	_laag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lucht = ColorRect.new()
	_lucht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wereld.add_child(_lucht)
	_spiegel = TextureRect.new()
	_spiegel.flip_v = true
	_spiegel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spiegel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_spiegel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wereld.add_child(_spiegel)
	wereld.lucht_mee = [_lucht, _spiegel]
	wereld._tint_lucht()
	harm = Harmonica.new()
	harm.hide()
	_laag.add_child(harm)
	harm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	harm.gepakt.connect(func() -> void: _stil = 0.0)
	denk = Ballonnetje.new()
	denk.name = "denk"
	denk.denkt = true
	_laag.add_child(denk)
	denk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wil = ""
	ballon = Ballonnetje.new()
	_laag.add_child(ballon)
	ballon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_maak_terug()
	_maak_onderschrift()
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_tik)
	wereld.resized.connect(_leg)
	if not Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	if klaarzet.is_valid(): klaarzet.call()
	_leg()

## De plek staat onderaan en vult de breedte. Is er meer hoogte, dan komt er lucht boven: eerst die van de tekening, en op een heel lange telefoon nog een stuk blauw.
func _leg() -> void:
	if not op_plek(): return
	var heel: Vector2 = Hoofd.nu.size
	var f := heel.x / 270.0
	var over := maxf(0.0, heel.y - heel.x * 4.0 / 3.0)
	var meer := minf(wereld.lucht_erbij(), floorf(over / f + 0.01))
	var rest := maxf(0.0, over - meer * f)
	if absf(wereld.offset_top - rest) > 0.5: wereld.offset_top = rest
	wereld.zet_meer(meer)
	_lucht.visible = rest > 0.5
	_lucht.position = Vector2(0, -rest - 1.0)
	_lucht.size = Vector2(heel.x, rest + 2.0)
	_spiegel.visible = false
	if _lucht.visible:
		_lucht.color = _kleur_boven()
		if not _effen:                                       # geen effen lucht maar een boom of een dak: dan loopt de tekening gespiegeld door
			var a := AtlasTexture.new()
			a.atlas = Platen.beeld(Staat.plek, "boven_avond" if wereld.avond else "boven")
			a.region = Rect2(0, 0, a.atlas.get_width(), minf(a.atlas.get_height(), ceilf(rest / f)))
			_spiegel.texture = a
			_spiegel.size = Vector2(heel.x, a.region.size.y * f)
			_spiegel.position = Vector2(0, -_spiegel.size.y)
			_spiegel.visible = true
			_lucht.size.y = maxf(0.0, rest - 2.0)            # anders ligt er een streepje over de naad
	var k: float = wereld.maat()
	harm.leg(Rect2(0, wereld.op_scherm(Vector2(0, vak.position.y)).y / k, 270, vak.size.y))
	_terug.position = Vector2(8.0 + Hoofd.randen[0], 8.0 + Hoofd.randen[1] - wereld.offset_top)
	_onderschrift.size = Vector2(heel.x - 20.0, 0)
	_onderschrift.position = Vector2(10, wereld.size.y - 54.0 - Hoofd.randen[3])

var _boven_kleur := {}
func _kleur_boven() -> Color:
	var soort: String = Staat.plek + ("/boven_avond" if wereld.avond else "/boven")
	if not _boven_kleur.has(soort):
		var t := Platen.beeld(Staat.plek, soort.get_slice("/", 1))
		var i: Image = wereld._uit_bestand(t) if t != null else null
		_boven_kleur[soort] = [i.get_pixel(3, 0), range(3, i.get_width(), 20).all(func(x: int) -> bool: return i.get_pixel(x, 0).is_equal_approx(i.get_pixel(3, 0)))] if i != null else [Color("83afe3"), true]
	_effen = _boven_kleur[soort][1]
	return _boven_kleur[soort][0]

func _maak_terug() -> void:
	_terug = Button.new()
	_terug.name = "terug"
	_terug.theme_type_variation = "Rond"
	_terug.custom_minimum_size = Vector2(48, 48)
	_terug.size = Vector2(48, 48)
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.pressed.connect(func() -> void: Hoofd.nu.naar_titel())
	_terug.draw.connect(func() -> void:                          # een huisje: naar het begin
		var c := _terug.size * 0.5
		_terug.draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 0), c + Vector2(0, -13), c + Vector2(14, 0)]), Stijl.RAND)
		_terug.draw_rect(Rect2(c + Vector2(-9, 0), Vector2(18, 11)), Stijl.RAND)
		_terug.draw_rect(Rect2(c + Vector2(-3, 3), Vector2(6, 8)), Stijl.PAPIER))
	_laag.add_child(_terug)

## Alleen als een groot mens dat aanzet (Voor grote mensen): wat er gezegd wordt staat dan klein onderaan, om voor te lezen zolang er geen stemmen zijn. Voor het kind staat er nooit tekst.
func _maak_onderschrift() -> void:
	_onderschrift = Label.new()
	_onderschrift.add_theme_font_size_override("font_size", 17)
	_onderschrift.add_theme_color_override("font_color", Stijl.INKT)
	_onderschrift.add_theme_color_override("font_outline_color", Stijl.PAPIER)
	_onderschrift.add_theme_constant_override("outline_size", 8)
	_onderschrift.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onderschrift.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onderschrift.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onderschrift.hide()
	_laag.add_child(_onderschrift)

func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)

## Waar een punt van de plek op de bollen-laag ligt, in kunstpixels.
func op_laag(px: Vector2) -> Vector2: return wereld.op_scherm(px) / wereld.maat()

# ------------------------------------------------------------------ dieren

func dier(id: String) -> Node2D: return wereld.dier(id) if op_plek() else null

## Een dier neerzetten op een punt van het beeld (kunstpixels).
func zet(id: String, px: Vector2, kijkt := 0, houding := "") -> Node2D:
	if not op_plek(): return null
	var v := voxel(px)
	return wereld.zet_dier({"id": id, "plaat": PLAAT.get(id, id), "x": v.x, "z": v.y, "kijkt": kijkt, "houding": houding})

func voxel(px: Vector2) -> Vector2: return Platen.van_plek(wereld.plek, px)

## Een plaat van de tekenaar, met zijn eigen punt: (0, 0) is waar hij staat.
static func beeld(vel: String, naam: String) -> Sprite2D:
	var q := Platen.plaat(vel, naam)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	return s

static func wissel(s: Sprite2D, vel: String, naam: String) -> void:
	var q := Platen.plaat(vel, naam)
	s.texture = q.tex
	s.offset = q.schuif

## Hetzelfde dier op dezelfde plek, maar in iets anders:  r.kleed("krul", "krul@onder")
func kleed(id: String, plaat: String, houding := "") -> Node2D:
	var d := dier(id)
	if d == null or not op_plek(): return null
	return wereld.zet_dier({"id": id, "plaat": plaat, "x": d.voxel.x, "z": d.voxel.y, "kijkt": d.kijkt, "houding": houding})

func doe(id: String, wat: String, ms := 900) -> void: if dier(id) != null: dier(id).doe(wat, ms)

## Loop langs deze punten van het beeld (kunstpixels), zonder te kijken of daar een pad is.
func loop(id: String, punten: Array, kijkt := -1) -> void:
	var d := dier(id)
	if d == null: return
	var l := PackedVector2Array(punten.map(func(p: Vector2) -> Vector2: return voxel(p)))
	await d.ga(l)
	if kijkt >= 0 and is_instance_valid(d): d.draai(kijkt)

## Een sprong naar een punt, in een boog.
func spring(id: String, naar: Vector2, hoog := 24.0, s := 0.42) -> void:
	var d := dier(id)
	if d == null: return
	var v := voxel(naar)
	if Hoofd.rust: return d.zet_neer(v)
	hoor("boing", -6.0)
	var van: Vector2 = d.voxel
	d.vast(true)
	d.toon("juichA" if d.heeft("juichA") else "rust")
	var t := d.create_tween()
	t.tween_method(func(g: float) -> void:
		d.zet_neer(van.lerp(v, g))
		d.lijf().position.y = -roundf(sin(g * PI) * hoog), 0.0, 1.0, s)
	await t.finished
	if is_instance_valid(d): d.vast(false)

## Iedereen een hupje, tegelijk.
func allemaal_hup(ids: Array) -> void:
	hoor("boing", -4.0)
	for id: String in ids: if dier(id) != null: dier(id).opdracht("spring", true)
	await pauze(0.5)

## Waar zijn mond is, op de laag van de bollen.
func bek(id: String) -> Vector2:
	var d := dier(id)
	if d == null: return Vector2(135, 200)
	var a := Platen.anker("dieren", d.atlas() + "/rust", "bek", d.kijkt)
	return op_laag(d.voet() + (a if a != Vector2.INF else Vector2(8, -18)) - Vector2(0, 5))

## Wie praat terwijl hij maar half te zien is: waar zijn kop is, in kunstpixels (Koe steekt alleen haar neus uit de stal).
var mond_van := {}
var praat_zo := {}                      ## en wie met een andere houding praat
func _kop(id: String) -> Vector2:
	var d := dier(id)
	if d == null: return wereld.op_scherm(mond_van[id]) if mond_van.has(id) and op_plek() else Vector2.INF
	var v: Rect2 = d.vlak()
	return wereld.op_scherm(Vector2(v.get_center().x + (v.size.x * 0.22 if d.kijkt in [0, 1] else -v.size.x * 0.22), v.position.y + 2.0 + d.lijf().position.y))

## Dit wil hij: een denkballon met een plaatje, tot wil("").
func wil(naam: String, wie := "krul") -> void:
	if naam == _wil and wie == _wil_wie or not op_plek(): return
	_wil = naam
	_wil_wie = wie
	toon_volgorde("")
	if naam == "": denk.stil()
	else:
		denk.zeg(func() -> Vector2: return _kop(wie), [naam], 0.0)
		hoor("plop", -14.0)

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		if gestopt: return
		await _zeg_een(id)

func _zeg_een(id: String) -> void:
	if not op_plek(): return
	_beurt += 1
	var b := _beurt
	if not (Hoofd.vlug or Hoofd.rust) and Geluid.stem_id().begins_with("woord/"):      # een woord of een brok van het lied dat nog klinkt mag eerst uit: van het *kuuu* van Koe hoorde je anders alleen *ku*
		await tot(func() -> bool: return b != _beurt or Geluid.stem_duur() < 0.05, 2.6)
		if gestopt or b != _beurt: return
	var z := Zinnen.van(id)
	var wie := str(z["wie"])
	_spreekt = id
	var er := ResourceLoader.exists("res://stem/nl/%s.ogg" % id)
	var s := _duur_van(wie, z["tekst"])
	denk.visible = wie != _wil_wie                            # wat hij zegt gaat even voor wat hij denkt
	if dier(wie) != null or mond_van.has(wie):
		ballon.zeg(func() -> Vector2: return _kop(wie), z.get("plaatjes", ["stipjes"]), s)
		if dier(wie) != null: dier(wie).doe(praat_zo.get(wie, "praat"), int(s * 1000.0))
	_zet_onderschrift(z["tekst"], wie)
	if str(z.get("kijk", "")) != "": wijs(z["kijk"])
	if Hoofd.vlug or Hoofd.rust: await pauze(0.5)
	elif er:
		if hol and wie in ["krul", "eend"]: _galm(id)
		await _klink("nl/" + id, func() -> bool: return b != _beurt)
	else: await _mompel(wie, z["tekst"], b)
	if gestopt or b != _beurt: return
	await pauze(ADEM_S * (1.6 if wie == "krul" else 1.0))
	if b == _beurt:
		_spreekt = ""
		if is_instance_valid(ballon): ballon.stil()
		if is_instance_valid(denk): denk.visible = true
		_zet_onderschrift("")

## Iemand roept iets en het plaatje erbij valt om; het verhaal gaat intussen door (Eends stoel).
func zeg_los(id: String, na := 1.0) -> void:
	_zeg_een(id)
	await pauze(na)
	if not op_plek(): return
	ballon.valt_om()
	await pauze(0.45)
	hoor("plof", -6.0)
	await pauze(0.5)

func _zet_onderschrift(t: String, wie := "") -> void:
	if not is_instance_valid(_onderschrift): return
	_onderschrift.visible = t != "" and Staat.instelling("voorlezen", false)
	_onderschrift.text = t if wie == "" else "%s: %s" % [wie.left(1).to_upper() + wie.substr(1), t]
	_onderschrift.reset_size()
	_leg()

func _lettergrepen(tekst: String) -> Array:                  # [hoe lang, een toontje of niet]
	var uit := []
	var in_klinker := false
	var t := tekst.to_lower()
	for i in t.length():
		var k := t[i]
		if k in KLINKER:
			if not in_klinker: uit.append([1.0, true])
			in_klinker = true
		else: in_klinker = false
		if k in ".,!?" and i < t.length() - 1: uit.append([0.55, false])
	return uit

func _duur_van(wie: String, tekst: String) -> float:
	var s := 0.0
	for q: Array in _lettergrepen(tekst): s += q[0] * float(TEMPO.get(wie, 0.16))
	if Staat.instelling("voorlezen", false): return maxf(s, 1.1 + tekst.length() * 0.075)      # een groot mens leest voor: die heeft meer tijd nodig
	return maxf(s, tekst.length() * LETTER_S if wie != "haas" else s)

func _mompel(wie: String, tekst: String, b: int) -> void:
	var l := _lettergrepen(tekst)
	var som := 0.0
	for q: Array in l: som += q[0]
	var maat := _duur_van(wie, tekst) / maxf(1.0, som)
	for q: Array in l:
		if b != _beurt or gestopt: return
		if q[1] and not Staat.instelling("voorlezen", false): Geluid.speel("praat_" + (wie if Geluid.bestaat("praat_" + wie) else "das"))
		await pauze(q[0] * maat)

func _klink(id: String, weg := Callable()) -> void:
	var klaar := [false]
	var af := func(uit: String) -> void: if uit == id: klaar[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem(id)
	await tot(func() -> bool: return klaar[0] or weg.is_valid() and weg.call(), 12.0)
	Geluid.stem_klaar.disconnect(af)

var hol := false                        ## we zijn in het huisje: de stemmen van buiten galmen
func _galm(id: String) -> void:
	for q: Array in [[0.17, -9.0], [0.34, -14.0], [0.52, -19.0]]:
		get_tree().create_timer(q[0]).timeout.connect(func() -> void: if not gestopt: echo(id, 0.0, q[1]))

## Een zin die nog eens klinkt, lager en zachter: van heel diep, of van heel ver.
func echo(id: String, halve := -3.0, db := -8.0) -> void: await echo_pad("nl/" + id, halve, db)
func echo_pad(wat: String, halve := -3.0, db := -8.0) -> void:
	if gestopt or Hoofd.rust or Hoofd.vlug: return
	var pad := "res://stem/%s.ogg" % wat
	if not ResourceLoader.exists(pad): return
	var p := AudioStreamPlayer.new()
	p.stream = load(pad)
	p.pitch_scale = pow(2.0, halve / 12.0)
	p.volume_db = db
	add_child(p)
	p.play()
	await pauze(p.stream.get_length() / p.pitch_scale)
	if is_instance_valid(p): p.queue_free()

## Hier gaat het over: een ring om het ding of het dier, en iedereen kijkt erheen.
func wijs(wat: String) -> void:
	if not op_plek(): return
	var waar := Vector2.INF
	var straal := 24.0
	match wat:
		"dashuis": waar = Vector2(207, 95)
		"damp": waar = Vector2(192, 52)
		"beek", "plas": waar = Vector2(160, 226)
		"bollen", "harmonica", "brokken": waar = vak.get_center()
		"spoor": waar = spoor.plek(maxf(0.0, spoor.ver - 16.0)) if spoor != null else Vector2.INF
		_: if px_vlak(wat).size.x > 0.0: waar = px_vlak(wat).get_center()
	if waar == Vector2.INF: return
	if not wat in ["bollen", "harmonica", "brokken"] and not (wereld.dier(wat) != null and wat == str(Zinnen.van(_spreekt).get("wie", "")) if _spreekt != "" else false): KijkRing.op(wereld, waar, straal)
	for id: String in wereld.dieren(): if id != wat and id != "krul" and not id in kijkt_niet and not wereld.dier(id).loopt(): wereld.dier(id).kijk_naar(waar)
var kijkt_niet: Array[String] = []      ## wie zich niet omdraait als iemand iets aanwijst: Koe, zolang ze op de paal staat

# ------------------------------------------------------------------ tikken

func _op_tik(id: String) -> void:
	if gestopt: return
	_getikt = id
	_stil = 0.0
	if bij_tik.is_valid(): bij_tik.call(id)

## Wacht op een tik op een dier of een ding van de plek.
func tik(wat: String, hints: Array = [], vlug := HINT_S) -> void:
	if gestopt: return
	_wacht = {"soort": "tik", "wat": wat}
	_getikt = ""
	if dier(wat) == null and not spul.has(wat):
		wereld.gegevens["tikbaar"] = [wat]
		wereld.maak_tikbaar()
	_klop_ring([wat])
	var raak := _vang([wat])
	await met_hints(func() -> bool: return _getikt == wat, hints, vlug)
	if is_instance_valid(raak): raak.queue_free()
	if gestopt: return
	wereld.gegevens["tikbaar"] = []
	_wacht = {"soort": "", "wat": ""}

## Wat je mag aantikken is altijd te raken, ook als er iemand half voor staat: over elk ligt zolang een onzichtbaar vlak, iets groter dan hijzelf.
func _vang(wie: Array) -> Control:
	var alles := Control.new()
	alles.name = "raak"
	alles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_laag.add_child(alles)
	alles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if wereld == null or not is_instance_valid(wereld): return alles
	for w: String in wie:
		var v := Control.new()
		alles.add_child(v)
		var px := px_vlak(w)
		if px.size.x <= 0.0: continue
		var k := Rect2(wereld.op_scherm(px.position), px.size * wereld.maat()).grow(5.0 * wereld.maat())
		v.position = k.position
		v.size = k.size
		v.gui_input.connect(func(e: InputEvent) -> void:
			if not Scherm.is_tik(e): return
			v.accept_event()
			hoor("tik", -6.0)
			_op_tik(w))
	return alles

## Zolang het spel op een tik wacht klopt er een ring om wat je mag aantikken. Zijn het er meer, dan om de beurt.
func _klop_ring(wie: Array, soort := "tik") -> void:
	var nr := _klop_nr + 1
	_klop_nr = nr
	var i := 0
	await pauze(0.5)
	while nr == _klop_nr and op_plek() and _wacht["soort"] in [soort, "hou", "houvast"] and not Hoofd.rust:
		var w: String = wie[i % wie.size()]
		i += 1
		var d := dier(w)
		if d != null and not _hupt: KijkRing.op(wereld, d.vlak().get_center(), maxf(20.0, d.vlak().size.x * 0.5))
		elif d == null and px_vlak(w).size.x > 0.0: KijkRing.op(wereld, px_vlak(w).get_center(), 24.0)
		await get_tree().create_timer(1.3 if wie.size() == 1 else 0.9).timeout
var _klop_nr := 0

## Wacht op een tik op een van deze dieren, en geeft wie.
func tik_een(wie: Array, hints: Array = [], voor_de_proef := 0) -> String:
	if gestopt: return ""
	_wacht = {"soort": "tik", "wat": wie[voor_de_proef % wie.size()]}
	_getikt = ""
	_klop_ring(wie)
	var raak := _vang(wie)
	await met_hints(func() -> bool: return _getikt in wie, hints)
	if is_instance_valid(raak): raak.queue_free()
	_wacht = {"soort": "", "wat": ""}
	return _getikt

## Leg je vinger op dit dier en hou hem daar: zolang je dat doet bromt het mee. Geeft hoe lang, in tellen. Een tikje telt ook, als een korte: niemand hoeft te kunnen vasthouden.
func hou(wat: String, hints: Array, vlug := HINT_S) -> float:
	if gestopt: return 0.0
	_wacht = {"soort": "hou", "wat": wat}
	_hou_s = -1.0
	var v := Control.new()
	v.name = "hou"
	_laag.add_child(v)
	var d := dier(wat)
	if d != null:
		var k: Rect2 = Rect2(wereld.op_scherm(d.vlak().position), d.vlak().size * wereld.maat()).grow(14.0 * wereld.maat())
		v.position = k.position
		v.size = k.size
	var mee: Node = preload("res://spelletjes/gemeen/stem.gd").new()
	v.add_child(mee)
	mee.lus("lang_m")
	var sinds := [-1.0]
	v.gui_input.connect(func(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
		v.accept_event()
		_stil = 0.0
		if e.pressed:
			sinds[0] = Time.get_ticks_msec()
			mee.lus_wil = 1.0
			if is_instance_valid(d): d.doe("blij", 400)
		elif sinds[0] >= 0.0:
			mee.lus_wil = 0.0
			_hou_s = maxf(0.35, (Time.get_ticks_msec() - sinds[0]) / 1000.0))
	_klop_ring([wat])
	await met_hints(func() -> bool:
		if sinds[0] >= 0.0 and _hou_s < 0.0:                       # hij bromt: het huisje trilt mee, en na vier tellen is het wel genoeg
			_stil = 0.0
			if is_instance_valid(d): d.lijf().rotation = sin(Time.get_ticks_msec() * 0.05) * 0.035
			if Time.get_ticks_msec() - sinds[0] > 4000.0: _hou_s = 4.0
		return _hou_s >= 0.0, hints, vlug)
	if is_instance_valid(d): d.lijf().rotation = 0.0
	if is_instance_valid(v): v.queue_free()
	_wacht = {"soort": "", "wat": ""}
	return _hou_s
var _hou_s := -1.0

## Sleep een ding een eindje. Het is zwaar: het komt maar half zo vlug mee als je vinger. Een tikje geeft het een duwtje, dus ook wie alleen maar tikt krijgt het weg.
##   ver = zoveel kunstpixels moet het weg zijn        mee(hoe ver, 0 tot 1) = wat je ziet
func sleep(wat: String, ver: float, mee: Callable, hints: Array, vlug := HINT_S) -> void:
	if gestopt: return
	_wacht = {"soort": "sleep", "wat": wat}
	_ver = 0.0
	var v := Control.new()
	v.name = "sleep"
	_laag.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_laag.move_child(v, 0)
	var vast := [false, Vector2.ZERO, 0.0]
	v.gui_input.connect(func(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			v.accept_event()
			if e.pressed:
				var k: Rect2 = Rect2(_vlak_van(wat).position - wereld.global_position, _vlak_van(wat).size).grow(18.0)
				vast[0] = k.has_point(e.position)                   # niet `vast = [...]`: een lambda houdt dan zijn eigen kopie
				vast[1] = e.position
				vast[2] = 0.0
				if vast[0]: hoor("tik", -6.0)
			elif vast[0]:
				if vast[2] < 8.0:
					_ver += ver * 0.26
					hoor("schuif", -4.0)
				vast[0] = false
			_stil = 0.0
		elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and vast[0]:
			var d: float = (e.position - vast[1]).length()
			vast[1] = e.position
			vast[2] += d
			_ver += d / wereld.maat() * 0.5
			_stil = 0.0
			if int(_ver / 9.0) != int((_ver - d / wereld.maat() * 0.5) / 9.0): hoor("schuif", -6.0))
	_klop_ring([wat], "sleep")
	await met_hints(func() -> bool:
		if mee.is_valid(): mee.call(minf(1.0, _ver / ver))
		return _ver >= ver, hints, vlug)
	if is_instance_valid(v): v.queue_free()
	_wacht = {"soort": "", "wat": ""}
var _ver := 0.0

# ------------------------------------------------------------------ losse dingen

## Iets wat niet bij de plek hoort maar wel aan te tikken is: een brok, een sok, een ster. Het vlak loopt mee met het plaatje. r.eraf("sok") = je kunt er niet meer op tikken.
var spul := {}
class Vangvlak extends Control:
	var r: Regie
	var id := ""
	var ruim := 6.0
	func _has_point(p: Vector2) -> bool:
		var v := r.px_vlak(id)
		return v.size.x > 0.0 and Rect2(r.wereld.op_scherm(v.position), v.size * r.wereld.maat()).grow(ruim * r.wereld.maat()).has_point(p)
	func _gui_input(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		accept_event()
		r.hoor("tik", -6.0)
		r._op_tik(id)

## Alleen waar het ding nu is; eenmaal vast gaan alle bewegingen van die vinger hierheen.
class Sleepvlak extends Control:
	var waar := Callable()
	func _has_point(p: Vector2) -> bool: return waar.is_valid() and (waar.call() as Rect2).has_point(p)

func erbij(id: String, s: Sprite2D, ruim := 6.0) -> void:
	eraf(id)
	spul[id] = s
	var v := Vangvlak.new()
	v.name = "vang_" + id
	v.r = self
	v.id = id
	v.ruim = ruim
	_laag.add_child(v)
	_laag.move_child(v, 0)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func eraf(id: String) -> void:
	spul.erase(id)
	var v := _laag.get_node_or_null("vang_" + id)
	if v != null:
		_laag.remove_child(v)
		v.queue_free()

## Sleep een los ding naar iemand toe. Het loopt mee met je vinger; kom je in de buurt, dan is het er. Wie alleen tikt komt er ook: bij elke tik hupst het een eind die kant op.
func breng(wat: String, naar: String, hints: Array, vlug := HINT_S) -> void:
	if gestopt: return
	_wacht = {"soort": "breng", "wat": wat, "naar": naar}
	_gebracht = false
	var v := Sleepvlak.new()
	v.name = "breng"
	v.waar = func() -> Rect2: return Rect2(_vlak_van(wat).position - wereld.global_position, _vlak_van(wat).size).grow(14.0 * wereld.maat()) if op_plek() else Rect2()
	_laag.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vast := [false, Vector2.ZERO, 0.0]
	var er := func() -> bool: return px_vlak(wat).grow(3.0).intersects(px_vlak(naar).grow(-5.0))
	v.gui_input.connect(func(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or not spul.has(wat): return
		var s: Sprite2D = spul[wat]
		if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			_stil = 0.0
			if e.pressed:
				vast[0] = true
				vast[1] = e.position
				vast[2] = 0.0
				if vast[0]: hoor("tik", -6.0)
			elif vast[0]:
				vast[0] = false
				if vast[2] < 8.0:
					var weg: Vector2 = px_vlak(naar).get_center() - px_vlak(wat).get_center()
					var van := s.position
					var doel: Vector2 = van + weg.normalized() * minf(weg.length(), maxf(34.0, weg.length() * 0.4))
					hoor("boing", -10.0)
					var t := s.create_tween()
					t.tween_method(func(g: float) -> void: s.position = van.lerp(doel, g) - Vector2(0, sin(g * PI) * 14.0), 0.0, 1.0, 0.3)
					t.tween_callback(func() -> void: if er.call(): _gebracht = true)
				elif er.call(): _gebracht = true
		elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and vast[0]:
			var d: Vector2 = e.position - vast[1]
			vast[1] = e.position
			vast[2] += d.length()
			s.position = (s.position + d / wereld.maat()).clamp(Vector2(12, 60), Vector2(258, 352))
			s.z_index = 3900
			_stil = 0.0
			if er.call(): _gebracht = true)
	_klop_ring([wat], "breng")
	await met_hints(func() -> bool: return _gebracht, hints, vlug)
	if is_instance_valid(v): v.queue_free()
	_wacht = {"soort": "", "wat": ""}
var _gebracht := false

## Een handje dat een los ding een eind meeneemt naar iemand toe, en het weer terugzet.
func wijs_breng(wat: String, naar: String) -> void:
	if Hoofd.rust or not op_plek() or px_vlak(wat).size.x <= 0.0 or px_vlak(naar).size.x <= 0.0: return
	var k: float = wereld.maat()
	var h := _handje()
	var s: Sprite2D = spul[wat]
	var van := s.position
	var naar_px: Vector2 = van.lerp(van + px_vlak(naar).get_center() - px_vlak(wat).get_center(), 0.62)
	var op := func(p: Vector2) -> Vector2: return wereld.op_scherm(p + px_vlak(wat).get_center() - s.position) - Vector2(8, 2) * k
	h.position = op.call(van) + Vector2(40, 70) * k
	var t := h.create_tween()
	t.tween_property(h, "position", op.call(van), 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(hoor.bind("tik", -6.0))
	t.tween_method(func(g: float) -> void:
		if not is_instance_valid(s) or _gebracht: return
		s.position = van.lerp(naar_px, g)
		h.position = op.call(s.position), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.25)
	t.tween_method(func(g: float) -> void:
		if not is_instance_valid(s) or _gebracht: return
		s.position = naar_px.lerp(van, g)
		h.position = op.call(s.position), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(h, "modulate:a", 0.0, 0.25)
	await t.finished
	if is_instance_valid(h): h.queue_free()

func _handje() -> TextureRect:
	var h := TextureRect.new()
	h.texture = Harmonica.hand()
	h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	h.size = h.texture.get_size() * wereld.maat()
	_laag.add_child(h)
	return h

## Leg je vinger op dit dier. Zolang hij daar ligt gebeurt het; laat je los, dan wacht het, en de volgende keer gaat het verder. Klaar na `tot_s` tellen samen; een tikje telt voor een kwart tel.
##   aan(), uit() = je vinger komt erop, gaat eraf        mee(0 tot 1) = zo ver is het
func hou_vast(wat: String, tot_s: float, aan: Callable, uit: Callable, mee: Callable, hints: Array, vlug := HINT_S) -> void:
	if gestopt: return
	_wacht = {"soort": "houvast", "wat": wat}
	_hou_s = 0.0
	var v := Control.new()
	v.name = "hou"
	_laag.add_child(v)
	var k: Rect2 = Rect2(wereld.op_scherm(px_vlak(wat).position), px_vlak(wat).size * wereld.maat()).grow(16.0 * wereld.maat())
	v.position = k.position
	v.size = k.size
	var sinds := [false, 0.0]
	v.gui_input.connect(func(e: InputEvent) -> void:
		if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
		v.accept_event()
		_stil = 0.0
		if e.pressed and not sinds[0]:
			sinds[0] = true
			sinds[1] = _hou_s
			aan.call()
		elif not e.pressed and sinds[0]:
			sinds[0] = false
			_hou_s = maxf(_hou_s, sinds[1] + 0.25)
			uit.call())
	_klop_ring([wat])
	var was := [Time.get_ticks_usec()]
	await met_hints(func() -> bool:
		var nu := Time.get_ticks_usec()
		if sinds[0]:
			_stil = 0.0
			_hou_s += minf((nu - was[0]) / 1000000.0, 0.1)
		was[0] = nu
		mee.call(minf(1.0, _hou_s / tot_s))
		return _hou_s >= tot_s, hints, vlug)
	if is_instance_valid(v): v.queue_free()
	_wacht = {"soort": "", "wat": ""}

## Een handje dat ergens op gaat liggen, en blijft liggen.
func wijs_hou(wat: String) -> void:
	if Hoofd.rust or not op_plek() or dier(wat) == null: return
	var k: float = wereld.maat()
	var h := TextureRect.new()
	h.texture = Harmonica.hand()
	h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	h.size = h.texture.get_size() * k
	_laag.add_child(h)
	var d := dier(wat)
	var naar: Vector2 = wereld.op_scherm(d.vlak().get_center()) - Vector2(8, 2) * k
	h.position = naar + Vector2(40, 70) * k
	var t := h.create_tween()
	t.tween_property(h, "position", naar, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: Geluid.stem("klank/m"))
	t.tween_method(func(g: float) -> void: if is_instance_valid(d): d.lijf().rotation = sin(g * 50.0) * 0.035 * (1.0 - g), 0.0, 1.0, 1.1)
	t.tween_property(h, "modulate:a", 0.0, 0.3)
	await t.finished
	if is_instance_valid(h): h.queue_free()

## Een handje dat op iets in de plek tikt: zo ziet een kind dat het mag.
func wijs_tik(wat: String) -> void:
	if Hoofd.rust or not op_plek(): return
	var h := TextureRect.new()
	h.texture = Harmonica.hand()
	h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var k: float = wereld.maat()
	h.size = h.texture.get_size() * k
	_laag.add_child(h)
	var d := dier(wat)
	var px: Vector2 = px_vlak(wat).get_center()
	var naar: Vector2 = wereld.op_scherm(px) - Vector2(8, 2) * k
	h.position = naar + Vector2(40, 70) * k
	var t := h.create_tween()
	t.tween_property(h, "position", naar, 0.5).set_trans(Tween.TRANS_SINE)
	for i in 2:
		t.tween_callback(func() -> void:
			hoor("tik", -6.0)
			if is_instance_valid(d): d.opdracht("spring", true))
		t.tween_property(h, "position", naar + Vector2(0, 5) * k, 0.1)
		t.tween_property(h, "position", naar + Vector2(5, 14) * k, 0.3)
	t.tween_property(h, "modulate:a", 0.0, 0.25)
	await t.finished
	if is_instance_valid(h): h.queue_free()

# ------------------------------------------------------------------ de bollen

## De klanken van een woord komen uit iemands mond en blijven hangen.
func bollen(klanken: Array, wie := "krul", uit := Callable()) -> void:      # uit = waar ze vandaan komen, als het niet zijn mond is
	if not op_plek(): return
	harm.hoogte = 1.0
	harm.traag = 1.0
	harm.kleeft = true
	harm.show()
	var mee := func(_k: String) -> void: _mond_mee(wie)
	harm.klinkt.connect(mee)
	_zeg_niets()
	await harm.komt_uit(klanken, uit if uit.is_valid() else func() -> Vector2: return bek(wie))
	if harm.klinkt.is_connected(mee): harm.klinkt.disconnect(mee)
	if not harm.klinkt.is_connected(_krul_mee): harm.klinkt.connect(_krul_mee)

func _mond_mee(wie: String) -> void:
	if dier(wie) != null and not _hupt: dier(wie).doe("praat", 340)
func _krul_mee(_k: String) -> void: if _spreekt == "": _mond_mee("krul")

func _zeg_niets() -> void:
	_beurt += 1
	_spreekt = ""
	if is_instance_valid(ballon): ballon.stil()
	if is_instance_valid(denk): denk.visible = true
	_zet_onderschrift("")

## Wacht tot het kind de bollen plakt tot een woord uit `goed`. Wordt het iets anders, dan zegt `anders` wat er gebeurt: f(woord) -> true als dat woord hier iets doet. Anders zegt de klont het precies zo, wiebelt,
## en drijft weer uit elkaar. Er is nooit iets fout.
func tot_geplakt(goed: Array, hints: Array, anders := Callable(), vlug := HINT_S) -> String:
	if gestopt: return ""
	var wat := [""]
	var op := func(l: Array) -> void: wat[0] = "".join(PackedStringArray(l))
	harm.geplakt.connect(op)
	_wacht = {"soort": "plak", "wat": goed[0]}
	_wees = 0
	_mis = 0
	if WIL.has(goed[0]) and nummer <= 5: wil(WIL[goed[0]], wil_van)
	var uit := ""
	while not gestopt and uit == "":
		await met_hints(func() -> bool: return wat[0] != "", hints, vlug)
		if gestopt: break
		var w: String = wat[0]
		wat[0] = ""
		geplakt.append(w)
		if w in goed: uit = w
		elif anders.is_valid() and await anders.call(w):         # het werd iets anders. Dan hangt hij zijn bollen nog eens op zoals hij het zei: nu is het alleen maar schuiven
			await _hang_goed(goed[0], 0.5)
			await _help_mee(goed[0])
			wat[0] = ""
		else:
			await _onzin(w)
			await _help_mee(goed[0])
			wat[0] = ""
	if is_instance_valid(harm) and harm.geplakt.is_connected(op): harm.geplakt.disconnect(op)
	_wacht = {"soort": "", "wat": ""}
	wil("")
	wil_van = "krul"
	return uit
var wil_van := "krul"                   ## wie het wil: Eend, als zij een bol ophaalde

## Geen woord? Dan is het toch iets om te horen: de klont wiebelt, wie erbij is kijkt op, en hij drijft uit elkaar.
func _onzin(w: String) -> void:
	for id: String in ["eend", "poes"]: if dier(id) != null: doe(id, "kijk", 900)
	if w == "tep" and dier("eend") != null: await zeg("tep_dat_zeg_ik")
	elif w == "toob" and dier("eend") != null: await zeg("toob_dat_zeg_ik")
	elif w == "oeps" and dier("krul") != null:               # dat is ook een woord: Kruls ogen botsen tegen elkaar, tok, en hij merkt het een tel te laat
		doe("krul", "schrik", 700)
		hoor("klik", 3.0)
		await pauze(0.9)
		await zeg("oeps_krul")
	if _wacht["soort"] == "plak": await _hang_goed(_wacht["wat"], 0.45)      # ook bij het losse spelen: anders maakt wie gewoon weer schuift steeds hetzelfde onzinwoord
	else:
		await pauze(0.45)
		if _harm_er(): harm.los()
		await pauze(0.3)

## De klont drijft uit elkaar, en de bollen hangen weer zoals hij het zei: dan is het alleen nog schuiven. Wie nog vast heeft laat even los, anders blijft de klont wat hij was.
func _hang_goed(woord: String, na: float) -> void:
	if not _harm_er():
		await pauze(na)
		return
	harm.laat_alles()
	await pauze(na)
	if _harm_er(): harm.los(Array(Klanken.van(woord)))
	await pauze(0.62)                                         # het slot gaat er pas af als de hulp geweest is (_help_mee)

## Het werd iets anders. Eerst laat de denkballon de volgorde zien, in gekleurde mondjes. Daarna schuift het handje mee, en nog later plakt het de eerste twee: de laatste is altijd voor het kind.
func _help_mee(woord: String) -> void:
	_mis += 1
	if gestopt or nummer == 0 or Hoofd.rust:
		if is_instance_valid(harm): harm.slot = false
		return
	if _wil == "" and HELPT.has(woord) and dier(wil_van) != null: wil(HELPT[woord], wil_van)
	toon_volgorde(woord)
	if _harm_er() and not harm.bezig:
		if _mis == 2: await harm.wijs()
		elif _mis > 2: await harm.doe_voor(clampi(_mis - 1, 2, harm.bollen.size() - 1))
	if is_instance_valid(harm): harm.slot = false
var _mis := 0                           ## zo vaak werd het dit keer iets anders
func toon_volgorde(woord: String) -> void: if is_instance_valid(denk): denk.volgorde(Array(Klanken.van(woord)) if woord != "" else [])

## Het woord wordt het ding, en dat vliegt naar een punt van de plek.
func wordt(naam: String, naar := Vector2.INF, groot := 1.0) -> void:
	if not _harm_er(): return
	await harm.wordt(Plaatje.tex(naam), op_laag(naar) if naar != Vector2.INF else Vector2.INF, groot)

# ------------------------------------------------------------------ de brokken van een lied

const BROK := {"ku_koe": "brok_ku_koe", "ke_eend": "brok_ke", "le_schaap": "brok_le", "ku_geit": "brok_ku_geit"}      ## brok -> zijn tekening. Het geluid is stem/woord/<brok>.ogg
## De stukken van een lied hangen op een rij. Wie ze zingt beweegt zijn snavel mee. rood = ze zijn weer van hem: dezelfde vier, in de kleur van zijn kam en met zijn eigen stem ("ku_haan").
func brokken(l: Array, van: Callable, wie := "haan", rood := false) -> void:
	if not op_plek(): return
	harm.hoogte = 1.0
	harm.traag = 1.0
	harm.kleeft = true
	harm.show()
	if harm.klinkt.is_connected(_krul_mee): harm.klinkt.disconnect(_krul_mee)
	_zeg_niets()
	await harm.komt_uit(l.map(func(b: String) -> String: return "#%s|%s" % [b.get_slice("_", 0) + "_haan", BROK[b] + "_rood"] if rood else "#%s|%s" % [b, BROK[b]]), van)
	_zanger = wie
	if not harm.klinkt.is_connected(_zanger_mee): harm.klinkt.connect(_zanger_mee)
var _zanger := "haan"
func _zanger_mee(k: String) -> void:
	if not k.begins_with("#"):
		harm.klinkt.disconnect(_zanger_mee)
		return
	var d := dier(_zanger)
	if d != null and _spreekt == "" and harm.vol(): d.doe("kraait" if d.heeft("kraaitA") else "praat", 320)      # alleen als het een lied is: een los brok zingt zelf

static func lied_van(l: Array) -> String: return "".join(PackedStringArray(l.map(func(k: String) -> String: return k.trim_prefix("#").get_slice("_", 0))))

## Het lied zit aan elkaar. Wacht tot het kind er een brok af trekt; na een paar hints doet het handje het voor, en dan is het ook goed.
func tot_los(hints: Array, vlug := HINT_S) -> void:
	if gestopt or not _harm_er(): return
	_wacht = {"soort": "los", "wat": "brokken"}
	await met_hints(func() -> bool: return not _harm_er() or not harm.vol(), hints, vlug)
	_wacht = {"soort": "", "wat": ""}

## Het kind legt ze op een rij en plakt ze. Wat er ligt klinkt, en `doet(lied)` zegt wat dat doet ("lekukeku"). Daarna trekt het er een af, of ze laten vanzelf los, en `los()` maakt het weer stil. Tot `goed` er ligt.
## Fout is het nooit. Lukt het een paar keer niet, dan hangen ze steeds een stap dichter bij het goede: wie alleen maar plakt komt er ook.
func leg_lied(goed: Array, doet: Callable, los: Callable, hints: Array, vlug := HINT_S) -> void:
	if gestopt or not op_plek(): return
	var doel := goed.map(func(b: String) -> String: return "#" + b)
	var wat := [[]]
	var op := func(l: Array) -> void: wat[0] = l
	harm.geplakt.connect(op)
	_mis = 0
	while not gestopt:
		_wacht = {"soort": "plak", "wat": "".join(PackedStringArray(doel))}
		await met_hints(func() -> bool: return not wat[0].is_empty(), hints, vlug)
		if gestopt or not is_instance_valid(harm): break
		var l: Array = wat[0]
		wat[0] = []
		geplakt.append(lied_van(l))
		if lied_van(l) == lied_van(doel): break
		_mis += 1
		harm.slot = false
		await doet.call(lied_van(l))
		if not _harm_er(): break
		await tot(func() -> bool: return not harm.vol(), 2.6)       # even kijken. Trekt het kind er zelf een af, dan gaat het meteen verder
		if harm.vol(): harm.los(l if _mis < 3 else _stap_dichterbij(l, doel))
		wat[0] = []
		await los.call()
	if is_instance_valid(harm) and harm.geplakt.is_connected(op): harm.geplakt.disconnect(op)
	_wacht = {"soort": "", "wat": ""}

## Een brok op zijn goede plaats, de rest blijft. Twee brokken die hetzelfde zeggen mogen van plaats ruilen.
func _stap_dichterbij(l: Array, doel: Array) -> Array:
	var uit := l.duplicate()
	for i in doel.size():
		if lied_van([uit[i]]) == lied_van([doel[i]]): continue
		for j in range(i + 1, uit.size()): if lied_van([uit[j]]) == lied_van([doel[i]]):
			var k: String = uit[j]
			uit.remove_at(j)
			uit.insert(i, k)
			return uit
	return uit

## De brokken lichten een voor een op, in de volgorde van zijn lied: Haan knikt ernaar.
func knik(goed: Array, wie := "haan") -> void:
	if not _harm_er() or harm.bezig or harm.vol(): return
	var over: Array = harm.volgorde()
	for b: String in goed:
		for q: Harmonica.Bol in over: if lied_van([q.klank]) == lied_van(["#" + b]):
			doe(wie, "kijk", 420)
			harm._klink(q, 0.5)
			q.veer = 0.8
			q.veer_t = 0.0
			over.erase(q)
			break
		await pauze(0.55)
		if not _harm_er(): return

func doe_voor() -> void: if _harm_er() and not harm.bezig: await harm.doe_voor()
func hint_klanken() -> void: if _harm_er() and not harm.bezig: await harm.zeg()
## Het handje doet voor wat er nu te doen is: tegen elkaar schuiven, een klont omdraaien, of eerst een bol op zijn goede plek hangen.
func hint_handje() -> void:
	if not _harm_er() or harm.bezig: return
	var goed: Array = [] if _wacht["soort"] != "plak" else Array(Klanken.van(_wacht["wat"])) if not harm.brokken else Array(str(_wacht["wat"]).split("#", false)).map(func(b: String) -> String: return "#" + b)
	var nu: Array = harm.klanken()
	if harm.brokken and lied_van(nu) == lied_van(goed): goed = nu      # de twee die hetzelfde zeggen mogen andersom hangen
	var om := nu.duplicate()
	om.reverse()
	if goed.size() != nu.size() or nu == goed or harm.balg or harm.vol() and om == goed: await harm.wijs()
	elif harm.vol(): harm.los()
	else:
		_wees += 1
		await harm.wijs_om(goed, _wees > 1)
var _wees := 0                          ## zo vaak liet het handje al zien dat de volgorde anders moet

# ------------------------------------------------------------------ Krul kruipt

## Kruls weg: punten van het beeld. Zijn spoor blijft liggen.
func zet_pad(punten: Array, ver := 0.0) -> void:
	spoor = Spoor.new()
	spoor.pad = PackedVector2Array(punten)
	spoor.z_index = 2
	wereld.toneel().add_child(spoor)
	spoor.ver = ver
	_zet_krul()

func _zet_krul() -> void:
	if dier("krul") == null: return
	dier("krul").zet_neer(voxel(spoor.plek(spoor.ver)))

## Een duim verder: hij rekt zich uit, en trekt zich bij.
func hup(duim := 8.0) -> void:
	var d := dier("krul")
	if d == null or spoor == null: return
	if Hoofd.rust or _hupt:
		if Hoofd.rust: spoor.ver = minf(spoor.ver + duim, spoor.lang())
		_zet_krul()
		return
	_hupt = true
	var kant := spoor.plek(spoor.ver + 6.0) - spoor.plek(spoor.ver)
	d.draai(d.richting(kant, d.kijkt, 0.5))
	d.vast(true)
	d.toon("loopA")
	hoor("slijm", -1.0)
	await pauze(0.26)
	if not is_instance_valid(d) or gestopt: return
	var van := spoor.ver
	var naar := minf(van + duim, spoor.lang())
	d.toon("loopM")
	var t := d.create_tween()
	t.tween_method(func(g: float) -> void:
		spoor.ver = lerpf(van, naar, g)
		_zet_krul(), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_instance_valid(d): return
	d.toon("loopB")
	await pauze(0.2)
	if is_instance_valid(d): d.vast(false)
	_hupt = false

# ------------------------------------------------------------------ Haas

## Haas rent langs en zegt iets, veel te vlug. Het blijft hangen als een dichte harmonica van woorden; het kind trekt hem open, en dan hoor je het.
##   delen: ["ik|haas", "ga|aa", ...]: het woord, en wat er op de bol staat (een plaatje, of een mond)
func haas_zegt(zin: String, delen: Array, hints: Array, y := 322.0, rechts := true, rent := true, wie := "haas") -> void:
	if not op_plek(): return
	_wacht = {"soort": "trek", "wat": zin}
	var mond := await _zoef(y, rechts, true, zin) if rent else bek(wie)      # of hij praat in zijn slaap, of het is een ander
	if gestopt: return
	harm.balg_hoog = 1.35 if wie == "haas" else 1.0
	harm.traag = 1.0 if wie == "haas" else 2.4                # Das praat hoe langer hoe langzamer, tot hij klinkt als Krul
	harm.kleeft = false
	harm.show()
	if harm.klinkt.is_connected(_krul_mee): harm.klinkt.disconnect(_krul_mee)
	await harm.zet_dicht(delen.map(func(s: String) -> String: return "#" + s), mond)
	var klaar := [false]
	var af := func() -> void: klaar[0] = true
	harm.open.connect(af)
	_zet_onderschrift(Zinnen.tekst(zin), wie + ", veel te vlug" if wie == "haas" else wie)
	await pauze(0.8 if not Staat.instelling("voorlezen", false) else 2.4)      # wie voorleest moet het eerst heel vlug kunnen zeggen
	if not klaar[0] and rent: await zeg("wat_zei_hij")
	await met_hints(func() -> bool: return klaar[0], [hint_handje] + hints, 0.8)
	if is_instance_valid(harm) and harm.open.is_connected(af): harm.open.disconnect(af)
	_wacht = {"soort": "", "wat": ""}
	geplakt.append("open:" + zin)
	_zet_onderschrift(Zinnen.tekst(zin), wie)
	if ResourceLoader.exists("res://stem/nl/%s.ogg" % zin) and not (Hoofd.vlug or Hoofd.rust) and not gestopt:      # en nu de hele zin, gewoon
		await tot(func() -> bool: return not is_instance_valid(harm) or not harm.praat(), 3.0)
		await pauze(0.25)
		if not gestopt: await _klink("nl/" + zin, func() -> bool: return gestopt)
	await pauze(0.5 if not Staat.instelling("voorlezen", false) else 2.0)
	_zet_onderschrift("")

## Hij rent van de ene rand naar de andere, met een wolk van poten. Geeft waar zijn mond was toen hij het zei.
func _zoef(y: float, rechts: bool, zegt: bool, zin := "") -> Vector2:
	var van := Vector2(-34 if rechts else 304, y)
	var naar := Vector2(304 if rechts else -34, y)
	if Hoofd.rust: return op_laag(Vector2(135, y - 30))
	var d := zet("haas", van, 0 if rechts else 3)
	if d == null: return Vector2.ZERO
	d.vast(true)
	hoor("zoef", 2.0)
	var v0 := voxel(van)
	var v1 := voxel(naar)
	if zegt and ResourceLoader.exists("res://stem/nl/%s_vlug.ogg" % zin): Geluid.stem("nl/%s_vlug" % zin)      # zijn eigen zin, veel te vlug
	elif zegt: for i in 9: get_tree().create_timer(0.12 + i * 0.055).timeout.connect(func() -> void: if not gestopt: Geluid.speel("praat_haas", 3.0))
	var t := d.create_tween()
	t.tween_method(func(g: float) -> void:
		d.zet_neer(v0.lerp(v1, g))
		d.toon("renA" if int(g * 18.0) % 2 else "renB")
		if int(g * 30.0) % 3 == 0: wereld.deeltjes().strooi("stof", d.voet(), 1, 4.0), 0.0, 1.0, 0.85)
	await pauze(0.45)
	var mond := op_laag(d.voet() - Vector2(0, 30)) if is_instance_valid(d) else Vector2(135, 200)
	if t.is_running(): await t.finished
	if op_plek(): wereld.haal_weg("haas")
	return mond

func ren_langs(y := 322.0, rechts := true) -> void: await _zoef(y, rechts, false)

# ------------------------------------------------------------------ het eind

func klaar() -> void:
	if gestopt: return
	stap("klaar")
	Staat.uit(nummer)
	Hoofd.gespeeld += 1
	Hoofd.net_uit = nummer
	hoor("einde")
	await pauze(1.0)
	if gestopt: return
	Hoofd.nu.naar_titel()
