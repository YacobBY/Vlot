# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zinnen over hoe iemand eruitziet. De getuige zegt niet "ronde oren" maar waar ze op leken; het kind moet dus bedenken wat hij bedoelt.
##   var z := B.verklaring(keus, "geit@cafe")     {"open", "zinnen": [...], "waar": {"oren": 1, ...}, "slot"}      waar: over welk ding de hoeveelste zin gaat
##   B.nog_eens("oren", keus)                     hetzelfde, in andere woorden
##   B.groet("meeuw", keus)                       wat die bewoner tegen hem zegt als hij langsloopt
const Z := {
	"lijf": {"bol": ["zo rond als een pompoen", "een bal op pootjes", "rond, alsof hij een kussen had ingeslikt"], "lang": ["zo lang en dun als een lantaarnpaal", "lang en recht, als een bezem", "een soort paal op pootjes"],
		"blok": ["vierkant, als een koffer", "een broodtrommel op pootjes", "een kastje met vier hoeken"], "peer": ["van onderen breed en van boven smal, als een peer", "een druppel op pootjes", "boven smal en onder breed, net een klok"]},
	"kleur": {"grijs": ["zo grijs als een regendag", "grijs als een stoeptegel"], "groen": ["groen als een kikker", "zo groen als mos"], "oranje": ["oranje als een wortel", "zo oranje als een pompoen"], "blauw": ["blauw als inkt", "zo blauw als de zee in een prentenboek"],
		"geel": ["geel als een plak kaas", "zo geel als een boterbloem"], "bruin": ["bruin als pindakaas", "zo bruin als een oude schoen"], "wit": ["wit als een laken", "zo wit als een leeg blaadje"], "zwart": ["zwart als drop", "zo zwart als de nacht"]},
	"oren": {"lepel": ["Zijn oren stonden recht omhoog, als twee lepels.", "Hij had lange oren. Ze wezen naar de maan."], "knoop": ["Zijn oren waren klein en rond, als de knopen van een jas.", "Hij had twee ronde oortjes. Je kon ze bijna dichtknopen."],
		"punt": ["Zijn oren waren spits, als twee tentjes.", "Boven op zijn hoofd stonden twee puntige dakjes. Dat waren zijn oren."], "hang": ["Zijn oren hingen naar beneden, als natte sokken aan de lijn.", "Zijn oren hadden geen zin om te staan. Ze hingen."],
		"schotel": ["Zijn oren waren zo groot als ontbijtborden.", "Met die oren kon hij vast vliegen, zo groot waren ze."], "geen": ["Oren? Die heb ik niet gezien.", "Hij had geen oren. Ik heb hem dus maar niet geroepen."]},
	"neus": {"slang": ["Zijn neus hing naar beneden, als een tuinslang.", "Zijn neus was lang, slap en groen."], "potlood": ["Zijn neus was zo spits als een geslepen potlood.", "Met die scherpe neus kon hij zo een brief schrijven."],
		"kers": ["Midden in zijn gezicht zat een neus als een kers.", "Zijn neus was rood en rond. Ik dacht eerst aan een tomaatje."], "schep": ["Hij had geen neus maar een snavel, zo breed als een schep.", "Waar bij jou een neus zit, zat bij hem een snavel."],
		"rozijn": ["Zijn neus was niet groter dan een rozijn.", "Hij had wel een neus, maar je moest goed zoeken."]},
	"hoed": {"hoog": ["Hij droeg een hoed, zo hoog als een schoorsteen.", "Zijn zwarte hoed kwam bijna tegen de lantaarn."], "pet": ["Hij had een pet op, zo blauw als de lucht.", "Zijn pet was blauw, met een geel knoopje bovenop."],
		"muts": ["Zijn muts had een bol bovenop, zo wit als een sneeuwbal.", "Hij droeg een muts, terwijl het niet eens koud was."], "pan": ["Een hoed had hij niet. Er stond een steelpan op zijn hoofd.", "Op zijn hoofd droeg hij iets waar je soep in kookt."],
		"veer": ["Uit zijn hoed stak een roze veer.", "Hij droeg een platte hoed, en daar wapperde iets roze op."], "geen": ["Zijn hoofd was bloot. Zelfs geen petje.", "Hij was zijn hoed vergeten, want hij had niets op."]},
	"staart": {"pluim": ["Zijn staart was dik en zacht, als een wolk.", "Met zijn staart kon je stof afnemen, zo pluizig was die."], "veter": ["Zijn staart was zo dun als een veter.", "Zijn staart leek een touwtje met een knoop erin."],
		"pan": ["Zijn staart was zo plat als een koekenpan.", "Met die platte staart kon hij een ei bakken."], "kurk": ["Zijn staart was een stompje, als de kurk van een fles.", "Hij had wel een staart, maar die was op voor hij begon."],
		"streep": ["Zijn staart had strepen, net een zebrapad.", "Zijn staart was gestreept en stond omhoog."], "geen": ["Een staart had hij niet.", "Ik keek hem na, en zag geen staart."]},
	"loop": {"sluip": ["Hij sloop, als een kat die iets van plan is.", "Hij liep op zijn tenen, laag bij de grond."], "stamp": ["Hij stampte alsof de straat van hem was.", "Bij elke stap rinkelden de kopjes in mijn kast."],
		"stuiter": ["Hij liep niet, hij stuiterde.", "Hij kwam voorbij als een bal op een trap."], "waggel": ["Hij waggelde, als een bootje op zee.", "Bij elke stap ging hij naar links, en dan weer naar rechts."],
		"glij": ["Hij gleed voorbij, alsof hij schaatsen aanhad.", "Zijn poten stonden stil, en toch ging hij vooruit."], "achteruit": ["Hij liep achteruit. Ik dacht dat hij kwam, maar hij ging.", "Hij liep met zijn rug vooruit. Daarom botste hij tegen de lantaarn."]}}
