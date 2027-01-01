# SPDX-License-Identifier: GPL-3.0-or-later
class_name Voorpagina
extends Control
## De voorpagina zoals hij van de pers komt: gezet en gedrukt. Groot op het bureau, en klein aan de lijn aan de muur.
##   var v := Voorpagina.van({"dag": "donderdag", "kop": "Beest in gracht!", "tekst": ["Scherp is hij niet."], "foto": "bult", "naam": "Foto: Meeuw."})
var krant := {}
var potlood := ""                        ## wat er met potlood onder staat: hoeveel er weg zijn
static func van(k: Dictionary) -> Voorpagina:
	var v := Voorpagina.new()
	v.krant = k
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	v.resized.connect(v.queue_redraw)
	return v

## Waar alles ligt, als deel van het blad: dezelfde vakken als op de plakbladzijde (schermen/krant/krant.gd).
static func vakken(m: Vector2) -> Dictionary:
	var g := m.x / 336.0
	var r := 11.0 * g
	var top := 46.0 * g
	var kop_h := clampf(m.y * 0.31, 96.0 * g, 150.0 * g)
	var onder := top + kop_h + 8.0 * g
	var foto_b := (m.x - 2.0 * r) * 0.53
	var foto_h := minf(foto_b * 0.7, m.y - onder - 30.0 * g - r)
	return {"g": g, "r": r, "naam": Rect2(r, 4.0 * g, m.x - 2.0 * r, 34.0 * g), "kop": Rect2(r, top, m.x - 2.0 * r, kop_h), "kader": Rect2(r, onder + 4.0 * g, foto_b, foto_h),
		"bij": Rect2(r, onder + foto_h + 8.0 * g, foto_b, 26.0 * g), "tekst": Rect2(r + foto_b + 9.0 * g, onder + 4.0 * g, m.x - 2.0 * r - foto_b - 9.0 * g, m.y - onder - r - 4.0 * g)}

## De naam van de krant bovenaan, met de dag: op de plakbladzijde en op de gedrukte.
static func teken_naam(op: CanvasItem, m: Vector2, dag: String, inkt: Color) -> void:
	var v := vakken(m)
	var g: float = v["g"]
	var fs := roundi(33.0 * g)
	var b := Papier.KOP.get_string_size("De Bron", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	op.draw_string(Papier.KOP, Vector2((m.x - b) * 0.5, 33.0 * g), "De Bron", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, inkt)
	var kl := roundi(13.0 * g)
	op.draw_string(Papier.KRANT, Vector2(v["r"], 31.0 * g), "Monding", HORIZONTAL_ALIGNMENT_LEFT, -1, kl, inkt)
	var d := dag if dag != "" else "morgen"
	op.draw_string(Papier.KRANT, Vector2(m.x - v["r"] - Papier.KRANT.get_string_size(d, HORIZONTAL_ALIGNMENT_LEFT, -1, kl).x, 31.0 * g), d, HORIZONTAL_ALIGNMENT_LEFT, -1, kl, inkt)
	op.draw_rect(Rect2(v["r"], 39.0 * g, m.x - 2.0 * v["r"], 2.0 * g), inkt)
	op.draw_rect(Rect2(v["r"], 42.0 * g, m.x - 2.0 * v["r"], 1.0 * g), inkt)

## Onder de foto staat altijd hetzelfde hoekje: het weer. Alleen als er plaats voor is.
static func teken_weer(op: CanvasItem, m: Vector2, inkt: Color) -> void:
	var v := vakken(m)
	var g: float = v["g"]
	var b: Rect2 = v["bij"]
	var r := Rect2(b.position.x, b.end.y + 10.0 * g, b.size.x, m.y - b.end.y - 10.0 * g - float(v["r"]))
	if r.size.y < 44.0 * g: return
	op.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0 * g)), inkt)
	op.draw_string(Papier.KRANT_VET, r.position + Vector2(0, 17) * g, "Het weer", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(14 * g), inkt)
	op.draw_string(Papier.KRANT, r.position + Vector2(0, 35) * g, "Mist, later wind.", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(13 * g), inkt)
	if r.size.y < 78.0 * g: return
	for i in 3: for j in int(r.size.x / (22.0 * g)): op.draw_arc(r.position + Vector2(11 + j * 22 + (6 if i % 2 == 1 else 0), 52 + i * 11) * g, 7.0 * g, 0.3, PI - 0.3, 8, Color(inkt, 0.5 - i * 0.12), 1.5 * g)

