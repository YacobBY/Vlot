#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Twee open modellen die geluid herkennen luisteren mee: AST noemt wat het hoort, CLAP zegt hoe goed een omschrijving past. Naar oren.py van Baab; OREN = de map met de twee modellen.

    oren.py                          alles waar hieronder een omschrijving bij staat        oren.py boink schaar_1     alleen deze
CLAP krijgt alle omschrijvingen van de lijst te zien. Staat de goede in de eerste drie, dan is het geluid te herkennen; dat zegt meer dan het getal zelf.
Het is een hint en geen oordeel. Nodig: numpy, onnxruntime, tokenizers, transformers (OREN_PYTHON = een python waar die in zitten), en ffmpeg. Alles op de processor, niets online.
"""
import json, os, subprocess, sys, warnings
warnings.filterwarnings('ignore'); os.environ['TRANSFORMERS_VERBOSITY'] = 'error'
import numpy as np, onnxruntime
from tokenizers import Tokenizer
from transformers.audio_utils import mel_filter_bank, spectrogram, window_function
HIER = os.path.dirname(os.path.abspath(__file__)); GELUID = os.environ.get('GELUID', os.path.join(HIER, '../../kast/geluid')); M = os.environ.get('OREN', os.path.join(HIER, '../../tmp/oren-modellen'))
AST, CLAP = M + '/ast-finetuned-audioset-10-10-0.4593', M + '/clap-htsat-unfused'
WAT = json.load(open(os.path.join(HIER, 'oren.json'))); DOEL = WAT.pop('_ast')
NIET = {'eng': 'scary horror sound', 'schel': 'a harsh piercing shrill noise', 'schot': 'a gunshot or explosion'}
o = onnxruntime.SessionOptions(); o.intra_op_num_threads = 1; o.inter_op_num_threads = 1; open_ = lambda b: onnxruntime.InferenceSession(b, o, providers=['CPUExecutionProvider'])
ast, clap, tekst_, tok = open_(AST + '/onnx/model_quantized.onnx'), open_(CLAP + '/onnx/audio_model.onnx'), open_(CLAP + '/onnx/text_model_quantized.onnx'), Tokenizer.from_file(CLAP + '/tokenizer.json')
naam = {int(k): v.split(',')[0] for k, v in json.load(open(AST + '/config.json'))['id2label'].items()}
mel_a = mel_filter_bank(257, 128, 20, 8000, 16000, norm=None, mel_scale='kaldi', triangularize_in_mel_space=True); mel_c = mel_filter_bank(513, 64, 50, 14000, 48000, norm='slaney', mel_scale='slaney')
def lees(n, hz): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(GELUID, n + '.ogg'), '-f', 'f32le', '-ac', '1', '-ar', str(hz), '-'], capture_output=True, check=True).stdout, '<f4')
ruis = np.random.default_rng(1)
def lang(x, hz):
    """Tien tellen: het geluidje twee keer, in een stille kamer. Steeds herhalen zou er een ritme van maken, en dan hoort AST muziek."""
    n = 10 * hz; x = x * 0.3 / (np.abs(x).max() + 1e-9); uit = ruis.normal(size=n).astype(np.float32) * 1e-4
    if len(x) > 4.5 * hz: m = min(n, len(x)); uit[:m] += x[:m]; return uit
    y = np.interp(np.arange(int(len(x) * 1.04)) / 1.04, np.arange(len(x)), x)
    for z, t in ((x, 0.7), (y, 5.3)): a = int(t * hz); uit[a:a + len(z)] += z[:n - a]
    return uit
een = lambda v: v / np.linalg.norm(v)
def noemt(n, hoeveel=4):
    x = lang(lees(n, 16000), 16000)
    b = spectrogram(x.astype(np.float64), window_function(400, 'hann', periodic=False), 400, 160, 512, power=2.0, center=False, preemphasis=0.97, mel_filters=mel_a, log_mel='log', mel_floor=1.192092955078125e-07, remove_dc_offset=True).T
    b = (np.pad(b, ((0, max(0, 1024 - len(b))), (0, 0)))[:1024] + 4.2677393) / (4.5689974 * 2); k = 1 / (1 + np.exp(-ast.run(None, {'input_values': b[None].astype(np.float32)})[0][0])); return [(naam[i], float(k[i])) for i in np.argsort(-k)]
def tekst(t): return een(tekst_.run(None, {'input_ids': np.array([tok.encode(t).ids], np.int64)})[0][0])
def klank(n):
    x = lang(lees(n, 48000), 48000)
    return een(clap.run(None, {'input_features': spectrogram(x.astype(np.float64), window_function(1024, 'hann'), 1024, 480, power=2.0, mel_filters=mel_c, log_mel='dB').T[None, None].astype(np.float32)})[0][0])
T = {k: tekst(v) for k, v in WAT.items()}; N = {k: tekst(v) for k, v in NIET.items()}; rang = []; AR = []
for n in sys.argv[1:] or WAT:
    k = n if n in WAT else n.rsplit('_', 1)[0]; bestand = n if os.path.exists(os.path.join(GELUID, n + '.ogg')) else n + '_1'; goed = []
    if not os.path.exists(os.path.join(GELUID, bestand + '.ogg')): print(n, 'is er niet'); continue
    v = klank(bestand); p = sorted(T, key=lambda q: -float(v @ T[q])); w = p.index(k) + 1 if k in p else 0; rang.append(w)
    A = noemt(bestand); goed = [(i + 1, q, s) for i, (q, s) in enumerate(A) if q in DOEL.get(k, [])][:1]; AR.append(goed[0][0] if goed else 999) if k in DOEL else None
    print('%-16s %-34s plaats %2d  past %.2f  |  CLAP dacht: %s  |  AST: %s  |  %s' % (bestand, ('AST %s: plaats %d van 527' % (goed[0][1], goed[0][0])) if goed else '', w, float(v @ T[k]) if k in T else 0, ', '.join('%s %.2f' % (q, float(v @ T[q])) for q in p[:3]), ', '.join('%s %.2f' % q for q in A[:4]), ' '.join('%s %.2f' % (q, float(v @ t)) for q, t in N.items())), flush=True)
print('%d geluiden; de goede omschrijving stond %d keer bij de eerste drie en %d keer bij de eerste tien, van %d' % (len(rang), sum(0 < q <= 3 for q in rang), sum(0 < q <= 10 for q in rang), len(T)))
print('AST noemt iets dat goed is bij de eerste vijf: %d van %d; bij de eerste vijftien: %d' % (sum(q <= 5 for q in AR), len(AR), sum(q <= 15 for q in AR)))
