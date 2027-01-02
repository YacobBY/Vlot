# SPDX-License-Identifier: GPL-3.0-or-later
class_name Harmonica
extends Control
## De trekharmonica, het kunstje van Hup. De klanken van een woord hangen als zeepbellen in de lucht, elk met zijn eigen kleur en zijn eigen mondje (ui/mondje.gd), nooit met een letter.
## De afstand tussen twee bollen is de tijd tussen twee klanken: schuif je ze naar elkaar toe, dan klinkt het woord steeds vlugger. Raken ze elkaar, dan kleven ze met een plop, en is het heel.
## De volgorde telt: wat links hangt klinkt het eerst. Bollen kunnen langs elkaar, en een geplakt woord draai je om als een stokje (aan een eind pakken en rondtrekken): soep is dan poes.
## Recht naar buiten trekken maakt weer los. Fout bestaat niet.
##   var h := Harmonica.new();  laag.add_child(h);  h.leg(Rect2(0, 90, 270, 110))      waar de bollen hangen, in kunstpixels
##   await h.komt_uit(["s", "oe", "p"], mond)        een voor een uit een mond (een plek, of een functie die hem geeft)
##   h.geplakt.connect(func(klanken): ...)           alles zit vast en niemand trekt er meer aan: ["p", "oe", "s"]; het woord heeft dan al geklonken
##   await h.zeg()                                   het woord van nu, op de afstand van nu
##   await h.draai_om()                              iemand anders draait het om (Eend)
##   await h.wordt(plaatje, naar)                    het woord wordt het ding, en dat vliegt ergens heen
##   h.zet_dicht(["s", "o", "k"], mond)              van Haas: dichtgeknepen en veel te vlug. Trek aan twee kanten (of aan een); dan komt `open`
##   await h.wijs()                                  een handje doet het voor
##   h.komt_uit(["#ku_koe|brok_ku_koe", ...], waar)  brokken: hele stukken van een lied, groter dan een klank, met een eigen mond. Ze plakken net zo, en elk brok trek je er weer af
## Alles hierbinnen rekent in kunstpixels (270 op de breedte), en wordt ook zo getekend: in een klein vel dat vergroot op het scherm komt.

signal geplakt(klanken: Array)
signal open()                           ## een dichte harmonica is uit elkaar getrokken, en de stukjes zijn te horen geweest
signal klinkt(klank: String)            ## deze klank begint nu: wie hem zegt beweegt zijn mond mee
signal gepakt()                         ## het kind heeft een bol vast
signal _nooit()                         ## komt nooit: is dit vlak weg, dan staat wie op hem wachtte stil
signal kleefde(klanken: Array)          ## er plakten er net een paar, maar nog niet allemaal

const BREED := 270.0
const MEEST := 10                       ## bollen: meer kent de shader er niet
const RAAK := 1.70                      ## x de straal, van midden tot midden: dan raken ze elkaar
const NAAST := 1.50                     ## en zo zitten ze tegen elkaar aan als ze kleven
const REK := 30.0                       ## kunstpixels die een geplakte bol meerekt voor hij losschiet
const VAART := 92.0                     ## kunstpixels per tel: zo vlug loopt het vonkje van de ene bol naar de andere. Dat is de hele truc: afstand is tijd
const TREK_AAN := 0.62                  ## x de straal: los je hem zo dichtbij, dan zoekt hij de ander zelf op
const BROK_VEL := "hup_spul3"           ## de brokken van de tekenaar: #0 stil, #1 zingt. Het nopje rechts past in het gaatje links van de volgende
const BROK_BREED := 41.0                ## kunstpixels van het ene brok naar het andere als ze vastzitten
const BROK_KLEUR := {"brok_ku_koe": "f6f1e8", "brok_ke": "f4d060", "brok_le": "efe8dc", "brok_ku_geit": "b3abc8"}
const KORT := {"s": 0.15, "z": 0.12, "f": 0.13, "m": 0.12, "n": 0.12, "l": 0.10, "r": 0.10, "v": 0.11, "w": 0.09, "h": 0.08, "j": 0.09, "p": 0.10, "t": 0.10, "k": 0.10, "b": 0.10, "d": 0.11,
	"aa": 0.21, "oo": 0.19, "ee": 0.19, "ij": 0.20, "ei": 0.20, "ui": 0.20, "ou": 0.20, "au": 0.20, "eu": 0.19}      ## s dat een klank duurt in een woord dat je gewoon zegt; de rest is GEWOON
const GEWOON := 0.14
const WOORD := 0.34                     ## en een heel woord
const WOORDKLEUR: Array[String] = ["ffc98a", "9fd6f5", "c8b4f5", "ffb0bf", "a5e0b8", "ffe38a", "b5c4ff", "f5b8e0"]
const MEE := 3                          ## spelers die om de beurt een klank laten horen: de een sterft uit terwijl de volgende begint

class Bol:
	var klank := ""
	var kleur := Color.WHITE
	var mondje := ""                    ## de mond die erop staat; leeg bij een plaatje
	var plaatje: Texture2D              ## of een plaatje: bij een heel woord van Haas
	var tint := Color.WHITE             ## een schim: dat is er niet ("geen:huis")
	var brok := ""                      ## of een brok van een lied: de plaat die erbij hoort, zonder #0 of #1
	var p := Vector2.ZERO               ## waar hij is
	var v := Vector2.ZERO
	var groei := 1.0                    ## 0 = nog niet geblazen
	var licht := 0.0                    ## hoe hard hij nu klinkt
	var mond := 0.0
	var vinger := -2                    ## -2 = niemand, -1 = de muis, anders welke vinger
	var greep := Vector2.ZERO
	var waar := Vector2.ZERO            ## waar de vinger is
	var fase := 0.0
	var veer := 0.0                     ## hij trilt na (na een plop), 1 = net
	var veer_t := 9.0
	var bij: Groep
	var net_los: Groep                  ## daar is hij net af getrokken: eerst moet hij er echt vandaan
	var raakt := 0.0                    ## s dat hij iemand raakt terwijl de vinger hem vasthoudt

class Groep:
	var l: Array[Bol] = []              ## van links naar rechts
	var m := Vector2.ZERO
	var hoek := 0.0
	var v := Vector2.ZERO

var straal := 27.0
var bollen: Array[Bol] = []
var kleeft := true                      ## losse woorden van Haas plakken niet: die tik je alleen aan
var brokken := false                    ## er hangen brokken en geen bollen
var naast := NAAST
var raak := RAAK
var hoogte := 1.0                       ## van de stem: Haas klinkt hoger
var bezig := false                      ## hij laat zelf iets zien: het kind mag even niet trekken
var slot := false                       ## een ander is ermee bezig (Eend)
var balg := false                       ## een dichte van Haas
var verteld := ""                       ## het laatste hele woord
var _vak := Rect2(0, 60, BREED, 140)
var _groepen: Array[Groep] = []
var _vel := SubViewport.new()
var _doek := TextureRect.new()
var _bellen := ColorRect.new()
var _onder := Node2D.new()
var _boven := Node2D.new()
var _verf := ShaderMaterial.new()
var _t := 0.0
var _f := 4.0 / 3.0                     ## eenheden per kunstpixel
var _kleef := 18.0
var _vol_t := 0.0
var _heel_bezig := false
var _stil := 0.0                        ## s dat het kind niets deed
# het woord dat nu klinkt
var _rij: Array[Bol] = []
var _nr := -1
var _sinds := 0.0
var _rondes := 0                        ## zoveel keer nog, of zolang er een vinger op zit
var _rust := 0.0
var _eigen := 0.0                       ## s dat een net gepakte bol nog alleen aan het woord is
var _spelers: Array[AudioStreamPlayer] = []
var _sterft := {}                       ## speler -> s tot hij uit moet zijn
var _beurt := 0
var _kas := {}
var _maten := {}
var _ringen: Array = []                 ## [plek, s geleden, kleur, straal]
var _spat: Array = []                   ## [plek, snelheid, s geleden, kleur, duur]
var _hand := Vector2.INF
var _hand_neer := false
var _ding: Texture2D                     ## wat het geworden is
var _ding_p := Vector2.ZERO
var _ding_s := 0.0
var _balg_vast := Vector2.ZERO           ## het andere eind van een dichte harmonica blijft hier

func _init() -> void:
	name = "harmonica"
	mouse_filter = Control.MOUSE_FILTER_STOP
	_maten = JSON.parse_string(FileAccess.get_file_as_string("res://stem/klanken.json"))["ms"] if FileAccess.file_exists("res://stem/klanken.json") else {}
	_vel.transparent_bg = true
	_vel.set("disable_3d", true)                             # in de kleine Godot van de browser bestaat dit niet: dan is het er al niet
	_vel.gui_disable_input = true
	_vel.size = Vector2i(int(BREED), 360)
	_vel.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vel.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(_vel)
	_verf.shader = load("res://ui/harmonica.gdshader")
	_bellen.material = _verf
	_bellen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onder.draw.connect(_teken_onder)
	_boven.draw.connect(_teken_boven)
	for c: CanvasItem in [_onder, _bellen, _boven]: _vel.add_child(c)
	_doek.texture = _vel.get_texture()
	_doek.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doek.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_doek.stretch_mode = TextureRect.STRETCH_SCALE
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA      # het kleine vel is zelf al gemengd: anders wordt elke rand te donker
	_doek.material = m
	add_child(_doek)
	for i in MEE:
		var s := AudioStreamPlayer.new()
		s.bus = "rest"                                            # onder een zin klinkt een bol zacht mee: tikt het kind terwijl Krul nog praat, dan praatten er anders twee even hard door elkaar
		_spelers.append(s)
		add_child(s)
	resized.connect(_maat)

