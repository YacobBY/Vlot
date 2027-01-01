# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat er in de spelletjes klinkt: woorden, stukjes van woorden, losse klanken, en een paar eigen geluidjes. Losse geluidjes van het hele spel gaan gewoon via `Geluid`.
##   var s := stem.woord("banaan")           zegt het, en geeft hoeveel tellen dat duurt
##   stem.woord("sok", 4)                     vier halve tonen hoger: zo zingt de waslijn
##   stem.stuk("banaan", 1)                   "ba"
##   stem.zin("stap_wil_over", "krul")        een zin uit spelletjes/zinnen.json. Is er nog geen opname, dan duurt hij 60 ms per letter en mompelt het dier erbij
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
	return s.get_length() / hoogte

static func halve(n: float) -> float: return pow(2.0, n / 12.0)

func woord(w: String, halve_ := 0.0, db := 0.0) -> float:
	var s := klink(MAP + "stem/woord/%s.ogg" % w, halve(halve_), db)
	return s if s > 0.0 else 0.6
func stuk(w: String, nr: int, halve_ := 0.0, db := 0.0) -> float:
	var s := klink(MAP + "stem/stuk/%s_%d.ogg" % [w, nr], halve(halve_), db)
	return s if s > 0.0 else 0.35
func klank(k: String, db := 0.0) -> float: return klink(MAP + "stem/klank/%s.ogg" % k, 1.0, db)
func geluid(naam: String, halve_ := 0.0, db := 0.0) -> float: return klink(MAP + "geluid/%s.ogg" % naam, halve(halve_), db)

func vers(naam: String, nr: int, halve_ := 0.0, db := 0.0) -> float: return klink(MAP + "stem/vers/%s_%d.ogg" % [naam, nr], halve(halve_), db)

func zin(id: String) -> float:
	var z: Dictionary = zinnen().get(id, {"wie": "krul", "tekst": id})
	var s := klink("res://stem/nl/%s.ogg" % id)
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
