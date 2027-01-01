# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Iemand die het kind zelf gemaakt heeft: een lijf, een kleur, oren, een neus, een hoed, een staart, en een manier van lopen. Staat met zijn voeten op (0, 0), in kunstpixels.
##   f.keus = {"lijf": "peer", "kleur": "groen", "oren": "lepel", "neus": "kers", "hoed": "pan", "staart": "geen", "loop": "waggel"}
##   f.loopt = true        hij loopt op zijn plaats; schuif hem zelf op met f.tempo() pixels per tel
##   f.kijkt = -1          naar links          f.groet()     hij licht zijn hoed
const Vel := preload("res://spelletjes/vel.gd")
const VEL := "figuur/beeld"
const KEUZES := {
	"lijf": ["bol", "lang", "blok", "peer"], "kleur": ["grijs", "groen", "oranje", "blauw", "geel", "bruin", "wit", "zwart"], "oren": ["lepel", "knoop", "punt", "hang", "schotel", "geen"],
	"neus": ["slang", "potlood", "kers", "schep", "rozijn"], "hoed": ["hoog", "pet", "muts", "pan", "veer", "geen"], "staart": ["pluim", "veter", "pan", "kurk", "streep", "geen"], "loop": ["sluip", "stamp", "stuiter", "waggel", "glij", "achteruit"]}
const KLEUR := {"grijs": Color("aeadbe"), "groen": Color("8cbd70"), "oranje": Color("f29c56"), "blauw": Color("77a8de"), "geel": Color("f6d566"), "bruin": Color("b58763"), "wit": Color("fffdfb"), "zwart": Color("6b6078")}
## Waar alles zit, per lijf. oog = het midden tussen de ogen, af = hoe ver ze daarvandaan staan.
const PLEK := {
	"bol": {"oog": Vector2(4, -35), "af": 5.5, "neus": Vector2(7, -28), "hoed": Vector2(1, -44), "oor": Vector2(11, -41), "staart": Vector2(-17, -21), "been": Vector2(7, -12), "mond": Vector2(3, -23)},
	"lang": {"oog": Vector2(3, -60), "af": 4.0, "neus": Vector2(6, -53), "hoed": Vector2(0, -68), "oor": Vector2(6.5, -65), "staart": Vector2(-8, -18), "been": Vector2(4.5, -11), "mond": Vector2(2, -47)},
	"blok": {"oog": Vector2(5, -37), "af": 6.5, "neus": Vector2(9, -30), "hoed": Vector2(0, -45), "oor": Vector2(13, -43), "staart": Vector2(-17, -19), "been": Vector2(9, -11), "mond": Vector2(4, -24)},
	"peer": {"oog": Vector2(3, -51), "af": 4.2, "neus": Vector2(6, -44), "hoed": Vector2(0, -58), "oor": Vector2(7, -55), "staart": Vector2(-15, -21), "been": Vector2(7, -10), "mond": Vector2(2, -38)}}
const TEMPO := {"sluip": 20.0, "stamp": 27.0, "stuiter": 42.0, "waggel": 25.0, "glij": 52.0, "achteruit": 30.0, "": 30.0}
const SLAG := {"sluip": 1.5, "stamp": 0.95, "stuiter": 0.62, "waggel": 0.9, "glij": 1.4, "achteruit": 0.8, "": 0.8}      ## s voor twee stappen

var keus := {"lijf": "bol", "kleur": "wit", "oren": "geen", "neus": "rozijn", "hoed": "geen", "staart": "geen", "loop": "waggel"}:
	set(w):
		keus = w
		queue_redraw()
var loopt := false
var kijkt := 1
var potlood := 1.0                       ## onder 1: hij wordt nog getekend, van onder naar boven
var _t := randf() * 9.0
var _gang := 0.0
var _licht := 0.0
signal stapt()

