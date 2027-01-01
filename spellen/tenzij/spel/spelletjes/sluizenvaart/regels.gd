# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De borden langs de sluizenvaart. Een regel is gegevens: een voorwaarde over de boot, en welke kant hij dan opgaat; de tekst wordt daaruit gemaakt.
##   var r := Regels.maak(2, boot, toeval)      -> {"tekst", "als", "kant", "wacht"}
##   Regels.kant(r, boot) -> "links"            Regels.waarom(r, boot) -> "Uw vlag is nat. Dus links."
## Een boot: {"vlag": "nat"|"droog", "lamp": "aan"|"uit", "mast": "omhoog"|"omlaag"}
## Een voorwaarde: ["vlag", "nat"]   ["en", a, b]   ["of", a, b]   ["niet", a]

const STANDEN := {"vlag": ["nat", "droog"], "lamp": ["aan", "uit"], "mast": ["omhoog", "omlaag"]}
## Hoe een voorwaarde klinkt: met = "boten met een natte vlag", wie = "wie een natte vlag heeft", uw = "uw vlag nat is", nu = "Uw vlag is nat."
const WOORD := {
	"vlag nat": {"met": "met een natte vlag", "wie": "een natte vlag heeft", "uw": "uw vlag nat is", "nu": "Uw vlag is nat.", "hun": "hun vlag nat is"},
	"vlag droog": {"met": "met een droge vlag", "wie": "een droge vlag heeft", "uw": "uw vlag droog is", "nu": "Uw vlag is droog.", "hun": "hun vlag droog is"},
	"lamp aan": {"met": "met de lamp aan", "wie": "zijn lamp aan heeft", "uw": "uw lamp aan is", "nu": "Uw lamp is aan.", "hun": "hun lamp aan is"},
	"lamp uit": {"met": "met de lamp uit", "wie": "zijn lamp uit heeft", "uw": "uw lamp uit is", "nu": "Uw lamp is uit.", "hun": "hun lamp uit is"},
	"mast omhoog": {"met": "met de mast omhoog", "wie": "zijn mast omhoog heeft", "uw": "uw mast omhoog is", "nu": "Uw mast is omhoog.", "hun": "hun mast omhoog is"},
	"mast omlaag": {"met": "met de mast omlaag", "wie": "zijn mast omlaag heeft", "uw": "uw mast omlaag is", "nu": "Uw mast is omlaag.", "hun": "hun mast omlaag is"},
}

static func geldt(als: Array, boot: Dictionary) -> bool:
	match als[0]:
		"en": return geldt(als[1], boot) and geldt(als[2], boot)
		"of": return geldt(als[1], boot) or geldt(als[2], boot)
		"niet": return not geldt(als[1], boot)
	return boot[als[0]] == als[1]

static func kant(r: Dictionary, boot: Dictionary) -> String: return r["kant"] if geldt(r["als"], boot) else andere(r["kant"])
static func andere(k: String) -> String: return "rechts" if k == "links" else "links"
static func _w(a: Array, vorm: String) -> String: return WOORD["%s %s" % [a[0], a[1]]][vorm]
static func _hoofd(s: String) -> String: return s[0].to_upper() + s.substr(1)

