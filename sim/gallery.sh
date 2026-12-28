#!/usr/bin/env bash
# Film everything shown in docs/ again, from the current code -> docs/media/*.gif, then refresh docs/gallery.html
set -euo pipefail
cd "$(dirname "$0")"
OUT=../docs/media PRE= STRIP= ./films.sh \
  stand:clear:18 stand:partly stand:cloudy:12 stand:fog stand:drizzle stand:rain stand:storm:10 stand:snow:9 stand:wind stand:hot:11 stand:night stand:lost:12 \
  sit:clear sit:rain sit:snow flop:cloudy:9 belly:partly back:night mood.sleeping:night \
  hop:partly spin:clear late:clear late:cloudy pet:partly tilt:partly \
  mood.thinking:partly mood.bulb:partly:8 mood.spark:partly:6 mood.compact:partly:9 mood.hourglass:partly:9 mood.coffee:partly:10 tool.read:partly tool.term:partly tool.web:partly tool.pen:partly mood.waiting:partly:4 mood.knock:partly:7 mood.done:partly:5 mood.error:partly:4 \
  mood.watch:partly mood.asleep:partly:10 mood.nod:partly:4 mood.beat:partly:10 mood.cancelled:partly:6 \
  work.wall:partly work.cups:partly work.tired:partly:8 work.band:partly:4 work.crew:partly \
  glance:partly yawn:night scratch:cloudy fly:partly glasses:clear stretch:snow sneeze:rain stomp:partly \
  sunspot:clear plane:partly doze:cloudy torch:fog catch:drizzle boat:rain zap:storm snowman:snow kite:wind lolly:hot firefly:night breath:snow \
  vacuum:partly cookie:cloudy flower:partly gum:cloudy peek:partly box:cloudy dance:partly ball:partly peephole:cloudy magic:partly mime:partly \
  wakeup:partly chime:partly twin:partly platform:partly lunch:partly:10 offwork:partly bedtime:night:11 \
  lunch.bite:partly lunch.gulp:partly lunch.tea:partly lunch.offer:partly lunch.daze:partly lunch.last:partly \
  bedtime.yawn:night bedtime.nod:night bedtime.slip:night bedtime.sheep:night bedtime.last:night:16
for f in spring:2027-2-6 valentine:2027-2-14 easter:2027-3-28 koinobori:5-5 midautumn:2027-9-15 coder:10-24 halloween:10-31 christmas:12-25 birthday:6-18; do BIRTHDAY=6-18 ON=${f#*:} OUT=../docs/media PRE=${f%%:*}_ STRIP= ./films.sh stand:partly:15 & done; wait      # the festivals, for docs/animation.md
../tools/build_gallery.py
