# Clawd Cubic（Clawd 小屋）

[English](README.md) | 简体中文

两份内容相同，修改时一起更新；不一致时以英文版为准。

HoloCubic 桌面小屏上的像素风伙伴：Clawd 站在时钟上，跟着真实时间和天气演小剧场，
同时显示时钟、天气、待办和电脑上 [Kettu](https://www.kettu.sh/) 里 coding agent 的状态。

屏幕界面和设置网页均支持英文与中文（默认英文）。

## 使用

| 按键 | 作用 |
| --- | --- |
| 上 / 下 | 摸摸 Clawd |
| HOME | 退出 |

城市默认是“Mushroom Kingdom”（中文下为“蘑菇王国”）：没有这个地方，所以查不到天气，会一直是“天气走丢了”（见下）。想看真实天气就填上城市。
设备上只有一个画面，细节都在网页上看：`http://<设备 IP>/clawd-cubic`，有全部会话和它们在做什么、今明后三天的天气，还有待办。语言、城市、生日和提示灯也在那里改。需先在设备上打开本应用。

## 小剧场

待机每 2～5 分钟插播一段 7～9 秒的小故事。演哪段由导演（`director.lua`）抽签：
中签机会 = 权重 × 新鲜度，刚演过的先歇一阵再慢慢恢复，所以不会老是同一段。
动作怎么分类、怎么加新的，见[动作设计](docs/animation.zh-CN.md)。
Claude 有动静、倾斜或摸摸都会立刻中断；不会跨分钟播放；23 点到 7 点睡觉时不播。

还有几段看时间演：7 点起床，整点敲一下钟，12 点到 12:20 慢慢吃午饭，工作日 18 点扔掉电脑下班，9:45 和 21:45 赶一趟火车，11:11 和 22:22 庆祝一番，22:50 戴上睡帽，越坐越困，直到 23 点睡着。

晴或多云的夜里，Clawd 会看月亮，月亮的圆缺和当天的真实月相一致。

从春节、中秋到圣诞节，再加上你的生日，一共九个节日各有一个[节日周](docs/animation.zh-CN.md#节日周)，时钟两侧会摆上装饰。

故事之外，Clawd 每几分钟换一个姿势，整分钟数字翻页时会跳开。Claude 干活时，场景跟着工具走：读文件是看书，跑命令是跑步机，查网页是冲浪，改代码是敲键盘。

| 雪天坐着 | 抢饼干 | 忘了跳 | Claude 在查网页 |
| --- | --- | --- | --- |
| <img src="docs/media/sit_snow.gif" width="160" alt="雪天坐着"> | <img src="docs/media/cookie.gif" width="160" alt="抢饼干"> | <img src="docs/media/late_clear.gif" width="160" alt="忘了跳"> | <img src="docs/media/tool.web.gif" width="160" alt="冲浪"> |

想看全部动作，用浏览器打开[动图画廊](docs/gallery.html)。[动作目录](docs/actions.zh-CN.md)是同一份内容的纯文字版。

取不到天气时（城市不存在，首次请求失败或超过 8 秒没结果，或上次成功已过 3 小时），Clawd 会搬进“天气走丢了”的游戏世界：
贴图没加载完的星球、往上飘的像素，Clawd 顶问号方块想顶出天气，掉出来的总不对。天气一回来就恢复。

## 接通 Kettu

在 Kettu 0.1.98 或更高版本中，从 **扩展市场 → 添加 → 从文件夹或文件…** 安装 `bridges/kettu`。打开 **Clawd Cubic** 插件页，输入并保存 **设备地址**（例如 `http://clocteck-cubic.local` 或 `http://192.168.1.x`）以允许局域网 HTTP 访问，再点击 **发一条试试** 确认连通。同局域网多端（如 Windows 和 WSL）各自安装并指向同一设备即可自动汇总。

插件只申请 `sessions.summary` 和 `network.custom`，只发送会话 ID 哈希、显示名称、活动阶段、已用秒数、计划计数和分身数。显示名称默认是项目名；如果把 **显示名称** 设为 **对话标题**，会改为发送会话标题，经未加密的 HTTP 传到设备。提示词、步骤文字和对话内容不会离开 Kettu。

其他 agent 可以用 `POST status` 上报，见 [HTTP 接口](#http-接口)。

## 开发

```bash
sim/test.sh            # 在电脑上跑自动测试
sim/shots.sh           # 渲染所有场景到 sim/shots/（可指定场景名）
sim/films.sh           # 把小剧场录成动图（可指定任何动作，如 box:rain sit:snow yawn:night tool.term:clear）
sim/gallery.sh         # 重新录制 docs/ 里的动图，并更新动作目录和 docs/gallery.html
tools/build_gallery.py # 只更新动作目录和画廊，内容来自各个动作上方的注释
tools/build_gallery.py --single   # 把画廊导出成内嵌全部动图的单个文件：dist/clawd-cubic-gallery.html
cp .env.example .env    # 配置 CUBIC_HOST，供下面的设备脚本使用
tools/deploy.sh        # 上传有变化的文件并启动
tools/shot.sh out.png  # 截取设备当前画面
tools/tour.sh          # 在设备上轮播主要状态和天气
```

需要 gcc、curl、ffmpeg、python3。`sim/` 用和固件一致的 Lua 5.5（32 位整数与浮点）运行同一份代码。

| 文件 | 内容 |
| --- | --- |
| `package/main.lua` | 入口：主循环、按键和倾斜 |
| `package/gfx.lua` | 调色板、字体，输出到屏幕 |
| `package/hires.lua` | 320x240 索引色画布 |
| `package/palette.lua` | 按名字取用的颜色，以及各种天气下数字的配色 |
| `package/shapes.lua` | 用文字写成的图案：怎么画、数字的字形，以及等待、完成、出错的标志 |
| `package/body.lua` | Clawd 的身体：按姿势画出来，并告诉别人各部位画到了哪里 |
| `package/clock.lua` | 时钟的数字：位置、翻动、下沉和积雪 |
| `package/weather_scenes.lua` | 每种天气一个场景：天空、Clawd 的装扮和他自己会做的事 |
| `package/flat.lua` | 拼出每一帧：谁优先、按什么顺序画。黑底分层像素，纯 2D，倾斜时各层错开 |
| `package/kit.lua` | 各种动作共用的节奏函数和道具 |
| `package/skits.lua` | 汇总待机小剧场，并说明各个字段。加一段只需在下面某个文件的表里加一项；`weight`（权重）和 `rest`（恢复秒数）可选 |
| `package/skits_weather.lua` `skits_wet.lua` `skits_rough.lua` `skits_any.lua` `skits_timed.lua` | 天气专属、通用、定时的故事 |
| `package/stays.lua` | 午饭和睡前，一演就是好几分钟 |
| `package/director.lua` | 导演：决定什么时候演、演哪段，不涉及绘制 |
| `package/gestures.lua` `gestures_weather.lua` `gestures_rough.lua` | 随机小动作，叠加在当时的姿势上，依次是：通用的，晴、雨、雪的，雷雨、大风、高温的；每个写明用到身体哪些部位 |
| `package/moves.lua` | 故事之外的其他动作：平时的姿势、整分钟的跳跃、每类工具的场景 |
| `package/progress.lua` | 工作进展：计划每步一块砖、按时间摞咖啡杯、分身对应的小 Clawd，以及等久了和结束时的场景 |
| `package/sleepy.lua` | 夜里来活：被叫醒、戴着睡帽干活、再回去睡 |
| `package/claude.lua` | 钩子事件和 `POST status` → 会话状态 |
| `package/weather.lua` | Open-Meteo 天气和月相 |
| `package/festivals.lua` | 节日周：日期、装饰和帽子 |
| `package/moon.lua` | 月亮：8 种月相的图案，以及预报里没有月相时用的公式 |
| `package/store.lua` | 设置和待办，保存在设备上 |
| `package/lang.lua` | 屏幕文字的中英文词条 |
| `package/web.lua` `web.html` | HTTP 接口和网页：会话、天气、待办和设置 |

### HTTP 接口

前缀 `/clawd-cubic/api`，无鉴权，仅限可信局域网。

`GET state`（`sessions` 是全部会话，其中 `turn` 是这一轮已经多少秒，`weather` 是今明后三天的天气，`recent` 是最近演过的 10 段，`doing` 是当前的姿势、小动作、跳跃、工具和进展，`moon` 是月相，以及它来自预报还是公式，`festival` 是当天的节日）、`GET shot`、`POST event`、`POST status`、`POST todos`、`POST config`、`POST show`。

`POST status` 报告会话现在的状态，哪种 agent 都行。有变化就发，除 `s` 外都可以省略：
`{"s":"id","p":"项目","doing":"edit","secs":412,"plan":[3,8],"team":2,"n":123}`

- `doing`：`thinking` `read` `search` `execute` `fetch` `edit` `writing` `working` `compacting` `approval` `question` `waiting_background` `waiting_model`，回合之间不填。一轮结束了但子代理还在跑，就发 `waiting_background` 和 `team`，不要发 `ended`；20 分钟内要再发一次，否则会话会算作空闲
- `p`：显示的名字，超过 96 字节会截断并以 `…` 结尾
- `secs`：这一轮已经多少秒，等子代理的时间也算；`plan`：完成的步数和总步数；`team`：正在跑的分身数；`n`：只增不减的计数，用来丢掉迟到的消息
- 一轮结束时发一次 `{"s":"id","ended":"done","secs":412}`，也可以是 `cancelled` 或 `error`。会话关闭时发 `{"s":"id","gone":true}`
- 没收到应答就换一个新的 `n` 再发。`done` 和 `cancelled` 只能在第一次发送后的 90 秒内重发：再晚会话已经回到空闲，会被当成又结束了一次。设备重启后会忘记所有会话，所以活跃会话要隔一阵重发一遍

- 预览某个场景：`POST show {"preview":{"hour":17,"kind":"snow","mood":"working","seconds":20}}`
- 指定小剧场：`POST show {"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}`。`skit` 也可以填姿势或小动作的名字（要适合当时的天气），或跳跃的名字。小动作要等 Clawd 站定几秒才开始，跳跃等到下一个整分钟
- 预览工具场景：`POST show {"preview":{"kind":"clear","mood":"working","tool":"term","seconds":20}}`，可选 `read`、`term`、`web`、`pen`。预览等后台用 `"mood":"background"`，`"act"` 填 `"hourglass"` 或 `"coffee"`；预览思考用 `"mood":"thinking"`，`"act"` 填 `"bulb"` 或 `"spark"`；预览整理记忆用 `"mood":"compact"`；预览等你确认的两种演法用 `"mood":"waiting"`，`"act"` 填 `"waiting"` 或 `"knock"`
- 预览工作进展：在上面加 `"plan":[3,8]`、`"turn":700`（已经多少秒）或 `"team":2`。`"mood":"waiting"` 配 `"waited":61`，`"mood":"done"` 配 `"took":1500`，还有 `"mood":"cancelled"`
- 看“天气走丢了”：`POST show {"preview":{"lost":true,"mood":"idle","seconds":60}}`；`sim/lost.lua` 用断网录同一场景。
- 看某个月相：`POST show {"preview":{"hour":22,"kind":"clear","mood":"idle","moon":0.25,"seconds":60}}`。`0` 新月，`0.25` 上弦，`0.5` 满月，`0.75` 下弦。
- 看节日：`POST show {"preview":{"kind":"partly","mood":"idle","festival":"halloween","seconds":60}}`，可选 `spring`、`valentine`、`easter`、`koinobori`、`midautumn`、`coder`、`halloween`、`christmas`、`birthday`。加 `"day":-3` 看正日子前三天的样子，`"festival":false` 不显示节日。

## 致谢

字体为 [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font)（SIL OFL 1.1，见 `package/font/OFL.txt`），由 `tools/build_font.py` 打包。

`mood.spark` 参考风花叶的 [Clawd 400](https://github.com/khiqwq/clawd-400) 第 190 号“思考中”重新绘制（CC BY 4.0），另有几个动作的点子也来自那里。
