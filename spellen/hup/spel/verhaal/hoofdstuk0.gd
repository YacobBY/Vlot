# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Los spelen met de bollen, zonder verhaal: Krul zegt een woord, het kind plakt het, en het ding valt in het gras. Eend wil ook en draait het om: kat is dan tak. Wat erin zit blijft liggen, en zegt zijn naam als je het aantikt.
## Het gaat door tot het kind op het huisje tikt. Een tik op Krul, en hij zegt iets anders.
## En het geheim uit verhalen/2-hup.md: plak p · o · p. Eend draait het om. Het is nog steeds pop, en Eend snapt er niets van.
const EERST := [["k", "a", "t"], ["b", "oo", "m"], ["p", "o", "p"]]      ## zo begint het altijd
const DAARNA := [["l", "i", "p"], ["s", "o", "k"], ["b", "u", "s"], ["p", "o", "t"], ["t", "a", "s"], ["v", "o", "s"], ["m", "aa", "n"], ["z", "a", "k"], ["j", "a", "s"], ["b", "oo", "t"], ["m", "a", "t"], ["p", "e", "t"], ["b", "o", "s"], ["p", "a", "n"], ["p", "e", "n"], ["s", "oe", "p"], ["d", "a", "s"]]
const KRUL := Vector2(42, 312)
const EEND := Vector2(170, 284)
const PLEKKEN := [Vector2(98, 322), Vector2(144, 334), Vector2(190, 322), Vector2(236, 334), Vector2(74, 346), Vector2(212, 350)]
const ANDERS: Array[String] = ["tak", "nap", "poes", "pil", "top", "naam"]      ## wat het achterstevoren ook is, en niet in de rijen hierboven staat
var r: Regie
var ligt: Array[Control] = []
var nr := 0
var volgende := false

func speel(regie: Regie) -> void:
	r = regie
	Weggetje.klaar()
	await r.begin("beekweg", {}, _zet_klaar)
	var rij: Array = EERST.duplicate()
	var rest: Array = DAARNA.duplicate()
	rest.shuffle()
	rij.append_array(rest)
	var i := int(Brug.uit_adres("vanaf"))
	while not r.gestopt:
		await _een_woord(rij[i % rij.size()], i % 4 == 3)
		i += 1

func _zet_klaar() -> void:
	for d: String in ["plas", "spoor"]: r.wereld.toon_ding(d, false)
	r.zet("krul", KRUL, 0)
	r.zet("eend", EEND, 3)
	r.bij_tik = func(id: String) -> void:
		if Weggetje.tik(r, id): return
		if id == "krul" and r._wacht["soort"] == "plak" and not r.harm.bezig: volgende = true
		elif id == "eend": r.hoor("kwak", -5.0)

func _een_woord(klanken: Array, van_haas := false) -> void:
	r.stap("woord%d" % nr)
	nr += 1
	volgende = false
	var goed := "".join(PackedStringArray(klanken))
	r.wil(goed if goed != "maan" else "volle_maan", "haas" if van_haas else "krul")
	if van_haas: await _haas_zegt_een_woord(klanken)
	else:
		r.doe("krul", "praat", 700)
		await r.bollen(klanken)
	var gemaakt := {}
	var eend_hielp := false
	var na_eend := 0                                     # zoveel klonten maakte het kind nog nadat Eend het omdraaide
	r._wacht = {"soort": "plak", "wat": goed}
	var wat := [""]
	var op := func(l: Array) -> void: wat[0] = "".join(PackedStringArray(l))
	r.harm.geplakt.connect(op)
	while not r.gestopt and not volgende and na_eend < 3:
		r._wacht = {"soort": "plak", "wat": goed}
		await r.met_hints(func() -> bool: return wat[0] != "" or volgende, [func() -> void: volgende = true] if eend_hielp else [r.doe_voor if nr == 1 and gemaakt.is_empty() else r.hint_handje, r.hint_handje, r.hint_klanken], 1.0 if nr == 1 and not eend_hielp else 3.5)
		if volgende: break
		var w: String = wat[0]
		wat[0] = ""
		r.geplakt.append(w)
		if eend_hielp:                                       # er is hier niets nieuws meer te maken: na twee keer zegt Krul iets anders (een kind dat blijft schuiven wacht daar niet op)
			na_eend += 1
		if not _is_iets(w, goed):
			if eend_hielp:                                   # Eend maakte er iets van dat niet bestaat: dat vindt ze prachtig
				r.hoor("kwak", -2.0)
				r.doe("eend", "juich", 900)
				await r.pauze(0.9)
			await r._onzin(w)
			if is_instance_valid(r.harm): r.harm.slot = false      # ze hangen weer zoals Krul het zei: het kind mag verder
			continue
		if w == goed: r.wil("")
		if not gemaakt.has(w) or w == "pop": await _valt(w)
		gemaakt[w] = true
		if eend_hielp: continue
		await r.pauze(0.6)
		if r.harm.bollen.any(func(b: Variant) -> bool: return b.vinger > -2) or not r.harm.vol(): continue      # het kind is zelf al bezig
		eend_hielp = true
		await _eend_draait()
		if w == "pop":                                      # het is nog steeds pop
			await r.pauze(0.5)
			r.doe("eend", "schrik", 900)
			await r.pauze(1.0)
			r.doe("eend", "kijk", 1400)
			r.hoor("kwak", -6.0)
			await r.pauze(1.2)
	r.wil("")
	if r.harm.geplakt.is_connected(op): r.harm.geplakt.disconnect(op)
	r._wacht = {"soort": "", "wat": ""}
	await r.harm.weg()
	await r.pauze(0.4)

