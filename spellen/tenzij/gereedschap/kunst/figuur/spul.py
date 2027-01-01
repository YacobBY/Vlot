# SPDX-License-Identifier: GPL-3.0-or-later
"""Tekent het kleine spul dat nog nergens stond (32 x 32, in de stijl van de tas van Leesspel) en zet alles wat de speler kan pakken op een vel: spel/beeld/spul.png + .json.
   python3 spul.py <map met losse plaatjes van Leesspel: ../../../../../leesspel/spel/beeld> <uit: ../../../spel/beeld> [kijkvel.png]
Wat uit Leesspel komt (GPL-3.0, zelfde eigenaar) staat in VAN_LEESSPEL. Elke plaat staat met zijn voet midden onder: dx = -breed / 2, dy = -hoog."""
import json, sys
from PIL import Image, ImageDraw

VAN_LEESSPEL = {"emmer": "tas/emmer_leeg", "ladder": "tas/laddertje", "bal": "tas/bal", "kussen": "tas/kussen_ster", "bel": "tas/belletje", "brood": "tas/brood", "gieter": "tas/gieter", "sjaal": "tas/sjaal",
    "zaklamp": "tas/zaklamp", "slee": "tas/slee", "spiegel": "tas/glas", "veer": "tas/veer", "kaas": "tas/kaas", "wortel": "tas/wortel", "schepnet": "tas/visnet", "bril": "tas/bril", "touw": "tas/touw",
    "stopbord": "tas/stopbord", "hoed": "tas/hoed", "paraplu": "tas/paraplu", "ballon": "tas/ballon", "sleutel": "tas/sleutel_goud", "brief": "tas/brief", "bord": "tas/leeg_bord", "verrekijker": "tas/verrekijker",
    "hamer": "tas/hamer", "trui": "tas/doek", "hengel": "tas/hengel", "kaars": "tas/kaars_aan", "schelp": "tas/schelp", "kwast": "tas/kwast", "kaart": "tas/kaart_heel"}

def h(s): return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5)) + (255,)

def vorm(teken, maat=32, keer=8):
    """Tekent groot en maakt het klein met een vaste kleur per pixel: elke laag is [kleur, f(ImageDraw)]; daarna een donkere rand eromheen."""
    i = Image.new("RGBA", (maat, maat), (0, 0, 0, 0))
    for kleur, f in teken:
        m = Image.new("L", (maat * keer, maat * keer), 0); f(ImageDraw.Draw(m), keer)
        m = m.resize((maat, maat), Image.BOX).point(lambda v: 255 if v > 118 else 0)
        i.paste(Image.new("RGBA", (maat, maat), h(kleur)), (0, 0), m)
    return i

def omlijn(i, rand):
    b, hg = i.size; p = i.load(); uit = i.copy(); u = uit.load()
    for y in range(hg):
        for x in range(b):
            if p[x, y][3]: continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < b and 0 <= y + dy < hg and p[x + dx, y + dy][3]: u[x, y] = h(rand); break
    return uit

E = lambda *a: (lambda d, k: d.ellipse([q * k for q in a], fill=255))
P = lambda *a: (lambda d, k: d.polygon([q * k for q in a], fill=255))
R = lambda *a: (lambda d, k: d.rounded_rectangle([q * k for q in a[:4]], a[4] * k, fill=255))
L = lambda w, *a: (lambda d, k: d.line([q * k for q in a], fill=255, width=int(w * k), joint="curve"))

