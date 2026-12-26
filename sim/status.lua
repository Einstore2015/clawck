-- What a session does, told by POST status, and what grows beside the clock meanwhile: the wall, the cups, the crew. Then how he waits and how a turn ends.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
SIM.date = { hour = 14, min = 1, mon = 5, day = 9 }
dofile("/sd/apps/clawd-cubic/main.lua")
local function run(ms) for _ = 1, ms // 50 do SIM.run(50); SIM.date.min = millis() // 60000 % 58 + 1 end end
run(1000)
local function st() return SIM.ok() end
local function doing() return st().doing end
local function send(b) b.s = b.s or "a"; return SIM.json("POST", "/api/status", b) end
local function show(p) p.seconds = 80000; eq(SIM.json("POST", "/api/show", { page = 1, preview = p }).ok, true, "preview") end

-- every word for what an agent does, and one from the future
for _, q in ipairs({ { "thinking", "thinking", "思考中" }, { "waiting_model", "thinking", "等模型" }, { "waiting_background", "thinking", "等后台" }, { "compacting", "thinking", "整理记忆" },
  { "approval", "waiting", "等你确认" }, { "question", "waiting", "有问题问你" }, { "read", "working", "翻代码", "read" }, { "search", "working", "翻代码", "read" }, { "execute", "working", "跑命令", "term" },
  { "fetch", "working", "查网页", "web" }, { "edit", "working", "改代码", "pen" }, { "writing", "working", "写东西", "pen" }, { "working", "working", "干活中", "term" }, { "juggling", "working", "干活中", "term" } }) do
  eq(send({ doing = q[1], p = "shop" }).ok, true, q[1]); run(5000)
  local s = st(); eq(s.mood, q[2], q[1]); eq(s.sessions[1].label, q[3], q[1]); if q[4] then eq(s.doing.tool, q[4], q[1]) end
end
eq(st().today.prompts, 1, "all of it one turn")

-- the plan: a brick a step, none lost when a message is, and a long plan shares twenty bricks
send({ doing = "edit", secs = 30, plan = { 0, 7 } }); run(1500); eq(doing().bricks, 0, "an empty wall"); eq(doing().cups, 0, "no coffee yet")
send({ doing = "edit", secs = 40, plan = { 3, 7 } }); run(1500); eq(doing().bricks, 3, "three steps")
send({ doing = "edit", secs = 50, plan = { 7, 7 } }); run(1500); eq(doing().bricks, 7, "complete")
send({ doing = "edit", secs = 50, plan = { 49, 100 } }); run(1500); eq(doing().bricks, 9, "a long plan"); send({ doing = "edit", plan = { 100, 100 } }); run(1500); eq(doing().bricks, 20, "is complete only at the end")
send({ doing = "edit" }); run(1500); eq(doing().bricks, nil, "no plan, no wall")
for _, p in ipairs({ { 9, 4 }, { -1, 4 }, { 1, 0 }, { "x", 4 }, {}, "3/4", 5 }) do eq(send({ doing = "edit", plan = p }).ok, true, "odd plan"); run(1000); local b = doing().bricks; eq(b == nil or b == 4, true, "odd plan") end
-- the time: cups pile up on their own
for _, q in ipairs({ { 100, 0 }, { 130, 1 }, { 301, 2 }, { 601, 3 }, { 901, 4 }, { 1201, 5 }, { 1801, 6 }, { 90000, 6 } }) do send({ doing = "execute", secs = q[1] }); run(1000); eq(doing().cups, q[2], q[1] .. " s") end
send({ doing = "execute", secs = 100 }); run(25000); eq(doing().cups, 1, "one more without another message")
-- the crew
for _, q in ipairs({ 1, 3, 9, 2, 0 }) do send({ doing = "execute", secs = 5, team = q }); run(1500); eq(doing().crew, math.min(q, 3), q .. " sub-agents") end

-- waiting for you: he waves, sits down, nods off; an answer wakes him
send({ doing = "approval", secs = 60 }); run(1000); eq(doing().act, "waiting", "waves"); eq(doing().cups, nil, "the cups are gone")
run(60000); eq(doing().act, "watch", "sits down"); run(230000); eq(doing().act, "watch", "for a while"); run(12000); eq(doing().act, "asleep", "nods off"); assert(SIM.led[1] ~= 0, "LED goes on")
send({ doing = "approval", secs = 400 }); run(500); eq(doing().act, "asleep", "the same request again"); send({ doing = "edit", secs = 410 }); run(500); eq(doing().act, "working", "awake"); eq(table.concat(SIM.led, ","), "0,60,5", "LED restored")

