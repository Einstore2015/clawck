#!/usr/bin/env bash
# Independent suites at once, each with its own data directory. hours.lua runs once per sky.
set -euo pipefail
cd "$(dirname "$0")"; ./build.sh; d=$(mktemp -d); trap 'wait; rm -r "$d"' EXIT
p=(); for s in test stories moves gestures hat festivals festivals:sky festivals:hats moon status director timed sleepy hours:partly hours:clear hours:rain hours:snow hours:storm hours:wind hours:hot gestures:wind gestures:hot moves:wind moves:hot; do mkdir "$d/$s"; KIND=${s#*:} ./host sim.lua ../package "$d/$s" "${s%:*}.lua" & p+=($!); done
bad=0; r=0; ../tools/build_gallery.py --check || r=$?; [ $r = 0 ] || [ $r = 3 ] || bad=1      # 3: the catalogs and the gallery are only behind the code
for q in "${p[@]}"; do wait "$q" || bad=1; done; exit $bad
