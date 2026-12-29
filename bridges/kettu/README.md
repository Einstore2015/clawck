# Clawd Cubic

In Kettu 0.1.98 or later, add this folder from **Marketplace → Add → From a folder or file…** (or install it through a Kettu agent). On the **Clawd Cubic** plugin page, enter and save **Device address** (for example `http://clocteck-cubic.local` or `http://192.168.1.x`) so Kettu allows LAN HTTP access to that origin. Choose **Display name** to show either **Project name** (default) or **Session title** (falls back to project name when empty). Choose **Send test status**, then **Sync active sessions** to refresh the display. Turn off **Sync session status** to stop sending and clear this host's sessions from the device; changing **Display name** clears them too, then sends the active ones again. On multiple hosts on the same LAN (such as Windows and WSL), install the plugin on each host pointing to the same device to aggregate sessions automatically.

While a session is working or waiting, the plugin sends every active session again every 30 seconds, so a device that restarted catches up and a long silent command stays on screen. With no active session it sends nothing. When the device does not answer:

- Active sessions are sent again after 5 seconds, or 1 second if one waits for your approval or answer, then at doubling intervals up to 2 minutes.
- A finished or cancelled turn is tried again for up to 80 seconds. After 90 seconds the device could celebrate it twice, so from then on the plugin only reports the session as idle: the device stops showing it as working, without a celebration.
- A failed turn, a session gone idle (also in place of an end, as above) and a closed session are tried again for about 17 minutes.

Use a trusted LAN. HTTP is unencrypted. The device receives a truncated SHA-256 session ID, project name (or session title if **Display name** is set to **Session title**), activity or completion state, elapsed seconds, plan counts and subagent count, with a sequence number for ordering. Prompts, step text and conversation content stay in Kettu.

## 中文

在 Kettu 0.1.98 或更高版本中，从「扩展市场 → 添加 → 从文件夹或文件…」添加此目录（或通过 Kettu 助手直接安装）。打开 **Clawd Cubic** 插件页，输入并保存「设备地址」（例如 `http://clocteck-cubic.local` 或 `http://192.168.1.x`）以允许向该局域网地址发起 HTTP 请求。可在「显示名称」中选择「项目名」（默认）或「对话标题」（为空时回退到项目名）。点击「发一条试试」检查连接，点击「立即同步」刷新显示。关闭「同步会话状态」会停止发送，并清掉设备上来自本机的会话；切换「显示名称」也会先清掉，再重新发送进行中的会话。同局域网多端（如 Windows 和 WSL）各自安装并指向同一设备即可自动汇总状态。

只要有会话在干活或等待，插件就每 30 秒把所有活跃会话重发一遍：设备重启后会自动恢复，长时间没动静的命令也不会被当成空闲。没有活跃会话时不发送。设备没有应答时：

- 活跃会话 5 秒后重发；有会话等你确认或回答时，1 秒后重发。之后间隔逐次翻倍，最长 2 分钟。
- 一轮完成或取消，最多补发 80 秒：超过 90 秒，设备可能会再庆祝一次。所以之后只补发“空闲”，设备不再显示在干活，但错过的庆祝不会补。
- 出错、转为空闲（包括上面代替结束的那条）和会话关闭，补发约 17 分钟。

请在可信局域网使用，HTTP 传输未加密。设备仅接收截短的会话 ID 哈希值、项目名（若「显示名称」设为「对话标题」，则会通过局域网明文 HTTP 发送会话标题）、活动或结束状态、已用秒数、计划进度计数、子代理数量和排序序号。不会发送提示词、步骤文本或对话内容。
