# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regels
extends RefCounted
## De regelmachine, het hart van Tenzij. Een regel is gegevens (regels/regels.json), en of hij geldt rekent de wereld steeds opnieuw uit. Er is nergens een lijst met goede antwoorden:
## alles wat klopt met de letter, werkt.
##   Regels.mag("friet", t)            mag dit figuur nu gratis friet?           t = de toestand: {"boven": "emmer", "hand": "", "voet": "", "benen": 2, "naam": ""}
##   Regels.klopt("hoed", t)           is dit nu een hoed, volgens de omschrijving en wat er later bij geplakt is?
##   Regels.spoor("hoed", t)           waardoor klopte het: {"slot": "boven", "ding": "emmer"} of {"benen": 1}
##   Regels.leer("hoed", spoor)        dat gat is dicht: vanaf nu staat er "behalve een emmer", en dat geldt ook echt
##   Regels.stukjes("hoed")            de omschrijving om te tekenen: [[tekst, geplakt?], ...]
##   Regels.uitwegen("friet", tas)     elke manier die nu werkt; voor de proef en voor wie vastzit
## Een voorwaarde is een Dictionary, en alles wat erin staat moet kloppen: {"benen": 1, "boven": {"is": "rand"}}. Zie waar().

const PAD := "res://regels/regels.json"
const PLEKKEN: Array[String] = ["boven", "hand", "voet"]
const LEEG := {"boven": "", "hand": "", "voet": "", "benen": 2, "naam": ""}
const VOL := 6                          ## na zoveel strookjes geeft de ambtenaar het op, en komt er een laatste zin
const SLOT := "Wie dit helemaal uitleest, mag ook."

static var _alles := {}
static var geleerd := {}                ## woord -> [spoor, ...]; Staat bewaart het, op het toestel

static func alles() -> Dictionary:
	if _alles.is_empty(): _alles = JSON.parse_string(FileAccess.get_file_as_string(PAD))
	return _alles
static func ding(id: String) -> Dictionary: return alles()["dingen"].get(id, {"een": "iets", "is": ["voorwerp"]})
static func regel(id: String) -> Dictionary: return alles()["regels"][id]
static func woord(id: String) -> Dictionary: return alles()["woorden"][id]
static func een(id: String) -> String: return ding(id)["een"]
static func ogen(id: String) -> int: return int(ding(id).get("ogen", 0)) if id != "" else 0

# ------------------------------------------------------------------ rekenen

## Voldoet dit ding aan de eis? {} = elk ding is goed. {"is": "rand"}, {"is": ["rolt", "glijdt"]} (een van de twee), {"niet": "leeft"}.
static func voldoet(id: String, eis: Dictionary) -> bool:
	if id == "": return false
	var is_: Array = ding(id)["is"]
	if eis.has("is"):
		var wil: Variant = eis["is"]
		if not (wil if wil is Array else [wil]).any(func(w: String) -> bool: return w in is_): return false
	return not eis.has("niet") or not eis["niet"] in is_

static func waar(als: Dictionary, t: Dictionary) -> bool:
	for k: String in als:
		var w: Variant = als[k]
		match k:
			"boven", "hand", "voet":
				if w is bool: if (str(t.get(k, "")) != "") != w: return false
				if w is Dictionary and not voldoet(str(t.get(k, "")), w): return false
			"vast": if not ["boven", "hand"].any(func(p: String) -> bool: return voldoet(str(t.get(p, "")), w)): return false
			"benen": if int(t.get("benen", 2)) != int(w): return false
			"ogen": if 2 + PLEKKEN.reduce(func(som: int, p: String) -> int: return som + ogen(str(t.get(p, ""))), 0) < int(w): return false
			"naam": if str(t.get("naam", "")) != w: return false
			"woord": if not klopt(w, t): return false
			"niet": if waar(w, t): return false
			"of": if not (w as Array).any(func(q: Dictionary) -> bool: return waar(q, t)): return false
			"nooit": return false
	return true

