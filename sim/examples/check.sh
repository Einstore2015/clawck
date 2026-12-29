#!/usr/bin/env bash
# Do the examples of sim/new.sh still work? Puts all three into a copy of the package, plays each of them, and lets the director have a go. usage: check.sh <empty folder>
set -euo pipefail
cd "$(dirname "$0")/.."; d=$1; cp -r ../package "$d/package"; p=()
for k in story gesture pose; do PACKAGE=$d/package ./new.sh $k "example$k" --write >/dev/null 2>&1 || { echo "sim/new.sh $k does not work"; exit 1; }; done
../tools/check_names.py "$d/package" || exit 1
for s in story:partly story:hot gesture:cloudy gesture:snow gesture:storm pose:fog; do mkdir "$d/$s"; SKIT=example${s%:*} KIND=${s#*:} ./host sim.lua "$d/package" "$d/$s" skits.lua & p+=($!); done
mkdir "$d/director"; ./host sim.lua "$d/package" "$d/director" director.lua >/dev/null & p+=($!)
for q in "${p[@]}"; do wait "$q" || { echo "an example in sim/examples/ no longer works"; exit 1; }; done
echo "ok 3 examples for sim/new.sh"
