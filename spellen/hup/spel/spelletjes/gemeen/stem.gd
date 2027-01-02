# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat er in de spelletjes klinkt: woorden, stukjes van woorden, losse klanken, en een paar eigen geluidjes. Losse geluidjes van het hele spel gaan gewoon via `Geluid`.
##   var s := stem.woord("banaan")           zegt het, en geeft hoeveel tellen dat duurt
##   stem.woord("sok", 4)                     vier halve tonen hoger: zo zingt de waslijn
##   stem.stuk("banaan", 1)                   "ba"
##   stem.zin("stap_wil_over", "krul")        een zin uit spelletjes/zinnen.json. Is er nog geen opname, dan duurt hij 60 ms per letter en mompelt het dier erbij
##   stem.vers("aftel", 13)                   een stukje van een versje; klinkt het vorige nog, dan komt dit erna
##   stem.lus("lang_m")   stem.lus("")        een klank die blijft klinken
const MAP := "res://spelletjes/"
const LETTER_S := 0.06
static var _woorden := {}
static var _zinnen := {}

var _pot: Array[AudioStreamPlayer] = []
var _beurt := 0
var _kas := {}
var _lus: Array[AudioStreamPlayer] = []
var _lus_wat := ""
var _lus_t := 0.0
var _lus_om := 0
var _lus_db := -80.0
var lus_hoogte := 1.0
var lus_wil := 0.0                  ## 0 tot 1: hoe hard de lus moet klinken

static func woorden() -> Dictionary:
	if _woorden.is_empty(): _woorden = JSON.parse_string(FileAccess.get_file_as_string(MAP + "woorden.json"))["woorden"]
	return _woorden
static func stukken(w: String) -> int: return int(woorden().get(w, {}).get("stukken", 1))
static func zinnen() -> Dictionary:
	if _zinnen.is_empty(): _zinnen = JSON.parse_string(FileAccess.get_file_as_string(MAP + "zinnen.json"))["zinnen"]
	return _zinnen

func _ready() -> void:
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pot.append(p)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_lus.append(p)

func _stroom(pad: String) -> AudioStream:
	if not _kas.has(pad): _kas[pad] = load(pad) if ResourceLoader.exists(pad) else null
	return _kas[pad]

## Speelt een bestand en geeft hoe lang het duurt (0 = het is er niet).
func klink(pad: String, hoogte := 1.0, db := 0.0) -> float:
	var s := _stroom(pad)
	if s == null: return 0.0
	var p := _pot[_beurt]
	_beurt = (_beurt + 1) % _pot.size()
	p.stream = s
	p.pitch_scale = hoogte
	p.volume_db = db
	p.play()
	Geluid.begint.emit("spel/" + pad.get_file().get_basename(), db)      # voor een proef, en voor wie nakijkt of er twee door elkaar praten
	return s.get_length() / hoogte

static func halve(n: float) -> float: return pow(2.0, n / 12.0)

# ------------------------------------------------------------------ stemmen: nooit twee door elkaar
# De spelletjes zijn gemaakt toen de dieren nog mompelden. Met echte stemmen praatte Krul ("Ik wil naar de overkant", ruim drie tellen) dwars door het woord
# heen dat het spel al na een tel zei, en klonken twee stukjes van een versje tegelijk als het kind vlug tikte. Daarom:
#   een zin      wacht tot wat er klinkt uit is, en wat het spel daarna uit zichzelf zegt wacht tot de zin uit is
#   een vinger   gaat voor: wat het spel zegt als antwoord op een tik of een veeg klinkt meteen, en de zin die nog liep houdt op (veld.gd roept raak())
#   een vers     komt stukje na stukje
#   een stuk     breekt het vorige stukje van het woord af: ba-naan, niet baa met naan erdoorheen
# Woorden mogen wel samen klinken: zo zingt de waslijn. De klok is die van het toestel: het geluid loopt ook door als het beeld hapert.
var _zin_tot := 0.0                 ## s: dan is de zin uit
var _stem_tot := 0.0                ## s: dan is het laatste woord, stukje of klank uit
var _vers_tot := 0.0                ## s: dan is het laatste stukje van het versje uit
var _raak_tot := 0.0                ## s: tot dan is wat er klinkt het antwoord op een vinger
var _rij_tot := 0.0                 ## s: dan is het laatste dat moest wachten uit
var _rij: Array = []                ## wat nog moet beginnen, op volgorde: [wanneer, pad, hoogte, db, soort]
var _zin_speler: AudioStreamPlayer
var _stuk_speler: AudioStreamPlayer
static func _nu() -> float: return Time.get_ticks_msec() / 1000.0

## Er kwam een vinger op het scherm.
func raak() -> void: _raak_tot = _nu() + 0.3

func _vloei_weg(p: AudioStreamPlayer, s := 0.07) -> void:
	if p == null or not p.playing: return
	var t := create_tween()
	t.tween_property(p, "volume_db", -50.0, s)
	t.tween_callback(p.stop)

func _start(pad: String, hoogte: float, db: float, soort: String) -> void:
	klink(pad, hoogte, db)
	var p := _pot[(_beurt + _pot.size() - 1) % _pot.size()]
	if soort == "zin": _zin_speler = p
	elif soort == "stuk": _stuk_speler = p

