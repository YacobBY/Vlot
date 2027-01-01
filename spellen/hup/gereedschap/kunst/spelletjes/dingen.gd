# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Tekent de plaatjes van de spelletjes van Hup, en zet ze met de bestaande plaatjes uit de tas van Leesspel in een vel:
##   godot --headless --path gereedschap/kunst/spelletjes --script res://dingen.gd -- <gemeen.png> <gemeen.json> <uitmap>
## Uit: dingen.png en dingen.json. Elk plaatje is 32 x 32 kunstpixels met het ankerpunt in het midden; het lelieblad en de knijper hebben een eigen maat.
const Penseel := preload("res://penseel.gd")
const P := preload("res://palet.gd")
const WIT := Color("#FFFDF6")
const INKT := Color("#5B4A55")
const GOUD := [Color("#FFF0B0"), Color("#FFE08A"), Color("#F5C75C"), Color("#DDA348"), Color("#B37E44"), Color("#8F6340")]
const CHOCO := [Color("#B98A6A"), Color("#98694F"), Color("#7B5243"), Color("#604038")]
const ORANJE := [Color("#FFD3A0"), Color("#FBB877"), Color("#F2A05F"), Color("#DB8450"), Color("#BC6F58")]

## Uit de tas van Leesspel: hoe het daar heet -> hoe het hier heet.
const OVER := {"appel": "appel", "bal": "bal", "ballon": "ballon", "bloem": "bloem", "bril": "bril", "brood": "brood", "doek": "doek", "hamer": "hamer", "hoed": "hoed", "kaars": "kaars",
	"kaas": "kaas", "koek": "koek", "kroon": "kroon", "kwast": "kwast", "paraplu": "paraplu", "schelp": "schelp", "slee": "slee", "sleutel_goud": "sleutel",
	"taart": "taart", "veer": "veer", "vlieger": "vlieger", "wortel": "wortel", "gieter": "gieter", "knoop": "knoop", "fluit": "fluit", "touw": "touw"}
