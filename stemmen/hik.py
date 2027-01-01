#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""hik.py <spel>: zet een echt hikje in elke opname waar in de tekst «, hik,» staat (de eigenaar, 1 januari 2027: geen woord, een hikje).
De stem zegt het woord hik gewoon mee: zo blijft de zin heel. Een klankenherkenner (dezelfde als in oor.py, hier op de processor) zoekt de h, de i en de k van dat woord,
het woord gaat eruit, en op die plek komt het hikje. Het is voor iedereen hetzelfde: zo staat het in het verhaal. Nodig: HF_HOME zoals in basis.sh.
Een opname die al een hikje heeft draagt het merk hik=ja en wordt overgeslagen.   hik.py proef <uit.wav> maakt alleen het hikje, om te horen."""
import sys, os, re, json, glob, subprocess
import numpy as np, soundfile as sf
from scipy.signal import lfilter
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = os.environ.get("SPELLEN", os.path.dirname(HIER) + "/spellen"); HIK = r",\s*hik\s*,\s*"
def hikje(sr):
    """Een piepje dat omhoog schiet en ineens ophoudt, met een hapje adem ervoor."""
    n = int(.13 * sr); t = np.arange(n) / sr; u = t / t[-1]; f0 = 290 * 2.15 ** (u ** .7); fase = 2 * np.pi * np.cumsum(f0) / sr; x = sum(np.sin(k * fase) / k ** 1.1 for k in range(1, 13))
    def galm(x, f, b): r = np.exp(-np.pi * b / sr); return lfilter([1 - r], [1, -2 * r * np.cos(2 * np.pi * f / sr), r * r], x)
    y = (galm(x, 470, 110) + .5 * galm(x, 1950, 220) + .25 * galm(x, 2900, 300)) * np.minimum(1, t / .016) * np.minimum(1, (t[-1] - t) / .005) * (.5 + .5 * u); y /= np.abs(y).max()
    a = galm(np.random.default_rng(3).standard_normal(int(.04 * sr)), 1600, 1400); a = a / np.abs(a).max() * np.hanning(len(a)) * .1
    return np.concatenate([a, y])
KLINKER = set("aeiouyɑɔəɛɪɐøœʏæʌʊ")
def sterkte(x, sr, van, tot):
    """het stilste moment tussen van en tot (tellen)"""
    h = int(.005 * sr); a, b = int(max(0, van) * sr), int(min(len(x) / sr, max(tot, van + .02)) * sr); e = [np.sqrt(np.mean(x[i:i + 2 * h] ** 2)) for i in range(a, max(a + 1, b - 2 * h), h)]; return (a + int(np.argmin(e)) * h + h) / sr if e else van
def plek(G, x, sr):
    """G = [(klank, tel)]. Geeft (begin, eind) van het woord hik: de eerste k van de zin, met de klinker en de h ervoor. eind None = de zin houdt daar op."""
    k = next((n for n, (c, _) in enumerate(G) if c == "k" and n > 1 and G[n - 1][0][0] in KLINKER), None)
    if k is None: return None
    v = k - 1; h = v - 1 if G[v - 1][0] in ("h", "ɦ") else None; voor = G[(h if h is not None else v) - 1][1] if (h if h is not None else v) > 0 else 0.0; eerste = G[h][1] if h is not None else G[v][1] - .05
    begin = sterkte(x, sr, max(voor + .04, eerste - .12), eerste + .01); eind = None if k == len(G) - 1 else sterkte(x, sr, G[k][1] + .035, max(G[k][1] + .05, G[k + 1][1] - .015))
    return begin, eind
def zet(x, sr, begin, eind):
    hard = float(np.sqrt(np.mean(x[np.abs(x) > np.abs(x).max() * .05] ** 2))); k = hikje(sr) * hard * 2.4; rust = lambda s: np.zeros(int(s * sr)); z = int(.006 * sr); a = int(begin * sr)
    voor = x[:a].copy(); voor[-z:] *= np.linspace(1, 0, z)
    if eind is None: return np.concatenate([voor, rust(.06), k, rust(.05)])
    na = x[int(eind * sr):].copy(); na[:z] *= np.linspace(0, 1, z); return np.concatenate([voor, rust(.06), k, rust(.10), na])
if __name__ == "__main__":
    if sys.argv[1] == "proef": sf.write(sys.argv[2], np.concatenate([np.zeros(4800), hikje(48000) * .5, np.zeros(4800)]), 48000); sys.exit()
    spel = sys.argv[1]; d = f"{SPEL}/{spel}/spel/stem/nl"; Z = {i: z for p in sorted(glob.glob(f"{SPEL}/{spel}/spel/*/zinnen.json")) for i, z in json.load(open(p)).get("zinnen", {}).items() if isinstance(z, dict) and re.search(HIK, z.get("tekst", ""))}
    merk = lambda p: "ja" in subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream_tags=hik:format_tags=hik", "-of", "csv=p=0", p], capture_output=True, text=True).stdout
    Z = {i: z for i, z in Z.items() if os.path.exists(f"{d}/{i}.ogg") and not merk(f"{d}/{i}.ogg")}
    if not Z: sys.exit()
    import torch, librosa; from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
    S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); T = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; M = Wav2Vec2ForCTC.from_pretrained(S).eval()
    for i in Z:
        x, sr = sf.read(f"{d}/{i}.ogg", dtype="float64", always_2d=True); x = x.mean(1); y = librosa.resample(x.astype("float32"), orig_sr=sr, target_sr=16000); y = np.concatenate([np.zeros(3200, "f4"), y, np.zeros(3200, "f4")]); y = (y - y.mean()) / (y.std() + 1e-7)
        with torch.no_grad(): a = M(torch.tensor(y)[None]).logits[0].argmax(-1).numpy()
        G = [(T[int(c)], n * .02 - .2 + .0125) for n, c in enumerate(a) if (n == 0 or c != a[n - 1]) and not T[int(c)].startswith("<") and T[int(c)] != "|"]; q = plek(G, x, sr)
        if q is None: print("KIJK geen hik gevonden in", i, "|", " ".join(c for c, _ in G), flush=True); continue
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-metadata", "hik=ja", "-c:a", "libvorbis", "-q:a", "4", f"{d}/{i}.ogg"], input=np.asarray(zet(x, sr, *q), "<f4").tobytes(), check=True)
        print(f"hikje in {i}: het woord stond van {q[0]:.2f} tot {'het eind' if q[1] is None else f'{q[1]:.2f}'} s", flush=True)
