#!/usr/bin/env bash
# Render every scene in parallel -> sim/shots/*.png plus a contact sheet.
set -euo pipefail
cd "$(dirname "$0")"; ./build.sh; O=shots; mkdir -p $O
S="${*:-day dusk calm night dawn sunset rain storm snow hot wind think work wait done sleep error p2 p3 p4}"
for s in $S; do (
  d=$(mktemp -d); SCENE=$s ./host sim.lua ../package "$d" scenes.lua 2>"$d/err" && ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb565le -s 320x240 -i "$d/$s.rgb565" $O/$s.png || { echo "FAILED $s"; head -4 "$d/err"; }
  rm -r "$d" ) & done; wait
set -- $S; n=$#; [ $n -ge 2 ] || exit 0
in=(); for s in $S; do in+=(-i $O/$s.png); done
r=$(( (n + 2) / 3 )); l=""; for ((i=0;i<n;i++)); do l+="$( [ $i -gt 0 ] && echo '|' || true)$((i%3*328))_$((i/3*248))"; done
ffmpeg -loglevel error -y "${in[@]}" -filter_complex "xstack=inputs=$n:layout=$l:fill=gray" -frames:v 1 $O/sheet.png
