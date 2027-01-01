# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De plaatjes van de spelletjes: een .png met een .json ernaast, gemaakt door gereedschap/kunst/spelletjes/*.py.
##   Vel.plaat("machine/beeld", "sok/rood/2")                een Platen.Plaat: .tex, .schuif, .maat()
##   Vel.teken(doek, "machine/beeld", "ster", plek)          tekent hem met zijn punt op die plek; kan groter, gekeerd of gekleurd
static var _vellen := {}

static func _vel(vel: String) -> Dictionary:
	if not _vellen.has(vel):
		var pad := "res://spelletjes/" + vel
		_vellen[vel] = {"tex": load(pad + ".png"), "platen": JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"]}
	return _vellen[vel]

static func heeft(vel: String, naam: String) -> bool: return _vel(vel)["platen"].has(naam)
static func namen(vel: String) -> Array: return _vel(vel)["platen"].keys()

static func plaat(vel: String, naam: String) -> Platen.Plaat:
	var v := _vel(vel)
	if not v["platen"].has(naam):
		push_warning("Vel: '%s' staat niet in %s" % [naam, vel])
		return null
	var q: Variant = v["platen"][naam]
	if q is Platen.Plaat: return q
	var p := Platen.Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = v["tex"]
	p.tex.region = Rect2(q["x"], q["y"], q["b"], q["h"])
	p.tex.filter_clip = true
	p.schuif = Vector2(q["dx"], q["dy"])
	v["platen"][naam] = p
	return p

static func teken(doek: CanvasItem, vel: String, naam: String, waar: Vector2, maat := Vector2.ONE, kleur := Color.WHITE) -> void:
	var p := plaat(vel, naam)
	if p == null: return
	var b := p.maat()
	if maat.x < 0.0:                         # gekeerd: teken_rect met een negatieve breedte spiegelt
		doek.draw_texture_rect(p.tex, Rect2(waar + Vector2((-p.schuif.x - b.x) * absf(maat.x), p.schuif.y * maat.y), Vector2(-b.x * absf(maat.x), b.y * maat.y)), false, kleur)
	else: doek.draw_texture_rect(p.tex, Rect2(waar + p.schuif * maat, b * maat), false, kleur)
