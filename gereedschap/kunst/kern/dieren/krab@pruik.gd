# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krab.gd"
## Krab met een pruik op uit zijn eigen zaak: een roze toren van krullen, met bovenop een zeilbootje. Het is pruik1 van de plank in `plekken/kapper`. De toren zwiept mee met wat hij doet, en van schrik springt hij los.
const KRUL := Color("#DB9AB6")
const KRUL_D := Color("#B2718F")
const KRUL_L := Color("#EEC2D2")
const ROMP := Color("#5E93C4")
const ZEIL := Color("#FFFDF6")
const MAST := Color("#8A5F48")

## [hoe ver de toren opzij zwiept, hoe ver naar voren, hoeveel hij losraakt]
const ZWIEP := {"kijk": [-0.10, 0.0, 0.0], "praatA": [0.03, -0.03, 0.0], "praatB": [-0.02, 0.02, 0.0], "blijA": [0.12, 0.0, 0.0], "blijB": [-0.12, 0.0, 0.3], "juichA": [0.06, -0.06, 2.2], "juichB": [-0.06, 0.03, 0.0], "schrikA": [0.10, -0.08, 4.6], "schrikB": [-0.08, 0.05, 0.8],
	"sip": [0.16, 0.14, 0.0], "wijs": [-0.06, 0.0, 0.0], "wuifA": [0.07, 0.0, 0.0], "wuifB": [-0.05, 0.0, 0.0], "loopA": [0.14, 0.0, 0.0], "loopM": [0.0, 0.0, 0.5], "loopB": [-0.14, 0.0, 0.0], "slaaptA": [0.22, 0.10, 0.0], "slaaptB": [0.20, 0.08, 0.3],
	"kniptA": [0.05, 0.0, 0.0], "kniptB": [-0.05, 0.0, 0.0], "hap1": [0.03, 0.05, 0.0], "hap2": [-0.03, 0.05, 0.0], "poetstA": [0.05, 0.0, 0.0], "poetstB": [-0.05, 0.0, 0.0]}

var _naam := "rust"

func _begin(naam: String) -> Dictionary:
	_naam = naam
	return super(naam)

func _op_kop(t: Transform3D) -> void:
	var z: Array = ZWIEP.get(_naam, [0.0, 0.0, 0.0])
	var kant := 1.0 if not achter else -1.0
	var voet := Vector3(-1.4, 12.6 + float(z[2]), 0)
	# vier lagen krullen, elke laag smaller, en elke laag zwiept wat verder
	for laag in 4:
		var hoek := float(z[0]) * (0.5 + laag * 0.5) * kant
		_T = t * Transform3D(Basis(Vector3.RIGHT, hoek) * Basis(Vector3.BACK, -float(z[1]) * (0.5 + laag * 0.5)), voet)
		var y := laag * 3.5
		var r: float = [5.0, 4.0, 3.0, 1.9][laag]
		var n: int = [9, 8, 6, 5][laag]
		_bol(Vector3(0, y, 0), Vector3(r * 0.95, 2.4, r * 1.15), KRUL_D, "toren", 1.0)
		for i in n:
			var a := TAU * (i + 0.5 * (laag % 2)) / n + 0.3
			var m := Vector3(cos(a) * r, y + sin(i * 2.1 + laag) * 0.35, sin(a) * r * 1.2)
			_bol(m, Vector3.ONE * (1.95 - laag * 0.14), KRUL, "krul%d_%d" % [laag, i % 3])
			_kleur(m + Vector3(cos(a), 0.15, sin(a)) * 1.5, Vector3.ONE * 0.72, KRUL_D, "krul%d_%d" % [laag, i % 3])
			_kleur(m + Vector3(cos(a) * 0.6, 1.5, sin(a) * 0.6), Vector3(1.1, 0.7, 1.1), KRUL_L, "krul%d_%d" % [laag, i % 3])
	_wijs("boot", Vector3(0, 13.0, 0))
	_T = t

# ------------------------------------------------------------------------------ het bootje, in losse pixels, met een eigen lijntje eromheen

const BOOT := ["......m......", "......mw.....", "....s.mww....", "...ss.mwwv...", "..sss.mwwwv..", ".ssss.mwwwwv.", "......m......", "bbbbbbbbbbbbb", ".bwwwwwwwwwb.", "..BBBBBBBBB..", "...BBBBBBB..."]

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	const R := 18
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var K := {"m": MAST, "w": ZEIL, "v": Color("#D6E2EE"), "s": Color("#F2E3D4"), "b": ROMP, "B": ROMP.darkened(0.20)}
	var q := _naar(_punt["boot"], zicht)
	var m := Vector2i(floori(-q.x if spiegel else q.x) - pl.dx + R, floori(q.y) - pl.dy + R)
	var vol := {}
	for j in BOOT.size():
		for i in (BOOT[j] as String).length():
			if BOOT[j][i] == ".": continue
			var px := m + Vector2i((i - 6) * (-1 if spiegel else 1), j - 9)
			vol[px] = K[BOOT[j][i]]
	for px: Vector2i in vol:
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not vol.has(px + o) and Rect2i(Vector2i.ZERO, img.get_size()).has_point(px + o): img.set_pixelv(px + o, Color((vol[px] as Color) * 0.58, 1.0))
	for px: Vector2i in vol: if Rect2i(Vector2i.ZERO, img.get_size()).has_point(px): img.set_pixelv(px, vol[px])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)
