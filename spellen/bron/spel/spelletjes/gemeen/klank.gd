# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De eigen geluidjes van de spelletjes (spelletjes/geluid/, gemaakt door gereedschap/kunst/spelletjes/geluid.py); bestaat het niet, dan het gewone geluid met die naam.
static func speel(naam: String, db := 0.0, toon := 0) -> void:
	var pad := "res://spelletjes/geluid/%s.ogg" % naam
	if not ResourceLoader.exists(pad):
		if Geluid.bestaat(naam): Geluid.toon(naam, toon, db)
		return
	var s: Node = Geluid.get_node_or_null("spelletjes")
	if s == null:
		s = Node.new()
		s.name = "spelletjes"
		Geluid.add_child(s)
		for i in 5: 
			var q := AudioStreamPlayer.new()
			if AudioServer.get_bus_index("rest") >= 0: q.bus = "rest"
			s.add_child(q)
	for q: AudioStreamPlayer in s.get_children():
		if q.playing: continue
		q.stream = load(pad)
		q.volume_db = db
		q.pitch_scale = pow(2.0, toon / 12.0) * (randf_range(0.97, 1.04) if toon == 0 else 1.0)
		q.play()
		return
