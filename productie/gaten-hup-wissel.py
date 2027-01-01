# Zet in verhaal 1 van Hup de platen van de tekenaar op de plek van de stand-ins:  python3 productie/gaten-hup-wissel.py <map van spel> [--echt]
# Een voorbeeld, geproefd op een kopie van spellen/hup/spel (1 januari 2027, 03:10): hoofdstukje 2 tot en met 5 spelen er zonder fouten mee, zie productie/foto/hup-spel-*.png. De bouwer beslist wat hij overneemt.
# Kopieer eerst kast/beeld/hup_spul.*, hup_weg.*, hup_woord.*, hup_woord2.* en de dieren hup_poes, krul@onder, krul@onder4, krul@pan, krul@panboot, krul@deur, das@pyjama, das@lepel, haas@hoed en haas@water. Zonder --echt doet hij het alleen in een map met "kopie" of "hupgat" in de naam.
import sys, re, os
M = sys.argv[1].rstrip('/')
assert 'hupgat' in os.path.abspath(M) or 'kopie' in M or '--echt' in sys.argv, 'alleen op een kopie, of met --echt'
W = []
def w(f, oud, nieuw, n=1): W.append((f, oud, nieuw, n))

# ---- voor alles
w('kern/regie.gd', '"poes": "poes@speler"}', '"poes": "hup_poes"}')
w('kern/regie.gd', 'func doe(id: String, wat: String, ms := 900)', '''## Een plaat van de tekenaar, met zijn eigen punt: (0, 0) is waar hij staat.
static func beeld(vel: String, naam: String) -> Sprite2D:
	var q := Platen.plaat(vel, naam)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	return s

static func wissel(s: Sprite2D, vel: String, naam: String) -> void:
	var q := Platen.plaat(vel, naam)
	s.texture = q.tex
	s.offset = q.schuif

## Hetzelfde dier op dezelfde plek, maar in iets anders:  r.kleed("krul", "krul@onder")
func kleed(id: String, plaat: String, houding := "") -> Node2D:
	var d := dier(id)
	if d == null or not op_plek(): return null
	return wereld.zet_dier({"id": id, "plaat": plaat, "x": d.voxel.x, "z": d.voxel.y, "kijkt": d.kijkt, "houding": houding})

func doe(id: String, wat: String, ms := 900)''')
w('ui/plaatje.gd', '"poes": "poes@speler"}', '"poes": "hup_poes"}')
w('ui/plaatje.gd', 'VELLEN: Array[String] = ["woorden1"', 'VELLEN: Array[String] = ["hup_woord", "hup_woord2", "woorden1"')

# ---- hoofdstukje 2
h = 'verhaal/hoofdstuk2.gd'
w(h, '''	var p := Sprite2D.new()
	p.texture = Plaatje.tex("pan_hoed")
''', '''	var p := Regie.beeld("dieren", "krul@onder/slaaptA/0")
''')
w(h, 'var naar: Vector2 = k.voet() + Vector2(0, -24)', 'var naar: Vector2 = k.voet()')
w(h, '''	if pan == null or not is_instance_valid(pan):
		pan = Sprite2D.new()
		pan.name = "pan"
		k.add_child(pan)
		pan.position = Vector2(0, -23)
	pan.texture = Plaatje.tex(ogen)
	k.lijf().visible = false
''', '''	k = r.kleed("krul", "krul@onder4" if ogen == "pan_hoed4" else "krul@onder")
	pan = k.lijf()
''')

w(h, '''	var p := _ding("pet", Vector2.ZERO, 0.8)
	p.reparent(r.dier("krul"))
	p.position = Vector2(0, -40)
''', '''	var p := Regie.beeld("hup_spul", "pet")                  # op de bodem van de pan: die ligt nu boven
	r.dier("krul").add_child(p)
	p.position = Platen.anker("dieren", "krul@onder/rust", "bodem", r.dier("krul").kijkt)
''')

# ---- hoofdstukje 3
h = 'verhaal/hoofdstuk3.gd'
w(h, 'const BOOT := Vector2(134, 300)', 'const BOOT := Vector2(160, 212)')
w(h, 'const ZIT := {"haas": Vector2(-32, -19), "eend": Vector2(-8, -17), "poes": Vector2(18, -18), "krul": Vector2(38, -20)}',
     'const ZIT := {"haas": Vector2(-48, -9), "eend": Vector2(42, -11), "poes": Vector2(-18, -6), "krul": Vector2(16, -3)}')