const EIGEN := ["banaan", "pannenkoek", "tomaat", "limonade", "sok", "rok", "klok", "blok", "stok", "jas", "tas", "das", "ananas", "boot", "noot", "poot", "maan", "kraan", "boek", "broek",
	"tak", "zak", "bak", "want", "tand", "krant", "kaart", "staart", "baard", "mat", "melk", "soep", "ster", "zon", "zeep", "zaag", "roos", "raket", "raam", "zeef", "muts", "vis", "vork"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var lijst := {}                                  # naam -> [Image, dx, dy]
	for n: String in EIGEN:
		var t := Penseel.new()
		call(n, t)
		lijst[n] = [t.klaar(), -16, -16]
	lijst["lelieblad"] = [lelieblad(), -21, -9]
	lijst["knijper"] = [knijper(), -4, -4]
	lijst["kiezel"] = [kiezel(), -6, -5]
	lijst["druppel"] = [druppel(), -7, -9]
	lijst["hand"] = [hand(), -8, -2]
	lijst["oog"] = [oog(), -4, -5]; lijst["oog_dicht"] = [oog_dicht(), -4, -5]; lijst["pupil"] = [pupil(), -1, -1]
	for k in 4: lijst["mond%d" % k] = [mond(k), -6, -5]
	lijst["muziek0"] = [noot_img(P.BLAUW), -7, -8]; lijst["muziek1"] = [noot_img(P.ROOD), -7, -8]; lijst["muziek2"] = [noot_img(P.LOOF), -7, -8]
	lijst["vlecht"] = [vlecht(), 0, 0]
	lijst["wolk"] = [wolk(), -36, -28]; lijst["wolkje1"] = [wolkje(5.4), -7, -7]; lijst["wolkje2"] = [wolkje(3.4), -5, -5]
	lijst["kleed"] = [kleed(), -48, -18]
	var vel := Image.load_from_file(a[0])
	vel.convert(Image.FORMAT_RGBA8)
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[1]))["platen"]
	for n: String in OVER:
		var q: Dictionary = j["tas/" + n]
		lijst[OVER[n]] = [vel.get_region(Rect2i(int(q["x"]), int(q["y"]), int(q["b"]), int(q["h"]))), -16, -16]
	for n: String in ["knop/huis", "knop/microfoon", "knop/oor", "knop/nogeens", "knop/verder"]:
		if not j.has(n): continue
		var q: Dictionary = j[n]
		lijst[n] = [vel.get_region(Rect2i(int(q["x"]), int(q["y"]), int(q["b"]), int(q["h"]))), -int(q["b"]) / 2, -int(q["h"]) / 2]
	# hoogste eerst, in rijen
	var namen := lijst.keys()
	namen.sort_custom(func(p: String, q: String) -> bool: return lijst[p][0].get_height() > lijst[q][0].get_height() or lijst[p][0].get_height() == lijst[q][0].get_height() and p < q)
	var uit := Image.create_empty(512, 512, false, Image.FORMAT_RGBA8)
	var platen := {}
	var x := 1
	var y := 1
	var rij := 0
	for n: String in namen:
		var img: Image = lijst[n][0]
		if x + img.get_width() + 1 > 512:
			x = 1
			y += rij + 2
			rij = 0
		uit.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, y))
		platen[n] = {"x": x, "y": y, "b": img.get_width(), "h": img.get_height(), "dx": lijst[n][1], "dy": lijst[n][2]}
		x += img.get_width() + 2
		rij = maxi(rij, img.get_height())
	uit = uit.get_region(Rect2i(0, 0, 512, y + rij + 1))
	uit.save_png(a[2].path_join("dingen.png"))
	var f := FileAccess.open(a[2].path_join("dingen.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"platen": platen}, " "))
	f.close()
	print("dingen: ", lijst.size(), " in ", uit.get_size())
	quit()

# ------------------------------------------------------------------ eten

func banaan(t: Penseel) -> void:
	t.ov(15, 9, 16, 19, P.GEEL, {"toon": 2})
	t.gum(11.5, 2.5, 17.2)
	t.verf(Rect2i(0, 0, 32, 32), func(x: int, y: int, k: Color) -> Color: return P.GEEL[3] if (Vector2(x, y) - Vector2(11.5, 2.5)).length() > 22.4 and y > 12 else k)
	t.st([[28.5, 6], [27.5, 2.6]], 3.4, P.AARDE, {"toon": 3})
	t.st([[3.2, 20.2], [4.6, 22.2]], 2.6, P.AARDE, {"toon": 4, "lijn": false})
	t.slinger([[7, 22.4], [16, 23.4], [23.6, 17], [26.4, 9]], 1.1, [P.GEEL[1]], {"op": true})

func pannenkoek(t: Penseel) -> void:
	t.ov(16, 23.4, 15, 6.4, P.WITHOUT, {"toon": 1})
	t.ring(16, 23.2, 13, 5, 1.1, P.BLAUW, {"toon": 2, "lijn": false, "glad": true})
	for q in [[16.6, 21.6, 11.8, 4.8, 3], [15.4, 18.2, 12.2, 5.0, 2], [16.4, 14.6, 11.8, 5.0, 2]]:
		t.ov(q[0], q[1], q[2], q[3], P.HERFST, {"toon": q[4] + 1})
		t.ov(q[0], q[1] - 1.3, q[2] - 0.6, q[3] - 0.9, P.HERFST, {"toon": 1, "lijn": false, "glad": true})
	t.vh([[8, 13], [13, 10.6], [20, 10.4], [25, 13.2], [24.6, 19], [22.4, 21.6], [21, 17], [17.6, 16.6], [16, 24], [13.4, 24], [13, 17], [9.4, 16.4]], CHOCO, {"toon": 1})
	t.vh([[13, 9], [19.6, 9.6], [18.6, 14], [12, 13.2]], P.GEEL, {"toon": 0})

func tomaat(t: Penseel) -> void:
	t.ov(16, 18.6, 13.4, 11.4, P.ROOD, {"bol": true})
	t.ov(16, 9.4, 6, 2, P.ROOD, {"toon": 3, "op": true, "glad": true})
	for q in [[6, 10], [10, 15.4], [16, 16.6], [22.4, 15], [26, 9.6]]: t.vh([[14, 8], [18, 8], [q[0], q[1]]], P.LOOF, {"toon": 3})
	t.st([[16, 9], [17.4, 3]], 2.4, P.LOOF, {"toon": 4})
	t.bk(21, 13.6, 24.4, 16.6, [WIT], {"rond": 1, "lijn": false})

func limonade(t: Penseel) -> void:
	t.st([[15, 18], [20.6, 1.8]], 2.6, P.ROZE, {"toon": 1})
	t.stip([[17, 12], [18, 9], [19, 6], [20, 3], [17, 11], [18, 8], [19, 5]], P.ROOD[2])
	t.vh([[6.6, 9], [25.4, 9], [23, 30], [9, 30]], P.BLAUW, {"toon": 0})
	t.vh([[8, 13], [24, 13], [22, 28.6], [10, 28.6]], ORANJE, {"toon": 1, "lijn": false})
	t.vh([[8, 13], [24, 13], [23.8, 15], [8.2, 15]], [P.GEEL[0]], {"lijn": false})
	t.bk(11, 16.6, 15.4, 21, P.BLAUW, {"toon": 0, "lijn": false, "hoek": 12})
	t.bk(16.6, 20, 20.6, 24, P.BLAUW, {"toon": 0, "lijn": false, "hoek": -18})
	t.st([[21.4, 17], [20.6, 26]], 1.2, [WIT], {"lijn": false})
	t.ov(25, 8.4, 5.8, 5.8, P.GEEL, {"toon": 2})
	t.ov(25, 8.4, 4.2, 4.2, P.GEEL, {"toon": 0, "lijn": false, "glad": true})
	for q in [[25, 4.6], [28.4, 7], [27.2, 11.4], [22.8, 11.4], [21.6, 7]]: t.st([[25, 8.4], q], 0.9, [P.GEEL[2]], {"lijn": false, "glad": true})

func ananas(t: Penseel) -> void:
	for q in [[6, 6], [26, 6], [10, 1.6], [22, 1.6], [16, 0.6]]: t.vh([[12.6, 13], [19.4, 13], [q[0], q[1]]], P.LOOF, {"toon": 3})
	t.ov(16, 20.6, 9.6, 10.6, P.GEEL, {"toon": 3, "bol": true})
	for k in range(-3, 5):
		t.st([[4, 12 + k * 5], [28, 24 + k * 5]], 1.0, [P.GEEL[4]], {"op": true, "glad": true})
		t.st([[28, 12 + k * 5], [4, 24 + k * 5]], 1.0, [P.GEEL[4]], {"op": true, "glad": true})
	for q in [[12, 3], [20, 4], [16, 2]]: t.vh([[13, 13.4], [19, 13.4], [q[0], q[1] + 2.0]], P.LOOF, {"toon": 2})

func soep(t: Penseel) -> void:
	for x in [11.0, 20.0]: t.slinger([[x, 11], [x + 2, 8], [x - 1.4, 5], [x + 1, 1.6]], 2.2, [P.WITHOUT[1]], {"lijn": false})
	t.bk(11, 27, 21, 30.6, P.BLAUW, {"rond": 1, "toon": 3})
	t.vh([[2, 15], [30, 15], [28.6, 21], [24, 26.6], [19, 28.6], [13, 28.6], [8, 26.6], [3.4, 21]], P.BLAUW, {"toon": 2})
	for x in [6, 12, 18, 24]: t.ov(x + 1, 21.6, 1.5, 1.5, [WIT], {"lijn": false})
	t.ov(16, 15, 14.2, 5, P.BLAUW, {"toon": 1})
	t.ov(16, 15.4, 12, 3.6, ORANJE, {"toon": 2, "glad": true})
	for q in [[9, 15], [16, 13.6], [21, 16], [14, 17.2]]: t.ov(q[0], q[1], 1.7, 1.2, P.LOOF, {"toon": 2, "lijn": false, "glad": true})
	for q in [[12, 14], [19, 14.6], [24, 15]]: t.stip([[q[0], q[1]], [q[0] + 1, q[1]]], P.GEEL[0])

func melk(t: Penseel) -> void:
	t.bk(12, 5, 20, 14, P.WITHOUT, {"rond": 1, "toon": 1})
	t.bk(8, 11, 24, 30.4, P.WITHOUT, {"rond": 4, "toon": 1})
	t.bk(11, 1.6, 21, 6.4, P.BLAUW, {"rond": 1.5, "toon": 3})
	t.vh([[8, 17], [12, 15.6], [16, 17.4], [20, 15.8], [24, 17.4], [24, 25], [20, 26.4], [16, 24.8], [12, 26.4], [8, 25]], P.BLAUW, {"toon": 2, "lijn": false, "glad": true})
	t.ov(16, 20.8, 4.2, 3.2, [WIT], {"lijn": false})
	t.ov(14, 20, 1.4, 1.2, [INKT], {"lijn": false}); t.ov(18.4, 21.8, 1.6, 1.2, [INKT], {"lijn": false})
	t.st([[21.4, 12.6], [21.8, 15]], 1.2, [WIT], {"lijn": false})

func noot(t: Penseel) -> void:
	t.ov(16, 17, 12.6, 13, P.HOUT, {"toon": 2, "bol": true})
	t.slinger([[16, 4], [14.4, 10], [17.6, 16], [14.6, 22], [16.4, 30]], 2.2, [P.HOUT[4]], {"op": true, "glad": true})
	for q in [[[8, 10], [11.4, 13]], [[6, 17], [11, 18.6]], [[8, 25], [12, 22.6]], [[21, 9], [20.4, 13.4]], [[26, 15], [21.4, 17.4]], [[25, 23], [20, 22]]]: t.st(q, 1.5, [P.HOUT[4]], {"op": true, "glad": true})
	t.stip([[21, 7], [22, 8], [24, 12]], P.HOUT[0])

# ------------------------------------------------------------------ kleren

func sok(t: Penseel) -> void:
	t.vh([[7.6, 2.6], [19.4, 2.6], [19, 15], [25.6, 18], [29.6, 22.4], [28.6, 27.4], [24, 29.6], [15.6, 29], [10, 25], [8, 18]], P.BLAUW, {"toon": 2})
	for y in [[7.6, 10.4], [13.4, 16.2]]: t.bk(5, y[0], 21, y[1], P.GEEL, {"toon": 2, "op": true})
	t.vh([[7.6, 2.6], [19.4, 2.6], [19.4, 5.4], [7.6, 5.4]], P.GEEL, {"toon": 2, "lijn": false})
	t.vh([[25.4, 17.6], [31, 22], [29, 30], [23.6, 30], [23.4, 21]], P.GEEL, {"toon": 2, "op": true})
	t.ov(11.4, 24.6, 4.6, 4.4, P.GEEL, {"toon": 2, "op": true})

func rok(t: Penseel) -> void:
	t.vh([[10, 6], [22, 6], [29.4, 25], [24, 27.4], [16, 28.2], [8, 27.4], [2.6, 25]], P.ROZE, {"toon": 2})
	for q in [[11.6, 8, 8, 27], [16, 8, 16, 28], [20.4, 8, 24, 27]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.2, [P.ROZE[3]], {"op": true, "glad": true})
	for q in [[9, 19], [13, 13], [13, 23], [19, 17], [22, 23], [19, 11], [25, 21]]: t.ov(q[0], q[1], 1.5, 1.5, [WIT], {"lijn": false})
	for i in 7: t.ov(4.6 + i * 3.8, 26.4 + sin(i / 6.0 * PI) * 1.8, 2.3, 2.0, P.WITHOUT, {"toon": 0})
	t.bk(9.4, 3, 22.6, 7.4, P.ROZE, {"rond": 1, "toon": 3})

func jas(t: Penseel) -> void:
	t.vh([[9, 8], [3, 12], [1.6, 23], [7.4, 24], [10.4, 15]], P.GEEL, {"toon": 2})
	t.vh([[23, 8], [29, 12], [30.4, 23], [24.6, 24], [21.6, 15]], P.GEEL, {"toon": 2})
	t.vh([[9, 7], [23, 7], [25.4, 29], [6.6, 29]], P.GEEL, {"toon": 2})
	t.ov(16, 6.6, 7.6, 5, P.GEEL, {"toon": 3})
	t.ov(16, 7.2, 4.8, 3, P.BLAUW, {"toon": 3, "glad": true})
	t.st([[16, 10], [16, 29]], 1.2, [P.GEEL[4]], {"op": true, "glad": true})
	for y in [14, 19, 24]: t.ov(18.6, y, 1.5, 1.5, P.BLAUW, {"toon": 3})
	t.bk(8.6, 20, 13.4, 24.4, P.GEEL, {"toon": 3, "rond": 1})
	t.vh([[1.6, 20.6], [8.4, 21.6], [7.4, 24.4], [1.4, 23.6]], [P.WITHOUT[0]], {"lijn": false, "op": true}); t.vh([[30.4, 20.6], [23.6, 21.6], [24.6, 24.4], [30.6, 23.6]], [P.WITHOUT[0]], {"lijn": false, "op": true})

func das(t: Penseel) -> void:
	t.vh([[13, 8], [19, 8], [23.4, 24], [16, 31], [8.6, 24]], P.BLAUW, {"toon": 3})
	for k in 4: t.st([[7, 15.6 + k * 5.4], [25, 9.6 + k * 5.4]], 2.0, P.GEEL, {"toon": 2, "op": true, "glad": true})
	t.vh([[11, 2], [21, 2], [18.8, 9], [13.2, 9]], P.BLAUW, {"toon": 2})

func broek(t: Penseel) -> void:
	t.vh([[7, 5], [25, 5], [27.6, 29.6], [18.8, 29.6], [16, 14], [13.2, 29.6], [4.4, 29.6]], P.BLAUW, {"toon": 3})
	t.bk(6.6, 2.4, 25.4, 7, P.BLAUW, {"rond": 1, "toon": 4})
	t.bk(14.4, 2.6, 17.6, 6.8, P.GEEL, {"toon": 2})
	t.slinger([[8, 11.6], [11, 12], [12.4, 8]], 1.0, [P.BLAUW[1]], {"op": true, "glad": true}); t.slinger([[24, 11.6], [21, 12], [19.6, 8]], 1.0, [P.BLAUW[1]], {"op": true, "glad": true})
	t.bk(3, 26.2, 14.4, 30, P.BLAUW, {"toon": 1, "op": true}); t.bk(18, 26.2, 29, 30, P.BLAUW, {"toon": 1, "op": true})
	t.bk(7.2, 17, 12, 22, P.ROOD, {"toon": 2, "hoek": 8})

func want(t: Penseel) -> void:
	t.ov(24.6, 15.6, 4, 7.4, P.ROOD, {"hoek": 32, "toon": 2})
	t.ov(14, 13.4, 9, 11.6, P.ROOD, {"bol": true})
	t.bk(5.6, 13, 22.4, 24, P.ROOD, {"toon": 2, "lijn": false, "glad": true})
	for q in [[14, 9], [10, 13], [18, 13], [14, 17], [14, 13]]: t.ov(q[0], q[1], 1.5, 1.5, [WIT], {"lijn": false})
	t.bk(4.4, 22.6, 23.6, 30.4, P.WITHOUT, {"rond": 2.6, "toon": 1})
	for x in [8, 12, 16, 20]: t.st([[x, 24], [x, 29.4]], 1.0, [P.WITHOUT[3]], {"op": true, "glad": true})

func tas(t: Penseel) -> void:
	t.ring(16, 11, 7.6, 8.6, 2.6, P.AARDE, {"toon": 3, "van": 180, "tot": 360})
	t.bk(3.4, 11, 28.6, 29.6, P.MINT, {"rond": 4, "toon": 2})
	t.vh([[3.6, 12.4], [6, 10.8], [26, 10.8], [28.4, 12.4], [27, 20], [20, 22.4], [12, 22.4], [5, 20]], P.MINT, {"toon": 3})
	t.bk(13, 18.6, 19, 25, P.GEEL, {"rond": 1, "toon": 2})
	t.bk(15, 21, 17, 23, [P.GEEL[5]], {"lijn": false})

# ------------------------------------------------------------------ dingen

func klok(t: Penseel) -> void:
	t.ov(16, 16, 14.4, 14.4, P.ROOD, {"toon": 2, "bol": true})
	t.ov(16, 16, 11, 11, P.WITHOUT, {"toon": 0, "glad": true})
	for i in 12:
		var r := Vector2.from_angle(i * TAU / 12.0)
		t.st([[16 + r.x * 9.6, 16 + r.y * 9.6], [16 + r.x * (7.4 if i % 3 == 0 else 8.8), 16 + r.y * (7.4 if i % 3 == 0 else 8.8)]], 1.4, [INKT if i % 3 == 0 else P.WITHOUT[4]], {"lijn": false})
	t.st([[16, 16], [16, 8.6]], 1.8, [INKT], {"lijn": false}); t.st([[16, 16], [21.4, 18.8]], 2.0, [INKT], {"lijn": false})
	t.ov(16, 16, 1.8, 1.8, P.GEEL, {"lijn": false, "toon": 3})

func blok(t: Penseel) -> void:
	t.vh([[16, 2.4], [29.4, 9], [16, 15.6], [2.6, 9]], P.HOUT, {"toon": 0})
	t.vh([[2.6, 9], [16, 15.6], [16, 30], [2.6, 23.4]], P.HOUT, {"toon": 2, "lijn": false})
	t.vh([[16, 15.6], [29.4, 9], [29.4, 23.4], [16, 30]], P.HOUT, {"toon": 1, "lijn": false})
	t.vh([[5.4, 13.4], [13.2, 17.2], [13.2, 25.4], [5.4, 21.6]], P.ROOD, {"toon": 2})
	t.vh([[18.8, 17.2], [26.6, 13.4], [26.6, 21.6], [18.8, 25.4]], P.BLAUW, {"toon": 2})
	t.ov(16, 9, 5, 2.6, P.GEEL, {"toon": 2})

func stok(t: Penseel) -> void:
	t.slinger([[11, 30], [14, 20], [17.4, 9], [20, 4.6], [24, 3.4], [27.4, 6], [26.6, 11]], 4.2, P.HOUT, {"toon": 3})
	t.st([[13.6, 22], [14.6, 18.6]], 4.6, P.ROOD, {"toon": 2, "lijn": false})
	t.st([[10.8, 30], [11.4, 28]], 4.2, P.STEEN, {"toon": 4, "lijn": false})

func boot(t: Penseel) -> void:
	t.st([[16, 21], [16, 2.4]], 2.2, P.HOUT, {"toon": 4})
	t.vh([[17.6, 3.4], [28.6, 18.4], [17.6, 18.4]], P.WITHOUT, {"toon": 0})
	t.vh([[14.4, 6.4], [14.4, 18.4], [5, 18.4]], P.GEEL, {"toon": 1})
	t.vh([[1.6, 20], [30.4, 20], [26, 29.4], [7, 29.4]], P.ROOD, {"toon": 2})
	t.vh([[3.2, 23], [29, 23], [28, 25.4], [4.4, 25.4]], [WIT], {"lijn": false, "op": true})
	t.vh([[16.4, 2], [22, 3.6], [16.4, 5.4]], P.BLAUW, {"toon": 2})

func poot(t: Penseel) -> void:
	t.bk(8, 1, 24, 18, ORANJE, {"rond": 3, "toon": 2})
	t.ov(16, 19.4, 13.4, 11.4, ORANJE, {"bol": true})
	for y in [4, 9]: t.st([[8, y], [14, y + 1.6]], 1.8, [ORANJE[3]], {"op": true, "glad": true}); t.st([[24, y], [18, y + 1.6]], 1.8, [ORANJE[3]], {"op": true, "glad": true})
	t.ov(16, 23.6, 5.6, 4.2, P.ROZE, {"toon": 2})
	for q in [[7.2, 18.6], [12.6, 15], [19.4, 15], [24.8, 18.6]]: t.ov(q[0], q[1], 2.3, 2.7, P.ROZE, {"toon": 2})

func maan(t: Penseel) -> void:
	t.ov(15, 16, 13.6, 13.6, P.GEEL, {"toon": 1, "bol": true})
	t.gum(23.4, 12.4, 11.4)
	for q in [[6.6, 15, 2.0], [10.4, 22, 2.4], [17.4, 26, 1.5], [8, 9.4, 1.3]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, P.GEEL, {"toon": 3, "lijn": false, "glad": true, "op": true})

func kraan(t: Penseel) -> void:
	t.bk(1.6, 11, 6, 23, P.STEEN, {"rond": 1, "toon": 4})
	t.bk(5, 13.4, 20, 20.4, P.STEEN, {"toon": 2})
	t.vh([[17, 13.4], [23, 13.6], [27, 17], [27.6, 23.6], [20.6, 23.6], [20, 20.4], [17, 20.4]], P.STEEN, {"toon": 2, "lijn": false})
	t.bk(19.6, 21.6, 28.6, 24.6, P.STEEN, {"rond": 1, "toon": 3})
	t.bk(11, 8, 15.6, 14, P.STEEN, {"toon": 3})
	t.bk(4.6, 3.4, 22, 8.6, P.ROOD, {"rond": 2.4, "toon": 2})
	t.ov(24, 29, 1.9, 2.5, P.BLAUW, {"toon": 2})
	t.st([[6, 15.4], [18, 15.4]], 1.0, [P.STEEN[0]], {"op": true, "glad": true})

func boek(t: Penseel) -> void:
	t.vh([[5, 4], [25, 2.4], [28.6, 26], [8, 29.6]], P.LILA, {"toon": 3})
	t.vh([[8, 25.6], [27.8, 22.2], [28.4, 26], [8.4, 29.4]], P.WITHOUT, {"toon": 1, "lijn": false})
	t.st([[9, 27.6], [28, 24.2]], 0.9, [P.WITHOUT[3]], {"op": true, "glad": true})
	t.vh([[4.6, 4], [25, 2.4], [28.2, 22.4], [8, 25.6]], P.LILA, {"toon": 2})
	t.vh([[4.6, 4], [8, 3.8], [11.4, 25], [8, 25.6]], P.LILA, {"toon": 4, "lijn": false})
	_ster(t, 18.4, 13.2, 6.4, P.GEEL, 1)

func tak(t: Penseel) -> void:
	t.slinger([[2.6, 27], [11, 20.4], [19, 14], [29, 4]], 3.6, P.AARDE, {"toon": 3})
	t.st([[11.4, 20], [11, 11]], 2.4, P.AARDE, {"toon": 3}); t.st([[17, 15.6], [25.6, 18.4]], 2.4, P.AARDE, {"toon": 3})
	for q in [[9.6, 7.4, -58], [14.6, 10.6, 30], [28, 20.4, 24], [22.6, 22.2, 70], [20, 6, -80], [27, 10.6, 50], [6.4, 18, -40]]: t.ov(q[0], q[1], 4.8, 2.7, P.LOOF, {"hoek": q[2], "toon": 2})

func zak(t: Penseel) -> void:
	t.vh([[9, 2.6], [13, 5], [16, 2], [19.4, 5], [23.4, 2.6], [20.6, 11], [11.6, 11]], P.ZAND, {"toon": 2})
	t.ov(16, 20.6, 12.8, 10.4, P.ZAND, {"toon": 3, "bol": true})
	t.vh([[6, 24], [26, 24], [24.4, 30], [7.6, 30]], P.ZAND, {"toon": 4, "op": true, "glad": true})
	t.bk(10, 9.4, 22, 12.6, P.ROOD, {"rond": 1, "toon": 2})
	t.st([[21, 12], [25, 16.4]], 2.0, P.ROOD, {"toon": 2})
	t.bk(11.4, 17.6, 18.4, 24, P.MINT, {"toon": 2, "hoek": -8})
	t.stip([[11, 19], [11, 22], [18, 18], [19, 21]], INKT)

func bak(t: Penseel) -> void:
	t.vh([[4, 11], [28, 11], [25.4, 29.6], [6.6, 29.6]], P.MINT, {"toon": 2})
	for x in [10.4, 16, 21.6]: t.st([[x, 15], [16 + (x - 16) * 0.86, 27.4]], 2.0, P.MINT, {"toon": 3, "op": true, "glad": true})
	t.bk(1.8, 7, 30.2, 12.6, P.MINT, {"rond": 2.4, "toon": 1})
	t.ov(16, 7.4, 11.6, 2.2, P.MINT, {"toon": 4, "glad": true})

func tand(t: Penseel) -> void:
	t.vh([[6, 14], [15.4, 16], [13.4, 24], [11.4, 30.2], [8.6, 29], [6.4, 21]], P.SNEEUW, {"toon": 2})
	t.vh([[26, 14], [16.6, 16], [18.6, 24], [20.6, 30.2], [23.4, 29], [25.6, 21]], P.SNEEUW, {"toon": 2})
	t.ov(10.6, 11, 7.4, 8.4, P.SNEEUW, {"toon": 1}); t.ov(21.4, 11, 7.4, 8.4, P.SNEEUW, {"toon": 1, "lijn": false})
	t.bk(6, 10.6, 26, 19.6, P.SNEEUW, {"toon": 1, "lijn": false, "glad": true, "rond": 3})
	t.slinger([[11.6, 5.4], [16, 7.6], [20.4, 5.4]], 1.3, [P.SNEEUW[4]], {"op": true, "glad": true})
	t.bk(21.4, 7.4, 24, 11.6, [WIT], {"rond": 1, "lijn": false})

func krant(t: Penseel) -> void:
	t.vh([[5, 3.4], [29.4, 6], [26.6, 29.4], [2.4, 26.6]], P.WITHOUT, {"toon": 2})
	t.vh([[3.4, 4.4], [27.4, 4.4], [27.4, 28], [3.4, 28]], P.WITHOUT, {"toon": 0})
	t.bk(6, 7.4, 24.6, 11, [INKT], {"lijn": false})
	t.bk(6, 13.6, 14.4, 20.6, P.BLAUW, {"toon": 1, "lijn": false})
	t.ov(12, 16, 1.6, 1.6, P.GEEL, {"toon": 1, "lijn": false}); t.vh([[6, 20.6], [10, 16.6], [14.4, 20.6]], P.LOOF, {"toon": 2, "lijn": false, "op": true})
	for y in [14, 16.4, 18.8]: t.st([[17, y + 0.4], [24.4, y + 0.4]], 1.2, [P.WITHOUT[4]], {"lijn": false})
	for y in [22.8, 25.2]: t.st([[6.4, y + 0.4], [24.4, y + 0.4]], 1.2, [P.WITHOUT[4]], {"lijn": false})

## Een kaart met een weggetje van stippen naar een vlaggetje: geen kruis, want dat is net een letter.
func kaart(t: Penseel) -> void:
	t.vh([[2, 6], [11, 3.4], [11, 26], [2, 28.6]], P.ZAND, {"toon": 1})
	t.vh([[11, 3.4], [21, 6], [21, 28.6], [11, 26]], P.ZAND, {"toon": 2, "lijn": false})
	t.vh([[21, 6], [30, 3.4], [30, 26], [21, 28.6]], P.ZAND, {"toon": 1, "lijn": false})
	for x in [11, 21]: t.st([[x, 5], [x, 27]], 1.0, [P.ZAND[4]], {"op": true, "glad": true})
	t.vh([[2, 6], [9, 4], [8, 9], [5, 11], [2, 11.4]], P.BLAUW, {"toon": 1, "op": true, "lijn": false, "glad": true})
	t.vh([[12, 14], [16, 7], [20, 14]], P.LOOF, {"toon": 2}); t.vh([[16.6, 14], [19, 10], [21, 14]], P.LOOF, {"toon": 3, "lijn": false})
	t.stip([[5, 23], [7, 22], [9, 21], [12, 20], [14, 20], [16, 21], [18, 21], [20, 20], [22, 18], [23, 16]], P.AARDE[4])
	t.st([[25, 16], [25, 7]], 1.4, P.AARDE, {"toon": 4}); t.vh([[25.4, 6], [30, 8], [25.4, 10.4]], P.ROOD, {"toon": 2})

func staart(t: Penseel) -> void:
	for q in [[4.6, 28.4, 2.4], [8, 26.6, 3.2], [12, 24.4, 4.4], [16, 21.6, 5.6], [19.6, 18, 6.6], [22, 13.6, 7.0], [22.4, 9.6, 6.2]]: t.ov(q[0], q[1], q[2], q[2], ORANJE, {"toon": 2, "lijn": false, "glad": true})
	t.slinger([[6, 29.4], [14, 27.2], [22, 22.6], [27.6, 15.4]], 2.0, [ORANJE[3]], {"op": true, "glad": true})
	t.ov(21.6, 6.8, 5.2, 5.0, P.WITHOUT, {"toon": 1, "lijn": false, "glad": true})
	t.vh([[16.8, 7], [19.4, 1], [25.6, 0.8], [27, 7.4], [24.4, 11.6], [22, 9.4], [19.6, 12]], P.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.slinger([[14, 20], [18, 16.4], [19.6, 12.6]], 1.2, [ORANJE[0]], {"op": true, "glad": true})

func baard(t: Penseel) -> void:
	t.vh([[1.4, 2.4], [7, 2.4], [8.6, 10], [23.4, 10], [25, 2.4], [30.6, 2.4], [30.8, 15], [28, 20], [28.4, 24], [23.6, 25], [22, 29], [18.4, 28], [16, 31.6], [13.6, 28], [10, 29], [8.4, 25], [3.6, 24], [4, 20], [1.2, 15]], ORANJE, {"toon": 3})
	for q in [[5, 8, 5.4, 18], [9, 19, 11, 26], [16, 22, 16, 29], [23, 19, 21, 26], [27, 8, 26.6, 18]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.5, [ORANJE[4]], {"op": true, "glad": true})
	t.ov(16, 17.6, 5.4, 3.8, P.ROOD, {"toon": 3}); t.ov(16, 19.6, 3.4, 1.5, P.ROZE, {"toon": 2, "lijn": false, "op": true, "glad": true})
	for k: float in [-1.0, 1.0]: t.slinger([[16 + k * 1.4, 12.6], [16 + k * 6.0, 11.4], [16 + k * 10.0, 14.4], [16 + k * 12.6, 11.6]], 4.2, ORANJE, {"toon": 1})

func mat(t: Penseel) -> void:
	for y in [9, 12, 15, 18, 21, 24]: t.st([[0.8 + (24 - y) * 0.2, y], [31.2 - (y - 9) * 0.2, y]], 1.3, P.ZAND, {"toon": 1, "lijn": false})
	t.vh([[6, 7], [29, 7], [26, 26], [3, 26]], P.ROOD, {"toon": 2})
	t.vh([[8, 9.6], [26.2, 9.6], [24, 23.4], [5.6, 23.4]], P.GEEL, {"toon": 1, "lijn": false})
	t.vh([[10.4, 12], [23.4, 12], [21.8, 21], [8.6, 21]], P.MINT, {"toon": 2, "lijn": false})
	t.ov(16, 16.4, 3.4, 2.4, P.ROOD, {"toon": 1, "lijn": false})

func _ster(t: Penseel, cx: float, cy: float, r: float, rij: Array, toon := 2) -> void:
	var p := []
	for i in 10:
		var v := Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (r if i % 2 == 0 else r * 0.5)
		p.append([cx + v.x, cy + v.y])
	t.vh(p, rij, {"toon": toon})

func ster(t: Penseel) -> void:
	_ster(t, 16, 17, 15.4, P.GEEL, 2)
	_ster(t, 16.6, 16, 9.4, P.GEEL, 1)

func zon(t: Penseel) -> void:
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0)
		var w := v.orthogonal() * 3.4
		t.vh([[16 + v.x * 8 + w.x, 16 + v.y * 8 + w.y], [16 + v.x * 15.4, 16 + v.y * 15.4], [16 + v.x * 8 - w.x, 16 + v.y * 8 - w.y]], ORANJE, {"toon": 1})
	t.ov(16, 16, 9.4, 9.4, P.GEEL, {"toon": 1, "bol": true})

func zeep(t: Penseel) -> void:
	t.bk(3, 15, 27, 28.4, P.ROZE, {"rond": 5, "toon": 3})
	t.bk(3, 12.6, 27, 25, P.ROZE, {"rond": 5, "toon": 1})
	t.bk(7.6, 15.6, 22.4, 21.6, P.ROZE, {"rond": 2.6, "toon": 2, "lijn": false})
	for q in [[25, 10, 5.2], [18, 6, 3.6], [28.6, 19, 2.8], [10.4, 8.6, 2.6]]:
		t.ov(q[0], q[1], q[2], q[2], P.BLAUW, {"toon": 0, "bol": true})
		t.stip([[int(q[0] + q[2] * 0.3), int(q[1] - q[2] * 0.5)]], WIT)

func zaag(t: Penseel) -> void:
	t.vh([[9, 11], [31, 4], [31, 9.4], [28.6, 12], [27.6, 10.8], [25.4, 14], [24.4, 12.8], [22, 16], [21, 14.8], [18.6, 18], [17.6, 16.8], [15.2, 20], [14.2, 18.8], [11, 22]], P.STEEN, {"toon": 1})
	t.ring(7.6, 18.6, 7.2, 8.4, 3.8, P.HOUT, {"toon": 3, "hoek": -20})
	t.st([[12, 12.4], [13.4, 19]], 3.4, P.HOUT, {"toon": 3, "lijn": false})
	t.st([[14, 11.2], [29.6, 6.2]], 1.0, [WIT], {"op": true, "glad": true})

func roos(t: Penseel) -> void:
	t.st([[16, 17], [15.4, 30.6]], 2.4, P.LOOF, {"toon": 4})
	t.ov(21.6, 24, 5.4, 2.6, P.LOOF, {"hoek": -28, "toon": 3}); t.ov(9.6, 26, 5, 2.4, P.LOOF, {"hoek": 28, "toon": 3})
	t.ov(16, 10.4, 10.6, 9.4, P.ROOD, {"bol": true})
	t.ov(11, 13.6, 5.6, 5, P.ROOD, {"toon": 2}); t.ov(21.4, 13.4, 5.6, 5, P.ROOD, {"toon": 2}); t.ov(16, 15.4, 5.6, 4.4, P.ROOD, {"toon": 1})
	t.ring(16, 8.4, 4.8, 4, 1.6, P.ROOD, {"toon": 3, "lijn": false, "glad": true}); t.ov(16.4, 8.4, 1.8, 1.4, P.ROOD, {"toon": 4, "lijn": false, "glad": true})

func raket(t: Penseel) -> void:
	t.vh([[12, 24], [20, 24], [18.6, 28], [16, 31.4], [13.4, 28]], ORANJE, {"toon": 1})
	t.vh([[9.6, 15], [4, 22], [4.6, 26.4], [11, 24]], P.BLAUW, {"toon": 3}); t.vh([[22.4, 15], [28, 22], [27.4, 26.4], [21, 24]], P.BLAUW, {"toon": 3})
	t.vh([[16, 0.8], [20.6, 5], [23, 11], [23, 19], [21, 25.4], [11, 25.4], [9, 19], [9, 11], [11.4, 5]], P.WITHOUT, {"toon": 1})
	t.vh([[16, 0.8], [20.6, 5], [22.2, 9], [9.8, 9], [11.4, 5]], P.ROOD, {"toon": 2, "lijn": false})
	t.ov(16, 14.6, 4, 4, P.BLAUW, {"toon": 1}); t.stip([[17, 12], [18, 13]], WIT)
	t.bk(10, 21.6, 22, 24, P.ROOD, {"toon": 2, "op": true, "glad": true})

func raam(t: Penseel) -> void:
	t.bk(3, 2.6, 29, 27, P.HOUT, {"rond": 1.4, "toon": 2})
	t.bk(6, 5.6, 26, 24, P.BLAUW, {"toon": 1})
	t.ov(21, 10, 2.8, 2.8, P.GEEL, {"toon": 1, "lijn": false, "glad": true}); t.vh([[6, 24], [6, 20], [11, 16.6], [17, 20], [21, 18], [26, 21], [26, 24]], P.LOOF, {"toon": 2, "lijn": false, "op": true, "glad": true})
	t.bk(14.8, 5, 17.2, 25, P.HOUT, {"toon": 1, "lijn": false}); t.bk(5, 13.4, 27, 15.6, P.HOUT, {"toon": 1, "lijn": false})
	t.bk(1.4, 26, 30.6, 30, P.HOUT, {"rond": 1, "toon": 1})

func zeef(t: Penseel) -> void:
	t.st([[19, 12], [30, 5]], 3.4, P.ROOD, {"toon": 2})
	t.ov(12.6, 17, 11.6, 11.6, P.STEEN, {"toon": 2, "bol": true})
	t.vh([[0, 4], [26, 4], [26, 13.4], [0, 13.4]], [Color.RED], {"op": true, "glad": true})
	t.verf(Rect2i(0, 0, 32, 32), func(_x: int, _y: int, k: Color): return null if k == Color.RED else k)
	t.st([[19, 12], [30, 5]], 3.4, P.ROOD, {"toon": 2})
	t.ov(12.6, 13.6, 11.8, 3.6, P.STEEN, {"toon": 1}); t.ov(12.6, 13.8, 9.8, 2.4, P.STEEN, {"toon": 4, "lijn": false, "glad": true})
	for y in 4: for x in 7:
		var q := Vector2(3.6 + x * 3.0 + (y % 2) * 1.5, 18.6 + y * 2.6)
		if q.distance_to(Vector2(12.6, 17)) < 10.0: t.stip([[int(q.x), int(q.y)]], P.STEEN[5])

func muts(t: Penseel) -> void:
	t.vh([[4.6, 22], [5.4, 15], [9, 9.4], [16, 7], [23, 9.4], [26.6, 15], [27.4, 22]], P.MINT, {"toon": 2})
	for y in [12.4, 17.4]: t.slinger([[4, y + 2], [10, y], [16, y + 1.4], [22, y], [28, y + 2]], 1.5, [WIT], {"op": true, "glad": true})
	t.bk(2.6, 20.6, 29.4, 28.6, P.LILA, {"rond": 2.6, "toon": 2})
	for x in [7, 11.4, 16, 20.6, 25]: t.st([[x, 22], [x, 27.6]], 1.1, [P.LILA[3]], {"op": true, "glad": true})
	t.ov(16, 5.6, 4.8, 4.6, P.GEEL, {"toon": 2, "bol": true})

func vis(t: Penseel) -> void:
	t.vh([[22, 16], [31, 7.4], [29, 16], [31, 24.6]], ORANJE, {"toon": 3})
	t.vh([[9, 11], [16, 3.4], [21, 11]], ORANJE, {"toon": 3}); t.vh([[11, 22], [16, 28], [18, 21]], ORANJE, {"toon": 3})
	t.ov(13.6, 16, 12.6, 8.8, ORANJE, {"toon": 2, "bol": true})
	for x in [13.4, 19]: t.slinger([[x, 7], [x + 2, 16], [x, 25]], 2.4, [WIT], {"op": true, "glad": true})

func vork(t: Penseel) -> void:
	t.st([[15.4, 15], [12.4, 30]], 3.4, P.STEEN, {"toon": 2})
	for q in [[10.4, 2.4, 11, 11], [15, 1.8, 15, 11], [19.6, 1.8, 19, 11], [24.2, 2.4, 22, 12]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.2, P.STEEN, {"toon": 2, "lijn": false})
	t.vh([[10, 9.6], [23.6, 10.6], [20.6, 16.4], [16.4, 18], [12.4, 16]], P.STEEN, {"toon": 2, "lijn": false, "glad": true})
	t.st([[12.4, 12], [14, 15]], 1.0, [WIT], {"lijn": false})

# ------------------------------------------------------------------ voor de velden

## Het blad waar Krul op wegdrijft.
func lelieblad() -> Image:
	var t := Penseel.new(42, 20)
	t.ov(20, 11.4, 19, 7.6, P.LOOF, {"toon": 4})
	t.ov(20, 9.6, 19, 7.6, P.LOOF, {"toon": 2})
	t.vh([[20, 9.6], [42, 4], [42, 11]], [P.LOOF[4]], {"op": true, "glad": true})
	for q in [[4, 7], [3.4, 12], [12, 15.6], [22, 16.6], [32, 14], [12, 3.6], [24, 2.8]]: t.st([[20, 9.6], q], 1.0, [P.LOOF[1]], {"op": true, "glad": true})
	return t.klaar()

func knijper() -> Image:
	var t := Penseel.new(8, 15)
	t.bk(1, 1, 7, 14, P.HOUT, {"rond": 1.4, "toon": 1})
	t.st([[4, 8], [4, 14]], 1.0, [P.HOUT[4]], {"op": true, "glad": true})
	t.bk(1, 5, 7, 7, P.STEEN, {"toon": 2, "op": true, "glad": true})
	return t.klaar()

func druppel() -> Image:
	var t := Penseel.new(14, 18)
	t.ov(7, 11.4, 5.4, 5.6, P.BLAUW, {"toon": 2, "bol": true}); t.vh([[7, 1.4], [11.6, 9.4], [2.4, 9.4]], P.BLAUW, {"toon": 2, "lijn": false, "glad": true})
	t.stip([[9, 9], [10, 10]], WIT)
	return t.klaar()

func kiezel() -> Image:
	var t := Penseel.new(12, 10)
	t.ov(6, 5.2, 5, 4, P.STEEN, {"toon": 1, "bol": true})
	return t.klaar()

## Een wijzende hand voor de hint: hier tikken. Het ankerpunt is de top van de vinger.
func hand() -> Image:
	var t := Penseel.new(22, 28)
	t.ov(11.6, 18.6, 8, 6.8, P.WITHOUT, {"toon": 0})
	t.ov(3.6, 17.4, 3.4, 2.2, P.WITHOUT, {"toon": 0, "hoek": 42})
	for x in [11.4, 15.6]: t.bk(x - 1, 9.6, x + 3.2, 18, P.WITHOUT, {"rond": 2, "toon": 0})
	t.bk(5.4, 1.2, 10.4, 18, P.WITHOUT, {"rond": 2.4, "toon": 0})
	t.ov(10.6, 19.6, 5.6, 4.4, P.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.bk(5.6, 23.4, 18, 27, P.BLAUW, {"rond": 1, "toon": 2})
	return t.klaar()

## Een gezichtje voor op een ding: twee losse ogen, een pupil, en een mond die open gaat (0 dicht, 3 wijd).
func oog() -> Image:
	var t := Penseel.new(9, 10)
	t.ov(4.5, 5, 3.5, 4, [WIT], {"glad": true})
	return t.klaar()
func oog_dicht() -> Image:
	var t := Penseel.new(9, 10)
	t.zet(1, 4, ["k.....k", ".k...k.", "..kkk.."])
	return t.klaar(false)
func pupil() -> Image:
	var t := Penseel.new(4, 4)
	t.zet(0, 0, ["kkk", "kkk", "kkk"]); t.stip([[2, 0]], WIT)
	return t.klaar(false)
func mond(k: int) -> Image:
	var t := Penseel.new(13, 11)
	if k == 0: t.zet(3, 3, ["k.....k", "k.....k", ".kkkkk."]); return t.klaar(false)
	t.ov(6.5, 5.5, [0, 3.2, 4.2, 5.2][k], [0, 1.8, 3.0, 4.2][k], [Color("#8A3B4B")], {"glad": true})
	t.ov(6.5, 5.5 + [0, 1.2, 2.0, 2.8][k], [0, 1.8, 2.6, 3.4][k], [0, 0.9, 1.4, 1.9][k], [Color("#EE93AF")], {"op": true, "glad": true, "lijn": false})
	return t.klaar()

## Een muzieknoot, en een stukje slijm voor het spoor.
func noot_img(kl: Array) -> Image:
	var t := Penseel.new(14, 16)
	t.ov(4.6, 12, 3.2, 2.6, kl, {"toon": 2}); t.st([[7.4, 11.6], [7.4, 2.4]], 1.8, kl, {"toon": 2, "lijn": false}); t.st([[7.4, 2.6], [12, 5.4]], 2.4, kl, {"toon": 2, "lijn": false})
	return t.klaar()

## Gevlochten riet voor de mand, om naast elkaar te leggen: elke streng gaat om de beurt over en onder een staander door.
func vlecht() -> Image:
	var img := Image.create_empty(16, 10, false, Image.FORMAT_RGBA8)
	for y in 10: for x in 16:
		var over := (x / 8 + y / 5) % 2 == 0
		var u := x % 8
		var v := y % 5
		var k: int = [2, 1, 1, 1, 1, 1, 1, 2][u] if over else [4, 3, 3, 2, 2, 3, 3, 4][u]
		if v == 0 and over and u in [2, 3, 4, 5]: k = 0
		if v == 4: k += 1
		img.set_pixel(x, y, P.HOUT[mini(k, 5)])
	return img

## De denkwolk: wat erin zit is een plaatje, nooit een woord.
func wolk() -> Image:
	var t := Penseel.new(72, 56)
	var r := [WIT, WIT, WIT, P.BLAUW[0], P.BLAUW[0]]
	for q in [[18, 32, 15, 14], [20, 20, 14, 13], [36, 16, 18, 13.6], [53, 20, 14, 13], [55, 33, 14, 14], [37, 40, 20, 13.6], [36, 28, 30, 18]]: t.ov(q[0], q[1], q[2], q[3], r, {"lijn": false, "glad": true})
	t.verf(Rect2i(0, 0, 72, 56), func(x: int, y: int, k: Color) -> Color: return P.BLAUW[0] if t._haal(x, y + 2) == null or t._haal(x - 2, y) == null else k)
	return t.klaar()
func wolkje(r: float) -> Image:
	var m := int(r * 2 + 4)
	var t := Penseel.new(m, m)
	t.ov(m / 2.0, m / 2.0, r, r, [WIT, WIT, WIT, P.BLAUW[0]], {"toon": 2})
	return t.klaar()

## Het picknickkleed, schuin van voren.
func kleed() -> Image:
	var t := Penseel.new(96, 38)
	t.vh([[13, 2], [92, 2], [83, 35], [3, 35]], P.WITHOUT, {"toon": 0})
	for rij in 5: for kol in 9:
		if (rij + kol) % 2: continue
		var y0 := 2.0 + rij * 6.6
		var y1 := y0 + 6.6
		var r0 := func(y: float) -> float: return lerpf(13, 3, (y - 2.0) / 33.0)
		var b := func(y: float) -> float: return lerpf(79, 80, (y - 2.0) / 33.0) / 9.0
		t.vh([[r0.call(y0) + kol * b.call(y0), y0], [r0.call(y0) + (kol + 1) * b.call(y0), y0], [r0.call(y1) + (kol + 1) * b.call(y1), y1], [r0.call(y1) + kol * b.call(y1), y1]], P.ROOD, {"toon": 1, "lijn": false, "glad": true, "op": true})
	return t.klaar()
