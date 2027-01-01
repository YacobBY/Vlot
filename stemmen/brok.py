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
def knip(w, sr, n, los=False, onder=-38):
    """n stukjes, geknipt in de n - 1 langste stiltes: tussen twee stukjes laat de stem een halve tel vallen, en de stilte voor een p, t of k is korter. Geeft [(van, tot), ...] in monsters, of None.
    los: "Daar staat: Kat." Dan telt alleen de langste stilte die een halve tot twee tellen na het begin begint, en komen er twee stukjes uit: de aankondiging en het woord.
    (Eerst knipten we bij elke stilte van een vijfde tel. Bij kat, tak en mok is dat ook de stilte voor de laatste klank: de eigenaar hoorde "ka", 1 januari 2027.)"""
    import numpy as np
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[i:i + h] ** 2)) for i in range(0, len(w) - h, h)]); aan = np.flatnonzero(e > e.max() * 10 ** (onder / 20))
    if len(aan) < 4: return None
    G = [(b - a, a, b) for a, b in zip(aan, aan[1:]) if b - a > 12]
    if los: G = [g for g in G if 50 <= g[1] - aan[0] <= 190]; n = 2
    if len(G) < n - 1: return None
    K = sorted(sorted(G)[len(G) - (n - 1):], key=lambda g: g[1]) if n > 1 else []; r = [aan[0]] + [x for g in K for x in g[1:]] + [aan[-1]]
    return [(max(0, r[2 * i] - 3) * h, min(len(w), (r[2 * i + 1] + 7) * h)) for i in range(n)]
GELIJK = {"t": "td", "d": "td", "k": "kɡcx", "p": "pb", "b": "pb", "s": "szʃ", "z": "szʃ", "f": "fv", "v": "fvʋw", "x": "xɣχçhk", "ɣ": "xɣχçh", "n": "nŋɲm", "m": "mnŋ", "ŋ": "ŋnɲ", "l": "lɫ", "r": "rɾʁʀɹ", "ʋ": "ʋwv", "j": "ji", "h": "hɦ"}
_OOR = []
def oor():
    """De klankenherkenner van oor.py (wav2vec2 + espeak-ng), een keer geladen."""
    import torch, importlib.util
    if not _OOR:
        from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
        z = importlib.util.spec_from_file_location("klankoor", os.environ.get("LOS_STEM", os.path.dirname(HIER) + "/spellen/los/gereedschap/stem") + "/klankoor.py"); K = importlib.util.module_from_spec(z); z.loader.exec_module(K)
        S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); op = "cuda" if torch.cuda.is_available() and os.environ.get("OOR_OP", "cuda") == "cuda" else "cpu"
        _OOR.extend([K, {i: c for c, i in json.load(open(S + "/vocab.json")).items()}, Wav2Vec2ForCTC.from_pretrained(S).eval().to(op), op])
    return _OOR
def klanken(x, sr):
    """[(klank, tel)]: wat de herkenner hoort, en wanneer"""
    import numpy as np, torch, librosa; K, V, M, op = oor(); y = librosa.resample(np.asarray(x, "float32"), orig_sr=sr, target_sr=16000); y = np.concatenate([np.zeros(3200, "f4"), y, np.zeros(3200, "f4")]); y = (y - y.mean()) / (y.std() + 1e-7)
    with torch.no_grad(): a = M(torch.tensor(y)[None].to(op)).logits[0].argmax(-1).cpu().numpy()
    return [(k, n * .02 - .1875) for n, c in enumerate(a) if (n == 0 or c != a[n - 1]) and not V[int(c)].startswith("<") and V[int(c)] != "|" for k in K.kaal(V[int(c)])]
def moet(tekst): return oor()[0].hoort(re.sub(r"[.,?!…:]", "", tekst))
def mist(x, sr, tekst):
    """Hoort de herkenner in dit stukje zijn eerste en zijn laatste medeklinker? 0 = ja, 1 of 2 = zoveel ontbreken er (of er zit veel te veel in), 3 = hij hoort niets."""
    K = oor()[0]; h = [k for k, _ in klanken(x, sr)]; d = moet(tekst)
    if not h: return 3
    return int(bool(d) and d[-1] not in K.KLINKER and d[-1] not in "hɦ" and h[-1] not in GELIJK.get(d[-1], d[-1])) + int(bool(d) and d[0] not in K.KLINKER and h[0] not in GELIJK.get(d[0], d[0])) + int(len(h) > len(d) + 3)
