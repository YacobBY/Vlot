# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat het spel onthoudt, in een bestand op het toestel zelf (user://tenzij.json; in de browser de opslag van de pagina). Er gaat niets naar buiten.
##   Staat.gegevens["deel"]              bij welk deel van het hoofdstukje je was: wie halverwege ophoudt gaat met Verder daar weer verder (Regie.delen)
##   Staat.uit(1)   Staat.is_uit(1)      dit hoofdstukje is uit          Staat.pak("friet")   Staat.heeft("friet")   wat er voorgoed in de zak zit
##   Staat.leer()                        de strookjes die de ambtenaar plakte (Regels.geleerd): die blijven hangen, ook morgen
##   Staat.gegevens["verboden"]          de regels die Reiger maakte over wat jij deed: [toestand, ...]
##   Staat.instelling("achtergrond", true)   Staat.stel_in("achtergrond", false)

signal veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)

const BESTAND := "user://tenzij.json"
const LEEG := {"versie": 1, "hoofdstuk": 1, "deel": 0, "uit": [], "tas": [], "geleerd": {}, "gevonden": [], "verboden": [], "naam": "", "kaderegel": "", "kade": 0, "race": {}, "verder": "", "was": "paraplu", "instellingen": {}}

var plek := "loketten"
var gegevens: Dictionary = LEEG.duplicate(true)
var pad := BESTAND                      ## een proef zet hier een ander bestand neer

func _ready() -> void: laad()

func laad() -> void:
	gegevens = LEEG.duplicate(true)
	if FileAccess.file_exists(pad):
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(pad)) == OK and j.data is Dictionary:      # kapot: dan begint het vooraan, zonder melding
			for k: String in LEEG: if typeof(j.data.get(k)) == typeof(LEEG[k]) or LEEG[k] is int and j.data.get(k) is float: gegevens[k] = j.data[k] if not LEEG[k] is int else int(j.data[k])
	gegevens["uit"] = gegevens["uit"].map(func(n: Variant) -> int: return int(n))
	gegevens["hoofdstuk"] = int(gegevens["hoofdstuk"])
	for w: String in gegevens["geleerd"]: for s: Dictionary in gegevens["geleerd"][w]: if s.has("benen"): s["benen"] = int(s["benen"])
	Regels.geleerd = gegevens["geleerd"]

func bewaar() -> void:
	var f := FileAccess.open(pad, FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(gegevens))
	f.close()
	veranderd.emit()

func leer() -> void:
	gegevens["geleerd"] = Regels.geleerd
	bewaar()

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

func instelling(naam: String, anders: Variant = null) -> Variant: return gegevens["instellingen"].get(naam, anders)
func stel_in(naam: String, waarde: Variant) -> void:
	gegevens["instellingen"][naam] = waarde
	bewaar()
	instelling_veranderd.emit(naam, waarde)

func begin_opnieuw() -> void:
	var i: Dictionary = gegevens["instellingen"]
	gegevens = LEEG.duplicate(true)
	gegevens["instellingen"] = i
	Regels.geleerd = gegevens["geleerd"]
	bewaar()
