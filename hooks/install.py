#!/usr/bin/env python3
"""Add (or remove) the Cubic hooks in a Claude Code settings file.

usage: hooks/install.py [--remove] [--settings ~/.claude/settings.json] [--dry-run]
Other hooks and settings are kept; a timestamped backup is written first.
"""
import argparse, json, pathlib, shlex, shutil, sys, time

HOOK = pathlib.Path(__file__).resolve().with_name("clawd-hook.py")
TOOL = ["PreToolUse", "PostToolUse", "PostToolUseFailure", "PermissionRequest"]
PLAIN = ["SessionStart", "SessionEnd", "UserPromptSubmit", "Notification", "PreCompact", "PostCompact",
         "SubagentStart", "SubagentStop", "Stop", "StopFailure"]

ap = argparse.ArgumentParser()
ap.add_argument("--remove", action="store_true")
ap.add_argument("--dry-run", action="store_true")
ap.add_argument("--settings", default="~/.claude/settings.json")
a = ap.parse_args()
path = pathlib.Path(a.settings).expanduser()
text = path.read_text() if path.exists() else "{}"
cfg = json.loads(text)
hooks = cfg.setdefault("hooks", {})
for ev in list(hooks):                                   # drop our own old entries
    for group in hooks[ev]:
        group["hooks"] = [h for h in group.get("hooks", []) if HOOK.name not in h.get("command", "")]
    hooks[ev] = [g for g in hooks[ev] if g["hooks"]]
    if not hooks[ev]:
        del hooks[ev]
if not a.remove:
    for ev in TOOL + PLAIN:
        # SessionEnd must finish before the process goes away; the rest never wait.
        h = {"type": "command", "command": f"python3 {shlex.quote(str(HOOK))}", "timeout": 5}
        if ev != "SessionEnd":
            h["async"] = True
        hooks.setdefault(ev, []).append({"matcher": "*", "hooks": [h]} if ev in TOOL else {"hooks": [h]})
if not hooks:
    del cfg["hooks"]
out = json.dumps(cfg, indent=2, ensure_ascii=False) + "\n"
if a.dry_run:
    sys.stdout.write(json.dumps(cfg.get("hooks", {}), indent=2, ensure_ascii=False) + "\n")
elif out != text:
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        shutil.copy2(path, path.with_name(path.name + time.strftime(".%Y%m%d-%H%M%S.bak")))
    path.write_text(out)
    print(("removed from " if a.remove else "installed into ") + str(path))
