# HTTP API

English | [简体中文](api.zh-CN.md)

All paths start with `/clawd-cubic/api` on the device (`http://<device IP>/clawd-cubic/api/...`). There is no authentication—use only on a trusted local network.

## Endpoints

| Route | Purpose |
| --- | --- |
| `GET state` | Current device state: `sessions` (all sessions, with `turn` showing how many seconds the current turn has run), `weather` (today and the next two days), `recent` (the last 10 stories), `doing` (current pose, gesture, hop, tool and progress), `moon` (phase and whether it came from the forecast or the formula), and `festival` (today's festival). |
| `GET shot` | Raw RGB565 screenshot of the current screen. |
| `POST event` | Legacy event hook endpoint. |
| `POST status` | Report the live status of a coding agent session (see below). |
| `POST todos` | Update the device to-do list. |
| `POST config` | Update device settings (city, birthday, notification light, language). |
| `POST show` | Preview a scene, story, tool, progress state, moon phase or festival (see below). |

## Reporting agent sessions (`POST status`)

`POST /clawd-cubic/api/status` reports how a session stands now, from any agent. Send it whenever something changes; every field except `s` may be omitted:

```json
{"s":"id","p":"project","doing":"edit","secs":412,"plan":[3,8],"team":2,"n":123}
```

- `doing`: `thinking`, `read`, `search`, `execute`, `fetch`, `edit`, `writing`, `working`, `compacting`, `approval`, `question`, `waiting_background`, `waiting_model`, or omitted between turns. A turn that ended while its sub-agents still work is `waiting_background` with `team`, not `ended`; repeat it within 20 minutes, or the session counts as idle.
- `p`: display name; past 96 bytes it is truncated and ends in `…`.
- `secs`: how long the turn has run, including waiting for sub-agents.
- `plan`: `[done, total]` steps completed and total steps.
- `team`: number of sub-agents currently at work.
- `n`: a strictly increasing sequence counter, so late messages are dropped.
- When a turn ends, send once: `{"s":"id","ended":"done","secs":412}` (or `"cancelled"` / `"error"`). When the session closes: `{"s":"id","gone":true}`.
- If no reply comes back, retry with a new `n`. Repeat `done` or `cancelled` only within 90 seconds of the first try: after that the session is idle again, and a repeat counts as a new end. The device forgets its sessions when it restarts, so resend active ones periodically.

## Previewing scenes (`POST show`)

All previews post to `POST /clawd-cubic/api/show` with a `preview` object.

- **Scene (time, weather and mood)**:

  ```json
  {"preview":{"hour":17,"kind":"snow","mood":"working","seconds":20}}
  ```

- **Play a story, pose, gesture or hop**:

  ```json
  {"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}
  ```

  `skit` accepts any story name, a resting pose or gesture (if it fits the weather), or a hop name from the [action catalog](actions.md). Gestures wait a few seconds until Clawd has settled; hops wait for the next minute.

- **Tool and work scenes**:

  ```json
  {"preview":{"kind":"clear","mood":"working","tool":"term","seconds":20}}
  ```

  - `tool`: `read`, `term`, `web`, or `pen`
  - Background wait: `"mood":"background"` with `"act":"hourglass"` or `"coffee"`
  - Thinking: `"mood":"thinking"` with `"act":"bulb"` or `"spark"`
  - Compacting: `"mood":"compact"`
  - Waiting for your confirmation: `"mood":"waiting"` with `"act":"waiting"` or `"knock"`

- **Work progress**: add `"plan":[3,8]`, `"turn":700` (seconds so far), or `"team":2` to a working preview. With `"mood":"waiting"`, add `"waited":61`; with `"mood":"done"`, add `"took":1500`; or use `"mood":"cancelled"`.

- **Lost weather (Mushroom Kingdom)**:

  ```json
  {"preview":{"lost":true,"mood":"idle","seconds":60}}
  ```

  `sim/lost.lua` records the same scene with the network down.

- **Moon phase**:

  ```json
  {"preview":{"hour":22,"kind":"clear","mood":"idle","moon":0.25,"seconds":60}}
  ```

  `0` is new moon, `0.25` first quarter, `0.5` full moon, and `0.75` last quarter.

- **Festival weeks**:

  ```json
  {"preview":{"kind":"partly","mood":"idle","festival":"halloween","seconds":60}}
  ```

  Supported festivals: `spring`, `valentine`, `easter`, `koinobori`, `midautumn`, `coder`, `halloween`, `christmas`, and `birthday`. Add `"day":-3` to preview three days before the day itself, or set `"festival":false` to hide festivals.
