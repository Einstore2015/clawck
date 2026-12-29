#!/usr/bin/env python3
"""Refresh the data inside docs/gallery.html.

usage: tools/build_gallery.py [--check | --single [FILE]]
  --check   change nothing, and fail if the page is out of date or a document shows a film that sim/gallery.sh does not make
  --single  also write a copy with every film inside, one file to show or send -> dist/clawd-cubic-gallery.html, or FILE
The actions come from the tables in docs/actions.md and docs/actions.zh-CN.md, their films in docs/media and the sky
each was filmed under from sim/gallery.sh, and the pixel letters from package/font/f12.bin. The dates of the festivals and their icons
come from the app itself, run by sim/calendar.lua. The page has no other copy of any of it.
"""
import argparse, base64, json, pathlib, re, struct, subprocess, sys, tempfile
root = pathlib.Path(__file__).resolve().parent.parent
page = root / "docs/gallery.html"
SHOW = {"stand": "partly", "sit": "rain", "late": "cloudy"}     # filmed under several skies: the one the gallery shows
LEFT = {"easter"}                                               # the icon of a festival is what stands right of the clock, for these what stands left
cli = argparse.ArgumentParser(description="Refresh the data inside docs/gallery.html.")
mode = cli.add_mutually_exclusive_group()
mode.add_argument("--check", action="store_true", help="change nothing, and fail if the page is out of date")
mode.add_argument("--single", nargs="?", type=pathlib.Path, const=root / "dist/clawd-cubic-gallery.html", metavar="FILE", help="also write a copy with every film inside (default: dist/clawd-cubic-gallery.html)")
args = cli.parse_args()


def catalog(path):
    """[(heading, last column, [(name, text, when)])] for every table of actions."""
    out, heading = [], None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("## "): heading = line[3:].strip()
        if not line.startswith("| "): continue
        cells = [c.strip() for c in line.strip().strip("|").split(" | ")]
        if cells[0].startswith("`"): out[-1][2].append((cells[0].strip("`"), cells[1], cells[2]))
        elif not cells[0].startswith("-"): out.append((heading, cells[2], []))
    return out


def font(chars):
    """char -> advance as one hex digit, then 12 rows of 3 hex digits, left pixel first."""
    b = (root / "package/font/f12.bin").read_bytes()
    px, n = b[4], struct.unpack_from("<H", b, 6)[0]
    at = {chr(c): i for i, c in enumerate(struct.unpack_from(f"<{n}H", b, 8))}
    missing = sorted(set(chars) - set(at))
    if missing: sys.exit(f"not in the pixel font: {''.join(missing)}")
    rows = lambda i: struct.unpack_from(f"<{px}H", b, 8 + 3 * n + i * px * 2)
    return {c: f"{b[8 + 2 * n + at[c]]:x}" + "".join(f"{r >> 4:03x}" for r in rows(at[c])) for c in sorted(set(chars))}


def icon(frame, x0, x1, y0=126, y1=200, wide=320):
    """What a frame shows in there, cut to size: [width, height, [[colour, path], ...]]."""
    px = struct.unpack(f"<{len(frame) // 2}H", frame)
    lit = [(x, y) for y in range(y0, y1) for x in range(x0, x1) if px[y * wide + x]]
    xs, ys = [p[0] for p in lit], [p[1] for p in lit]
    x0, x1, y0, y1 = min(xs), max(xs) + 1, min(ys), max(ys) + 1
    runs, paths = {}, {}                        # runs still growing downwards: (x, width, colour) -> top row
    for y in range(y0, y1 + 1):
        row, x = set(), x0
        while y < y1 and x < x1:
            n = next((i for i in range(x, x1) if px[y * wide + i] != px[y * wide + x]), x1) - x
            if px[y * wide + x]: row.add((x, n, px[y * wide + x]))
            x += n
        for r in [r for r in runs if r not in row]:
            top = runs.pop(r); paths.setdefault(r[2], []).append((top, r[0], f"M{r[0] - x0} {top - y0}h{r[1]}v{y - top}h-{r[1]}z"))
        for r in row: runs.setdefault(r, y)
    rgb = lambda c: f"#{(c >> 11) * 255 // 31:02x}{(c >> 5 & 63) * 255 // 63:02x}{(c & 31) * 255 // 31:02x}"
    return [x1 - x0, y1 - y0, [[rgb(c), "".join(d for _, _, d in sorted(paths[c]))] for c in sorted(paths)]]


def festivals():
    """From sim/calendar.lua: the weeks of each year, {year: [[name, from, to, day]]}, an icon for each festival, and the hats, {name: [[colour, path], ...]}, to be drawn in this order."""
    subprocess.run([root / "sim/build.sh"], check=True)
    with tempfile.TemporaryDirectory() as d:
        out = subprocess.run(["./host", "sim.lua", "../package", d, "calendar.lua"], cwd=root / "sim", check=True, capture_output=True, text=True).stdout
        years, hats = {}, {}
        for y, name, *n in map(str.split, out.splitlines()):
            if y != "hat": years.setdefault(y, []).append([name, *map(int, n)]); continue
            (x, top, w, h), colour, parts = map(int, n[:4]), "#" + n[4], hats.setdefault(name, [])
            if not parts or parts[-1][0] != colour: parts.append([colour, ""])
            parts[-1][1] += f"M{x} {top}h{w}v{h}h-{w}z"
        return years, hats, {f.stem: icon(f.read_bytes(), *((0, 54) if f.stem in LEFT else (266, 320))) for f in sorted(pathlib.Path(d).glob("*.rgb565"))}