## De vormen per stap op de rivier. L = de kant als de voorwaarde geldt, R = de andere. a, b en c: losse voorwaarden over drie verschillende dingen.
static func vormen(stap: int, a: Array, b: Array, c: Array, l: String, r: String) -> Array:
	match stap:
		0: return [
			["Boten %s houden %s. Andere boten houden %s." % [_w(a, "met"), l, r], a],
			["Wie %s, houdt %s. Alle anderen houden %s." % [_w(a, "wie"), l, r], a],
			["%s is voor boten %s. %s is voor de rest." % [_hoofd(l), _w(a, "met"), _hoofd(r)], a],
			["Houd %s, tenzij %s. Dan houdt u %s." % [r, _w(a, "uw"), l], a]]
		1: return [
			["Boten %s houden %s, mits %s. Alle andere boten houden %s." % [_w(a, "met"), l, _w(b, "hun"), r], ["en", a, b]],
			["Wie %s of %s, houdt %s. De rest houdt %s." % [_w(a, "wie"), _w(b, "wie"), l, r], ["of", a, b]],
			["Boten %s houden %s, behalve als %s. De rest houdt %s." % [_w(a, "met"), l, _w(b, "hun"), r], ["en", a, ["niet", b]]],
			["Niemand gaat naar %s, tenzij hij %s. De rest gaat naar %s." % [l, _w(a, "wie"), r], a],
			["Houd %s. Dat geldt niet als %s: dan houdt u %s." % [r, _w(a, "uw"), l], a]]
	return [
		["Boten %s houden %s. Maar als ook %s, houden ze %s, net als de rest." % [_w(a, "met"), l, _w(b, "hun"), r], ["en", a, ["niet", b]]],
		["Boten %s houden %s. Andere boten ook, mits %s. De rest houdt %s." % [_w(a, "met"), l, _w(b, "hun"), r], ["of", a, b]],
		["Hoewel %s breder is, houdt u %s, tenzij %s en %s." % [l, r, _w(a, "uw"), _w(b, "uw")], ["en", a, b]],
		["%s is verboden voor boten %s, en ook voor boten %s. De rest houdt %s." % [_hoofd(r), _w(a, "met"), _w(b, "met"), r], ["of", a, b]],
		["Houd %s, tenzij %s en %s. Dan houdt u %s. Uw %s doet er niet toe." % [r, _w(a, "uw"), _w(b, "uw"), l, c[0]], ["en", a, b]]]

## Een nieuw bord. De kant ligt zo dat de boot, zoals hij nu is, niet vanzelf naar `liever` gaat: dan valt er iets te doen.
static func maak(stap: int, boot: Dictionary, liever: String, toeval: RandomNumberGenerator, vorig := "") -> Dictionary:
	var dingen: Array = STANDEN.keys()
	for i in 3:
		var j := toeval.randi_range(i, 2)
		var q: Variant = dingen[i]
		dingen[i] = dingen[j]
		dingen[j] = q
	var abc := dingen.map(func(d: String) -> Array: return [d, STANDEN[d][toeval.randi() % 2]])
	var l := "links" if toeval.randf() < 0.5 else "rechts"
	for keer in 12:
		var v := vormen(stap, abc[0], abc[1], abc[2], l, andere(l))
		var k: Array = v[toeval.randi() % v.size()]
		if k[0].left(12) == vorig.left(12) and keer < 8: continue
		var r := {"tekst": k[0], "als": k[1], "kant": l, "wacht": false}
		if liever != "" and kant(r, boot) == liever and keer < 11:
			l = andere(l)
			continue
		if stap > 0 and toeval.randf() < 0.55 and not k[0].contains("lamp") and k[0].length() < 84:
			r["wacht"] = true
			r["tekst"] += " Boten met de lamp aan wachten op de eenden."
		return r
	return {}

## Wat Puntkomma zegt als de boot afslaat: precies de woorden van het bord.
static func waarom(r: Dictionary, boot: Dictionary) -> String:
	var delen: Array[String] = []
	for a: Array in _losse(r["als"]):
		var zin: String = _w([a[0], boot[a[0]]], "nu")
		if not zin in delen: delen.append(zin)
	return "%s Dus wij gaan naar %s." % [" ".join(delen), kant(r, boot)]

static func _losse(als: Array) -> Array:
	if als[0] in ["en", "of"]: return _losse(als[1]) + _losse(als[2])
	return _losse(als[1]) if als[0] == "niet" else [als]

## Kan de boot bij dit bord allebei de kanten op, als het kind de goede dingen omzet?
static func beide(r: Dictionary) -> bool:
	var k := {}
	for v: String in STANDEN["vlag"]: for l: String in STANDEN["lamp"]: for m: String in STANDEN["mast"]: k[kant(r, {"vlag": v, "lamp": l, "mast": m})] = true
	return k.size() == 2
