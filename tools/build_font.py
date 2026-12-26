#!/usr/bin/env python3
"""Pack a Fusion Pixel BDF into the compact font format used by package/gfx.lua.

usage: python3 -I build_font.py <zip> <px> <out.bin>
Layout (little endian): "CFNT" u8 px, u8 ascent, u16 count,
  count*u16 codepoints (sorted), count*u8 advance, count*(px*u16) rows, MSB = left pixel.
"""
import struct, sys, zipfile
zpath, px, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]

want = set(range(0x20, 0x7F))
for hi in range(0xA1, 0xF8):            # GB2312: symbols + level 1/2 hanzi
    if 0xA4 <= hi <= 0xAF: continue
    for lo in range(0xA1, 0xFF):
        try: want.add(ord(bytes((hi, lo)).decode("gb2312")))
        except (UnicodeDecodeError, TypeError): pass
want |= {ord(c) for c in "°℃·…—“”‘’✓★☆♪♥→←↑↓•×"}

z = zipfile.ZipFile(zpath)
names = [n for n in z.namelist() if n.endswith(".bdf")]
name = next(n for n in names if "zh_hans" in n)
glyphs, ascent, cur, bitmap = {}, px, None, None
for line in z.read(name).decode("utf-8", "replace").splitlines():
    k, _, v = line.partition(" ")
    if k == "FONT_ASCENT": ascent = int(v)
    elif k == "STARTCHAR": cur = {}
    elif k == "ENCODING": cur["cp"] = int(v.split()[0])
    elif k == "DWIDTH": cur["adv"] = int(v.split()[0])
    elif k == "BBX": cur["bbx"] = tuple(map(int, v.split()))
    elif k == "BITMAP": bitmap = []
    elif k == "ENDCHAR":
        if cur["cp"] in want:
            w, h, ox, oy = cur["bbx"]; rows = [0] * px
            # centre the em box: glyph rows are placed relative to a px-high cell
            top = (px - (px // 6 if px >= 12 else 1)) - (oy + h)
            for i, b in enumerate(bitmap):
                y = top + i
                if not b or not 0 <= y < px: continue
                bits = int(b, 16) << 16 >> (len(b) * 4) if len(b) <= 4 else int(b[:4], 16)
                rows[y] |= (bits >> ox if ox >= 0 else bits << -ox) & 0xFFFF
            glyphs[cur["cp"]] = (min(cur["adv"], 16), rows)
        bitmap = None
    elif bitmap is not None: bitmap.append(line.strip())
cps = sorted(glyphs)
with open(out, "wb") as f:
    f.write(b"CFNT" + struct.pack("<BBH", px, ascent, len(cps)))
    f.write(struct.pack(f"<{len(cps)}H", *cps))
    f.write(bytes(glyphs[c][0] for c in cps))
    for c in cps: f.write(struct.pack(f"<{px}H", *glyphs[c][1]))
print(name, len(cps), "glyphs; missing", len(want - set(cps)))
for ch in "周g8":
    print(ch, glyphs[ord(ch)][0]); print("\n".join(format(r, "016b").replace("0", ".").replace("1", "#") for r in glyphs[ord(ch)][1]))
