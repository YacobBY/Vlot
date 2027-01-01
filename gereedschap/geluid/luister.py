# SPDX-License-Identifier: GPL-3.0-or-later
"""Schrijft kast/geluid/luister.html: een pagina waarop je elk geluid met een tik hoort, met een zin erbij, per spel bij elkaar. Het geluid zit in de pagina zelf,
dus hij werkt overal, ook als je alleen dit ene bestand doorstuurt. maak.py roept dit aan; met de hand hoeft niet."""
import base64, html, json, os
import effecten, sfeer, kunstjes, titels

SPELLEN = [('hup', 'Hup', 'groep 2, het weggetje langs de beek', 'dorp'), ('los', 'Los', 'groep 3, het dorp aan de beek', ''), ('klopt', 'Klopt', 'groep 6, het stadje Praatum', 'praatum'), ('tenzij', 'Tenzij', 'groep 7, de stad Regelrecht', 'regelrecht'), ('bron', 'Bron', 'groep 8, de havenstad Monding', 'monding')]
NAAM = {'boink': 'BOINK', 'boink_sok': 'BOINK met een sok', 'typ': 'een toets', 'bol_raakt': 'bollen raken elkaar', 'bol_kleeft': 'bollen kleven', 'bol_los': 'bollen laten los', 'een_voet': 'een voet met een sok'}
net = lambda n: NAAM.get(n, n.replace('_', ' '))

def schrijf(uit, G, S, plekken):
    """G en S: {naam: [plekken]} van de geluidjes en de lagen; plekken: {id: (gebied, laag, namen, naam, grond)}"""
    data = {}
    def erin(pad):
        data[pad] = base64.b64encode(open(os.path.join(uit, pad + '.ogg'), 'rb').read()).decode(); return pad
    def knop(titel_, zin, paden, ronde=0, waar=()):
        plek = ' <i>%s</i>' % html.escape('Te horen bij: ' + ', '.join(waar[:4]) + (' en nog %d' % (len(waar) - 4) if len(waar) > 4 else '') + '.') if waar else ''
        soorten = ' <i>%d soorten: tik vaker.</i>' % len(paden) if len(paden) > 1 else ''
        return '<button class="k%s" data-p="%s" data-r="%s"><b>%s</b><span>%s%s%s</span></button>' % (' lang' if ronde else '', ' '.join(erin(p) for p in paden), ronde, html.escape(titel_), html.escape(zin[0].upper() + zin[1:] + ('' if zin[-1] in '.!?' else '.')), soorten, plek)
    paden = lambda n: [n] if effecten.LIJST[n][2] == 1 else ['%s_%d' % (n, i + 1) for i in range(effecten.LIJST[n][2])]
    waar = lambda ids: [plekken[i][3] for i in ids]; gebied = lambda ids: {plekken[i][0] for i in ids}
    def groep(kop, knoppen): return '<h3>%s</h3><div class="rooster">%s</div>' % (kop, ''.join(knoppen)) if knoppen else ''
    geluidje = lambda n: knop(net(n), effecten.LIJST[n][1], paden(n), 0, waar(G[n])); laag = lambda n: knop(net(n), sfeer.LIJST[n][0], ['sfeer/' + n], sfeer.LIJST[n][1], waar(S[n]))
    delen = []; gehad = set()
    for id_, naam, zin, geb in SPELLEN:
        t = 'titel_' + id_; stuk = groep('Het titeldeuntje', [knop('titeldeuntje', titels.LIJST[t][0], ['muziek/%s_a' % t], titels.LIJST[t][1])] if t in titels.LIJST else [])
        eigen = [n for n in kunstjes.SPEL if kunstjes.SPEL[n] == id_ and n in G]; stuk += groep('Bij het kunstje en de spelletjes', [geluidje(n) for n in eigen])
        if geb:
            L = [n for n in S if geb in gebied(S[n]) and len(gebied(S[n])) == 1]; K = [n for n in G if n not in kunstjes.SPEL and gebied(G[n]) == {geb}]; gehad |= set(L); erbij = ' (Hup en Los)' if geb == 'dorp' else ''
            stuk += groep('Zo klinkt een plek' + erbij, [laag(n) for n in sorted(L)]) + groep('Als je op de plekken iets aantikt' + erbij, [geluidje(n) for n in sorted(K)])
        delen.append('<section id="%s"><h2>%s <small>%s</small></h2>%s</section>' % (id_, naam, zin, stuk))
    VAST = {q[3] for q in SPELLEN if q[3]}; rest_l = [n for n in sorted(S) if n not in gehad]; rest_k = [n for n in sorted(G) if n not in kunstjes.SPEL and not (len(gebied(G[n])) == 1 and gebied(G[n]) <= VAST)]
    delen.append('<section id="overal"><h2>Overal <small>voor meer dan een spel, of nog geen plek</small></h2>%s%s</section>' % (groep('Zo klinkt een plek', [laag(n) for n in rest_l]), groep('Kleine geluidjes', [geluidje(n) for n in rest_k])))
    tabs = ''.join('<a href="#%s">%s</a>' % (i, n) for i, n in [(q[0], q[1]) for q in SPELLEN] + [('overal', 'Overal')])
    pagina = PAGINA.replace('@TABS@', tabs).replace('@DELEN@', ''.join(delen)).replace('@DATA@', json.dumps(data))
    with open(os.path.join(uit, 'luister.html.half'), 'w') as f: f.write(pagina)
    os.replace(os.path.join(uit, 'luister.html.half'), os.path.join(uit, 'luister.html')); return len(data), len(pagina)

