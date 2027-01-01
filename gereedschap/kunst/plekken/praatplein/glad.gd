# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Gladde vormen op het raster van de plek: een gebogen vlak wordt per beeldpunt getekend, met hetzelfde licht als de voxels (van rechts),
## in een paar vlakke tinten met een omlijning. Zo wordt een zeil doek in plaats van een trap van blokjes.
const Art := preload("res://kern/art.gd")
const LICHT := Vector3(0.62, 0.72, -0.30)

## `h(x, z)` is hoe hoog het vlak daar is. `vak`: waar het ligt (x en z), `top`: hoger komt het nergens. `rij`: tinten van licht naar donker.
## `merk(x, y, z)` mag een eigen kleur geven (een touw), of een getal: zoveel trappen donkerder. Voetpunt: (0, 0, 0).
static func hoogteveld(h: Callable, vak: Rect2, top: float, rij: Array, merk = null) -> Art.Plaat:
	var x0 := floori((vak.position.x - vak.end.y) * 2.0) - 2
	var x1 := ceili((vak.end.x - vak.position.y) * 2.0) + 2
	var y0 := floori(vak.position.x + vak.position.y - top * 2.0) - 2
	var y1 := ceili(vak.end.x + vak.end.y) + 2
	var img := Image.create_empty(x1 - x0 + 1, y1 - y0 + 1, false, Image.FORMAT_RGBA8)
	var l := LICHT.normalized()
	for px in range(x0, x1 + 1):
		for py in range(y0, y1 + 1):
			var u := (px + 0.5) / 2.0
			var s := py + 0.5
			var y := top
			var raak := false
			while y >= 0.0:
				var x := (s + 2.0 * y + u) / 2.0
				var z := (s + 2.0 * y - u) / 2.0
				if vak.has_point(Vector2(x, z)) and h.call(x, z) >= y:
					raak = true
					break
				y -= 0.5
			if not raak: continue
			for _k in 3:                                      # nog wat preciezer
				y += 0.16
				var x := (s + 2.0 * y + u) / 2.0
				var z := (s + 2.0 * y - u) / 2.0
				if h.call(x, z) < y:
					y -= 0.16
					break
			var x := (s + 2.0 * y + u) / 2.0
			var z := (s + 2.0 * y - u) / 2.0
			var n := Vector3(h.call(x - 0.7, z) - h.call(x + 0.7, z), 1.4, h.call(x, z - 0.7) - h.call(x, z + 0.7)).normalized()
			var t := 1.0 - (n.dot(l) * 0.5 + 0.5)                # 0 = vol in het licht
			var trap := clampf((t - 0.04) * 1.55, 0.0, 0.999) * rij.size()
			var nr := int(trap)
			if trap - nr > 0.72 and (px + py) % 2 == 0: nr += 1
			var k: Color = rij[clampi(nr, 0, rij.size() - 1)]
			if merk != null:
				var m = merk.call(x, y, z)
				if m is Color: k = (m as Color).darkened(0.07 * clampi(nr - 1, 0, 4))
				elif m is int: k = rij[clampi(nr + m, 0, rij.size() - 1)]
			img.set_pixel(px - x0, py - y0, k)
	return Art.Plaat.new(omlijn(img), x0, y0)

## De omlijning van een plaatje, een pixel eromheen, net als Art.bak() dat doet.
static func omlijn(img: Image) -> Image:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a < 0.5: continue
				img.set_pixel(x, y, Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
				break
	return img

## Een ronde bak van steen, op de pixel precies: `rb` is de straal binnen, `rr` buiten, `hoog` de rand, `nat` hoe hoog het water staat.
## `kleur(deel, x, z, y, licht)` geeft de kleur; deel: "rand" (bovenkant), "buiten", "binnen", "water", "voet". Voetpunt: het midden.
static func bak(rb: float, rr: float, hoog: float, nat: float, kleur: Callable) -> Art.Plaat:
	var n := ceili((rr + 1.0) * 2.9) + 2
	var t := ceili((rr + 1.0) * 1.45) + 2
	var img := Image.create_empty(n * 2 + 1, t * 2 + ceili(hoog * 2.0) + 2, false, Image.FORMAT_RGBA8)
	var dy := t + ceili(hoog * 2.0)
	for px in range(-n, n + 1):
		for py in range(-dy, t + 1):
			var u := (px + 0.5) / 2.0
			var s := py + 0.5
			var y := hoog
			var eerst := true
			while y >= 0.0:
				var q := Vector2((s + 2.0 * y + u) / 2.0, (s + 2.0 * y - u) / 2.0)
				var d := q.length()
				var deel := ""
				if eerst and d > rb and d < rr: deel = "rand"
				elif not eerst and d >= rb and d <= rr: deel = "buiten" if q.x + q.y > 0.0 else "binnen"
				elif d < rb and y <= nat: deel = "water"
				elif d > rr and d < rr + 0.9 and y <= 0.7: deel = "voet"
				if deel != "":
					var k = kleur.call(deel, q.x, q.y, y, (q.x - q.y * 0.55) / maxf(0.1, d) * 0.5 + 0.5)
					img.set_pixel(px + n, py + dy, k)
					break
				eerst = false
				y -= 0.12
	return Art.Plaat.new(omlijn(img), -n, -dy)
