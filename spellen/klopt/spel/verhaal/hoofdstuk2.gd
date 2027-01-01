# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 1, hoofdstukje 2: Geit. Woord voor woord naar verhalen/uitgeschreven/klopt-1.md.
## De eerste leugen die het kind zelf vindt: in haar versie is het touw door, en echt hangt het er nog. En een zin die raar klinkt maar geen leugen is: haar mond vol tanden.
const Plein := preload("res://verhaal/plein.gd")
const TOUW := Vector2(79, 134)           ## hier verspringt het touw: in haar versie is het door, en echt loopt het door tot de grond
const BEK := Vector2(112, 240)
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_vel, _tanden, _zoeken, _verzweeg, _bever]
	var van := r.vanaf(delen.size())
	await r.begin("praatplein", {}, func() -> void:
		Plein.zet(r, 24.0, ["geit", "bever", "reiger"])
		for m: Array in [["meeuw1", 210, 226, 3], ["meeuw2", 240, 222, 3], ["meeuw3", 28, 318, 0]]: r.echt.zet_dier(m[0], "meeuw", r.px(m[1], m[2]), m[3])

		r.echt.zet_ding("touw_eind", "klopt", "touw_eind", Vector2(200, 284), 2310)
		r.echt.zet_ding("rol", "klopt", "rol", Vector2(140, 290), 2320)
		r.echt.zet_dier("nachtegaal", "nachtegaal", r.px(53, 98), 0, "slaapt")
		r.echt.dier("nachtegaal").zet_schaduw(false)
		r.houding("geit", "kauwt")
		r.zet_haak(Plein.VOOR)
		_vondsten())
	if van == 1 or van == 2: await r.leg_versie("geit")
	await r.speel_delen(delen, van)
	await r.klaar()

func _vondsten() -> void:
	r.vak("cafe", Rect2(6, 166, 76, 40))
	r.vondst("touw", func() -> void:
		r.hoor("zwiep", -6.0)
		for i in 10:
			if r.op_plek(): r.echt.schuif("touw", Vector2(0, sin(i / 9.0 * PI) * 7.0))
			await r.pauze(0.035)
		if r.op_plek(): r.echt.schuif("touw", Vector2.ZERO)
		r.hoor("plof", -2.0)
		await r.zeg("bof"))
	r.vondst("nachtegaal", func() -> void:
		r.houding("nachtegaal", "zingt")
		for n in 4:
			r.hoor("noot_%d" % (1 + n % 2), -6.0)
			r.echt.deel.strooi("noot", Vector2(44, 52), 1, 4.0)
			await r.pauze(0.28)
		r.houding("nachtegaal", "slaapt")
		await r.zeg("de_dichter_slaapt_overdag"))
	r.vondst("cafe", func() -> void:                            # hier komt haar touw vandaan: wie kijkt, weet het al
		var k := _raam()
		r.doe("geit", "schrik", 700)
		await r.pauze(0.9)
		await r.zeg("geit_niet_kijken")
		await r.pauze(0.5)
		if is_instance_valid(k): k.sluit())

## Door het raam van het cafe: het touw langs het plafond is door, en de helft van wat eraan hing ligt op de bar.
func _raam() -> Kijkje:
	var k := Kijkje.maak("geitcafe", func(t: Toneel) -> void:
		for d: String in ["taart", "mond_vol_tanden"]: t.toon(d, false)
		t.beeld("touw", "touw#1"))
	k.tot = r.zaak.vlak.end.y
	r.zaak.boven.add_child(k)
	return k

# ------------------------------------------------------------------ 1 het vel

func _vel() -> void:
	r.stap("vel")
	await r.pauze(0.6)
	if not r.op_plek(): return
	r.echt.zet_ding("vel_geit", "klopt", "vel_hap", Vector2(184, 318), 2420)
	r.echt.dier("geit").zet_wolk(true)
	r.hoor("schuif")
	await r.haak_naar(Vector2(146, 334))
	r.wijs("vel_geit")
	await r.tik(["vel_geit", "geit"], ["hint_tik_er_een_aan"])
	if r.gestopt: return
	r.echt.dier("geit").zet_wolk(false)
	r.echt.weg_ding("vel_geit")
	await r.in_versie("geit")

# ------------------------------------------------------------------ 2 mond vol tanden

func _tanden() -> void:
	r.stap("tanden")
	if r.gestopt: return
	await r.pauze(0.5)
	r.haak_naar(Vector2(74, 262))
	r.doek.kijk_op(Vector2(112, 236), 2.0, 0.5, 0.5)
	r.doe("haak", "schrik", 900)
	r.hoor("boing", -6.0)
	await r.pauze(0.5)
	await r.zeg("kijk_die_bek")
	await r.doek.kijk_op()

# ------------------------------------------------------------------ 3 en 4 vegen, en de zin die niet kan