func _ready() -> void: _maat()

func _maat() -> void:
	_f = maxf(0.1, size.x / BREED)
	_vel.size = Vector2i(int(BREED), maxi(8, ceili(size.y / _f)))
	_doek.size = Vector2(_vel.size) * _f
	_bellen.size = Vector2(_vel.size)
	_verf.set_shader_parameter("maat", Vector2(_vel.size))

## Waar de bollen mogen hangen, in kunstpixels. Hangen ze er al, dan schuiven ze mee.
func leg(vak: Rect2) -> void:
	var was := _vak
	_vak = vak
	for g in _groepen: g.m = _klem_groep(g, g.m + vak.get_center() - was.get_center())
	for b in bollen: if b.bij == null: b.p = _klem(b.p + vak.get_center() - was.get_center())

func naar_kunst(p: Vector2) -> Vector2: return p / _f            ## van de maat van dit vlak naar kunstpixels
func op_scherm(p: Vector2) -> Vector2: return p * _f

# ------------------------------------------------------------------ bollen neerhangen

func _straal_voor(n: int) -> float: return 27.0 if n <= 3 else 24.0 if n == 4 else 20.0 if n <= 6 else 15.0

## Waar bol i van n hoort te hangen: ver uit elkaar, in een boogje.
func plek_van(i: int, n: int) -> Vector2:
	var r := _straal_voor(n)
	var g := (i + 0.5) / n if n > 1 else 0.5
	var x := lerpf(_vak.position.x + r + 7.0, _vak.end.x - r - 7.0, float(i) / maxf(1.0, n - 1)) if n > 1 else _vak.get_center().x
	return Vector2(x, _vak.get_center().y + cos((g - 0.5) * TAU * 0.9) * -_vak.size.y * 0.2 * (1.0 if n > 2 else 0.4))

func _leeg() -> void:
	_zwijg()
	bollen.clear()
	_groepen.clear()
	_rij.clear()
	_ding = null
	_drijvers.clear()
	balg = false
	_heel_bezig = false
	verteld = ""
	_vol_t = 0.0
	_stil = 0.0
	bezig = false
	slot = false

func _maak(klanken: Array) -> void:
	_leeg()
	straal = _straal_voor(klanken.size())
	brokken = klanken.any(func(k: String) -> bool: return k.contains("|brok_"))
	if brokken: straal = 22.0
	naast = BROK_BREED / straal if brokken else NAAST
	raak = naast + 0.19 if brokken else RAAK
	for i in klanken.size():
		var b := Bol.new()
		b.klank = klanken[i]
		b.kleur = Mondje.kleur(b.klank)
		b.mondje = b.klank
		if b.klank.begins_with("#"):                            # "#das|das": een heel woord, en wat erop staat
			b.klank = b.klank.get_slice("|", 0)
			var op: String = str(klanken[i]).get_slice("|", 1)
			b.brok = op if op.begins_with("brok_") else ""
			b.mondje = op if Mondje.VORM.has(op) else ""
			b.plaatje = Plaatje.tex(op) if b.mondje == "" and b.brok == "" else null
			if op.begins_with("geen:"): b.tint = Color(0.5, 0.45, 0.62, 0.45)
			b.kleur = Color(WOORDKLEUR[i % WOORDKLEUR.size()])
			if b.brok != "": b.kleur = Color("e8584c") if b.brok.ends_with("_rood") else Color(BROK_KLEUR.get(b.brok, "f0a0b0"))
		b.fase = i * 1.9
		b.p = plek_van(i, klanken.size())
		bollen.append(b)
		_laad(b.klank)

## Meteen neergehangen, zonder verhaal: voor een proef.
func zet(klanken: Array) -> void: _maak(klanken)

## De klanken komen een voor een uit een mond en blijven hangen. `mond` = een plek, of een functie die hem geeft (Krul beweegt).
func komt_uit(klanken: Array, mond: Variant) -> void:
	_maak(klanken)
	show()
	if Hoofd.rust: return
	bezig = true
	for b in bollen: b.groei = 0.0
	await get_tree().create_timer(0.15).timeout
	for i in bollen.size():
		if i >= bollen.size(): return
		var b := bollen[i]
		var van: Vector2 = mond.call() if mond is Callable else mond
		var naar := b.p
		b.p = van
		_klink(b, 9.0)
		var s := maxf(0.62, minf(1.0, _duur(b.klank)))
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			var los := clampf((g - 0.28) / 0.72, 0.0, 1.0)      # eerst wordt hij geblazen, aan de mond; dan laat hij los en zweeft weg
			var e := 1.0 - pow(1.0 - los, 2.4)
			b.groei = minf(1.0, 0.12 + g * 1.9) + sin(clampf(g * 2.2 - 0.9, 0.0, 1.0) * PI) * 0.12
			b.p = van.lerp(naar, e) + Vector2(sin(los * PI) * (10.0 if i % 2 else -10.0), -sin(los * PI) * 14.0), 0.0, 1.0, s)
		t.tween_callback(func() -> void: b.groei = 1.0)
		if i == 0: Geluid.speel("blaas" if Geluid.bestaat("blaas") else "zwiep", -14.0)
		await get_tree().create_timer(s * 0.86).timeout
		if not is_inside_tree(): await _nooit
	await get_tree().create_timer(0.25).timeout
	bezig = false

## Van Haas: alles op elkaar geknepen, en het ratelt. Trekken maakt er stukjes van.
func zet_dicht(klanken: Array, mond: Variant = null) -> void:
	_maak(klanken)
	show()
	balg = true
	_ruk = 0
	_balg_stap = 0.0
	_balg_doel = 0.0
	_balg_deel = 0.0
	_balg_vingers.clear()
	hoogte = balg_hoog
	var g := _maak_groep(bollen.duplicate())
	g.m = _vak.get_center()
	_balg_vast = Vector2.INF
	for i in bollen.size(): bollen[i].p = g.m + Vector2((i - (bollen.size() - 1) * 0.5) * straal * 0.85, 0)
	if Hoofd.rust or mond == null: return
	bezig = true
	var van: Vector2 = mond.call() if mond is Callable else mond
	var naar := g.m
	Geluid.speel("zwiep", -6.0)
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		g.m = van.lerp(naar, 1.0 - pow(1.0 - q, 3.0))
		for b in bollen: b.groei = minf(1.0, 0.2 + q * 1.4), 0.0, 1.0, 0.4)
	await t.finished
	bezig = false
	_rondes = 2
	_begin_woord()

# ------------------------------------------------------------------ groepen

func _maak_groep(l: Array) -> Groep:
	var g := Groep.new()
	for b: Bol in l:
		g.l.append(b)
		b.bij = g
		g.m += b.p / l.size()
	_groepen.append(g)
	return g

func _stap_breed() -> float: return straal * naast
func _plek_in(g: Groep, k: int) -> Vector2: return g.m + Vector2.from_angle(g.hoek) * (k - (g.l.size() - 1) * 0.5) * _stap_breed()
func vol() -> bool: return _groepen.size() == 1 and _groepen[0].l.size() == bollen.size() and bollen.size() > 1

func _klem(p: Vector2) -> Vector2: return Vector2(clampf(p.x, straal + 2.0, BREED - straal - (2.0 if not brokken else 6.0)), clampf(p.y, _vak.position.y + straal * 0.6, maxf(_vak.end.y, _vak.position.y + straal * 1.2) - straal * 0.4))
func _klem_groep(g: Groep, m: Vector2) -> Vector2:
	var half := (g.l.size() - 1) * 0.5 * _stap_breed() * absf(cos(g.hoek)) + straal + 2.0
	return Vector2(clampf(m.x, minf(half, BREED * 0.5), maxf(BREED - half, BREED * 0.5)), _klem(m).y)

func _hoek_recht(g: Groep) -> void:                       # bijna omgedraaid is omgedraaid: dan is links weer links
	while g.hoek > PI: g.hoek -= TAU
	while g.hoek < -PI: g.hoek += TAU
	if absf(g.hoek) > PI * 0.5:
		g.hoek -= PI * signf(g.hoek)
		g.l.reverse()

