#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# openbaar.sh [commit]: staat er iets in git dat niet openbaar mag zijn? Paden en adressen van een computer, een e-mailadres, een wachtwoord. Kijkt ook in de plaatjes en het geluid.
# Draait vanzelf voor elke push: ln -s ../../gereedschap/openbaar.sh .git/hooks/pre-push      Eigen woorden erbij (namen, machines): een per regel in lokaal/geheim.txt
cd "$(git rev-parse --show-toplevel)" || exit 1; C="$1"; git rev-parse -q --verify "$C^{commit}" >/dev/null 2>&1 || C=HEAD
python3 - "$C" <<'P'
import re, subprocess, sys, os
G = lambda *a: subprocess.run(['git', *a], capture_output=True, check=True).stdout
eigen = [w.strip() for w in open('lokaal/geheim.txt', encoding='utf-8') if w.strip()] if os.path.exists('lokaal/geheim.txt') else []
P = re.compile(rb'/home/(?!web_user)[A-Za-z0-9_.-]+|/Users/[A-Za-z0-9_.-]+|192\.168\.\d+\.\d+|\b100\.(?:6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.\d+\.\d+|(?<![A-Za-z0-9._%+/@-])[A-Za-z0-9._%+-]{2,40}@(?!users\.noreply|nongnu\.org)[A-Za-z0-9-]{2,40}\.(?:com|nl|net|org|dev|io)\b' + b''.join(b'|' + re.escape(w.encode()) for w in eigen), re.I)
mis = []
for r in G('ls-tree', '-r', '-z', sys.argv[1]).split(b'\0'):
    if not r: continue
    kop, naam = r.split(b'\t', 1); soort, h = kop.split()[0], kop.split()[2].decode(); d = G('cat-file', 'blob', h)
    d = re.sub(rb'base64,[A-Za-z0-9+/=]+', b'', d); naam = naam.decode()
    if naam.endswith(('.png', '.jpg', '.webp', '.ogg', '.flac', '.woff', '.zip', '.wasm', '.ttf')): m = re.findall(rb'/home/(?!web_user)[a-z0-9_.-]{2,}', d)
    else: m = [x.group(0) for x in P.finditer(d)]
    if m: mis.append((naam, sorted({x.decode(errors='replace') for x in m})[:4]))
for n, m in mis: print('NIET OPENBAAR', n, m)
wie = {x for x in G('log', '--format=%ae%n%ce', sys.argv[1]).decode().split() if not x.endswith('@users.noreply.github.com')}
if wie: print('NIET OPENBAAR: dit adres staat in de geschiedenis', wie)
print('openbaar:', 'NEE' if mis or wie else 'goed'); sys.exit(1 if mis or wie else 0)
P
