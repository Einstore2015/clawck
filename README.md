# Clawd Cubic

English | [简体中文](README.zh-CN.md)

A pixel-art companion for the HoloCubic desktop display. Clawd stands on top of the clock and acts out little scenes that follow the real time and weather. The app also shows the clock, the weather, your to-dos and what your coding agents are doing in [Kettu](https://www.kettu.sh/) on your computer.

On-screen text and the settings page support English and Chinese (English by default).

## Using it

| Button | Action |
| --- | --- |
| Up / Down | Pet Clawd |
| HOME | Exit |

The default city is "Mushroom Kingdom" (or "蘑菇王国" in Chinese). It doesn't exist, so there is never a forecast and Clawd lives in the "lost weather" scene described below. Set a real city to see real weather.
The device has one screen. The details are on a web page at `http://<device IP>/clawd-cubic`: every session and what it is doing, the weather for today and the next two days, and your to-dos. The language, the city, your birthday and the notification light are set there too. The app has to be open on the device.

## Idle stories

A short story of 7–9 seconds plays every 2–5 minutes while idle. The director (`director.lua`) draws the next one: chance = weight × freshness. A story that has just played sits out for a while and then gradually recovers, so the same one doesn't keep coming back.
See [Action design](docs/animation.md) for how the actions are organised, and how to add your own.
Claude activity, tilting the device or petting Clawd stops a story immediately. Stories never run across a minute change, and none play between 23:00 and 07:00, when Clawd is asleep.

Some stories go by the clock instead: Clawd gets out of bed at 7:00, taps the hour with a mallet, has a leisurely lunch from 12:00 to 12:20, throws its laptop away at 18:00 on workdays, has a train to catch at 9:45 and 21:45, celebrates 11:11 and 22:22, and sits there in its nightcap from 22:50, getting sleepier until 23:00.

On clear and partly cloudy nights Clawd watches the moon, which is in its real phase.

Nine festivals, from Lunar New Year to Christmas and your own birthday, each get a [festival week](docs/animation.md#festival-weeks) with decorations beside the clock.

Between stories, Clawd changes its pose every few minutes, and it hops out of the way when the minute turns. While Claude works, the scene follows the tool: a book for reading files, a treadmill for commands, surfing for the web, typing for edits.

| Sitting in the snow | Fighting over a cookie | Forgetting to hop | Claude is searching the web |
| --- | --- | --- | --- |
| <img src="docs/media/sit_snow.gif" width="160" alt="Sitting in the snow"> | <img src="docs/media/cookie.gif" width="160" alt="Fighting over a cookie"> | <img src="docs/media/late_clear.gif" width="160" alt="Forgetting to hop"> | <img src="docs/media/tool.web.gif" width="160" alt="Surfing"> |

To see them all, open the [gallery](docs/gallery.html) in a browser. The [action catalog](docs/actions.md) has the same list as text only.

When there is no weather, Clawd moves to the "lost weather" scene. This happens when the city doesn't exist, when the first request fails or takes more than 8 seconds, or when the last successful update is over 3 hours old. It is a game world with a planet whose textures never finished loading and pixels drifting upwards. Clawd keeps bumping a question-mark block to knock some weather out of it, and the wrong thing always drops. Everything returns to normal as soon as the weather is back.

## Connecting Kettu

Install `bridges/kettu` as a local plugin in Kettu 0.1.98 or later (**Marketplace → Add → From a folder or file…**). Open the **Clawd Cubic** plugin page, enter and save **Device address** (for example `http://clocteck-cubic.local` or `http://192.168.1.x`) so Kettu allows LAN HTTP access, then click **Send test status**. To track multiple hosts on the same LAN (such as Windows and WSL), install the plugin on each host pointing to the same device.

It requests only `sessions.summary` and `network.custom`, and sends only a hashed session ID, a display name, activity phase, elapsed seconds, plan counts and subagent count. The display name is the project name by default. If you set **Display name** to **Session title**, session titles are sent to the device instead, over unencrypted HTTP. Prompts, step text and conversation content never leave Kettu.

Other agents can report through `POST status`, see [HTTP API](#http-api).

## Development

```bash
sim/test.sh            # run the automated tests on your computer
sim/shots.sh           # render every scene to sim/shots/ (or name the ones you want)
sim/films.sh           # record the stories as GIFs (or name any action, e.g. box:rain sit:snow yawn:night tool.term:clear)
sim/gallery.sh         # record the GIFs in docs/ again and refresh the action catalog and docs/gallery.html
tools/build_gallery.py # only refresh the catalog and the gallery, from the comments above the actions
tools/build_gallery.py --single   # export the gallery as one file with every GIF inside, to dist/clawd-cubic-gallery.html
cp .env.example .env    # set CUBIC_HOST for the device scripts below
tools/deploy.sh        # upload changed files and launch the app
tools/shot.sh out.png  # capture what the device is showing
tools/tour.sh          # cycle through the main states and weather on the device
```

You need gcc, curl, ffmpeg and python3. `sim/` runs the same code on Lua 5.5, configured like the firmware with 32-bit integers and floats.

| File | Contents |
| --- | --- |
| `package/main.lua` | Entry point: main loop, buttons and tilt |
| `package/gfx.lua` | Palette, font and output to the panel |
| `package/hires.lua` | The 320x240 indexed-color canvas |
| `package/palette.lua` | The colours by name, and what the digits look like under each sky |
| `package/shapes.lua` | Pictures written as text: how they are drawn, the digits, and the signs for waiting, done and failed |
| `package/body.lua` | Clawd's body: draws a pose, and tells where the parts ended up |
| `package/clock.lua` | The digits: where they stand, how they turn over, sink and carry snow |
| `package/weather_scenes.lua` | One scene for each kind of weather: the sky, Clawd's outfit and what he does by himself |
| `package/flat.lua` | Puts every frame together: what wins, and what is drawn in which order. Layered pixels on black, pure 2D; the layers shift as the device tilts |
| `package/kit.lua` | Timing functions and props shared by the actions |
| `package/skits.lua` | Puts the idle stories together and explains their fields. Add one by adding a table entry to one of the files below; `weight` and `rest` (recovery time in seconds) are optional |
| `package/skits_weather.lua` `skits_wet.lua` `skits_rough.lua` `skits_any.lua` `skits_timed.lua` | Stories for one sky, for every sky, and started by the clock |
| `package/stays.lua` | Lunch and bedtime, which go on for minutes |
| `package/director.lua` | The director: decides when to play and which story, and never draws |
| `package/gestures.lua` `gestures_weather.lua` `gestures_rough.lua` | Small random gestures, on top of the current pose: for any sky; for clear skies, rain and snow; for storm, wind and heat. Each lists the parts of the body it uses |
| `package/moves.lua` | What else Clawd does between stories: resting poses, hops at the minute, one scene per kind of tool |
| `package/progress.lua` | How the work is going: a brick per step of the plan, coffee mugs for the time, small Clawds for sub-agents, and how a wait or a turn ends |
| `package/sleepy.lua` | Work at night: how Clawd is woken, works in its nightcap, and gets back to bed |
| `package/claude.lua` | Turns hook events and `POST status` into session state |
| `package/weather.lua` | Weather and moon phase from Open-Meteo |
| `package/festivals.lua` | Festival weeks: their dates, decorations and hats |
| `package/moon.lua` | The moon: eight pictures, and a formula for the phase when the forecast has none |
| `package/store.lua` | Settings and to-dos, saved on the device |
| `package/lang.lua` | On-screen text in English and Chinese |
| `package/web.lua` `web.html` | HTTP API and the web page: sessions, weather, to-dos and settings |

### HTTP API

All paths start with `/clawd-cubic/api`. There is no authentication, so use it only on a local network you trust.

`GET state` (`sessions` lists every session, `turn` being how many seconds its turn has run, `weather` today and the next two days, `recent` the last 10 stories, `doing` the current pose, gesture, hop, tool and progress, `moon` the phase and whether it came from the forecast or the formula, `festival` today's festival), `GET shot`, `POST event`, `POST status`, `POST todos`, `POST config`, `POST show`.

`POST status` tells how a session stands now, from any agent. Send it whenever something changes; every field but `s` may be missing:
`{"s":"id","p":"project","doing":"edit","secs":412,"plan":[3,8],"team":2,"n":123}`

- `doing`: `thinking` `read` `search` `execute` `fetch` `edit` `writing` `working` `compacting` `approval` `question` `waiting_background` `waiting_model`, or nothing between turns. A turn that ended while its sub-agents still work is `waiting_background` with `team`, not `ended`; repeat it within 20 minutes, or the session counts as idle
- `p`: the name to show; past 96 bytes it is cut and ends in `…`
- `secs`: how long the turn has run, the wait for its sub-agents included; `plan`: steps done and all steps; `team`: sub-agents at work; `n`: a counter that only goes up, so late messages are dropped
- As a turn ends, once: `{"s":"id","ended":"done","secs":412}`, or `cancelled` or `error`. When the session closes: `{"s":"id","gone":true}`
- If no answer came, send it again with a new `n`. Repeat `done` or `cancelled` only within 90 seconds of the first try: after that the session is idle again, and the repeat counts as a new end. The device forgets its sessions when it restarts, so send active ones again from time to time

- Preview a scene: `POST show {"preview":{"hour":17,"kind":"snow","mood":"working","seconds":20}}`
- Play a story: `POST show {"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}`. `skit` also takes the name of a resting pose or a gesture, if it fits the weather, or of a hop. Gestures wait a few seconds until Clawd has settled, hops wait for the next minute.
- Show a tool scene: `POST show {"preview":{"kind":"clear","mood":"working","tool":"term","seconds":20}}`, with `read`, `term`, `web` or `pen`. For the background wait: `"mood":"background"` with `"act":"hourglass"` or `"coffee"`, for the ways to think: `"mood":"thinking"` with `"act":"bulb"` or `"spark"`; for compacting: `"mood":"compact"`; for the two ways to wait for you: `"mood":"waiting"` with `"act":"waiting"` or `"knock"`
- Show progress: add `"plan":[3,8]`, `"turn":700` (seconds so far) or `"team":2` to that. With `"mood":"waiting"`, `"waited":61`; with `"mood":"done"`, `"took":1500`; or `"mood":"cancelled"`
- Show the lost weather scene: `POST show {"preview":{"lost":true,"mood":"idle","seconds":60}}`. `sim/lost.lua` records the same scene with the network down.
- Show a phase of the moon: `POST show {"preview":{"hour":22,"kind":"clear","mood":"idle","moon":0.25,"seconds":60}}`. `0` is new, `0.25` first quarter, `0.5` full and `0.75` last quarter.
- Show a festival: `POST show {"preview":{"kind":"partly","mood":"idle","festival":"halloween","seconds":60}}`, with `spring`, `valentine`, `easter`, `koinobori`, `midautumn`, `coder`, `halloween`, `christmas` or `birthday`. Add `"day":-3` for three days before the day itself. `"festival":false` shows none.

## Credits

The font is [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) (SIL OFL 1.1, see `package/font/OFL.txt`), packed by `tools/build_font.py`.

The `mood.spark` scene is redrawn after "Thinking..." (no. 190) in [Clawd 400](https://github.com/khiqwq/clawd-400) by 风花叶, CC BY 4.0. Several other ideas come from there too.
