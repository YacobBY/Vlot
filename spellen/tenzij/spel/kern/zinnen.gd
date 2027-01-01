# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zinnen
extends RefCounted
## Wat er gezegd wordt (verhaal/zinnen.json).   Zinnen.van("een_vlek") -> {"wie", "tekst", "kijk"}     Zinnen.woorden_van("nl/een_vlek") -> 2   (Geluid schat er de duur mee als er geen opname is)
static var _alle := {}

static func alle() -> Dictionary:
	if _alle.is_empty(): _alle = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	return _alle
static func van(id: String) -> Dictionary:
	if not alle().has(id): push_error("zin '%s' bestaat niet" % id)
	return alle().get(id, {"wie": "puntkomma", "tekst": id})
static func tekst(id: String) -> String: return van(id)["tekst"]
static func woorden_van(id: String) -> int:
	var k := id.get_file()
	return str(alle()[k]["tekst"]).split(" ").size() if alle().has(k) else 1
