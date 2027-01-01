# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grote foto's van De uitsnede, en wat de krant ervan maakt. Een regel hoort bij een verhaal: `met` zit in het kader, `zonder` juist niet. De regel waar het meeste van klopt wint.
## Past er geen, dan kijkt het spel zelf: wie staan er, en hoe staan ze erbij (zelf()).
##   u = lees(foto, kader) -> {"kop", "tekst", "lezers": [[wie, gevoel, tekst], ...], "buiten": wat er net buiten beeld stond, of ""}

const NAAM := {"vos": "Vos", "das": "Das", "haan": "Haan", "zeehond": "Zeehond", "muis": "Muis", "wezel": "Wezel", "geit": "Geit", "haas": "Haas", "kip": "Kip", "ezel": "Ezel", "eend": "Eend", "reiger": "Reiger", "otter@pont": "Otter", "meeuw@foto": "Meeuw", "meeuw": "Meeuw",
	"bever": "Bever", "olifant": "De burgemeester", "poes": "Poes", "uil": "Uil", "beer": "Beer", "kangoeroe@bakker": "De bakker", "pinguin": "Pinguïn", "mier": "Mier", "schildpad": "Schildpad", "konijn": "Konijn", "hond@postbode": "De postbode", "leeuw": "Leeuw", "papegaai": "Papegaai", "raaf": "Raaf", "ekster": "Ekster", "gans": "Gans", "wasbeer": "Wasbeer", "krab": "Krab"}
const WAT := {"kast": "een kast", "uienplank": "een plank met uien", "krokodil": "een ventiel", "parasol": "een parasol", "strandbal": "een strandbal", "ladder": "een ladder", "roeiboot": "een boot", "verfpot": "een pot verf", "hamer": "een hamer", "finish": "een finish", "vlag_rood": "een vlag", "vlag_blauw": "een vlag", "vis": "een vis",
	"tuinbank": "een bankje", "band_trommel": "een trommel", "band_piano": "een piano", "taart": "een taart", "leeg_bord": "een bord", "staande_lamp": "een lamp", "schaduw": "een schaduw", "koffer_rood": "een koffer", "hengel": "een hengel", "touwtje": "een touwtje", "kussen": "een kussen", "fiets": "een fiets", "krat": "een krat", "ballon_rood": "een ballon", "net": "een vangnet", "bordje": "een bord"}

static func d(wie: String, h: String, x: float, y: float, k := 0, meer := {}) -> Dictionary: return {"id": wie.get_slice("@", 0), "dier": wie, "h": h, "x": x, "y": y, "k": k}.merged(meer, true)
static func s(wat: String, x: float, y: float, meer := {}) -> Dictionary: return {"id": wat, "ding": wat, "x": x, "y": y}.merged(meer, true)
static func r(met: Array, zonder: Array, kop: String, tekst: String, lezers: Array, buiten := "") -> Dictionary: return {"met": met, "zonder": zonder, "kop": kop, "tekst": tekst, "lezers": lezers, "buiten": buiten}

static func lijst() -> Array: return [kade(), gracht(), markt()]

# ------------------------------------------------------------------ foto 1: de kade