html = page.read_text(encoding="utf-8")
en, zh = catalog(root / "docs/actions.md"), catalog(root / "docs/actions.zh-CN.md")
names = lambda c: [[f[0] for f in s[2]] for s in c]
if names(en) != names(zh): sys.exit("docs/actions.md and docs/actions.zh-CN.md list different actions")

skies = {}                                      # as films.sh names them: a name filmed under several skies gets the sky in its file name
script = (root / "sim/gallery.sh").read_text() + "\n"
takes = re.findall(r"(?<=\s)([a-z.]+):([a-z]+)(?::\d+)?(?=\s)", script)
for name, sky in takes: skies[name if [t[0] for t in takes].count(name) == 1 else f"{name}_{sky}"] = sky
dated, sky = re.search(r"^for f in (.*?); do .* stand:([a-z]+)", script, re.M).groups()      # the festivals, name:date
for name in re.findall(r"([a-z]+):[\d-]+", dated): skies[f"{name}_stand"] = sky

# The GIFs are not in git, so a fresh clone has none of them. What counts is that they would be made.
for path in [*root.glob("README*.md"), *root.glob("docs/*.md")]:
    unknown = sorted(set(re.findall(r"media/([\w.]+)\.gif", path.read_text(encoding="utf-8"))) - set(skies))
    if unknown: sys.exit(f"{path.relative_to(root)} shows films that sim/gallery.sh does not make: {', '.join(unknown)}")


def film(name):
    """The film of an action: its own name, with a sky if there are several, <festival>_stand for a festival, or stand_<scene> for a scene."""
    f = f"{name}_{SHOW[name]}" if name in SHOW else next((f for f in (name, f"{name}_stand") if f in skies), f"stand_{name}")
    if f not in skies: sys.exit(f"sim/gallery.sh does not film {name}, or films it under several skies and SHOW in {pathlib.Path(__file__).name} does not say which to use")
    return f


sections, chars = [], {chr(c) for c in range(0x20, 0x7F)}
for a, b in zip(en, zh):
    items = [{"name": f[0], "film": film(f[0]), "sky": skies[film(f[0])], "text": [f[1], g[1]], "when": [f[2], g[2]]} for f, g in zip(a[2], b[2])]
    sections.append({"key": a[0], "title": [a[0], b[0]], "col": [a[1], b[1]], "items": items})
    chars |= set(a[0] + b[0])
for pair in re.findall(r'px: \["(.*?)", "(.*?)"\]', html): chars |= set("".join(pair))

dump = lambda v: json.dumps(v, ensure_ascii=False).replace("</", "<\\/")
lines = [dump({k: v for k, v in s.items() if k != "items"})[:-1] + ', "items": [\n' + ",\n".join(map(dump, s["items"])) + "]}" for s in sections]
years, hats, icons = festivals()
listed = {f["name"] for s in sections for f in s["items"]}
if set(icons) - listed: sys.exit(f"docs/actions.md does not list {', '.join(sorted(set(icons) - listed))}")
rows = lambda v: "{\n" + ",\n".join(f"{dump(k)}: {dump(x)}" for k, x in v.items()) + "}"
data = '{"sections": [\n' + ",\n".join(lines) + '],\n"years": ' + rows(years) + ',\n"icons": ' + rows(icons) + ',\n"hats": ' + rows(hats) + ',\n"font": ' + dump(font(chars)) + "}"
new, n = re.subn(r'(<script type="application/json" id="data">).*?(</script>)', lambda m: m[1] + data + m[2], html, flags=re.S)
assert n == 1, "the data block is gone"
count = sum(len(s["items"]) for s in sections)
missing = [f["film"] for s in sections for f in s["items"] if not (root / f"docs/media/{f['film']}.gif").is_file()]
note = f" ({len(missing)} GIFs not generated locally)" if missing else ""
if new == html: print(f"docs/gallery.html is up to date, {count} films{note}")
elif args.check: sys.exit("docs/gallery.html is out of date, run tools/build_gallery.py")
else: page.write_text(new, encoding="utf-8"); print(f"docs/gallery.html updated, {count} films{note}")

if args.single:
    out = args.single.resolve()
    if out == page: sys.exit("--single would overwrite docs/gallery.html, choose another file")
    if missing: sys.exit(f"docs/media/{missing[0]}.gif is missing, run sim/gallery.sh")
    films = {f["film"]: base64.b64encode((root / f"docs/media/{f['film']}.gif").read_bytes()).decode() for s in sections for f in s["items"]}
    media = '\n<script type="application/json" id="media">' + json.dumps(films) + "</script>"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(re.sub(r'(?<=<script type="application/json" id="data">).*?</script>', lambda m: m[0] + media, new, count=1, flags=re.S), encoding="utf-8")
    print(f"{out} written, {out.stat().st_size / 1e6:.1f} MB")
