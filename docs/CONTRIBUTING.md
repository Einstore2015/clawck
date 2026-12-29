# Contributing

English | [简体中文](CONTRIBUTING.zh-CN.md)

The easiest way in is a new action for Clawd: something small it does while nothing is going on. You need no device, and you need not understand the existing actions first. Every pixel is drawn in code, so there are no image files either.

Three ways to contribute an idea:

- **Just the idea** (or not on Linux): open an issue and say which sky it belongs to and what happens in a few beats.
- **With a coding agent**: hand it your idea together with this page and [AGENTS.md](../AGENTS.md), and let it write the code and film a GIF for you (example prompt in step 2 below).
- **By hand**: follow the walkthrough below.

## What you need

- Linux, or WSL on Windows. macOS is untested
- `git`, `gcc`, `make`, `curl`, `ffmpeg` and `python3`. The first run fetches Lua and builds the simulator

```bash
git clone <your fork>
cd clawd-cubic
sim/films.sh dance:partly      # -> sim/shots/skit_dance.gif, and skit_dance.png with two frames a second
```

If the GIF shows Clawd dancing, everything works. To see what is there already, read the [action catalog](actions.md); `docs/gallery.html` is the same list with films, which `sim/gallery.sh` builds locally.

## Your first action

| Kind | What it is | Starter example |
| --- | --- | --- |
| Gesture | 2–5 seconds, on top of whatever Clawd wears and however it rests | A sigh |
| Story | 7–10 seconds, with a beginning, a surprise and an end | A coin falls on its head |
| Pose | How it rests, for minutes | A ladybird walks over its head |

A gesture is the smallest. Suppose your idea is **`hiccup`**: Clawd gives two tiny hiccups, shrinking up with wide eyes, an `"o"` mouth and a ring of sparks each time.

### 1. Put the starter example in place

Pick a name in small letters that is not in the [catalog](actions.md) yet, and let the script insert a working starter into the right file:

```bash
sim/new.sh gesture hiccup --write
sim/films.sh hiccup:cloudy
```

It prints where the code went, and films the starter right away:

```text
Written to package/gestures.lua, line 462.
Then:
  sim/films.sh hiccup:cloudy
      films it: look at sim/shots/skit_hiccup.gif, change the code, film it again
  sim/test.sh
      once it is the way you want it, and the two TODO lines say what happens
sim/shots/skit_hiccup.gif
```

The script only inserts the working "sigh" example under your new name (`hiccup`) near the bottom of `package/gestures.lua`—nothing else is touched. (Without `--write`, it just prints the code and the line number.) Open `sim/shots/skit_hiccup.gif` to confirm it plays; `sim/shots/skit_hiccup.png` is the same clip laid out at two frames a second.

### 2. Turn it into your own action

Either hand the edit to a coding agent or write it yourself—both touch only those ~15 lines in `package/gestures.lua`.

**With a coding agent**, a prompt like this is enough:

> Read `docs/CONTRIBUTING.md` and `AGENTS.md`, then replace the `hiccup` starter at the end of `package/gestures.lua` with a gesture where Clawd gives two tiny hiccups (shrinking up with wide eyes, an `"o"` mouth, and small sparks). Film it under `cloudy`, `rain`, and `sit+hiccup:clear` so I can inspect the GIFs.

