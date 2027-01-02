# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat het spel onthoudt, in een bestand op het toestel zelf (user://bron.json; in de browser de opslag van de pagina). Er gaat niets naar buiten.
##   Staat.uit(1)   Staat.is_uit(1)      dit hoofdstukje is uit          Staat.pak("letter/m")   Staat.heeft("letter/m")   wat er in de zak zit
##   Staat.las("gracht")                 dit woord knipte het kind uit: geteld voor "Voor grote mensen"
##   Staat.druk(krant)                   elke krant die je maakte blijft bewaard, en hangt aan de lijn      Staat.krant("1")  de laatste van dat hoofdstuk
##   Staat.onthoud("eerlijk", true)      iets wat het verhaal later weten moet
##   gegevens["deel_van"], ["deel"]      in dit hoofdstuk was het kind bezig, bij dit deel: daar gaat het verder (Regie.deel)
##   Staat.instelling("achtergrond", true)   Staat.stel_in("achtergrond", false)

signal veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)

const BESTAND := "user://bron.json"
const LEEG := {"versie": 1, "hoofdstuk": 1, "deel_van": 0, "deel": 0, "uit": [], "tas": [], "gelezen": {}, "stukken": [], "kranten": [], "gedicht": [], "onthoud": {}, "instellingen": {}}

var plek := "gracht"
var gegevens: Dictionary = LEEG.duplicate(true)
var pad := BESTAND                      ## een proef zet hier een ander bestand neer

func _ready() -> void: laad()

func laad() -> void:
	gegevens = LEEG.duplicate(true)
	if not FileAccess.file_exists(pad): return
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(pad)) != OK or not j.data is Dictionary: return      # kapot: dan begint het vooraan, zonder melding
	for k: String in LEEG: if typeof(j.data.get(k)) == typeof(LEEG[k]) or LEEG[k] is int and j.data.get(k) is float: gegevens[k] = j.data[k]
	gegevens["uit"] = gegevens["uit"].map(func(n: Variant) -> int: return int(n))
	for k: String in ["hoofdstuk", "deel_van", "deel"]: gegevens[k] = int(gegevens[k])

func bewaar() -> void:
	var f := FileAccess.open(pad, FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(gegevens))
	f.close()
	veranderd.emit()

func uit(nr: int) -> void:
	if not nr in gegevens["uit"]: gegevens["uit"].append(nr)
	bewaar()
func is_uit(nr: int) -> bool: return nr in gegevens["uit"]

func pak(ding: String) -> void:
	if ding in gegevens["tas"]: return
	gegevens["tas"].append(ding)
	bewaar()
func geef(ding: String) -> void:
	gegevens["tas"].erase(ding)
	bewaar()
func heeft(ding: String) -> bool: return ding in gegevens["tas"]

func las(woord: String) -> void: _tel("gelezen", woord)
## Een krant erbij. `bij` = van welk hoofdstuk, of "los": die maakte je zomaar.
func druk(krant: Dictionary, bij := "los") -> void:
	var k := krant.duplicate(true)
	k["bij"] = bij
	gegevens["kranten"].append(k)
	if gegevens["kranten"].size() > 40: gegevens["kranten"].pop_front()
	bewaar()
func krant(bij := "") -> Dictionary:
	for i in range(gegevens["kranten"].size() - 1, -1, -1): if bij == "" or gegevens["kranten"][i].get("bij", "") == bij: return gegevens["kranten"][i]
	return {}
func onthoud(wat: String, waarde: Variant) -> void:
	gegevens["onthoud"][wat] = waarde
	bewaar()
func weet(wat: String, anders: Variant = null) -> Variant: return gegevens["onthoud"].get(wat, anders)
func heeft_gelezen(stuk: String) -> void:
	if stuk in gegevens["stukken"]: return
	gegevens["stukken"].append(stuk)
	bewaar()
func _tel(lijst: String, wat: String) -> void:
	gegevens[lijst][wat] = int(gegevens[lijst].get(wat, 0)) + 1
	bewaar()

func instelling(naam: String, anders: Variant = null) -> Variant: return gegevens["instellingen"].get(naam, anders)
func stel_in(naam: String, waarde: Variant) -> void:
	gegevens["instellingen"][naam] = waarde
	bewaar()
	instelling_veranderd.emit(naam, waarde)

func begin_opnieuw() -> void:
	var i: Dictionary = gegevens["instellingen"]
	gegevens = LEEG.duplicate(true)
	gegevens["instellingen"] = i
	bewaar()