def knip_op_klank(w, sr, teksten):
    """De stukjes, geknipt waar de herkenner het ene stukje hoort ophouden en het volgende beginnen: wat hij hoort gaat klank voor klank naast wat er moet staan. Tussen die twee klanken knippen we in de langste stilte.
    Zo maakt het niet uit of de stem midden in een stukje ook even wacht. Geeft [(van, tot), ...] in monsters, of None."""
    import numpy as np; K = oor()[0]; G = klanken(w, sr); D = [(k, i) for i, t in enumerate(teksten) for k in moet(t)]
    if not G or not D: return None
    n, m = len(D), len(G); C = np.zeros((n + 1, m + 1)); C[:, 0] = np.arange(n + 1) * .8; C[0, :] = np.arange(m + 1) * 1.0
    for i in range(1, n + 1):
        for j in range(1, m + 1): C[i, j] = min(C[i - 1, j] + .8, C[i, j - 1] + 1.0, C[i - 1, j - 1] + K.kost(D[i - 1][0], G[j - 1][0]))
    i, j, bij = n, m, [None] * m                                 # terug: bij welk stukje hoort elke gehoorde klank
    while i > 0 and j > 0:
        if C[i, j] == C[i - 1, j - 1] + K.kost(D[i - 1][0], G[j - 1][0]): bij[j - 1] = D[i - 1][1]; i -= 1; j -= 1
        elif C[i, j] == C[i - 1, j] + .8: i -= 1
        else: j -= 1
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[q:q + h] ** 2)) for q in range(0, len(w) - h, h)]); aan = np.flatnonzero(e > e.max() * 10 ** (-38 / 20)); stil = e <= e.max() * 10 ** (-38 / 20); R = [aan[0]]
    for s in range(len(teksten) - 1):
        voor = [G[q][1] for q in range(m) if bij[q] is not None and bij[q] <= s]; na = [G[q][1] for q in range(m) if bij[q] is not None and bij[q] > s]
        if not voor or not na or max(voor) >= min(na): return None
        a, b = max(0, int(max(voor) * 100) - 2), min(len(e) - 1, int(min(na) * 100) + 2); best = None; q = a
        while q <= b:                                            # de langste stilte tussen die twee klanken
            if stil[q]:
                z = q
                while z < len(e) - 1 and stil[z + 1] and z < b + 40: z += 1
                v = q
                while v > 0 and stil[v - 1] and v > a - 40: v -= 1
                if best is None or z - v > best[1] - best[0]: best = (v, z)
                q = z + 1
            else: q += 1
        if best is None: c = a + int(np.argmin(e[a:b + 1])); best = (c, c)      # geen stilte: het zachtste moment
        R += [best[0] - 1, best[1] + 1]
    R.append(aan[-1])
    return [(max(0, R[2 * i] - 3) * h, min(len(w), (R[2 * i + 1] + 7) * h)) for i in range(len(teksten))]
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
        for q in sorted(L, key=lambda q: -(cijfer(q) + 2.5 * float(np.array(q["stem"]) @ v))):      # de beste poging waarin elk stukje begint en eindigt zoals het moet; anders die met de minste missers
            w, sr = sf.read(q["pad"], dtype="float64"); w = even_hard(w, sr)
            for S in ([knip_op_klank(w, sr, [x[1] for x in b["stukken"]])] if len(b["stukken"]) > 1 else []) + [knip(w, sr, len(b["stukken"]), b.get("los", False))]:      # eerst op het gehoor, dan op de stiltes
                if not S: continue
                m = sum(mist(w[a:z], sr, t) for (p, t, *_), (a, z) in zip(b["stukken"], S) if p)
                if goed is None or m < goed[0]: goed = (m, q, w, sr, S)
            if goed and goed[0] == 0: break
        if not goed: mis.append(naam); print("NIET TE KNIPPEN", naam); continue
        m, q, w, sr, S = goed
        if m: print("KIJK", naam, "| een stukje begint of eindigt niet zoals het moet |", q["doel"], "|", q["hoor"])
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
