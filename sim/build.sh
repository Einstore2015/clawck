#!/usr/bin/env bash
# Builds sim/host against a Lua 5.5 configured like the device (32-bit ints and floats).
set -euo pipefail
cd "$(dirname "$0")"
C="${XDG_CACHE_HOME:-$HOME/.cache}/clawd-cubic"; L="$C/lua-5.5.0/src"
if [ ! -f "$L/liblua.a" ]; then
  mkdir -p "$C"; curl -fsSL https://www.lua.org/ftp/lua-5.5.0.tar.gz | tar xz -C "$C"
  make -C "$C/lua-5.5.0" -j"$(nproc)" linux MYCFLAGS="-DLUA_32BITS=1 -fPIC" >/dev/null
fi
[ host -nt host.c ] || gcc -O2 -DLUA_32BITS=1 -I"$L" -o host host.c "$L/liblua.a" -lm -ldl -rdynamic