static func leeg() -> Dictionary: return {"lijf": "bol", "kleur": "wit", "oren": "geen", "neus": "rozijn", "hoed": "geen", "staart": "geen", "loop": "waggel"}
static func wie_dan_ook() -> Dictionary:
	var k := {}
	for s: String in KEUZES: k[s] = KEUZES[s][randi() % KEUZES[s].size()]
	return k

func tempo() -> float: return TEMPO[keus["loop"]]
func groet() -> void: _licht = 1.0
## Hoe hoog hij is, met hoed en oren: voor zijn ballon.
func hoog() -> float:
	var p: Dictionary = PLEK[keus["lijf"]]
	return maxf(-p["hoed"].y + {"hoog": 27.0, "muts": 22.0, "pet": 11.0, "pan": 14.0, "veer": 30.0, "geen": 3.0}[keus["hoed"]], -p["oor"].y + {"lepel": 26.0, "schotel": 18.0, "punt": 13.0}.get(keus["oren"], 4.0))

func _process(dt: float) -> void:
	_t += dt
	_licht = move_toward(_licht, 0.0, dt * 0.9)
	if loopt:
		var was := int(_gang * 2.0)
		_gang += dt / SLAG[keus["loop"]]
		if int(_gang * 2.0) != was: stapt.emit()
	else: _gang = 0.0
	queue_redraw()

## Een onderdeel op zijn plek: `om` = gespiegeld (het linkeroor).
func _deel(naam: String, waar: Vector2, kleur := Color.WHITE, om := false) -> void:
	var z := float(kijkt)
	Vel.teken(self, VEL, naam, Vector2(roundf(waar.x * z), roundf(waar.y)), Vector2(z * (-1.0 if om else 1.0), 1.0), kleur)

func _draw() -> void:
	var p: Dictionary = PLEK[keus["lijf"]]
	var k: Color = KLEUR[keus["kleur"]]
	var ar := _gang * TAU
	var op := 0.0                                  # zo ver van de grond
	var wieg := 0.0                                # zo ver helt zijn hoofd opzij
	var buk := 0.0
	var li := Vector2.ZERO
	var re := Vector2.ZERO
	var rust := roundf(sin(_t * 2.4) * 0.6)
	if loopt:
		rust = 0.0
		li = Vector2(sin(ar) * 5.0, -maxf(0.0, cos(ar)) * 3.0)
		re = Vector2(-sin(ar) * 5.0, -maxf(0.0, -cos(ar)) * 3.0)
		match str(keus["loop"]):
			"sluip":
				buk = 5.0
				li = Vector2(sin(ar) * 7.0, -maxf(0.0, cos(ar)) * 5.0)
				re = Vector2(-sin(ar) * 7.0, -maxf(0.0, -cos(ar)) * 5.0)
				wieg = 3.0 + sin(ar * 2.0)
			"stamp":
				li.y *= 3.2
				re.y *= 3.2
				op = absf(cos(ar)) * 3.0
			"stuiter":
				var h := absf(sin(ar * 0.5 * 2.0))
				op = h * 17.0
				buk = 4.0 if h < 0.25 else 0.0
				li = Vector2(0, 2.0 * h)
				re = li
			"waggel":
				wieg = sin(ar) * 6.0
				li = Vector2(0, -maxf(0.0, sin(ar)) * 4.0)
				re = Vector2(0, -maxf(0.0, -sin(ar)) * 4.0)
			"glij":
				li = Vector2(-4, 0)
				re = Vector2(5, 0)
				wieg = -3.0 + sin(ar * 0.5) * 2.0
				op = 0.0
			_: op = absf(sin(ar)) * 1.5
	var helt := func(q: Vector2) -> Vector2: return Vector2(q.x + wieg * clampf(-q.y / 50.0, 0.0, 1.4), q.y - op + buk * clampf((-q.y - 8.0) / 30.0, 0.0, 1.0) + (rust if q.y < -24.0 else 0.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 0.36))                # zijn schaduw blijft op de grond
	draw_circle(Vector2(0, 3), 17.0 - op * 0.35, Color(0.29, 0.23, 0.36, 0.24))
	draw_set_transform(Vector2.ZERO)
	var b: Vector2 = p["been"]
	if keus["staart"] != "geen": _deel("staart/" + keus["staart"], helt.call(p["staart"]) + Vector2(0, roundf(sin(_t * 5.0) * 1.2)), k)
	_deel("been", Vector2(-b.x, b.y - op + buk * 0.4) + li, k.darkened(0.14))
	_deel("been", Vector2(b.x, b.y - op + buk * 0.4) + re, k)
	var oor: Vector2 = p["oor"]
	var flap := roundf(sin(ar * 2.0) * 1.5) if loopt else 0.0
	var boven: bool = keus["oren"] != "hang"
	if keus["oren"] != "geen" and boven: _oren(helt, oor, k, flap)
	if loopt and wieg != 0.0: _schuin("lijf/" + keus["lijf"], wieg, op, k, buk)
	else: _schuin("lijf/" + keus["lijf"], 0.0, op, k, buk)
	_deel("buik/" + keus["lijf"], helt.call(Vector2(0, -20)) + Vector2(0, 20), k.lerp(Color.WHITE, 0.5))
	if keus["oren"] != "geen" and not boven: _oren(helt, oor, k, flap)
	var o: Vector2 = p["oog"]
	var oog := "dicht" if fmod(_t, 3.3) < 0.13 else "open"
	for z: float in [-1.0, 1.0]: _deel("oog/" + oog, helt.call(o + Vector2(z * p["af"], 0)))
	for z: float in [-1.0, 1.0]: _deel("wang", helt.call(o + Vector2(z * (p["af"] + 3.5), 5)), Color(1, 1, 1, 0.8))
	if keus["neus"] in ["kers", "rozijn", "potlood"]: _deel("mond/blij", helt.call(p["mond"]))
	_deel("neus/" + keus["neus"], helt.call(p["neus"]))
	if keus["hoed"] != "geen": _deel("hoed/" + keus["hoed"], helt.call(p["hoed"]) + Vector2(4.0, -11.0) * sin(clampf(_licht, 0.0, 1.0) * PI))
	if loopt and keus["loop"] == "glij": for i in 3: draw_rect(Rect2(Vector2((-20.0 - i * 7.0 - fmod(_t * 30.0, 7.0)) * kijkt, 2.0 + i % 2 * 2.0), Vector2(5, 1)), Color(1, 1, 1, 0.7))

