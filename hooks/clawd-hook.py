#!/usr/bin/env python3
"""Forward Claude Code hook events to the Cubic.

Sends only: a hashed session id, the project folder name, the event and the
tool name. Prompts, commands, file paths and output never leave the computer.
Always exits 0 and prints nothing, so it can never block or steer Claude.
"""
import hashlib, json, os, pathlib, sys, time, urllib.request


def load_dotenv(path):
    try:
        text = path.read_text(encoding="utf-8")
    except OSError:
        return
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k, v = k.strip(), v.strip()
        if len(v) >= 2 and v[0] == v[-1] and v[0] in ("'", '"'):
            v = v[1:-1]
        if k and k not in os.environ:
            os.environ[k] = v


load_dotenv(pathlib.Path(__file__).resolve().parent.parent / ".env")
HOST = os.environ.get("CUBIC_HOST", "")


def main():
    if not HOST:
        return
    now = time.time()
    d = json.load(sys.stdin)
    cwd = os.environ.get("CLAUDE_PROJECT_DIR") or d.get("cwd") or ""
    ev = {
        "s": hashlib.sha256(str(d.get("session_id", "")).encode()).hexdigest()[:12],
        "e": d.get("hook_event_name", ""),
        "n": int(now * 1000) % 0x40000000,      # the device has 32-bit integers
        "p": os.path.basename(cwd.rstrip("/")),
    }
    if d.get("tool_name"):
        ev["t"] = str(d["tool_name"])[:48]
    if d.get("notification_type"):
        ev["k"] = str(d["notification_type"])[:32]
    # A tool call made by a sub-agent should not flip the main session's state.
    if d.get("agent_id") and ev["e"] in ("PreToolUse", "PostToolUse", "PostToolUseFailure"):
        return
    req = urllib.request.Request(
        f"http://{HOST}/clawd-cubic/api/event",
        data=json.dumps(ev, ensure_ascii=False).encode(),
        headers={"Content-Type": "application/json"},
    )
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    opener.open(req, timeout=2).read()


try:
    main()
except Exception:
    pass