def teken():
    uit = {}
    # een koekenpan, schuin van boven, met zijn steel naar rechts omhoog
    uit["koekenpan"] = omlijn(vorm([["#5A5768", L(3.4, 20, 15, 30, 7)], ["#8B4A3A", L(3.4, 24, 12, 29.5, 7.6)], ["#B96A4E", L(1.2, 24.4, 11, 29, 7.2)], ["#4C4A5A", E(1.5, 11, 24, 28)], ["#6E6C80", E(1.5, 9.5, 24, 25.6)],
        ["#3B3947", E(3.6, 11.6, 22, 23.8)], ["#4F4D60", E(5.2, 14.6, 21, 23.4)], ["#8E8CA2", L(1.1, 6, 15, 10, 12.6, 14, 12)]]), "#2B2936")
    # een vis, nat en verbaasd
    uit["vis"] = omlijn(vorm([["#4E8FB0", P(21, 17, 30.5, 9.5, 28.6, 17, 30.5, 25)], ["#3C7798", P(24, 17, 30, 23.5, 27.4, 17)], ["#4E8FB0", P(10, 11, 15, 5.5, 20, 11.5)], ["#6DB3CE", E(1.5, 9.4, 25, 25)], ["#A9DCE6", E(3, 10.4, 20, 18)], ["#6DB3CE", E(5, 13.5, 25, 23.6)],
        ["#E9F6F2", E(3.4, 18, 20, 24.6)], ["#4E8FB0", P(13, 18.6, 19, 17, 17.6, 23)], ["#FFFFFF", E(4.6, 12.4, 10.4, 18)], ["#26303C", E(6, 13.8, 9.4, 17)], ["#C05B58", E(1.4, 18.4, 4.2, 21)]]), "#23485C")
    # een laars, rood, met een gele rand
    uit["laars"] = omlijn(vorm([["#C9453F", P(8, 4, 18, 4, 18.4, 19, 27, 21.5, 28.5, 27, 8, 27)], ["#E4685A", P(9, 5, 14, 5, 14.4, 20, 21, 22, 22, 24.4, 9, 24.4)], ["#F3B64B", R(7, 2.6, 19, 7, 1)], ["#FFD97A", R(8, 3.4, 15, 5.2, .5)], ["#5A3038", R(7, 26, 29, 29.4, 1)],
        ["#F7A493", L(1.1, 11, 9, 11, 18)]]), "#58222A")
    # een badeend, die vindt dat hij een dier is
    uit["badeend"] = omlijn(vorm([["#F2B632", P(20, 17, 30, 13, 28, 22)], ["#FFD24A", E(5, 14, 28, 28.6)], ["#FFE384", E(7.5, 15.4, 22, 22)], ["#F2B632", E(12, 18, 24, 26)], ["#FFD24A", E(13, 18, 23, 24.6)], ["#FFD24A", E(3.4, 4, 17, 17.4)], ["#FFE384", E(5.4, 5, 13, 11)],
        ["#E8773C", P(0.6, 11, 6, 9.4, 6.4, 14, 2, 14.4)], ["#F59A58", P(1, 11, 6, 9.6, 6, 11.6)], ["#FFFFFF", E(7, 7.4, 11.4, 12)], ["#2B2936", E(7.8, 8.4, 10.6, 11.6)]]), "#7A4A1E")
    # een dik boek
    uit["boek"] = omlijn(vorm([["#2F6E73", P(3, 11, 20, 5, 29, 9, 29, 22, 12, 28.6, 3, 24)], ["#F4ECD8", P(12.4, 17, 28, 11, 28, 20.6, 12.4, 27)], ["#D9CDB4", L(.8, 13, 20, 28, 14.2)], ["#D9CDB4", L(.8, 13, 23, 28, 17)], ["#3F8D90", P(3, 11, 20, 5, 29, 9, 12, 15.4)],
        ["#7CC0BC", L(1, 5, 11, 20, 6)], ["#F3C65A", P(13, 9.6, 18, 7.8, 21.4, 9.4, 16, 11.4)], ["#245558", P(3, 11.6, 12, 15.6, 12, 28, 3, 23.6)]]), "#1D3B40")
    # een plank op wieltjes
    uit["rolplank"] = omlijn(vorm([["#4A4658", E(4.6, 20, 11.4, 27)], ["#4A4658", E(20.6, 20, 27.4, 27)], ["#E9E3D2", E(6.6, 22, 9.4, 25)], ["#E9E3D2", E(22.6, 22, 25.4, 25)], ["#8A8798", R(6, 18.6, 26, 21, 1)], ["#E07A3E", P(0.8, 12.4, 4, 15.4, 28, 15.4, 31.2, 12.4, 30, 17.6, 26, 20, 6, 20, 2, 17.6)],
        ["#F6A766", L(1.2, 3, 15, 5, 16.6, 27, 16.6, 29, 15)]]), "#3A2430")
    # een puntzak friet
    uit["friet"] = omlijn(vorm([["#F1BE3E", P(7, 15, 9, 3, 12, 3, 12, 15)], ["#FFD766", P(11, 15, 12.4, 1.6, 15.6, 1.6, 15.4, 15)], ["#F1BE3E", P(15, 15, 17, 2.6, 20, 3.4, 18.6, 15)], ["#FFD766", P(18.6, 15, 22, 4.4, 24.6, 5.4, 22, 16)], ["#E4A52E", P(5, 14, 5, 6, 8, 5.6, 9, 14)],
        ["#F9F4E6", P(4, 12, 26, 12, 16.6, 30, 13.4, 30)], ["#D9574C", P(6.6, 17, 23.4, 17, 21.4, 21, 8.6, 21)], ["#D9574C", P(10.2, 24, 19.8, 24, 18.2, 27, 11.8, 27)], ["#FFFFFF", L(1, 6, 13, 24, 13)]]), "#6B4630")
    # een stuk zeep dat glijdt
    uit["zeep"] = omlijn(vorm([["#E79AB0", R(4, 12, 28, 25, 5)], ["#F7C3CF", R(4, 10.4, 28, 22, 5)], ["#FFE3E8", R(7, 12, 21, 15, 1.4)], ["#FFFFFF", E(20, 4, 27, 11)], ["#DDF1F6", E(21.4, 5.4, 25.6, 9.6)], ["#FFFFFF", E(14, 6, 18, 10)]]), "#8C4F63")
    # een toeter
    uit["toeter"] = omlijn(vorm([["#D99A2E", L(3, 3, 21, 20, 17)], ["#F4CB58", L(1.6, 3, 20.4, 20, 16.4)], ["#D99A2E", P(16, 14, 29, 5, 29, 28, 17, 20)], ["#F4CB58", P(17, 14.4, 28, 7, 28, 22, 18, 18.4)], ["#FFE9A0", P(19, 14, 27, 8.4, 27, 13)], ["#8A5A22", E(25.6, 5, 31, 28)], ["#5E3A1C", E(27, 8, 30.4, 25)],
        ["#C9453F", E(1, 18, 6, 24)]]), "#55361A")
    # een wekker
    uit["wekker"] = omlijn(vorm([["#C9584A", E(4, 3, 13, 11)], ["#C9584A", E(19, 3, 28, 11)], ["#7A3F3A", L(2.4, 8, 26, 5.6, 30)], ["#7A3F3A", L(2.4, 24, 26, 26.4, 30)], ["#4F8A87", E(4, 6, 28, 29)], ["#7FB3AC", E(5, 7, 24, 24)], ["#FFF8E8", E(7, 9, 25, 26)], ["#3E2A33", L(1.4, 16, 18, 16, 11.6)], ["#3E2A33", L(1.4, 16, 18, 20.6, 19.4)],
        ["#C9453F", E(15, 16.6, 17.4, 19)]]), "#2E3B40")
    # een plant in een pot, voor als hij van de grond gaat
    uit["plant"] = omlijn(vorm([["#4C8A55", P(15, 18, 3, 12, 6, 4, 14, 10)], ["#6BAA66", P(15, 17, 5, 11, 7, 6, 14, 11)], ["#4C8A55", P(16, 18, 29, 13, 27, 4, 17, 10)], ["#6BAA66", P(17, 16, 27, 11, 25.6, 6, 18, 11)], ["#5C9C5C", P(15, 18, 12, 2, 16, 0.6, 20, 3, 17, 18)], ["#8CC57E", L(1.2, 15.6, 15, 15.6, 3)],
        ["#C97B4E", P(7, 19, 25, 19, 22.6, 30.4, 9.4, 30.4)], ["#E29A68", P(8, 19, 15, 19, 14, 30, 10.4, 30)], ["#A85F3B", R(6, 17.4, 26, 21.4, .6)]]), "#33402F")
    # een kartonnen doos
    uit["doos"] = omlijn(vorm([["#C99A62", P(2, 10, 16, 5, 30, 10, 30, 25, 16, 30.6, 2, 25)], ["#E0B87E", P(2, 10, 16, 15.4, 16, 30.6, 2, 25)], ["#B3834C", P(30, 10, 16, 15.4, 16, 30.6, 30, 25)], ["#F0D09C", P(2, 10, 16, 5, 30, 10, 16, 15.4)], ["#FFF0CE", P(8, 7.8, 11.6, 6.6, 25, 11.8, 21.6, 13.2)]]), "#5C3F26")
    # een stempel
    uit["stempel"] = omlijn(vorm([["#9A5B3A", E(10, 1, 22, 12)], ["#C68559", E(11.6, 2, 18, 7.6)], ["#9A5B3A", P(13.6, 10, 18.4, 10, 20, 20, 12, 20)], ["#7A4530", R(5, 19, 27, 25, 1)], ["#B97A52", R(6, 19.6, 22, 21.4, .5)], ["#C9453F", R(5, 25, 27, 28.4, .6)]]), "#3E2620")
    # een kaartje aan een touwtje
    uit["kaartje"] = omlijn(vorm([["#8A6A4A", L(1.6, 16, 10, 12, 4, 18, 1.6, 21, 5, 17, 10)], ["#F6ECD4", P(6, 13, 11, 8.6, 21, 8.6, 26, 13, 26, 29, 6, 29)], ["#FFFBF0", P(7.4, 14, 11.6, 10, 20.4, 10, 24.6, 14, 24.6, 26, 7.4, 26)], ["#C9453F", E(14, 10.4, 18, 14.4)], ["#A89A88", L(1.3, 10, 18.6, 22, 18.6)], ["#A89A88", L(1.3, 10, 22.4, 19, 22.4)]]), "#6B5443")
    # een paperclip
    uit["paperclip"] = omlijn(vorm([["#8E93AE", L(1.7, 10, 22, 10, 12, 12, 9, 16, 9, 18, 12, 18, 24, 16, 27, 14, 27, 12.6, 25, 12.6, 15)], ["#D6DAEA", L(.8, 10, 21, 10, 12, 12, 9.4, 15, 9.2)]]), "#4A4E66")
    # een marmeren neus, zonder gezicht
    uit["neus"] = omlijn(vorm([["#B9B3C6", P(13, 11, 18, 11, 21, 21, 19, 25, 11, 25, 9.6, 21)], ["#DAD5E4", P(13.6, 12, 16, 12, 17, 22, 11.6, 23, 11, 21)], ["#8F88A2", E(11, 22, 14.4, 24.6)], ["#8F88A2", E(16.4, 22, 19.4, 24.6)]]), "#5B5470")
    # een vinger met inkt eraan
    uit["inkt"] = omlijn(vorm([["#6C6480", R(10, 12, 21, 31, 5)], ["#8C86A0", R(11, 13, 16, 31, 3)], ["#23233A", E(5, 1, 26, 17)], ["#23233A", E(2, 11, 8, 17)], ["#23233A", E(23, 10, 30, 16)], ["#4A4A72", E(9, 3, 15, 8)], ["#8A8AB4", E(10, 4, 13, 6.4)]]), "#15151F")
    # een krijtje
    uit["krijt"] = omlijn(vorm([["#F4F1EA", L(7, 8, 24, 23, 9)], ["#FFFFFF", L(2.4, 7.4, 21.6, 21.4, 8)], ["#D5CFC6", L(1.8, 11, 26, 25.6, 11.6)]]), "#6C6470")
    return uit