## De kop zo groot als hij past: [letters, regels].
static func pas_kop(tekst: String, m: Vector2) -> Array:
	var fs := int(m.y * 0.74)
	while fs > 9:
		var regels := breek(tekst, Papier.KOP, fs, m.x)
		if regels.size() * fs * 1.06 <= m.y and regels.all(func(q: String) -> bool: return Papier.KOP.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= m.x): return [fs, regels]
		fs -= 1
	return [9, breek(tekst, Papier.KOP, 9, m.x)]

static func breek(tekst: String, letter: Font, fs: int, breed: float) -> Array:
	var uit: Array = []
	var regel := ""
	for w in tekst.split(" ", false):
		var nieuw := w if regel == "" else regel + " " + w
		if regel != "" and letter.get_string_size(nieuw, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > breed:
			uit.append(regel)
			regel = w
		else: regel = nieuw
	if regel != "": uit.append(regel)
	return uit

func _draw() -> void:
	var inkt := Color("25222b")
	var papier := Color("ece3cd")
	var v := vakken(size)
	var g: float = v["g"]
	Papier.leg(self, Papier.rand(size, 41, 1, 60.0 * g), papier, 2.0 * g)
	teken_naam(self, size, str(krant.get("dag", "")), inkt)
	var k: Rect2 = v["kop"]
	var kop := str(krant.get("kop", ""))
	if krant.get("recht", false) and kop != "":                 # rechtzetten: een kader, op dezelfde plek en even groot
		draw_rect(k.grow(-1.0 * g), inkt, false, 2.0 * g)
		draw_string(Papier.KRANT_VET, k.position + Vector2(8, 16) * g, "Rechtgezet", HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(13 * g), Color("a5322b"))
		k = Rect2(k.position + Vector2(8, 20) * g, k.size - Vector2(16, 26) * g)
		var was := str(krant.get("oud", ""))                      # wat er stond, met een streep erdoor; en eronder, even breed, wat er had moeten staan
		if was != "":
			var fo := int(22 * g)
			while fo > 7 and Papier.KOP.get_string_size(was, HORIZONTAL_ALIGNMENT_LEFT, -1, fo).x > k.size.x: fo -= 1
			var bo := Papier.KOP.get_string_size(was, HORIZONTAL_ALIGNMENT_LEFT, -1, fo).x
			var p := k.position + Vector2((k.size.x - bo) * 0.5, fo * 0.9)
			draw_string(Papier.KOP, p, was, HORIZONTAL_ALIGNMENT_LEFT, -1, fo, Color(inkt, 0.6))
			draw_line(p + Vector2(-4 * g, -fo * 0.3), p + Vector2(bo + 4 * g, -fo * 0.38), Color("a5322b"), 2.5 * g)
			k = Rect2(k.position + Vector2(0, fo * 1.2), k.size - Vector2(0, fo * 1.2))
	if kop != "":
		var p := pas_kop(kop, k.size - Vector2(0, 6) * g)
		var y: float = k.position.y + (k.size.y - p[1].size() * p[0] * 1.06) * 0.5
		for r: String in p[1]:
			var b := Papier.KOP.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, p[0]).x
			draw_string(Papier.KOP, Vector2(k.position.x + (k.size.x - b) * 0.5, y + p[0] * 0.88), r, HORIZONTAL_ALIGNMENT_LEFT, -1, p[0], inkt)
			y += p[0] * 1.06
	draw_rect(Rect2(v["r"], (v["kop"] as Rect2).end.y + 2.0 * g, size.x - 2.0 * v["r"], 1.0 * g), inkt)
	var f: Rect2 = v["kader"]
	if str(krant.get("foto", "")) != "":
		draw_texture_rect(Strook.foto_van(krant["foto"]), f, false)
		draw_rect(f, inkt, false, 2.0 * g)
	elif kop != "" or not (krant.get("tekst", []) as Array).is_empty(): _grijs(f.grow(-2.0 * g), g, 7)      # geen foto: dan loopt de tekst door
	if str(krant.get("naam", "")) != "": draw_string(Papier.KRANT, (v["bij"] as Rect2).position + Vector2(0, 13) * g, str(krant["naam"]), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(13 * g), inkt)
	if kop != "" or str(krant.get("foto", "")) != "": teken_weer(self, size, inkt)
	var t: Rect2 = v["tekst"]
	var hk: Dictionary = krant.get("hoek", {})
	if not hk.is_empty():                                        # de hoek rechtsonder, met een naam erboven
		var hb := Rect2(t.position.x, t.end.y - t.size.y * 0.36, t.size.x, t.size.y * 0.36)
		t.size.y -= hb.size.y + 8.0 * g
		var groen := Color("2c6b4f")
		draw_rect(hb, groen, false, 1.5 * g)
		draw_string(Papier.KRANT_VET, hb.position + Vector2(6, 15) * g, str(hk.get("titel", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(12 * g), groen)
		var f4 := roundi(13.0 * g)
		while f4 > 7 and breek(str(hk.get("tekst", "")), Papier.KRANT, f4, hb.size.x - 12.0 * g).size() * f4 * 1.2 > hb.size.y - 20.0 * g: f4 -= 1
		var hy := hb.position.y + 19.0 * g
		for q: String in breek(str(hk.get("tekst", "")), Papier.KRANT, f4, hb.size.x - 12.0 * g):
			draw_string(Papier.KRANT, Vector2(hb.position.x + 6.0 * g, hy + f4), q, HORIZONTAL_ALIGNMENT_LEFT, -1, f4, groen)
			hy += f4 * 1.2
	var zin := " ".join(PackedStringArray(krant.get("tekst", [])))
	var y := t.position.y
	if zin != "":
		var fs := roundi(17.0 * g)
		while fs > 8 and breek(zin, Papier.KRANT, fs, t.size.x).size() * fs * 1.3 > t.size.y: fs -= 1
		for r: String in breek(zin, Papier.KRANT, fs, t.size.x):
			draw_string(Papier.KRANT, Vector2(t.position.x, y + fs), r, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, inkt)
			y += fs * 1.3
		y += 5.0 * g
	if kop != "" and y < t.end.y - 12.0 * g: _grijs(Rect2(t.position.x, y, t.size.x, t.end.y - y), g, 3)
	if potlood != "": draw_string(Stijl.LEES, Vector2(v["r"], size.y + 15.0 * g), potlood, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(15 * g), Color("e9dfc6"))

## Een zin zoals hij in de krant hoort: een hoofdletter vooraan, een punt erachter.
static func netjes(t: String) -> String:
	if t == "": return t
	var uit := t[0].to_upper() + t.substr(1)
	return uit if uit[-1] in [".", "!", "?", "”", "\""] else uit.rstrip(",:;") + "."

## Kleine regels die je niet lezen hoeft: streepjes.
func _grijs(r: Rect2, g: float, zaad: int) -> void:
	var q := RandomNumberGenerator.new()
	q.seed = zaad
	var y := r.position.y + 3.0 * g
	while y < r.end.y - 2.0 * g:
		var laatste := q.randf() < 0.2
		draw_rect(Rect2(r.position.x, y, r.size.x * (q.randf_range(0.4, 0.8) if laatste else 1.0), 2.2 * g), Color("25222b", 0.26))
		y += 7.0 * g if not laatste else 11.0 * g
