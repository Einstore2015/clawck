<p align="center">
  <img src="docs/readme/banner.jpg" alt="Clawck——住在 HoloCubic 时钟上的像素伙伴" width="840">
</p>

<h1 align="center">Clawck</h1>

<p align="center">
  <a href="README.md">English</a> | 简体中文
</p>

<p align="center">
  一只住在 <a href="https://github.com/clocteck/holocubic-apps">HoloCubic</a> 桌面时钟上的像素小生物。<br>
  画面全由代码以 20 fps 实时绘制，没有一张贴图帧——跟着时间、天气、月相与节日演小剧场，也能看出你电脑上的 coding agent 正在忙什么。
</p>

<p align="center">
  <a href="https://einstore2015.github.io/clawck/">
    <img src="https://img.shields.io/badge/%E5%9C%A8%E7%BA%BF%E4%BA%A4%E4%BA%92%E7%94%BB%E5%BB%8A-170%2B_%E5%8A%A8%E4%BD%9C%E4%B8%8E%E4%BA%92%E5%8A%A8%E8%AF%95%E7%8E%A9-d97757?style=for-the-badge" alt="打开在线交互画廊——170+ 动作与互动试玩">
  </a>
</p>

### 天气、作息与节日

<table align="center">
  <tr>
    <th align="center">拧停下雨</th>
    <th align="center">圣诞周</th>
    <th align="center">六点下班</th>
    <th align="center">天气走丢了</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/tap.gif" width="160" alt="拧停下雨"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/christmas_stand.gif" width="160" alt="圣诞周"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/offwork.gif" width="160" alt="六点扔掉电脑下班"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/stand_lost.gif" width="160" alt="在蘑菇王国顶问号方块"></td>
  </tr>
</table>

### 与时钟互动

<table align="center">
  <tr>
    <th align="center">忘了跳</th>
    <th align="center">数字洞偷看</th>
    <th align="center">冒号当球踢</th>
    <th align="center">纸飞机绕数字</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/late_clear.gif" width="160" alt="整分钟忘了跳被数字顶飞"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/peephole.gif" width="160" alt="躲到时钟后面从数字洞偷看"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/ball.gif" width="160" alt="把冒号上面那个点当球踢"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/plane.gif" width="160" alt="纸飞机绕到数字和云后面"></td>
  </tr>
</table>

### 工作状态

<table align="center">
  <tr>
    <th align="center">小分身搬砖</th>
    <th align="center">查网页冲浪</th>
    <th align="center">整理记忆</th>
    <th align="center">敲屏幕等你确认</th>
  </tr>
  <tr>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/work.crew.gif" width="160" alt="小 Clawd 分身搬砖砌墙"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/tool.web.gif" width="160" alt="查网页冲浪"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/mood.compact.gif" width="160" alt="把纸页踩扁压缩记忆"></td>
    <td align="center"><img src="https://einstore2015.github.io/clawck/media/mood.knock.gif" width="160" alt="敲屏幕等你确认"></td>
  </tr>
</table>

## 时钟上的日常

