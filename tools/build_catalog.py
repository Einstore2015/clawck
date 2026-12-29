#!/usr/bin/env python3
"""Make the tables of docs/actions.md and docs/actions.zh-CN.md from the comments above the actions in package/*.lua.

usage: tools/build_catalog.py [--lint | --films [SECTION ...] | --festivals]
  (nothing)    refresh the tables in both catalogs. tools/build_gallery.py does that as well, and then the page
  --lint       change nothing, and fail if a comment is incomplete
  --films      list what to film, as sim/films.sh takes it: name:sky[:seconds]. Of all sections, or only of these
  --festivals  list the festivals to film, name:date

The comment goes right above the code of the action:

  --- @action hello
  --- @en Waves, and the wave ends in a ring of sparks. | All
  --- @zh 挥手，最后甩出一圈火花。 | 任何场景
  --- @film clear

  @en, @zh   what happens | when, or under which skies: the last two columns of the table
  @film      the skies to film it under, each with the seconds if the usual length does not do: clear:18 partly. The gallery shows the first one.
             For a festival, the date to film it on
  @section   which table: it counts for every action below it in the file, up to the next one. The tables are marked <!-- actions: SECTION -->

The rows keep the order they have in docs/actions.md, and a new one goes below the action above it in the code. To move one, move its line there and run this again.
"""
import argparse, pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent
DOCS = {"en": root / "docs/actions.md", "zh": root / "docs/actions.zh-CN.md"}
SKIES = "clear partly cloudy fog drizzle rain storm snow wind hot night lost".split()
MARK = re.compile(r"<!-- actions: (\w+) -->")


def tables(text):
    """section -> (first, last) of the lines that hold its rows"""
    lines, found = text.split("\n"), {}
    for i, line in enumerate(lines):
        if not (mark := MARK.fullmatch(line.strip())): continue
        head = next(k for k in range(i, len(lines)) if lines[k].startswith("| "))
        end = first = head + 2                                       # after the names of the columns and the line below them
        while end < len(lines) and lines[end].startswith("| "): end += 1
        found[mark[1]] = first, end
    return found


def read():
    """Every action from the comments, in the order of the code: [{name, section, en: (what, when), zh: the same, film: [(sky or date, seconds or None)], at: file:line}]. Stops if something is wrong with them."""
    actions, wrong, sections = [], [], set(tables(DOCS["en"].read_text(encoding="utf-8")))
    for path in sorted((root / "package").glob("*.lua")):
        section, open_ = None, None
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            at = f"{path.relative_to(root)}:{n}"
            tag = re.match(r"\s*---\s*@(\w+)\s*(.*?)\s*$", line)
            if not tag:
                if re.match(r"\s*---(?!-)", line): wrong.append(f"{at}: a line with --- that has no @ after it; an ordinary comment starts with --")
                open_ = None; continue
            key, value = tag.groups()
            if key == "section":
                if value not in sections: wrong.append(f"{at}: there is no section {value or 'without a name'} in docs/actions.md, only {', '.join(sorted(sections))}")
                section, open_ = value, None
            elif key == "action":
                if not section: wrong.append(f"{at}: which section does {value} belong to? There is no --- @section above it")
                if not re.fullmatch(r"[a-z]+(\.[a-z]+)?", value): wrong.append(f"{at}: a name is made of small letters, not {value!r}")
                if any(a["name"] == value for a in actions): wrong.append(f"{at}: there is another action called {value}")
                open_ = {"name": value, "section": section, "at": at}; actions.append(open_)
            elif not open_: wrong.append(f"{at}: @{key} without an --- @action right above it")
            elif key in ("en", "zh"):
                parts = value.split(" | ")
                if value.startswith("TODO"): wrong.append(f"{at}: @{key} still says TODO")
                elif len(parts) != 2 or not all(p.strip() for p in parts): wrong.append(f"{at}: @{key} takes what happens and when, with ' | ' in between")
                else: open_[key] = tuple(p.strip() for p in parts)
            elif key == "film":
                open_["film"] = []
                for part in value.split():
                    take = re.fullmatch(r"((?:\d+-)?\d+-\d+)" if section == "festivals" else r"(%s)(?::(\d+))?" % "|".join(SKIES), part)
                    if take: open_["film"].append((take[1], take[2] if section != "festivals" else None))
                    else: wrong.append(f"{at}: cannot film under {part!r}. " + ("It takes a date: 10-31 or 2027-2-6" if section == "festivals" else f"The skies are {', '.join(SKIES)}, with :seconds if need be"))
                if len({s for s, _ in open_["film"]}) < len(open_["film"]): wrong.append(f"{at}: the same sky twice")
            else: wrong.append(f"{at}: @{key} is not one of @section, @action, @en, @zh, @film")
    for a in actions:
        missing = [f"@{k}" for k in ("en", "zh", "film") if not a.get(k)]
        if missing and not any(w.startswith(a["at"].split(":")[0]) for w in wrong): wrong.append(f"{a['at']}: {a['name']} has no {' and no '.join(missing)}")
    if wrong: sys.exit("\n".join(wrong) + "\nHow to write them: tools/build_catalog.py --help")
    return actions


