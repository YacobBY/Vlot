#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de bestanden in kast/geluid na zoals ze straks klinken (dus na het inpakken), en tekent ze. Naar keur.py van Leesspel.

    keur.py                  alles; laatste regel: GELUID GOED of GELUID FOUT; plaatjes in tmp/geluid/
    keur.py boink hal        alleen deze
Meten zegt: geen klikken, geen gaten, even hard, niet schel, hoorbaar op een telefoon. Of het mooi is zegt alleen een mens: kast/geluid/luister.html.
"""
import json, os, sys
os.environ.setdefault('OMP_NUM_THREADS', '1'); os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
from multiprocessing import Pool
from scipy.ndimage import median_filter
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import effecten, kunstjes
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__)); G = os.path.normpath(os.path.join(HIER, '../../kast/geluid')); VEL = os.path.normpath(os.path.join(HIER, '../../tmp/geluid'))
STEM = -20.0                                       # LUFS van een pratend dier
TIKT = {'drukkerij', 'redactie', 'klok', 'klokken'}           # daar werkt iets, dus daar mag een tik in zitten
LAP = 1.5
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def spec(ax, x, titel, fmax=9000, n=1024):
    f, t, s = signal.spectrogram(x, HZ, 'hann', n, n * 3 // 4); s = 10 * np.log10(s + 1e-12); m = f <= fmax
    ax.imshow(s[m], origin='lower', aspect='auto', extent=(0, len(x) / HZ, 0, fmax / 1000), vmin=s.max() - 65, vmax=s.max(), cmap='magma')
    a = ax.twinx(); k = max(1, len(x) // 800); e = np.abs(x[:len(x) // k * k]).reshape(-1, k).max(1); a.plot(np.linspace(0, len(x) / HZ, len(e)), e, 'c', lw=0.6); a.set_ylim(0, 2.5 * max(0.25, e.max())); a.axis('off')
    ax.set_title(titel, fontsize=7, pad=2); ax.tick_params(labelsize=5, length=2)

def rondjes(x, ronde, keer, r, los=0.02):
    """Zoals het spel het doet: elke ronde een nieuwe start, tot 20 ms te laat."""
    uit = np.zeros(n_(ronde * keer + 3)); t = 0.0; naden = []
    for _ in range(keer): naden.append(t); leg(uit, x, t); t += ronde + r.uniform(0, los)
    return uit[:n_(ronde * keer)], naden[1:]

def ritme(x):
    """Steekt een vaste tel uit boven het toeval? Een tikkende klok haalt 7,5; geruis 2,5 tot 3,5."""
    h = 441; d = 0
    for a, b in ((150, 400), (400, 800), (800, 1600), (1600, 3200), (3200, 7000)):
        k = np.sqrt(uniform_filter1d(filter_(x, 'band', [a, b]) ** 2, h))[::h]; k = np.log(k / k.mean() + 0.05); d = d + np.maximum(0, k[3:] - k[:-3])
    d = uniform_filter1d(d, 3); d = d - uniform_filter1d(d, 200); a = signal.correlate(d, d, 'full')[len(d) - 1:]; som = a[25:260] + a[50:520:2] + a[75:780:3]
    return (som.max() - som.mean()) / som.std(), (25 + int(np.argmax(som))) / 100

def fluit(x):
    """Hoeveel dB steekt de sterkste toon boven zijn buren uit?"""
    f, p = signal.welch(x, HZ, nperseg=16384); m = (f > 150) & (f < 8000); p = 10 * np.log10(p[m] + 1e-15); q = p - median_filter(p, 61); return q.max(), f[m][int(np.argmax(q))]

def kort(w):
    n, naam, soort = w; x = lees(os.path.join(G, n + '.ogg')); l = luid_kort(x); schel, toon_ = effecten.scherpte(x); voor = np.nonzero(np.abs(x) > np.abs(x).max() * 0.05)[0][0] / HZ; fout = []
    mist = l - effecten.LUIDHEID[soort]; tel = luid_kort(filter_(x, 'high', 400, 4)) - l; kl = klikken(x)
    if not -9 < mist < 1.5: fout.append('%.1f LUFS, bedoeld %.0f' % (l, effecten.LUIDHEID[soort]))
    if tel < -10: fout.append('op een telefoon bijna niet te horen (%.0f dB)' % tel)
    if schel > effecten.SCHERP[toon_] + 1: fout.append('schel: %.1f' % schel)
    if np.abs(x).max() > 0.95: fout.append('piek %.2f' % np.abs(x).max())
    if abs(x.mean()) > 0.003: fout.append('niet rond nul')
    if abs(x[:2]).max() > 0.11 * np.abs(x).max() or abs(x[-20:]).max() > 0.02: fout.append('begint of eindigt niet op nul')
    if voor > 0.5: fout.append('komt pas na %.2f s' % voor)
    return n, x, dict(lufs=l, mist=mist, telefoon=tel, schel=schel - effecten.SCHERP[toon_], lang=len(x) / HZ, klik=len(kl)), fout

def laag_(w):
    n, ronde, doel = w; r = toeval('keur_' + n); stuk = lees(os.path.join(G, 'sfeer', n + '.ogg')); x, naden = rondjes(stuk, ronde, 4, r); v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2; fout = []
    bij = lambda a, b: np.mean(10 ** (np.concatenate([v[(t > d + a) & (t < d + b)] for d in naden]) / 10))
    naad = 10 * np.log10(bij(0.2, 1.3) / (0.5 * bij(-1.4, -0.1) + 0.5 * bij(1.6, 2.9))); kl = [k for k in klikken(x) if min(abs(k - d) for d in naden) < 1.6]
    L = luid(x); top = max(luid_kort(x[i:i + HZ * 5]) for i in range(0, len(x), HZ * 5)) - L; tel, elke = ritme(x[:n_(45)]); f, hz = fluit(x); hoog = luid(filter_(x, 'band', [2500, 6000], 4)) - L; telefoon = luid(filter_(x, 'high', 400, 4)) - L
    if abs(len(stuk) / HZ - ronde - LAP) > 0.05: fout.append('duurt %.2f s' % (len(stuk) / HZ))
    if abs(L - doel) > 1.5: fout.append('%.1f LUFS' % L)
    if abs(naad) > 4.5 or kl: fout.append('naad %.1f dB, knikken %s' % (naad, kl))
    if telefoon < -6: fout.append('op een telefoon niet te horen')
    if v[t > 2].max() - L > 7 or top > 10: fout.append('springt eruit (%.1f, %.1f dB)' % (v[t > 2].max() - L, top))
    if tel > 4.3 and n not in TIKT: fout.append('een ritme van %.2f s (%.1f)' % (elke, tel))
    if f > 13: fout.append('een toon van %.0f Hz (%.0f dB)' % (hz, f))
    if hoog > -5: fout.append('schel')
    print('laag %-10s %.1f LUFS; op een telefoon %.1f; naad %+.1f; zachtste %.1f, hardste %+.1f, uitschieter %+.1f; ritme %.1f (%.2f s); toon %.0f dB (%.0f Hz); hoog %.0f' % (n, L, telefoon, naad, v[t > 2].min() - L, v[t > 2].max() - L, top, tel, elke, f, hz, hoog), flush=True)
    fig, b = plt.subplots(1, 1, figsize=(15, 1.5)); spec(b, x[:n_(ronde * 2.5)], 'sfeer/%s (naden bij %s)' % (n, ' '.join('%.1f' % d for d in naden)), 7000); [b.axvline(d, color='w', lw=0.5, ls=':') for d in naden if d < ronde * 2.5]; fig.tight_layout(pad=0.3); fig.savefig('%s/laag_%s.png' % (VEL, n), dpi=75); plt.close(fig)
    return n, x[:1], {}, ['laag: ' + q for q in fout]

def muziek_(w):
    n, ronde = w; r = toeval('keur_' + n); stuk = lees(os.path.join(G, 'muziek', n + '_a.ogg')); x, naden = rondjes(stuk, ronde, 2, r, 0.01); v = luid_verloop(x, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2; fout = []; d = naden[0]
    L = luid(stuk); tel = luid(filter_(stuk, 'high', 400, 4)) - L; gat = v[(t > d - 0.5) & (t < d + 1)].min(); stil = v[t > 1].min(); hoog = luid(filter_(x, 'band', [2500, 6000], 4)) - L; kl = [k for k in klikken(x) if abs(k - d) < 2]
    print('muziek %-8s %.1f LUFS; ronde %.2f s; op een telefoon %.1f dB; stilste tel bij de naad %.1f, en ergens %.1f; hardste %+.1f; piek %.2f; hoog %.0f; knikken bij de naad %d' % (n, L, ronde, tel, gat, stil, v.max() - L, np.abs(x).max(), hoog, len(kl)), flush=True)
    if not 30 <= ronde <= 45: fout.append('ronde %.1f s' % ronde)
    if abs(L + 21) > 1.2: fout.append('%.1f LUFS' % L)
    if gat < -42: fout.append('gat bij de naad (%.0f)' % gat)
    if kl: fout.append('knikken bij de naad: %s' % kl)
    if np.abs(x).max() > 0.95: fout.append('piek %.2f' % np.abs(x).max())
    if tel < -6: fout.append('op een telefoon te zacht (%.1f)' % tel)
    if hoog > -7: fout.append('schel (%.0f)' % hoog)
    fig, b = plt.subplots(2, 1, figsize=(17, 6)); spec(b[0], x[:n_(ronde + 4)], 'muziek/%s, en het begin van de volgende ronde' % n, 5000, 4096); spec(b[1], x[:n_(ronde + 4)], 'laag', 1400, 8192); [a.axvline(d, color='w', lw=0.6, ls=':') for a in b]; fig.tight_layout(pad=0.3); fig.savefig('%s/muziek_%s.png' % (VEL, n), dpi=80); plt.close(fig)
    return n, x[:1], {}, ['muziek: ' + q for q in fout]

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True); L = json.load(open(os.path.join(G, 'lijst.json'))); wil = set(sys.argv[1:]); w = lambda n: not wil or n in wil
    K = [(n if k == 1 else '%s_%d' % (n, i + 1), n, s) for n, (s, k) in L['geluiden'].items() for i in range(k) if w(n)]; S = [(n, s, L['sfeer_lufs'][n]) for n, s in L['sfeer'].items() if w(n)]; M = [(n, m['duur']) for n, m in L['muziek'].items() if w(n)]
    with Pool(2) as p: R = p.map(kort, K, 4); Z = p.map(laag_, S, 1) + p.map(muziek_, M, 1)
    for n, _, _, f in R + Z: fouten += ['%s: %s' % (n, q) for q in f]
    if R:
        print('korte geluiden: %d; lengte %.2f tot %.2f s; verschil met de bedoelde luidheid %.1f tot %.1f dB' % (len(R), min(q[2]['lang'] for q in R), max(q[2]['lang'] for q in R), min(q[2]['mist'] for q in R), max(q[2]['mist'] for q in R)))
        print('  zwakst op een telefoon:', ', '.join('%s %.0f dB' % (q[0], q[2]['telefoon']) for q in sorted(R, key=lambda q: q[2]['telefoon'])[:8]))
        print('  het dichtst bij schel:', ', '.join('%s %.1f' % (q[0], q[2]['schel']) for q in sorted(R, key=lambda q: -q[2]['schel'])[:8]))
        print('  zachter gemaakt omdat het anders schel is:', ', '.join('%s %.0f dB' % (q[0], q[2]['mist']) for q in sorted(R, key=lambda q: q[2]['mist']) if q[2]['mist'] < -1.5))
        import kunstjes
        for groep in ('hup', 'klopt', 'tenzij', 'bron', None):
            X = [q for q in R if kunstjes.SPEL.get(next(k[1] for k in K if k[0] == q[0])) == groep]
            for blad in range(0, len(X), 30):
                Y = X[blad:blad + 30]; k = 5; h = -(-len(Y) // k); fig, ax = plt.subplots(h, k, figsize=(k * 3.4, h * 1.7), squeeze=False)
                for b, q in zip(ax.flat, Y): spec(b, q[1], '%s  %.2f s' % (q[0], q[2]['lang']))
                for b in ax.flat[len(Y):]: b.axis('off')
                fig.tight_layout(pad=0.3); fig.savefig('%s/kort_%s%s.png' % (VEL, groep or 'plekken', blad // 30 or ''), dpi=100); plt.close(fig)
    for f in fouten: print('FOUT', f)
    print('plaatjes: ' + os.path.relpath(VEL)); print('GELUID FOUT' if fouten else 'GELUID GOED'); sys.exit(bool(fouten))
