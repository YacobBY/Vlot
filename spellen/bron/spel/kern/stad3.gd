# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stad3
extends RefCounted
## De stad in verhaal 3, Dit heb ik niet geschreven: hij is naar de krant gaan leven. Wat er staat gebeurt, soms omdat het er staat. Je mag knippen uit alles van eerder, dus een kop kan over van alles gaan:
## over de broers (dan rekent Stad2), over het beest (dan Stad.lees1, zoals in verhaal 1), of over de krant zelf, en dan is het hier.
##   u["verhaal"] = 3     u["toneel"] = "gracht:lezen", "kade:zee", "stadhuis:reiger", "brug:kk" ...      kern/ochtend3.gd zet het neer
const TONEEL := {
	11: {"dit heb ik niet geschreven": "gracht:lezen", "wie heeft dit geschreven?": "gracht:vragen", "dit is niet mijn krant": "gracht:vergelijken", "reiger haalde niemand uit gracht": "stadhuis:reiger", "burgemeester nat geworden?": "gracht:hoed", "pont vaart weer": "kade:pont", "weer blijft wisselvallig": "kade:regen",
		"\"uw beste krant\"": "gracht:lijst", "vandaag heb ik niets geschoten": "gracht:eenden", "vergadering niet op dinsdag": "stadhuis:rij", "ik was te laat": "gracht:lezen", "jij schrijft nooit zo vroeg": "gracht:vergelijken", "waar zijn mijn acht munten?": "gracht:munten", "joris leest nooit iets": "kade:pont"},
	12: {"de helft is waar": "gracht:vergelijken", "welke helft?": "gracht:vergelijken", "besloten dat er vergaderd is": "stadhuis:rij", "niemand kwam het halen": "kade:rij", "waarvoor stond zeehond klaar?": "kade:rij", "lintje voor reiger": "stadhuis:reiger", "hij was ook niet nat": "stadhuis:reiger", "wie spreekt de krant tegen?": "gracht:stil",
		"vier waar! vier geworden!": "gracht:vragen", "zie de krant": "gracht:lezen", "is dit gebeurd?": "gracht:vragen", "lantaarn op de kade gemaakt": "kade:ladder", "geen school!": "kade:pont", "had kunnen vragen welke nacht": "brug:kk", "iedereen krijgt korting": "kade:rij"},
	13: {"oude zin! nieuwe datum!": "gracht:vergelijken", "wie zag het? hoe laat?": "gracht:vragen", "waar stond hij?": "gracht:vragen", "drie streepjes van een poot": "gracht:eenden", "vijf uur! voor de deur!": "gracht:vragen", "daar ben ik voor": "gracht:lezen", "twee zonen en nul kruimels": "gracht:lezen", "tak met de meeste hoogachting": "gracht:lijst",
		"men heeft een boomstam gehad": "brug:dd", "is dit nieuws?": "gracht:vragen", "die is vroeg": "gracht:vergelijken", "dit is geen nieuws": "gracht:stil", "otter haalde reiger uit gracht": "kade:pont", "nieuwe naam voor monding": "stadhuis:rij"},
	14: {"papegaai heeft krant geschreven": "gracht:papegaai", "klinkt goed? is goed!": "gracht:lezen", "zelf nooit geweest": "gracht:vragen", "aanhaal is nooit buiten geweest": "gracht:papegaai", "dinsdag komt twee keer": "brug:kk", "water is donker": "kade:zee", "buiten is alles al gebeurd": "gracht:stil", "er is een burgemeester": "stadhuis:reiger",
		"\"dat is mayonaise\"": "kade:pont", "de laatste tram knipoogde": "brug:nacht", "er ligt iets of niets": "kade:pont", "wind west? het is oost": "kade:zee", "burgemeester is vandaag een tak": "stadhuis:reiger"},
	15: {"ik was erbij": "gracht:lezen", "het houdt niet op": "kade:zee", "fles van boven": "kade:hoi", "hoi": "kade:hoi", "geen naam! toch van vandaag!": "gracht:vergelijken", "ik zit erbij": "kade:zee", "reiger vaart niet! reiger vliegt!": "stadhuis:rij", "wind oost": "kade:zee", "dit heb ik wel geschreven": "gracht:lezen",
		"buiten is nog niet gebeurd": "kade:zee", "kom je? ik ben er": "kade:hoi", "iets van vandaag": "gracht:rustig"}}