static func kade() -> Dictionary: return {"id": "kade", "naam": "Zaterdag op de kade", "plek": "op de kade", "decor": {"plaat": "breedkade"}, "begin": Rect2(192, 216, 132, 88),
	"delen": [
		s("kast", 256, 220, {"plat": true, "z": 230, "draai": 3.0}), {"id": "kastschaduw", "teken": _kastschaduw, "x": 256, "y": 262, "z": 180}, d("vos", "wuif", 232, 272, 0), d("das", "wuif", 286, 272, 3),
		d("haan", "sip", 72, 322, 0), s("uienplank", 122, 338),
		s("krokodil", 474, 236, {"diep": 3, "z": 190}), d("muis", "blij", 462, 322, 1), s("touwtje", 464, 262, {"teken": _touwtje, "z": 400, "van": Vector2(466, 300), "naar": Vector2(470, 226)}),
		d("zeehond", "lig", 338, 334, 0, {}), s("parasol", 384, 332, {"s": 1.25}), s("strandbal", 306, 346),
		s("ladder", 508, 352, {"s": 1.0}), d("wezel", "wuif", 511, 274, 0, {"plat": true, "z": 353}),
		d("geit", "kijk", 156, 246, 2), d("haas", "kijk", 176, 262, 2, {}), d("kip", "rust", 150, 280, 2), d("ezel", "kijk", 118, 292, 2),
		d("meeuw@foto", "foto", 416, 352, 3), d("eend", "blij", 252, 330, 0), d("reiger", "rust", 420, 288, 3),
		d("otter@pont", "wuif", 366, 168, 3, {"plat": true}),
	], "regels": [
		r(["vos", "das"], ["kast"], "Ruzie op de kade!", "Vos en Das schreeuwen elkaar recht in het gezicht.", [["kip", "schrik", "Ik wist het. Die twee, dat kon nooit goed gaan."], ["ezel", "sip", "En ze waren zulke goede vrienden. Zonde."], ["das", "boos", "Ik riep: til jij of til ik? Dat is geen ruzie, dat is een kast!"]], "een kast"),
		r(["vos", "das", "kast"], [], "Vrienden tillen samen kast", "Vos en Das hielpen elkaar. Op drie, riepen ze. Twee keer.", [["beer", "blij", "Mooi om te zien. Hebben ze volgende week ook tijd?"], ["geit", "neutraal", "Wat zit er in die kast? Is het te eten?"], ["vos", "blij", "Hij was leeg. Zeg het niet tegen Das."]]),
		r(["kast"], ["vos", "das"], "Kast zweeft boven kade", "Niemand houdt hem vast. Niemand weet hoe het kan.", [["uil", "schrik", "Ik heb mijn eigen kast meteen vastgebonden."], ["mier", "boos", "En wie ruimt dat straks weer op?"]], "twee dieren met heel moe armen"),
		r(["kast", "vos"], ["das"], "Vos gaat ervandoor met kast", "In zijn eentje. Met zijn mond open. Aan het werk of op de vlucht?", [["ekster", "blij", "Een hele kast. Daar kan ik nog wat van leren."], ["vos", "boos", "Ik was niet alleen! Das stond aan de andere kant!"]], "Das"),
		r(["kast", "das"], ["vos"], "Agent neemt kast mee naar bureau", "Waar de kast van verdacht wordt, is niet bekend.", [["haas", "schrik", "Ik heb ook een kast. Moet ik nu weg?"], ["das", "neutraal", "Ik hielp met verhuizen. Maar het stond wel stoer."]], "Vos"),
		r(["haan"], ["uienplank"], "Haan in tranen", "Wat is er toch met Haan? Hij wilde er niets over zeggen.", [["gans", "sip", "Arme jongen. Ik heb soep voor hem gemaakt."], ["beer", "sip", "Ik moest zelf ook huilen, en ik weet niet eens waarom."], ["haan", "boos", "Het waren uien! UIEN!"]], "een plank met uien"),
		r(["haan", "uienplank"], [], "Haan snijdt twaalf uien", "Hij huilde erbij, maar dat hoort zo.", [["geit", "blij", "Uiensoep! Hoe laat?"], ["uil", "neutraal", "Netjes gesneden. Verder geen nieuws."]]),
		r(["uienplank"], ["haan"], "Uien liggen alleen op plank", "Van wie ze zijn? Niemand huilt erom.", [["geit", "blij", "Van wie ze zijn? Van mij. Vanaf nu."]], "een haan met rode ogen"),
		r(["krokodil"], ["muis"], "Krokodil in de haven!", "Hij ligt heel stil. Dat doen ze altijd vlak voor ze iets doen.", [["eend", "schrik", "Ik zat daar nog in! In dat water!"], ["haas", "schrik", "Ik ben al in een andere stad."], ["muis", "blij", "Hij heet Kees. Je kunt hem opblazen."]], "een muis met een touwtje"),
		r(["krokodil", "muis"], [], "Muis laat krokodil uit", "Het is de grootste van de stad. Er zit een ventiel in.", [["poes", "neutraal", "Een krokodil aan een touwtje. Nou ja. Ieder zijn ding."], ["eend", "blij", "Ik mocht er even op zitten. Hij piept."]]),
		r(["muis", "touwtje"], ["krokodil"], "Muis houdt touwtje vast", "Wat zit er aan het andere eind? De krant zoekt het uit.", [["kip", "schrik", "Ik wil het niet weten. Of toch wel. Nee."]], "een krokodil"),
		r(["zeehond"], ["parasol"], "Zeehond ligt roerloos op de grond", "Zomaar, op zaterdag. De stad houdt haar adem in.", [["kip", "schrik", "Is het ernstig? Zeg dat het niet ernstig is!"], ["zeehond", "neutraal", "Ik lag te zonnen. Nu is mijn kamer vol bloemen. Prima, hoor."]], "een parasol"),
		r(["zeehond", "parasol"], [], "Zeehond neemt vrije dag", "Parasol mee, ogen dicht. Het hotel redt zich wel.", [["otter", "blij", "Verdiend. Hij werkt altijd zo hard."], ["ezel", "sip", "Ik stond voor een dichte deur. Met drie koffers."]]),
		r(["wezel"], ["ladder"], "Wezel kan vliegen", "Hij zwaaide zelfs even naar beneden.", [["meeuw", "boos", "Zonder vleugels? Dat is vals spelen."], ["uil", "schrik", "Dit verandert alles wat ik weet over wezels."], ["wezel", "schrik", "Ik stond op een ladder. Ik durf er niet meer af."]], "een ladder"),
		r(["wezel", "ladder"], [], "Wezel staat op hoge ladder", "Hij wilde weten hoe ver hij kon kijken. Tot aan de overkant.", [["bever", "neutraal", "Die ladder staat scheef. Dat zeg ik alleen maar."], ["mier", "boos", "Mag dat zomaar?"]]),
		r(["geit", "haas", "kip"], [], "Lange rij voor de snackbar", "Om drie uur stond hij tot aan het touw.", [["geit", "blij", "Ik stond vooraan. Ik sta altijd vooraan."], ["haas", "schrik", "Twee uur gewacht! Voor een klein zakje!"]]),
		r(["geit"], ["haas", "kip", "ezel"], "Snackbar heeft nog maar een klant", "Waar is iedereen gebleven? Is de friet niet lekker meer?", [["meeuw", "blij", "Dan blijft er dus meer over voor mij."], ["haas", "boos", "Een klant? Ik stond vlak achter haar!"]], "de rest van de rij"),
		r(["otter"], [], "Otter zwaait naar iemand", "Naar wie? Dat staat er niet op.", [["eend", "blij", "Naar mij! Hij zwaaide naar mij!"], ["reiger", "neutraal", "Ik neem aan dat het voor mij bedoeld was."]]),
		r(["meeuw"], [], "Fotograaf staat nu zelf op de foto", "Meeuw had het te laat door. Zoals altijd.", [["meeuw", "boos", "Wie heeft deze dan gemaakt? WIE?"]]),
	]}

