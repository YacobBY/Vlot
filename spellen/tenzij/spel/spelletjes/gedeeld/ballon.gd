# SPDX-License-Identifier: GPL-3.0-or-later
extends PanelContainer
## Wat een dier zegt, in een ballon boven zijn kop. Blijft zo lang staan als lezen duurt.      Ballon.zeg(scherm, "Hoi.", func() -> Vector2: ...)      de plek is in eenheden van het scherm
const PER_LETTER := 0.072                ## ruim genoeg voor wie rustig leest; wie sneller is tikt hem weg
var _tekst := Label.new()
var _waar: Callable
var _tot := 0.0
var _t := 0.0
var _beelden := 0
var rand := Rect2()
var hoger := 0.0                        ## zoveel hoger, met een lange staart: dan is te zien wat er achter hem staat

static func duur(tekst: String) -> float: return 1.1 + tekst.length() * PER_LETTER if not Hoofd.rust else 0.01

func _init(tekst: String, waar: Callable, breed: float, maat: int) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(12, 6), 2, 3))
	_tekst.text = tekst
	_tekst.add_theme_font_size_override("font_size", maat)
	_tekst.add_theme_constant_override("line_spacing", -3)
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := Stijl.LEES.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	if b > breed - 24.0:
		_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var regels := ceilf(b / (breed - 24.0))
		_tekst.custom_minimum_size.x = minf(breed - 24.0, b / regels + maat * 2.6)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_tekst)
	_waar = waar
	_tot = duur(tekst)
	z_index = 20

func _process(delta: float) -> void:
	_t += delta
	if _t > _tot + 0.15:
		queue_free()
		return
	_beelden += 1
	modulate.a = clampf((_tot + 0.15 - _t) * 7.0, 0.0, 1.0) if _beelden > 2 or Hoofd.rust else 0.0      # de eerste beeldjes is zijn hoogte nog niet bekend, en dan staat hij te hoog
	_leg()

func _leg() -> void:
	var p: Vector2 = _waar.call()
	size = Vector2.ZERO
	var v := rand if rand.size.x > 0.0 else Rect2(Vector2.ZERO, get_parent_control().size)
	position = Vector2(clampf(p.x - size.x * 0.5, v.position.x + 6.0, v.end.x - size.x - 6.0), clampf(p.y - size.y - 12.0 - hoger, v.position.y + 4.0, v.end.y - size.y))
	pivot_offset = size * Vector2(0.5, 1.0)
	scale = Vector2.ONE * (1.0 if Hoofd.rust else minf(1.0, 0.6 + _t * 4.0))
	queue_redraw()

func _draw() -> void:
	var p: Vector2 = _waar.call() - position
	var x := clampf(p.x, 18.0, size.x - 18.0)
	var y := size.y - 4.0
	if p.y < size.y: return
	var staart := clampf(p.y - size.y - 1.0, 13.0, 13.0 + hoger)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y), Vector2(x + 9, y), Vector2(clampf(p.x, x - 12, x + 12), y + staart)]), Stijl.RAND)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 6, y - 1), Vector2(x + 6, y - 1), Vector2(clampf(p.x, x - 12, x + 12), y + staart * 0.72)]), Stijl.PAPIER)