## Klopt de omschrijving, met alles wat er al bij geplakt is? "behalve een emmer": een emmer telt niet mee, alsof hij er niet is. "op een been telt ook": dat is nu ook staan.
static func klopt(id: String, t: Dictionary) -> bool:
	var w := woord(id)
	for s: Dictionary in geleerd.get(id, []):
		if w["leert"] == "ook" and _past(s, t): return true
		if w["leert"] != "ook" and s.has("ding"):
			t = t.duplicate()
			for p: String in [w["slot"]] if w.has("slot") else PLEKKEN: if str(t.get(p, "")) == s["ding"]: t[p] = ""
	return waar(w["als"], t)

static func _past(s: Dictionary, t: Dictionary) -> bool:
	if s.has("ding"): return str(t.get("voet", "")) == s["ding"]
	return s.has("benen") and int(t.get("benen", 2)) == int(s["benen"]) and str(t.get("voet", "")) == ""

static func mag(id: String, t: Dictionary) -> bool: return is_vol(regel(id)["leert"]) or waar(regel(id)["mag"], t)
static func is_vol(id: String) -> bool: return geleerd.get(id, []).any(func(s: Dictionary) -> bool: return s.has("vol"))

## Waardoor klopte het (of, bij een verbod: waardoor klopte het niet)? Dat is wat de ambtenaar opschrijft.
static func spoor(id: String, t: Dictionary) -> Dictionary:
	var w := woord(id)
	if w["leert"] == "ook": return {"ding": t["voet"]} if str(t.get("voet", "")) != "" else {"benen": int(t.get("benen", 2))}      # je stond ergens op, of anders dan op twee benen
	if w.has("slot"): return {"ding": str(t.get(w["slot"], ""))}
	for p: String in ["hand", "boven", "voet"]:                               # welk ding deed het: zonder dat ding klopt het niet meer
		if str(t.get(p, "")) != "" and not klopt(id, t.merged({p: ""}, true)): return {"ding": t[p]}
	for p: String in PLEKKEN: if str(t.get(p, "")) != "" and not {"ding": t[p]} in geleerd.get(id, []) and klopt(id, LEEG.merged({p: t[p]}, true)): return {"ding": t[p]}      # twee dingen die het allebei doen: het eerste
	return {}

## Plakt het erbij. `tas` = wat het kind nog kan proberen: is er daarna niets meer dat werkt, of is het strookje lang genoeg, dan geeft de ambtenaar het op en mag iedereen die het uitleest.
static func leer(id: String, s: Dictionary, tas: Array = []) -> bool:
	var l: Array = geleerd.get_or_add(id, [])
	if s.is_empty() or is_vol(id) or s in l: return false
	l.append(s)
	if l.size() >= VOL or not tas.is_empty() and _regel_van(id) != "" and uitwegen(_regel_van(id), tas).is_empty(): l.append({"vol": true})
	return true

static func _regel_van(woord_: String) -> String:
	for r: String in alles()["regels"]: if regel(r)["leert"] == woord_: return r
	return ""

## Elke manier die werkt met deze spullen: [[spoor, toestand], ...], elk spoor een keer. Het figuur houdt hoogstens twee dingen vast, en staat ergens op.
static func uitwegen(id: String, tas: Array) -> Array:
	var uit := []
	var gezien := []
	for benen: int in [2, 1, 0]:
		for p: String in PLEKKEN:
			for d: String in [""] + tas:
				var t := LEEG.merged({"benen": benen, p: d}, true)
				if not mag(id, t): continue
				var s := spoor(regel(id)["leert"], t)
				if s in gezien: continue
				gezien.append(s)
				uit.append([s, t])
	return uit

