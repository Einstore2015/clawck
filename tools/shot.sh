#!/usr/bin/env bash
# Save what the device is showing right now: tools/shot.sh out.png
set -euo pipefail
source "$(dirname "$0")/env.sh"
HOST="${CUBIC_HOST:?Set CUBIC_HOST in .env (copy from .env.example) or the environment}"
t=$(mktemp); trap 'rm "$t"' EXIT
curl -fsS -m 10 "http://$HOST/clawd-cubic/api/shot" -o "$t"
python3 -I -c '
import struct,sys
d=open(sys.argv[1],"rb").read(); assert len(d)==77312,len(d)
p=struct.unpack("<256H",d[:512]); sys.stdout.buffer.write(struct.pack("<%dH"%(len(d)-512),*(p[i] for i in d[512:])))' "$t" |
  ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb565le -s 320x240 -i - -vf scale=640:480:flags=neighbor "$1"