## De schaduw van de kast, midden tussen hun voeten: daaraan zie je dat hij in de lucht hangt.
static func _kastschaduw(t: Control, _q: Dictionary) -> void:
	for i in range(-9, 10):
		var w := roundf(36.0 * sqrt(1.0 - i * i / 100.0))
		t.draw_rect(Rect2(256.0 - w, 262.0 + i, w * 2.0, 1), Color(0.16, 0.13, 0.25, 0.20))

static func _touwtje(t: Control, q: Dictionary) -> void:
	var a: Vector2 = q["d"]["van"]
	var b: Vector2 = q["d"]["naar"]
	for i in 30:
		var u := i / 29.0
		t.draw_rect(Rect2((a.lerp(b, u) + Vector2(0, sin(u * PI) * 9.0)).round(), Vector2(2, 1)), Color("f6efdf"))

# ------------------------------------------------------------------ foto 2: de gracht

static func gracht() -> Dictionary: return {"id": "gracht", "naam": "Zondag aan de gracht", "plek": "aan de gracht", "decor": {"plaat": "breedgracht"}, "begin": Rect2(206, 226, 126, 84),
	"delen": [
		d("haas", "loop", 292, 268, 0), d("das", "loop", 236, 250, 0), s("finish", 352, 296, {"teken": _finish, "b": 30, "h": 62}), d("kip", "juich", 404, 286, 3), d("konijn", "juich", 330, 330, 0),
		s("roeiboot", 96, 322), d("bever", "praat", 54, 330, 0), s("hamer", 86, 290, {"plat": true, "z": 400, "draai": -24.0}), s("verfpot", 152, 350), s("kwast", 172, 354, {"plat": true}),
		d("olifant", "schrik", 458, 330, 3), d("muis", "blij", 410, 340, 0),
		d("poes", "blij", 196, 322, 0), s("vis", 226, 318, {"plat": true, "z": 330}), d("meeuw", "hap", 258, 326, 3),
		s("tuinbank", 172, 264), d("uil", "slaapt", 174, 252, 0, {"z": 268, "plat": true}), d("gans", "praat", 130, 272, 0),
		d("eend", "drijft", 196, 190, 0, {"diep": 2}), d("reiger", "sip", 494, 296, 3), d("krab", "knip", 300, 346, 0),
	], "regels": [
		r(["haas", "das"], ["finish"], "Agent rent achter Haas aan", "Wat heeft hij gedaan? Waarom loopt hij zo hard weg?", [["haan", "neutraal", "Ik heb altijd al gezegd: die Haas heeft te veel haast."], ["kip", "schrik", "Is hij gepakt? Doe ik mijn deur nu open of dicht?"], ["haas", "boos", "Het was een WEDSTRIJD. Ik heb gewonnen!"]], "een finish"),
		r(["haas", "das", "finish"], [], "Haas wint van Das", "Een neuslengte, meer was het niet. Das wil het nog een keer.", [["das", "neutraal", "Ik had mijn zware schoenen aan. Dat mag erbij."], ["haas", "blij", "Gewonnen! Waar is de volgende?"]]),
		r(["haas", "finish"], ["das"], "Haas eerste in race zonder tegenstander", "Hij keek wel steeds achterom.", [["mier", "neutraal", "In je eentje winnen. Dat kan ik ook."], ["das", "boos", "Ik zat er vlak achter!"]], "Das, vlak erachter"),
		r(["haas"], ["das", "finish"], "Haas vlucht voor iets vreselijks", "Kijk hoe hij rent. Wat zit er achter hem aan?", [["konijn", "schrik", "Ik ren voor de zekerheid mee."], ["haas", "neutraal", "Achter mij? Niets. Daar ging het juist om."]], "Das, in zijn sportbroek"),
		r(["das"], ["haas", "finish"], "Agent is te laat voor zijn werk", "Hij holde langs de gracht. Zijn pet bleef net zitten.", [["das", "boos", "Ik ben nooit te laat. Ik was aan het sporten."]], "Haas"),
		r(["bever", "roeiboot", "hamer"], ["verfpot"], "Bever slaat boot kapot", "Met een hamer. Zomaar, op zondagochtend.", [["otter", "boos", "Van een boot blijf je AF. Wie doet zoiets?"], ["bever", "boos", "Ik maakte hem! Hij was al stuk! Ik was bijna klaar!"]], "een pot verf"),
		r(["bever", "roeiboot", "verfpot"], [], "Bever knapt oude boot op", "Nog een laagje verf, en hij kan weer jaren mee.", [["otter", "blij", "Hij wordt rood. Dan vaart hij harder."], ["mier", "boos", "Er zit verf op de stoep."]]),
		r(["bever"], ["roeiboot"], "Bever loopt rond met hamer", "Wat hij ermee gaat doen? Hij wilde alleen zeggen: eerst dit, dan dat.", [["wezel", "schrik", "Ik heb mijn fiets binnen gezet."]], "een boot die lekte"),
		r(["roeiboot"], ["bever"], "Boot ligt op het droge", "Hij ligt er wat verloren bij. Is de gracht soms leeg?", [["eend", "schrik", "Is het water op?!"]], "een bever die hem maakt"),
		r(["olifant", "muis"], [], "Burgemeester bang voor muis", "Hij is honderd keer zo groot. Het hielp niet.", [["leeuw", "blij", "Ik heb het ook. Ik durfde het nooit te zeggen."], ["olifant", "boos", "Ik schrok van haar jas. Zo'n mooie jas."], ["muis", "blij", "Ik zei alleen maar: dag."]]),
		r(["olifant"], ["muis"], "Burgemeester ziet iets verschrikkelijks", "Hij wees, en kon niets zeggen. Is de stad nog veilig?", [["haas", "schrik", "WAT zag hij? Ik pak mijn koffer."], ["kip", "schrik", "Als hij al bang is, dan ben ik het dubbel."], ["muis", "neutraal", "Het is niet aardig, wat jullie daar schrijven."]], "een muis"),
		r(["muis"], ["olifant"], "Muis zegt iedereen gedag", "Een klein dier met een groot humeur.", [["beer", "blij", "Ze zei ook dag tegen mij. Ik kon de hele dag niet stuk."]], "een burgemeester op zijn tenen"),
		r(["poes", "vis"], ["meeuw"], "Poes pikt vis", "Ze kijkt er nog blij bij ook.", [["zeehond", "boos", "Dus daar blijft mijn lunch."], ["poes", "boos", "Ik GAF hem. Aan Meeuw. Die is weggeknipt!"]], "een meeuw met honger"),
		r(["meeuw", "vis"], ["poes"], "Meeuw slaat weer toe", "Dit keer een hele vis. Van wie is hij?", [["geit", "neutraal", "Meeuw pikt iets. Dat hoef je niet te drukken, dat weten we."], ["meeuw", "boos", "Ik kreeg hem! Een keer krijg ik iets, en dan dit!"]], "een poes die hem gaf"),
		r(["poes", "vis", "meeuw"], [], "Poes geeft vis aan Meeuw", "Zomaar. Hij had honger, zij had twee vissen.", [["eend", "blij", "Ik moest ervan zuchten. Zo mooi."], ["meeuw", "blij", "Knip dit uit en hang het op. Niemand gelooft me anders."]]),
		r(["uil", "gans"], [], "Gans praat Uil in slaap", "Ze was net bij het jaar dat ze haar hoed verloor.", [["gans", "neutraal", "Sliep hij? Ik dacht dat hij nadacht."], ["uil", "neutraal", "Ik weet alles nog. Iets met een hoed."]]),
		r(["uil"], ["gans"], "Uil slaapt midden op de dag", "Op een bank, waar iedereen bij is.", [["uil", "boos", "Ik ben een UIL. Wanneer moet ik dan slapen?"]], "een gans die maar doorpraatte"),
		r(["gans"], ["uil"], "Gans praat tegen leeg bankje", "Het bankje luisterde goed.", [["gans", "boos", "Uil zat daar! Hij knikte steeds!"]], "een slapende uil"),
		r(["reiger"], ["olifant", "muis"], "Reiger heeft geen mening", "Hij staat erbij en zegt er niets over.", [["reiger", "neutraal", "Dat laat ik even aan anderen over. Aan wie, dat zeg ik niet."]]),
	]}

