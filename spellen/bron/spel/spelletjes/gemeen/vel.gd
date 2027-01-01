# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de vier spelletjes: vellen in spelletjes/beeld/, gemaakt door gereedschap/kunst/spelletjes/vel.py. Een plaat is [vel, stuk, schuif]: schuif = linkerbovenhoek ten opzichte van de voet.
##   Vel.ding("kast")      Vel.dier("vos", "praatA", 3)      Vel.beeld("breedkade")
const MAP := "res://spelletjes/beeld/"

static var _vellen := {}
static var _los := {}

static func beeld(naam: String) -> Texture2D:
	if not _los.has(naam): _los[naam] = load(MAP + naam + ".png") if ResourceLoader.exists(MAP + naam + ".png") else null
	return _los[naam]

static func _vel(naam: String) -> Dictionary:
	if not _vellen.has(naam):
		var j := {}
		if FileAccess.file_exists(MAP + naam + ".json"): j = JSON.parse_string(FileAccess.get_file_as_string(MAP + naam + ".json"))["platen"]
		var uit := {}
		for n: String in j:
			var q: Dictionary = j[n]
			uit[n] = [beeld(naam), Rect2(q["x"], q["y"], q["b"], q["h"]), Vector2(q["dx"], q["dy"])]
		_vellen[naam] = uit
	return _vellen[naam]

static func heeft(vel: String, naam: String) -> bool: return _vel(vel).has(naam)
static func plaat(vel: String, naam: String) -> Array: return _vel(vel).get(naam, [])
static func ding(naam: String) -> Array: return plaat("spul", naam)

## Een dier in een houding. Is die er van deze kant niet, dan staat het gewoon.
static func dier(id: String, houding := "rust", kant := 0) -> Array:
	var v := _vel("dieren/" + id)
	for n: String in ["%s/%d" % [houding, kant], "%s/%d" % [houding, 0 if kant in [0, 1] else 3], "rust/%d" % kant]: if v.has(n): return v[n]
	return []

static func kan(id: String, houding: String) -> bool:
	var v := _vel("dieren/" + id)
	return v.has(houding + "/0") or v.has(houding + "/3")

static func hoofd(wie: String, gevoel := "neutraal", mond := "0") -> Array:
	var v := _vel("hoofden")
	for n: String in ["%s/%s/%s" % [wie, gevoel, mond], "%s/%s/0" % [wie, gevoel], "%s/neutraal/%s" % [wie, mond], "%s/neutraal/0" % wie, "%s/neutraal/0" % wie.get_slice("@", 0)]: if v.has(n): return v[n]
	return dier(wie, "praatA" if mond in ["1", "2"] else "rust", 0)      # geen portret (Haan): dan zijn hele lijf
