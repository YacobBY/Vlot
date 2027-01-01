#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""kies.py anker <spel> <map> ...     uit de bedachte stemmen per figuur drie kiezen die goed zijn en ver uit elkaar liggen -> ankers/<wie>-<nr>.flac
kies.py zwak <spel> <map> ...      alleen opschrijven welke zinnen nog meer opnamen nodig hebben -> tmp/stemmen/zwak-<spel>.txt
kies.py menu <spel> <map> ...      per zin de beste opname -> tmp/stemmen/keuze/<wie>-<nr>.flac, en daarna wie.json en keuze-<spel>.html (met bouw.py van Los)
keus.json: {"krul-1": 7} = dat anker, {"krul-1-gevoel": 1203} = die opname; gaat altijd voor."""
import sys, os, json, itertools, subprocess, base64, re, glob
import numpy as np, soundfile as sf
sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER); WORTEL = os.path.dirname(HIER); TMP = WORTEL + "/tmp/stemmen"
from rollen import R, SPELLEN; from plan import wie, cfg; from oor import kaal, fout
lees = lambda p, anders=None: json.load(open(p)) if os.path.exists(p) else anders
def schrijf(d, p): json.dump(d, open(p + ".nieuw", "w"), ensure_ascii=False, indent=1); os.replace(p + ".nieuw", p)
def even_hard(w, sr, doel=-20.0):
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[i:i + h] ** 2)) for i in range(0, max(1, len(w) - h), h)]); aan = np.flatnonzero(e > e.max() * 10 ** (-40 / 20)); w = w[max(0, aan[0] * h - 2 * h):(aan[-1] + 9) * h].copy(); f = sr // 120
    w[:f] *= np.linspace(0, 1, f); w[-3 * f:] *= np.linspace(1, 0, len(w[-3 * f:])); w *= 10 ** (doel / 20) / np.sqrt(np.mean(e[e > e.max() * .1] ** 2)); p = np.abs(w).max(); return w if p < .9 else np.tanh(w / p * 1.2) / np.tanh(1.2) * .9
def buiten(f0, b): return 12 if not f0 else max(0, 12 * np.log2(b[0] / f0), 12 * np.log2(f0 / b[1]))
kort = lambda p: re.sub(r"^.*tmp/stemmen/", "", p or "")      # een oude lijst heeft het hele pad, een nieuwe alleen het eind
def cijfer(q):
    """eerst elk woord goed, heel en zonder ruis; dan hoe Nederlands; dan hoeveel de stem beweegt (vlak = voorgelezen)"""
    return (-2.5 - 5 * min(1, q["wer"]) if q["wer"] else 0) - .3 * q["uitspraak"] + 1.2 * q["lp"] - 1.5 * q["afgekapt"] - 1.0 * (not q["klaar"]) + .15 * min(q["spreiding"], 6) - (1.2 if q["spreiding"] < 1.5 else 0) - .08 * max(0, q["ruis"] + 42)
def haal(mappen):
    H = {}
    for m in mappen:
        for q in lees(f"{TMP}/{m}/luister.json", []): H.setdefault(q["naam"], []).append(q | {"v": np.array(q["stem"]), "wer": round(fout(kaal(q["doel"]), kaal(q["hoor"])), 2)})
    return H
def anker(spel, mappen):
    H, K = haal(mappen), lees(HIER + "/keus.json", {}); os.makedirs(HIER + "/ankers", exist_ok=True); A = lees(HIER + "/gekozen.json", {})
    for k in SPELLEN[spel]:
        T = []
        for i, s in enumerate(R[k]["stemmen"], 1):
            n = f"{k}-{i}"; L = [q | {"c": cijfer(q | {"wer": 0}) - 6 * q["wer"] - .45 * buiten(q["f0"], s["f0"])} for q in H.get(n, []) if q["duur"] > 5.1]; L = [q for q in L if q["zaad"] == K.get(n)] or sorted(L, key=lambda q: -q["c"])[:7]
            if not L: print("GEEN", n); continue
            T.append(L)
        ver = lambda a, b: (1 - float(a["v"] @ b["v"])) * 2.2 + min(8, abs(12 * np.log2(max(50, a["f0"]) / max(50, b["f0"])))) * .12
        best = max(itertools.product(*T), key=lambda S: sum(q["c"] for q in S) + (2 * min([ver(a, b) for a, b in itertools.combinations(S, 2)] or [0])))
        for q in best:
            w, sr = sf.read(q["pad"], dtype="float64"); w = even_hard(w, sr)[:int(sr * 14.9)]; w = w if len(w) > 5.1 * sr else np.concatenate([w, np.zeros(int(5.2 * sr) - len(w))]); sf.write(f"{HIER}/ankers/{q['naam']}.flac", w, sr, subtype="PCM_16"); A[q["naam"]] = {x: "tmp/stemmen/" + kort(q[x]) if x == "pad" else q[x] for x in ("zaad", "pad", "f0", "spreiding", "tempo", "hees", "helder", "wer", "uitspraak", "hoor", "stem")}
            print(f"{q['naam']:13} poging {q['zaad']:3} f0 {q['f0']:3} {R[k]['stemmen'][int(q['naam'][-1]) - 1]['f0']} beweegt {q['spreiding']:4} tempo {q['tempo']:4} hees {q['hees']:5} ruis {q['ruis']} wer {q['wer']} uitspraak {q['uitspraak']:5} | {q['hoor']}")
    schrijf(A, HIER + "/gekozen.json")
def zwak(spel, mappen): menu(spel, mappen, True)
def menu(spel, mappen, alleen_zwak=False):
    H, K, A = haal(mappen), lees(HIER + "/keus.json", {}), lees(HIER + "/gekozen.json", {}); os.makedirs(TMP + "/keuze", exist_ok=True); Z, V, W, M = [], [], lees(HIER + "/wie.json", {"uitleg": "Kandidaten. Zo in te voegen in gereedschap/stem/wie.json van een spel: voorbeeld = de stem die het programma zelf bedacht (geen mens), cfg = hoe sterk het de regie volgt, wie = zo beschreven aan Humaneness. beschrijving = alleen de stem."}), lees(HIER + "/metingen.json", {})
    E = lees(TMP + "/gekozen-h1.json", {}); H = {n: [q for q in L if kort(q.get("anker", E.get(n.rsplit("-", 1)[0], {}).get("pad"))) == kort(A.get(n.rsplit("-", 1)[0], {}).get("pad"))] for n, L in H.items()}      # alleen wat met de stem van nu is ingesproken
    for nr, k in enumerate(SPELLEN[spel], 1):
        rijen = []
        for i, s in enumerate(R[k]["stemmen"], 1):
            n = f"{k}-{i}"; G, P = [], []
            if n not in A: continue
            if not any(H.get(f"{n}-{z}") for z in R[k]["zinnen"]): print("nog niets ingesproken met de stem van nu:", n); Z += [f"{n}:{z}" for z in R[k]["zinnen"]]; continue
            av = np.array(A[n]["stem"]); mid = np.median([q["f0"] for z in R[k]["zinnen"] for q in H.get(f"{n}-{z}", []) if q["f0"]] or [200])
            for z in R[k]["zinnen"]:
                doel = " ".join(x[1] for x in R[k]["zinnen"][z] if not isinstance(x, (int, float))); L = [q for q in H.get(f"{n}-{z}", []) if q["doel"] == doel]
                if not L: continue
                c = lambda q: (1e3 if q["zaad"] == K.get(f"{n}-{z}") else 0) + cijfer(q) + 2.5 * float(q["v"] @ av) - .12 * max(0, abs(12 * np.log2(q["f0"] / mid)) - 5 if q["f0"] else 7) - (.3 * max(0, buiten(q["f0"], s["f0"]) - 2) if q["f0"] else .5); q = max(L, key=c); w, sr = sf.read(q["pad"], dtype="float64"); G += [even_hard(w, sr), np.zeros(int(.45 * sr))]; P.append(q)
                M[f"{n}-{z}"] = {"poging": q["zaad"], "pogingen": len(L), "gehoord": q["hoor"], "wer": q["wer"], "uitspraak": q["uitspraak"], "f0": q["f0"], "cijfer": round(c(q), 2), "beweegt": q["spreiding"], "tempo": q["tempo"], "hees": q["hees"], "zelfde_stem": round(float(q["v"] @ av), 2), "ruis": q["ruis"]}
                if q["wer"] or q["uitspraak"] > .27 * len(re.sub("[^a-z]", "", q["doel"].lower())) or M[f"{n}-{z}"]["zelfde_stem"] < .5 or q["spreiding"] < 2 or q["afgekapt"] or (q["f0"] and buiten(q["f0"], s["f0"]) > 3): Z.append(f"{n}:{z}")
                if q["wer"]: print("KIJK", f"{n}-{z}", "|", q["doel"], "|", q["hoor"])
            if len(P) < len(R[k]["zinnen"]): print("nog niet compleet:", n); continue
            g = f"{TMP}/keuze/{n}.flac"; sf.write(g, np.concatenate(G[:-1]), sr, subtype="PCM_16"); rijen.append(dict(naam=f"{R[k]['naam'].split()[-1]} {i}", wat=s["wat"], geluid=g)); W[n] = dict(voorbeeld=f"ankers/{n}.flac", cfg=cfg(s), wie=wie(k, i), beschrijving=s["stem"], in_het_kort=s["wat"], spel=spel)
        if rijen: V.append(dict(id=k, t=f"{nr}. {R[k]['naam']}: {R[k]['wie']}", uitleg=R[k]["uitleg"], rijen=rijen, knoppen=["Geen van deze, maak er meer"]))
    open(f"{TMP}/zwak-{spel}.txt", "w").write(" ".join(Z) + "\n"); print("zwak:", len(Z), *Z)
    if alleen_zwak: return
    nu, was = sum(len(q["rijen"]) for q in V), open(f"{HIER}/keuze-{spel}.html").read().count("class='pk' data-n") if os.path.exists(f"{HIER}/keuze-{spel}.html") else 0
    if nu + len(V) < was: print(f"keuze-{spel}.html blijft zoals hij was: nu maar {nu} stemmen"); return      # nooit een vol menu door een half vervangen
    schrijf(W, HIER + "/wie.json"); schrijf(M, HIER + "/metingen.json"); schrijf({"vragen": V}, f"{TMP}/vragen-{spel}.json"); u = f"{TMP}/keuze-{spel}.html"; subprocess.run([sys.executable, HIER + "/keuzemenu.py", f"{TMP}/vragen-{spel}.json", u], check=True)
    h = open(u).read().replace("'Los: '", f"'Stemmen voor {spel.capitalize()}: '"); b = "data:image/png;base64," + base64.b64encode(open(u[:-5] + ".png", "rb").read()).decode(); assert u[:-5] + ".png" in h; h = h.replace(u[:-5] + ".png", b)
    vast = "@layer basis{:root{color-scheme:light dark;--font-sans:system-ui,sans-serif;--font-mono:ui-monospace,monospace;--foreground:light-dark(#1d1b18,#ece8e1);--muted-foreground:light-dark(#6b655c,#a39c90);--border:light-dark(#d8d2c6,#45413a);--card:light-dark(#fff,#24221f);--primary:light-dark(#2f6f4f,#7cc79f);--primary-foreground:light-dark(#fff,#10241a);--ring:#3b82f6;--radius:8px}html{background:light-dark(#faf8f4,#1a1816)}body{max-width:760px;margin:0 auto!important;padding:20px 16px 60px}}"
    h = h.replace("<style>", f"<title>Stemmen voor {spel.capitalize()}</title><meta name='viewport' content='width=device-width,initial-scale=1'><style>{vast}", 1).replace("<body>", f"<body><section><h3>Stemmen voor {spel.capitalize()}</h3><p>Bij elke stem hoor je dezelfde drie zinnen: een gewone, een grappige en een met veel gevoel. Tik op een afspeelknop, en kies dan per figuur een stem.</p></section>", 1)
    open(f"{HIER}/keuze-{spel}.html.nieuw", "w").write(h); os.replace(f"{HIER}/keuze-{spel}.html.nieuw", f"{HIER}/keuze-{spel}.html"); print(f"keuze-{spel}.html klaar:", len(V), "figuren,", sum(len(q["rijen"]) for q in V), "stemmen", len(h) // 1024, "KB")
if __name__ == "__main__": {"anker": anker, "menu": menu, "zwak": zwak}[sys.argv[1]](sys.argv[2], sys.argv[3:])
