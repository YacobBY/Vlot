# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 13 (verhaal 3, 3): Lekukeku. De zon komt op zoals Haan kraait. Woord voor woord in verhalen/uitgeschreven/hup-3.md.
## Wat het kind doet: het lied uit elkaar trekken en anders leggen, en de zon doet wat hij hoort · de harmonica van Haas · tikken op wie het ook eens wil · het rijm: meer plakken
const KRUL := Vector2(150, 292)
const WAAR := {"eend": [Vector2(104, 298), 0], "koe": [Vector2(64, 350), 0], "schaap": [Vector2(216, 306), 3], "geit": [Vector2(240, 352), 3]}
const IEDER: Array[String] = ["eend", "koe", "schaap", "geit"]
const HAAS := Vector2(150, 342)
const ZO := ["le_schaap", "ku_koe", "ke_eend", "ku_geit"]      ## zo kraaide hij het
var r: Regie
var e: Erf
var zonnen := 0                          ## zo vaak kwam hij dit hoofdstukje al op
var gezegd := {}
var haas_was := false
var ren: Tween

func speel(regie: Regie) -> void:
	r = regie
	e = Erf.new(r)
	var delen: Array[Callable] = [_scheef, _leggen, _half, _ieder, _versje, _haak]
	var van := int(Brug.uit_adres("vanaf"))
	Erf.klaar([{"id": "zon", "vlak": [174, 64, 70, 70], "doet": [{"wacht": 60}]}])
	await r.begin("erf", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	e.zet_klaar("scheef" if van < 3 else "half")
	r.zet("haan", Erf.PAAL, 0)
	r.dier("haan").zet_schaduw(false)
	r.zet("krul", KRUL, 1)
	r.kleed("krul", "krul@muts")
	for id: String in WAAR: r.zet(id, WAAR[id][0], WAAR[id][1])
	r.zet("haas", HAAS, 0)
	e.schaduwen(IEDER)
	e.koppen(IEDER, 0.13)
	for id: String in IEDER: r.dier(id).kijk_naar(Erf.ZON)
	r.bij_tik = _klein

func _klein(id: String) -> void:
	if id.begins_with("schaduw_"):
		e.recht(id.trim_prefix("schaduw_"))
		return
	match id:
		"zon": e.knipper()
		"haas":                                                 # slaapt hij, dan rennen zijn poten een rondje, en hij ligt een meter verder
			var d := r.dier("haas")
			if d == null or d.houding != "slaapt" or Hoofd.rust: return
			var x: float = d.voet().x
			_haas_rent(1)
			await r.pauze(0.55)
			if r.op_plek() and e.stand == "weg": _haas_valt(clampf(x + (52.0 if x < 190.0 else -60.0), 50.0, 224.0))
		"koe": if r._wacht["soort"] != "tik": r.hoor("praat_koe", -4.0)
		"schaap": if r._wacht["soort"] != "tik": r.hoor("blaat", -4.0)
		"eend": if r._wacht["soort"] != "tik": r.hoor("kwak", -6.0)
		"geit": r.doe("geit", "kauwt", 900)

# ------------------------------------------------------------------ Haas: hij rent zolang het dag is, en valt om als het nacht wordt

func _haas_rent(rondes := 99) -> void:
	var d := r.dier("haas")
	if d == null or Hoofd.rust: return
	if ren != null: ren.kill()
	d.houding = ""
	d.vast(true)
	d.draai(0)
	r.hoor("zoef", -2.0)
	var x: float = d.voet().x
	ren = d.create_tween()
	var loop := func(p: float) -> void:
		d.zet_neer(r.voxel(Vector2(p, HAAS.y)))
		d.toon("renA" if int(p / 11.0) % 2 else "renB")
	ren.tween_method(loop, x, 306.0, (306.0 - x) / 190.0)
	for i in rondes: ren.tween_method(loop, -36.0, 306.0, 1.8)

func _haas_valt(x := -1.0) -> void:
	if ren != null: ren.kill()
	var d := r.dier("haas")
	if d == null: return
	d.vast(false)
	d.zet_neer(r.voxel(Vector2(clampf(d.voet().x if x < 0.0 else x, 46.0, 226.0), HAAS.y)))
	d.houding = "slaapt"                                       # midden in een stap
	r.hoor("plof", -4.0)

# ------------------------------------------------------------------ de zon op, de zon weer weg

func _op(hoe: String) -> void:
	zonnen += 1
	_haas_rent()
	await e.zon(hoe)
	if hoe != "rolt":
		e.schaduwen(IEDER)
		e.koppen(IEDER, {"scheef": 0.13, "om": -0.3}.get(hoe, 0.0))

func _weg() -> void:
	e.geen_schaduwen()
	e.koppen(IEDER, 0.0)
	await e.zon("weg")
	_haas_valt()
	if not haas_was and zonnen > 0: await _haas()

## Iets zegt hij maar een keer; daarna is het alleen zijn geluid.
func _eens(zin: String, anders: String) -> void:
	if gezegd.has(zin): r.hoor(anders, -2.0)
	else:
		gezegd[zin] = true
		await r.zeg(zin)

# ------------------------------------------------------------------ 1. dat is hem niet

func _scheef() -> void:
	r.stap("scheef")
	_haas_rent()
	await r.pauze(0.9)
	r.doe("haan", "kijk", 900)
	await r.zeg("dat_is_hem_niet")
	r.doe("schaap", "blij", 900)
	await r.zeg("ik_vind_hem_mooi")
	await r.brokken(ZO, func() -> Vector2: return r.bek("haan"))
	await r.harm.schuif_samen(1.0, 0.6)
	await r.tot(func() -> bool: return r.harm.vol() and not r.harm.bezig, 4.0)
	await r.zeg("hij_begint_met_mij")

# ------------------------------------------------------------------ 2, 3 en 4. leg het anders, en de zon doet wat hij hoort

func _leggen() -> void:
	r.stap("los")
	if not r._harm_er():
		await r.brokken(ZO, func() -> Vector2: return r.bek("haan"))
		await r.harm.schuif_samen(1.0, 0.4)
		await r.tot(func() -> bool: return r.harm.vol() and not r.harm.bezig, 4.0)
	await r.tot_los([r.hint_handje], 1.5)
	await _weg()
	r.stap("leggen")
	await r.leg_lied(Erf.LIED, _doet, _weg, [r.knik.bind(Erf.LIED), r.hint_handje, func() -> void:
		await r.zeg("het_begint_met_ku")
		await r.hint_handje()], 3.0)

func _doet(lied: String) -> void:
	if lied.begins_with("le"):
		await _op("scheef")
		await _eens("met_mij_vooraan", "blaat")
	elif lied.begins_with("ke"):
		await _op("om")
		r.doe("eend", "juich", 1100)
		await _eens("kelekuku_van_mij" if lied == "kelekuku" else "die_is_van_mij", "kwak")
	else:
		if not lied.begins_with("kuku"):
			r.doe("koe", "kraait", 900)
			r.hoor("praat_koe")
		await _op("rolt")
		if lied.begins_with("kuku"): await _eens("kuku_twee_keer", "praat_koe")

## Na de tweede zon staat Haas te hijgen. Wat hij zegt blijft hangen, dicht.
func _haas() -> void:
	haas_was = true
	r.stap("haas")
	var l: Array = r.harm.klanken().map(func(k: String) -> String: return k.trim_prefix("#")) if r._harm_er() and r.harm.brokken else []
	if not l.is_empty(): await r.harm.weg()
	var d := r.dier("haas")
	if d != null:
		d.houding = "hijg"
		d.zet_neer(r.voxel(HAAS))
	await r.pauze(0.7)
	r.hoor("praat_haas")
	if not Hoofd.rust and not Hoofd.vlug: Geluid.stem("nl/haas_nacht_of_dag_vlug")
	await r.haas_zegt("haas_nacht_of_dag", ["h_is_het_nou|haas", "h_nacht|volle_maan", "h_of_dag|zon"],
		[func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
			await r.zeg("trek_hem_maar_open")
			await r.hint_handje()], 342.0, true, false, "haas")
	await r.pauze(0.4)
	await r.harm.weg()
	r.harm.hide()
	await r.zeg("ja")
	if r.op_plek(): _haas_valt()
	if l.is_empty() or r.gestopt: return
	await r.brokken(l, func() -> Vector2: return r.bek("haan"))      # en daar hangen de brokken weer, zoals het kind ze had
	r.stap("leggen")

func _half() -> void:
	r.stap("half")
	e.geen_schaduwen()
	await e.zon("half", 0.8)                                    # recht omhoog, tot de helft. Daar blijft hij steken
	r.hoor("klonk", -6.0)
	r.doe("haan", "kijk", 1300)
	await r.pauze(0.9)
	await r.zeg(["het_klopt", "klinkt_als_een_koe", "dank_je_koe"])
	if r._harm_er():
		await r.harm.weg()
		r.harm.hide()
	if not haas_was: await _haas()

# ------------------------------------------------------------------ 5. nu wil iedereen de zijne

const ROEPT := {"schaap": ["schaap_lekukeku", "scheef"], "eend": ["eend_kelekuku", "om"], "koe": ["koe_kukukele", "rolt"]}

func _ieder() -> void:
	r.stap("ieder")
	for i in 4:
		var wie := await r.tik_een(["schaap", "eend", "koe"], [func() -> void:
			for id: String in ROEPT: r.doe(id, "blij", 700)
			await r.pauze(0.8), func() -> void: await r.wijs_tik(["schaap", "eend", "koe"][i % 3])], i)
		if r.gestopt or wie == "": return
		r.doe(wie, "kraait" if wie == "koe" else "juich", 900)
		_haas_rent()
		r.zeg(ROEPT[wie][0])
		await r.pauze(0.5)
		await e.zon(ROEPT[wie][1], 0.6)
		await r.pauze(0.35)
	if e.stand in ["weg", "half"]: await e.zon("recht", 0.4)
	await e.tolt()
	r.doe("geit", "kauwt", 1400)
	await r.zeg("mij_maakt_het_niet_uit")

# ------------------------------------------------------------------ 6. het versje: m · ee · r

func _versje() -> void:
	r.stap("versje")
	if e.stand in ["weg", "half"]: await e.zon("recht", 0.5)
	var s: Sprite2D = r.wereld.ding("zon")["s"]
	s.self_modulate = Color(0.86, 1.0, 0.72)                     # hij ziet een beetje groen
	await _zeg_versje()
	await r.bollen(["m", "ee", "r"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("ontbijt", 1.3)
	await r.tot_geplakt(["meer"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_neer")
			await r.hint_handje()])
	await r.pauze(0.3)
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	r.hoor("zucht", 2.0)
	await r.pauze(0.8)
	await e.zon("weg")
	if is_instance_valid(s): s.self_modulate = Color.WHITE
	e.licht("nacht")
	_haas_valt()
	await r.pauze(0.8)

func _zeg_versje() -> void: await r.zeg(["heen_en_weer", "de_zon_is_moe"])

# ------------------------------------------------------------------ het haakje: er klimt iets groots omhoog. Er rinkelt een bel

func _haak() -> void:
	r.stap("haak")
	if r.dier("haan") == null: return
	e.licht("nacht")
	r.hoor("vleugels", -8.0)
	await r.spring("haan", Vector2(176, 318), 20.0)
	if r.dier("haan") != null: r.dier("haan").zet_schaduw(true)
	for id: String in ["eend", "schaap", "geit", "haan"]: if r.dier(id) != null: r.dier(id).houding = "slaapt"
	await r.pauze(0.7)
	r.hoor("belletje", -6.0)
	await r.loop("koe", [Vector2(112, 316), Vector2(124, 276)], 1)
	r.hoor("kraak")
	await r.pauze(0.6)
	if not r.op_plek(): return
	r.wereld.haal_weg("koe")
	for i in 3:                                                  # de paal buigt, heel voorzichtig
		r.hoor("kraak", -2.0 + i * 2.0)
		e.koe_op_de_paal(i)
		await r.pauze(0.7)
	r.hoor("belletje")
	await r.pauze(1.2)
