-- Work in the middle of the night, told by POST status: how he is woken, how he goes about it, and how he gets back to bed. Then bedtime, the morning, and a nap over the sign by day.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
SIM.date = { hour = 1, min = 1, mon = 5, day = 9 }
SIM.wx = { temp = 20, code = 3 }
dofile("/sd/apps/clawd-cubic/main.lua")
local function run(ms) for _ = 1, ms // 50 do SIM.run(50); if SIM.date.hour == 1 then SIM.date.min = millis() // 60000 % 58 + 1 end end end
local function st() return SIM.ok() end
local function doing() return st().doing end
local function sleepy() return doing().sleepy end
local function send(b) b.s = b.s or "a"; eq(SIM.json("POST", "/api/status", b).ok, true, "status") end
local function show(p) p.seconds = 80000; eq(SIM.json("POST", "/api/show", { preview = p }).ok, true, "preview") end
local function bed(what) show({ mood = "sleeping", act = "down" }); run(500); eq(sleepy(), "down", what or "off to bed"); run(8000); SIM.json("POST", "/api/show", { preview = false }); run(500); eq(sleepy(), nil, "asleep") end      -- without the wait
local function top(f) return f:sub(1, 320 * 130 * 2) end
local function moved(a, b) if a == b then return 0 end; local k = 0; for i = 1, #a, 2 do if a:byte(i) ~= b:byte(i) or a:byte(i + 1) ~= b:byte(i + 1) then k = k + 1 end end return k end
local function smooth(ms, what) local was = top(SIM.frame); for _ = 1, ms // 50 do SIM.run(50); local f = top(SIM.frame); local k = moved(was, f); if k > 3500 then error("a jump, " .. what .. ": " .. k, 2) end; n = n + 1; was = f end end
local function edge(what) local f = SIM.frame; n = n + 1; for x = 1, 640, 2 do if f:sub(x, x + 1) ~= "\0\0" then error("touches the top edge: " .. what, 2) end end end

-- sound asleep: the long way up, then at work with the cap on, less and less sleepy
run(2000); eq(st().mood, "sleeping", "asleep"); eq(sleepy(), nil, "just that"); run(305000); eq(doing().cap, nil, "the night has a cap of its own")
send({ doing = "thinking" }); smooth(1300, "one eye"); eq(sleepy(), "wake", "woken"); eq(st().mood, "thinking", "but the words are right at once"); eq(doing().cap, true, "with his cap on")
send({ doing = "edit", secs = 2 }); run(1000); eq(sleepy(), "wake", "a tool does not cut it short"); run(1500); eq(sleepy(), "heavy", "at work"); eq(doing().tool, "pen", "with the laptop")
run(50000); eq(sleepy(), "heavy", "nods off for a minute"); run(15000); eq(sleepy(), "light", "yawns for a while"); send({ doing = "edit", secs = 80 }); run(170000); eq(sleepy(), "light", "still"); run(15000); eq(sleepy(), nil, "awake"); eq(doing().cap, true, "in his cap")
-- done: not a loud one, then he waits on his feet
send({ ended = "done", secs = 270 }); run(500); eq(doing().act, "hush", "quietly"); run(8000); eq(doing().act, "hush", "as long as it stays"); run(1000); eq(st().mood, "sleeping", "night again"); eq(sleepy(), "doze", "on his feet")
run(100000); eq(sleepy(), "doze", "for a while"); send({ doing = "read" }); run(500); eq(sleepy(), "start", "one more thing"); eq(doing().cap, true, "still on"); run(1200); eq(sleepy(), "heavy", "back at it"); eq(doing().tool, "read", "a book")
send({ ended = "done", secs = 3 }); run(500); eq(doing().act, "hush", "also after a short one"); run(5000); eq(sleepy(), "doze", "on his feet again"); run(175000); eq(sleepy(), "doze", "for three minutes"); run(6000); eq(sleepy(), "sit", "then he sits down")
run(300000); send({ doing = "read" }); run(500); eq(sleepy(), "start", "eight minutes later you do want something"); run(1300); eq(doing().tool, "read", "a book"); send({ ended = "done", secs = 3 }); run(5500); eq(sleepy(), "doze", "and all over again")
run(596000); eq(sleepy(), "sit", "nearly ten minutes"); run(5000); eq(sleepy(), "down", "enough")
smooth(8000, "lying down"); eq(sleepy(), nil, "asleep"); eq(doing().cap, nil, "for good")
-- hardly asleep: the short way. And over before he is up: he does not even get up
send({ doing = "read" }); run(500); eq(sleepy(), "start", "he had only just lain down"); send({ ended = "cancelled" }); run(6000); eq(sleepy(), "doze", "called off"); bed(); run(302000)
send({ doing = "thinking" }); smooth(800, "one eye"); send({ ended = "done", secs = 1 }); smooth(3000, "and shut again"); eq(doing().act, "back", "he sleeps on"); run(3000); eq(st().mood, "sleeping", "over"); eq(sleepy(), nil, "he never got up"); smooth(1000, "asleep")
run(60000); send({ doing = "thinking" }); run(300); eq(sleepy(), "start", "that did wake him a little"); send({ gone = true }); run(6000); bed()
-- what needs you is not held up, and he is sleepy afterwards
for _, q in ipairs({ { doing = "approval" }, { doing = "question" }, { ended = "error" } }) do
  run(305000); send(q); run(300); local a = doing().act; eq(a == "waiting" or a == "knock" or a == "error", true, "at once: " .. tostring(a)); eq(sleepy(), nil, "nothing in between"); eq(doing().cap, true, "in his cap"); run(1000)
  send({ doing = "thinking" }); run(500); eq(sleepy(), "heavy", "and only then sleepy"); send({ doing = "approval" }); run(300); eq(st().mood, "waiting", "again at once"); send({ gone = true }); run(6000); bed()
