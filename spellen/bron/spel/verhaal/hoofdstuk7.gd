# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2, hoofdstukje 2: Geen van beiden liegt. Huib brengt een stijve wollen jas, Siem een tramkaartje. De jas is kletsnat geweest, en Siem telde de sterren. En dan kijk je zelf acht tellen uit het raam.
## De tekst staat in verhalen/uitgeschreven/bron-2.md. ?vanaf=2 begint bij het raam, ?vanaf=3 bij het prikbord, ?vanaf=4 aan het bureau.
const KNIPSELS := [
	{"id": "nat", "soort": "moeder", "van": "huishoudboek, over Huib", "tekst": "Kletsnat, tot onder zijn schild."}, {"id": "ster", "soort": "siem", "van": "tramkaartje, achterop", "tekst": "Helder. Men kon de sterren tellen"},
	{"id": "droog", "soort": "moeder", "van": "huishoudboek, over Siem", "tekst": "Zei ook niets. Maar die was tenminste droog."}, {"id": "zin", "soort": "huib", "van": "Huib, en ook Siem", "tekst": "Dinsdagnacht tot de ochtend op de brug gewacht."},
	{"id": "jij", "soort": "verklaring", "van": "jij", "tekst": "Dit is wat ik gezien heb, en ik weet het zeker."}, {"id": "film", "soort": "krant", "van": "wat er gebeurde", "tekst": "Een groene vlag. De bank. Zijn linkerpoot. En een hoed, achter de vuurtoren."}]
