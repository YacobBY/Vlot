# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Doen de bollen wat een kindervinger verwacht?   godot --headless --path spel --script res://tests/bollen.gd
## Langzaam ertegenaan = kleven · aan een eind rondtrekken = omdraaien · recht naar buiten = los · vlug erlangs = niet kleven, wel een andere volgorde · een tikje = alleen zijn eigen klank · Haas met een en met twee vingers
var h: Control
var klonk: Array = []
var geplakt: Array = []
var open_ := 0
var mis := 0
func _initialize() -> void:
	await process_frame
	h = load("res://ui/harmonica.gd").new()
	h.size = Vector2(360, 480)
	root.add_child(h)
	h.leg(Rect2(0, 112, 270, 100))
	h.klinkt.connect(func(k: String) -> void: klonk.append(k))
	h.geplakt.connect(func(l: Array) -> void: geplakt.append("".join(PackedStringArray(l))))
	h.open.connect(func() -> void: open_ += 1)

	h.zet(["s", "oe", "p"])
	await wacht(0.2)
	await tikje(2)
	klopt("een tikje zegt alleen zijn eigen klank", klonk == ["p"])
	await schuif(h.bollen[0], h.bollen[1].p - Vector2(38, 0), 0.9)
	await wacht(0.3)
	klopt("langzaam ertegenaan kleeft", h.bollen[0].bij != null and h.bollen[0].bij == h.bollen[1].bij)
	await schuif(h.bollen[2], h.bollen[1].p + Vector2(38, 0), 0.9)
	await klaar()
	klopt("alle drie vast: soep", geplakt == ["soep"])
	var m: Vector2 = h._groepen[0].m
	h.pak(h.bollen[0].p)
	for i in 40:
		h.sleep(m + Vector2.from_angle(PI + i / 39.0 * PI) * 42.0)
		await process_frame
		await wacht(0.012)
	h.laat()
	await klaar()
	klopt("aan een eind rondgetrokken: poes", geplakt == ["soep", "poes"])
	await schuif(h.bollen[0], h.bollen[0].p + Vector2(75, 0), 0.35)
	klopt("recht naar buiten laat los", h.bollen[0].bij == null and h._groepen.size() == 1)

	h.zet(["s", "oe", "p"])
	await wacht(0.2)
	await schuif(h.bollen[0], Vector2(252, 190), 0.22)
	klopt("vlug erlangs kleeft onderweg niet, en de volgorde is anders", h.klanken()[2] == "s" or h.klanken()[1] == "s")

	h.kleeft = false
	h.zet_dicht(["#ik|haas", "#ga|aa", "#naar|aa", "#das|das", "#en|e", "#das|das", "#heeft|ee", "#soep|soep"], Vector2(135, 300))
	await wacht(0.8)
	var stap0: float = h._balg_stap
	await schuif(h.bollen[7], h.bollen[7].p + Vector2(60, 0), 0.5)
	klopt("een ruk aan een kant: hij blijft een stuk open staan", h.balg and h._balg_stap > stap0 + 3.0)
	await wacht(0.9)
	for i in 4: if h.balg: await schuif(h.bollen[0], h.bollen[0].p - Vector2(70, 0), 0.5)
	for i in 4: if h.balg: await schuif(h.bollen[7], h.bollen[7].p + Vector2(70, 0), 0.5)
	klopt("met een vinger om de beurt gaat hij open", not h.balg)
	await klaar(9.0)
	klopt("en dan zijn de woorden te horen geweest", open_ == 1 and klonk.slice(-8) == ["#ik", "#ga", "#naar", "#das", "#en", "#das", "#heeft", "#soep"])
	h.zet_dicht(["#das|das", "#woont|oo", "#daar|aa", "#niet|i"], Vector2(135, 300))
	await wacht(0.8)
	var a: Vector2 = h.bollen[0].p
	var b: Vector2 = h.bollen[3].p
	h.pak(a, 0)
	h.pak(b, 1)
	for i in 50:
		h.sleep(a - Vector2(i * 2.0, 0), 0)
		h.sleep(b + Vector2(i * 2.0, 0), 1)
		await wacht(0.012)
	h.laat(0)
	h.laat(1)
	klopt("met twee vingers tegelijk ook", not h.balg)
	print("BOLLEN ", "GOED" if mis == 0 else "%d MIS" % mis)
	quit(0 if mis == 0 else 1)

func klopt(wat: String, ja: bool) -> void:
	print("goed  " if ja else "MIS   ", wat)
	if not ja:
		mis += 1
		print("      klonk ", klonk.slice(-8), " geplakt ", geplakt, " hangt ", h.klanken())
func wacht(s: float) -> void: await create_timer(s).timeout
func klaar(s := 4.0) -> void:
	await wacht(0.35)
	var t := 0.0
	while (h.bezig or h._heel_bezig) and t < s:
		await wacht(0.05)
		t += 0.05
func tikje(i: int) -> void:
	h.pak(h.bollen[i].p)
	await wacht(0.09)
	h.laat()
	await wacht(0.9)
func schuif(b: Object, naar: Vector2, s: float) -> void:
	var van: Vector2 = b.p
	h.pak(van)
	var n := maxi(3, int(s / 0.014))
	for i in n:
		h.sleep(van.lerp(naar, (i + 1.0) / n))
		await wacht(0.014)
	await wacht(0.06)
	h.laat()
	await wacht(0.1)