def snij(i):
    d = i.getbbox(); return i.crop(d)

if __name__ == "__main__":
    bron, uit = sys.argv[1], sys.argv[2]
    j = json.load(open(bron + "/gemeen.json"))["platen"]; vel = Image.open(bron + "/gemeen.png").convert("RGBA")
    platen = {n: snij(i) for n, i in teken().items()}
    for n, v in VAN_LEESSPEL.items():
        q = j[v]; platen[n] = snij(vel.crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + q["h"])))
    g = sys.argv[2] + "/../plekken/gevonden/dingen"                   # de losse handschoen uit het magazijn, zonder zijn voetje
    q = json.load(open(g + ".json"))["platen"]["handschoen#0"]; platen["handschoen"] = snij(Image.open(g + ".png").convert("RGBA").crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + 26)))
    B, x, y, rij, plek = 256, 1, 1, 0, {}
    for n, i in sorted(platen.items(), key=lambda q: -q[1].height):
        if x + i.width + 1 > B: x = 1; y += rij + 1; rij = 0
        plek[n] = (x, y); x += i.width + 1; rij = max(rij, i.height)
    groot = Image.new("RGBA", (B, y + rij + 1), (0, 0, 0, 0))
    for n, i in platen.items(): groot.paste(i, plek[n])
    groot.save(uit + "/spul.png", optimize=True)
    json.dump({"platen": {n: {"x": plek[n][0], "y": plek[n][1], "b": i.width, "h": i.height, "dx": -(i.width // 2), "dy": -i.height} for n, i in sorted(platen.items())}}, open(uit + "/spul.json", "w"), indent=0)
    print(len(platen), "dingen,", groot.size)
    if len(sys.argv) > 3:
        S, W, x, y = 4, 1400, 6, 6; k = Image.new("RGBA", (W, 1600), (196, 214, 190, 255)); d = ImageDraw.Draw(k)
        for n, i in sorted(platen.items()):
            if x + 32 * S > W: x = 6; y += 32 * S + 20
            k.paste(i.resize((i.width * S, i.height * S), 0), (x, y), i.resize((i.width * S, i.height * S), 0)); d.text((x, y + 32 * S), f"{n} {i.width}x{i.height}", fill=(0, 0, 0)); x += 32 * S + 10
        k.crop((0, 0, W, y + 32 * S + 24)).save(sys.argv[3])