const OVER := {
	"kade:ladder": ["gemaakt", "ladder", "lantaarn"], "gracht:papegaai": ["papegaai", "aanhaal"], "kade:hoi": ["hoi", "fles", "kom"], "kade:rij": ["brood", "zeehond", "korting", "klaar", "halen"], "stadhuis:reiger": ["reiger", "lintje", "burgemeester", "stadhuis", "woordvoerder"],
	"stadhuis:rij": ["vergadering", "vergaderd", "besloten", "raad", "naam"], "kade:pont": ["pont", "otter", "overkant", "school", "joris", "kinderen"], "kade:zee": ["wind", "nat", "water", "houdt", "buiten", "west", "oost", "erbij"],
	"gracht:vergelijken": ["krant", "helft", "zin", "zinnen", "datum", "vroeg", "gedrukt", "waar", "geworden", "nieuws"], "gracht:lezen": ["geschreven", "schrijft", "schreef", "ik", "jij", "beste", "goed"]}
const TEKST := {
	"kade:ladder": ["Het stond er, dus er gaat iemand heen. Met een ladder, een hamer en de krant. Tegen de avond is het zo.", "Er stond dat het gemaakt was. Nu is het gemaakt. De stad vindt dat een fijne volgorde."],
	"kade:ladder_op": ["Deze keer komt er niemand. De ladder staat er al, en de stad kijkt eerst even zelf."],
	"gracht:papegaai": ["De stad wil hem zien. Voor de redactie staat een rij met nootjes.", "Een papegaai! Iedereen zegt hem iets voor. Niemand vraagt wat hij er zelf van vindt."],
	"kade:hoi": ["De stad zegt hoi, de hele dag, en krijgt er schik in. Tegen de avond is het gewoon geworden, en dat is nog beter.", "Op de kade staan mensen naar de rivier te kijken, naar waar hij vandaan komt. Daar hadden ze nooit op gelet."],
	"kade:rij": ["Op de kade staat een rij. Vooraan staat Zeehond, klaar. Achteraan vraagt iemand waarvoor.", "Er is brood, want het stond in de krant. En nu er brood is, klopt de krant."],
	"stadhuis:reiger": ["Reiger leest de krant voor op de trap van het stadhuis. Dan zegt hij dat hij er niets aan toe te voegen heeft, en dat duurt een uur.", "Achter een pilaar steekt een hoed uit. Hij knikt op de goede plekken."],
	"stadhuis:rij": ["Voor het stadhuis staat een rij. Er wordt iets besloten, want dat staat er.", "De raad neemt een besluit over de kop. Daarna neemt hij een besluit over het besluit."],
	"kade:pont": ["De pont vaart. Otter staat erop, en zegt niets over de krant. Hij leest hem niet.", "Aan de overkant lezen ze de krant een pont later. Daar is alles dus net iets later gebeurd."],
	"kade:zee": ["De stad loopt naar het water om te kijken of het klopt. Het is een eind lopen, en de meesten blijven even zitten.", "Iemand steekt een natte vinger op. Dan doet iedereen het. Het ziet er raar uit, en het werkt."],
	"gracht:vergelijken": ["In elk huis liggen er nu twee kranten naast elkaar. De stad kijkt van de een naar de ander, zoals bij een zoekplaatje.", "Op de markt houdt iemand de krant tegen het licht. Je kunt er een andere krant doorheen zien. Dat was de bakker niet eerder opgevallen."],
	"gracht:lezen": ["De stad leest {kop}, en lacht op de goede plekken. Ze weten alleen niet zeker of het de goede plekken zijn.", "{kop}. Iemand hangt hem boven zijn bed. Zijn buurman hangt hem boven de deur, want zo staat het ook ergens.", "Iedereen heeft hem gelezen. Twee mensen hebben hem ook nagekeken. Dat is nieuw."],
	"gracht:vragen": ["De stad vraagt het door. Aan de bakker, aan de lantaarn, aan een eend. De eend weet het, en zegt het niet.", "Er komen {n} antwoorden binnen. In drie daarvan staat ook wie het zag.", "Het is een vraag, dus vandaag is niemand zeker. Het is rustiger op straat dan anders."],
	"gracht:stil": ["Het is stil in Monding. Iedereen wacht tot er weer iets in de krant staat.", "Er gebeurt niets, want er stond niets dat kon gebeuren."],
	"gracht:rustig": ["Een gewone krant, vindt de stad. Ze lezen hem helemaal uit.", "Het is een gewone dag. Op elke tafel ligt een krant, en op elke krant staat een kringetje van de thee.", "De stad leest de krant, vouwt hem op, en gaat iets doen. Zo hoort het ongeveer."]}