## Twee die elkaar raken: plop.
func _plak(a: Bol, b: Bol) -> void:
	var ga := a.bij
	var gb := b.bij
	var lijst: Array = []
	var la: Array = ga.l.duplicate() if ga != null else [a]
	var lb: Array = gb.l.duplicate() if gb != null else [b]
	if la.size() > 1 and lb.size() > 1: lijst = la + lb if _midden(la).x < _midden(lb).x else lb + la
	else:                                                 # een losse komt erbij, of ertussen: waar hij hangt
		var groot: Array = la if la.size() > 1 else lb
		var een: Bol = lb[0] if la.size() > 1 else la[0]
		var na := groot.filter(func(q: Bol) -> bool: return q.p.x < een.p.x).size()
		lijst = groot.duplicate()
		lijst.insert(na, een)
	for g: Groep in [ga, gb]: if g != null: _groepen.erase(g)
	var g := _maak_groep(lijst)
	g.m = _klem_groep(g, g.m)
	var midden := (a.p + b.p) * 0.5
	for q: Bol in g.l:
		q.veer_t = 0.0
		q.veer = 1.0 if q == a or q == b else 0.55
		q.net_los = null
		q.raakt = 0.0
	_ringen.append([midden, 0.0, Color.WHITE, straal * 0.7])
	_spetter(midden, 9, a.kleur, b.kleur)
	Geluid.toon("plop", 2 if g.l.size() == 2 else 5, 1.0)
	if not Hoofd.rust: Input.vibrate_handheld(14)
	_vol_t = 0.0
	if not vol(): kleefde.emit(klanken_van(g))

func _midden(l: Array) -> Vector2:
	var s := Vector2.ZERO
	for b: Bol in l: s += b.p / l.size()
	return s

func _laat_los(b: Bol) -> void:
	var g := b.bij
	if g == null: return
	var k := g.l.find(b)
	var links := g.l.slice(0, k)
	var rechts := g.l.slice(k + 1)
	_groepen.erase(g)
	for q: Bol in g.l: q.bij = null
	for deel: Array in [links, rechts]: if deel.size() > 1:
		var n := _maak_groep(deel)
		b.net_los = n
	if b.net_los == null: b.net_los = g                    # alleen om te weten dat hij net los is
	b.veer = 0.9
	b.veer_t = 0.0
	for q: Array in [links, rechts]: for c: Bol in q:
		c.veer = 0.8
		c.veer_t = 0.0
		if c.bij == null: c.net_los = g
	Geluid.speel("plop_los", -2.0)
	if not Hoofd.rust: Input.vibrate_handheld(8)
	_vol_t = 0.0
	verteld = ""

