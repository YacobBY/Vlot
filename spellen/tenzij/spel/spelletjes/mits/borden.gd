# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twee helften van de regels, en de acht borden. Elke eerste helft past bij elke tweede: zo kun je er zelf 512 maken.

## ja / nee: wat iemand zegt als de regel geldt, en als hij niet geldt
const HOOFD := {
	"binnen": {"t": "Iedereen mag naar binnen", "ja": "Dus mogen we naar binnen.", "nee": "Dus wachten wij buiten.", "begin": "Wij gaan vast naar binnen"},
	"dans": {"t": "Iedereen danst", "ja": "Dus dansen wij.", "nee": "Dus staan wij stokstijf.", "begin": "Wij dansen"},
	"lach": {"t": "Niemand mag lachen", "ja": "Dus niet lachen. Pff... hmpf...", "nee": "Dus nu mag het. Haha!", "begin": "Wij lachen niet"},
	"hoed": {"t": "Iedereen houdt zijn hoed vast", "ja": "Dus hoed vast!", "nee": "Dus handen los.", "begin": "Wij houden onze hoed vast"},
	"slaap": {"t": "Iedereen slaapt", "ja": "Dus slapen wij. Welterusten.", "nee": "Dus zijn wij klaarwakker.", "begin": "Wij slapen"},
	"kop": {"t": "Iedereen staat op zijn kop", "ja": "Dus op je kop!", "nee": "Dus weer gewoon op je poten.", "begin": "Wij staan op onze kop"},
	"ijs": {"t": "Iedereen krijgt een ijsje", "ja": "Dus ijs voor iedereen!", "nee": "Dus geen ijs.", "begin": "Wij krijgen een ijsje"},
	"achteruit": {"t": "Iedereen loopt achteruit", "ja": "Dus achteruit!", "nee": "Dus gewoon vooruit.", "begin": "Wij lopen achteruit"},
}
## ja / nee: wat er te zien is; moet: "eerst moet ..."; straks en gaat: voor voordat en zodat; zet: wat er op de knop staat om het aan en uit te zetten
const BIJZIN := {
	"regen": {"t": "het regent", "ja": "Het regent.", "nee": "Het is droog.", "moet": "het regenen", "straks": "Straks regent het", "gaat": "gaat het regenen", "zet": ["regen aan", "regen uit"]},
	"muziek": {"t": "de muziek speelt", "ja": "De muziek speelt.", "nee": "Het is stil.", "moet": "de muziek spelen", "straks": "Straks speelt de muziek", "gaat": "gaat de muziek spelen", "zet": ["muziek aan", "muziek uit"]},
	"reiger": {"t": "Reiger kijkt", "ja": "Reiger kijkt.", "nee": "Reiger kijkt niet.", "moet": "Reiger kijken", "straks": "Straks kijkt Reiger", "gaat": "gaat Reiger kijken", "zet": ["roep Reiger", "Reiger weg"]},
	"geit": {"t": "Geit langskomt", "ja": "Daar is Geit.", "nee": "Geit is er niet.", "moet": "Geit langskomen", "straks": "Straks komt Geit langs", "gaat": "komt Geit langs", "zet": ["roep Geit", "Geit weg"]},
	"sneeuw": {"t": "het sneeuwt", "ja": "Het sneeuwt.", "nee": "Het sneeuwt niet.", "moet": "het sneeuwen", "straks": "Straks sneeuwt het", "gaat": "gaat het sneeuwen", "zet": ["sneeuw aan", "sneeuw uit"]},
	"donker": {"t": "het donker is", "ja": "Het is donker.", "nee": "Het is licht.", "moet": "het donker zijn", "straks": "Straks is het donker", "gaat": "wordt het donker", "zet": ["maak nacht", "maak dag"]},
	"wind": {"t": "het waait", "ja": "Het waait.", "nee": "Het waait niet.", "moet": "het waaien", "straks": "Straks waait het", "gaat": "gaat het waaien", "zet": ["wind aan", "wind uit"]},
	"bel": {"t": "de bel luidt", "ja": "De bel luidt.", "nee": "De bel hangt stil.", "moet": "de bel luiden", "straks": "Straks luidt de bel", "gaat": "gaat de bel luiden", "zet": ["luid de bel", "stop de bel"]},
}

