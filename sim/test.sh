#!/usr/bin/env bash
# Independent suites at once, each with its own data directory. hours.lua runs once per sky. What failed, and what is worth knowing, comes at the end.
set -euo pipefail
cd "$(dirname "$0")"; ./build.sh; d=$(mktemp -d); trap 'wait; rm -r "$d"' EXIT
suite() {      # its name, and the command. Notes for the end start with "new " or "behind "
  local log=$d/$1.log; shift
  if "$@" > "$log" 2>&1; then grep -vE '^(new|behind) ' "$log" || true; else touch "$log.failed"; echo "FAILED $(basename "$log" .log)"; fi
}
catalogs() { local r=0; ../tools/build_gallery.py --check || r=$?; [ $r = 0 ] || [ $r = 3 ]; }      # 3: the catalogs and the gallery are only behind the code
suite comments catalogs & suite names ../tools/check_names.py & { mkdir "$d/new"; suite examples ./examples/check.sh "$d/new"; } &
for s in test stories moves gestures hat festivals festivals:sky festivals:hats moon status director timed sleepy hours:partly hours:clear hours:rain hours:snow hours:storm hours:wind hours:hot gestures:wind gestures:hot moves:wind moves:hot; do mkdir "$d/$s"; KIND=${s#*:} suite "$s" ./host sim.lua ../package "$d/$s" "${s%:*}.lua" & done; wait
grep -hE '^(new|behind) ' "$d"/*.log | sort -u | sed '1i\\nFine for a pull request, see docs/CONTRIBUTING.md:' || true
ls "$d"/*.failed >/dev/null 2>&1 || { echo; echo "All passed."; exit 0; }
for f in "$d"/*.failed; do l=${f%.failed}; echo; echo "FAILED $(basename "$l" .log):"; sed '/^stack traceback/,$d' "$l" | tail -12; done
exit 1
