<p align="center">
  <img src="docs/readme/banner.jpg" alt="Clawck — a pixel companion on HoloCubic" width="840">
</p>

<h1 align="center">Clawck</h1>

<p align="center">
  English | <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  A pixel companion perched on your desk clock for <a href="https://github.com/clocteck/holocubic-apps">HoloCubic</a>.<br>
  Drawn live in code at 20 fps—no sprite sheets—following the time, weather, moon, festivals, and whatever your coding agents are up to.
</p>

<p align="center">
  <a href="https://einstore2015.github.io/clawck/">
    <img src="https://img.shields.io/badge/Interactive_Gallery-170%2B_Live_Animations_%26_Demos-d97757?style=for-the-badge" alt="Open Interactive Gallery — 170+ live animations and demos">
  </a>
</p>

### Weather, routine & festivals

<table align="center">
  <tr>
    <th align="center">Turning off the rain</th>
    <th align="center">Christmas week</th>
    <th align="center">6 pm sharp</th>
    <th align="center">Lost weather</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/tap.gif" width="160" alt="Turning off the rain"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/christmas_stand.gif" width="160" alt="Christmas week"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/offwork.gif" width="160" alt="Tossing the laptop at 6 pm"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/stand_lost.gif" width="160" alt="Bonking a question block in Mushroom Kingdom"></td>
  </tr>
</table>

### Playing with the clock

<table align="center">
  <tr>
    <th align="center">Forgot to jump</th>
    <th align="center">Peeking through digits</th>
    <th align="center">Colon soccer</th>
    <th align="center">Paper plane</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/late_clear.gif" width="160" alt="Launched by the turning minute digit"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/peephole.gif" width="160" alt="Peeking through the hole of a digit from behind"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/ball.gif" width="160" alt="Juggling and kicking the top dot of the colon"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/plane.gif" width="160" alt="Paper plane looping behind the digits and clouds"></td>
  </tr>
</table>

### Coding agents at work

<table align="center">
  <tr>
    <th align="center">Sub-agent crew</th>
    <th align="center">Searching the web</th>
    <th align="center">Compacting memory</th>
    <th align="center">Waiting for your OK</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/work.crew.gif" width="160" alt="Mini-Clawd sub-agents hauling bricks"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/tool.web.gif" width="160" alt="Surfing while searching the web"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/mood.compact.gif" width="160" alt="Compacting memory into a cube"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/mood.knock.gif" width="160" alt="Knocking on the glass for confirmation"></td>
  </tr>
</table>

## Life on the clock

