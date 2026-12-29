# 参与贡献

[English](CONTRIBUTING.md) | 简体中文

最容易上手的是给 Clawd 加一个新动作：没事时它自己做的一件小事。不需要设备，也不用先看懂已有的动作。每个像素都是代码画出来的，所以也没有图片素材。

想贡献一个想法，有三种方式：

- **只提点子**（或者手头不是 Linux）：直接开一个 issue，说清楚适合哪种天气、分哪几步演。
- **交给 coding agent**：把点子连同这一页和 [AGENTS.md](../AGENTS.md) 发给它，让它写出代码并录出动图给你看（下面第 2 步有提示词示例）。
- **自己动手写**：按下面的完整流程走一遍就行。

## 需要准备什么

- Linux，或 Windows 上的 WSL。macOS 没有测试过
- `git`、`gcc`、`make`、`curl`、`ffmpeg`、`python3`。第一次运行会下载 Lua 并编译模拟器

```bash
git clone <你的 fork>
cd clawd-cubic
sim/films.sh dance:partly      # -> sim/shots/skit_dance.gif，还有每秒两帧的 skit_dance.png
```

动图里的 Clawd 在跳舞，就说明一切正常。想看已经有哪些动作，先翻文字版的[动作目录](actions.zh-CN.md)；`docs/gallery.html` 是带录像的同一份列表，本地跑一遍 `sim/gallery.sh` 就会生成全部动图。

## 第一个动作

| 种类 | 是什么 | 脚手架自带的示例 |
| --- | --- | --- |
| 小动作 | 2～5 秒，叠加在当时的装扮和姿势上 | 叹一口气 |
| 故事 | 7～10 秒，有开头、有意外、有结尾 | 一枚硬币砸到头上 |
| 姿势 | 休息时的样子，保持几分钟 | 一只瓢虫从头上爬过 |

小动作最简单。下面以加一个叫 **`hiccup`（打嗝）** 的小动作为例走一遍：Clawd 连打两个小嗝，每次身体向上一缩、瞪大眼张成 O 型嘴，旁边冒出一圈小火花。

### 1. 用脚本放好脚手架

取一个[动作目录](actions.zh-CN.md)里还没有的名字（只用小写字母），让脚本把能直接跑的示例插到对应文件里：

```bash
sim/new.sh gesture hiccup --write
sim/films.sh hiccup:cloudy
```

终端会打印写入位置，并马上录出初始动图：

```text
Written to package/gestures.lua, line 462.
Then:
  sim/films.sh hiccup:cloudy
      films it: look at sim/shots/skit_hiccup.gif, change the code, film it again
  sim/test.sh
      once it is the way you want it, and the two TODO lines say what happens
sim/shots/skit_hiccup.gif
```

脚本只是把自带的“叹气”示例换上你的名字 `hiccup`，插进 `package/gestures.lua` 末尾，不会动其他文件。（不加 `--write` 则只打印代码和行号，不改文件。）打开 `sim/shots/skit_hiccup.gif` 确认能正常播放，同名的 `sim/shots/skit_hiccup.png` 是每秒两帧的分帧拼图。

### 2. 改成你自己的动作

不管是交给 coding agent 还是亲手写，**最终都只动 `package/gestures.lua` 里这十几行**。

**交给 coding agent**，直接这样说就够了：

> 先读一下 `docs/CONTRIBUTING.md` 和 `AGENTS.md`，然后把 `package/gestures.lua` 末尾刚生成的 `hiccup` 示例改成“连打两个小嗝，每次身体向上一缩、瞪大眼张成 O 型嘴，头顶旁边冒一圈火花”，录出 `cloudy`、`rain` 和 `sit+hiccup:clear` 的动图给我看。

