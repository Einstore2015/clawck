#!/usr/bin/env python3
"""Is every name in package/*.lua known where it is used? Says what to write instead.

Lua takes an unknown name for nil, and that shows only once the line runs, if at all as something one can make sense of.
In every file with actions these work: C.RED for the colours, kit.sm for timing, props.burst for shared props, K.art for the rest.
The names come from palette.lua, kit.lua and flat.lua, so there is no list to keep here.
"""
import os, pathlib, re, subprocess, sys
root = pathlib.Path(__file__).resolve().parent.parent
package = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else root / "package")
luac = pathlib.Path(os.environ.get("XDG_CACHE_HOME") or pathlib.Path.home() / ".cache") / "clawd-cubic/lua-5.5.0/src/luac"
read = lambda name: (package / name).read_text(encoding="utf-8")

kit, props = read("kit.lua").split("function M.props(K)")
known = {
    "C": set(re.findall(r'\{ "(\w+)", 0', read("palette.lua"))),
    "kit": set(re.findall(r"^(?:function )?M\.(\w+)", kit, re.M)) | {"clamp", "lerp", "sm", "props"},
    "props": set(re.findall(r"^  (?:function )?P\.(\w+)", props, re.M)),
}
flat = read("flat.lua")
known["K"] = set(re.findall(r"(\w+) = ", flat.split("local K = {")[1].split("\n  }")[0])) | set(re.findall(r"\bK\.(\w+)(?= =|, K|\()", flat)) | {"props"}
MATH = set("abs ceil cos exp floor huge max min pi sin sqrt".split())
LUA = set("assert collectgarbage dofile error ipairs loadfile math next pairs pcall print select setmetatable string table tonumber tostring type".split())
FIRMWARE = set("app controller file http httpd key millis sjson sys time tmr viper wifi LV_IMG_CF_TRUE_COLOR".split())      # and lv_...

files, wrong = sorted(package.glob("*.lua")), []
say = lambda path, line, text: wrong.append((path.name, int(line), text))
listing = subprocess.run([luac, "-p", "-l", *files], capture_output=True, text=True)
if listing.returncode: sys.exit(re.sub(r"^.*?luac: ", "", listing.stderr.strip()).replace(str(package), "package"))
path = None
for text in listing.stdout.splitlines():
    if m := re.match(r"(?:main|function) <(.*):\d+,\d+>", text): path = pathlib.Path(m[1])
    elif m := re.search(r'\[(\d+)\]\s+[GS]ETTABUP .*_ENV "(\w+)"', text):
        line, name = m.groups()
        if name in LUA | FIRMWARE or name.startswith("lv_"): continue
        better = next((f"{table}.{name}" for table in ("C", "kit", "props", "K") if name in known[table]), f"math.{name}" if name in MATH else None)
        say(path, line, f"{name} is not known here" + (f": write {better}, that works in every file with actions" if better else ". Is it misspelt, or is there a local missing?"))
for path in files:
    if path.name in ("kit.lua", "palette.lua"): continue
    for n, text in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        text = re.sub(r'"[^"]*"', '""', text).split("--")[0]
        for table, name in re.findall(r"(?<![\w.])(?:K\.)?(C|kit|props)\.(\w+)", text) + [("K", x) for x in re.findall(r"(?<![\w.])K\.(\w+)", text)]:
            if name not in known[table]: say(path, n, f"there is no {table}.{name}, only {', '.join(sorted(known[table]))}")
for name, line, text in sorted(set(wrong)): print(f"package/{name}:{line}: {text}")
sys.exit(bool(wrong))
