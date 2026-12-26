#!/usr/bin/env bash
# Upload an app directory to the Cubic and launch it.
# usage: tools/deploy.sh [dir=package] [--no-launch]
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
HOST="${CUBIC_HOST:?Set CUBIC_HOST in .env (copy from .env.example) or the environment}"; ID=clawd-cubic; SRC="${1:-package}"
B="http://$HOST"; D="/sd/apps/$ID"
curl -fsS -m 10 -X POST "$B/api/system/fs/mkdir?path=$D" >/dev/null 2>&1 || true
(cd "$SRC" && find . -mindepth 1 -type d -printf '%P\n' | sort) | while read -r d; do
  curl -fsS -m 10 -X POST "$B/api/system/fs/mkdir?path=$D/$d" >/dev/null 2>&1 || true
done
SEEN=.deployed; touch "$SEEN"
REMOTE=$(for d in "" $(cd "$SRC" && find . -mindepth 1 -type d -printf '/%P\n'); do curl -fsS -m 10 "$B/api/system/fs/list?path=$D$d"; done)
(cd "$SRC" && find . -type f -printf '%P\n' | sort) | while read -r f; do
  want=$(stat -c %s "$SRC/$f"); sum=$(sha256sum < "$SRC/$f" | cut -c1-16)
  # unchanged since our last upload, and still there with the right size
  grep -qxF "$HOST $f $sum" "$SEEN" && grep -qF "\"path\":\"$D/$f\",\"type\":\"file\",\"is_dir\":false,\"size\":$want," <<<"$REMOTE" && continue
  got=$(curl -fsS -m 120 -X PUT --data-binary "@$SRC/$f" -H 'Content-Type: application/octet-stream' "$B/api/system/fs/upload?path=$D/$f" | sed -nE 's/.*"size":([0-9]+).*/\1/p')
  [ "$got" = "$want" ] || { echo "size mismatch $f: want $want got $got" >&2; exit 1; }
  sed -i "\\|^$HOST $f |d" "$SEEN"; echo "$HOST $f $sum" >> "$SEEN"
  echo "  $f ($want)"
done
wait_app() { # poll until current_app matches the pattern
  for _ in $(seq 40); do
    curl -sS -m 5 "$B/api/system/state" 2>/dev/null | grep -qE "\"current_app\":$1" && return 0; sleep 0.25
  done; return 1
}
if ! curl -fsS -m 10 "$B/api/system/state" | grep -q "\"id\":\"$ID\""; then
  # First install: firmware has no rescan route, so borrow DevRun, then restore it.
  bak=$(mktemp); curl -fsS -m 20 "$B/api/system/fs/file?path=/sd/apps/devrun/main.lua" -o "$bak"
  curl -fsS -m 10 -X POST --data-binary 'print(app.rescan()) app.exit()' "$B/devtools/api/code/run" >/dev/null
  for _ in $(seq 40); do curl -sS -m 5 "$B/api/system/state" | grep -q "\"id\":\"$ID\"" && break; sleep 0.25; done
  curl -fsS -m 10 -X PUT --data-binary "@$bak" "$B/api/system/fs/upload?path=/sd/apps/devrun/main.lua" >/dev/null
fi
if [ "${2:-}" != "--no-launch" ]; then
  curl -fsS -m 10 -X POST "$B/api/system/exit" >/dev/null 2>&1 || true
  wait_app null || true
  curl -sS -m 10 -X POST "$B/api/system/launch?id=$ID"; echo
fi
