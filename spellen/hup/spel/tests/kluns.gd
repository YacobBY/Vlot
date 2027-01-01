# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/speel.gd"
## Een onhandig kind: het trekt wild en met twee vingers aan de bollen, tikt overal, en doet dan pas het goede. Kijkt of er niets omvalt, niets zoekraakt buiten beeld, en of het verhaal daarna gewoon verder kan.
##   godot --headless --path spel --script res://tests/kluns.gd -- <hoofdstuk> [vanaf] [s]
var vingers := {}                       ## vinger -> [waar, waarheen, s]
var wild := 0.0
var bij := ""
var buiten := 0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	nr = int(a[0]) if not a.is_empty() else 1
	root.size = Vector2i(360, 640)
	seed(int(a[3]) if a.size() > 3 else 5)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://kluns_%d.json" % nr
	staat.begin_opnieuw()
	load("res://hoofd.gd").set("vlug", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	root.get_node("Brug").set_meta("vanaf", a[1] if a.size() > 1 else "")
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var duur := float(a[2]) if a.size() > 2 else 40.0
	var was := Time.get_ticks_msec()
	while Time.get_ticks_msec() - begin < duur * 1000.0:
		await process_frame
		var dt := (Time.get_ticks_msec() - was) / 1000.0
		was = Time.get_ticks_msec()
		var r: Node = h.regie
		if r == null or not is_instance_valid(r): break
		geplakt = r.geplakt
		if r.wereld == null or not is_instance_valid(r.wereld): continue
		_wild(r, dt)
		if staat.is_uit(nr): break
	print("GEPLAKT ", geplakt, " buiten beeld: ", buiten)
	var r2: Node = h.regie
	print("UIT" if staat.is_uit(nr) else "TIJD OM bij %s" % (r2.stand() if is_instance_valid(r2) else "niets"))
	quit()

func _wild(r: Node, dt: float) -> void:
	var h: Control = r.harm
	var w: Dictionary = r._wacht
	var nu := "%s:%s" % [r._stap, w["wat"]]
	if nu != bij:
		bij = nu
		wild = 0.0
	wild += dt
	if randf() < dt * 0.6: r.wereld.tik(Vector2(randf() * 360.0, randf() * 640.0))      # en overal tikken
	if h == null or not h.visible or h.bollen.is_empty(): 
		if w["soort"] == "tik" and randf() < dt * 1.5: r._op_tik(w["wat"])
		return
	for b in h.bollen: if not h.bezig and (b.p.x < 2.0 or b.p.x > 268.0 or b.p.y < 2.0 or b.p.y > h._vel.size.y): buiten += 1
	if w["soort"] == "plak" and wild > 7.0:                    # genoeg gekliederd: nu het goede
		for v: int in vingers.keys(): h.laat(v)
		vingers.clear()
		return _kind(r)
	if w["soort"] == "tik":
		if randf() < dt: r._op_tik(w["wat"])
	for v: int in [-1, 0]:
		if vingers.has(v):
			var q: Array = vingers[v]
			q[2] -= dt
			q[0] = (q[0] as Vector2).move_toward(q[1], q[3] * dt)
			h.sleep(q[0], v)
			if q[2] <= 0.0:
				h.laat(v)
				vingers.erase(v)
		elif randf() < dt * 3.0:
			var b = h.bollen.pick_random()
			var naar := Vector2(randf() * 270.0, randf() * 400.0) if w["soort"] != "trek" else Vector2(270.0 if b.p.x > 135.0 else 0.0, b.p.y)
			vingers[v] = [b.p, naar, randf_range(0.2, 1.4), randf_range(60.0, 700.0)]
			h.pak(b.p, v)
