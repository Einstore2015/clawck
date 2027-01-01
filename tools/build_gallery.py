#!/usr/bin/env python3
"""Refresh the catalogs in docs/ and the data inside docs/gallery.html.

usage: tools/build_gallery.py [--check | --films | --single [FILE]]
  --check   change nothing. Fails with 1 if something is wrong, such as a document that shows a film nobody makes,
            and with 3 if all is well and only the catalogs or the page are behind the code
  --films   change nothing. Lists what the demos at the top of the page need filmed, one sky a line: SKY name:sky ... for sim/gallery.sh
  --single  also write a copy with every film inside, one file to show or send -> dist/clawck-gallery.html, or FILE
The actions and the skies they are filmed under come from the comments above them, see tools/build_catalog.py, their films from docs/media,
and the pixel letters from package/font/f12.bin. The dates of the festivals and their icons
come from the app itself, run by sim/calendar.lua, and so do the chances of the stories and what goes with what, by sim/rules.lua.
The page has no other copy of any of it.
"""
import argparse, base64, json, pathlib, re, struct, subprocess, sys, tempfile
sys.dont_write_bytecode = True
import build_catalog
root = pathlib.Path(__file__).resolve().parent.parent
page = root / "docs/gallery.html"
LEFT = {"easter"}                                               # the icon of a festival is what stands right of the clock, for these what stands left
# The demos: the skies to choose from, the gestures to combine, and what a job for the agent takes. Each sky adds about 1.8 MB of films
DEMO_SKIES = "clear rain snow wind night".split()
DEMO_GESTURES = "wave hum yawn scratch wink stomp".split()
# The scenes of a job: how long to film, and where to begin. The two later ways to wait begin when he is down in front already, and sleepy.sign when he wakes up over the sign
DEMO_JOB = {**dict.fromkeys("mood.thinking tool.read tool.web tool.pen tool.term mood.knock mood.done mood.cancelled".split(), ""), "mood.watch": "8:1", "mood.asleep": "8:1", "sleepy.sign": "7:2.8"}
# Woken at night: how long to film, and where to begin, since on the page he has to react as soon as somebody presses the button
DEMO_NIGHT = {"sleepy.wake": "9:1.5", "sleepy.start": "9:4", "sleepy.back": "8:2.6", "sleepy.hush": "7:1.5"}
cli = argparse.ArgumentParser(description="Refresh the data inside docs/gallery.html.")
mode = cli.add_mutually_exclusive_group()
mode.add_argument("--check", action="store_true", help="change nothing, and fail with 1 if something is wrong, with 3 if the catalogs or the page are only behind the code")
mode.add_argument("--films", action="store_true", help="change nothing, and list what the demos need filmed: SKY name:sky ...")
mode.add_argument("--single", nargs="?", type=pathlib.Path, const=root / "dist/clawck-gallery.html", metavar="FILE", help="also write a copy with every film inside (default: dist/clawck-gallery.html)")
args = cli.parse_args()


def catalog(text):
    """[(heading, last column, [(name, text, when)])] for every table of actions."""
    out, heading = [], None
    for line in text.splitlines():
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


def rules():
    """From sim/rules.lua, cut down to what the demos show: see there. ways: how many combinations of sky, pose and gesture there are in all."""
    subprocess.run([root / "sim/build.sh"], check=True)
    with tempfile.TemporaryDirectory() as d:
        out = subprocess.run(["./host", "sim.lua", "../package", d, "rules.lua"], cwd=root / "sim", check=True, capture_output=True, text=True).stdout
    r = {"skies": DEMO_SKIES, "stories": {}, "outfit": {}, "pose": {}, "gesture": {}, "mix": {s: {} for s in DEMO_SKIES}, "ways": 0, "night": [*DEMO_NIGHT]}
    parts = lambda s: [] if s == "-" else s.split(",")
    for kind, name, *rest in map(str.split, out.splitlines()):
        if kind == "story":
            chance = {k: float(v) for k, v in (c.split("=") for c in rest[2:]) if k in DEMO_SKIES}
            if chance: r["stories"][name] = {"dur": float(rest[0]), "rest": int(rest[1]), "chance": chance}
        elif kind == "outfit" and name in DEMO_SKIES: r["outfit"][name] = rest
        elif kind == "pose" and set(rest[1:]) & set(DEMO_SKIES): r["pose"][name] = parts(rest[0])
        elif kind == "gesture" and name in DEMO_GESTURES: r["gesture"][name] = parts(rest[0])
        elif kind == "mix":
            r["ways"] += len(rest) - 1
            if name in DEMO_SKIES: r["mix"][name][rest[0]] = [g for g in DEMO_GESTURES if g in rest[1:]]
    if unknown := set(DEMO_GESTURES) - set(r["gesture"]): sys.exit(f"DEMO_GESTURES in tools/build_gallery.py has no gesture called {', '.join(sorted(unknown))}")
    return r