## Een boog met vlaggetjes: hier is de race uit.
static func _finish(t: Control, q: Dictionary) -> void:
	var p := Vector2(q["d"]["x"], q["d"]["y"])
	for zij: Vector2 in [Vector2(-22, 11), Vector2(22, -11)]:
		t.draw_rect(Rect2(p + zij + Vector2(-2, -64), Vector2(4, 64)), Color("4a3f47"))
		t.draw_rect(Rect2(p + zij + Vector2(-1, -64), Vector2(2, 64)), Color("f6efdf"))
	for i in 11:
		for j in 3:
			var o := Vector2(-22 + i * 4.2, 11 - i * 2.1 - 64 + j * 4)
			t.draw_rect(Rect2((p + o).round(), Vector2(4.4, 4)), Color("2b2833") if (i + j) % 2 else Color("fffaf0"))

# ------------------------------------------------------------------ foto 3: de markt

static func markt() -> Dictionary: return {"id": "markt", "naam": "Marktdag", "plek": "op de markt", "decor": {"plaat": "breedmarkt"}, "begin": Rect2(226, 190, 126, 84),
	"delen": [
		d("beer", "juich", 250, 250, 0), d("reiger", "beledigd", 306, 262, 3), s("band_trommel", 232, 284, {"s": 1.0}), s("band_piano", 150, 246, {}), d("leeuw", "praat", 196, 262, 2),
		{"id": "schaduw", "dier": "schildpad", "h": "rust", "x": 420, "y": 206, "k": 3, "schim": true, "s": 2.6, "kleur": Color(0.2, 0.18, 0.32, 0.74), "plat": true, "z": 120}, s("staande_lamp", 514, 298), d("schildpad", "blij", 448, 290, 3),
		d("kangoeroe@bakker", "wuif", 78, 318, 0), s("taart", 126, 246, {"plat": true, "z": 400, "draai": 18.0}), d("pinguin", "schrik", 168, 330, 3), s("leeg_bord", 152, 318, {"plat": true, "z": 340}),
		d("hond@postbode", "loop", 372, 330, 3), s("krat", 318, 340, {}), d("mier", "praat", 318, 322, 0, {"z": 341, "plat": true}), d("papegaai", "praat", 268, 336, 0),
		d("ekster", "vlieg", 270, 176, 0, {"plat": true}), s("ballon_rood", 300, 204, {"plat": true}),
		d("wasbeer", "sip", 448, 346, 3), s("fiets", 500, 348, {}), d("kip", "kijk", 30, 290, 0),
	], "regels": [
		r(["beer", "reiger"], ["band_trommel"], "Beer schreeuwt tegen Reiger", "Met zijn armen in de lucht. Reiger kijkt de andere kant op.", [["gans", "boos", "Zo ga je niet om met een oude heer."], ["konijn", "schrik", "Ik was al bang voor Beer. Nu helemaal."], ["beer", "sip", "Ik ZONG."]], "een trommel"),
		r(["beer", "reiger", "band_trommel"], [], "Beer zingt, Reiger houdt niet van muziek", "Het derde liedje was het hardst.", [["leeuw", "blij", "Volgende week weer! Met nog een trommel!"], ["reiger", "neutraal", "Ik heb geluisterd. Dat is alles wat ik erover zeg."]]),
		r(["beer"], ["band_trommel", "reiger"], "Beer heeft iets gewonnen", "Kijk hem eens juichen! Wat het is, wilde hij niet zeggen.", [["haas", "neutraal", "Gewonnen? Waarmee? Ik was er niet eens!"], ["beer", "blij", "Ik had niets gewonnen. Maar nu krijg ik de hele dag taart."]], "een trommel"),
		r(["leeuw", "band_piano"], [], "Leeuw speelt piano op straat", "Met vier poten tegelijk. Het klonk bijna goed.", [["zeehond", "blij", "Kan hij ook in het hotel spelen? Zacht?"], ["mier", "boos", "Er staat een piano op mijn looproute."]]),
		r(["leeuw"], ["band_piano"], "Leeuw staat met zijn rug naar iedereen", "Is hij boos? Is hij verlegen?", [["leeuw", "neutraal", "Ik zat achter de piano. Dan kijk je naar de piano."]], "een piano"),
		r(["band_piano"], ["leeuw"], "Piano speelt vanzelf", "Er zat niemand achter. Toch hoorde iedereen muziek.", [["uil", "schrik", "Dit gaat in mijn boek."]], "een leeuw"),
		r(["schaduw"], ["schildpad"], "Monster klimt langs de huizen", "Zo groot als drie deuren. Niemand durft naar buiten.", [["kip", "schrik", "Ik zit onder mijn bed. Stuur de krant maar hierheen."], ["otter", "schrik", "Weer een monster? We hadden er net een!"], ["schildpad", "neutraal", "Dat was ik. Met een lamp achter me."]], "een lamp"),
		r(["schaduw", "schildpad"], ["staande_lamp"], "Schildpad ziet het monster niet", "Kijk achter je!", [["haas", "schrik", "Waarom roept niemand hem?!"], ["schildpad", "blij", "Ik keek wel achter me. Ik zwaaide, en het zwaaide terug."]], "een lamp"),
		r(["schaduw", "schildpad", "staande_lamp"], [], "Schildpad maakt grote schaduw", "Met een lamp van niks. Dat is het hele geheim.", [["muis", "blij", "Ik heb het ook gedaan. Ik was een olifant!"], ["bever", "neutraal", "Dichter bij de lamp, dan is hij nog groter. Ik heb het gemeten."]]),
		r(["schildpad"], ["schaduw"], "Schildpad geniet van een lamp", "Op klaarlichte dag.", [["uil", "neutraal", "Hij zal wel een reden hebben. Traag, maar een reden."]], "de grootste schaduw van de stad"),
		r(["pinguin", "taart"], ["kangoeroe"], "Taart valt uit de lucht", "Recht op Pinguïn af. Hij had alleen een bordje bij zich.", [["geit", "blij", "Waar valt hij precies? Ik neem ook een bordje mee."], ["pinguin", "boos", "Dat BORDJE had je kunnen laten zien."]], "een bakker"),
		r(["kangoeroe", "taart"], ["pinguin"], "Bakker gooit taart weg", "Een hele. Met kersen. De stad is geschokt.", [["beer", "boos", "WEG? Hij gooit een taart WEG?"], ["kangoeroe", "sip", "Naar een klant. Zo breng ik ze altijd."]], "een klant met een bordje"),
		r(["kangoeroe", "taart", "pinguin"], [], "Bakker bezorgt taart door de lucht", "Pinguïn ving hem op een bordje. Zo doen ze het elke week.", [["hond", "sip", "Zo kan het dus ook. En ik maar fietsen."], ["geit", "blij", "Mis je er eens een? Bel mij."]]),
		r(["pinguin"], ["taart", "kangoeroe"], "Pinguïn schrikt zich een ongeluk", "Met een leeg bord in zijn hand. Is zijn eten gestolen?", [["ekster", "boos", "Waarom kijkt iedereen nu naar mij?"]], "een vliegende taart"),
		r(["ekster", "ballon_rood"], [], "Ekster gaat ervandoor met ballon", "Hij was rood, en van iemand.", [["konijn", "sip", "Hij was van mij."], ["ekster", "blij", "Hij vloog weg! Ik bracht hem juist... laat maar."]]),
		r(["ballon_rood"], ["ekster"], "Ballon zoekt eigenaar", "Hij bleef de hele middag boven de markt hangen.", [["beer", "blij", "Ik heb naar hem gezwaaid."]], "een ekster"),
		r(["mier", "krat"], [], "Mier houdt toespraak", "Vanaf een krat. Het ging over de stoep.", [["mier", "blij", "Eindelijk. Elk woord staat erin. Alleen te klein."], ["papegaai", "neutraal", "Te klein. Te klein."]]),
		r(["papegaai"], ["mier"], "Papegaai praat in zichzelf", "Hij had het over de stoep.", [["papegaai", "neutraal", "De stoep. Ja. De stoep."]], "een mier op een krat"),
		r(["wasbeer", "fiets"], [], "Wasbeer heeft lekke band", "Hij kijkt ernaar alsof dat helpt.", [["bever", "blij", "Ik kom eraan. Eerst plakken, dan pompen."]]),
		r(["wasbeer"], ["fiets"], "Wasbeer heeft verdriet", "Hij staat daar maar. Kan iemand iets aardigs zeggen?", [["gans", "sip", "Hij krijgt ook soep. Ik heb toch over."], ["wasbeer", "neutraal", "Mijn band was lek. Maar die soep was heerlijk."]], "een fiets"),
		r(["hond"], [], "Postbode loopt de verkeerde kant op", "Of wij staan verkeerd. Dat kan ook.", [["hond", "neutraal", "Ik weet heel goed waar ik heen ga. Ongeveer."]]),
	]}

