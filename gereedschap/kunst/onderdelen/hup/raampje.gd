# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het ronde raampje in het huisje van Krul, als hij een bus is (17 x 17). kern/dieren/krul@bus.gd tekent het met Mier erin; de rest zijn losse platen in beeld/hup_spul2 (raam_<wie>).
## f = de rand, L = licht, g en G = het gordijntje, s = spriet, X = oog, w = glans, p = blos, l = mond
const KL := {
	"f": Color("#8A5A44"), "L": Color("#FFEBAA"), "g": Color("#F6EFE2"), "G": Color("#E58C83"), "X": Color("#3A2420"), "w": Color("#FFFFFF"), "s": Color("#6B3023"), "p": Color("#F2A08E"), "l": Color("#8E3526"),
	"h": Color("#3F9A8C"), "b": Color("#F6DE95"), "m": Color("#C8553D"),
	"k": Color("#D2AE86"), "P": Color("#F3BBB0"), "n": Color("#D98E9F"), "t": Color("#6DB39C"),
	"z": Color("#AEB5CE"), "Z": Color("#8E95B4"), "q": Color("#F0DFCB"), "S": Color("#6B5A66"),
	"r": Color("#BDD957"), "R": Color("#8BBE4D"), "y": Color("#E98844"),
	"d": Color("#3B3A63"), "D": Color("#2B2B50"), "v": Color("#6F6B93"), "V": Color("#8C6C86"),
}
const KADER_BOVEN := [".....fffffff.....", "...ffLLLLLLLff..."]
const KADER_ONDER := ["...ffLLLLLLLff...", ".....fffffff....."]
const WIE := {
	"mier": ["..fLLsLLLLLsLLf..", ".fggLLsLLLsLLGGf.", ".fgggLhhhhhLGGGf.", "fgggLhhhhhhhLGGGf", "fggLhbbbbbbbhLGGf", "fgLhhhhhhhhhhhLGf", "fgLLmmmmmmmmmLLGf", "fLLmmXXmmmXXmmLLf", "fLLmmXwmmmXwmmLLf", "fLLmmXXmmmXXmmLLf", ".fLLpmmmlmmmpLLf.", ".fLLLmmlllmmLLLf.", "..fLLLmmmmmLLLf.."],
	"mier_knipper": ["..fLLsLLLLLsLLf..", ".fggLLsLLLsLLGGf.", ".fgggLhhhhhLGGGf.", "fgggLhhhhhhhLGGGf", "fggLhbbbbbbbhLGGf", "fgLhhhhhhhhhhhLGf", "fgLLmmmmmmmmmLLGf", "fLLmmmmmmmmmmmLLf", "fLLmXmXmmmXmXmLLf", "fLLmmXmmmmmXmmLLf", ".fLLpmmmlmmmpLLf.", ".fLLLmmlllmmLLLf.", "..fLLLmmmmmLLLf.."],
	"muis": ["..fLLLLLLLLLLLf..", ".fgkkkLLLLLkkkGf.", ".fkPPPkLLLkPPPkf.", "fgkPPPkkkkkPPPkGf", "fgkPPkkkkkkkPPkGf", "fgLkkkkkkkkkkkLGf", "fgLkkkkkkkkkkkLGf", "fLLkkXXkkkXXkkLLf", "fLLkkXwkkkXwkkLLf", "fLLkpXXkkkXXpkLLf", ".fLLkkknnnkkkLLf.", ".fLLLkkknkkkLLLf.", "..fLLLtttttLLLf.."],
	"pissebed": ["..fLSLLLLLLLSLf..", ".fggLSLLLLLSLGGf.", ".fggggSzzzSGGGGf.", "fggggzzzzzzzGGGGf", "fgggzzzzzzzzzGGGf", "fgLzzZzzZzzZzzLGf", "fgLqqqqqqqqqqqLGf", "fLLqqXXqqqXXqqLLf", "fLLqqXwqqqXwqqLLf", "fLLqpXXqqqXXpqLLf", ".fLLqqqlqlqqqLLf.", ".fLLLqqqlqqqLLLf.", "..fLLLqqqqqLLLf.."],
	"rups": ["..fLLyLLLLLyLLf..", ".fggLSLLLLLSLGGf.", ".fgggrrrrrrrGGGf.", "fgggrrrrrrrrrGGGf", "fggrrrrrrrrrrrGGf", "fgLrrrrrrrrrrrLGf", "fgLrrRRrrrRRrrLGf", "fLLrrXXrrrXXrrLLf", "fLLrrXwrrrXwrrLLf", "fLLrpXXrrrXXprLLf", ".fLLrrrlllrrrLLf.", ".fLLLrrrrrrrLLLf.", "..fLLLRRRRRLLLf.."],
	"dicht": ["..fgGgGgGgGgGgf..", ".fgGGgGGgGGgGGgf.", ".fgGGgGGgGGgGGgf.", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", "fGgGGgGGgGGgGGgGf", ".fgGGgGGgGGgGGgf.", ".fgGGgGGgGGgGGgf.", "..fGGgGGgGGgGGf.."],
	"vol": ["..fLLhhhLLkkLLf..", ".fgLhhhhhLkPkLGf.", ".fgLhbbbhkkkPkGf.", "fgLmmmmmkkkkkkLGf", "fgLmXmXmkXkkXkLGf", "fLLmXmXmkXkkXkLLf", "fLLLmlmrrrknkLLLf", "fzzzzLrrrrrkLLLLf", "fzzzzzrXrXrLzzzLf", "fqXqXqrXrXrzzzzzf", ".fqqlqrrlrrqXqXf.", ".fLqqLLrrrLqqlqf.", "..fLLLRRRRLLqqf.."],
	"slaap": ["..fddddddddddVf..", ".fvdddhhhdddddVf.", ".fvddhhhhhdkkdVf.", "fvdddhbbbhdkPkdVf", "fvddmmmmmkkkkPkVf", "fvddXmXmkkkkkkdVf", "fvdddmmkkXkXkkdVf", "fvddrrrrkkkkkddVf", "fddrrrrrrzzzzdddf", "fddXrXrrzzzzzzddf", ".fdrrrrrqXqXqddf.", ".fddRRRRqqqqdddf.", "..fddddddddddf..."],
	"donker": ["..fvdddddddddVf..", ".fvvdddddddddVVf.", ".fvvdddddddddVVf.", "fvvdddddddddddVVf", "fvvdddDDDdddddVVf", "fvdddDDDDDdDddVVf", "fvddDDDDDDDDDddVf", "fdddDDDDDDDDDDddf", "fddDDDDDDDDDDDddf", "fddDDDDDDDDDDDDdf", ".fdDDDDDDDDDDDdf.", ".fddDDDDDDDDDddf.", "..fdddDDDDDdddf.."],
}

static func rijen(wie: String) -> Array:
	var r: Array = KADER_BOVEN + (WIE[wie] as Array) + KADER_ONDER
	if wie in ["slaap", "donker"]: return r.map(func(s: String) -> String: return s.replace("L", "d"))
	if wie == "dicht": return r.map(func(s: String) -> String: return s.replace("LLLLLLL", "GGgGGgG"))
	return r