## Zegt het nu, of zodra het mag (`vanaf`, s op de klok). Geeft hoe lang het duurt tot het uit is; 0 = het bestand is er niet.
func _spreek(pad: String, hoogte: float, db: float, vanaf: float, soort := "") -> float:
	var s := _stroom(pad)
	if s == null: return 0.0
	var nu := _nu()
	if soort in ["", "stuk"] and nu < _raak_tot and _zin_tot > nu:      # het kind doet al iets: de zin hoeft niet meer
		_vloei_weg(_zin_speler, 0.12)
		_rij = _rij.filter(func(q: Array) -> bool: return q[4] != "zin")
		_zin_tot = nu
		vanaf = nu
	var begin := maxf(nu, vanaf)
	if begin - nu >= 0.03 and soort != "zin": begin = maxf(begin, _rij_tot)      # wat moest wachten komt na elkaar, niet alles tegelijk zodra de zin uit is
	var eind := begin + s.get_length() / hoogte
	if begin - nu >= 0.03 and soort != "zin": _rij_tot = eind
	match soort:
		"zin": _zin_tot = eind
		"vers": _vers_tot = eind
	if soort != "zin": _stem_tot = maxf(_stem_tot, eind)
	if begin - nu < 0.03: _start(pad, hoogte, db, soort)
	else:
		_rij.append([begin, pad, hoogte, db, soort])
		_rij.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return eind - nu

func woord(w: String, halve_ := 0.0, db := 0.0) -> float:
	var s := _spreek(MAP + "stem/woord/%s.ogg" % w, halve(halve_), db, _zin_tot)
	return s if s > 0.0 else 0.6
func stuk(w: String, nr: int, halve_ := 0.0, db := 0.0) -> float:
	_vloei_weg(_stuk_speler)                                # het vorige stukje vloeit weg
	var s := _spreek(MAP + "stem/stuk/%s_%d.ogg" % [w, nr], halve(halve_), db, _zin_tot, "stuk")
	return s if s > 0.0 else 0.35
func klank(k: String, db := 0.0) -> float: return _spreek(MAP + "stem/klank/%s.ogg" % k, 1.0, db, _zin_tot)
func geluid(naam: String, halve_ := 0.0, db := 0.0) -> float: return klink(MAP + "geluid/%s.ogg" % naam, halve(halve_), db)

## Een stukje van een versje. Klinkt het vorige stukje nog, dan komt dit erna: elk stukje duurt ruim een tel.
func vers(naam: String, nr: int, halve_ := 0.0, db := 0.0) -> float: return _spreek(MAP + "stem/vers/%s_%d.ogg" % [naam, nr], halve(halve_), db, maxf(_zin_tot, _vers_tot), "vers")
## Zo lang klinkt het versje nog, in s.
func vers_bezig() -> float: return maxf(0.0, _vers_tot - _nu())
## Zo lang praat er nog iemand (een zin, een woord, een stukje), in s.
func bezig() -> float: return maxf(0.0, maxf(_zin_tot, _stem_tot) - _nu())

func zin(id: String) -> float:
	var z: Dictionary = zinnen().get(id, {"wie": "krul", "tekst": id})
	var s := _spreek("res://stem/nl/%s.ogg" % id, 1.0, 0.0, maxf(_zin_tot, _stem_tot), "zin")
	if s > 0.0: return s
	var brom := "praat_" + str(z["wie"])                  # het gemompel van dit dier, als het spel dat heeft
	if Geluid.bestaat(brom): Geluid.speel(brom, -6.0)
	return maxf(0.7, str(z["tekst"]).length() * LETTER_S)

## Alvast uitpakken: in de browser hapert anders het eerste keer.
func haal_vast(paden: Array) -> void:
	for pad: String in paden:
		var s := _stroom(pad)
		if s != null and OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s): AudioServer.register_stream_as_sample(s)

func lus(naam: String) -> void:
	_lus_wat = naam
	_lus_t = 0.0
	for p in _lus:
		p.stop()
		p.stream = _stroom(MAP + "geluid/%s.ogg" % naam) if naam != "" else null
	lus_wil = 0.0

## Twee spelers om de beurt, zodat de klank zonder gat doorloopt (waarom geen gewone lus staat in kern/geluid.gd).
func _process(dt: float) -> void:
	while not _rij.is_empty() and _rij[0][0] <= _nu():
		var q: Array = _rij.pop_front()
		_start(q[1], q[2], q[3], q[4])
	if _lus_wat == "" or _lus[0].stream == null: return
	var doel := linear_to_db(maxf(lus_wil, 0.0001))
	_lus_db = move_toward(_lus_db, doel, dt * (500.0 if doel > _lus_db else 160.0))
	for p in _lus:
		p.volume_db = _lus_db
		p.pitch_scale = lus_hoogte
	if lus_wil <= 0.0 and _lus_db < -50.0:
		if _lus_t > 0.0:
			for p in _lus: p.stop()
			_lus_t = 0.0
		return
	_lus_t -= dt * lus_hoogte
	if _lus_t <= 0.0:
		_lus_om = 1 - _lus_om
		_lus[_lus_om].play()
		_lus_t = _lus[0].stream.get_length() - 0.05
