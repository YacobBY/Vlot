#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""neem.py: wat er gebeurt nadat de eigenaar een stem koos (neem.sh doet alles achter elkaar).
  neem.py keuze "<regel uit het menu>"      onthoudt de keuze in keuze.json: {"krul": "krul-2"}. Wat hij openliet of afwees blijft weg.
  neem.py plan <spel> <uit.json>            alle zinnen van de gekozen figuren in spellen/<spel>/spel/*/zinnen.json die nog geen opname hebben, als lijst voor motor.py
                                            (niet: een zin met "van": die is dezelfde opname, vlugger; en een zin met "brok": die zegt brok.py in stukjes)
  neem.py vlug <spel>                       zinnen met "van" en "vlug": dezelfde opname, zoveel keer zo vlug
  neem.py zet <spel> <map>                  per zin de beste opname -> spellen/<spel>/spel/stem/nl/<id>.ogg; wat twijfelachtig is staat erbij met KIJK
                                            Klopt elke klank (uitspraak), dan telt niet wat Whisper ervan maakt: een kort woord hoort hij vaak als Engels
Een andere stem gekozen? Dan gaan de oude opnamen van dat figuur vanzelf weg."""
import sys, os, re, json, glob, subprocess
sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER); SPEL = os.environ.get("SPELLEN", os.path.dirname(HIER) + "/spellen")
from rollen import R
OVER = [i for i in os.environ.get("OVER", "").split(",") if i]      # OVER=hup,nat stemmen/neem.sh hup "": die zinnen nog eens, vier keer zo vaak; de beste wint, ook van de vorige keer
lees = lambda p, anders=None: json.load(open(p)) if os.path.exists(p) else anders
# staat er bij een zin geen regie, dan speelt dit dier hem zoals het altijd doet
GEWOON = dict(enzo="light, quick and confidential, trailing off towards the end as if the rest is obvious", meeuw="eager and boastful, selling his story, a bit too late as always", zeehond="extremely polite and hospitable, slightly nervous",
    krantenjongen="shouting a headline in the street, proud and clear", reiger="stately and dignified, easily offended", otter="sunny, casual, always on his way", bever="precise and quick, counting the steps", haas="quick and casual, out of breath",
    geit="dry and flat, chewing", das="warm, calm and sleepy", eend="bright, loud and cheerful, sure of herself", bakker="warm, hearty, a little worried")
def zinnen(spel):
    """id -> zin, alleen van figuren met een gekozen stem"""
    K = lees(HIER + "/keuze.json", {}); return {i: z for p in sorted(glob.glob(f"{SPEL}/{spel}/spel/*/zinnen.json")) for i, z in lees(p).get("zinnen", {}).items() if isinstance(z, dict) and z.get("wie") in K and z.get("tekst") and not z.get("van") and not z.get("brok")}