## Eerst dacht de getuige iets anders: dan moet je het tweede hebben.
const EERST := {"hoed": {"hoog": "Eerst dacht ik dat het een schoorsteen was.", "muts": "Eerst dacht ik dat het sneeuwde.", "pan": "Eerst dacht ik dat het een helm was."}, "oren": {"lepel": "Eerst dacht ik aan een konijn, maar dat was het niet.", "schotel": "Ik dacht eerst dat er iemand met twee borden liep."},
	"staart": {"streep": "Eerst dacht ik dat er een sjaal achter hem aan kwam.", "pan": "Ik dacht eerst dat hij de afwas meenam."}, "neus": {"schep": "Ik dacht eerst dat hij iets in zijn mond had."}}
const OPEN := {"geit@cafe": "Ik zag hem. Ik had net een servet in mijn mond.", "reiger@ketting": "Ik heb niemand gezien. En die ik niet zag, zag er zo uit.", "meeuw": "Ik zag hem! Ik! Niemand anders!", "ekster": "Je gelooft me toch niet.", "bever": ""}
const SLOT := {"geit@cafe": "Toen was het servet op.", "reiger@ketting": "Ik was het trouwens niet.", "meeuw": "Het was mijn dader!", "ekster": "Ik geloof mezelf ook niet.", "bever": ""}
const GETUIGEN: Array[String] = ["geit@cafe", "reiger@ketting", "meeuw", "ekster", "bever"]
## Wat er gebeurd is, en wat hij zegt als hij gevonden is.
const ZAAK := [["Iemand heeft vannacht alle deurmatten omgekeerd.", "Die ene kant was moe."], ["Iemand heeft de echo onder de brug uitgezet.", "Hij had altijd het laatste woord."], ["Iemand heeft de gaten uit de kaas gehaald. Alleen de gaten.", "Ik spaar ze."],
	["Iemand heeft de hele straat een stukje opgeschoven.", "Ik moest er even langs."], ["Iemand heeft alle duiven een andere naam gegeven.", "Ze luisterden toch al niet."], ["Iemand heeft de plas voor mijn deur meegenomen.", "Ik had hem daar zelf neergelegd."],
	["Iemand heeft op het bordje OPEN van de bakker NEPO gezet.", "Van binnen klopt het."], ["Iemand heeft de schaduw van de lantaarn opgevouwen.", "Het was avond. Hij was klaar."], ["Iemand heeft alle trappen omgedraaid. Nu gaan ze naar beneden.", "Omhoog was vol."]]

static func _pak(rij: Array) -> String: return rij[randi() % rij.size()]

static func verklaring(k: Dictionary, wie: String) -> Dictionary:
	var zinnen: Array = []
	var waar := {}
	zinnen.append("Hij was %s." % _pak(Z["lijf"][k["lijf"]]))                    # een zin per ding, in de volgorde van de tabjes: het kind ziet er steeds een
	zinnen.append("%s %s." % ["En hij was" if wie != "bever" else "Hij was", _pak(Z["kleur"][k["kleur"]])])
	waar["lijf"] = 0
	waar["kleur"] = 1
	var dacht := randi() % 2 == 0 and wie != "bever"
	for d: String in ["oren", "neus", "hoed", "staart", "loop"]:
		var z := _pak(Z[d][k[d]])
		if dacht and EERST.get(d, {}).has(k[d]) and not z.begins_with("Een hoed had"):
			z = EERST[d][k[d]] + " " + z
			dacht = false
		waar[d] = zinnen.size()
		zinnen.append(z)
	match wie:
		"bever": for i in zinnen.size(): zinnen[i] = "Stap %d: %s%s" % [i + 1, zinnen[i].left(1).to_lower(), zinnen[i].substr(1)]
		"ekster": for i in zinnen.size(): zinnen[i] = "(%s)" % zinnen[i]      # Haak zegt alles tussen haakjes
	return {"open": OPEN[wie], "zinnen": zinnen, "waar": waar, "slot": SLOT[wie]}