const RUIM := ["gracht:vergelijken", "gracht:lezen"]      ## hierover kan bijna elke kop gaan: dus pas als er niets anders in staat
const LADDER := 3                        ## zo vaak gaat er iemand heen omdat het er staat; daarna kijkt de stad eerst zelf

static func lees(kop: Array, rest := {}) -> Dictionary:
	var u := Stad.lees1(kop, rest)
	var k := Stad.sleutel(str(u["kop"]))
	var t := ""
	for h: int in TONEEL: if t == "":
		var z := Stad2.zelfde(k, TONEEL[h])
		if z != "": t = TONEEL[h][z]
	var w := Stad2._kaal(kop)
	if t == "":
		if w.is_empty() or u["soort"] in ["wezen", "hout"]: return u      # over het beest: dan doet de stad wat ze toen deed
		var broers: bool = w.any(func(q: String) -> bool: return q in ["huib", "siem", "broers", "broer"]) or Stad2.gaat_erover(kop) and Stad2._onderwerp(w) in ["boot", "jas", "tram", "briefje", "sterren", "ruzie"]
		if not broers: for o: String in OVER: if t == "" and not o in RUIM and w.any(func(q: String) -> bool: return q in OVER[o]): t = o
		if t == "" and Stad2.gaat_erover(kop): return Stad2.lees(kop, rest)
		if t == "": for o: String in RUIM: if t == "" and w.any(func(q: String) -> bool: return q in OVER[o]): t = o
		if str(u["kop"]).ends_with("?") and not t.begins_with("stadhuis"): t = "gracht:vragen"
		if t == "": return u
	var vraag := str(u["kop"]).contains("?")
	u.merge({"verhaal": 3, "toneel": t, "bang": 0.0, "boos": 0.0, "wie_boos": "", "grap": "", "dicht": [], "op": [], "kade": "", "nieuws": 1.9 if vraag else 1.1, "tafereel": "kijken" if vraag else "rustig", "eerlijk": true}, true)
	u["verkocht"] = int(round(60.0 + 90.0 * u["nieuws"] + (150.0 if u["roep"] == 3 else 50.0 if u["roep"] == 2 else 0.0)))
	return u

static func gevolg(u: Dictionary, hoofdstuk := 0, eerder: Array = []) -> String:
	var k := Stad.sleutel(str(u["kop"]))
	var G := Stad.gevolgen()
	if k != "": for h: String in [str(hoofdstuk), "11", "12", "13", "14", "15"]:
		var z := Stad2.zelfde(k, G.get(h, {}))
		if z != "": return G[h][z]
	var rij: Array = TEKST.get(u["toneel"], TEKST["gracht:lezen"])
	var nieuw := rij.filter(func(t: String) -> bool: return not t in eerder)
	if nieuw.is_empty(): nieuw = rij.filter(func(t: String) -> bool: return rij.size() == 1 or eerder.is_empty() or t != eerder[-1])
	Stad.sjabloon = nieuw[absi(hash(k)) % nieuw.size()]
	return Stad._vul(Stad.sjabloon, u)