func _zoeken() -> void:
	r.stap("zoeken")
	await r.zoek("geit", {"bij": ["touw", "touw_kapot", "geit_papier", "tanden", "touw_eind2"], "doel": "touw_kapot", "kijk": {"touw": TOUW, "touw_kapot": TOUW, "touw_eind2": BEK, "tanden": BEK, "geit_papier": BEK},
		"hints": ["hint_kijk_naar_de_toren", func() -> void:
			for i in 30:                                        # het touw wiebelt, aan allebei de kanten: hier kort, daar lang
				if not r.op_plek(): return
				var w := Vector2(sin(i * 0.7) * 2.5, 0)
				r.echt.schuif("touw", w)
				r.versie.schuif("touw_kapot", w)
				await r.pauze(0.045)
			await r.zeg("dat_kan_niet_allebei")],
		"stroken_hints": ["hint_lees_wat_zij_zegt", [4, 5, 6]]})

# ------------------------------------------------------------------ 5 wat ze verzweeg

## Geit draait zich om, met het eind touw in haar bek.
func _geit_kijkt(kant: int) -> void:
	if not r.op_plek() or r.echt.dier("geit") == null: return
	r.echt.dier("geit").draai(kant)
	if not r.echt.dingen.has("touw_eind"): return
	var s: Sprite2D = r.echt.dingen["touw_eind"]["s"]
	s.visible = kant in [0, 3]
	s.scale.x = -1.0 if kant == 3 else 1.0
	s.position = Vector2(148 if kant == 3 else 200, 284)

func _verzweeg() -> void:
	if r.gestopt: return
	r.stap("verzweeg")
	r.wijs("touw")
	await r.haak_naar(Vector2(140, 330))
	_geit_kijkt(3)
	r.houding("geit", "sip")
	await r.pauze(0.7)
	await r.zeg("geit_goed_dan")
	_geit_kijkt(2)
	await r.zeg("geit_ik_hou_van_taart")
	_geit_kijkt(3)
	await r.zeg("en_dat_touw")
	await r.zeg("geit_uit_mijn_eigen_cafe")
	if not r.op_plek(): return
	var k := _raam()                                           # in het cafe valt alles van het plafond wat aan de rest van het touw hing
	await r.pauze(0.6)
	for i in 8:
		if not r.op_plek() or not is_instance_valid(k): break
		if i % 2 == 0: r.hoor(["plof", "ting", "bord_neer", "belletje"][i / 2], [0.0, -4.0, -2.0, -5.0][i / 2])
		k.toneel.schuif("touw", Vector2(0, i * i * 3.0))
		k.toneel.deel.strooi("stof", Vector2(40 + (i * 67) % 200, 120 + i * 9), 5, 14.0)
		await r.pauze(0.07)
	if r.op_plek() and is_instance_valid(k):
		r.hoor("plof", 2.0)
		k.toneel.toon("touw", false)
		k.toneel.deel.strooi("stof", Vector2(130, 190), 16, 90.0)
	await r.pauze(1.1)
	if is_instance_valid(k): k.sluit()
	if not r.op_plek(): return
	for id: String in ["meeuw1", "meeuw2", "meeuw3", "bever", "reiger"]: r.doe(id, "schrik", 700)
	await r.pauze(0.9)
	r.haak_naar(Vector2(100, 268))
	r.wijs("cafe")
	await r.zeg("geen_touw_aan_vast_te_knopen")
	if r.op_plek(): r.zaak.bakje.wiebel = 1.0
	await r.zeg("een_leugen_is_ook_bewijs")
	# 6  Geit gaat bij de taart staan, en likt aan de stolp
	if not r.op_plek(): return
	r.echt.weg_ding("touw_eind")
	r.houding("geit", "")
	await r.echt.loop("geit", [r.px(128, 282), r.px(92, 244)])
	if not r.op_plek(): return
	r.echt.dier("geit").draai(2)
	r.houding("geit", "kauwt")
	r.hoor("hap", -10.0)

# ------------------------------------------------------------------ het haakje

func _bever() -> void:
	if r.gestopt: return
	r.stap("bever")
	r.echt.weg_ding("rol")
	await r.echt.loop("bever", r.px(166, 300))
	if not r.op_plek(): return
	r.hoor("vel_over", -4.0)
	var s := r.echt.zet_ding("tekening", "klopt", "tekening", Vector2(112, 306), 2330)
	if s != null and not Hoofd.rust:
		s.scale = Vector2(0.1, 1.0)
		var t := r.create_tween()
		t.tween_property(s, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	r.doek.kijk_op(Vector2(150, 276), 1.6, 0.52, 0.8)
	r.houding("bever", "tikt")
	await r.zeg(["bever_ik_ben_boven_geweest", "dat_wil_ik_zien"])
	await r.pauze(0.6)
