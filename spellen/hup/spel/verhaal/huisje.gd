# SPDX-License-Identifier: GPL-3.0-or-later
class_name Huisje
extends RefCounted
## Verhaal 2: er woont iemand in Krul. Wat er uit zijn huisje steekt, wat eruit komt, en hoe het bromt (verhalen/uitgeschreven/hup-2.md; waar alles staat: productie/gaten-hup.md).
##   h.brom(2)            het huisje zegt mmm, en trilt          h.klop()                 een klop erop
##   h.steek("mat")       onder de rand zwaait een hoekje mat     h.weg("mat")             en het is weer weg
##   h.leg("muts", px)    de muts ligt op het weggetje            h.floep("mat")           alles wat eruit floept of erin schiet
const STEEKT := {                        ## naam -> [waar het zit vanaf zijn voet (Krul kijkt naar rechts), de platen in hup_spul2, ms per plaat]
	"mat": [Vector2(-18, -12), ["uit_mat#0", "uit_mat#1", "uit_mat#2", "uit_mat#1"], 170],
	"punt": [Vector2(-10, -4), ["uit_muts#0", "uit_muts#1"], 260],
	"muts": [Vector2(-10, -4), ["uit_muts#2"], 400],
	"mand": [Vector2(-12, -2), ["uit_mand"], 400],
	"maan": [Vector2(-14, -22), ["uit_maan#0", "uit_maan#1"], 300],
	"zon": [Vector2(-14, -22), ["uit_zon#0", "uit_zon#1"], 300]}
var r: Regie
var steekt := {}                         ## naam -> Sprite2D
var ligt := {}

func _init(regie: Regie) -> void: r = regie

## Waar het gat van zijn huisje is, op de laag van de bollen: daar komen ze vandaan als ze van binnen komen.
func gat() -> Vector2:
	var d := r.dier("krul")
	return r.op_laag(d.voet() + Vector2(-12, -10)) if d != null else Vector2(60, 200)

func klop() -> void:
	r.hoor("klop_huisje", 2.0)
	tril(0.5)

## Mmm. Kort en een beetje boos: iemand wacht. 1 = zacht, 2 = ongeduldig, 3 = nu is het genoeg geweest.
func brom(hoe := 1) -> void:
	if r.gestopt: return
	tril(1.0 + hoe * 0.4)
	await r._klink("nl/mier_mmm%d" % hoe)

func tril(hard := 1.0) -> void:
	var d := r.dier("krul")
	if d == null or Hoofd.rust: return
	var l: Sprite2D = d.lijf()
	l.create_tween().tween_method(func(g: float) -> void: l.rotation = sin(g * 40.0) * 0.045 * hard * (1.0 - g), 0.0, 1.0, 0.55)

func steek(naam: String) -> void:
	var d := r.dier("krul")
	if d == null or steekt.has(naam): return
	var q: Array = STEEKT[naam]
	var s := Regie.beeld("hup_spul2", q[1][0])
	s.position = q[0]
	s.z_index = -1                                            # onder hem, aan de achterkant van zijn huisje
	d.add_child(s)
	steekt[naam] = s
	if Hoofd.rust: return
	s.scale = Vector2(0.2, 0.2)
	s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if (q[1] as Array).size() < 2: return
	var t := s.create_tween().set_loops()
	for p: String in q[1]:
		t.tween_callback(Regie.wissel.bind(s, "hup_spul2", p))
		t.tween_interval(q[2] / 1000.0)

func weg(naam: String) -> void:
	if steekt.has(naam) and is_instance_valid(steekt[naam]): steekt[naam].queue_free()
	steekt.erase(naam)

func floep(db := 0.0) -> void:
	r.hoor("plop_los", db)
	r.hoor("zwiep", db - 8.0)
	tril(0.8)

## Een ding uit een plek, los neergelegd: mat, muts, mand en papieren maan zijn net zo groot als Krul, en dat is de grap.
static func ding(plek: String, naam: String) -> Sprite2D:
	var q := Platen.ding(plek, naam)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	return s

func leg(naam: String, waar: Vector2, van := Vector2.INF) -> Sprite2D:
	if not r.op_plek(): return null
	var s := ding("slakkenhuis", naam + "#0")
	s.position = waar
	s.z_index = r.wereld.laag(waar)
	r.wereld.toneel().add_child(s)
	ligt[naam] = s
	if van == Vector2.INF or Hoofd.rust: return s
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void:
		s.position = van.lerp(waar, g) - Vector2(0, sin(g * PI) * 26.0)
		s.scale = Vector2.ONE * (0.3 + 0.7 * g), 0.0, 1.0, 0.45)
	t.tween_callback(func() -> void:
		r.hoor("plof", -2.0)
		if r.op_plek(): r.wereld.deeltjes().strooi("stof", waar, 7, 16.0))
	return s

## Met een ruk weer naar binnen.
func trek_in(naam: String) -> void:
	var s: Sprite2D = ligt.get(naam)
	ligt.erase(naam)
	if s == null or not is_instance_valid(s): return
	floep()
	var d := r.dier("krul")
	if Hoofd.rust or d == null:
		s.queue_free()
		return
	var t := s.create_tween()
	t.tween_property(s, "position", d.voet() + Vector2(-14, -6), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(s, "scale", Vector2(0.15, 0.15), 0.22)
	t.tween_callback(s.queue_free)
	await r.pauze(0.3)
