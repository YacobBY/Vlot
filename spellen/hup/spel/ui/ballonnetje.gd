# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ballonnetje
extends Control
## Wie praat krijgt een ballon, en daarin staat in plaatjes waar het over gaat: nooit een letter. De plaatjes komen een voor een, op de maat van de stem. Rekent in kunstpixels, zoals de wereld.
##   ballon.zeg(hoofd, ["das", "huis"], 1.4)       `hoofd` = een functie die geeft waar zijn kop is (eenheden in dit vlak)          ballon.stil()
const HOOG := 46.0
var denkt := false                      ## een denkballon: geen puntje maar bolletjes, en hij blijft hangen
var onder := INF                        ## hier houdt het beeld op (eenheden)
var rij: Array = []                     ## klanken, als kleine bollen onder het plaatje: in deze volgorde horen ze. Gekleurde mondjes, geen letters
var _rij_t := 0.0
var _bij := Callable()
var _plaatjes: Array[Texture2D] = []
var _tint: Array = []                    ## wit, of een schim: dat is er niet ("geen:soep")
var _duur := 1.0
var _t := 0.0
var _open := 0.0
var _weg := true
var _valt := -1.0                       ## het plaatje valt om (Eends stoel): s sinds het begon
var _plek := Vector2.ZERO

func _init() -> void:
	name = "ballon"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func zeg(bij: Callable, namen: Array, duur := 1.0) -> void:
	_bij = bij
	_plaatjes.assign(namen.map(func(n: String) -> Texture2D: return Plaatje.tex(n)))
	_tint = namen.map(func(n: String) -> Color: return Color(0.55, 0.5, 0.66, 0.34) if n.begins_with("geen:") else Color.WHITE)
	_duur = duur
	_t = 0.0
	_valt = -1.0
	_weg = namen.is_empty()
	if Hoofd.rust: return
	if not _weg: _open = minf(_open, 0.35)

## Laat onder het plaatje zien in welke volgorde de klanken horen; [] = weer weg.
func volgorde(klanken: Array) -> void:
	if rij == klanken: return
	rij = klanken.duplicate()
	_rij_t = 0.0
func stil() -> void: _weg = true
func valt_om() -> void: _valt = 0.0

func _process(dt: float) -> void:
	_t += dt
	_rij_t += dt
	if _valt >= 0.0: _valt += dt
	_open = lerpf(_open, 0.0 if _weg else 1.0, 1.0 - exp(-(16.0 if _weg else 13.0) * dt))
	if _open > 0.02 or not _weg: queue_redraw()

func vlak() -> Rect2:
	var f := maxf(0.1, size.x / 270.0)
	var b := 14.0
	for t in _plaatjes: b += t.get_width() + 3.0
	return Rect2(_plek, Vector2(b, HOOG + 10.0) * f)

func _draw() -> void:
	if _open < 0.04 or _plaatjes.is_empty() or not _bij.is_valid(): return
	var f := size.x / 270.0
	var kop: Vector2 = _bij.call()
	if kop == Vector2.INF: return
	var b := 13.0
	for t in _plaatjes: b += t.get_width() + 3.0
	if not rij.is_empty(): b = maxf(b, rij.size() * 15.0 + 12.0)
	var m := Vector2(b, HOOG + 8.0 + (15.0 if not rij.is_empty() else 0.0)) * f
	var p := Vector2(clampf(kop.x - m.x * 0.34, 5.0 * f, maxf(5.0 * f, size.x - m.x - 5.0 * f)), maxf(5.0 * f, kop.y - m.y - 11.0 * f))
	_plek = p
	var s := _open * (1.0 + 0.10 * sin(clampf(_t * 9.0, 0.0, PI)))      # hij springt open
	var punt := Vector2(clampf(kop.x, p.x + 14.0 * f, p.x + m.x - 14.0 * f), p.y + m.y)
	draw_set_transform(punt * (1.0 - s), 0.0, Vector2(s, s))
	var q := (punt / f).round() * f
	if denkt:
		for i in 2:
			var c := q + Vector2((-2.0 - i * 4.0) * f, (5.0 + i * 7.0) * f)
			draw_circle(c, (4.0 - i * 1.3) * f, Stijl.RAND)
			draw_circle(c, (2.9 - i * 1.3) * f, Stijl.PAPIER)
	else: for i in 9:                                             # het puntje, in trapjes
		var w := (9.0 - i) * f
		draw_rect(Rect2(q.x - w * 0.5 - f, q.y - f + i * f, w + 2.0 * f, f), Stijl.RAND)
		if i < 8: draw_rect(Rect2(q.x - w * 0.5, q.y - 2.0 * f + i * f, w, f), Stijl.PAPIER)
	_vak.draw(get_canvas_item(), Rect2((p / f).round() * f, (m / f).round() * f))
	if not denkt: draw_rect(Rect2(q.x - 4.0 * f, q.y - 2.0 * f, 8.0 * f, 2.0 * f), Stijl.PAPIER)
	var x := p.x / f + 8.0 + maxf(0.0, (b - 13.0 - _plaatjes[0].get_width() - 3.0) * 0.5 if _plaatjes.size() == 1 else 0.0)
	for i in _plaatjes.size():
		var t := _plaatjes[i]
		var wanneer := minf(0.32 * i, _duur * 0.75 * i / maxf(1.0, _plaatjes.size()))      # vlug na elkaar: een halve ballon snapt niemand
		var g := clampf((_t - wanneer) * 7.0, 0.0, 1.0) if not Hoofd.rust else 1.0
		var h := t.get_size()
		if h.y > HOOG + 2.0: h *= (HOOG + 2.0) / h.y
		var k := g * (1.0 + 0.22 * sin(g * PI))
		var mid := Vector2(x + t.get_width() * 0.5, p.y / f + 4.0 + HOOG * 0.5)
		if k > 0.02:
			if _valt > 0.0:                                        # om, met een plof
				var hoek := minf(PI * 0.5, _valt * _valt * 9.0)
				draw_set_transform(punt * (1.0 - s) + (mid + Vector2(0, h.y * 0.5)) * f * s, hoek, Vector2(f, f) * s)
				draw_texture_rect(t, Rect2(-h.x * 0.5, -h.y, h.x, h.y), false, _tint[i])
				draw_set_transform(punt * (1.0 - s), 0.0, Vector2(s, s))
			else: draw_texture_rect(t, Rect2(((mid - h * 0.5 * k).round()) * f, h * k * f), false, _tint[i])
		x += t.get_width() + 3.0
	for i in rij.size():                                      # een voor een, van links naar rechts: plop, plop, plop
		var g := clampf((_rij_t - 0.25 - i * 0.28) * 6.0, 0.0, 1.0) if not Hoofd.rust else 1.0
		if g <= 0.0: continue
		var t := Plaatje.tex("bol:" + str(rij[i]))
		var h := t.get_size() * 0.40 * g * (1.0 + 0.25 * sin(g * PI))
		var mid := Vector2(p.x / f + b * 0.5 + (i - (rij.size() - 1) * 0.5) * 15.0, p.y / f + HOOG + 11.0)
		draw_texture_rect(t, Rect2((mid - h * 0.5) * f, h * f), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

var _vak := PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2, 5)
