# SPDX-License-Identifier: GPL-3.0-or-later
# woordkijk.py <map met woord.ogg> ...: klopt elk los woord met zijn naam? Draai vanuit de map van Vlot, met HF_HOME zoals in basis.sh. Schrijft wat er verdacht is, met wat de klankenherkenner hoort. (Gemaakt nadat de eigenaar "ka" hoorde voor kat: de knip zat voor de laatste klank.)
import sys, os, re, json, glob, importlib.util, numpy as np, soundfile as sf, torch, librosa
from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
s = importlib.util.spec_from_file_location("klankoor", "spellen/los/gereedschap/stem/klankoor.py"); K = importlib.util.module_from_spec(s); s.loader.exec_module(K)
S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); T = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; m = Wav2Vec2ForCTC.from_pretrained(S).eval()
GELIJK = {"t": "td", "d": "td", "k": "kɡcx", "p": "pb", "b": "pb", "s": "szʃ", "z": "szʃ", "f": "fv", "v": "fvʋw", "x": "xɣχçhk", "ɣ": "xɣχçh", "n": "nŋɲm", "m": "mnŋ", "ŋ": "ŋnɲ", "l": "lɫ", "r": "rɾʁʀɹ", "ʋ": "ʋwv", "j": "ji", "h": "hɦ"}
def hoor(p):
    x, sr = sf.read(p, dtype="float32", always_2d=True); x = x.mean(1); y = librosa.resample(x, orig_sr=sr, target_sr=16000); y = np.concatenate([np.zeros(3200, "f4"), y, np.zeros(3200, "f4")]); y = (y - y.mean()) / (y.std() + 1e-7)
    with torch.no_grad(): a = m(torch.tensor(y)[None]).logits[0].argmax(-1).numpy()
    return K.kaal("".join(T[int(c)] for n, c in enumerate(a) if (n == 0 or c != a[n - 1]) and not T[int(c)].startswith("<") and T[int(c)] != "|")), len(x) / sr
for d in sys.argv[1:]:
    F = sorted(glob.glob(d + "/*.ogg")); n = 0
    for p in F:
        w = os.path.basename(p)[:-4]
        if not re.fullmatch(r"[a-zéèë]+", w): continue
        doel = K.hoort(w); h, duur = hoor(p); mis = []
        if doel and doel[-1] not in K.KLINKER and not (h and h[-1] in GELIJK.get(doel[-1], doel[-1])): mis.append("eind")
        if doel and doel[0] not in K.KLINKER and not (h and h[0] in GELIJK.get(doel[0], doel[0])): mis.append("begin")
        if doel and doel[0] in K.KLINKER and h and h[0] not in K.KLINKER and len(h) > len(doel): mis.append("ervoor")
        v = K.ver(doel, h)
        if mis or v > 1.5: n += 1; print(f"MIST {','.join(mis) or 'anders':12} {w:12} moet {''.join(doel):10} hoort {''.join(h):12} ver {v} ({duur:.2f} s)", flush=True)
    print(d, len(F), "woorden,", n, "verdacht")