**By hand**, open `package/gestures.lua` at the line `sim/new.sh` printed, delete the comments that only explain the starter, replace the two `TODO` lines, and swap in your action (see [The stage](#the-stage) below for coordinates, colours and helpers):

```lua
  --- @action hiccup
  --- @en Gives two tiny hiccups, startled by its own squeak. | All that take gestures; not lying down
  --- @zh 连打两个小嗝，自己吓了一跳。 | 能演小动作的都行，躺着时除外
  --- @film cloudy
  new("hiccup", 2.8, QUIET, { "front", "body", "mouth" }, {        -- two small hiccups, 0.9s apart
    pose = function(P, a)
      local h = kit.arc(a, 0.3, 0.65) + kit.arc(a, 1.3, 1.65)      -- two little hops
      add(P, "sq", -10 * h)
      if (a > 0.3 and a < 0.7) or (a > 1.3 and a < 1.7) then P.eye, P.mouth = "wide", "o" end
    end,
    front = function(a, B, _, v)
      props.burst(B.cx + v.side * 38, B.top - 4, a, 0.35, C.AMBER, 4)
      props.burst(B.cx + v.side * 38, B.top - 4, a, 1.35, C.CYAN, 4)
    end })
```

Those four comment lines above `new(...)` are all it takes to get into both catalogs and the gallery. Please write both `@en` and `@zh`; if you don't know the other language, a machine translation is fine—just say so in the pull request. For comments inside the code itself, keep them brief: see [How to write it](animation.md#how-to-write-it).

A story for one sky, something at a certain time of day, a festival: [Where it goes](animation.md#where-it-goes) lists the file for each.

### 3. Film it, fix mistakes, iterate

Film your action under a few skies and on top of a resting pose:

```bash
sim/films.sh hiccup:cloudy hiccup:rain sit+hiccup:clear
FPS=5 sim/films.sh hiccup:cloudy                    # more frames in the .png strip
```

Before filming, `sim/films.sh` runs `tools/check_names.py`. If you write a shortcut that isn't declared in that file—say `AMBER` instead of `C.AMBER`—it stops right away with the line and fix:

```text
package/gestures.lua:473: AMBER is not known here: write C.AMBER, that works in every file with actions
```

When everything checks out, filming takes a second or two and prints each GIF it wrote:

```text
sim/shots/skit_hiccup_cloudy.gif
sim/shots/skit_sit+hiccup.gif
sim/shots/skit_hiccup_rain.gif
```

Look at the GIF and its `.png` strip, tweak a number, film again.

## The stage

![The stage with its coordinates, Clawd's parts and the colours](stage.svg)

- `pose` says how Clawd holds itself: a story returns a new table `P`, while a gesture or resting pose changes the `P` it is given. All fields are described at the top of `package/body.lua`.
- `front` draws over it and gets `B`, where its parts ended up. **Hang props on `B`**, not on fixed numbers: then they go along when Clawd leans, hops or crouches.
- `R(x, y, w, h, colour)` draws a rectangle, and that is all there is.
- `a` is the time in seconds since the action started.

These work in every file with actions:

| Write | For | What there is |
| --- | --- | --- |
| `C.RED` | Colours | The drawing above |
| `kit.sm(…)` | Timing: soft starts, arcs, blinking | The first half of `package/kit.lua` |
| `props.burst(…)` | Props that several actions use: sparks, notes, a palm on the glass | The second half of it |
| `K.art(…)` | Everything else, such as drawing a picture made with `K.shape` | `local K` in `package/flat.lua` |
| `math.abs(…)` | Lua's own | |

At the top of a file there are shortcuts for what it uses often, such as `local SOFT = C.SOFT`. They differ from file to file, so in doubt write the long form.

What tends to go wrong:

- **Black is see-through.** The picture is seen through a prism, so colour `0` is a hole. That is how the eyes are made.
- **Everything snaps to 2 pixels.** A line of 1 pixel becomes 2, and slow movement goes in steps.
- **No `random()` in `pose` or `front`.** They run 20 times a second, and the picture would jitter. Work everything out from `a`.
- **The time has to stay readable.** Cover the digits for a second at most.
- **End the way you began** (stories and gestures). Clawd has to be back at `HOME` in its normal pose by the end, or it jumps when the next thing starts. Resting poses are held for minutes, so they loop cleanly instead.
- **Things that fly need depth**, so that they can pass behind the digits and come close: [Near and far](animation.md#near-and-far).

What makes an action good is a matter of taste; [ours](animation.md#6-what-makes-a-good-action) in short: one clear idea that shows in a still picture, and rather too little movement than too much.

## Before the pull request

```bash
sim/test.sh
```

It takes a minute or two, checks names, comments, pose/outfit combinations and long runs under seven skies, and ends like this for a new action:

```text
Fine for a pull request, see docs/CONTRIBUTING.md:
behind the code: docs/actions.md, docs/actions.zh-CN.md, docs/gallery.html. Fine in a pull request; whoever merges it runs sim/gallery.sh
new gesture: hiccup is not in OUTFIT and POSE in sim/gestures.lua yet

All passed.
```

You can leave those two notes as they are:

| It says | Why that is fine |
| --- | --- |
| `behind the code: docs/actions.md, …` | The catalog and the gallery are generated. Whoever merges your change runs `sim/gallery.sh` |
| `new gesture: hiccup is not in OUTFIT and POSE …` | A list kept by hand, to check what goes with what. The same applies |

If something fails instead, the summary at the end says what went wrong and mostly where (for example, if `@en` or `@zh` still says `TODO`).

Then:

- Commit only the Lua file you changed (e.g. `git add package/gestures.lua`). **Leave out the generated files** `docs/actions.md`, `docs/actions.zh-CN.md` and `docs/gallery.html`, or your change conflicts with everybody else's.
- One action per pull request, if possible.
- Drag `sim/shots/skit_hiccup_cloudy.gif` (your GIF) into the description. The film is what gets reviewed, more than the code.
- Say what happens, and under which skies and poses you have looked at it.

## Other changes

- **Bugs**: tell what you saw, under which sky and at what time. A photo of the display helps.
- **The engine** (`flat.lua`, `body.lua`, `clock.lua` and so on): read [AGENTS.md](../AGENTS.md) first, its rules apply to people too. If the picture is not meant to change, compare films from before and after, see [Checking a change](animation.md#11-checking-a-change).
- **Something bigger**, such as a new kind of scene: open an issue first.
- **Trying it on a device**: copy `.env.example` to `.env`, set the address, and run `tools/deploy.sh`. Not needed for a pull request.