def plan(spel, uit):
    from plan import regel, spellingen, cfg, wie; K, W, P = lees(HIER + "/keuze.json", {}), lees(HIER + "/wie.json"), []
    for i, z in zinnen(spel).items():
        if OVER and i not in OVER or not OVER and os.path.exists(f"{SPEL}/{spel}/spel/stem/nl/{i}.ogg"): continue
        n = K[z["wie"]]; k, nr = n.split("-"); s = R[k]["stemmen"][int(nr) - 1]; regie = z.get("regie") or GEWOON.get(z["wie"], "friendly, natural"); F = sorted(x[2] if len(x) > 2 else 1.0 for d in R[k]["zinnen"].values() for x in d if isinstance(x, list)); keer = z.get("keer") or (1.0 if "normal pace" in regie else F[len(F) // 2])
        t = re.sub(r"[()«»„”\"]", "", z["tekst"]).strip(); S = spellingen(regel(i, 0, W[n]["wie"], [[f"{s['toon']}; {regie.rstrip('.').replace('(', '').replace(')', '')}", t, keer]], W[n]["cfg"], f"{HIER}/{W[n]['voorbeeld']}", 1.0)); aantal = (2 if len(S) > 1 else 6) * (4 if OVER else 1); eerst = 50 if OVER else 0
        P += [v | {"zaad": 100 * j + q} for j, v in enumerate(S) for q in range(eerst + 1, eerst + aantal + 1)]
    json.dump(P, open(uit, "w"), ensure_ascii=False, indent=1); print(len({q["naam"] for q in P}), "zinnen,", len(P), "opnamen")
def zet(spel, *mappen):
    import numpy as np, soundfile as sf; from kies import cijfer, even_hard; from oor import kaal, fout; K, G, H = lees(HIER + "/keuze.json", {}), lees(HIER + "/gekozen.json"), {}; Z = zinnen(spel); d = f"{SPEL}/{spel}/spel/stem/nl"; os.makedirs(d, exist_ok=True)
    for q in [q for m in mappen for q in lees(m + "/luister.json")]: H.setdefault(q["naam"], []).append(q | {"wer": 0 if q["uitspraak"] <= .6 else round(fout(kaal(q["doel"]), kaal(q["hoor"])), 2)})
    vast = lees(f"{SPEL}/{spel}/spel/stem/vast.json", {})      # zinnen die met de hand gekozen of bijgeknipt zijn: daar blijft zet af (spel/stem/vast.json: id -> waarom)
    for i, L in H.items():
        if i not in Z or i in vast: continue
        v = np.array(G[K[Z[i]["wie"]]]["stem"]); q = max(L, key=lambda q: cijfer(q) + 2.5 * float(np.array(q["stem"]) @ v)); w, sr = sf.read(q["pad"], dtype="float64"); w = even_hard(w, sr)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", f"{d}/{i}.ogg"], input=np.asarray(w, "<f4").tobytes(), check=True)
        if q["wer"]: print("KIJK", i, "|", q["doel"], "|", q["hoor"])
    print(len(H), "zinnen in", d)
def vlug(spel):
    d = f"{SPEL}/{spel}/spel/stem/nl"
    for p in sorted(glob.glob(f"{SPEL}/{spel}/spel/*/zinnen.json")):
        for i, z in lees(p).get("zinnen", {}).items():
            if isinstance(z, dict) and z.get("van") and os.path.exists(f"{d}/{z['van']}.ogg"):
                subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{d}/{z['van']}.ogg", "-af", f"aresample=48000,asetrate=48000*{z.get('hoger', 1.12)},aresample=48000,atempo={z.get('vlug', 2.2) / z.get('hoger', 1.12):.3f}", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", f"{d}/{i}.ogg"], check=True); print("vlug:", i)
def weg(wie):
    """Dit figuur krijgt een andere stem: wat het met de oude zei gaat weg, dan wordt het opnieuw ingesproken."""
    for s in sorted(glob.glob(f"{SPEL}/*/spel")):
        W = [f"stem/nl/{i}" for p in glob.glob(f"{s}/*/zinnen.json") for i, z in lees(p).get("zinnen", {}).items() if isinstance(z, dict) and z.get("wie") == wie]; B = [b for b in lees(f"{s}/stem/brokken.json", {}).get("brokken", {}).values() if b["wie"] == wie]
        W += [p for b in B for p in [q[0] for q in b["stukken"] if q[0]] + [b["heel"]] * bool(b.get("heel")) + list(b.get("meng", {}))]; n = [p for p in W if os.path.exists(f"{s}/{p}.ogg")]; [os.remove(f"{s}/{p}.ogg") for p in n]
        if n: print(wie, len(n), "oude opnamen weg uit", os.path.basename(os.path.dirname(s)))
        if os.path.exists(f"{s}/stem/echt.json"): json.dump([p for p in lees(f"{s}/stem/echt.json") if p not in W], open(f"{s}/stem/echt.json", "w"), indent=0)
def keuze(regel_):
    K = lees(HIER + "/keuze.json", {})
    for k, v in re.findall(r"(\w+) = ([^;]*)", regel_):
        m = re.search(r"\b[A-Z]\w* (\d)\b", v)
        if k in R and m and 1 <= int(m[1]) <= len(R[k]["stemmen"]):
            if K.get(k) not in (None, f"{k}-{m[1]}"): weg(k)
            K[k] = f"{k}-{m[1]}"; print(k, "krijgt", K[k])
        else: print("geen stem gekozen voor", k, "|", v)
    json.dump(K, open(HIER + "/keuze.json", "w"), ensure_ascii=False, indent=1)
if __name__ == "__main__": {"keuze": keuze, "plan": plan, "zet": zet, "vlug": vlug}[sys.argv[1]](*sys.argv[2:])
