# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er beweegt op de kaart van de rivier: startblad/beeld/leven.webp, met de plaats van elk beeldje in startblad/beeld/rivier.js.
## Een beeldje heet naam#nummer; dx en dy zijn vanaf het voetpunt. De maatjes, Haak en de reiger komen uit kast/beeld/dieren/ (en Komma uit Leesspel):
## verandert daar iets, bak dit dan opnieuw.
const Modellen := preload("res://onderdelen/rivier_modellen.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const KAST := "../../kast/beeld/dieren/"
const LEESSPEL := "../../spellen/leesspel/spel/beeld/dieren/"
## maatje: [map, vel, {beeldje: houding/richting}]
const MAATJES := {
	"hup": [KAST, "krul", {"rust": "rust/0", "knipper": "knipper/0", "wuifA": "wuifA/0", "wuifB": "wuifB/0", "blijA": "blijA/0", "blijB": "blijB/0"}],
	"los": [KAST, "egel@punt", {"rust": "rust/0", "knipper": "knipper/0", "wuifA": "wuifA/0", "wuifB": "wuifB/0", "blijA": "juichA/0", "blijB": "juichB/0"}],
	"leesspel": [LEESSPEL, "muis@komma", {"rust": "rust/0", "knipper": "knipper/0", "wuifA": "wuifA/0", "wuifB": "wuifB/0", "blijA": "blijA/0", "blijB": "blijB/0"}],
	"klopt": [KAST, "ekster", {"rust": "zit/0", "knipper": "zit_knipper/0", "wuifA": "haakjesA/0", "wuifB": "haakjesB/0", "blijA": "blijA/0", "blijB": "blijB/0"}],
	"tenzij": [KAST, "wezel", {"rust": "rust/0", "knipper": "knipper/0", "wuifA": "wuifA/0", "wuifB": "wuifB/0", "blijA": "buigtA/0", "blijB": "buigtB/0"}],
	"bron": [KAST, "vleermuis", {"rust": "rust/0", "knipper": "knipper/0", "wuifA": "wuifA/0", "wuifB": "wuifB/0", "blijA": "blijA/0", "blijB": "blijB/0"}],
	"haak": [KAST, "ekster", {"vliegA0": "vliegA/0", "vliegB0": "vliegB/0", "vliegA3": "vliegA/3", "vliegB3": "vliegB/3", "praatA": "haakjes_praatA/0", "praatB": "haakjes_praatB/0", "rust": "haakjes/0", "knipper": "haakjes_knipper/0"}],
	"reiger": [KAST, "reiger@brief", {"vliegA1": "vliegA/1", "vliegB1": "vliegB/1", "vliegA2": "vliegA/2", "vliegB2": "vliegB/2"}],
}

static func bak(uit: String) -> void:
	var t := Modellen.tabel()
	var platen := {}
	var zet := func(naam: String, model: String, p := {}) -> void:
		var v = t[model].call(p)
		platen[naam] = v if v is Art.Plaat else Art.bak(v)
	for k in 6: zet.call("vlag#%d" % k, "vlag", {"beeld": k})
	for k in 8: zet.call("wieken#%d" % k, "wieken", {"beeld": k})
	for k in 3: zet.call("sluisdeur#%d" % k, "sluisdeur", {"beeld": k, "breed": 22})
	for k in 16: zet.call("sloep#%d" % k, "sloep", {"hoek": k * 22.5})
	for k in 8: zet.call("fles#%d" % k, "fles", {"hoek": k * 45.0})
	for k in 4: zet.call("vogel#%d" % k, "vogel", {"beeld": k, "kleur": "#5B5A78"})
	for k in 4: zet.call("meeuw#%d" % k, "vogel", {"beeld": k, "kleur": "#FFFDF6"})
	for k in 5: zet.call("walvis#%d" % k, "walvis", {"beeld": k})
	zet.call("pont#0", "pont")
	for k in 4: platen["eend#%d" % k] = Art.bak(_draai(t["eend"].call({}), k))
	platen["zeilschip#0"] = Art.bak(Modellen.gedraaid(t["schip"].call({"zeil": true, "kleur": "rood"}), 0.0))
	platen["zeilschip#1"] = Art.bak(_draai(t["schip"].call({"zeil": true, "kleur": "rood"}), 1))
	for k in 4: platen["wolk#%d" % k] = _wolk([62, 44, 30, 78][k], k + 3)
	platen["zon#0"] = _schijf(false)
	platen["maan#0"] = _schijf(true)
	for k in 4: platen["pluim#%d" % k] = _pluim(k)
	var basis := ProjectSettings.globalize_path("res://")
	for wie: String in MAATJES:
		var m: Array = MAATJES[wie]
		var pad: String = basis + m[0] + m[1]
		var vel := Image.load_from_file(pad + ".png")
		var geg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"]
		for h: String in m[2]:
			var naam: String = m[1] + "/" + m[2][h]
			if not geg.has(naam):
				print("MELDING %s bestaat niet" % naam)
				continue
			var q: Dictionary = geg[naam]
			platen["%s/%s" % [wie, h]] = Art.Plaat.new(vel.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)
	var at := Teken.atlas(platen, 620)
	(at[0] as Image).save_png(uit + "/leven.png")
	var f := FileAccess.open(uit + "/leven.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(at[1], "", true))
	f.close()

## Een wolk met een platte onderkant, dezelfde vorm als plekbouw.wolk().
static func _wolk(breed: int, z: int) -> Art.Plaat:
	var img := Image.create_empty(breed + 12, breed / 2 + 2, false, Image.FORMAT_RGBA8)
	var bol: Array = []
	var n := 3 + breed / 14
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.10 + 0.13 * sin(t * PI) + 0.05 * Modellen.Ruis.punt(i, 1, z))
		bol.append(Vector3(6 + breed * t, breed / 2.0 - r * 0.55, r))
	for y in breed / 2 + 1:
		for x in breed + 12:
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(x - q.x, (y - q.y) * 1.15).length() / q.z)
			if beste < 0.0: continue
			var schaduw := y > breed / 2 - 3 or (beste < 0.34 and y > breed / 3 and Modellen.Ruis.punt(x / 3, y / 2, z) < 0.55)
			img.set_pixel(x, y, Color("#E3ECF6") if schaduw else Color.WHITE)
	return Art.Plaat.new(img, -breed / 2 - 6, -breed / 2)