- **时钟本身就是舞台** — Clawd 不是浮在时间上方的小挂件，而是真的和数字互动：整分钟翻页时起跳（忘了跳会被顶飞）、钻到时钟后面从 `0`/`6`/`8`/`9` 的洞里偷看、把冒号当球踢、扔出的纸飞机和道具还会带景深穿行在数字与云朵前后。
- **纯代码手绘，0 张图片帧** — 全部 170+ 动作在 32 位 Lua 里用矩形按 20 fps 实时画出来。
- **内置「导演」防重复调度** — 每段小剧场都有冷却与新鲜度恢复曲线，不会连着演同一段；给当前天气的专属故事更高权重，临近整分钟翻页时自动避让不穿帮，遇到定时作息、摸摸或 agent 来活也会自然让路。
- **部位不冲突的自由混搭** — 天气装扮、休息姿势和小动作各自声明占用的身体部位，互不打架就能自然叠出数百种组合。
- **自己的作息、真实天气与节日** — 早上七点起床，中午慢慢吃饭，工作日六点扔掉电脑下班，十一点准时犯困睡觉。内置 12 种天气场景、真实月相与流星，以及含你生日在内的 [9 个节日周](docs/animation.zh-CN.md#节日周)。
- **默认彩蛋「蘑菇王国」** — 还没填真实城市时，Clawd 会迷路在没有天气预报的**蘑菇王国**，不停地顶问号方块想把天气顶出来，可掉下来的总不对。
- **agent 联动与半夜加班机制** — 局域网发一条 HTTP 就能映射翻书、冲浪、压缩上下文、小分身搬砖和敲屏幕等确认；如果半夜把睡着的它叫起来干活，它会戴着睡帽迷糊敲代码，完工了还会比个“嘘”。

全部 170+ 动作可以直接在[在线交互画廊](https://einstore2015.github.io/clawck/)里试玩，或在[动作目录](docs/actions.zh-CN.md)里翻看。

## 装到 HoloCubic 上

本项目作为前台应用运行在基于 [holocubic-apps](https://github.com/clocteck/holocubic-apps) 的 HoloCubic（ESP32-S3，320×240）桌面小屏上。

1. 克隆仓库并填写设备地址：

   ```bash
   cp .env.example .env
   # 编辑 .env，将 CUBIC_HOST 设为你的设备 IP 或主机名（如 clocteck-cubic.local 或 192.168.1.100）
   ```

2. 上传 `package/` 并启动应用（首次安装会自动完成注册）：

   ```bash
   tools/deploy.sh
   ```

3. 在浏览器打开 `http://<设备 IP>/clawd-cubic`，即可设置城市、生日、提示灯和语言（默认英文，可切换中文），也能查看未来三天天气、待办和当前会话。

## 接入你的 coding agent

不接任何 agent，Clawck 本身就是一个完整的桌面小玩具时钟；需要联动时，局域网内任意 agent 或脚本发一条 HTTP 请求就能驱动它：

```bash
# 告诉 Clawd：agent 正在查网页
curl -X POST http://<设备 IP>/clawd-cubic/api/status \
  -H 'Content-Type: application/json' \
  -d '{"s":"demo","p":"my-app","doing":"search","n":1}'

# 或者直接点播一段预览（雪天堆雪人）
curl -X POST http://<设备 IP>/clawd-cubic/api/show \
  -H 'Content-Type: application/json' \
  -d '{"preview":{"kind":"snow","mood":"idle","skit":"snowman"}}'
```

完整的接口列表、状态字段和场景预览参数见 [HTTP 接口文档](docs/api.zh-CN.md)。

### 如果你使用 Kettu

仓库内置了开箱即用的插件 [`bridges/kettu`](bridges/kettu/README.md#中文)。在 [Kettu](https://www.kettu.sh/) 0.1.98 或更高版本中，从 **扩展市场 → 添加 → 从文件夹或文件…** 安装 `bridges/kettu`，打开 **Clawck** 插件页保存 **设备地址**，点击 **发一条试试** 即可。插件只通过局域网 HTTP 发送会话状态，提示词和对话内容留在 Kettu。

## 给 Clawd 加个新动作

没有设备也能玩——本地模拟器可以跑全部动作。欢迎开 issue 丢一个点子，或照着[参与贡献](docs/CONTRIBUTING.zh-CN.md)用两条命令生成会动的示例。

<details>
<summary>让 coding agent 帮你写动作、录动图（展开复制提示词）</summary>

```text
请先读 AGENTS.md 和 docs/CONTRIBUTING.md，检查并准备好本地模拟器环境。
给 Clawd 加个小动作：它突然发现自己的影子，试着踩了两下，最后假装什么都没发生。
请录成 GIF 给我看，跑一遍 sim/test.sh。先不要部署到设备，也不要提交代码。
```

</details>

## 本地模拟器与开发

模拟器与设备运行同一份 Lua 5.5 代码（整数和浮点数均为 32 位）。环境准备见[准备工作](docs/CONTRIBUTING.zh-CN.md#需要准备什么)，动作原理见[动作设计](docs/animation.zh-CN.md)，文件分工见 [AGENTS.md](AGENTS.md)。

```bash
sim/films.sh dance:partly   # 把指定动作录成 GIF 到 sim/shots/
sim/shots.sh                # 保存场景截图到 sim/shots/
sim/test.sh                 # 运行测试
sim/gallery.sh              # 录制全部动作并更新目录和画廊
```

<details>
<summary>更多模拟器与设备辅助脚本</summary>

```bash
sim/new.sh gesture hiccup --write  # 插入小动作示例
tools/build_gallery.py             # 只更新目录和画廊，不录制
tools/build_gallery.py --single    # 将全部动图嵌入 dist/clawck-gallery.html
tools/shot.sh out.png              # 截取实机屏幕画面
tools/tour.sh                      # 在设备上轮播主要状态和天气
```

</details>

## 致谢与声明

Clawck 是非官方同人作品，与 [Anthropic](https://www.anthropic.com/) 无隶属关系，也未获其赞助或背书。Clawd 原始角色形象的版权及 Claude、Claude Code 商标权归 Anthropic 所有。本项目不授予使用该形象或商标的权利。

- 本仓库中的原创代码采用 [MIT 协议](LICENSE)开源。
- 字体采用 [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font)（[SIL OFL 1.1](package/font/OFL.txt)）。
- 风花叶的 [Clawd 400](https://github.com/khiqwq/clawd-400)（[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)）为部分动作提供了参考和灵感。
