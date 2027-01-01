# HTTP 接口

[English](api.md) | 简体中文

所有接口的路径前缀均为 `/clawd-cubic/api`（即 `http://<设备 IP>/clawd-cubic/api/...`）。接口无鉴权，请仅在可信局域网内使用。

## 接口一览

| 路径 | 说明 |
| --- | --- |
| `GET state` | 设备当前状态：`sessions`（全部会话，其中 `turn` 为本轮已持续秒数）、`weather`（今明后三天天气）、`recent`（最近演过的 10 段小剧场）、`doing`（当前姿势、小动作、跳跃、工具和进展）、`moon`（月相及来源是预报还是公式）、`festival`（当天节日）。 |
| `GET shot` | 当前屏幕的原始 RGB565 截图数据。 |
| `POST event` | 兼容事件上报接口。 |
| `POST status` | 上报 coding agent 会话的实时状态（见下文）。 |
| `POST todos` | 更新设备上的待办列表。 |
| `POST config` | 更新设备设置（城市、生日、提示灯、语言）。 |
| `POST show` | 预览场景、小剧场、工具、进展、月相或节日（见下文）。 |

## 上报 agent 会话状态（`POST status`）

`POST /clawd-cubic/api/status` 用于上报会话现在的状态，任意 agent 均可使用。状态有变化就发，除 `s` 外其余字段都可省略：

```json
{"s":"id","p":"项目","doing":"edit","secs":412,"plan":[3,8],"team":2,"n":123}
```

- `doing`：可选 `thinking`、`read`、`search`、`execute`、`fetch`、`edit`、`writing`、`working`、`compacting`、`approval`、`question`、`waiting_background`、`waiting_model`，回合之间不填。如果一轮结束了但子代理还在跑，应发 `waiting_background` 并带上 `team`，不要发 `ended`；20 分钟内需再发一次，否则会话会被算作空闲。
- `p`：显示名称；超过 96 字节会被截断并以 `…` 结尾。
- `secs`：本轮已经运行的秒数，等待子代理的时间也算在内。
- `plan`：`[已完成步数, 总步数]`。
- `team`：正在运行的子代理（分身）数量。
- `n`：只增不减的序号，用来丢掉迟到的旧消息。
- 一轮结束时发一次：`{"s":"id","ended":"done","secs":412}`（也可以是 `"cancelled"` 或 `"error"`）。会话关闭时发：`{"s":"id","gone":true}`。
- 没收到应答时，换一个新的 `n` 重发。`done` 和 `cancelled` 只能在首次发送后的 90 秒内重发：超过 90 秒会话已经回到空闲，重发会被当成又结束了一次。设备重启后会忘记所有会话，所以活跃会话需要隔一阵重发一遍。

## 预览场景（`POST show`）

所有预览请求均发送到 `POST /clawd-cubic/api/show`，消息体包含 `preview` 对象。

- **预览某个时间、天气和状态**：

  ```json
  {"preview":{"hour":17,"kind":"snow","mood":"working","seconds":20}}
  ```

- **指定小剧场、姿势、小动作或跳跃**：

  ```json
  {"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}
  ```

  `skit` 可以填[动作目录](actions.zh-CN.md)里的任意小剧场名、适合当前天气的姿势或小动作名，或整点/分钟跳跃名。小动作会等 Clawd 站定几秒再开始，跳跃会等到下一个整分钟。

- **预览工具与工作场景**：

  ```json
  {"preview":{"kind":"clear","mood":"working","tool":"term","seconds":20}}
  ```

  - `tool`：`read`、`term`、`web` 或 `pen`
  - 等后台：`"mood":"background"`，`"act"` 填 `"hourglass"` 或 `"coffee"`
  - 思考中：`"mood":"thinking"`，`"act"` 填 `"bulb"` 或 `"spark"`
  - 整理记忆：`"mood":"compact"`
  - 等你确认的两种演法：`"mood":"waiting"`，`"act"` 填 `"waiting"` 或 `"knock"`

- **预览工作进展**：在工作预览里加上 `"plan":[3,8]`、`"turn":700`（已持续秒数）或 `"team":2`。`"mood":"waiting"` 可配 `"waited":61`，`"mood":"done"` 可配 `"took":1500`，也可设 `"mood":"cancelled"`。

- **预览“天气走丢了”（蘑菇王国）**：

  ```json
  {"preview":{"lost":true,"mood":"idle","seconds":60}}
  ```

  `sim/lost.lua` 会在断网状态下录制同一个场景。

- **预览指定月相**：

  ```json
  {"preview":{"hour":22,"kind":"clear","mood":"idle","moon":0.25,"seconds":60}}
  ```

  `0` 为新月，`0.25` 为上弦，`0.5` 为满月，`0.75` 为下弦。

- **预览节日周**：

  ```json
  {"preview":{"kind":"partly","mood":"idle","festival":"halloween","seconds":60}}
  ```

  支持 `spring`、`valentine`、`easter`、`koinobori`、`midautumn`、`coder`、`halloween`、`christmas`、`birthday`。加 `"day":-3` 可看正日子前三天的样子，设 `"festival":false` 不显示节日装饰。