## De zon, of de maan met zijn kraters: een schijf met twee ringen gloed, zoals in de spellen.
static func _schijf(maan: bool) -> Art.Plaat:
	var img := Image.create_empty(52, 52, false, Image.FORMAT_RGBA8)
	for y in 52:
		for x in 52:
			var v := Vector2(x - 25.5, y - 25.5)
			var d := v.length()
			if d < 10.5:
				var k := Color("#FFF9E4") if not maan else Color("#FFF3CF")
				if maan: for q: Array in [[-4, -2, 2.4], [3, 3, 2.9], [-2, 5, 1.7], [4, -5, 1.5]]: if Vector2(v.x - q[0], v.y - q[1]).length() < q[2]: k = Color("#EBDAB6")
				if not maan and d > 9.0: k = Color("#FFF0B8")
				img.set_pixel(x, y, k)
			elif d < 18.0: img.set_pixel(x, y, Color(1, 0.96, 0.78, 0.42 if not maan else 0.24))
			elif d < 25.5: img.set_pixel(x, y, Color(1, 0.96, 0.78, 0.20 if not maan else 0.11))
	return Art.Plaat.new(img, -26, -26)

## Een pluimpje rook, van klein naar groot.
static func _pluim(k: int) -> Art.Plaat:
	var r: float = [1.6, 2.5, 3.4, 2.7][k]
	var img := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	for y in 9:
		for x in 9:
			var d := Vector2(x - 4, y - 4).length()
			if d > r + 0.3: continue
			img.set_pixel(x, y, Color(1, 1, 1, [0.95, 0.9, 0.78, 0.42][k]) if y < 4 + int(r * 0.45) else Color(0.87, 0.90, 0.96, [0.95, 0.9, 0.78, 0.42][k]))
	return Art.Plaat.new(img, -4, -4)

static func _draai(v: Array, k: int) -> Array:
	for _i in k: v = Art.kwartslag(v)
	return v