w(h, '''		var s := Sprite2D.new()
		s.name = q[0]
		s.texture = Plaatje.tex(q[0])
		s.centered = false
		s.offset = Vector2(-62, -62)
''', '''		var s := Regie.beeld("hup_spul", "papierboot_achter" if q[0] == "boot_achter" else "papierboot_voor#0")
		s.name = q[0]
''')
w(h, '''	var s := Sprite2D.new()
	s.texture = Plaatje.tex("pan_om")
	s.scale = Vector2(0.6, 0.6)
	s.position = Vector2(-5, -35)
	s.name = "pan"
	if r.dier("krul") != null: r.dier("krul").lijf().add_child(s)
''', '''	r.kleed("krul", "krul@pan")
''')
w(h, '''			var p: Node = d.lijf().get_node_or_null("pan")
			if p != null: p.queue_free()
			var s := Sprite2D.new()
			s.texture = Plaatje.tex("pan")
			s.position = Vector2(4, 0)
			s.z_index = 1
			d.add_child(s)
''', '''			d = r.kleed("krul", "krul@panboot")
			d.zet_schaduw(false)
''')
w(h, '''		d.houding = "drijft" if wie == "eend" else ""
''', '''		if wie == "haas":
			d.position = naar
			d = r.kleed("haas", "haas@water", "trekt")
		d.houding = "drijft" if wie == "eend" else "trekt" if wie == "haas" else ""
''')
w(h, '''	boot.create_tween().tween_property(boot, "rotation", 0.10, 0.8)
''', '''	Regie.wissel(boot.get_node("boot_achter"), "hup_spul", "papierboot_zacht_achter")
	Regie.wissel(boot.get_node("boot_voor"), "hup_spul", "papierboot_zacht_voor#0")
''')

w(h, 'var naar := Vector2(212, 262) if wie == "eend" else Vector2(66, 292) if wie == "haas" else Vector2(206, 276)',
  'var naar := Vector2(174, 264) if wie == "eend" else Vector2(126, 262) if wie == "haas" else Vector2(158, 266)')
w(h, '(van + Vector2(20, -62) * g)', '(van + Vector2(6, -14) * g)')

w(h, '''	_maak_boot()
	if Hoofd.rust: return
	for g: float in [0.35, 0.65, 1.0]:                        # en nog eens, en nog eens
		boot.scale = Vector2(g, g)
		r.hoor("papier")
		r.wereld.deeltjes().strooi("druppel", BOOT, 6, 30.0 * g)
		await r.pauze(0.35)
	r.hoor("plonsje")
''', '''	if Hoofd.rust or r.dier("haas") == null: return _maak_boot()
	var haas := r.dier("haas")                                # een pakje in zijn poot, een strook, een groot vel, een hoed, en dan is het een boot
	haas.draai(0)
	r.doe("haas", "wijs", 1400)
	var p := Regie.beeld("hup_spul", "papier#0")
	p.z_index = r.wereld.laag(haas.voet() + Vector2(0, 8)) + 2
	r.wereld.toneel().add_child(p)
	for n in 4:
		Regie.wissel(p, "hup_spul", "papier#%d" % n)
		p.position = haas.voet() + (Vector2(23, -25) if n == 0 else Vector2(44, 4))
		r.hoor("papier")
		await r.pauze(0.7 if n == 0 else 0.5)
		if not r.op_plek(): return
	p.queue_free()
	_maak_boot()                                              # en hij zet hem op het water
	r.wereld.deeltjes().strooi("druppel", BOOT, 18, 34.0)
	r.hoor("plonsje")
	await r.pauze(0.4)
''')

# ---- hoofdstukje 4: de boot aan een tak rechts, en de maan komt echt achter het huis van Das vandaan
h = 'verhaal/hoofdstuk4.gd'
w(h, '{"id": "natteboot", "vlak": [42, 142, 44, 38], "doet"', '{"id": "natteboot", "vlak": [186, 134, 74, 62], "doet"')
w(h, '''	natte = Sprite2D.new()
	natte.texture = Plaatje.tex("papierboot")
	natte.position = Vector2(64, 163)                         # onder de kruin van de grote boom
	natte.scale = Vector2(0.9, 0.55)
	natte.rotation = 0.5
	natte.draw.connect(func() -> void: natte.draw_line(Vector2(-8, -12), Vector2(-16, -34), Color(0.42, 0.34, 0.3), 1.6))      # aan een takje
	natte.modulate = Color(0.72, 0.76, 0.95)
''', '''	natte = Regie.beeld("hup_weg", "boot_tak#0")
	natte.position = Vector2(270, 140)                        # hij komt rechts het beeld in, boven Haas
''')
w(h, 'strooi("druppel", natte.position + Vector2(9, 16), 1, 1.0)', 'strooi("druppel", natte.position + Vector2(-48, 52), 1, 1.0)')
w(h, 'strooi("druppel", natte.position + Vector2(6, 12), 14, 10.0)', 'strooi("druppel", natte.position + Vector2(-48, 52), 14, 10.0)')
w(h, 'natte.rotation = 0.5 + sin(g * 14.0) * 0.18 * (1.0 - g)', 'natte.rotation = sin(g * 14.0) * 0.06 * (1.0 - g)')
w(h, '''	_hang_boot()
	if van == 0:''', '''	_hang_boot()
	if van <= 3:                                              # nog geen maan: een stuk nachtlucht eroverheen
		lucht = Regie.beeld("hup_weg", "maan_weg")
		lucht.z_index = 1
		r.wereld.toneel().add_child(lucht)
	if van == 0:''')