PAGINA = '''<!DOCTYPE html>
<html lang="nl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Luisteren naar Vlot</title>
<!-- GPL-3.0-or-later. Gemaakt door gereedschap/geluid/luister.py; niet met de hand veranderen. Dubbelklikken is genoeg, er is geen server nodig. -->
<style>
:root { --vel: #fff7ec; --inkt: #43384b; --zacht: #6b5876; --kaart: #fffdf8; --rand: #dccbe3; --aan: #f5d76e; --aan_inkt: #43384b; }
@media (prefers-color-scheme: dark) { :root { --vel: #2a2430; --inkt: #f3e9f5; --zacht: #c8b6d2; --kaart: #362e3e; --rand: #55465f; --aan: #f5d76e; --aan_inkt: #2a2430; } }
* { box-sizing: border-box; } html { scroll-padding-top: 64px; } body { margin: 0; font: 17px/1.45 system-ui, sans-serif; color: var(--inkt); background: var(--vel); }
main { max-width: 960px; margin: 0 auto; padding: 12px 14px 110px; } h1 { font-size: 26px; margin: 10px 0 6px; } h2 { font-size: 23px; margin: 40px 0 4px; } h2 small { font-size: 15px; font-weight: normal; color: var(--zacht); } h3 { font-size: 16px; margin: 20px 0 8px; color: var(--zacht); } p { max-width: 64ch; margin: 6px 0; }
nav { position: sticky; top: 0; z-index: 2; display: flex; gap: 6px; overflow-x: auto; padding: 8px 14px; background: var(--vel); border-bottom: 1px solid var(--rand); } nav a { flex: none; padding: 9px 14px; border-radius: 22px; background: var(--kaart); border: 1px solid var(--rand); color: inherit; text-decoration: none; }
.rooster { display: grid; grid-template-columns: repeat(auto-fill, minmax(270px, 1fr)); gap: 8px; }
.k { font: inherit; color: inherit; text-align: left; padding: 10px 14px; min-height: 56px; border: 1px solid var(--rand); border-radius: 12px; background: var(--kaart); cursor: pointer; } .k b { display: block; } .k span { display: block; font-size: 15px; color: var(--zacht); } .k i { font-size: 14px; }
.k.lang b::after { content: " \\21BB"; } .k.aan { background: var(--aan); color: var(--aan_inkt); } .k.aan span { color: var(--aan_inkt); } .k:focus-visible, #stil:focus-visible, nav a:focus-visible { outline: 3px solid #8a63b8; outline-offset: 2px; }
#balk { position: fixed; left: 0; right: 0; bottom: 0; display: flex; gap: 12px; align-items: center; padding: 10px 14px calc(10px + env(safe-area-inset-bottom)); background: var(--kaart); border-top: 1px solid var(--rand); } #nu { flex: 1; } #stil { font: inherit; min-height: 44px; padding: 6px 20px; border-radius: 22px; border: 1px solid var(--zacht); background: var(--aan); color: var(--aan_inkt); cursor: pointer; }
</style></head><body>
<nav>@TABS@</nav>
<main><h1>Luisteren naar Vlot</h1>
<p>Tik op iets en je hoort het. Tik nog eens en het stopt. Wat een rondje (&#8635;) heeft loopt eindeloos rond, zoals in het spel; laat het gerust een paar minuten aanstaan en luister of je hoort waar het opnieuw begint.</p>
<p>Alles is uitgerekend, er is geen opname bij. In het spel staan de plekken een stuk zachter dan hier.</p>
@DELEN@</main>
<div id="balk"><span id="nu" aria-live="polite">Het is stil.</span><button id="stil">Stil</button></div>
<script>
const D = @DATA@, LAP = 1.5; let ac = null, bezig = [], klok = 0, knop = null, beurt = 0; const kas = {}, beurten = new Map(), nu = document.getElementById('nu');
if (navigator.audioSession) try { navigator.audioSession.type = 'playback'; } catch { /* oudere iPhone: dan alleen met het belletje aan */ }
const rauw = (p) => Uint8Array.from(atob(D[p]), (c) => c.charCodeAt(0)).buffer;
const klaar = (p) => kas[p] ??= new Promise((ja, nee) => { const q = ac.decodeAudioData(rauw(p), ja, nee); if (q) q.catch(nee); });
function stil() { beurt++; clearTimeout(klok); for (const b of bezig) try { if (b.pause) b.pause(); else { b.g.gain.setTargetAtTime(0, ac.currentTime, 0.03); b.s.stop(ac.currentTime + 0.2); } } catch { /* was al klaar */ } bezig = []; knop?.classList.remove('aan'); knop = null; nu.textContent = 'Het is stil.'; }
function speel(buf, wanneer) { const s = ac.createBufferSource(), g = ac.createGain(); s.buffer = buf; s.connect(g); g.connect(ac.destination); s.start(wanneer); bezig.push({ s, g }); if (bezig.length > 4) bezig.shift(); return s; }
async function begin(b) {
  const was = knop === b && b.dataset.r !== '0'; stil(); if (was) return;
  ac ??= new (window.AudioContext || window.webkitAudioContext)(); if (ac.state !== 'running') ac.resume();
  const paden = b.dataset.p.split(' '), i = beurten.get(b) ?? 0, p = paden[i % paden.length], ronde = +b.dataset.r, mijn = ++beurt; beurten.set(b, i + 1); knop = b; b.classList.add('aan'); nu.textContent = b.querySelector('b').textContent;
  const uit = () => { if (knop === b && beurt === mijn) stil(); };
  try {
    const buf = await klaar(p); if (beurt !== mijn) return; let t = ac.currentTime + 0.03;
    if (!ronde) { speel(buf, t).onended = uit; return; }
    const ga = () => { if (beurt !== mijn) return; speel(buf, t); t += ronde; klok = setTimeout(ga, Math.max(50, (t - ac.currentTime - 1.5) * 1000)); }; ga();
  } catch {
    const a = new Audio('data:audio/ogg;base64,' + D[p]); a.loop = !!ronde; a.onended = uit; bezig.push(a); a.play().catch(() => { nu.textContent = 'Deze browser kan dit geluid niet spelen. Probeer Chrome of Firefox, of een nieuwere iPhone.'; b.classList.remove('aan'); });
  }
}
document.querySelectorAll('.k').forEach((b) => { b.onclick = () => begin(b); }); document.getElementById('stil').onclick = stil;
</script></body></html>
'''