**自己亲手改**，打开刚才 `sim/new.sh` 报出的那一行（示例里的代码注释和 `body.lua`/`kit.lua` 的字段说明均为英文），删掉教学注释，换掉两行 `TODO`，改成你自己的动作（坐标、颜色和常用函数见下面的[舞台](#舞台)）：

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

`new(...)` 上方那四行注释，就是进入中英文动作目录和画廊所需的全部信息。`@en` 和 `@zh` 两种语言都要写；不会另一种的话用机器翻译也行，在 PR 里说一声就好。代码里的注释保持简短即可，写法见[怎么写](animation.zh-CN.md#怎么写)。

想做某种天气专属的故事、特定时刻的动作或节日，该放进哪个文件见[放在哪](animation.zh-CN.md#放在哪)。

### 3. 录屏、改错、微调

换几种天气和姿势一起录来看看：

```bash
sim/films.sh hiccup:cloudy hiccup:rain sit+hiccup:clear
FPS=5 sim/films.sh hiccup:cloudy                    # .png 拼图里多放几帧
```

录屏前 `sim/films.sh` 会先跑 `tools/check_names.py`。如果顺手写了当前文件里没有定义的简写（比如把 `C.AMBER` 写成了 `AMBER`），它会立刻拦下并告诉你行号和改法：

```text
package/gestures.lua:473: AMBER is not known here: write C.AMBER, that works in every file with actions
```

检查通过后，一两秒就会录完并打印每个动图的路径：

```text
sim/shots/skit_hiccup_cloudy.gif
sim/shots/skit_sit+hiccup.gif
sim/shots/skit_hiccup_rain.gif
```

看动图和 `.png` 拼图，不满意就改两行数字再录一遍，几轮就能调顺手。

## 舞台

![舞台的坐标、Clawd 各部位的位置和颜色](stage.svg)

- `pose` 决定 Clawd 的姿势：故事需要返回一个新表 `P`，小动作和姿势则是直接修改传进来的 `P`。全部字段的说明在 `package/body.lua` 开头。
- `front` 在它身上画东西，会拿到 `B`，也就是各部位画到了哪里。**道具要挂在 `B` 上**，不要写死坐标，这样它倾斜、跳起或蹲下时，道具会跟着动。
- `R(x, y, w, h, 颜色)` 画一个矩形，所有画面都是这样画出来的。
- `a` 是动作开始后的秒数。

下面这些写法在每个动作文件里都能用：

| 写法 | 用来做什么 | 有哪些 |
| --- | --- | --- |
| `C.RED` | 颜色 | 见上图 |
| `kit.sm(…)` | 节奏：缓入缓出、弧线、眨眼 | `package/kit.lua` 前半部分 |
| `props.burst(…)` | 多个动作共用的道具：火花、音符、贴在玻璃上的手掌 | 同一个文件的后半部分 |
| `K.art(…)` | 其余的，比如画出用 `K.shape` 做的图案 | `package/flat.lua` 里的 `local K` |
| `math.abs(…)` | Lua 自带的 | |

每个文件开头还给常用的起了简写，比如 `local SOFT = C.SOFT`。各个文件的简写不一样，拿不准就写全称。

容易踩的坑：

- **黑色是透明的。** 画面透过棱镜看，颜色 `0` 就是一个洞，眼睛就是这么来的。
- **一切都对齐到 2 像素。** 1 像素的线会变成 2 像素，很慢的移动会一格一格地走。
- **`pose` 和 `front` 里不要用 `random()`。** 它们每秒运行 20 次，画面会抖。所有变化都从 `a` 算出来。
- **时间要一直看得清。** 数字最多挡住一秒左右。
- **怎么开始就怎么结束**（故事和小动作）。结束时要回到 `HOME`、恢复原样，不然接下一个动作时会跳一下；姿势会持续几分钟，只要能平顺循环就好。
- **会飞的东西要有远近**，才能绕到数字后面、再飞到眼前，见[远近](animation.zh-CN.md#远近景深)。

好不好看要凭感觉。[我们的标准](animation.zh-CN.md#6-内容原则)简单说就是：只讲一件事，截一张图就能看懂；动得少一点，好过动得太多。

## 提 PR 之前

```bash
sim/test.sh
```

要跑一两分钟，会自动校验名称、注释、装扮/姿势搭配和七种天气的长时运行。加了一个新动作时，结尾一般长这样：

```text
Fine for a pull request, see docs/CONTRIBUTING.md:
behind the code: docs/actions.md, docs/actions.zh-CN.md, docs/gallery.html. Fine in a pull request; whoever merges it runs sim/gallery.sh
new gesture: hiccup is not in OUTFIT and POSE in sim/gestures.lua yet

All passed.
```

上面这两条提示都不用管：

| 提示 | 为什么不用管 |
| --- | --- |
| `behind the code: docs/actions.md, …` | 动作目录和画廊是生成的，由合并的人跑 `sim/gallery.sh` 更新 |
| `new gesture: hiccup is not in OUTFIT and POSE …` | 那是一份手写的名单，用来核对什么能和什么搭配，也由合并的人来补 |

如果真没通过，最后会列出哪里不对，多数还会给出文件和行号（例如 `@en` 或 `@zh` 还留着 `TODO`）。

然后：

- 只提交你改过的 Lua 文件（例如 `git add package/gestures.lua`）。**不要提交生成的文件** `docs/actions.md`、`docs/actions.zh-CN.md` 和 `docs/gallery.html`，否则会和别人的改动冲突。
- 尽量一个 PR 只加一个动作。
- 把 `sim/shots/skit_hiccup_cloudy.gif`（你录的动图）拖进 PR 描述里。审的主要是动图，其次才是代码。
- 写清楚演了什么、在哪些天气和姿势下看过。

## 其他改动

- **报告问题**：说明看到了什么、当时的天气和时间。有屏幕照片更好。
- **引擎**（`flat.lua`、`body.lua`、`clock.lua` 等）：先读 [AGENTS.md](../AGENTS.md)，里面的规则对人也适用。如果画面本不该变，就对比改动前后的录像，见[改完怎么确认](animation.zh-CN.md#11-改完怎么确认)。
- **比较大的改动**，比如一种全新的场景：先开 issue 聊聊。
- **在设备上试**：把 `.env.example` 复制成 `.env`，填上地址，再运行 `tools/deploy.sh`。提 PR 不需要这一步。