# ------------------------------------------------------------------ kijken wat er in het kader zit

## Hoeveel van een deel er in het kader valt, 0 tot 1. Van een dier telt vooral zijn kop.
static func erin(deel: Dictionary, kader: Rect2, vak: Rect2) -> float:
	if deel.has("dier"): vak = Rect2(vak.position + Vector2(vak.size.x * 0.1, 0), vak.size * Vector2(0.8, 0.62))
	var over := vak.intersection(kader)
	return over.get_area() / maxf(1.0, vak.get_area())

static func vak_van(deel: Dictionary, toneel: GDScript) -> Rect2:
	if deel["id"] == "finish": return Rect2(deel["x"] - 24, deel["y"] - 64, 48, 70)
	if deel["id"] == "kastschaduw": return Rect2(0, 0, 0, 0)
	if deel["id"] == "touwtje": return Rect2(460, 240, 12, 60)
	return toneel.vak(deel)

static func lees(foto: Dictionary, kader: Rect2, toneel: GDScript) -> Dictionary:
	var vol: Array = []                                          # goed te zien
	var deels := {}                                              # er steekt een stuk van in beeld
	var delen := {}
	for q: Dictionary in foto["delen"]:
		var a := erin(q, kader, vak_van(q, toneel))
		delen[q["id"]] = q
		deels[q["id"]] = a
		if a > (0.40 if q["id"] == "schaduw" else 0.72 if q.has("dier") else 0.55): vol.append(q["id"])        # van een dier wil je zijn hele kop zien, niet alleen zijn oren
	var beste := {}
	var punten := -1.0
	for regel: Dictionary in foto["regels"]:
		if not (regel["met"] as Array).all(func(n: String) -> bool: return n in vol): continue
		if (regel["zonder"] as Array).any(func(n: String) -> bool: return deels.get(n, 0.0) > 0.5): continue
		# hoe meer er klopt hoe beter; en wie midden in beeld staat is het belangrijkst
		var midden := 0.0
		for n: String in regel["met"]:
			var v := vak_van(delen[n], toneel)
			midden += 1.0 - clampf(v.get_center().distance_to(kader.get_center()) / (kader.size.x * 0.6), 0.0, 1.0)
		var p := (regel["met"] as Array).size() * 1.0 + midden / (regel["met"] as Array).size() * 1.6 + ((regel["zonder"] as Array).size() * 0.12)
		if p > punten:
			punten = p
			beste = regel
	var dieren: Array = vol.filter(func(n: String) -> bool: return (delen[n] as Dictionary).has("dier") and n != "schaduw")
	if dieren.size() >= 7: return _druk(foto, dieren.size())
	if not beste.is_empty(): return beste
	return zelf(foto, dieren.map(func(n: String) -> Dictionary: return delen[n]), vol, deels, delen, kader)

