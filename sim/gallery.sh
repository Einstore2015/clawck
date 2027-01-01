#!/usr/bin/env bash
# Film every action again, from the current code -> docs/media/*.gif, then refresh both catalogs and docs/gallery.html.
# What to film, and under which skies, comes from the comments above the actions, see tools/build_catalog.py
set -euo pipefail
cd "$(dirname "$0")"
films=$(../tools/build_catalog.py --films); festivals=$(../tools/build_catalog.py --festivals)
OUT=../docs/media PRE= STRIP= ./films.sh $films
for f in $festivals; do BIRTHDAY=6-18 ON=${f#*:} OUT=../docs/media PRE=${f%%:*}_ STRIP= ./films.sh stand:partly:15 & done; wait
../tools/build_gallery.py --films | while read -r sky names; do HALF=1 OUT=../docs/media PRE=demo_${sky}_ STRIP= ./films.sh $names < /dev/null; done      # for the demos at the top of the page
../tools/build_gallery.py
