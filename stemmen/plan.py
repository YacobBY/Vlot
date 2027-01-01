#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""plan.py bedenk <uit.json> <zaden van> <tot> <wie-nr> ...    stemmen laten bedenken uit de beschrijving (geen voorbeeld)
plan.py zeg <uit.json> <ronde> <wie-nr[:zin,zin]> ...            de zinnen laten zeggen met de gekozen stem (ankers/<wie>-<nr>.flac); een zin met een r na een klinker in zes spellingen
<wie-nr> mag ook een spel zijn (hup) of een figuur (krul). De spellingen en lang() komen uit spreek.py van Los."""
import sys, re, json, os
sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER)
from rollen import R, SPELLEN
NL = " Native Dutch from the Netherlands. Clean close-mic studio recording, no music."; RR = r"(?<=[aeiouéj])r(?![aeiouéj])"
def lang(t, f=1.0): n = max(1, len(re.findall(r"aai|ooi|oei|eeu|ieu|ij|ei|au|ou|ui|oe|ie|eu|aa|ee|oo|[aeiouyé]", t.lower()))); return round((.85 if n == 1 else .62 + .235 * n) * f, 1)
laag, hoog = lambda s: re.search(r"\b(low|deep)\b", s["toon"]), lambda s: re.search(r"\b(high|tiny)\b", s["toon"])
def blijft(s): return " The voice stays low the whole time, never high, never shrill." if laag(s) else " The voice stays high and light the whole time." if hoog(s) else ""
def wie(k, i): s = R[k]["stemmen"][i - 1]; h = s.get("hij", R[k]["hij"]); return f"{s['stem']} {h} keeps {'her' if h == 'She' else 'his'} own voice from the reference the whole time, also when {h.lower()} is sad or excited.{blijft(s)}{NL}"
def regel(naam, zaad, algemeen, stukken, cfg, ref, tempo=1.0):
    st = [s if isinstance(s, (int, float)) else (s[0], round(lang(s[1], *s[2:3]) * tempo, 1), s[1]) for s in stukken] + [.5]
    vel = lambda f: "\n".join(f"[{s:.1f} seconds pause]" if isinstance(s, (int, float)) else f"({s[0] if f else 'Natural clear speech.'}) [{s[1]:.1f} seconds duration] {s[2]}" for s in st); t = " ".join(s[2] for s in st if not isinstance(s, (int, float)))
    return dict(naam=naam, zaad=zaad, tekst=t, doel=t, sec=round(sum(s if isinstance(s, (int, float)) else s[1] for s in st), 1), cfg=cfg, ref=ref, regie=f"GENERAL: {algemeen}\nSCRIPT:\n{vel(1)}", neutraal=f"GENERAL: One speaker, clear close-mic speech, no music.\nSCRIPT:\n{vel(0)}")
cfg = lambda s: s.get("cfg", 1.6 if laag(s) else 1.9)      # een lage stem schiet omhoog als hij de regie te sterk volgt
MILD = ["relaxed and friendly", "with a small smile", "curious", "warm and lively", "thoughtful", "pleased"]
def toon(s, stukken, mild=False): return [x if isinstance(x, (int, float)) else [f"{s['toon']}; {MILD[n % 6] if mild else x[0]}", *x[1:]] for n, x in enumerate(stukken)]
def spellingen(u):
    na = lambda f: lambda t: re.sub(RR, f, t, flags=re.I); kort = lambda t: re.sub(r"(?<![aeiou])([aeo])r(?=[bcdfghklmnpstvwz])", r"\1rre", t, flags=re.I); U = [u]
    for f in (na("р"), na("r'r"), na("ŕ"), na("rĕ"), lambda t: na("р")(kort(t))):
        v = u | {k: f(u[k]) if k == "tekst" else re.sub(r"(?<=seconds duration\] )(.*)", lambda m: f(m[1]), u[k]) for k in ("tekst", "regie", "neutraal")}
        if v["tekst"] not in [q["tekst"] for q in U]: U.append(v)
    return U
def namen(A):
    for a in A:
        a, _, z = a.partition(":"); m = re.fullmatch(r"(\w+?)(?:-(\d))?", a)
        for k in SPELLEN.get(m[1], [m[1]]):
            for i in ([int(m[2])] if m[2] else range(1, len(R[k]["stemmen"]) + 1)): yield k, i, z.split(",") if z else list(R[k]["zinnen"])
if __name__ == "__main__":
    wat, uit = sys.argv[1:3]; P = []
    if wat == "bedenk":
        van, tot = map(int, sys.argv[3:5])
        for k, i, _ in namen(sys.argv[5:]): s = R[k]["stemmen"][i - 1]; P += [regel(f"{k}-{i}", z, s["stem"] + blijft(s) + NL, toon(s, s.get("proef", R[k]["proef"]), True), s.get("cfg0", 2.0), None, s.get("proef_tempo", s.get("tempo", 1.0))) for z in range(van, tot + 1)]
    else:
        ro = int(sys.argv[3]); A = json.load(open(HIER + "/gekozen.json"))
        for k, i, Z in namen(sys.argv[4:]):
            s = R[k]["stemmen"][i - 1]; a = A[f"{k}-{i}"]["pad"]
            for z in Z:
                u = regel(f"{k}-{i}-{z}", 0, wie(k, i), toon(s, s.get("zinnen", R[k]["zinnen"])[z]), cfg(s), f"{HIER}/ankers/{k}-{i}.flac", s.get("tempo", 1.0)) | {"anker": a}; S = spellingen(u); n = int(os.environ.get("N_R", 2)) if len(S) > 1 else int(os.environ.get("N", 6))
                P += [v | {"zaad": ro * 1000 + 100 * j + q} for j, v in enumerate(S) for q in range(1, n + 1)]
    json.dump(P, open(uit, "w"), ensure_ascii=False, indent=1); print(len(P), "opnamen,", round(sum(q["sec"] for q in P)), "tellen geluid")
