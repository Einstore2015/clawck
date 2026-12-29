# Clawd Cubic

English | [简体中文](README.zh-CN.md)

Clawd is a pixel companion for the HoloCubic desktop display. Perched on the clock, Clawd follows the time and weather and acts out what your coding agents are doing in [Kettu](https://www.kettu.sh/). You can check your forecast and to-dos, too.

| Sitting in the snow | Fighting over a cookie | Forgot to jump | Searching the web |
| --- | --- | --- | --- |
| <img src="docs/readme/01.gif" width="160" alt="Sitting in the snow"> | <img src="docs/readme/02.gif" width="160" alt="Fighting over a cookie"> | <img src="docs/readme/03.gif" width="160" alt="Forgetting to hop"> | <img src="docs/readme/04.gif" width="160" alt="Surfing"> |

## Using it

Press **Up** or **Down** to pet Clawd and **HOME** to exit.

With the app open on the device, visit `http://<device IP>/clawd-cubic` to see your sessions, three-day forecast and to-dos. You can also set your city, birthday, notification light and language (English by default, or Chinese).

The default city is **Mushroom Kingdom**. There's no forecast there, so Clawd keeps bumping a question block in search of the weather. The wrong thing always falls out. Set a real city for local weather.

## Life on the clock

Clawd wakes at 7 am, takes a long lunch and goes to bed at 11 pm. On weekdays, the laptop goes flying at 6 pm sharp. On clear or partly cloudy nights, the moon matches the real one. The clock gets [decorations](docs/animation.md#festival-weeks) for holidays and your birthday.

Every few minutes of idle time, Clawd acts out a short story. Pet Clawd, tilt the display or start a task and the story stops. When your agent reads a file, Clawd opens a book. When it searches the web, Clawd goes surfing.

Browse the [action catalog](docs/actions.md) or run `sim/gallery.sh` and open the [animated gallery](docs/gallery.html) locally.

Want to add an action? No device needed. Open an issue with your idea or follow [Contributing](docs/CONTRIBUTING.md) to see a starter example in motion with two commands.

<details>
<summary>Have a coding agent write and film it (expand to copy the prompt)</summary>

```text
Read AGENTS.md and docs/CONTRIBUTING.md, then check and set up the local simulator.
Give Clawd a new gesture: it notices its shadow, tries to step on it twice, then acts as if nothing happened.
Show me a GIF and run sim/test.sh. Don't deploy to the device or commit the changes yet.
```

</details>

## Connecting Kettu

In Kettu 0.1.98 or later, install `bridges/kettu` via **Marketplace → Add → From a folder or file…**. Open **Clawd Cubic**, save the **Device address** and click **Send test status**.

The plugin sends session status over unencrypted HTTP. Prompts and conversations stay in Kettu. See the [plugin guide](bridges/kettu/README.md) for the data sent, display names and multi-host setup. Other agents can use [`POST status`](#http-api).

## Development

The simulator runs the device code on Lua 5.5 with 32-bit integers and floats. See [Setup](docs/CONTRIBUTING.md#what-you-need), [Action design](docs/animation.md) and [AGENTS.md](AGENTS.md) for prerequisites, animation and where the code lives.

```bash
sim/test.sh                 # Run the tests
sim/shots.sh                # Save screenshots to sim/shots/
sim/films.sh dance:partly   # Record one action as a GIF
sim/gallery.sh              # Record all actions and refresh the catalogs and gallery
```

<details>
<summary>More commands and device deployment</summary>

```bash
sim/new.sh gesture hiccup --write  # Insert a starter gesture
tools/build_gallery.py             # Refresh the catalogs and gallery without filming
tools/build_gallery.py --single    # Embed all GIFs in dist/clawd-cubic-gallery.html
```

For device access, copy `.env.example` to `.env` and set `CUBIC_HOST`.

```bash
tools/deploy.sh        # Upload changed files and launch the app
tools/shot.sh out.png  # Capture the device screen
tools/tour.sh          # Cycle through states and weather on the device
```

</details>

### HTTP API

All paths start with `/clawd-cubic/api`. There is no authentication. Use only on a trusted local network.

<details>
<summary>Endpoints, session updates and preview examples</summary>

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

</details>

## Credits and disclaimer

Clawd Cubic is an unofficial fan project independent of [Anthropic](https://www.anthropic.com/). Anthropic does not sponsor or endorse it. Anthropic owns the copyright in the original Clawd character design and the Claude and Claude Code trademarks. This project grants no rights to that design or those marks.

- [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) ([SIL OFL 1.1](package/font/OFL.txt)).
- [Clawd 400](https://github.com/khiqwq/clawd-400) by 风花叶 ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)) provided reference and inspiration for some of Clawd’s actions.
