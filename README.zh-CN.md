# Clawd Cubic（Clawd 小屋）

[English](README.md) | 简体中文

Clawd 住在 HoloCubic 桌面小屏的时钟上，跟着时间和天气演小剧场。你可以看天气、查待办，还能从它的动作看出 [Kettu](https://www.kettu.sh/) 里的 agent 在忙什么。

| 雪天坐着 | 抢饼干 | 忘了跳 | 查网页 |
| --- | --- | --- | --- |
| <img src="docs/readme/01.gif" width="160" alt="雪天坐着"> | <img src="docs/readme/02.gif" width="160" alt="抢饼干"> | <img src="docs/readme/03.gif" width="160" alt="忘了跳"> | <img src="docs/readme/04.gif" width="160" alt="冲浪"> |

## 使用

按 **上 / 下** 摸摸 Clawd，按 **HOME** 退出。

在设备上打开应用后，访问 `http://<设备 IP>/clawd-cubic`，就能查看会话、未来三天的天气和待办，也能设置城市、生日、提示灯和语言（默认英文，可切换为中文）。

默认城市是**蘑菇王国**。这里的天气走丢了，Clawd 只好不停地顶问号方块，想把天气顶出来，可掉下来的总不对。填上真实城市就能看到当地天气。

## 小剧场

Clawd 早上七点起床，中午慢慢吃饭，晚上十一点睡觉。工作日一到下午六点，它就扔掉电脑下班。晴朗或多云的夜里，月亮的圆缺和窗外一样。逢年过节和你过生日时，时钟两侧还会挂上[装饰](docs/animation.zh-CN.md#节日周)。

待机时，Clawd 每隔几分钟就演一段小故事。摸摸它、倾斜设备，或是让 agent 开工，故事就会停下来。agent 读文件，Clawd 就翻开书。agent 查网页，它就去冲浪。

可以直接翻[动作目录](docs/actions.zh-CN.md)，或在本地运行 `sim/gallery.sh` 后用浏览器打开[动图画廊](docs/gallery.html)。

想给 Clawd 加个新动作？不用设备。可以开个 issue 说说点子，也可以照着[参与贡献](docs/CONTRIBUTING.zh-CN.md)，用两条命令生成一个会动的示例。

<details>
<summary>让 coding agent 写动作、录动图（展开复制提示词）</summary>

```text
请先读 AGENTS.md 和 docs/CONTRIBUTING.md，检查并准备好本地模拟器环境。
给 Clawd 加个小动作：它突然发现自己的影子，试着踩了两下，最后假装什么都没发生。
请录成 GIF 给我看，跑一遍 sim/test.sh。先不要部署到设备，也不要提交代码。
```

</details>

## 接通 Kettu

在 Kettu 0.1.98 或更高版本中，从 **扩展市场 → 添加 → 从文件夹或文件…** 安装 `bridges/kettu`。打开 **Clawd Cubic** 插件页，填好并保存 **设备地址**，点击 **发一条试试**。

插件通过未加密的 HTTP 发送会话状态，提示词和对话内容留在 Kettu。发送哪些数据、如何设置显示名称和接入多台电脑，见[插件说明](bridges/kettu/README.md#中文)。其他 agent 可用 [`POST status`](#http-接口) 上报。

## 开发

模拟器和设备运行同一份代码，都用 Lua 5.5，整数和浮点数均为 32 位。开发环境见[准备工作](docs/CONTRIBUTING.zh-CN.md#需要准备什么)，动作原理见[动作设计](docs/animation.zh-CN.md)，文件分工和项目约定见 [AGENTS.md](AGENTS.md)。

```bash
sim/test.sh                 # 运行测试
sim/shots.sh                # 保存场景截图到 sim/shots/
sim/films.sh dance:partly   # 把指定动作录成 GIF
sim/gallery.sh              # 重新录制全部动作，更新目录和画廊
```

<details>
<summary>其他命令与设备部署</summary>

```bash
sim/new.sh gesture hiccup --write  # 插入小动作示例
tools/build_gallery.py             # 只更新目录和画廊，不录制
tools/build_gallery.py --single    # 将全部动图嵌入 dist/clawd-cubic-gallery.html
```

连接设备前，复制 `.env.example` 为 `.env`，填好 `CUBIC_HOST`。

```bash
tools/deploy.sh        # 上传有变化的文件并启动应用
tools/shot.sh out.png  # 截取设备画面
tools/tour.sh          # 在设备上轮播主要状态和天气
```

</details>

### HTTP 接口

路径前缀为 `/clawd-cubic/api`。接口无鉴权，仅限可信局域网使用。

<details>
<summary>接口列表、会话上报与场景预览示例</summary>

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

</details>

## 致谢与声明

Clawd Cubic 是非官方同人作品，与 [Anthropic](https://www.anthropic.com/) 无隶属关系，也未获其赞助或背书。Clawd 原始角色形象的版权及 Claude、Claude Code 商标权归 Anthropic 所有。本项目不授予使用该形象或商标的权利。

- 字体采用 [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font)（[SIL OFL 1.1](package/font/OFL.txt)）。
- 风花叶的 [Clawd 400](https://github.com/khiqwq/clawd-400)（[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)）为部分动作提供了参考和灵感。