w(h, 'var natte: Sprite2D\n', 'var natte: Sprite2D\nvar lucht: Sprite2D\nvar maan_op := MAAN\n')
w(h, 'l.append([r.op_laag(MAAN), 30.0 + 560.0 * open_, 1.0])', 'l.append([r.op_laag(maan_op), 30.0 + 560.0 * open_, 1.0])')
w(h, '''	await r.wordt("volle_maan", MAAN)
''', '''	await r.wordt("volle_maan", Vector2(212, 96))
''')
w(h, '''		t.tween_method(func(g: float) -> void: open_ = g, 0.02, 1.0, 2.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await t.finished
''', '''		var m := Regie.beeld("hup_weg", "maan_vol")
		var voor := Regie.beeld("hup_weg", "maan_voor")           # het huis van Das en de heuvel: daar komt ze achter vandaan
		m.z_index = 1
		voor.z_index = 1
		r.wereld.toneel().add_child(m)
		r.wereld.toneel().add_child(voor)
		t.tween_method(func(g: float) -> void:
			maan_op = Vector2(212, 100).lerp(MAAN, g).round()
			m.position = maan_op
			if g > 0.6 and is_instance_valid(voor): voor.queue_free()     # ze is boven het dak: nu mag het spoor tot aan de deur te zien zijn
			open_ = maxf(0.02, g * g), 0.0, 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
''')

# ---- hoofdstukje 5
h = 'verhaal/hoofdstuk5.gd'
w(h, '''	var s := Sprite2D.new()
	s.name = "pan"
	s.texture = Plaatje.tex("pan_om")
	s.scale = Vector2(0.6, 0.6)
	s.position = Vector2(5, -35)
	r.dier("krul").lijf().add_child(s)
''', '''	r.kleed("krul", "krul@deur")
''')
w(h, '''	r.doe("krul", "wuif", 1200)
	await r.pauze(0.9)
	await r.zeg("te_hoog")
''', '''	r.doe("krul", "rek", 1500)
	await r.pauze(1.2)
	await r.zeg("te_hoog")
''')
w(h, '	r.zet("das", STOEP, 0)\n', '	r.zet("das", STOEP, 0)\n	r.kleed("das", "das@pyjama")\n')
w(h, '''	_ding_bij("haas", "papierboot", Vector2(0, -44), 0.7)
	_ding_bij("geit", "sok", Vector2(-20, -16), 0.5)
''', '''	r.kleed("haas", "haas@hoed")
	if r.dier("geit") != null: r.dier("geit").houding = "hapA"
''')
w(h, 'await r.begin("dashuis", {}, func() -> void:', 'await r.begin("dashuis", {"avond": true}, func() -> void:')
w(h, '''		_ding_bij("geit", "sok", Vector2(-20, -16), 0.55)
		_ding_bij("haas", "papierboot", Vector2(0, -46), 0.8)
		_ding_bij("krul", "pan_om", Vector2(-3, -36), 0.7)
''', '''		r.kleed("das", "das@lepel")
		r.kleed("haas", "haas@hoed")
		r.kleed("krul", "krul@pan")
		if r.dier("geit") != null: r.dier("geit").houding = "hapA"
		var raam := Regie.beeld("hup_weg", "raam_nacht#0")
		raam.z_index = 1
		r.wereld.toneel().add_child(raam)
		for id: String in ["geit", "haas", "krul"]: spullen[id] = null
''')
w(h, '''		s.texture = Plaatje.tex("stoel")
		s.centered = false
		s.offset = -s.texture.get_size() * Vector2(0.5, 1.0) + Vector2(0, 8)
''', '''		Regie.wissel(s, "hup_spul", "stoel#1")
		s.centered = false
		r.dier("eend").hoogte = 6.0
		r.dier("eend").zet_neer(r.dier("eend").voxel)
''')
w(h, '''		var s := Sprite2D.new()
		s.texture = Plaatje.tex("soep")
		s.scale = Vector2(0.55, 0.55)
''', '''		var s := Regie.beeld("hup_spul", "kom#1")
''')
w(h, 's.position = r.dier(id).voet() + Vector2(15 if r.dier(id).kijkt == 0 else -15, 2)', 's.position = r.dier(id).voet() + Vector2((30 if id == "krul" else 15) * (1 if r.dier(id).kijkt == 0 else -1), 2)      # bij Krul verder weg, anders staat hij voor zijn neus')

fout = 0
for f, oud, nieuw, n in W:
    p = M + '/' + f; t = open(p).read(); k = t.count(oud)
    if nieuw in t and nieuw and k == 0: print('al   ', f, oud.strip()[:50].replace('\n', ' ')); continue
    if k != n: fout += 1; print('FOUT ', f, k, 'keer:', oud.strip()[:70].replace('\n', ' ')); continue
    open(p, 'w').write(t.replace(oud, nieuw))
print('klaar,', len(W), 'wissels,', fout, 'fout')