end
run(305000); send({ doing = "read" }); run(700); eq(sleepy(), "wake", "halfway up"); send({ doing = "approval" }); run(300); eq(sleepy(), nil, "waking up gives way too"); send({ gone = true }); run(6000); bed()
-- a long one: the headband takes the place of the cap, and he needs it back for bed
run(305000); send({ doing = "waiting_model", secs = 5 }); run(4000); local how = doing().act; send({ doing = "waiting_model", secs = 1198 }); run(1500); eq(doing().cap, true, "until then"); run(2000); eq(doing().cap, nil, "off it goes"); eq(doing().act, how, "he goes on thinking the way he did")
send({ ended = "done", secs = 1300 }); run(500); eq(doing().act, "hush", "quietly, too"); run(14500); eq(sleepy(), "doze", "without a cap"); eq(doing().cap, nil, "it is gone")
show({ mood = "sleeping", act = "down" }); run(1000); eq(sleepy(), "down", "he gets it back"); eq(doing().cap, nil, "not yet"); run(1500); eq(doing().cap, true, "on"); smooth(6000, "and down"); SIM.json("POST", "/api/show", { preview = false })
-- two at once: a nod for the one that is done, he is at work on the other
run(10000); send({ s = "a", doing = "edit" }); send({ s = "b", doing = "edit" }); run(30000); send({ s = "b", ended = "done", secs = 20 }); run(500); eq(doing().act, "nod", "only a nod"); eq(doing().cap, true, "in his cap"); run(5000); eq(st().mood, "working", "the other one"); send({ s = "a", gone = true }); send({ s = "b", gone = true })

-- bedtime: he takes the cap along, and goes back to it
SIM.date.hour, SIM.date.min = 22, 49; run(3000); SIM.date.min = 50; run(3000); eq(doing().part, "first", "bedtime"); run(8000); eq(st().skit, "bedtime", "sleepy")
send({ doing = "edit" }); run(300); eq(sleepy(), "heavy", "no need to wake him"); eq(doing().cap, true, "in his cap"); send({ ended = "done", secs = 90 }); run(500); eq(doing().act, "hush", "quietly"); run(9000); eq(st().skit, "bedtime", "and back"); eq(doing().cap, nil, "that has its own")
-- 7:00 finds him on his feet: there is no waking up, only the cap goes
SIM.date.hour, SIM.date.min = 6, 58; run(1000); send({ doing = "edit" }); run(5000); send({ gone = true }); run(1000); eq(sleepy(), "doze", "on his feet"); while time.getlocal().sec ~= 59 do run(50) end
run(1000); SIM.date.hour, SIM.date.min = 7, 0; run(500); eq(st().mood, "idle", "morning"); eq(st().skit, nil, "up already"); run(5000); eq(st().skit, nil, "and stays so"); eq(doing().cap, nil, "off with the cap")
-- by day only a nap over the sign counts, and he has no cap
SIM.date.hour, SIM.date.min = 14, 5; send({ doing = "approval" }); run(200000); send({ doing = "edit" }); run(300); eq(sleepy(), nil, "he was awake"); send({ doing = "approval" }); run(302000); eq(doing().act, "asleep", "nodded off")
send({ doing = "edit" }); run(300); eq(sleepy(), "start", "startled"); eq(doing().cap, nil, "no cap"); run(1500); eq(sleepy(), "heavy", "sleepy"); send({ ended = "done", secs = 400 }); run(500); eq(doing().act, "done", "hooray as ever"); run(10000); eq(st().mood, "idle", "over"); send({ doing = "edit" }); run(300); eq(sleepy(), nil, "fresh again"); send({ gone = true })

-- every scene draws under every sky, on a festival too, and keeps clear of the top edge
SIM.date.hour, SIM.date.min = 1, 1
for i, kind in ipairs({ "clear", "partly", "fog", "rain", "storm" }) do
  for j, o in ipairs({ { mood = "working", act = "wake", tool = "read" }, { mood = "working", act = "work", tool = "pen" }, { mood = "working", act = "work", tool = "web" }, { mood = "working", act = "work", tool = "term" }, { mood = "thinking", act = "work" }, { mood = "background", act = "work" }, { mood = "compact", act = "work" },
    { mood = "done" }, { mood = "sleeping", act = "doze" }, { mood = "sleeping", act = "sit" }, { mood = "sleeping", act = "down" }, { mood = "waiting", act = "knock" }, { mood = "waiting", waited = 61 } }) do
    show({ kind = kind, mood = o.mood, act = o.act, tool = o.tool, waited = o.waited, plan = { j, 14 }, turn = j * 40, team = j % 4, festival = ({ "halloween", "christmas", false })[(i + j) % 3 + 1] }); run(600)
    for _ = 1, 24 do run(400); if o.mood ~= "background" then edge(kind .. " " .. o.mood .. " " .. (o.act or "") .. " " .. (o.tool or "")) end end
    st()
  end
end
io.write("ok ", n, " sleepy checks\n")