## Haas is al voorbij. Zijn woord hangt er nog, dichtgeknepen en veel te vlug: trek het open en je hoort de stukjes, s - o - k. Daarna kun je ze weer plakken.
func _haas_zegt_een_woord(klanken: Array) -> void:
	r._wacht = {"soort": "trek", "wat": "".join(PackedStringArray(klanken))}
	var mond := await r._zoef(336.0, true, true)
	r.harm.balg_hoog = 1.35
	r.harm.traag = 1.0
	r.harm.kleeft = false
	r.harm.show()
	if r.harm.klinkt.is_connected(r._krul_mee): r.harm.klinkt.disconnect(r._krul_mee)
	await r.harm.zet_dicht(klanken, mond)
	var los := [false]
	var af := func() -> void: los[0] = true
	r.harm.open.connect(af)
	await r.met_hints(func() -> bool: return los[0], [r.hint_handje, r.hint_klanken], 3.5)
	r.harm.open.disconnect(af)
	r.geplakt.append("open:" + r._wacht["wat"])
	r.harm.kleeft = true
	r.harm.hoogte = 1.0
	if not r.harm.klinkt.is_connected(r._krul_mee): r.harm.klinkt.connect(r._krul_mee)

func _is_iets(w: String, goed: String) -> bool: return w == goed or w in ANDERS or Plaatje.is_er(w)

func _eend_draait() -> void:
	r.harm.slot = true
	await r.spring("eend", Vector2(138, 276), 30.0)
	if r.dier("eend") != null: r.dier("eend").opdracht("spring")
	r.hoor("kwak", -4.0)
	await r.harm.draai_om()
	r.harm.slot = false
	await r.spring("eend", EEND, 22.0)

## Het ding valt uit de klont in het gras, en blijft liggen. Zijn er al zes, dan maakt het oudste plaats.
func _valt(w: String) -> void:
	var naar: Vector2 = PLEKKEN[ligt.size() % PLEKKEN.size()]
	if ligt.size() >= PLEKKEN.size():
		var oud: Control = ligt.pop_front()
		if is_instance_valid(oud):
			naar = oud.get_meta("px")
			oud.queue_free()
	var t := Plaatje.tex(w)
	var v := Control.new()
	var k: float = r.wereld.maat()
	v.name = "ding_" + w
	v.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.size = t.get_size() * k
	v.pivot_offset = v.size * Vector2(0.5, 1.0)
	v.set_meta("px", naar)
	v.draw.connect(func() -> void: v.draw_texture_rect(t, Rect2(Vector2.ZERO, v.size), false))
	v.gui_input.connect(func(e: InputEvent) -> void:
		if Scherm.is_tik(e): _hopt(v, w))
	r._laag.add_child(v)
	r._laag.move_child(v, 0)
	ligt.append(v)
	r.hoor("poef", -5.0)
	var doel: Vector2 = r.wereld.op_scherm(naar) - v.pivot_offset
	v.position = doel
	if Hoofd.rust: return
	var van: Vector2 = r.harm.op_scherm(r.harm._midden(r.harm.bollen)) - v.pivot_offset + Vector2(0, v.size.y * 0.5)
	r.harm._spetter(r.harm._midden(r.harm.bollen), 12, Color("fff0a8"), Color.WHITE, 1.4)
	var tw := v.create_tween()
	tw.tween_method(func(g: float) -> void:
		v.position = Vector2(lerpf(van.x, doel.x, g), lerpf(van.y, doel.y, g * g) - sin(g * PI) * 40.0 * k)
		v.scale = Vector2.ONE * minf(1.0, 0.3 + g * 1.6), 0.0, 1.0, 0.62)
	await tw.finished
	if not r.op_plek(): return
	r.hoor("plof", -4.0)
	r.wereld.deeltjes().strooi("stof", naar, 8, 14.0)
	_hopt(v, "")

func _hopt(v: Control, w: String) -> void:
	if w != "" and ResourceLoader.exists("res://stem/woord/%s.ogg" % w) and not r.harm.praat(): Geluid.stem("woord/" + w)
	if Hoofd.rust: return
	var t := v.create_tween()
	t.tween_property(v, "scale", Vector2(1.14, 0.82), 0.07)
	t.tween_property(v, "scale", Vector2(0.94, 1.12), 0.1)
	t.tween_property(v, "scale", Vector2.ONE, 0.12)
