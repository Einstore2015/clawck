#!/usr/bin/env bash
# Film acts as GIFs -> sim/shots/skit_<name>.gif, and a strip skit_<name>.png (2 frames a second).
# usage: sim/films.sh [name:weather[:seconds] ...]   e.g. box:rain sit:snow yawn:night sit+yawn:rain late:clear flop+lazy:clear tool.term:partly mood.done:clear work.wall:snow pet:partly
#   Without arguments, every story. The names are listed in docs/actions.md.
#   A name filmed under several skies gets the sky in its file name: sit_snow.
#   ON=[year-]month-day films on that date, for the festivals: ON=10-31, ON=2027-2-6. BIRTHDAY=month-day sets the birthday.
#   OUT=dir PRE= STRIP= changes the folder, drops the skit_ prefix, skips the strips.
set -euo pipefail
cd "$(dirname "$0")"; ./build.sh; export OUT="${OUT:-shots}" PRE="${PRE-skit_}" STRIP="${STRIP-1}"; mkdir -p "$OUT"
ALL="sunspot:clear plane:partly doze:cloudy torch:fog catch:drizzle boat:rain zap:storm snowman:snow kite:wind lolly:hot firefly:night
 lens:clear bubble:clear tap:rain snowball:snow static:storm flag:wind egg:hot
 vacuum:clear cookie:cloudy flower:partly gum:snow peek:rain box:night dance:clear breath:snow magic:partly mime:cloudy"
film() {
  IFS=: read -r s k secs n <<<"$1"; d=$(mktemp -d)
  if SKIT=$s KIND=$k SECS=$secs ./host sim.lua ../package "$d" skits.lua 2>"$d/err"; then
    in=(-f rawvideo -pix_fmt rgb565le -s 320x240 -framerate 20 -i "$d/film.rgb565")
    ffmpeg -loglevel error -y "${in[@]}" -vf "split[a][b];[a]palettegen=max_colors=64[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" "$OUT/$PRE$n.gif"
    [ -z "$STRIP" ] || ffmpeg -loglevel error -y "${in[@]}" -vf "fps=${FPS:-2},tile=5x4:padding=4:color=gray" -frames:v 1 "$OUT/$PRE$n.png"
  else echo "FAILED $1"; head -4 "$d/err"; rm -r "$d"; return 1; fi
  rm -r "$d"
}
export -f film
read -ra L <<<"$(tr '\n' ' ' <<<"${*:-$ALL}")"
for it in "${L[@]}"; do
  IFS=: read -r s k secs <<<"$it"; n=$s
  [ "$(printf '%s\n' "${L[@]}" | grep -c "^${s//./\\.}:")" -gt 1 ] && n=${s}_$k
  echo "$s:$k:$secs:$n"
done | xargs -P "$(nproc)" -I{} bash -c 'film "$1"' _ {}