## Het spel schrijft op wie jij gemaakt hebt: zes zinnen, steeds dezelfde voor dezelfde keus.
static func schrijf(k: Dictionary) -> Dictionary:
	var zinnen: Array = ["Hij is %s, en %s." % [Z["lijf"][k["lijf"]][0], Z["kleur"][k["kleur"]][0]]]
	var waar := {"lijf": 0, "kleur": 0}
	for d: String in ["oren", "neus", "hoed", "staart", "loop"]:
		waar[d] = zinnen.size()
		zinnen.append(nu(Z[d][k[d]][0]))
	return {"open": "", "zinnen": zinnen, "waar": waar, "slot": ""}

const NU := {"stonden": "staan", "waren": "zijn", "was": "is", "hingen": "hangen", "hing": "hangt", "had": "heeft", "droeg": "draagt", "stond": "staat", "stak": "steekt", "zat": "zit", "sloop": "sluipt", "stampte": "stampt", "liep": "loopt", "stuiterde.": "stuitert.", "waggelde,": "waggelt,", "gleed": "glijdt", "aanhad.": "aanheeft."}
static func nu(z: String) -> String:
	z = {"Oren? Die heb ik niet gezien.": "Oren heeft hij niet.", "Hij liep achteruit. Ik dacht dat hij kwam, maar hij ging.": "Hij loopt achteruit. Als hij komt, lijkt het of hij gaat."}.get(z, z)
	return " ".join(Array(z.split(" ")).map(func(w: String) -> String: return NU.get(w, w)))

static func nog_eens(d: String, k: Dictionary) -> String:
	var z: Array = Z[d][k[d]]
	return "Hij was %s." % z[-1] if d in ["lijf", "kleur"] else str(z[-1])

const GROET := {
	"geit@cafe": ["hoed", {"hoog": "Goedemorgen, meneer de schoorsteen.", "pet": "Dag pet. Je rijdt achteruit.", "muts": "Dag muts!", "pan": "Goedemorgen. Zit er nog soep in?", "veer": "Goedemorgen. Mag ik een hapje van die veer?", "geen": "Goedemorgen. Je hoed is op, zie ik."}],
	"reiger@ketting": ["staart", {"pluim": "Goedemorgen. Uw wolk zit los.", "veter": "Goedemorgen. Uw veter zit los.", "pan": "Goedemorgen. Ik heb die staart nooit gezien.", "kurk": "Goedemorgen. Uw staart is nog niet af.", "streep": "Goedemorgen. Mag ik hier oversteken?", "geen": "Goedemorgen. Uw staart is weg. Dat was ik niet."}],
	"meeuw": ["neus", {"slang": "Hoi tuinslang! Van mij!", "potlood": "Hoi! Dat potlood is van mij!", "kers": "Een kers! Mag ik die?", "schep": "Mooie snavel! Net de mijne!", "rozijn": "Hoi! Er zit een rozijn op je gezicht!"}],
	"ekster": ["loop", {"sluip": "(Hij denkt dat ik hem niet zie.)", "stamp": "(Au. Dag.)", "stuiter": "(Dag. Dag. Dag. Dag.)", "waggel": "(Ik word er zeeziek van.)", "glij": "(En ik maar lopen.)", "achteruit": "(Dag. Of juist hallo.)"}],
	"bever": ["oren", {"lepel": "Stap 1: dag zeggen. Stap 2: soep zoeken bij die lepels.", "knoop": "Stap 1: dag zeggen. Stap 2: jas dicht.", "punt": "Stap 1: dag zeggen. Stap 2: kamperen.", "hang": "Stap 1: dag zeggen. Stap 2: oren drogen.", "schotel": "Stap 1: dag zeggen. Stap 2: ontbijten.", "geen": "Stap 1: dag zeggen. Stap 2: harder dag zeggen."}]}
static func groet(wie: String, k: Dictionary) -> String: return GROET[wie][1][k[GROET[wie][0]]]
const BIJNAAM := {"lepel": "Lepeloor", "knoop": "Knoopoor", "punt": "Puntoor", "hang": "Hangoor", "schotel": "Bordoor", "geen": "Oorloos"}
const VOORNAAM := {"sluip": "Stille", "stamp": "Dikke", "stuiter": "Springende", "waggel": "Schommelende", "glij": "Gladde", "achteruit": "Omgekeerde"}
static func naam(k: Dictionary) -> String: return "de %s %s" % [VOORNAAM[k["loop"]] if k["loop"] != "stamp" else "Stampende", BIJNAAM[k["oren"]]]