def takes(actions):
    """What to film, without the festivals: {(name, sky): seconds or None}. A scene is him standing there under that sky."""
    out = {}
    for a in actions:
        if a["section"] == "festivals": continue
        for sky, secs in a["film"]:
            key = "stand" if a["section"] == "scenes" else a["name"], sky
            out[key] = out.get(key) or secs
    return out


def films(actions):
    """The file of each film, as sim/films.sh and sim/gallery.sh name them, and its sky: {file: sky}; and the one that shows an action: {name: file}"""
    names = [name for name, _ in takes(actions)]
    file = lambda name, sky: name if names.count(name) == 1 else f"{name}_{sky}"
    skies = {file(name, sky): sky for name, sky in takes(actions)}
    show = {}
    for a in actions:
        if a["section"] == "festivals": show[a["name"]] = f"{a['name']}_stand"; skies[f"{a['name']}_stand"] = "partly"
        else: show[a["name"]] = file("stand" if a["section"] == "scenes" else a["name"], a["film"][0][0])
    return skies, show


def render(actions):
    """Both catalogs with their tables refreshed: {"en": text, "zh": text}"""
    old = DOCS["en"].read_text(encoding="utf-8")
    lines, order = old.split("\n"), {}
    for section, (first, end) in tables(old).items():
        now = [a["name"] for a in actions if a["section"] == section]
        rows = [n for n in (line.split("`")[1] for line in lines[first:end]) if n in now]
        for i, name in enumerate(now):
            if name not in rows: rows.insert(rows.index(now[i - 1]) + 1 if i else 0, name)
        order[section] = rows
    by_name, out = {a["name"]: a for a in actions}, {}
    for lang, path in DOCS.items():
        lines = path.read_text(encoding="utf-8").split("\n")
        where = tables("\n".join(lines))
        if set(where) != set(order): sys.exit(f"{path.relative_to(root)} and {DOCS['en'].relative_to(root)} do not have the same <!-- actions: --> marks")
        for section, (first, end) in sorted(where.items(), key=lambda s: -s[1][0]):      # from the bottom up, so that the numbers above stay right
            lines[first:end] = [f"| `{n}` | {by_name[n][lang][0]} | {by_name[n][lang][1]} |" for n in order[section]]
        out[lang] = "\n".join(lines)
    return out


def write(texts):
    """Writes the catalogs that have changed, and returns their paths."""
    changed = [lang for lang, path in DOCS.items() if path.read_text(encoding="utf-8") != texts[lang]]
    for lang in changed: DOCS[lang].write_text(texts[lang], encoding="utf-8")
    return [str(DOCS[lang].relative_to(root)) for lang in changed]


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter, usage=argparse.SUPPRESS)
    mode = cli.add_mutually_exclusive_group()
    mode.add_argument("--lint", action="store_true", help=argparse.SUPPRESS)
    mode.add_argument("--films", nargs="*", help=argparse.SUPPRESS)
    mode.add_argument("--festivals", action="store_true", help=argparse.SUPPRESS)
    args = cli.parse_args()
    found = read()
    if args.lint: render(found); print(f"{len(found)} actions have their comment")
    elif args.festivals: print("\n".join(f"{a['name']}:{a['film'][0][0]}" for a in found if a["section"] == "festivals"))
    elif args.films is not None:
        if unknown := set(args.films) - {a["section"] for a in found}: sys.exit(f"no such section: {', '.join(sorted(unknown))}")
        print("\n".join(":".join(filter(None, (*key, secs))) for key, secs in takes([a for a in found if not args.films or a["section"] in args.films]).items()))
    else: print(", ".join(write(render(found))) or "both catalogs are up to date")