static func _druk(foto: Dictionary, n: int) -> Dictionary:
	return r([], [], "Het was druk " + str(foto["plek"]), "Er staan %s dieren op deze foto. Zoek jezelf." % _getal(n), [["mier", "boos", "Ik sta er ook op! Nee, daar. Nee, DAAR."], ["ezel", "neutraal", "Ik zie van alles, maar ik weet niet waar ik moet kijken."], ["meeuw", "boos", "Ik had het nog zo gezegd: dichterbij!"]])

static func _getal(n: int) -> String: return ["nul", "een", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien", "elf", "twaalf", "dertien", "veertien", "vijftien", "zestien"][clampi(n, 0, 16)]

static func naam(q: Dictionary) -> String: return NAAM.get(q["dier"], "Iemand")

## Geen verhaal dat past: dan beschrijft de krant gewoon wat er te zien is.
static func zelf(foto: Dictionary, dieren: Array, vol: Array, deels: Dictionary, delen: Dictionary, kader: Rect2) -> Dictionary:
	var plek: String = foto["plek"]
	var stukje := ""                                             # een staart, een half hoofd: iets wat net niet in beeld staat
	for n: String in deels: if (delen[n] as Dictionary).has("dier") and n != "schaduw" and deels[n] > 0.10 and deels[n] <= 0.72: stukje = naam(delen[n])
	match dieren.size():
		0:
			var spul: Array = vol.filter(func(n: String) -> bool: return WAT.has(n))
			if stukje != "": return r([], [], "Halve %s gezien" % stukje.trim_prefix("De ").to_lower(), "De andere helft was er vast ook.", [[_wie(foto, stukje), "boos", "Ik was er HELEMAAL. Van voren tot achteren."]], "de rest van " + _klein(stukje))
			if not spul.is_empty(): return r([], [], "%s gevonden" % str(WAT[spul[0]]).trim_prefix("een ").capitalize(), "Gewoon, %s. Wie mist er iets?" % plek, [["muis", "neutraal", "Dat is van mij. Denk ik. Wat is het?"], ["uil", "neutraal", "Ik heb er lang naar gekeken. Er gebeurt niets mee."]])
			var y := kader.get_center().y
			if y < 64: return r([], [], "Er was lucht", "De hele dag door. Boven de stad, en ook ernaast.", [["uil", "blij", "Rustige foto. Ik heb hem boven mijn bed gehangen."], ["meeuw", "boos", "Ik heb twintig foto's gemaakt, en zij kiezen DEZE."]])
			if y < 150 and foto["id"] == "kade": return r([], [], "Zee ligt op zijn plek", "Hij was nat, net als gisteren.", [["otter", "neutraal", "Klopt. Ik kwam er vanochtend nog langs."], ["eend", "blij", "Goed nieuws. Ik wilde net gaan zwemmen."]])
			if y < 170: return r([], [], "Huizen staan nog overeind", "Ze stonden er gisteren ook al. Wordt vervolgd.", [["bever", "blij", "Dat is geen toeval. Dat is goed metselwerk."], ["haas", "schrik", "NOG? Hoezo NOG?"]])
			return r([], [], "Niemand te zien " + plek, "Is de stad leeg? Is iedereen weg?", [["haas", "schrik", "Waar is iedereen? Ben ik de laatste?"], ["ezel", "neutraal", "Ik stond er wel. Net buiten beeld. Zoals altijd."]], "bijna de hele stad")
		1:
			var q: Dictionary = dieren[0]
			var n := naam(q)
			var h: String = q["h"]
			if h == "schrik": return r([], [], "%s schrikt" % n, "Waarvan? Dat zie je niet.", [["kip", "schrik", "Dan schrik ik ook. Voor de zekerheid."]])
			if h in ["blij", "juich", "wuif"]: return r([], [], "%s is vrolijk" % n, "Zomaar, %s. Er stond geen reden bij." % plek, [["ezel", "sip", "Leuk voor ze. Mij vroeg niemand iets."], ["gans", "blij", "Kijk, dat is nou eens goed nieuws."]])
			if h in ["sip", "beledigd"]: return r([], [], "%s kijkt sip" % n, "We durfden niet te vragen waarom.", [["gans", "sip", "Ik heb nog soep."]])
			if h == "praat": return r([], [], "%s praat in zichzelf" % n, "Of er stond iemand naast. Dat kan ook.", [["papegaai", "neutraal", "Dat kan ook. Dat kan ook."]])
			if h == "loop": return r([], [], "%s heeft haast" % n, "Waarheen? Dat vertelde %s niet." % _klein(n), [["haas", "blij", "Goed zo."]])
			return r([], [], "%s staat er helemaal alleen bij" % n, "%s keek naar iets wat niet op de foto staat." % n, [["beer", "sip", "Zo alleen. Mag ik ernaast gaan staan?"], ["ekster", "neutraal", "Alleen? Er stonden er wel tien. Net naast het randje."]], "de rest van de stad")
		2:
			var a := naam(dieren[0])
			var b := naam(dieren[1])
			var praat := dieren.filter(func(q: Dictionary) -> bool: return q["h"] in ["praat", "juich", "schrik"]).size()
			var blij := dieren.filter(func(q: Dictionary) -> bool: return q["h"] in ["blij", "juich", "wuif"]).size()
			if blij == 2: return r([], [], "%s en %s hebben lol" % [a, _klein(b)], "Waarom? Dat was een grapje van hen twee.", [["ezel", "sip", "Waarom was ik daar niet bij?"]])
			if praat >= 1 and blij == 0: return r([], [], "%s en %s zijn het niet eens" % [a, _klein(b)], "Kijk maar hoe ze kijken.", [[_wie(foto, a), "neutraal", "We kennen elkaar niet eens."], ["haan", "blij", "Eindelijk weer eens wat drama."]])
			return r([], [], "%s en %s samen gezien" % [a, _klein(b)], "Wat ze van plan zijn? De krant houdt ze in de gaten.", [["ekster", "blij", "Ik weet er meer van. Maar ik zeg niets. Nog niet."], [_wie(foto, b), "neutraal", "Ik liep daar toevallig. Echt."]])
	return r([], [], "%s dieren %s" % [_getal(dieren.size()).capitalize(), plek], "%s was er ook bij, en dat is vaak zo." % naam(dieren[0]), [["mier", "neutraal", "Drie is genoeg. Meer wordt rommelig."], [_wie(foto, naam(dieren[1])), "blij", "Ik sta erop! Ik koop er tien!"]])

static func _klein(n: String) -> String: return "de" + n.substr(2) if n.begins_with("De ") else n
## Het hoofd dat bij een naam hoort.
static func _wie(foto: Dictionary, n: String) -> String:
	for q: Dictionary in foto["delen"]: if q.has("dier") and naam(q) == n: return str(q["dier"]).get_slice("@", 0)
	return "uil"