-- how it ends depends on how long it took
for _, q in ipairs({ { 20, "nod", 4 }, { 59, "nod", 4 }, { 60, "done", 8 }, { 1199, "done", 8 }, { 1200, "beat", 13 } }) do
  send({ doing = "edit", secs = q[1] }); run(500); local before = st().today.done
  send({ ended = "done", secs = q[1] }); run(500); eq(doing().act, q[2], q[1] .. " s"); eq(st().mood, "done", "mood"); eq(st().today.done, before + 1, "counted")
  run(q[3] * 1000 - 1000); eq(doing().act, q[2], "still"); run(2500); eq(st().mood, "idle", "over")
end
send({ doing = "edit", secs = 90 }); run(500); send({ ended = "cancelled", secs = 90 }); run(500); eq(doing().act, "cancelled", "called off"); eq(st().sessions[1].label, "取消了", "label"); run(5500); eq(st().mood, "idle", "gone")
send({ doing = "edit" }); run(500); send({ ended = "error" }); run(500); eq(st().mood, "error", "error"); send({}); run(500); eq(st().mood, "error", "nothing new")
send({ doing = "edit" }); run(500); send({}); run(500); eq(st().mood, "idle", "stopped without a word")
-- the same from hooks, which know the time but no plan
SIM.ev("h", "proj", "UserPromptSubmit"); run(130000); eq(doing().cups, 1, "coffee"); SIM.ev("h", "proj", "SubagentStart"); run(1500); eq(doing().crew, 1, "crew"); SIM.ev("h", "proj", "Stop"); run(500); eq(doing().act, "done", "two minutes' work"); SIM.ev("h", nil, "SessionEnd")
SIM.ev("h", "proj", "UserPromptSubmit"); run(500); SIM.ev("h", "proj", "Stop"); run(500); eq(doing().act, "nod", "a word or two"); SIM.ev("h", nil, "SessionEnd"); send({ gone = true }); run(500); eq(#st().sessions, 0, "both closed")

-- two busy sessions take turns slowly, one that needs you comes first at once
send({ s = "a", p = "one", doing = "edit", plan = { 2, 5 } }); run(1000)
local swaps, last = 0, 2
for i = 1, 120 do send({ s = i % 2 == 0 and "a" or "b", p = "two", doing = i % 3 == 0 and "thinking" or "read", plan = i % 2 == 0 and { 2, 5 } or { 4, 5 } }); run(500); local b = doing().bricks; if b and b ~= last then swaps, last = swaps + 1, b end end
eq(swaps >= 1 and swaps <= 3, true, "turns in a minute: " .. swaps)
send({ s = "b", doing = "question" }); run(500); eq(st().mood, "waiting", "needs you"); send({ s = "b", gone = true }); send({ s = "a", gone = true })
-- late and broken messages
send({ s = "o", doing = "edit", n = 5000 }); send({ s = "o", doing = "read", n = 4000 }); eq(st().sessions[1].tool, "edit", "a late one is dropped"); send({ s = "o", gone = true, n = 6000 }); eq(#st().sessions, 0, "closed")
for _, b in ipairs({ "", "nope", "[1", "{}", '{"doing":"edit"}', '{"s":"x","ended":"maybe"}', '{"s":5,"doing":"edit"}' }) do eq(SIM.json("POST", "/api/status", b).ok, false, "rejects " .. b) end
eq(SIM.json("POST", "/api/status", '{"s":"x","doing":null,"plan":null,"secs":null,"team":null,"ended":null,"p":null}').ok, true, "null is nothing"); run(300); eq(st().mood, "idle", "nothing"); send({ s = "x", gone = true })
eq(send({ s = "x", doing = "edit", secs = -5, team = -2 }).ok, true, "odd numbers"); eq(send({ s = "x", doing = "edit", secs = 1e30, team = 1e30, plan = { 1e30, 1e30 } }).ok, true, "huge numbers"); run(1500); st(); send({ s = "x", gone = true })

-- everything draws under every sky and leaves the top edge alone
local OVER = { { mood = "working", tool = "pen" }, { mood = "working", tool = "web" }, { mood = "working", tool = "term" }, { mood = "thinking" }, { mood = "waiting", waited = 61 }, { mood = "waiting", waited = 301 }, { mood = "done", took = 9 }, { mood = "done", took = 1500 }, { mood = "cancelled" } }
for i, kind in ipairs({ "clear", "partly", "fog", "rain", "storm", "snow" }) do
  for j, o in ipairs(OVER) do
    show({ kind = kind, hour = (i * 5 + j * 7) % 24, mood = o.mood, tool = o.tool, waited = o.waited, took = o.took, plan = { j, 4 + j * 3 }, turn = j * 250, team = j % 4, festival = ({ "halloween", "christmas", "spring", false })[(i + j) % 4 + 1] })
    for _ = 1, 8 do run(700); local f = SIM.frame; n = n + 1; if kind ~= "snow" and o.mood ~= "done" then for x = 1, 640, 2 do if f:sub(x, x + 1) ~= "\0\0" then error("touches the top edge: " .. kind .. " " .. o.mood) end end end end
    st()
  end
end
io.write("ok ", n, " status checks\n")
