# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zetsel
extends RefCounted
## Zet een zin in regels, woord voor woord, zodat je elk woord kunt aanwijzen. Een woord tussen {haken} heeft een stippellijn: daar zit een omschrijving onder. Wat erbij geplakt is staat op een strookje.
##   var z := Zetsel.zet([["Een {hoed} is rond,", false], ["behalve een emmer.", true]], 300.0, 20)
##   z.hoog     z.teken(doek, Vector2(x, y), kleur)     z.woord_op(punt) -> "hoed"     z.vlak_van("hoed") -> Rect2
const STROOK := Color("ffe9a8")
const STROOK_D := Color("e7c570")

var woorden := []                       ## {t, x, y, b, id, strook}
var hoog := 0.0
var maat := 20
var rij := 26.0
var letter: Font = Stijl.LEES

static func zet(stukjes: Array, breed: float, maat_ := 20, vet := false) -> Zetsel:
	var z := Zetsel.new()
	z.maat = maat_
	z.letter = Stijl.LEES_VET if vet else Stijl.LEES
	z.rij = roundf(maat_ * 1.3)
	var x := 0.0
	var y := 0.0
	var spatie := z.letter.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x
	for s: Array in stukjes:
		for w: String in str(s[0]).split(" ", false):
			var kaal := w.replace("{", "").replace("}", "")
			var anders := kaal.get_slice("|", 1).rstrip(".,:;?!") if kaal.contains("|") else ""      # {paraplu|schuilparaplu}: er staat paraplu, en de omschrijving is een andere
			if anders != "": kaal = kaal.get_slice("|", 0) + kaal.trim_prefix(kaal.get_slice("|", 0) + "|" + anders)
			var b := z.letter.get_string_size(kaal, HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x
			if x > 0.0 and x + b > breed:
				x = 0.0
				y += z.rij
			z.woorden.append({"t": kaal, "x": x, "y": y, "b": b, "id": (anders if anders != "" else kaal.rstrip(".,:;?!").to_lower()) if w.contains("{") else "", "strook": bool(s[1]) if s.size() > 1 else false})
			x += b + spatie
	z.hoog = y + z.rij
	return z

func vlak(i: int) -> Rect2: return Rect2(woorden[i]["x"], woorden[i]["y"], woorden[i]["b"], rij)
func woord_op(p: Vector2, ruim := 12.0) -> String:
	for i in woorden.size(): if woorden[i]["id"] != "" and vlak(i).grow(ruim).has_point(p): return woorden[i]["id"]
	return ""
func vlak_van(id: String) -> Rect2:
	for i in woorden.size(): if woorden[i]["id"] == id: return vlak(i)
	return Rect2()
func ids() -> Array: return woorden.map(func(w: Dictionary) -> String: return w["id"]).filter(func(q: String) -> bool: return q != "")

## `licht`: woorden die nu oplichten (id -> 0 tot 1). `t`: voor de stippellijn die loopt zolang hij nog niet aangetikt is (`nieuw`).
func teken(doek: CanvasItem, op: Vector2, kleur := Stijl.INKT, licht := {}, nieuw := {}, tijd := 0.0, strook_in := 1.0) -> void:
	var laatste := woorden.rfind_custom(func(w: Dictionary) -> bool: return w["strook"])
	for i in woorden.size():                                     # eerst de strookjes, als een stuk per regel
		var w: Dictionary = woorden[i]
		if not w["strook"]: continue
		var r := Rect2(op + Vector2(w["x"] - 4.0, w["y"] + 2.0), Vector2(w["b"] + 8.0, rij - 3.0))
		var volgt: bool = i < laatste and woorden[i + 1]["strook"] and woorden[i + 1]["y"] == w["y"]
		if volgt: r.size.x = woorden[i + 1]["x"] - w["x"] + 2.0
		doek.draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(STROOK_D, strook_in))
		doek.draw_rect(r, Color(STROOK, strook_in))
	for i in woorden.size():
		var w: Dictionary = woorden[i]
		var v := vlak(i)
		v.position += op
		if licht.has(w["id"]) and w["id"] != "": doek.draw_rect(v.grow_individual(3, 0, 3, 1), Color("ffd668", 0.75 * float(licht[w["id"]])))
		var k := kleur if not w["strook"] else Color("7a3b1e", strook_in)
		doek.draw_string(letter, v.position + Vector2(0, roundf(maat * 1.02)), w["t"], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, k)
		if w["id"] == "": continue
		var y := v.position.y + roundf(maat * 1.17)
		var loopt: float = fmod(tijd * 14.0, 6.0) if nieuw.has(w["id"]) else 0.0
		var dik := 2.6 if nieuw.has(w["id"]) else 2.0
		var x := v.position.x + loopt - 6.0
		while x < v.end.x:
			if x >= v.position.x - 0.5: doek.draw_rect(Rect2(x, y, minf(3.2, v.end.x - x), dik), Color("c05a2a") if nieuw.has(w["id"]) else Color("8a6a4a"))
			x += 6.0