def demo_films(r):
    """sky -> what to film under it for the demos, {name: how sim/films.sh takes it}. sim/gallery.sh saves them as demo_SKY_NAME.gif"""
    names = {sky: [*(n for n, s in r["stories"].items() if sky in s["chance"]), *DEMO_JOB, "pet",
                  *(p for p in r["mix"][sky] if p != "stand"), *(f"{p}+{g}" for p, fits in r["mix"][sky].items() for g in fits)] for sky in r["skies"]}
    films = {sky: {n: f"{n}:{sky}:{DEMO_JOB.get(n, '')}".rstrip(":") for n in l} for sky, l in names.items()}
    films.setdefault("night", {}).update({n: f"{n}:night:{how}" for n, how in DEMO_NIGHT.items()})
    return films


demo = rules()
demos = [f"demo_{sky}_{n}" for sky, names in demo_films(demo).items() for n in names]
if args.films:
    for sky, names in demo_films(demo).items(): print(sky, *names.values())
    sys.exit()

html = page.read_text(encoding="utf-8")
actions = build_catalog.read()
texts = build_catalog.render(actions)
en, zh = catalog(texts["en"]), catalog(texts["zh"])
skies, show = build_catalog.films(actions)

# The GIFs are not in git, so a fresh clone has none of them. What counts is that they would be made.
for path in [*root.glob("README*.md"), *root.glob("docs/*.md")]:
    unknown = sorted(set(re.findall(r"media/([\w.]+)\.gif", path.read_text(encoding="utf-8"))) - set(skies))
    if unknown: sys.exit(f"{path.relative_to(root)} shows films that no action has in its @film: {', '.join(unknown)}")

sections, chars = [], {chr(c) for c in range(0x20, 0x7F)}
for a, b in zip(en, zh):
    items = [{"name": f[0], "film": show[f[0]], "sky": skies[show[f[0]]], "text": [f[1], g[1]], "when": [f[2], g[2]]} for f, g in zip(a[2], b[2])]
    sections.append({"key": a[0], "title": [a[0], b[0]], "col": [a[1], b[1]], "items": items})
    chars |= set(a[0] + b[0])
for pair in re.findall(r'px: \["(.*?)", "(.*?)"\]', html): chars |= set("".join(pair))

dump = lambda v: json.dumps(v, ensure_ascii=False).replace("</", "<\\/")
lines = [dump({k: v for k, v in s.items() if k != "items"})[:-1] + ', "items": [\n' + ",\n".join(map(dump, s["items"])) + "]}" for s in sections]
years, hats, icons = festivals()
listed = {f["name"] for s in sections for f in s["items"]}
if set(icons) - listed: sys.exit(f"no --- @action comment for the festivals {', '.join(sorted(set(icons) - listed))}")
rows = lambda v: "{\n" + ",\n".join(f"{dump(k)}: {dump(x)}" for k, x in v.items()) + "}"
data = '{"sections": [\n' + ",\n".join(lines) + '],\n"years": ' + rows(years) + ',\n"icons": ' + rows(icons) + ',\n"hats": ' + rows(hats) + ',\n"rules": ' + dump(demo) + ',\n"font": ' + dump(font(chars)) + "}"
new, n = re.subn(r'(<script type="application/json" id="data">).*?(</script>)', lambda m: m[1] + data + m[2], html, flags=re.S)
assert n == 1, "the data block is gone"
count = sum(len(s["items"]) for s in sections)
wanted = list(dict.fromkeys([f["film"] for s in sections for f in s["items"]] + demos))
missing = [f for f in wanted if not (root / f"docs/media/{f}.gif").is_file()]
note = f" ({len(missing)} GIFs not generated locally)" if missing else ""
behind = [str(p.relative_to(root)) for p, text in [*((build_catalog.DOCS[k], t) for k, t in texts.items()), (page, new)] if p.read_text(encoding="utf-8") != text]
if not behind: print(f"the catalogs and docs/gallery.html are up to date, {count} films{note}")
elif args.check: print(f"behind the code: {', '.join(behind)}. Fine in a pull request; whoever merges it runs sim/gallery.sh"); sys.exit(3)
else:
    build_catalog.write(texts); page.write_text(new, encoding="utf-8")
    print(f"updated {', '.join(behind)}, {count} films{note}")

if args.single:
    out = args.single.resolve()
    if out == page: sys.exit("--single would overwrite docs/gallery.html, choose another file")
    if missing: sys.exit(f"docs/media/{missing[0]}.gif is missing, run sim/gallery.sh")
    films = {f: base64.b64encode((root / f"docs/media/{f}.gif").read_bytes()).decode() for f in wanted}
    media = '\n<script type="application/json" id="media">' + json.dumps(films) + "</script>"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(re.sub(r'(?<=<script type="application/json" id="data">).*?</script>', lambda m: m[0] + media, new, count=1, flags=re.S), encoding="utf-8")
    print(f"{out} written, {out.stat().st_size / 1e6:.1f} MB")
