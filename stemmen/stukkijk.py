# SPDX-License-Identifier: GPL-3.0-or-later
# stukkijk.py <spel> ...: hoort de klankenherkenner in elk los woord en elk stukje uit brokken.json de eerste en de laatste medeklinker? Draai vanuit de map van Vlot, met HF_HOME zoals in basis.sh.
import sys, os, re, json, importlib.util, numpy as np, soundfile as sf, torch, librosa
sys.path.insert(0, "stemmen"); import brok
from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
s = importlib.util.spec_from_file_location("klankoor", "spellen/los/gereedschap/stem/klankoor.py"); K = importlib.util.module_from_spec(s); s.loader.exec_module(K)
S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); T = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; m = Wav2Vec2ForCTC.from_pretrained(S).eval()
PLOF = {"t": "td", "d": "td", "k": "kɡcx", "p": "pb", "b": "pb", "s": "szʃ", "z": "szʃ", "f": "fv", "v": "fvʋw", "x": "xɣχçh", "ɣ": "xɣχçh", "n": "nŋɲm", "m": "mnŋ", "ŋ": "ŋnɲ", "l": "lɫ", "r": "rɾʁʀɹ", "ʋ": "ʋwv", "j": "ji", "h": "hɦ"}
def hoor(p):
    x, sr = sf.read(p, dtype="float32", always_2d=True); x = x.mean(1); y = librosa.resample(x, orig_sr=sr, target_sr=16000); y = np.concatenate([np.zeros(3200, "f4"), y, np.zeros(3200, "f4")]); y = (y - y.mean()) / (y.std() + 1e-7)
    with torch.no_grad(): a = m(torch.tensor(y)[None]).logits[0].argmax(-1).numpy()
    return K.kaal("".join(T[int(c)] for n, c in enumerate(a) if (n == 0 or c != a[n - 1]) and not T[int(c)].startswith("<") and T[int(c)] != "|")), len(x) / sr
for spel in sys.argv[1:]:
    L = []
    for naam, b in brok.stellen(spel).items():
        for q in b["stukken"]:
            if q[0]: L.append((q[0], q[1]))
    n = 0
    for plek, t in L:
        p = f"spellen/{spel}/spel/{plek}.ogg"
        if not os.path.exists(p): print("ONTBREEKT", p); continue
        doel = K.hoort(re.sub(r"[.,?!]", "", t)); h, duur = hoor(p); mis = []
        if doel and doel[-1] not in K.KLINKER and not (h and h[-1] in PLOF.get(doel[-1], doel[-1])): mis.append("eind")
        if doel and doel[0] not in K.KLINKER and not (h and h[0] in PLOF.get(doel[0], doel[0])): mis.append("begin")
        if mis: n += 1; print(f"MIST {','.join(mis):10} {spel} {plek:34} «{t}» moet {''.join(doel)} hoort {''.join(h)} ({duur:.2f} s)")
    print(spel, len(L), "stukjes,", n, "verdacht")
