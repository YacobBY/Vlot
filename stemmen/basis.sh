# basis.sh: waar alles staat, en de stappen zeggen, naluisteren en kiezen. Wordt ingelezen door alles2.sh en neem.sh.
# lokaal/paden.sh (niet in git) zegt waar op deze computer de programma's staan: STEMWERK = de map met stemproef/humaneness, stem-werk/venv en env.sh; SLOT = het slot van de videokaart; CAMPPLUS = campplus.onnx
L="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; [ -f $L/lokaal/paden.sh ] && . $L/lokaal/paden.sh; A=${STEMWERK:?zet STEMWERK in lokaal/paden.sh, zie stemmen/LEESMIJ.md}; T=$L/tmp/stemmen; SLOT=${SLOT:-$T/videokaart.slot}; cd $L || exit 1; mkdir -p $T
export PATH=$HOME/.local/bin:$PATH HUMANENESS=$A/stemproef/humaneness PYTHONDONTWRITEBYTECODE=1 PYTHONWARNINGS=ignore HF_HUB_DISABLE_PROGRESS_BARS=1 PYTORCH_ALLOC_CONF=expandable_segments:True
[ -f $A/env.sh ] && . $A/env.sh; CUDA=$(ls -d $A/stemproef/{humaneness,higgs}/venv/lib/python3.12/site-packages/nvidia 2>/dev/null | head -1); PY=$A/stem-werk/venv/bin/python
OORPAD=$(ls -d $CUDA/*/lib 2>/dev/null | tr '\n' ':')
meld() { echo "$(date +%H:%M:%S) $*"; }
fout() { meld "GESTOPT: $*. Opnieuw starten gaat verder waar hij was."; exit 1; }
kies() { $PY stemmen/kies.py "$@" 9>&-; }
motor() { for keer in 1 2; do [ -f $T/$1/log.json ] && return; meld "zeggen: $1"; flock $SLOT $HUMANENESS/venv/bin/python stemmen/motor.py $T/$1/plan.json $T/$1 > $T/$1/motor.log 2>&1 9>&-; grep -E "geluid in|Error" $T/$1/motor.log | tail -2; done; [ -f $T/$1/log.json ] || fout "$1 niet ingesproken, zie $T/$1/motor.log"; }
oor() { for keer in 1 2; do O=(); for m in "$@"; do [ -f $T/$m/luister.json ] || O+=($T/$m); done; [ ${#O[@]} = 0 ] && return; meld "luisteren: $*"; flock $SLOT env HF_HOME=$A/foneem/hf HF_HUB_OFFLINE=1 LD_LIBRARY_PATH=$OORPAD $PY stemmen/oor.py "${O[@]}" > $T/oor.log 2>&1 9>&-; grep -v -i warn $T/oor.log | tail -3; done; for m in "$@"; do [ -f $T/$m/luister.json ] || fout "$m niet nageluisterd, zie $T/oor.log"; done; }
