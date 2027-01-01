#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""brok.py: zinnen die in stukjes uit elkaar moeten kunnen, losse woorden en lettergrepen, uit spellen/<spel>/spel/stem/brokken.json (daar staat hoe).
  brok.py plan <spel> <uit.json>     wat er nog niet is, als lijst voor motor.py
  brok.py zet <spel> <map>           knipt van elk stel de beste poging op de stiltes -> spellen/<spel>/spel/<plek>.ogg, en schrijft in stem/echt.json wat een echte stem is
Een stel wordt in een keer gezegd, met een stilte tussen de stukjes: dan blijft het een stem, met een wijsje."""
import sys, os, re, json, subprocess
sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER); SPEL = os.environ.get("SPELLEN", os.path.dirname(HIER) + "/spellen")
from rollen import R
lees = lambda p, anders=None: json.load(open(p)) if os.path.exists(p) else anders
def stellen(spel):
    """naam -> {wie, regie, keer, rust, stukken: [[plek of "", tekst], ...], heel, los}; los = alleen het laatste stukje telt"""
    B, U = lees(f"{SPEL}/{spel}/spel/stem/brokken.json", {}), {}
    for n, b in B.get("brokken", {}).items(): U["brok-" + n] = b
    for plek, W in B.get("woorden", {}).items():
        for w, t in W.items(): U[f"woord-{plek.replace('/', '_')}-{w}"] = dict(wie="lees", regie="reading one short word aloud, natural and crisp, falling tone", keer=.8 if re.search("aa|ee|oo", t.lower()) else .65, rust=.5, stukken=[["", "Daar staat:"], [f"{plek}/{w}", t.rstrip(".") + "."]], los=True)
    for plek, W in B.get("lettergrepen", {}).items():
        for w, L in W.items(): U[f"greep-{plek.replace('/', '_')}-{w}"] = dict(wie="lees", regie="saying one word slowly, clapping its syllables one by one, clear and friendly", keer=.75, rust=.5, stukken=[[f"{plek}/{w}_{i + 1}", t + ("." if i == len(L) - 1 else ",")] for i, t in enumerate(L)])
    return U
plekken = lambda b: [q[0] for q in b["stukken"] if q[0]] + ([b["heel"]] if b.get("heel") else []) + list(b.get("meng", {}))
def plan(spel, uit):
    from plan import regel, spellingen; K, W, P = lees(HIER + "/keuze.json", {}), lees(HIER + "/wie.json"), []; echt = lees(f"{SPEL}/{spel}/spel/stem/echt.json", [])      # wat er al ligt kan ook geplakt zijn
    for naam, b in stellen(spel).items():
        if b["wie"] not in K or all(p in echt and os.path.exists(f"{SPEL}/{spel}/spel/{p}.ogg") for p in plekken(b)): continue
        n = K[b["wie"]]; k, nr = n.split("-"); s = R[k]["stemmen"][int(nr) - 1]; st = []
        for i, (_, t, *kk) in enumerate(b["stukken"]): st += ([b.get("rust", .5)] if i else []) + [["calm, clear and warm, announcing" if b.get("los") and i == 0 else f"{s['toon']}; {b['regie']}", t, 1.0 if b.get("los") and i == 0 else kk[0] if kk else b.get("keer", 1.0)]]
        S = spellingen(regel(naam, 0, W[n]["wie"], st, W[n]["cfg"], f"{HIER}/{W[n]['voorbeeld']}", 1.0)); aantal = 4 if len(S) > 1 else 12
        P += [v | {"zaad": 100 * j + q} for j, v in enumerate(S) for q in range(1, aantal + 1)]
    json.dump(P, open(uit, "w"), ensure_ascii=False, indent=1); print(len({q["naam"] for q in P}), "stellen,", len(P), "opnamen")
def knip(w, sr, rust=.2, onder=-36):
    """Waar klinkt er iets? Geeft [(van, tot), ...] in monsters; een stilte korter dan `rust` hoort bij het stukje"""
    import numpy as np
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[i:i + h] ** 2)) for i in range(0, len(w) - h, h)]); aan = np.flatnonzero(e > e.max() * 10 ** (onder / 20)); S = []
    for a in aan:
        if S and a - S[-1][1] <= rust * 100: S[-1][1] = a
        else: S.append([a, a])
    return [(max(0, a - 3) * h, min(len(w), (b + 6) * h)) for a, b in S if b - a >= 4]
def ogg(w, sr, pad):
    import numpy as np; os.makedirs(os.path.dirname(pad), exist_ok=True); w = w.copy(); f = sr // 150; w[:f] *= np.linspace(0, 1, f); w[-3 * f:] *= np.linspace(1, 0, 3 * f)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", pad], input=np.asarray(w, "<f4").tobytes(), check=True)
def klank(pad, sr):
    import numpy as np; return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", pad, "-f", "f32le", "-ac", "1", "-ar", str(sr), "-"], capture_output=True, check=True).stdout, "<f4").astype("float64")
def zet(spel, map_):
    import numpy as np, soundfile as sf; from kies import cijfer, even_hard; from oor import kaal, fout; K, G, H = lees(HIER + "/keuze.json", {}), lees(HIER + "/gekozen.json"), {}; T = stellen(spel); d = f"{SPEL}/{spel}/spel"; echt = lees(d + "/stem/echt.json", []); mis = []
    for q in lees(map_ + "/luister.json"): H.setdefault(q["naam"], []).append(q | {"wer": 0 if q["uitspraak"] <= .6 else round(fout(kaal(q["doel"]), kaal(q["hoor"])), 2)})
    for naam, L in H.items():
        b = T.get(naam)
        if not b: continue
        v = np.array(G[K[b["wie"]]]["stem"]); goed = None
        for q in sorted(L, key=lambda q: -(cijfer(q) + 2.5 * float(np.array(q["stem"]) @ v))):
            w, sr = sf.read(q["pad"], dtype="float64"); w = even_hard(w, sr)
            for onder in (-36, -32, -40): S = knip(w, sr, min(.2, .55 * b.get("rust", .5)), onder); ok = len(S) >= 2 if b.get("los") else len(S) == len(b["stukken"]) or len(b["stukken"]) == 1 and len(S) > 0; S = [(S[0][0], S[-1][1])] if ok and len(b["stukken"]) == 1 else [S[0], S[-1]] if ok and b.get("los") else S; \
                goed = (q, w, sr, S) if ok and goed is None else goed
            if goed: break
        if not goed: mis.append(naam); print("NIET TE KNIPPEN", naam); continue
        q, w, sr, S = goed
        for (p, *_), (a, z) in zip(b["stukken"], S):
            if p: x = w[a:z]; ogg(even_hard(x, sr) if b.get("los") else x, sr, f"{d}/{p}.ogg"); echt.append(p)
        if b.get("heel"): ogg(w, sr, f"{d}/{b['heel']}.ogg"); echt.append(b["heel"])
        for p, delen in b.get("meng", {}).items():               # [0, "stem/klank/s", 1]: stukje 0, dan die klank, dan stukje 1. Een losse klank kan de stem zelf niet zeggen
            uit = []
            for x in delen:
                y = w[S[x][0]:S[x][1]] if isinstance(x, int) else klank(f"{d}/{x}.ogg", sr)
                uit += [y] if not uit else [np.zeros(int(sr * .05)), y]
            ogg(np.concatenate(uit), sr, f"{d}/{p}.ogg"); echt.append(p)
        if q["wer"]: print("KIJK", naam, "|", q["doel"], "|", q["hoor"], "| uitspraak", q["uitspraak"])
    json.dump(sorted(set(echt)), open(d + "/stem/echt.json", "w"), indent=0); print(len(H) - len(mis), "stellen gezet,", len(mis), "niet te knippen")
if __name__ == "__main__": {"plan": plan, "zet": zet}[sys.argv[1]](*sys.argv[2:])
