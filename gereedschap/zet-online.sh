#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet het startblad met alle spellen online, op de pagina van Vlot (GitHub Pages):  gereedschap/zet-online.sh [map]      zonder map: bouwt eerst alles vers (speelhoek.sh)
# De eigenaar zei op 1 januari 2027 ja tegen alles, op een eigen pagina, los van Leesspel. Leesspel zelf blijft staan waar het staat; het startblad wijst ernaar.
# Iedereen kan erbij, en wat eenmaal online stond kan ergens bewaard zijn: draai eerst van elk spel alle proeven. De tak gh-pages heeft steeds een commit: de vorige uitgave wordt vervangen.
# De bronnen staan op dezelfde plek (GPL), dus er mag niets klaarstaan dat nog niet is vastgelegd of verstuurd, ook niet in Los (dat een eigen map heeft).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."; W=$PWD; ADRES="$(git remote get-url origin)"
schoon() { [ -z "$(git -C "$1" status --porcelain)" ] || { echo "$(basename "$1"): er staan nog dingen die niet zijn vastgelegd" >&2; exit 1; }; git -C "$1" fetch -q origin; git -C "$1" merge-base --is-ancestor HEAD origin/main || { echo "$(basename "$1"): de bronnen van deze versie staan nog niet online: git push" >&2; exit 1; }; }
schoon "$W"; schoon "$(readlink -f spellen/los)"
MAP="${1:-}"; if [ -z "$MAP" ]; then mkdir -p tmp; gereedschap/speelhoek.sh | tee tmp/speelhoek.log; ! grep -q '^FOUT' tmp/speelhoek.log || exit 1; MAP=tmp/speel; fi
[ -s "$MAP/index.html" ] || { echo "geen startblad in $MAP" >&2; exit 1; }
for s in los hup klopt tenzij bron; do for f in index.html index.wasm index.pck; do [ -s "$MAP/$s/$f" ] || { echo "geen bouw van $s in $MAP ($f ontbreekt)" >&2; exit 1; }; done; done
VERSIE=$(git rev-parse --short HEAD); NAAM=$(basename "$ADRES" .git); BAAS=$(basename "$(dirname "$ADRES")" | sed 's/.*://' | tr 'A-Z' 'a-z'); WEB="https://$BAAS.github.io/$NAAM"
SITE=$(mktemp -d "$W/tmp/site-XXXXXX"); trap 'rm -rf "$SITE"' EXIT
rsync -a --exclude '.*' "$MAP/" "$SITE/nieuw/"; touch "$SITE/nieuw/.nojekyll"
# niets van deze computer, en niets van iemand die er niet om vroeg. (/home/web_user is het nagemaakte bestandssysteem van Godot zelf.)
MIS=$(grep -raoE '/home/[A-Za-z0-9_.-]+|/Users/[A-Za-z0-9_.-]+|192\.168\.[0-9]+\.[0-9]+|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+' "$SITE/nieuw" | grep -v '/home/web_user' | sort -u | head -5 || true)
[ -z "$MIS" ] || { echo "NIET online gezet, hier staat een pad of adres van een computer in:" >&2; echo "$MIS" >&2; exit 1; }
if [ -f lokaal/geheim.txt ] && MIS=$(grep -raFil -f <(grep -v '^ *$' lokaal/geheim.txt) "$SITE/nieuw" | head -5) && [ -n "$MIS" ]; then echo "NIET online gezet, hier staat een naam in die niet openbaar mag zijn:" >&2; echo "$MIS" >&2; exit 1; fi
echo '* -text' > "$SITE/nieuw/.gitattributes"            # git mag niets aan de bestanden veranderen: de service worker controleert elk bestand op zijn vingerafdruk
cd "$SITE/nieuw"; git init -q -b gh-pages; git -c core.autocrlf=false add -A
git -c user.name="$(git -C "$W" config user.name)" -c user.email="$(git -C "$W" config user.email)" commit -q -m "Uitgave van $VERSIE (Los $(git -C "$(readlink -f "$W/spellen/los")" rev-parse --short HEAD))"
git push -q -f "$ADRES" gh-pages
PLEK="repos/$(echo "$ADRES" | sed -E 's#.*github.com[:/]##; s#\.git$##')/pages"      # de eerste keer moet GitHub nog weten dat hier een site staat
gh api "$PLEK" >/dev/null 2>&1 || gh api -X POST "$PLEK" -f 'source[branch]=gh-pages' -f 'source[path]=/' >/dev/null 2>&1 || true
echo "online gezet: versie $VERSIE, $(du -sh --exclude=.git . | cut -f1). Wachten tot $WEB/ hem geeft."
"$W/gereedschap/klopt-online.sh" "$SITE/nieuw" "$WEB"