## Een bord: de twee helften, en wat Puntkomma wil zien. Een wens is [tekst, doet, q, mopper] of een eigen woord ("droog", "nat", "half", "redden", "op"); null = maakt niet uit.
const BORDEN := [
	{"hoofd": "binnen", "bij": "regen", "wens": [["Kunt u zorgen dat iedereen droog binnenkomt?", "droog"], ["Keurig. En nu graag allemaal kletsnat naar binnen.", "nat"], ["En nu een paar wel, en een paar niet?", "half"]]},
	{"hoofd": "dans", "bij": "muziek", "wens": [["Ik zie ze zo graag dansen op de muziek.", true, true, false], ["En nu dansen zonder muziek. Kan dat?", true, false, null], ["En nu dansen met een chagrijnig gezicht?", true, true, true]]},
	{"hoofd": "lach", "bij": "reiger", "wens": [["Ze lachen om Reiger. Zorg dat hij er niets van merkt.", "stiekem"], ["En nu lachen waar hij bij is. Durft u?", false, true, null]]},
	{"hoofd": "hoed", "bij": "geit", "wens": [["Geit eet hoeden. Kunt u de hoeden redden?", "redden"], ["Nu heeft Geit honger. Geef haar eens een feestmaal.", "op"]]},
	{"hoofd": "ijs", "bij": "sneeuw", "wens": [["IJs eten in de sneeuw. Dat wil ik weleens zien.", true, true, null], ["En nu ijs zonder sneeuw, graag.", true, false, null]]},
	{"hoofd": "slaap", "bij": "donker", "wens": [["Maakt u er eens een gewone nacht van.", true, true, false], ["En nu een nacht waarin iedereen wakker is.", false, true, null], ["Kan iedereen ook slapen op klaarlichte dag?", true, false, null]]},
	{"hoofd": "kop", "bij": "wind", "wens": [["Op hun kop in de wind. Zou dat goed gaan?", true, true, null], ["En nu op hun kop, maar liever zonder wind.", true, false, null]]},
	{"hoofd": "achteruit", "bij": "bel", "wens": [["Kan iedereen achteruit lopen zolang de bel luidt?", true, true, false], ["En nu achteruit, maar dan met tegenzin.", true, true, true]]},
]

## Met welk woordje elke wens uitkomt: voor de hint van Puntkomma, en voor de proef.
const HULP := [["tenzij", "hoewel", "totdat"], ["als", "tenzij", "hoewel"], ["mits", "tenzij"], ["als", "tenzij"], ["omdat", "tenzij"], ["als", "tenzij", "totdat"], ["als", "tenzij"], ["als", "hoewel"]]

static func zin(hoofd: String, woord: String, bij: String) -> String: return "%s, %s %s." % [HOOFD[hoofd]["t"], woord if woord != "" else "...", BIJZIN[bij]["t"]]

## Wat iemand uit de rij zegt als er iets verandert: dat leg je uit met precies de woorden van het bord.
static func zeg(hoofd: String, woord: String, bij: String, q: bool, begin: bool) -> String:
	var h: Dictionary = HOOFD[hoofd]
	var b: Dictionary = BIJZIN[bij]
	match woord:
		"als": return "%s %s" % [b["ja"], h["ja"]] if q else "%s %s" % [b["nee"], h["nee"]]
		"mits": return "Mits %s. En kijk: %s %s" % [b["t"], klein(b["ja"]), h["ja"]] if q else "Er staat mits. Dus eerst moet %s." % b["moet"]
		"tenzij": return "%s Stop! %s" % [b["ja"], h["nee"]] if q else "%s %s" % [b["nee"], h["ja"]]
		"omdat": return "Waarom? Omdat %s. Dat staat er toch?" % b["t"]
		"hoewel": return "%s En toch moeten we. Pff." % b["ja"]
		"totdat": return "%s, totdat %s." % [h["begin"], b["t"]] if not q else "%s Tot hier dus. Ophouden!" % b["ja"]
		"voordat": return "Vlug, vlug! %s." % b["straks"] if not q else "%s Nog net op tijd." % b["ja"]
		"zodat": return "Let op. Als wij beginnen, %s." % b["gaat"] if not q else "Zie je wel? Dat komt door ons."
	return "Er zit een gat in de regel. Wat moeten we nu?"

static func klein(s: String) -> String: return s if s.begins_with("Reiger") or s.contains(" Geit") and not s.begins_with("Daar") else s[0].to_lower() + s.substr(1)
