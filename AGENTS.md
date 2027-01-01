# AGENTS.md

Clawd Cubic is a Lua app for a small device. Clawd and everything around him are drawn in code, with rectangles, 20 times a second. There are no image frames.

## Read first

- `docs/CONTRIBUTING.md`: the short way to a new action. `sim/new.sh story|gesture|pose NAME --write` puts a working example in place.
- `docs/animation.md`: how actions are designed, what Clawd's body can do, how to add an action, and the checklist before a commit.
- The top of the file you are about to change: it explains the fields.

## Where things go

| What | File in `package/` |
| --- | --- |
| Timing functions, and props that more than one file of stories needs | `kit.lua` |
| Story for one sky, for every sky, started by the clock | `skits_weather.lua` (calm skies), `skits_wet.lua` (rain, snow) and `skits_rough.lua` (storm, wind, heat); `skits_any.lua`; `skits_timed.lua` |
| Something that goes on for minutes, such as lunch | `stays.lua` |
| Random gesture | `gestures.lua`; those of one kind of weather: `gestures_weather.lua` (clear, rain, snow) and `gestures_rough.lua` (storm, wind, heat) |
| Resting pose, hop at the minute, tool scene | `moves.lua` |
| Scene for how the work is going | `progress.lua` |
| Being sleepy, when work gets him out of bed | `sleepy.lua` |
| Festival | `festivals.lua` |
| Colour, and what the digits look like under each sky | `palette.lua` |
| Picture that more than one file uses, the shapes of the digits | `shapes.lua` |
| The body itself: what a pose can do | `body.lua` |
| The digits: where they stand, how they turn over, their snow | `clock.lua` |
| Weather scene: the sky, the outfit, what he does by himself | `weather_scenes.lua` |
| What wins when several things happen, the order of a frame, the line under the clock | `flat.lua` |

`skits.lua` only puts the stories together and explains their fields.

## Rules

- **Do not copy helpers.** Take `sm`, `arc`, `span`, `lerp`, `blink` and the like from `kit.lua`. `C.RED`, `kit.sm`, `props.burst` and `K.art` work in every file with actions; the shortcuts at the top of a file differ. A new file with actions starts with `local C, kit = K.C, K.kit; local props = kit.props(K)`. If a second file of stories needs a prop, move it there.
- **`dofile` does not cache.** Load a module once and pass it on, or the device holds it twice.
- **Every action has its comment**, four lines right above it: `@action`, `@en`, `@zh` and `@film`. The tables in both catalogs, the films and the gallery are made from it; do not edit those by hand. See "How to write it" in `docs/animation.md`, or `tools/build_catalog.py --help`.
- **Keep files whole.** Split one only past 400 lines or so without those comments, or when a single action passes 200. One file per story is too fine.
- **Keep the order in `H.draw`.** Its steps depend on each other. Changing the order changes the picture.
- **The logic of the engine is written to be read**: what wins, the order of a frame, what a module takes and returns. The engine is `flat.lua`, `palette.lua`, `shapes.lua`, `body.lua` and `clock.lua`. Its drawing code only needs a note on what each block draws. `flat.lua` may pass 400 lines, since it is all one frame.
- **Explain the numbers of the engine**: a name, or a comment with the reason, unless they are obvious. Keep the literals as they are: the device calculates with 32-bit floats, and `0.6 - 0.16` is not `0.44` there.
- **Say it in a field.** An action states what it needs, such as `alert`, `hat` or `still`. Do not have `flat.lua` guess from a colour or compare names.
- **Give travelling props depth.** What is thrown, flies or drifts away uses `deep`, so it can come close and go behind the digits and clouds. See "Near and far" in `docs/animation.md` for when and how.
- **Drawing code need not be fully readable to people.** They judge an action by its film in `docs/gallery.html`. Do not reformat or annotate old actions or weather scenes for that reason alone.
- **When you change an old action, note its beats** in a few words. Do not go through the others for that.
- **New actions get the few comments they need**: one line on what happens, a short note at each turn in the story, and the reason for any number or condition that looks odd. Do not explain line by line.
- Docs are in English with a `.zh-CN.md` copy. Update both together.

## Check

- `sim/test.sh` after every change.
- `tools/check_names.py` finds names that are not known where they are used, also in code that never ran. `sim/films.sh` and `sim/test.sh` run it.
- `sim/films.sh name:sky` films an action to `sim/shots/`. Look at it before you call it done.
- `tools/build_gallery.py` refreshes the catalogs and the gallery after a change to the comments, `sim/gallery.sh` films everything as well. In a pull request leave both to whoever merges it.
- The demos at the top of the gallery take their rules from the engine: `sim/rules.lua` asks it for the chances of the stories and for what goes with what. Which skies, gestures and scenes they show is set by `DEMO_*` in `tools/build_gallery.py`, and `sim/gallery.sh` films them. In `docs/gallery.html`, `NAMES` has the short name of each pose, `EGGS` the easter eggs with their hints, and `REACTIONS` and `AFTER` follow `sleepy.lua`: change them together. `TOOLS`, `POSES` and `ask()` are the level for a job of the agent, with the scenes in `DEMO_JOB`; how he waits for an OK follows `progress.lua`.
- When only the code should change and not the picture, compare film hashes from before and after, see section 11 of `docs/animation.md`.
- `tools/deploy.sh` uploads to the real device and restarts the app. Only run it when the user asks.
