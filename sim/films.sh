#!/usr/bin/env bash
# Film acts as GIFs -> sim/shots/skit_<name>.gif, and a strip skit_<name>.png (2 frames a second).
# usage: sim/films.sh [name:weather[:seconds[:from]] ...]   e.g. box:rain sit:snow yawn:night sit+yawn:rain late:clear flop+lazy:clear tool.term:partly mood.done:clear work.wall:snow pet:partly
#   Without arguments, every story. The names are listed in docs/actions.md.
#   from leaves out the beginning: sleepy.start:night:9:4 is 5 seconds long.
#   A name filmed under several skies gets the sky in its file name: sit_snow.
#   ON=[year-]month-day films on that date, for the festivals: ON=10-31, ON=2027-2-6. BIRTHDAY=month-day sets the birthday.
#   OUT=dir PRE= STRIP= changes the folder, drops the skit_ prefix, skips the strips.
#   HALF=1 makes the GIF 160x120. Nothing is lost, since everything is drawn on a grid of 2 pixels, and the file is smaller.
set -euo pipefail
cd "$(dirname "$0")"; ./build.sh; export OUT="${OUT:-shots}" PRE="${PRE-skit_}" STRIP="${STRIP-1}"; mkdir -p "$OUT"
../tools/check_names.py
film() {
  IFS=: read -r s k secs from n <<<"$1"; d=$(mktemp -d)
  [ "$k" = lost ] && [ -z "${CITY+x}" ] && export CITY=   # show Mushroom Kingdom instead of the sim's default city
  if SKIT=$s KIND=$k SECS=$secs ./host sim.lua ../package "$d" skits.lua 2>"$d/err"; then
    in=(-f rawvideo -pix_fmt rgb565le -s 320x240 -framerate 20 ${from:+-ss "$from"} -i "$d/film.rgb565")
    ffmpeg -loglevel error -y "${in[@]}" -vf "${HALF:+format=rgb24,format=gbrp,scale=iw/2:ih/2:flags=neighbor,}split[a][b];[a]palettegen=max_colors=64[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" "$OUT/$PRE$n.gif"
    [ -z "$STRIP" ] || ffmpeg -loglevel error -y "${in[@]}" -vf "fps=${FPS:-2},tile=5x4:padding=4:color=gray" -frames:v 1 "$OUT/$PRE$n.png"
    [ -z "$STRIP" ] || case $OUT in /*) echo "$OUT/$PRE$n.gif";; *) echo "sim/$OUT/$PRE$n.gif";; esac
  else echo "FAILED $s:$k"; sed '/^stack traceback/,$d' "$d/err" | grep -v "^draw" | head -4; rm -r "$d"; return 1; fi
  rm -r "$d"
}
export -f film
what="$*"; [ -n "$what" ] || what=$(../tools/build_catalog.py --films sky any)
read -ra L <<<"$(tr '\n' ' ' <<<"$what")"
for it in "${L[@]}"; do
  IFS=: read -r s k secs from <<<"$it"; n=$s
  [ "$(printf '%s\n' "${L[@]}" | grep -c "^${s//./\\.}:")" -gt 1 ] && n=${s}_$k
  echo "$s:$k:$secs:$from:$n"
done | xargs -P "$(nproc)" -I{} bash -c 'film "$1"' _ {} || exit 1
