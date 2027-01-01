# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Past elke hele kop NIET, en passen de mooiste vondsten wel? (Een vel is op de smalste telefoon 336 breed, daar gaat 20 af.)
const Koppen := preload("res://spelletjes/schrappen/koppen.gd")
const MOOI := {"water": ["Burgemeester in het water gevallen", "Burgemeester gevallen"], "brood": ["Bakker gooit hongerige meeuwen", "Bakker gooit meeuwen"], "krant": ["Geit eet buurman op", "Buurman op", "Geit eet krant op"], "reiger": ["Reiger zegt drie uur", "Reiger helemaal niets", "Reiger lang", "Reiger zegt niets"],
	"piano": ["Wezel tilt een poot op", "Wezel tilt piano met een poot op"], "ring": ["Ekster steelt etalage", "Ekster steelt hem", "Ekster steelt ring uit etalage"], "brug": ["Brug gaat open voor grote boot", "Brug gaat", "Brug gaat niet open"], "zeehond": ["Zeehond burgemeester", "Zeehond slaapt in burgemeester"],
	"storm": ["Storm blaast hele markt de zee in", "Hele markt de zee in"], "kaas": ["Vos vol kaas", "Vos verloren", "Vos vindt kaas terug"], "friet": ["Meeuw pikt snackbar", "Meeuw pikt tafel"], "band": ["Otter vaart zwemband", "Otter vaart nooit"], "pan": ["Kok laat pan ontsnappen", "Kok laat boze pan ontsnappen", "Kok laat ontsnappen"],
	"broek": ["Agent zoekt onderbroek", "Agent zoekt heel grote onderbroek", "Agent grote onderbroek", "Eigenaar van onderbroek"], "kat": ["Bed gevonden", "Kat drie", "Kat onder bed gevonden", "Kat na drie dagen zoeken"]}
func _initialize() -> void:
	var l: Font = load("res://letters/Krant-Bold.ttf")
	var fout := 0
	for k: Dictionary in Koppen.lijst():
		var heel := regels(l, k["kop"], k["px"])
		var s := "%-8s %d regels van %d, heel %d" % [k["id"], k["regels"], k["px"], heel]
		if heel <= k["regels"]: s += "  PAST METEEN"; fout += 1
		for w: String in (k["mooi"] as String).to_lower().split(" "): if not w in (k["kop"] as String).to_lower().split(" "): s += "  STAAT ER NIET: " + w; fout += 1
		for m: String in MOOI[k["id"]] + [k["mooi"]]:
			var n := regels(l, m, k["px"])
			if n > k["regels"]: s += "  PAST NIET: %s (%d)" % [m, n]; fout += 1
		print(s)
	print("FOUTEN %d" % fout)
	quit(1 if fout else 0)
static func regels(l: Font, t: String, px: int) -> int:
	var x := 0.0
	var n := 1
	for w: String in t.split(" "):
		var b := l.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if x > 0.0 and x + b > 316.0: n += 1; x = 0.0
		x += b + px * 0.3
	return n