## Alles weer uit elkaar, naar waar het hing. Met `goed` in de volgorde waarin Krul het zei: dan is het de volgende keer alleen maar tegen elkaar schuiven.
var _hangt_om := 0.0                     ## tot dan drijven ze naar hun nieuwe plek: onderweg komen ze langs elkaar, en dan mag er niets plakken
func los(goed: Array = [], houdt: Bol = null) -> void:      # houdt = die heeft het kind (of het handje) nog vast: hij blijft waar hij is
	_hangt_om = _t + 0.56 if not Hoofd.rust else 0.0
	for g: Groep in _groepen.duplicate(): for b: Bol in g.l: b.bij = null
	_groepen.clear()
	balg = false
	verteld = ""
	_vol_t = 0.0
	Geluid.speel("plop_los")
	var l := volgorde()
	if goed.size() == l.size():
		var over := l.duplicate()
		l.clear()
		for k: String in goed: for q: Bol in over: if q.klank == k:
			l.append(q)
			over.erase(q)
			break
		l.append_array(over)
	for i in l.size():
		var naar := plek_van(i, l.size())
		l[i].net_los = null
		if l[i] == houdt: continue
		if Hoofd.rust: l[i].p = naar
		else:
			var b := l[i]
			b.veer = 1.0
			b.veer_t = 0.0
			create_tween().tween_property(b, "p", naar, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Het kind moet even loslaten: de klont gaat iets doen. Tot `slot` weer uit is pakt het niets.
func laat_alles() -> void:
	slot = true
	_balg_vingers.clear()
	for b in bollen:
		b.vinger = -2
		b.v = Vector2.ZERO
		b.raakt = 0.0

func volgorde() -> Array[Bol]:
	var l := bollen.duplicate()
	l.sort_custom(func(a: Bol, b: Bol) -> bool: return a.p.x < b.p.x)
	return l

func klanken_van(g: Groep) -> Array: return g.l.map(func(b: Bol) -> String: return b.klank)
func klanken() -> Array: return volgorde().map(func(b: Bol) -> String: return b.klank)

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if not visible: return
	var dt := minf(delta, 0.05)
	_t += dt
	_stil += dt
	_beweeg(dt)
	_raken(dt)
	_woord_loopt(dt)
	_drijf(dt)
	_toon(dt)

func _vast(b: Bol) -> bool: return b.vinger > -2

func _beweeg(dt: float) -> void:
	for b in bollen:
		b.veer_t += dt
		if _vast(b):
			var was := b.p
			b.greep = b.greep.lerp(Vector2(0, -5), 1.0 - exp(-7.0 * dt))      # hij komt een beetje boven je vinger uit: dan zie je zijn mond
			var naar := b.waar + b.greep
			b.p = b.p.lerp(Vector2(clampf(naar.x, straal * 0.7, BREED - straal * 0.7), clampf(naar.y, straal * 0.7, _vel.size.y - straal * 0.7)), 1.0 - exp(-26.0 * dt))
			b.v = b.v.lerp((b.p - was) / maxf(dt, 0.001), 1.0 - exp(-18.0 * dt))
		elif b.bij == null and not bezig:
			b.p += b.v * dt
			b.v *= exp(-4.5 * dt)
			var k := _klem(b.p)
			if k != b.p: b.v = Vector2(-b.v.x if k.x != b.p.x else b.v.x, -b.v.y if k.y != b.p.y else b.v.y) * 0.5
			b.p = b.p.lerp(k, 1.0 - exp(-12.0 * dt))
	for g: Groep in _groepen.duplicate(): _groep_beweegt(g, dt)

func _groep_beweegt(g: Groep, dt: float) -> void:
	var n := g.l.size()
	var vast: Array = g.l.filter(_vast)
	if balg: return _balg_beweegt(g, vast, dt)
	if vast.is_empty():
		if not bezig:
			g.hoek = lerp_angle(g.hoek, 0.0 if absf(wrapf(g.hoek, -PI, PI)) < PI * 0.5 else PI, 1.0 - exp(-11.0 * dt))
			if absf(absf(wrapf(g.hoek, -PI, PI)) - PI) < 0.03: _hoek_recht(g)
			g.m += g.v * dt
			g.v *= exp(-5.0 * dt)
			g.m = g.m.lerp(_klem_groep(g, g.m), 1.0 - exp(-12.0 * dt))
	else:
		var d: Bol = vast[0]
		var k := g.l.find(d)
		var af := (k - (n - 1) * 0.5) * _stap_breed()
		var was := g.m
		if brokken:                                                # een lied: aan elk brok kun je trekken, welke kant je ook op gaat. Het geeft een beetje mee, en dan schiet het los (en is het hele lied geplakt, dan alles)
			var trek := d.p - _plek_in(g, k)
			g.m += trek * (1.0 - exp(-1.6 * dt))
			_rekt(trek.length() / REK)
			if trek.length() > REK:
				if vol(): los([], d)
				else: _laat_los(d)                                   # twee die verkeerd aan elkaar zaten sleepte je eerst samen rond, en je kreeg ze niet los
				return
		elif vol() and absf(af) > 1.0 and vast.size() == 1:        # het hele woord: pak je een eind, dan draait het als een stokje
			var w := d.p - g.m
			if w.length() > 3.0: g.hoek = lerp_angle(g.hoek, (w * signf(af)).angle(), 1.0 - exp(-15.0 * dt))
			var trek := w - w.normalized() * absf(af)
			g.m += trek * (1.0 - exp(-1.6 * dt))                      # en het geeft een klein beetje mee
			_kleef = 18.0 + clampf(w.length() - absf(af), 0.0, REK) * 0.8
			_rekt((w.length() - absf(af)) / REK)
			if w.length() > absf(af) + REK: return _laat_los(d)
		else:
			var naar := d.p - Vector2.from_angle(g.hoek) * af
			g.m = g.m.lerp(naar, 1.0 - exp(-13.0 * dt))
			var rek := (d.p - _plek_in(g, k)).length()
			_kleef = 18.0 + clampf(rek, 0.0, REK) * 0.8
			_rekt(rek / REK if vol() else 0.0)
			if rek > REK * (1.0 if vol() else 1.45): return _laat_los(d)
			if vast.size() > 1:
				var e: Bol = vast[1]
				if absf((e.p - d.p).length() - absf(g.l.find(e) - k) * _stap_breed()) > REK * 1.2: return _laat_los(e)
		g.v = g.v.lerp((g.m - was) / maxf(dt, 0.001), 1.0 - exp(-12.0 * dt))
	for k in n:
		var b := g.l[k]
		if not _vast(b): b.p = b.p.lerp(_plek_in(g, k) + Vector2(0, sin(_t * 2.6 - k * 0.9) * 1.1), 1.0 - exp(-19.0 * dt))

## Je hoort het rekken, steeds hoger, tot hij losschiet.
var _rek_stap := 0
func _rekt(deel: float) -> void:
	var n := clampi(int(deel * 5.0), 0, 5)
	if n > _rek_stap: Geluid.toon("rek", n * 3 - 3, -6.0)
	_rek_stap = n
const RUK := [0, 2, 4, 7, 9, 12, 14, 16]      ## bij elke ruk aan de harmonica een toon hoger; duw je hem dicht, dan weer terug
var _ruk := 0

## De dichte van Haas. Elke veeg erover trekt hem verder open, welke kant je ook op gaat, met een vinger of met twee; en elke tik een stukje. Hij blijft staan zo ver als hij is: niemand hoeft te weten waar je hem vast moet pakken.
var balg_hoog := 1.35                    ## zo hoog klinkt hij als hij dicht is: Haas piept van de haast, Das niet
var traag := 1.0                         ## een langzame spreker: zoveel langer duurt elk woord als de harmonica open is
var _balg_deel := 0.0                    ## 0 = dicht, 1 = zo ver dat hij losschiet
var _balg_stap := 0.0                    ## zo ver zitten de bollen nu uit elkaar
var _balg_doel := 0.0                    ## en zo ver gaan ze zitten: een tik veert
var _balg_vingers := {}                  ## vinger -> [waar hij was, hoe ver hij al ging]
func _balg_dicht() -> float: return straal * 0.85
func _balg_wijd() -> float: return minf(straal * 1.9, (BREED - straal * 2.0 - 30.0) / maxf(1.0, bollen.size() - 1))      ## zo ver: dan schieten ze los
func _balg_trek(px: float) -> void: _balg_doel = maxf(_balg_doel, _balg_dicht()) + px / maxf(1.0, bollen.size() - 1)
func _balg_beweegt(g: Groep, _vast_: Array, dt: float) -> void:
	var n := g.l.size()
	_balg_doel = maxf(_balg_doel, _balg_dicht())
	_balg_stap = lerpf(maxf(_balg_stap, _balg_dicht()), _balg_doel, 1.0 - exp(-14.0 * dt))
	_balg_deel = clampf((_balg_stap - _balg_dicht()) / maxf(1.0, _balg_wijd() - _balg_dicht()), 0.0, 1.0)
	_kleef = lerpf(14.0, 40.0, _balg_deel)
	hoogte = lerpf(balg_hoog, 1.0, _balg_deel)                    # half open klinkt het al bijna gewoon
	var half := (n - 1) * 0.5 * _balg_stap
	if _balg_vingers.is_empty() and not bezig or _hand != Vector2.INF: g.m = g.m.lerp(Vector2(BREED * 0.5, _klem(g.m).y), 1.0 - exp(-4.0 * dt))
	if not bezig: g.m.x = clampf(g.m.x, minf(BREED * 0.5, half + straal + 2.0), maxf(BREED * 0.5, BREED - half - straal - 2.0))
	var tril := (1.0 - _balg_deel) * (0.0 if bezig else 1.3)
	for k in n: g.l[k].p = g.l[k].p.lerp(g.m + Vector2(-half + k * _balg_stap, 0) + Vector2(sin(_t * 47.0 + k * 2.1), cos(_t * 53.0 + k * 1.3)) * tril, 1.0 - exp(-20.0 * dt))
	var ruk := clampi(int(_balg_deel * 7.0), 0, 7)
	if ruk != _ruk: Geluid.toon("trek", RUK[ruk] - 5, -5.0 if ruk > _ruk else -10.0)
	_ruk = ruk
	if _balg_deel >= 0.985: _balg_open(g)

func _balg_open(g: Groep) -> void:
	balg = false
	_balg_vingers.clear()
	_groepen.erase(g)
	for b: Bol in g.l:
		b.bij = null
		b.net_los = g
		b.veer = 1.0
		b.veer_t = 0.0
		_ringen.append([b.p, 0.0, b.kleur, straal])
	Geluid.toon("plop_los", 3)
	if not Hoofd.rust: Input.vibrate_handheld(20)
	_zwijg()
	_na_open()

func _na_open() -> void:
	bezig = true
	for b in bollen: b.vinger = -2
	var l := volgorde()
	for i in l.size():
		l[i].v = Vector2.ZERO
		if not Hoofd.rust: create_tween().tween_property(l[i], "p", plek_van(i, l.size()), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hoogte = 1.0                                                  # nu hoor je hem goed
	if not Hoofd.rust: await get_tree().create_timer(0.5).timeout
	if not is_inside_tree(): await _nooit
	await zeg()
	bezig = false
	open.emit()

## Wie raakt wie? Glijd je vlug langs elkaar, dan gebeurt er niets; blijf je even hangen, of laat je los, dan kleven ze.
func _raken(dt: float) -> void:
	if balg or bezig or not kleeft or _t < _hangt_om: return
	for i in bollen.size():
		for j in range(i + 1, bollen.size()):
			var a := bollen[i]
			var b := bollen[j]
			if a.bij != null and a.bij == b.bij or a.groei < 1.0 or b.groei < 1.0: continue
			var af := a.p.distance_to(b.p)
			for q: Array in [[a, b], [b, a]]:
				if q[0].net_los != null and af > straal * raak * 1.12 and bollen.all(func(c: Bol) -> bool: return c == q[0] or c.p.distance_to(q[0].p) > straal * raak * 1.08): q[0].net_los = null
			var vinger := _vast(a) or _vast(b) or a.bij != null and a.bij.l.any(_vast) or b.bij != null and b.bij.l.any(_vast)
			if af < straal * raak:
				var langzaam := maxf(a.v.length() if _vast(a) else 0.0, b.v.length() if _vast(b) else 0.0) < 105.0
				if (a.net_los != null or b.net_los != null) and vinger: continue
				var w := a if _vast(a) else b
				if vinger:
					w.raakt = w.raakt + dt if langzaam else 0.0
					if w.raakt < 0.05: continue
				_plak(a, b)
				return
			elif not vinger and af < straal * (raak + (TREK_AAN if not brokken else 0.3)) and a.net_los == null and b.net_los == null:      # bijna: dan zoeken ze elkaar zelf op
				var kant := (b.p - a.p) / maxf(1.0, af)
				if a.bij == null: a.v += kant * 420.0 * dt
				else: a.bij.v += kant * 300.0 * dt
				if b.bij == null: b.v -= kant * 420.0 * dt
				else: b.bij.v -= kant * 300.0 * dt
	if vol() and not _heel_bezig:
		var vinger := bollen.any(_vast)
		var rustig := not vinger or bollen.all(func(b: Bol) -> bool: return not _vast(b) or b.v.length() < 26.0)
		var recht := absf(sin(_groepen[0].hoek)) < (0.12 if not vinger else 0.3)
		_vol_t = _vol_t + dt if rustig and recht else 0.0
		if _vol_t > (0.34 if vinger else 0.1) and verteld == "": _is_heel()

## Alles zit vast: het hele woord klinkt, en dan hoort het verhaal het ook.
func _is_heel() -> void:
	if _heel_bezig: return
	_heel_bezig = true
	bezig = true
	for b in bollen: b.vinger = -2
	var g := _groepen[0]
	_hoek_recht(g)
	g.hoek = 0.0
	var l := klanken_van(g)
	verteld = "".join(PackedStringArray(l))
	await zeg_heel()
	if not is_inside_tree(): await _nooit
	_heel_bezig = false
	bezig = false
	geplakt.emit(l)

# ------------------------------------------------------------------ het geluid

func _duur(k: String) -> float:
	if k.begins_with("#"): return _laad(k).get_length() if _laad(k) != null else WOORD
	return float(_maten.get(k, 300)) / 1000.0
func _kort(k: String) -> float: return KORT.get(k, GEWOON) if not k.begins_with("#") else WOORD

func _laad(k: String) -> AudioStream:
	if not _kas.has(k):
		var pad := "res://stem/klank/%s.ogg" % k if not k.begins_with("#") else "res://stem/woord/%s.ogg" % k.trim_prefix("#").to_lower()
		_kas[k] = load(pad) if ResourceLoader.exists(pad) else null
		if _kas[k] != null and OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(_kas[k]): AudioServer.register_stream_as_sample(_kas[k])
	return _kas[k]

## Laat een bol zijn klank zeggen; hoogstens `tot` s.
func _klink(b: Bol, tot: float) -> void:
	klinkt.emit(b.klank)
	var s := minf(tot, _duur(b.klank))
	b.set_meta("tot", _t + s)
	_ringen.append([b.p, 0.0, b.kleur, straal])
	if Hoofd.rust or Hoofd.vlug: return
	for p: AudioStreamPlayer in _spelers: if p.playing and not _sterft.has(p): _sterft[p] = 0.07      # de vorige vloeit uit in deze
	var str := _laad(b.klank)
	if str == null: return
	var p := _spelers[_beurt]
	_beurt = (_beurt + 1) % _spelers.size()
	_sterft.erase(p)
	p.stop()
	p.stream = str
	p.volume_db = 0.0
	p.pitch_scale = hoogte
	p.play()
	Geluid.begint.emit("bol/" + b.klank, 0.0)      # voor een proef, en voor wie nakijkt of er twee door elkaar praten
	if tot < _duur(b.klank): p.set_meta("uit", _t + tot)
	else: p.set_meta("uit", INF)

func _zwijg() -> void:
	for p in _spelers: if p.playing and not _sterft.has(p): _sterft[p] = 0.08
	_nr = -1
	_rij.clear()
	_rondes = 0

## Hoe lang het van de ene bol naar de andere duurt: de klank zelf, en dan de weg.
func _tijd_naar(a: Bol, b: Bol) -> float:
	if balg: return _kort(a.klank) * lerpf(0.5, 2.1 * traag, _balg_deel)      # dicht: twee keer te vlug; hoe verder open, hoe langzamer
	return (_kort(a.klank) * traag + maxf(0.0, a.p.distance_to(b.p) - _stap_breed()) / VAART) / hoogte

func _begin_woord() -> void:
	_rij = volgorde()
	_nr = -1
	_sinds = 0.0
	_rust = 0.0

func _woord_loopt(dt: float) -> void:
	for p: AudioStreamPlayer in _spelers:
		if p.playing and not _sterft.has(p) and _t >= float(p.get_meta("uit", INF)): _sterft[p] = 0.06
	for p: AudioStreamPlayer in _sterft.keys():
		_sterft[p] -= dt
		if _sterft[p] <= 0.0 or not p.playing:
			p.stop()
			_sterft.erase(p)
		else: p.volume_db = linear_to_db(clampf(_sterft[p] / 0.07, 0.001, 1.0))
	_eigen -= dt
	if _rij.is_empty():
		if bollen.any(_vast) and not bezig and not _heel_bezig and _eigen <= 0.0: _begin_woord()      # zolang je schuift hoor je het steeds opnieuw
		return
	_sinds += dt
	if _nr < 0:
		if _sinds < _rust: return
		_nr = 0
		_sinds = 0.0
		_zeg_bol(0)
		return
	if _nr < _rij.size() - 1:
		var s := _tijd_naar(_rij[_nr], _rij[_nr + 1])
		if _sinds < s: return
		_sinds = minf(_sinds - s, 0.03)
		_nr += 1
		_zeg_bol(_nr)
		return
	if _sinds < _laatste_duur(): return
	if _rondes > 0: _rondes -= 1
	if _rondes > 0 or bollen.any(_vast) and not bezig and not _heel_bezig:
		var was := _rij
		_rij = volgorde()
		_nr = -1
		_sinds = 0.0
		_rust = 0.16 + 0.35 * _gemiddeld(was)
	else:
		_rij.clear()
		_nr = -1

func _gemiddeld(l: Array[Bol]) -> float:
	var s := 0.0
	for i in l.size() - 1: s += _tijd_naar(l[i], l[i + 1]) / maxf(1.0, l.size() - 1)
	return s

func _laatste_duur() -> float:
	var b := _rij[-1]
	if _rij.size() == 1: return _duur(b.klank)                # een bol alleen zingt zijn hele klank
	return minf(_duur(b.klank), maxf(_kort(b.klank) * 1.7, _gemiddeld(_rij) * 0.8))

func _zeg_bol(i: int) -> void:
	var b := _rij[i]
	_klink(b, _tijd_naar(b, _rij[i + 1]) + 0.02 if i < _rij.size() - 1 else _laatste_duur())

## Zeg het woord van nu, een keer, op de afstand van nu.
func zeg(keer := 1) -> void:
	if bollen.is_empty(): return
	_begin_woord()
	_rondes = keer
	if Hoofd.rust or Hoofd.vlug:
		for b in _rij: klinkt.emit(b.klank)
		_rij.clear()
		return
	while is_inside_tree() and not _rij.is_empty(): await get_tree().process_frame
	if not is_inside_tree(): await _nooit

func praat() -> bool: return not _rij.is_empty() or _heel_bezig

## Het hele woord, zoals je het gewoon zegt. Is er geen opname, dan de klanken vlak achter elkaar.
func zeg_heel() -> void:
	_zwijg()
	var l := volgorde()
	var w := "".join(PackedStringArray(l.map(func(b: Bol) -> String: return b.klank)))
	if Hoofd.rust or Hoofd.vlug: return
	_ringen.append([_midden(l), 0.0, Color("fff6c8"), straal * 1.5])
	if ResourceLoader.exists("res://stem/woord/%s.ogg" % w):
		Geluid.stem("woord/" + w)
		var s := Geluid.stem_duur()
		var som := 0.0
		for b in l: som += _kort(b.klank)
		for b in l:                                               # de mondjes doen het woord na
			klinkt.emit(b.klank)
			b.set_meta("tot", _t + _kort(b.klank) / som * s + 0.05)
			await get_tree().create_timer(_kort(b.klank) / som * s).timeout
			if not is_inside_tree(): await _nooit
		await get_tree().create_timer(0.12).timeout
	else: await zeg()

# ------------------------------------------------------------------ iemand anders doet iets

## Het woord draait om als een stokje: soep wordt poes. Van `kant` -1 over de bovenkant naar links, 1 naar rechts.
func draai_om(kant := 1) -> void:
	if not vol(): return
	var g := _groepen[0]
	bezig = true
	verteld = ""
	if not Hoofd.rust:
		Geluid.speel("zwiep", -3.0)
		var t := create_tween()
		t.tween_method(func(q: float) -> void: g.hoek = q * PI * kant, 0.0, 1.0, 0.62).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await t.finished
		if not is_inside_tree(): await _nooit
	g.hoek = 0.0
	g.l.reverse()
	for k in g.l.size():
		if Hoofd.rust: g.l[k].p = _plek_in(g, k)
		g.l[k].veer = 0.8
		g.l[k].veer_t = 0.0
	Geluid.toon("plop", 3)
	_vol_t = 0.0
	bezig = false
	await _is_heel()

## De eersten worden de laatsten: in een boog langs elkaar. Eend doet dat.
func verwissel(s := 0.7) -> void:
	if bollen.is_empty() or vol(): return
	bezig = true
	var l := volgorde()
	var van := l.map(func(b: Bol) -> Vector2: return b.p)
	var n := l.size()
	if Hoofd.rust:
		for k in n: l[k].p = van[n - 1 - k]
	else:
		Geluid.speel("zwiep", -4.0)
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			for k in n:
				var a: Vector2 = van[k]
				var b: Vector2 = van[n - 1 - k]
				l[k].p = a.lerp(b, q) + Vector2(0, sin(q * PI) * (-46.0 if k < n / 2 else 40.0 if k > (n - 1) / 2 else 0.0)), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): await _nooit
	bezig = false

## Iemand plakt ze zelf: bol voor bol naar elkaar toe (`tot` 1 = helemaal).
func schuif_samen(tot := 1.0, s := 0.8) -> void:
	bezig = true
	var l := volgorde()
	var m := _midden(l)
	var van := l.map(func(b: Bol) -> Vector2: return b.p)
	if Hoofd.rust:
		for k in l.size(): l[k].p = m + Vector2((k - (l.size() - 1) * 0.5) * _stap_breed(), 0)
	else:
		var t := create_tween()
		t.tween_method(func(q: float) -> void: for k in l.size(): l[k].p = (van[k] as Vector2).lerp(m + Vector2((k - (l.size() - 1) * 0.5) * _stap_breed(), 0), q * tot), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): await _nooit
	bezig = false

## Het woord wordt het ding: de bollen vloeien in elkaar, en met een plof is het er. Met `naar` vliegt het daarheen (kunstpixels) en is het klaar; anders blijft het staan tot weg().
func wordt(plaat: Texture2D, naar := Vector2.INF, groot := 1.0) -> void:
	_zwijg()
	bezig = true
	var m := _midden(bollen)
	if Hoofd.rust:
		_leeg()
		return
	var l := bollen.duplicate()
	var van := l.map(func(b: Bol) -> Vector2: return b.p)
	_groepen.clear()
	for b: Bol in l: b.bij = null
	Geluid.speel("tover", -6.0)
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		_kleef = 18.0 + q * 26.0
		for k in l.size():
			l[k].p = (van[k] as Vector2).lerp(m, q) + Vector2.from_angle(_t * 9.0 + k * TAU / l.size()) * sin(q * PI) * 7.0
			l[k].groei = 1.0 - 0.25 * q
			l[k].licht = q, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if not is_inside_tree(): await _nooit
	for b: Bol in l: _spetter(m, 7, b.kleur, Color.WHITE, 1.6)
	_ringen.append([m, 0.0, Color.WHITE, straal])
	_ringen.append([m, -0.08, Color("fff0a8"), straal])
	bollen.clear()
	_ding = plaat
	_ding_p = m
	Geluid.speel("poef", -4.0)
	Geluid.speel("ster", -2.0)
	t = create_tween()
	t.tween_method(func(q: float) -> void: _ding_s = q * groot, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
	if not is_inside_tree(): await _nooit
	await get_tree().create_timer(0.5).timeout
	if naar != Vector2.INF and is_inside_tree(): await ding_naar(naar, 0.5)
	bezig = false

func ding_naar(naar: Vector2, klein := 1.0, s := 0.8) -> void:
	if Hoofd.rust or _ding == null: return
	Geluid.speel("zwiep", -8.0)
	var van := _ding_p
	var groot := _ding_s
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		_ding_p = van.lerp(naar, q) - Vector2(0, sin(q * PI) * 26.0)
		_ding_s = lerpf(groot, groot * klein, q), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_ding = null
	_ringen.append([naar, 0.0, Color.WHITE, 8.0])
	_spetter(naar, 8, Color("fff0a8"), Color.WHITE)

## Een bol valt eruit (een druppel sloeg hem weg, of Eend stootte hem): hij plonst op `naar` en drijft van daar weg, steeds zachter.
func valt_weg(i: int, naar: Vector2, drijft := Vector2(-70, 26)) -> void:
	var l := volgorde()
	if i < 0 or i >= l.size(): return
	var b := l[i]
	if b.bij != null: _laat_los(b)
	if Hoofd.rust:
		bollen.erase(b)
		return
	bezig = true
	b.vinger = -2
	b.net_los = null
	var van := b.p
	Geluid.speel("plop_los")
	var t := create_tween()
	t.tween_method(func(q: float) -> void: b.p = Vector2(lerpf(van.x, naar.x, q), lerpf(van.y, naar.y, q * q) - sin(q * PI) * 12.0), 0.0, 1.0, 0.5)
	await t.finished
	if not is_inside_tree(): await _nooit
	Geluid.speel("plonsje", 2.0)
	_spetter(naar, 12, Color("bfe6fa"), Color.WHITE, 1.2)
	bezig = false
	bollen.erase(b)
	_drijvers.append([b, naar, drijft, 0.0, 0])

## Er komt een bol bij op plaats `i` van `n`: hij komt uit een mond (of een snavel), en zegt zijn klank.
func komt_erbij(k: String, i: int, mond: Variant) -> void:
	var b := Bol.new()
	b.klank = k
	b.kleur = Mondje.kleur(k)
	b.mondje = k
	b.fase = _t
	var l := volgorde()
	l.insert(mini(i, l.size()), b)
	var n := l.size()
	for g: Groep in _groepen.duplicate(): for q: Bol in g.l: q.bij = null
	_groepen.clear()
	verteld = ""
	b.p = mond.call() if mond is Callable else mond
	bollen.append(b)
	_laad(k)
	if Hoofd.rust:
		for j in n: l[j].p = plek_van(j, n)
		return
	bezig = true
	b.groei = 0.2
	var van := l.map(func(q: Bol) -> Vector2: return q.p)
	_klink(b, 9.0)
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		for j in n:
			var naar := plek_van(j, n)
			l[j].p = (van[j] as Vector2).lerp(naar, 1.0 - pow(1.0 - q, 2.2)) + (Vector2(0, -sin(q * PI) * 22.0) if l[j] == b else Vector2.ZERO)
		b.groei = minf(1.0, 0.2 + q * 1.5), 0.0, 1.0, 0.8)
	await t.finished
	if not is_inside_tree(): await _nooit
	b.groei = 1.0
	await get_tree().create_timer(0.2).timeout
	bezig = false

var _drijvers: Array = []                ## [bol, waar hij plonsde, waarheen hij drijft, s geleden, hoe vaak hij nog riep]
func _drijf(dt: float) -> void:
	for q: Array in _drijvers:
		q[3] += dt
		var b: Bol = q[0]
		var g: float = q[3] / 4.2
		b.p = (q[1] as Vector2) + (q[2] as Vector2) * g + Vector2(0, sin(q[3] * 3.0) * 1.6)
		b.groei = clampf(1.0 - g * 0.45, 0.0, 1.0) * (1.0 if g < 0.85 else (1.0 - g) / 0.15)
		if q[3] > 0.55 * (q[4] + 1) and q[4] < 5:             # je hoort hem nog: t, t, t
			q[4] += 1
			b.set_meta("tot", _t + 0.16)
			var str := _laad(b.klank)
			if str != null and not Hoofd.vlug:
				var p := _spelers[_beurt]
				_beurt = (_beurt + 1) % _spelers.size()
				_sterft.erase(p)
				p.stream = str
				p.volume_db = -5.0 * q[4]
				p.pitch_scale = 1.0
				p.set_meta("uit", INF)
				p.play()
	_drijvers = _drijvers.filter(func(q: Array) -> bool: return q[3] < 4.2)

## Alles weg, met een zuchtje.
func weg() -> void:
	_zwijg()
	bezig = true
	if not Hoofd.rust and not bollen.is_empty():
		var l := bollen.duplicate()
		var t := create_tween()
		t.tween_method(func(q: float) -> void: for b: Bol in l: b.groei = 1.0 - q, 0.0, 1.0, 0.22)
		await t.finished
		if not is_inside_tree(): await _nooit
		for b: Bol in l: _spetter(b.p, 4, b.kleur, Color.WHITE)
		Geluid.speel("plop", -8.0)
	_leeg()

## Een handje laat zien wat je kunt doen. Hangen ze los: het schuift de ene naar de andere en weer terug, en je hoort het vlugger worden. Zit het vast: het trekt een eind rond. Bij Haas: het trekt.
func wijs() -> void:
	if bezig or bollen.is_empty() or Hoofd.rust or bollen.any(_vast): return
	bezig = true
	var l := volgorde()
	var b := l[0]
	var van := b.p
	var naar := van.lerp(l[1].p, 0.52) if l.size() > 1 else van
	if balg:
		b = l[-1]
		van = b.p
	elif vol():
		b = l[-1]
		van = b.p
	elif _groepen.size() == 1 and b.bij != null:                 # er zijn er al twee aan elkaar: neem de losse
		for q in l: if q.bij == null: b = q
		van = b.p
		naar = van.lerp(_groepen[0].m, 0.45)
	_hand = van + Vector2(44, 74)
	var t := create_tween()
	t.tween_property(self, "_hand", van, 0.55).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_hand_neer = true
	Geluid.speel("tik", -8.0)
	_rondes = 9
	_begin_woord()
	var m := _groepen[0].m if vol() else Vector2.ZERO
	t = create_tween()
	if brokken and vol():                                        # een lied: het handje trekt er een brok af, en laat het erboven hangen
		var eraf := b.p + Vector2(0, -46)
		los([], b)
		t.tween_method(func(q: float) -> void:
			b.p = van.lerp(eraf, q)
			_hand = b.p, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif vol() and not balg:
		var g := _groepen[0]
		t.tween_method(func(q: float) -> void:
			g.hoek = sin(q * PI) * -0.75
			_hand = _plek_in(g, g.l.size() - 1), 0.0, 1.0, 1.5)
	elif balg:
		var s0 := maxf(_balg_doel, _balg_dicht())
		t.tween_method(func(q: float) -> void:
			_balg_doel = s0 + q * (_balg_wijd() - _balg_dicht()) * 0.3      # het handje trekt echt een stuk, en dat blijft
			_hand = l[-1].p, 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE)
	else:
		t.tween_method(func(q: float) -> void:
			var w := van.lerp(naar, q)
			_hand = w
			b.p = w, 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
		t.tween_interval(0.5)
		t.tween_method(func(q: float) -> void:
			var w := naar.lerp(van, q)
			_hand = w
			b.p = w, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_rondes = 0
	_hand_neer = false
	t = create_tween()
	t.tween_property(self, "_hand", _hand + Vector2(40, 80), 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	_hand = Vector2.INF
	_stil = 0.0
	bezig = false

## De volgorde klopt nog niet: het handje tilt de eerste die verkeerd hangt over de anderen heen naar zijn plek. De eerste keer brengt het hem weer terug; met `blijft` laat het hem daar hangen.
func wijs_om(goed: Array, blijft := false) -> void:
	if bezig or bollen.size() != goed.size() or Hoofd.rust or bollen.any(_vast) or not _groepen.is_empty(): return
	var l := volgorde()
	var i := 0
	while i < l.size() and l[i].klank == goed[i]: i += 1
	var b: Bol = null
	for q: Bol in l.slice(i): if q.klank == goed[mini(i, goed.size() - 1)] and b == null: b = q
	if i >= l.size() or b == null: return
	bezig = true
	var nieuw: Array[Bol] = l.duplicate()
	nieuw.erase(b)
	nieuw.insert(i, b)
	var van := {}
	for q in l: van[q] = q.p
	_hand = b.p + Vector2(44, 74)
	var t := create_tween()
	t.tween_property(self, "_hand", b.p, 0.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_hand_neer = true
	_klink(b, 1.0)
	b.veer = 0.6
	b.veer_t = 0.0
	var schuif := func(q: float) -> void:
		for k in nieuw.size():
			var c := nieuw[k]
			c.p = (van[c] as Vector2).lerp(plek_van(k, nieuw.size()), q) + (Vector2(0, -sin(q * PI) * 52.0) if c == b else Vector2.ZERO)
		_hand = b.p
	t = create_tween()
	t.tween_method(schuif, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_klink(b, 1.0)
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree(): await _nooit
	if not blijft:
		t = create_tween()
		t.tween_method(schuif, 1.0, 0.0, 0.8).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): await _nooit
	_hand_neer = false
	t = create_tween()
	t.tween_property(self, "_hand", _hand + Vector2(40, 80), 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	_hand = Vector2.INF
	_stil = 0.0
	bezig = false

## De allereerste keer: het handje schuift de eerste twee echt tegen elkaar. Plop. De laatste is voor het kind. `tot` = zoveel bollen plakt het (bij vier klanken soms drie).
func doe_voor(tot := 2) -> void:
	if bezig or bollen.size() < 2 or Hoofd.rust or bollen.any(_vast) or not _groepen.is_empty(): return
	bezig = true
	var l := volgorde()
	var b := l[0]
	var van := b.p
	var naar := l[1].p - (l[1].p - van).normalized() * straal * (raak - 0.14)
	_hand = van + Vector2(44, 74)
	var t := create_tween()
	t.tween_property(self, "_hand", van, 0.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_hand_neer = true
	Geluid.speel("tik", -8.0)
	_rondes = 9
	_begin_woord()
	t = create_tween()
	t.tween_method(func(q: float) -> void:
		b.p = van.lerp(naar, q)
		_hand = b.p, 0.0, 1.0, 1.7).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_plak(b, l[1])
	for i in range(2, mini(tot, l.size())):
		var c := l[i]
		if b.bij == null or c.bij != null: break
		var was := c.p
		_hand_neer = false
		t = create_tween()
		t.tween_property(self, "_hand", was, 0.4).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): await _nooit
		if b.bij == null: break
		_hand_neer = true
		var eind: Vector2 = _plek_in(b.bij, b.bij.l.size() - 1) + Vector2.from_angle(b.bij.hoek) * straal * (raak - 0.14)
		t = create_tween()
		t.tween_method(func(q: float) -> void:
			c.p = was.lerp(eind, q)
			_hand = c.p, 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): await _nooit
		_plak(l[i - 1], c)
	_hand_neer = false
	_rondes = 0
	t = create_tween()
	t.tween_interval(0.35)
	t.tween_property(self, "_hand", _hand + Vector2(40, 80), 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	_hand = Vector2.INF
	_stil = 0.0
	bezig = false

## Het handje neemt een bol alleen mee, ergens heen, en laat hem daar hangen.
func neem_mee(naar: Vector2) -> void:
	if bezig or bollen.is_empty() or Hoofd.rust: return
	bezig = true
	var b := bollen[0]
	var van := b.p
	_hand = van + Vector2(44, 74)
	var t := create_tween()
	t.tween_property(self, "_hand", van, 0.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_hand_neer = true
	_rondes = 2
	_begin_woord()
	t = create_tween()
	t.tween_method(func(q: float) -> void:
		b.p = van.lerp(naar, q)
		_hand = b.p, 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree(): await _nooit
	_hand_neer = false
	t = create_tween()
	t.tween_property(self, "_hand", _hand + Vector2(40, 80), 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	_hand = Vector2.INF
	_stil = 0.0
	bezig = false

## Zolang deed het kind niets.
func stil() -> float: return _stil
func rust_even() -> void: _stil = 0.0

# ------------------------------------------------------------------ de vinger

func _dichtst(p: Vector2, ruim: float) -> Bol:
	var beste: Bol = null
	var af := INF
	for b in bollen:
		var d := b.p.distance_to(p)
		if d < straal * ruim and d < af and b.groei > 0.6 and not _vast(b):
			af = d
			beste = b
	return beste

func _has_point(p: Vector2) -> bool:
	if not visible or bollen.is_empty(): return false
	if balg: return Rect2(bollen[0].p, Vector2.ZERO).expand(bollen[-1].p).grow(straal + 16.0).has_point(naar_kunst(p))
	return bollen.any(func(b: Bol) -> bool: return b.p.distance_to(naar_kunst(p)) < straal * 1.35)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	var vinger: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: pak(naar_kunst(e.position), vinger)
		else: laat(vinger)
		accept_event()
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		sleep(naar_kunst(e.position), vinger)

func pak(p: Vector2, vinger := -1) -> void:
	_stil = 0.0
	if bezig or slot: return
	if balg:
		_balg_vingers[vinger] = [p, 0.0]
		Geluid.toon("tik", 4, -9.0)
		gepakt.emit()
		return
	var b := _dichtst(p, 1.35)
	if b == null: return
	b.vinger = vinger
	b.waar = p
	b.greep = b.p - p
	b.veer = 0.5
	b.veer_t = 0.0
	b.raakt = 0.0
	b.set_meta("van", p)
	b.set_meta("toen", _t)
	verteld = ""
	_vol_t = 0.0
	Geluid.toon("tik", 4, -9.0)
	gepakt.emit()
	_zwijg()
	_klink(b, 0.6)                                                # eerst zegt hij zijn eigen klank: een tikje is genoeg. Hou je hem vast, dan begint het hele woord
	_eigen = _kort(b.klank) + 0.24 if not balg else 0.1

func sleep(p: Vector2, vinger := -1) -> void:
	if balg and _balg_vingers.has(vinger):
		var d: Vector2 = p - _balg_vingers[vinger][0]
		_balg_vingers[vinger] = [p, _balg_vingers[vinger][1] + d.length()]
		_balg_trek(absf(d.x) * 0.9)
		_groepen[0].m.x += d.x * 0.5
		_stil = 0.0
		return
	for b in bollen: if b.vinger == vinger:
		b.waar = p
		_stil = 0.0

func laat(vinger := -1) -> void:
	if _balg_vingers.has(vinger):
		if _balg_vingers[vinger][1] < 7.0 and balg:                # een tik: hij springt een stukje open, en je hoort het nog eens
			_balg_trek((_balg_wijd() - _balg_dicht()) * (bollen.size() - 1) * 0.24)
			for b in bollen:
				b.veer = 0.8
				b.veer_t = 0.0
			_rondes = 1
			_begin_woord()
		_balg_vingers.erase(vinger)
		_stil = 0.0
		return
	for b in bollen: if b.vinger == vinger:
		b.vinger = -2
		if (b.waar - (b.get_meta("van", b.waar) as Vector2)).length() < 6.0 and _t - float(b.get_meta("toen", 0.0)) < 0.5: _hups(b)
		b.raakt = 0.0
		b.net_los = null
		b.v = b.v.limit_length(190.0) * 0.55
		_stil = 0.0
		if not _rij.is_empty(): _rondes = maxi(_rondes, 1)

## Een tikje op een bol: hij zegt zijn klank, en hupst een stukje naar zijn buur toe. Wie alleen maar tikt komt er dus ook.
func _hups(b: Bol) -> void:
	var c: Bol = null
	for q in bollen: if q != b and (q.bij == null or q.bij != b.bij) and (c == null or q.p.distance_to(b.p) < c.p.distance_to(b.p)): c = q
	b.v = Vector2.ZERO
	if c == null or not kleeft or Hoofd.rust: return
	var kant := (c.p - b.p).normalized()
	var ver := minf(20.0, maxf(0.0, b.p.distance_to(c.p) - straal * (raak - 0.15)))
	Geluid.speel("boing", -14.0)
	if b.bij != null:
		b.bij.v += kant * ver * 5.2
		return
	var van := b.p
	create_tween().tween_method(func(g: float) -> void: if not _vast(b) and b.bij == null: b.p = van + kant * ver * g - Vector2(0, sin(g * PI) * 9.0), 0.0, 1.0, 0.26)

func _notification(wat: int) -> void:
	if wat == NOTIFICATION_APPLICATION_FOCUS_OUT or wat == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree(): for b in bollen: b.vinger = -2

## Voor de proefspeler: waar elke bol op het scherm is.
func vlakken() -> Dictionary:
	var uit := {}
	if not visible: return uit
	var l := volgorde()
	for i in l.size(): uit["bol:%d:%s" % [i, l[i].klank]] = Rect2(global_position + op_scherm(l[i].p) - Vector2(straal, straal) * _f, Vector2(straal, straal) * 2.0 * _f)
	return uit

# ------------------------------------------------------------------ tekenen

func _toon(dt: float) -> void:
	var waar := PackedVector4Array()
	var kleuren := PackedVector4Array()
	var plet := PackedVector4Array()
	var trek := balg or bollen.any(_vast)
	if not trek or not kleeft and not balg: _kleef = lerpf(_kleef, 18.0 if kleeft else 2.0, 1.0 - exp(-9.0 * dt))      # losse woorden trekken niet aan elkaar
	var alle: Array[Bol] = bollen.duplicate()
	for q: Array in _drijvers: alle.append(q[0])
	for i in MEEST:
		if i >= alle.size():
			waar.append(Vector4.ZERO)
			kleuren.append(Vector4.ZERO)
			plet.append(Vector4(1, 0, 0, 1))
			continue
		var b := alle[i]
		var aan := _t < float(b.get_meta("tot", 0.0))
		b.licht = lerpf(b.licht, 1.0 if aan else 0.0, 1.0 - exp((-30.0 if aan else -9.0) * dt)) if b.groei >= 1.0 or aan else b.licht
		b.mond = lerpf(b.mond, 1.0 if aan else 0.0, 1.0 - exp((-34.0 if aan else -14.0) * dt))
		var tril := b.veer * exp(-5.5 * b.veer_t) * sin(b.veer_t * 31.0)
		var p := _zweef(b)
		var r := straal * b.groei * (1.0 + 0.09 * b.licht + tril * 0.13 + (0.05 if _vast(b) else 0.0))
		var s := clampf(b.v.length() * 0.00085, 0.0, 0.24) if _vast(b) or b.bij == null else 0.0
		var kant := b.v.normalized() if b.v.length() > 1.0 else Vector2.RIGHT
		if absf(tril) > 0.02 and s < 0.02:
			kant = Vector2.RIGHT
			s = tril * 0.22
		if balg and b.bij != null and not bollen.any(_vast):       # dichtgeknepen
			kant = Vector2.RIGHT
			s = -0.24 + sin(_t * 50.0 + i) * 0.03
		waar.append(Vector4(p.x, p.y, r if b.brok == "" else 0.0, b.licht))      # een brok is geen zeepbel: die is getekend (_teken_boven)
		var k := b.kleur
		kleuren.append(Vector4(k.r, k.g, k.b, 1.0))
		plet.append(Vector4(kant.x, kant.y, s, clampf(b.groei * 1.6, 0.0, 1.0)))
	_verf.set_shader_parameter("n", mini(alle.size(), MEEST))
	_verf.set_shader_parameter("bol", waar)
	_verf.set_shader_parameter("kleur", kleuren)
	_verf.set_shader_parameter("plet", plet)
	_verf.set_shader_parameter("kleef", _kleef)
	_verf.set_shader_parameter("tijd", _t)
	for q: Array in _ringen: q[1] += dt
	_ringen = _ringen.filter(func(q: Array) -> bool: return q[1] < 0.55)
	for q: Array in _spat:
		q[2] += dt
		q[1].y += 210.0 * dt
		q[0] += q[1] * dt
	_spat = _spat.filter(func(q: Array) -> bool: return q[2] < q[4])
	_onder.queue_redraw()
	_boven.queue_redraw()

func _zweef(b: Bol) -> Vector2:
	if b.bij != null or _vast(b) or b.groei < 1.0: return b.p
	return b.p + Vector2(cos(_t * 0.9 + b.fase) * 1.2, sin(_t * 1.5 + b.fase) * 2.2)

func _spetter(p: Vector2, n: int, a: Color, b: Color, hard := 1.0) -> void:
	if Hoofd.rust: return
	for i in n: _spat.append([p, Vector2.from_angle(i * TAU / n + randf() * 0.5) * randf_range(36.0, 84.0) * hard + Vector2(0, -34), 0.0, (a if i % 2 else b).lightened(0.15), randf_range(0.3, 0.6)])

## Het draadje tussen twee losse bollen, met stipjes op de maat van de tijd, en het vonkje dat van de ene naar de andere loopt.
func _teken_onder() -> void:
	for q: Array in _ringen:
		if q[1] < 0.0: continue
		var g: float = q[1] / 0.55
		_onder.draw_arc(q[0], q[3] + 2.0 + 17.0 * (1.0 - pow(1.0 - g, 2.0)), 0.0, TAU, 40, Color(q[2].lightened(0.45), (1.0 - g) * 0.85), 2.0 if g < 0.5 else 1.0)
	if balg or bollen.size() < 2 or _heel_bezig: return
	var l := _rij if not _rij.is_empty() else volgorde()
	for i in l.size() - 1:
		var a := l[i]
		var b := l[i + 1]
		if a.bij != null and a.bij == b.bij or a.groei < 1.0 or b.groei < 1.0: continue
		var n := _boog(a, b)
		if n.is_empty(): continue
		var tik := maxi(2, roundi(n[2] / 7.0))
		for k in range(1, tik):
			var p := _op_boog(n, float(k) / tik).round()
			_onder.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(Stijl.RAND, 0.35))
			_onder.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(1, 1, 1, 0.92))

## Een brok: het blijft recht op zijn naad, en zingt met zijn eigen mond.
func _teken_brok(b: Bol) -> void:
	var q := Platen.plaat(BROK_VEL, "%s#%d" % [b.brok, int(b.mond > 0.4)])
	if q == null: return
	var tril := b.veer * exp(-5.5 * b.veer_t) * sin(b.veer_t * 31.0)
	var k := Vector2(1.0 + tril * 0.1, 1.0 - tril * 0.14) * minf(1.0, b.groei) * (1.0 + 0.07 * b.licht + (0.04 if _vast(b) else 0.0))
	var p := _zweef(b) + Vector2(0, -2.0 * b.licht)
	_boven.draw_texture_rect(q.tex, Rect2((p + (q.schuif + Vector2(0, 8)) * k).round(), (q.maat() * k).round()), false)

func _boog(a: Bol, b: Bol) -> Array:
	var p := _zweef(a)
	var q := _zweef(b)
	var af := p.distance_to(q)
	if af < straal * 2.0 + 3.0: return []
	var k := (q - p) / af
	return [p + k * straal, q - k * straal, af - straal * 2.0, minf(9.0, (af - straal * 2.0) * 0.12)]
func _op_boog(n: Array, g: float) -> Vector2: return (n[0] as Vector2).lerp(n[1], g) + Vector2(0, sin(g * PI) * n[3])

func _teken_boven() -> void:
	var alle: Array[Bol] = bollen.duplicate()
	for q: Array in _drijvers: alle.append(q[0])
	if brokken: alle.sort_custom(func(a: Bol, b: Bol) -> bool: return a.p.x > b.p.x)      # van rechts naar links: het nopje ligt over de volgende heen
	for b in alle:
		if b.groei < 0.25: continue
		if b.brok != "":
			_teken_brok(b)
			continue
		var stap := clampi(roundi(b.mond * (Mondje.STAPPEN - 1)), 0, Mondje.STAPPEN - 1)
		var t := Mondje.plaat(b.mondje, stap) if b.plaatje == null else b.plaatje
		var p := _zweef(b) + Vector2(0, straal * 0.1)
		if b.mond > 0.5: p += Vector2(sin(_t * 44.0) * 0.7, 0)
		var m := t.get_size() * minf(1.0, b.groei) * (straal / 27.0 if straal < 23.0 else 1.0)
		if b.plaatje != null: m = t.get_size() * minf(1.0, b.groei) * minf(1.0, straal * 1.55 / maxf(1.0, maxf(t.get_width(), t.get_height()))) * (1.0 + 0.15 * b.mond)
		_boven.draw_texture_rect(t, Rect2((p - m * 0.5).round(), m.round()), false, b.tint)
	# het vonkje: het loopt even hard als het geluid
	if not _rij.is_empty() and _nr >= 0 and _nr < _rij.size() - 1 and not balg:
		var a := _rij[_nr]
		var b := _rij[_nr + 1]
		var n := _boog(a, b)
		if not n.is_empty():
			var s := _tijd_naar(a, b)
			var k := _kort(a.klank) * 0.6
			var g := clampf((_sinds - k) / maxf(0.02, s - k), 0.0, 1.0)
			for i in 4:
				var q := _op_boog(n, maxf(0.0, g - i * 0.055)).round()
				if i == 0:
					_boven.draw_rect(Rect2(q - Vector2(4, 1), Vector2(9, 3)), Color("fff3b0"))
					_boven.draw_rect(Rect2(q - Vector2(1, 4), Vector2(3, 9)), Color("fff3b0"))
					_boven.draw_rect(Rect2(q - Vector2(2, 2), Vector2(5, 5)), Color("ffd84d"))
					_boven.draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), Color.WHITE)
				else: _boven.draw_rect(Rect2(q - Vector2(1, 1), Vector2(2, 2)), Color(1.0, 0.9, 0.45, 0.8 - i * 0.2))
	if balg and not bezig and not bollen.is_empty():              # hier trek je: aan elk eind een pijl die naar buiten wijst
		var ver := 5.0 + 5.0 * absf(sin(_t * 3.4))
		for kant: int in [-1, 1]:
			var q := (bollen[0].p if kant < 0 else bollen[-1].p) + Vector2(kant * (straal + ver), 0)
			for laag in 2:
				for i in 9 - laag * 2:
					var h := (9 - laag * 2 - i) * 2 - 1
					_boven.draw_rect(Rect2((q + Vector2(kant * (i + laag) - (1 if kant < 0 else 0), -h * 0.5)).round(), Vector2(1, h)), Color("8a5a1e") if laag == 0 else Color("ffb43c"))
	for q: Array in _spat: _boven.draw_rect(Rect2((q[0] as Vector2).round() - Vector2(1, 1), Vector2(3, 3) if q[2] < q[4] * 0.6 else Vector2(2, 2)), q[3])
	if _ding != null and _ding_s > 0.02:
		var m := _ding.get_size() * _ding_s
		_boven.draw_texture_rect(_ding, Rect2((_ding_p - m * 0.5).round(), m.round()), false)
	if _hand != Vector2.INF:
		var h := hand()
		_boven.draw_texture(h, (_hand - Vector2(7, 2 if _hand_neer else 6)).round())

static var _handje: Texture2D
static func hand() -> Texture2D:
	if _handje == null:
		_handje = load("res://schermen/wereld/dier.gd").teken([
			".......RRRR.............", "......RhhhhR............", "......RhWWhR............", "......RhWWhR............", "......RhhhhR............", "......RhhhhR............", "......RhhhhR............", "......RhhhhRRRR.........",
			"......RhhhhRhhhRRR......", "......RhhhhRhhhRhhRR....", ".RRR..RhhhhRhhhRhhRhR...", "RhhhR.RhhhhhhhhhhhRhhR..", "RhhhhRRhhhhhhhhhhhhhhR..", ".RhhhhRhhhhhhhhhhhhhhR..", "..RhhhhhhhhhhhhhhhhhhR..", "...RhhhhhhhhhhhhhhhhsR..",
			"...RhhhhhhhhhhhhhhhhsR..", "....RhhhhhhhhhhhhhhsR...", ".....RhhhhhhhhhhhhhsR...", "......RhhhhhhhhhhhsR....", "......RBBBBBBBBBBBBR....", "......RBbBBBbBBBbBBR....", "......RRRRRRRRRRRRRR...."],
			{"R": Color("6b4a3c"), "h": Color("ffd9b8"), "W": Color("fff3e8"), "s": Color("eab792"), "B": Color("7fb8e0"), "b": Color("fffaf0")})
	return _handje
