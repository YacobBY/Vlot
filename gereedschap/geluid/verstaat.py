#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zit er per ongeluk een woord in iets dat geen woorden mag hebben? Whisper luistert, in het Nederlands en het Engels; hoort hij iets, dan krijgt dat geluid een ander zaadje.

    verstaat.py                         het gefluister en het gerucht        verstaat.py sfeer/hal sfeer/straat      deze
"MUZIEK" of een zin over abonneren met weinig zekerheid zegt hij altijd als er geen spraak is; dat telt niet. Een echt zinnetje telt wel, ook als hij twijfelt: kinderen horen dat ook.
Nodig: numpy, faster-whisper met het model small (een eigen venv), en ffmpeg. Op de processor, niets online: HF_HUB_OFFLINE=1.
"""
import math, os, subprocess, sys
os.environ.setdefault('HF_HUB_OFFLINE', '1')
import numpy as np
from faster_whisper import WhisperModel
KAST = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../kast/geluid')
def lees(n): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(KAST, n + '.ogg'), '-f', 'f32le', '-ac', '1', '-ar', '16000', '-'], capture_output=True, check=True).stdout, '<f4').copy()
m = WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=2, local_files_only=True)
for n in sys.argv[1:] or ['fluister_1', 'fluister_2', 'fluister_3', 'fluister_4', 'gerucht']:
    for taal in ('nl', 'en'):
        s = list(m.transcribe(lees(n), language=taal, beam_size=3, vad_filter=False, condition_on_previous_text=False)[0])
        print('%-16s %s  ' % (n, taal) + (' / '.join('%r (zeker %.2f, geen spraak %.2f)' % (q.text.strip(), math.exp(q.avg_logprob), q.no_speech_prob) for q in s) or 'niets'), flush=True)
