#!/usr/bin/env bash
# Start a new action from an example that works: a coin falls on his head, he sighs, a ladybird walks over his head.
# usage: sim/new.sh story|gesture|pose NAME [--write]
#   story    under every sky, plays now and then when nothing is going on
#   gesture  something small, on top of his outfit and his pose
#   pose     how he rests, for minutes
#   NAME     small letters only, and not taken yet
#   Prints the code and says where it goes. --write puts it there.
# For one sky, for a time of day and for everything else: "Where it goes" in docs/animation.md
set -euo pipefail
cd "$(dirname "$0")"; P=${PACKAGE:-../package}      # PACKAGE: another package, for the tests
stop() { echo "$1" >&2; exit 1; }
usage() { sed -n '2,9s/^# \{0,1\}//p' new.sh >&2; exit 1; }
[ $# -ge 2 ] || usage
kind=$1 name=$2
# The file, and the line above which the new one goes: the first that matches this, after one that matches that
case $kind in
  story) f=skits_any.lua after='.' line='^  return any$' film=partly;;
  gesture) f=gestures.lua after='.' line='^  for _, file in ipairs[(][{] "gestures_weather"' film=cloudy;;
  pose) f=moves.lua after='^  local rest = [{]$' line='^  [}]$' film=cloudy;;
  *) usage;;
esac
[[ $name =~ ^[a-z]+$ ]] || stop "A name is made of small letters only, such as ladybird, not $name"
! grep -qE "^ *--- @action $name\$" "$P"/*.lua || stop "There is an action called $name already, see docs/actions.md"
at=$(awk -v after="$after" -v line="$line" '!on && $0 ~ after { on = 1; next } on && $0 ~ line { print NR; exit }' "$P/$f")
[ -n "$at" ] || stop "$f looks different from what sim/new.sh expects. Its examples are in sim/examples/"
code=$(sed "s/NAME/$name/g" "examples/$kind.lua"; echo .); code=${code%.}      # the dot keeps the empty line at the end
if [ "${3:-}" = --write ]; then
  t=$(mktemp); { head -n $((at - 1)) "$P/$f"; printf %s "$code"; tail -n +"$at" "$P/$f"; } > "$t"; cat "$t" > "$P/$f"; rm "$t"
  echo "Written to package/$f, line $at."
else
  [ $# -eq 2 ] || usage
  printf %s "$code"; echo "This goes into package/$f, above line $at. Or let me do it: sim/new.sh $kind $name --write" >&2
fi
cat >&2 <<END
Then:
  sim/films.sh $name:$film
      films it: look at sim/shots/skit_$name.gif, change the code, film it again
  sim/test.sh
      once it is the way you want it, and the two TODO lines say what happens
END