func _oren(helt: Callable, oor: Vector2, k: Color, flap: float) -> void:
	for om: bool in [true, false]:
		var q: Vector2 = helt.call(Vector2(-oor.x + 1.5 if om else oor.x, oor.y)) + Vector2(0, flap if om else -flap)
		_deel("oor/" + keus["oren"], q, k, om)
		_deel("oorin/" + keus["oren"], q, Color.WHITE, om)

## Het lijf in schijven van een pixel hoog, die naar boven toe verder opzij schuiven: zo helt hij zonder dat de pixels scheef gaan.
func _schuin(naam: String, wieg: float, op: float, k: Color, buk: float) -> void:
	if wieg == 0.0 and buk == 0.0:
		_deel(naam, Vector2(0, -op), k)
		return
	var q := Vel.plaat(VEL, naam)
	var r := q.tex.region
	var h := 3
	for y in range(0, int(r.size.y), h):
		var hoogte := -(q.schuif.y + y)
		var dx := roundf(wieg * clampf(hoogte / 50.0, 0.0, 1.4)) * kijkt
		var dy := roundf(buk * clampf((hoogte - 8.0) / 30.0, 0.0, 1.0))
		var hh := minf(h, r.size.y - y)
		var x := q.schuif.x if kijkt > 0 else -q.schuif.x - r.size.x
		draw_texture_rect_region(q.tex.atlas, Rect2(x + dx + (0.0 if kijkt > 0 else r.size.x), q.schuif.y + y - op + dy, r.size.x * kijkt, hh), Rect2(r.position + Vector2(0, y), Vector2(r.size.x, hh)), k)
