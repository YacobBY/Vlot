# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De plaatjes van de spelletjes. Alles staat op 1 kunstpixel; het veld vergroot.
##   var p := Beeld.ding("sok")                     uit spelletjes/beeld/dingen.png (gereedschap/kunst/spelletjes/dingen.gd)
##   var p := Beeld.dier("krul", "blijA", 0)        uit spelletjes/beeld/dieren.png; kant 0 rechtsvoor, 1 rechtsachter, 2 linksachter, 3 linksvoor
##   var p := Beeld.plek("geitwei", "hok#0")        uit het vel van een plek: eerst die van het spel (res://plekken), anders ons eigen exemplaar
## Een plaat is een Plaat met `tex`, `vak` (waar op het vel) en `schuif` (linksboven ten opzichte van het ankerpunt).
class Plaat extends RefCounted:
	var tex: Texture2D
	var vak: Rect2
	var schuif: Vector2
	func maat() -> Vector2: return vak.size

const EIGEN := "res://spelletjes/beeld/"
static var _vellen := {}
static var _platen := {}

static func _vel(pad: String) -> Dictionary:
	if not _vellen.has(pad):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")) if FileAccess.file_exists(pad + ".json") else {}
		_vellen[pad] = {"platen": j.get("platen", {}), "tex": load(pad + ".png") if ResourceLoader.exists(pad + ".png") else null}
	return _vellen[pad]

static func plaat(pad: String, naam: String) -> Plaat:
	var sleutel := pad + "|" + naam
	if not _platen.has(sleutel):
		var v := _vel(pad)
		var p: Plaat = null
		if v["platen"].has(naam) and v["tex"] != null:
			var q: Dictionary = v["platen"][naam]
			p = Plaat.new()
			p.tex = v["tex"]
			p.vak = Rect2(q["x"], q["y"], q["b"], q["h"])
			p.schuif = Vector2(q["dx"], q["dy"])
		_platen[sleutel] = p
	return _platen[sleutel]

static func ding(naam: String) -> Plaat: return plaat(EIGEN + "dingen", naam)

static func dier(wie: String, houding := "rust", kant := 0) -> Plaat:
	for n: String in ["%s/%s/%d" % [wie, houding, kant], "%s/%s/%d" % [wie, houding, 3 if kant in [2, 3] else 0], "%s/rust/%d" % [wie, kant], "%s/rust/0" % wie]:
		var p := plaat(EIGEN + "dieren", n)
		if p != null: return p
	return null

static func heeft_dier(wie: String, houding: String) -> bool: return _vel(EIGEN + "dieren")["platen"].has("%s/%s/0" % [wie, houding])

static func _plekmap(id: String) -> String: return "res://plekken/%s/" % id if ResourceLoader.exists("res://plekken/%s/achter.png" % id) else EIGEN + id + "/"
static func plek(id: String, naam: String) -> Plaat: return plaat(_plekmap(id) + "dingen", naam)
## Het hele beeld van een plek: "achter" of "boven" (de lucht erboven). null als het er niet is.
static var _heel := {}                 ## vasthouden: een textuur die niemand meer heeft is al weg voor hij op het scherm staat
static func achter(id: String, soort := "achter") -> Texture2D:
	var pad := _plekmap(id) + soort + ".png"
	if not _heel.has(pad): _heel[pad] = load(pad) if ResourceLoader.exists(pad) else null
	return _heel[pad]

## Wat er op een plaatje lijkt op een dier: dat heeft zelf al een gezicht, en doet zijn eigen mond open.
const DIER := {"kat": "kat", "olifant": "olifant", "haan": "haan", "slak": "krul", "muis": "muis", "vos": "vos", "vogel": "vogel"}
