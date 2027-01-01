#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""oor.py <map> ...: luistert elke opname uit motor.py na en zet het in <map>/luister.json:
  wer, lp = elk woord goed? en hoe zeker (Whisper large-v3-turbo, een stapel tegelijk)      uitspraak = hoe Nederlands, een gemiste r telt zwaar (klankoor.py van Los: wav2vec2 + espeak-ng)
  f0, spreiding, bereik = hoe hoog, en hoeveel de stem beweegt (halve tonen)                 tempo = lettergrepen per tel, stiltes niet meegeteld
  hees, helder = hoe schor (HNR, dB; laag = schor) en hoe licht de klank is (zwaartepunt, Hz)  ruis = wat er klinkt als hij zwijgt (dB onder de stem)      afgekapt, klaar
  stem = 192 getallen die de stem beschrijven (CAM++), om te zien of twee opnamen dezelfde stem zijn
Of het mooi is hoort alleen een mens. OOR_OP=cpu: op de processor, als de videokaart bezet is."""
import sys, os, re, json, importlib.util
import numpy as np, soundfile as sf
from concurrent.futures import ProcessPoolExecutor
OP = os.environ.get("OOR_OP", "cuda"); REEKS = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); LOS = os.environ.get("LOS_STEM", REEKS + "/spellen/los/gereedschap/stem"); CAM = os.environ.get("CAMPPLUS", REEKS + "/tmp/stemmen/campplus.onnx")      # campplus.onnx: CAM++ van 3D-Speaker
def kaal(t):
    """Zonder hoofdletters en leestekens, en wat hetzelfde klinkt hetzelfde geschreven: Whisper schrijft 2 voor twee, hee voor hé."""
    t = re.sub(r"[^a-z0-9 ]+", " ", t.lower().replace("é", "e").replace("è", "e").replace("ë", "e").replace("'s", "s").replace("’s", "s").replace("punt komma", "puntkomma").replace("punt-komma", "puntkomma"))
    for a, b in (("1", "een"), ("2", "twee"), ("3", "drie"), ("4", "vier"), ("10", "tien"), ("m+|h+m+", "mm"), ("hey|hee|hei", "he"), ("oh|ooh", "o"), ("eh|uh|euh", ""), ("s nachts", "snachts"), ("haha|ha", "")): t = re.sub(rf"\b(?:{a})\b", b, t)
    return t.split()
def fout(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        v, d[0] = d[0], i
        for j, y in enumerate(b, 1): v, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, v + (x != y))
    return d[-1] / max(1, len(a))
def maat(q):
    import parselmouth
    from scipy.signal import resample_poly
    x, sr = sf.read(q["pad"], dtype="float64", always_2d=True); x = x.mean(1); a = resample_poly(x, 1, sr // 16000); g = parselmouth.Sound(a, 16000); p = g.to_pitch_ac(0.01, 50, pitch_ceiling=650).selected_array; f = p["frequency"]; f = f[f > 0]
    if len(f) > 20: lo, hi = np.percentile(f, [25, 75]); p = g.to_pitch_ac(0.01, max(50, .65 * lo), pitch_ceiling=min(650, 1.9 * hi)).selected_array      # twee keer meten: anders springt een schorre stem een octaaf
    f = p["frequency"]; r = np.clip(p["strength"][f > 0], .01, .999); f = f[f > 0]; st = 12 * np.log2(f / np.median(f)) if len(f) > 5 else np.zeros(1); hard = np.sqrt(np.mean(x ** 2)) + 1e-9
    h = sr // 100; e = np.array([np.sqrt(np.mean(x[i:i + h] ** 2)) for i in range(0, len(x) - h, h)]) + 1e-7; top = np.percentile(e, 90); aan = e > top * 10 ** (-28 / 20); w = np.flatnonzero(aan); kern = e[w[0]:w[-1] + 1] if len(w) else e
    n = len(re.findall(r"aai|ooi|oei|eeu|ieu|ij|ei|au|ou|ui|oe|ie|eu|aa|ee|oo|[aeiouyé]", q["doel"].lower())); hnr = 10 * np.log10(r / (1 - r))
    F = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2; fr = np.fft.rfftfreq(len(x), 1 / sr); m = (fr > 80) & (fr < 8000)
    return a.astype("float32"), {"duur": round(len(x) / sr, 2), "praat": round(len(kern) / 100, 2), "f0": int(np.median(f)) if len(f) > 5 else 0, "spreiding": round(float(np.std(st)), 1), "bereik": round(float(np.percentile(st, 95) - np.percentile(st, 5)), 1), "tempo": round(n / max(.2, aan.sum() / 100), 1), "hees": round(float(np.median(hnr)), 1) if len(hnr) else 0, "helder": int((fr[m] * F[m]).sum() / F[m].sum()),
        "ruis": int(20 * np.log10(np.percentile(e, 4) / top)), "afgekapt": bool(np.sqrt(np.mean(x[-int(sr * .03):] ** 2)) > hard * .4)}
def fbank(a):
    import torch, torchaudio; f = torchaudio.compliance.kaldi.fbank(torch.as_tensor(a)[None] * 32768., num_mel_bins=80, dither=0., sample_frequency=16000); return (f - f.mean(0, keepdim=True)).numpy()
if __name__ == "__main__":
    import torch, onnxruntime as ort; from faster_whisper import WhisperModel; from faster_whisper.audio import pad_or_trim; from faster_whisper.tokenizer import Tokenizer; from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
    s = importlib.util.spec_from_file_location("klankoor", LOS + "/klankoor.py"); K = importlib.util.module_from_spec(s); s.loader.exec_module(K)
    W = WhisperModel(os.path.expanduser("~/.cache/huggingface/hub/models--mobiuslabsgmbh--faster-whisper-large-v3-turbo/snapshots/") + os.listdir(os.path.expanduser("~/.cache/huggingface/hub/models--mobiuslabsgmbh--faster-whisper-large-v3-turbo/snapshots/"))[0], **(dict(device="cuda", compute_type="float16") if OP == "cuda" else dict(device="cpu", compute_type="int8", cpu_threads=12))); T = Tokenizer(W.hf_tokenizer, W.model.is_multilingual, task="transcribe", language="nl")
    S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); V = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; M = Wav2Vec2ForCTC.from_pretrained(S).eval().to(OP, torch.float16 if OP == "cuda" else torch.float32)
    o = ort.SessionOptions(); o.intra_op_num_threads = 4; C = ort.InferenceSession(CAM, o, providers=["CPUExecutionProvider"]); ci = C.get_inputs()[0].name
    for m in sys.argv[1:]:
        L = json.load(open(m + "/log.json"))
        with ProcessPoolExecutor(10) as e: A = list(e.map(maat, L, chunksize=4))
        for b in range(0, len(L), 16):
            stuk = list(range(b, min(b + 16, len(L)))); enc = W.encode(np.stack([pad_or_trim(W.feature_extractor(A[i][0])) for i in stuk])); uit = W.model.generate(enc, [T.sot_sequence + [T.no_timestamps]] * len(stuk), beam_size=5, max_length=200, return_scores=True, suppress_blank=True, suppress_tokens=[-1])
            for i, r in zip(stuk, uit): z = r.sequences_ids[0]; L[i]["hoor"] = T.decode([t for t in z if t < T.eot]).strip(); L[i]["lp"] = round(r.scores[0] * len(z) / (len(z) + 1), 2); L[i]["wer"] = round(fout(kaal(L[i]["doel"]), kaal(L[i]["hoor"])), 2)
        for i, q in enumerate(L):
            a = np.concatenate([np.zeros(3200, "f4"), A[i][0], np.zeros(3200, "f4")]); a = (a - a.mean()) / (a.std() + 1e-7)
            with torch.no_grad(): g = M(torch.tensor(a)[None].to(OP, M.dtype)).logits[0].argmax(-1).cpu().numpy()
            g = [int(x) for n, x in enumerate(g) if n == 0 or x != g[n - 1]]; h = " ".join(V[x] for x in g if not V[x].startswith("<") and V[x] != "|"); q |= A[i][1]; q["klanken"] = h; q["uitspraak"] = K.ver(K.hoort(q["doel"]), K.kaal(h)); v = C.run(None, {ci: fbank(A[i][0])[None]})[0][0]; q["stem"] = [round(float(x), 3) for x in v / np.linalg.norm(v)]
        json.dump(L, open(m + "/luister.half", "w"), ensure_ascii=False); os.replace(m + "/luister.half", m + "/luister.json"); print(os.path.basename(m.rstrip("/")), len(L), "nageluisterd;", sum(q["wer"] == 0 for q in L), "woord voor woord goed", flush=True)
