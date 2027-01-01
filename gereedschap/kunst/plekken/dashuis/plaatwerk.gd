# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Platen op elkaar, en de kleine dieren van het dorp van Los, pixel voor pixel: een kikker, een muis, een mol en een slak. Ze kijken naar jou.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")

const OOG := Color("#4A3F47")

## Platen over elkaar, van achter naar voren: [[plaat, dx, dy], ...].
static func stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx + l[0][1], l[0][0].dy + l[0][2], 1, 1)
	for q in l: r = r.merge(Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in l: img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func spiegel(p: Art.Plaat) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	img.flip_x()
	return Art.Plaat.new(img, -p.dx - img.get_width() + 1, p.dy)

const KIKKER := {"n": Color("#4A7A5C"), "g": Color("#80B477"), "h": Color("#ABD48C"), "H": Color("#C9E6A0"), "w": Color("#FFFDF6"), "k": OOG, "y": Color("#F4F0BC"), "Y": Color("#DEDB9C"), "r": Color("#E0879E")}
const KOP := ["..nnn.....nnn..", ".nhwkn...nkwhn.", ".nhkkn...nkkhn.", ".nhhhnnnnnhhhn.", "nHHhhhhhhhhhHHn", "nhhhhhhhhhhhhhn", "nhnhhhhhhhhhnhn"]

## 0 kijkt over een rand, 1 knippert, 2 kwaakt, 3 springt.
static func kikker(k := 0) -> Art.Plaat:
	var rij: Array = KOP.duplicate()
	match k:
		0: rij += ["nghnnnnnnnnnhgn", ".nggyyyyyyyggn.", ".nnnYYYYYYYnnn.", "nhhn.......nhhn", ".nn.........nn."]
		1:
			rij[1] = ".nhhhn...nhhhn."
			rij[2] = ".nnnnn...nnnnn."
			rij += ["nghnnnnnnnnnhgn", ".nggyyyyyyyggn.", ".nnnYYYYYYYnnn.", "nhhn.......nhhn", ".nn.........nn."]
		2: rij += ["ngnnnnnnnnnnngn", ".ngyyyyyyyyygn.", ".nyyyyyyyyyyyn.", "nhnyyyyyyyyynhn", ".nnYyyyyyyyYnn.", "...nYYYYYYYn...", "....nnnnnnn...."]
		3: rij += ["nhhnrrrrrrrnhhn", ".nhhnrrrrrnhhn.", "..nhhnnnnnhhn..", ".nhhyyyyyyyhhn.", "nhhnyyyyyyynhhn", "nhn.nYYYYYn.nhn", "nn.nhgnnnghn.nn", "..nhgn...nghn..", "..nhn.....nhn..", ".nhgn.....nghn.", "nhhhn.....nhhhn", "nnnn.......nnnn"]
	return Teken.vel(rij, KIKKER)

const MUIS := {"n": Color("#77635F"), "b": Color("#D9C6BE"), "d": Color("#BDA79F"), "p": Color("#F3A9BA"), "P": Color("#E0879E"), "k": OOG, "w": Color("#FFF6E6"), "c": Color("#F7CFA0"), "o": Color("#E8A878"), "O": Color("#AE6A4C"), "e": Color("#E2C094"), "E": Color("#9A7450")}

## Een muis met een steelpannetje op haar kop en een lepel. 0 staat, 1 zwaait, 2 alleen haar kop (achter iets vandaan).
static func muis(k := 0) -> Art.Plaat:
	var kop := ["......nnnnnn........", "....nnccccoonn......", "...ncccoooooOOnnnnn.", "...ncoooooooOOEEEEEn", "...nooooooooOOnnnnn.", "..nnnOOOOOOOOnnn....", ".nbbbnnnnnnnnbbbn...", "nbppbnbbbbbbnbppbn..",
		"nbpPbbbbbbbbbbPpbn..", ".nbbbbkbbbbkbbbbn...", "..nbbbkbbbbkbbbn....", "..nbpbbbPPbbbpbn....", "...nbbbbnnbbbbn....."]
	if k == 2: return Teken.vel(kop + ["....nbbbbbbbbn......", "...nnnnnnnnnnnn....."], MUIS)
	if k == 0: return Teken.vel(kop + ["....nnbbbbbbnn......", "...nbbwwwwwwbbn.ee..", "..nbnbwwwwwwbnbneee.", "..nbnbwwwwwwbnbbEe..", "...nnbwwwwwwbnnnE...", "....nbbbbbbbbn..E...", "....npPn..nPpn..E..."], MUIS)
	return Teken.vel([".................ee.", "................eeee"] + [kop[0].substr(0, 17) + "ee.", "....nnccccoonn...E..", "...ncccoooooOOnnnEn.", "...ncoooooooOOEEEEEn"] + kop.slice(4, 9) + [".nbbbbkbbbbkbbbbnbn.", "..nbbbkbbbbkbbbnbbn.", "..nbpbbbPPbbbpbnbn..", "...nbbbbnnbbbbnbn..."] + ["....nnbbbbbbnnbn....", "...nbbwwwwwwbbn.....", "..nbnbwwwwwwbn......", "..nbnbwwwwwwbn......", "...nnbwwwwwwbn......", "....nbbbbbbbbn......", "....npPn..nPpn......"], MUIS)

const MOL := {"n": Color("#4F475C"), "M": Color("#8A7F96"), "m": Color("#716680"), "L": Color("#A59BB0"), "k": Color("#3E3546"), "w": Color("#FFFDF6"), "p": Color("#FBCBD5"), "P": Color("#E0879E")}

static func mol(_k := 0) -> Art.Plaat:
	return Teken.vel(["....nnnnnnn....", "..nnLLLLLMMnn..", ".nMLLLLMMMMMMn.", ".nMMMMMMMMMMMn.", "nMMMwkMMMwkMMMn", "nMMMkkMMMkkMMMn", "nmMMMMpppMMMMmn", "nmMMMpPPPpMMMmn", "nmmMMMpppMMMmmn", ".nmmMMwMwMMmmn.", "nppnmmMMMmmnppn", "pPpPnmmmmmnPpPp", ".ppp.nnnnn.ppp."], MOL)

const SLAK := {"n": Color("#8A6650"), "s": Color("#F8E4BD"), "S": Color("#E2C290"), "r": Color("#DB8A5E"), "R": Color("#BC6F58"), "o": Color("#FBC97F"), "k": OOG, "P": Color("#E0879E")}

## Een slak die naar links kruipt.
static func slak(_k := 0) -> Art.Plaat:
	return Teken.vel([".k...k...............", ".s...s....nnnnn......", "..s.ss..nnrrrrrnn....", "..sss..nrrooooorRn...", ".sssss.nroorrroorRn..", "ssksssnrrorRRrrorRn..", "ssssPsnrrorRorrorRn..", "sssssSnrroorrroorRn..", ".sssSSnnrroooorrRRn..", "..sssssSnRRRRRRRRnss.", "...nssssssssssssssSSs", "....nnnnnnnnnnnnnnnn."], SLAK)

const STOOM := {"w": Color("#FFFEFA"), "v": Color("#F0EAF0"), "s": Color("#DAD3E3")}

## Een pluimpje stoom uit een tuit, naar rechtsboven. Twee standen.
static func pluim(k := 1) -> Art.Plaat:
	return Teken.vel([["...........www..", "..........wwwww.", ".........vwwwwww", ".........svwwwww", "......ww..svvww.", ".....wwww..sss..", "....vwwwww......", "....svwwww......", "..w..svvw.......", ".www..ss........", "vwww............", "svw.............", "ss.............."],
		[".............ww.", "............wwww", "............vwww", ".......www..svw.", "......wwwww..s..", ".....vwwwww.....", ".....svwwww.....", "......svvw......", "..ww...ss.......", ".wwww...........", "vwwww...........", "svww............", ".ss............."]][k - 1], STOOM, 0, -13)
