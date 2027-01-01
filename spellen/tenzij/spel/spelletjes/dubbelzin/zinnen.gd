# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zinnen die twee dingen kunnen betekenen, allebei waar: bij wie hoort het laatste stukje? Elke zin is [wie, doet, wie, staart]; wat hij betekent wordt daaruit gemaakt, of staat er grappiger bij in `uit`.
##   Zinnen.zin(z) -> "De otter zag de reiger met de verrekijker."      Zinnen.uitleg(z, 0) -> wat hij betekent als het ding bij de eerste hoort
const WIE := {"otter": "otter", "reiger": "reiger@sok", "eend": "eend", "geit": "geit", "bever": "bever@sluis", "raaf": "raaf", "haas": "haas"}
const DOET := ["zag", "tekende", "volgde", "riep", "kietelde", "vergat", "redde"]
## waar: hand, kop, bek (voor zijn ogen), boven, op (hij staat erop) of in (hij zit erin); anders: hoe je het aan de ander geeft
const STAART := {
	"verrekijker": {"t": "met de verrekijker", "had": "had de verrekijker", "waar": "bek", "ding": "verrekijker", "anders": "Geef hem eens aan de %s."},
	"veer": {"t": "met de veer", "had": "had de veer", "waar": "hand", "ding": "veer", "anders": "Geef hem eens aan de %s."},
	"ladder": {"t": "op de ladder", "had": "stond op de ladder", "waar": "op", "ding": "laddertje", "anders": "Zet de %s er eens op."},
	"bad": {"t": "in bad", "had": "zat in bad", "waar": "in", "ding": "badkuip", "anders": "Zet de %s er eens in."},
	"muts": {"t": "met zijn slaapmuts op", "had": "had een slaapmuts op", "waar": "kop", "ding": "op_slaapmuts", "anders": "Zet hem eens op bij de %s."},
	"fluit": {"t": "met de fluit", "had": "had de fluit", "waar": "hand", "ding": "fluit", "anders": "Geef hem eens aan de %s."},
	"ballon": {"t": "met de ballon", "had": "had de ballon", "waar": "boven", "ding": "ballon", "anders": "Geef hem eens aan de %s."},
	"paraplu": {"t": "onder de paraplu", "had": "stond onder de paraplu", "waar": "boven", "ding": "paraplu", "anders": "Geef hem eens aan de %s."},
	"bril": {"t": "met een bril op", "had": "had een bril op", "waar": "bek", "ding": "bril", "anders": "Zet hem eens op bij de %s."},
	"taart": {"t": "met de taart", "had": "had de taart", "waar": "hand", "ding": "taart", "anders": "Geef hem eens aan de %s."},
	"emmer": {"t": "met de emmer op zijn hoofd", "had": "had de emmer op zijn hoofd", "waar": "kop", "ding": "emmer_om", "anders": "Zet hem eens op bij de %s."},
}
## vraag: wat Puntkomma wil weten; uit: wat hij zegt bij de eerste en bij de tweede
const LIJST := [
	{"z": ["otter", "zag", "reiger", "verrekijker"], "vraag": "Wie heeft de verrekijker? Tik op de otter of op de reiger.", "uit": ["De otter keek door de verrekijker. Zo zag hij de reiger van heel dichtbij.", "De reiger had de verrekijker. De otter zag hem ermee staan."]},
	{"z": ["eend", "kietelde", "geit", "veer"], "vraag": "En bij wie hoort de veer?", "uit": ["De eend had een veer, en daarmee kietelde hij de geit.", "De geit had de veer. De eend kietelde gewoon met zijn vleugels."]},
	{"z": ["haas", "tekende", "bever", "bad"], "vraag": "Wie zat er in bad?", "uit": ["De haas zat in bad te tekenen. Zijn papier werd erg nat.", "De bever zat in bad, en hield netjes stil voor de tekening."]},
	{"z": ["raaf", "riep", "otter", "fluit"], "vraag": "Wie heeft de fluit?", "uit": ["De raaf blies op de fluit. Zo riep hij de otter.", "Hij riep niet zomaar een otter. Hij riep die met de fluit."]},
	{"z": ["bever", "volgde", "eend", "ballon"], "vraag": "Van wie is de ballon?", "uit": ["De bever liep achter de eend aan, met een ballon.", "De eend had een ballon. Dan ben je makkelijk te volgen."]},
	{"z": ["otter", "zag", "raaf", "muts"], "vraag": "Van wie is de slaapmuts?", "uit": ["De otter had zijn slaapmuts nog op toen hij de raaf zag. Hij was net wakker.", "De raaf liep buiten met zijn slaapmuts op. En de otter zag het."]},
	{"z": ["haas", "redde", "eend", "ladder"], "vraag": "Wie stond er op de ladder?", "uit": ["De haas klom op de ladder om de eend te redden.", "De eend durfde niet meer van de ladder af. Gelukkig kwam de haas."]},
	{"z": ["otter", "volgde", "geit", "taart"], "vraag": "Wie heeft de taart?", "uit": ["De otter liep met de taart achter de geit aan. Zij heeft nooit honger, zei ze.", "De geit had de taart. Dan zou ik haar ook volgen."]},
	{"z": ["reiger", "riep", "haas", "paraplu"], "vraag": "Wie staat er onder de paraplu?", "uit": ["De reiger bleef droog, en riep vanonder zijn paraplu.", "De haas stond droog onder de paraplu. De reiger riep: en ik dan?"]},
	{"z": ["raaf", "tekende", "bever", "bril"], "vraag": "Wie krijgt deze bril?", "uit": ["De raaf zette nog een bril op. Zo tekende hij de bever extra scherp.", "De bever had een bril op. Op de tekening dus ook."]},
	{"z": ["eend", "vergat", "otter", "emmer"], "vraag": "Op wiens hoofd staat de emmer?", "uit": ["De eend had een emmer op zijn hoofd. Dan vergeet je weleens iemand.", "De eend vergat de otter. Die stond daar nog, met een emmer op zijn hoofd."]},
	{"z": ["geit", "redde", "reiger", "ballon"], "vraag": "Wie heeft hier de ballon?", "uit": ["De geit had een ballon, en redde daarmee de reiger. Vraag mij niet hoe.", "De reiger zweefde bijna weg aan de ballon. De geit hield hem vast."]},
]

static func zin(z: Array) -> String: return "De %s %s de %s %s." % [z[0], z[1], z[2], STAART[z[3]]["t"]]

## Wat er onder een foto staat: wie het ding had.
static func onder(z: Array, kant: int) -> String: return "De %s %s." % [z[kant * 2], STAART[z[3]]["had"]]

static func uitleg(z: Array, kant: int, uit: Array = []) -> String:
	if uit.size() > kant: return uit[kant]
	var had: String = STAART[z[3]]["had"]
	if kant == 0: return "De %s %s. En zo %s hij de %s." % [z[0], had, z[1], z[2]]
	return "De %s %s. En de %s %s hem zo." % [z[2], had, z[0], z[1]]
