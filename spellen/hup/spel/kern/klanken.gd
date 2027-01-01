# SPDX-License-Identifier: GPL-3.0-or-later
class_name Klanken
extends RefCounted
## Een woord in klanken, zoals groep 3 het hakt: "boom" is b - oo - m. Een tweetekenklank (oo, aa, oe, ij) is een klank, en dus een blokje.
## En de regels van AVI-1 (docs/ONTWERP.md, "Wat een kind leest"): `mis()` zegt wat er aan een leeszin niet klopt. De proef test_leestekst.gd houdt elke leeszin ertegen.
##   Klanken.van("boot")                      ["b", "oo", "t"]
##   Klanken.mis("vos eet kaas.", kern)       []  = goed; anders ["'hond' is niet klankzuiver", ...]

const TWEE: Array[String] = ["aa", "ee", "oo", "uu", "oe", "eu", "ie", "ui", "ou", "au", "ei", "ij", "ng", "ch"]
const KLINKERS := ["a", "e", "i", "o", "u", "aa", "ee", "oo", "uu", "oe", "eu", "ie", "ui", "ou", "au", "ei", "ij"]
const WOORDEN_PER_ZIN := 5
## Deze kleine woorden kent een kind als plaatje: ze staan in elk boekje op AVI-Start, ook al zijn ze niet helemaal klankzuiver.
const VAST := ["de", "een", "het", "je", "we"]
## De volgorde van de letters in de meest gebruikte leesmethode (kern start tot en met 4). Verhaal 1 gebruikt alleen deze.
const TOT_KERN_4: Array[String] = ["i", "k", "m", "s", "p", "aa", "r", "e", "v", "n", "t", "ee", "b", "oo", "d", "oe", "z", "ij", "h", "w", "o", "a", "u", "j"]

static func van(woord: String) -> PackedStringArray:
	var w := kaal(woord)
	var uit := PackedStringArray()
	var i := 0
	while i < w.length():
		var n := 2 if w.substr(i, 2) in TWEE else 1
		uit.append(w.substr(i, n))
		i += n
	return uit

## Zonder leestekens: "kaas." wordt "kaas".
static func kaal(woord: String) -> String:
	var uit := ""
	for t in woord.to_lower(): if t.to_upper() != t.to_lower(): uit += t
	return uit

static func mis(zin: String, letters: Array = TOT_KERN_4) -> PackedStringArray:
	var uit := PackedStringArray()
	if zin != zin.to_lower(): uit.append("er staat een hoofdletter in '%s'" % zin)
	var woorden := zin.split(" ", false)
	if woorden.size() > WOORDEN_PER_ZIN: uit.append("'%s' heeft %d woorden" % [zin, woorden.size()])
	if woorden.size() > 1 and not zin.right(1) in [".", "?", "!"]: uit.append("'%s' heeft geen punt" % zin)
	for w in woorden:
		var k := van(w)
		if kaal(w) in VAST: continue
		for l in k: if not l in letters: uit.append("de klank '%s' in '%s' is nog niet aan de beurt" % [l, w])
		var soort := "".join(Array(k).map(func(l: String) -> String: return "k" if l in KLINKERS else "m"))
		if not soort in ["mk", "km", "mkm"]: uit.append("'%s' is %s en niet mk, km of mkm" % [w, soort])
		if k[-1] in ["b", "d", "g", "v", "z", "w", "j"]: uit.append("'%s' klinkt achteraan anders dan het er staat" % w)
		if k[-1] in ["a", "o", "u"]: uit.append("'%s' eindigt op een korte klinker die lang klinkt" % w)
		if k[-1] == "r" and k.size() > 1 and k[-2] in ["ee", "oo", "eu"]: uit.append("in '%s' klinkt de %s anders" % [w, k[-2]])
	return uit