- **The clock itself is the stage** — Clawd doesn't just sit above a readout; it hops over turning digits (or gets launched if it forgets), hides behind the clock to peek through `0`/`6`/`8`/`9`, kicks the top dot of the colon like a ball, and sends props flying in depth in front of and behind the numbers and clouds.
- **Pure code, zero sprite sheets** — All 170+ actions are drawn live with rectangles in 32-bit Lua at 20 fps.
- **Anti-repeat director** — A built-in director tracks cooldowns and freshness for every story so the same skit doesn't repeat back-to-back, weights sky-matched stories higher, holds off right before a minute flip so digits never turn mid-story, and yields to timed routines, pets, or incoming work.
- **Modular body layering** — Weather outfits, resting poses, and small gestures each declare which body parts they occupy, combining cleanly into hundreds of natural scenes without clashing.
- **Daily routine, real skies & festival weeks** — Wakes at 7 am, takes a long lunch, flings its laptop at 6 pm sharp on weekdays, and heads to bed at 11 pm. Includes 12 weather scenes, real moon phases on clear or partly cloudy nights (with shooting stars), and [decorations](docs/animation.md#festival-weeks) for 9 festival weeks including your birthday.
- **Lost in the Mushroom Kingdom** — Until you set a real city, Clawd is stranded in **Mushroom Kingdom** with no forecast—so it keeps bonking a `?` block trying to shake the weather loose, and the wrong thing always pops out.
- **Agent states & sleepy night shifts** — Hook up any coding agent over LAN HTTP to mirror reading, searching, compacting, sub-agent crews, and waiting for approval. If work wakes Clawd past bedtime, it types groggily in a nightcap and shushes its own celebration.

Browse all 170+ actions in the [interactive gallery](https://einstore2015.github.io/clawck/) or the [action catalog](docs/actions.md).

## Install on HoloCubic

Clawck runs as a foreground app on HoloCubic (ESP32-S3, 320×240) devices using the Lua app runtime from [holocubic-apps](https://github.com/clocteck/holocubic-apps).

1. Clone the repository and configure your device address:

   ```bash
   cp .env.example .env
   # Edit .env and set CUBIC_HOST to your device IP or hostname (e.g. clocteck-cubic.local or 192.168.1.100)
   ```

2. Upload `package/` and launch the app (first install registers it automatically):

   ```bash
   tools/deploy.sh
   ```

3. Open `http://<device IP>/clawd-cubic` in your browser to set your city, birthday, notification light, and language (English or Chinese), or check your 3-day forecast, to-dos, and active sessions.

## Connect your coding agents

Clawck works great on its own as a desk clock. Whenever you want it to mirror your coding agents, any tool or script on your local network can push live status over HTTP:

```bash
# Tell Clawd your agent is searching the web
curl -X POST http://<device IP>/clawd-cubic/api/status \
  -H 'Content-Type: application/json' \
  -d '{"s":"demo","p":"my-app","doing":"search","n":1}'

# Or trigger a quick scene preview (snowman in the snow)
curl -X POST http://<device IP>/clawd-cubic/api/show \
  -H 'Content-Type: application/json' \
  -d '{"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}'
```

See the [HTTP API reference](docs/api.md) for all endpoints, status fields, and preview options.

### Using Kettu?

A ready-made bridge lives in [`bridges/kettu`](bridges/kettu/README.md). In [Kettu](https://www.kettu.sh/) 0.1.98 or later, install `bridges/kettu` via **Marketplace → Add → From a folder or file…**, open **Clawck**, save the **Device address**, and click **Send test status**. Only session status is sent over LAN HTTP; prompts and conversations stay in Kettu.

## Give Clawd a new action

No HoloCubic needed—everything runs in the local simulator. Open an issue with your idea, or follow [Contributing](docs/CONTRIBUTING.md) to drop in a starter action and film it in two commands.

<details>
<summary>Have a coding agent write and film one for you (expand to copy the prompt)</summary>

```text
Read AGENTS.md and docs/CONTRIBUTING.md, then check and set up the local simulator.
Give Clawd a new gesture: it notices its shadow, tries to step on it twice, then acts as if nothing happened.
Show me a GIF and run sim/test.sh. Don't deploy to the device or commit the changes yet.
```

</details>

## Local simulator & development

The local simulator runs the exact same Lua 5.5 code (with 32-bit integers and floats) as the device. See [Setup](docs/CONTRIBUTING.md#what-you-need), [Action design](docs/animation.md), and [AGENTS.md](AGENTS.md) for prerequisites and code layout.

```bash
sim/films.sh dance:partly   # Film one action as a GIF in sim/shots/
sim/shots.sh                # Save scene screenshots to sim/shots/
sim/test.sh                 # Run the test suite
sim/gallery.sh              # Film all actions and refresh catalogs + gallery
```

<details>
<summary>More simulator & device helper scripts</summary>

```bash
sim/new.sh gesture hiccup --write  # Insert a starter gesture
tools/build_gallery.py             # Refresh catalogs and gallery without filming
tools/build_gallery.py --single    # Embed all GIFs into dist/clawck-gallery.html
tools/shot.sh out.png              # Capture the real device screen
tools/tour.sh                      # Cycle through states and weather on the device
```

</details>

## Credits and disclaimer

Clawck is an unofficial fan project independent of [Anthropic](https://www.anthropic.com/). Anthropic does not sponsor or endorse it. Anthropic owns the copyright in the original Clawd character design and the Claude and Claude Code trademarks. This project grants no rights to that design or those marks.

- Original code in this repository is licensed under the [MIT License](LICENSE).
- [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) ([SIL OFL 1.1](package/font/OFL.txt)).
- [Clawd 400](https://github.com/khiqwq/clawd-400) by 风花叶 ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)) provided reference and inspiration for some of Clawd’s actions.