## Waarom klopt het nog net niet? Een zin over wat dit figuur nu doet, uit de regel zelf: "Een kussen heeft geen rand; ik heb gevoeld." "" = er is niets te zeggen.
static func bijna(id: String, t: Dictionary) -> String:
	var b: Dictionary = woord(id).get("bijna", {})
	if b.is_empty() or klopt(id, t) != (woord(id)["leert"] == "ook"): return ""
	for s: Dictionary in geleerd.get(id, []):                                  # het werkte, tot er een strookje bij kwam
		if s.has("ding") and PLEKKEN.any(func(p: String) -> bool: return t.get(p, "") == s["ding"] and (not woord(id).has("slot") or woord(id)["slot"] == p)):
			return "%s telt %s; dat hangt er nu bij." % [hoofdletter(een(s["ding"])), "niet meer" if woord(id)["leert"] != "ook" else "ook als staan"]
	if b.has("plat") and int(t.get("benen", 2)) == 0 and str(t.get("boven", "")) != "": return b["plat"]
	if b.has("benen") and woord(id)["als"].has("benen") and int(t.get("benen", 2)) != int(woord(id)["als"]["benen"]): return b["benen"]
	for p: String in PLEKKEN: if b.has(p) and str(t.get(p, "")) != "": return str(b[p]).replace("{Een}", hoofdletter(een(t[p])))
	return b.get("niets", "")

# ------------------------------------------------------------------ opschrijven

## "een emmer", "een emmer en een vis", "een emmer, een vis en een hond"
static func rijtje(l: Array) -> String:
	if l.size() < 2: return "" if l.is_empty() else str(l[0])
	return ", ".join(l.slice(0, -1)) + " en " + str(l[-1])

## De omschrijving, in stukjes: [tekst, is het erbij geplakt]. Met {haakjes} om een woord met een stippellijn.
static func stukjes(id: String) -> Array:
	var w := woord(id)
	var l: Array = geleerd.get(id, []).filter(func(s: Dictionary) -> bool: return not s.has("vol"))
	if l.is_empty() or w["leert"] == "": return [[str(w["tekst"]) + ".", false]]
	var uit := []
	if w["leert"] == "ook":
		uit.append([str(w["tekst"]) + ".", false])
		for s: Dictionary in l: uit.append([hoofdletter(_ook(s)) + " telt ook.", true])
	else:
		var wat := rijtje(l.map(func(s: Dictionary) -> String: return een(s["ding"])))
		uit = [[str(w["tekst"]) + ",", false], [("behalve door " if w["leert"] == "door" else "behalve ") + wat + ".", true]]
	if is_vol(id): uit.append([SLOT, true])
	return uit

## Een nieuwe regel over precies wat dit figuur nu doet: "Het is verboden om op een been op een bal te staan met een vis boven je hoofd en een hond in je hand."
static func verbod(t: Dictionary) -> String:
	var hoe: Array = {2: ["", "staan"], 1: [" op een been", "staan"], 0: [" plat", "liggen"]}[int(t["benen"])]
	var waarop := " op " + een(t["voet"]) if t["voet"] != "" else ""
	var met := []
	if t["boven"] != "": met.append(een(t["boven"]) + " boven je hoofd")
	if t["hand"] != "": met.append(een(t["hand"]) + " in je hand")
	return "Het is verboden om%s%s te %s%s." % [hoe[0], waarop, hoe[1], " met " + rijtje(met) if not met.is_empty() else ""]

## Is dit precies dezelfde toestand? Een ding minder, en het is iets anders.
static func zelfde(a: Dictionary, b: Dictionary) -> bool: return int(a["benen"]) == int(b["benen"]) and PLEKKEN.all(func(p: String) -> bool: return str(a[p]) == str(b[p]))

static func _ook(s: Dictionary) -> String: return "op " + een(s["ding"]) if s.has("ding") else {1: "op een been", 0: "plat", 2: "op twee benen"}[int(s["benen"])]
static func hoofdletter(t: String) -> String: return t.left(1).to_upper() + t.substr(1)
static func tekst(id: String) -> String: return " ".join(stukjes(id).map(func(q: Array) -> String: return q[0])).replace("{", "").replace("}", "")