const PAREN := [{"a": "nat", "b": "ster", "vraag": "Regende het, of niet?"}, {"a": "nat", "b": "droog", "vraag": "Waarom de een nat en de ander niet?"}, {"a": "jij", "b": "film", "vraag": "  "}]
var r: Regie
var k: Redactie2
var _trommel: Sprite2D

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 de koorden, 2 erbij geweest, 3 het prikbord, 4 het bureau, 5 de ochtend
	if van <= 1:
		r.deel(1)
		await _koorden()
	if van <= 2:
		r.deel(2)
		await _erbij()
	if van <= 3:
		r.deel(3)
		await _prikbord()
	var krant := await r.krant_van(4, "7", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await r.zeg("het_oude_boek")
	await r.klaar()

func _koorden() -> void:
	r.stap("koorden")
	await k.begin(false, func() -> void:
		k.koorden()
		r.raakvlak("trap", Rect2(0, 230, 34, 90), func() -> void:   # achter de deur ademt iemand, en iets verder weg nog iemand
			r.hoor("snurk", -18.0)
			r.even_bord("Daar ademt iemand.|En daar nog een.", Vector2(64, 250), 2.2)), Redactie2.BORD)
	await r.pauze(0.8)
	r.hoor("bel", -4.0)
	var vlak := {"rood": [Rect2(0, 20, 24, 80), null], "blauw": [Rect2(24, 20, 26, 80), null]}
	r.opdracht_straks("Trek aan een koord.")
	var eerst := await r.kies(vlak, [
		func() -> void: for q: Redactie2.Koord in k.koord.values(): q.zwaai(1.8),      # ze schommelen tegen elkaar, en weer los
		"een_tegelijk"])
	r.opdracht_weg()
	if eerst == "": return
	if eerst == "rood":
		await _huib()
		await _tussendoor("blauw")
		await _siem()
	else:
		await _siem()
		await _tussendoor("rood")
		await _huib()
	if not r.op_plek(): return
	r.stap("stil")
	await r.pauze(0.9)
	r.houding("enzo", "luistert")
	await r.zeg("allebei_waar")
	r.houding("enzo", "")

## De ander wacht op de trap. Het kind trekt ook aan zijn koord.
func _tussendoor(kl: String) -> void:
	if not r.op_plek(): return
	r.opdracht_straks("En het andere koord.")
	await r.kies({kl: [Rect2(0 if kl == "rood" else 24, 20, 26, 80), null]}, [func() -> void: k.koord[kl].zwaai(1.8)])
	r.opdracht_weg()

func _bel(kl: String) -> void:
	if not r.op_plek(): return
	k.koord[kl].trek()
	r.hoor("draad", -6.0)
	await r.pauze(0.25)
	r.hoor("belletje" if kl == "blauw" else "bel", -4.0)
	await r.pauze(0.7)
	await k.trap(3)

func _huib() -> void:
	r.stap("huib")
	await _bel("rood")
	await k.komt("huib", "jas", 3.6)
	await k.geef("vraagkaart", "Wie stond|er echt?")
	await r.zeg("ik_stond_er")
	if not r.op_plek(): return
	await r.loop("huib", Vector2(128, 296), 1.7, 1)
	k.wordt("huib")
	r.wereld.dier("huib").kijkt = 1
	k.jas()
	r.hoor("hout")
	await r.pauze(0.5)
	r.wereld.dier("huib").kijkt = 0
	await r.zeg("nooit_meer_zacht")
	if not r.op_plek(): return
	r.stap("schrift")
	var s := r.spul("schrift", Vector2(122, 212), 60.0)
	r.hoor("plak")
	r.punt("schrift", Vector2(122, 202))
	await r.zeg("van_moeder")
	await r.pak("schrift", Rect2(100, 184, 46, 36), [], s)
	await r.lees("huishoudboek")
	if not r.op_plek(): return
	await r.loop("huib", Vector2(70, 314), 1.6, 0)
	await r.zeg("jas_blijft")
	await k.gaat("huib", 2.4)

func _siem() -> void:
	r.stap("siem")
	await _bel("blauw")
	await k.komt("siem", "trommel", 3.6)
	await k.geef("vraagkaart", "Wie stond|er echt?")
	r.houding("siem", "omlaag")                                  # hij leest het twee keer
	await r.pauze(1.3)
	r.houding("siem", "")
	if not r.op_plek(): return
	r.punt("trommel", Vector2(150, 200))
	await r.zeg("men_was_er")
	if not r.op_plek(): return
	await r.loop("siem", Vector2(134, 296), 1.7, 1)
	k.wordt("siem")
	r.wereld.dier("siem").kijkt = 1
	_trommel = r.spul("trommel#dicht", Vector2(152, 214), 60.0)
	r.hoor("hout", -6.0)
	await r.pauze(0.6)
	if not r.op_plek(): return
	r.wissel(_trommel, "trommel#open")
	r.hoor("klik")
	var kaart := r.spul("tramkaart#voor", Vector2(184, 216), 62.0)
	r.hoor("plak", -8.0)
	r.stap("kaartje")
	r.wereld.dier("siem").kijkt = 0
	await r.pak("kaartje", Rect2(164, 200, 42, 26), [], kaart)
	await r.lees("tram_voor")
	if not r.op_plek(): return
	r.wissel(kaart, "tramkaart#achter")
	r.hoor("blad", -4.0)
	await r.pauze(0.3)
	await r.lees("tram_achter")
	if not r.op_plek(): return
	await r.loop("siem", Vector2(70, 314), 1.5, 0)
	await r.zeg("men_gaat_weer")
	await k.gaat("siem", 2.4)
	r._dan(func() -> void: await k.trap(4))                      # op de trap passeren ze elkaar, zonder een woord
	if not r.op_plek(): return
	r.raakvlak("trommel", Rect2(126, 184, 42, 34), func() -> void:      # hij is hem vergeten
		r.hoor("klots_1", -8.0)
		r.even_bord(["Zeven knopen,|geen twee gelijk.", "Drie papiertjes.|Het elastiekje|zit te strak."][int(r._bezocht.get("trommel", 1)) % 2], Vector2(150, 178), 2.2))

## Buiten toetert de pont. Niemand zegt dat je moet opletten.
func _erbij() -> void:
	if r.gestopt: return
	r.stap("erbij")
	if not r.op_plek():
		await k.begin(false, Callable(), Redactie2.BORD)
		if not r.op_plek(): return
	r.hoor("toeter", -8.0)
	await r.pauze(0.5)
	r.doe("enzo", "schrik", 500)
	r.hoor("luikje_open")
	await r.pauze(0.5)
	r._wacht = {"soort": "lees", "wat": "erbij"}
	await Hoofd.nu.vraag("erbij")
	r._wacht = {"soort": "", "wat": ""}
	Staat.heeft_gelezen("verklaring")

func _prikbord() -> void:
	r.stap("draad")
	await r.draad({"knipsels": KNIPSELS, "paren": PAREN, "nodig": ["Regende het, of niet?", "Waarom de een nat en de ander niet?"]})

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "zaterdag", "stukken": Regie.stukken_tot(7), "foto": "jas", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["tram", "pakjes"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("7", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])
