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

-- every word for what an agent does, and one from the future, in English and Chinese
for _, q in ipairs({ { "thinking", "thinking", "Thinking", "思考中" }, { "waiting_model", "thinking", "Model...", "等模型" }, { "waiting_background", "background", "Background", "等后台" }, { "compacting", "compact", "Compacting", "整理记忆" },
  { "approval", "waiting", "Needs OK", "等你确认" }, { "question", "waiting", "Question", "有问题问你" }, { "read", "working", "Reading", "翻代码", "read" }, { "search", "working", "Reading", "翻代码", "read" }, { "execute", "working", "Running", "跑命令", "term" },
  { "fetch", "working", "Browsing", "查网页", "web" }, { "edit", "working", "Editing", "改代码", "pen" }, { "writing", "working", "Writing", "写东西", "pen" }, { "working", "working", "Working", "干活中", "term" }, { "juggling", "working", "Working", "干活中", "term" } }) do
  eq(send({ doing = q[1], p = "shop" }).ok, true, q[1]); run(5000)
  local s = st(); eq(s.mood, q[2], q[1]); eq(s.sessions[1].label, q[3], q[1] .. " en"); if q[5] then eq(s.doing.tool, q[5], q[1]) end
  SIM.json("POST", "/api/config", { lang = "zh" }); eq(st().sessions[1].label, q[4], q[1] .. " zh")
  SIM.json("POST", "/api/config", { lang = "en" })
end
eq(st().today.prompts, 1, "all of it one turn")
-- compacting has a scene of its own: at once, whatever tool he was at, and the wall, the cups and the crew stay
send({ doing = "read", secs = 130, plan = { 3, 7 }, team = 2 }); run(1500); eq(doing().tool, "read", "reading")
send({ doing = "compacting", secs = 132, plan = { 3, 7 }, team = 2 }); run(400); eq(doing().act, "compact", "compacting"); eq(doing().tool, nil, "the book is gone at once")
for _ = 1, 20 do run(1000); eq(doing().act, "compact", "as long as it takes"); eq(doing().bricks, 3, "the wall stays"); eq(doing().cups, 1, "so do the cups"); eq(doing().crew, 2, "and the crew") end
send({ doing = "thinking", secs = 160, plan = { 3, 7 }, team = 2 }); run(400); eq(st().mood, "thinking", "back to work")
send({ doing = "thinking" }); run(1500)
-- waiting for the background: the hourglass and the coffee take turns, and one lasts as long as the wait
local before
for i = 1, 4 do
  send({ doing = "waiting_background", secs = 130, plan = { 3, 7 }, team = 1 }); run(400)
  local act = doing().act; eq(act == "hourglass" or act == "coffee", true, "a scene of its own"); eq(act ~= before, true, "not the same twice in a row"); before = act
  for _ = 1, 25 do run(1000); if _ % 5 == 0 then send({ doing = "waiting_background", secs = 130 + _, plan = { 3, 7 }, team = 1 }) end; eq(doing().act, act, "no change halfway"); eq(doing().bricks, 3, "the wall stays"); eq(doing().crew, 1, "and the crew") end
  send({ doing = "thinking" }); run(1500); eq(st().mood, "thinking", "back to work")
end
for _, name in ipairs({ "coffee", "hourglass", "coffee" }) do show({ kind = "clear", mood = "background", act = name }); run(400); eq(doing().act, name, "preview"); eq(doing().tool, nil, "is no tool") end
-- thinking: another way for each prompt, all three in turn, and the same one all through the turn
for _, name in ipairs({ "thinking", "bulb", "spark" }) do show({ kind = "clear", mood = "thinking", act = name }); run(400); eq(doing().act, name, "preview"); eq(doing().tool, nil, "is no tool") end
show({ kind = "clear", mood = "thinking" }); run(400); eq(doing().act, "thinking", "the bubble unless told otherwise")
SIM.json("POST", "/api/show", { preview = false }); run(500)
local seen, kinds = {}, 0
for i = 1, 6 do
  send({ ended = "done", secs = 5 }); run(500); send({ doing = "thinking" }); run(400)
  local act = doing().act
  if i <= 3 then eq(seen[act], nil, "a new one"); seen[act] = i; kinds = kinds + 1 else eq(seen[act], i - 3, "round again") end
  send({ doing = "read" }); run(5000); eq(doing().tool, "read", "a tool in between"); send({ doing = "waiting_model" }); run(5000); eq(doing().act, act, "the same again")
end
eq(kinds, 3, "three ways to think")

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
do
  local was
  for i = 1, 4 do send({ doing = "approval", secs = 60 }); run(1000); local act = doing().act; eq(act == "waiting" or act == "knock", true, act); eq(act ~= was, true, "waves and knocks by turns"); run(3000); eq(doing().act, act, "one way all along"); was = act; send({ doing = "edit", secs = 60 }); run(500) end
end
send({ doing = "approval", secs = 60 }); run(1000); eq(doing().cups, nil, "the cups are gone")
run(60000); eq(doing().act, "watch", "sits down"); run(230000); eq(doing().act, "watch", "for a while"); run(12000); eq(doing().act, "asleep", "nods off"); assert(SIM.led[1] ~= 0, "LED goes on")
send({ doing = "approval", secs = 400 }); run(500); eq(doing().act, "asleep", "the same request again"); send({ doing = "edit", secs = 410 }); run(500); eq(doing().act, "working", "awake"); eq(table.concat(SIM.led, ","), "0,60,5", "LED restored")

-- how it ends depends on how long it took
for _, q in ipairs({ { 20, "nod", 4 }, { 59, "nod", 4 }, { 60, "done", 8 }, { 1199, "done", 8 }, { 1200, "beat", 13 } }) do
  send({ doing = "edit", secs = q[1] }); run(500); local before = st().today.done
  send({ ended = "done", secs = q[1] }); run(500); eq(doing().act, q[2], q[1] .. " s"); eq(st().mood, "done", "mood"); eq(st().today.done, before + 1, "counted")
  run(q[3] * 1000 - 1000); eq(doing().act, q[2], "still"); run(2500); eq(st().mood, "idle", "over")
end
send({ doing = "edit", secs = 90 }); run(500); send({ ended = "cancelled", secs = 90 }); run(500); eq(doing().act, "cancelled", "called off"); eq(st().sessions[1].label, "Cancelled", "label"); run(5500); eq(st().mood, "idle", "gone")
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

-- everything draws under every sky and leaves the top edge alone, but for the snow, the confetti and the pot that pours the coffee
local OVER = { { mood = "working", tool = "pen" }, { mood = "working", tool = "web" }, { mood = "working", tool = "term" }, { mood = "thinking" }, { mood = "waiting", act = "knock" }, { mood = "waiting", waited = 61 }, { mood = "waiting", waited = 301 }, { mood = "done", took = 9 }, { mood = "done", took = 1500 }, { mood = "cancelled" },
  { mood = "compact" }, { mood = "background", act = "hourglass" }, { mood = "background", act = "coffee" }, { mood = "thinking", act = "bulb" }, { mood = "thinking", act = "spark" } }
for i, kind in ipairs({ "clear", "partly", "fog", "rain", "storm", "snow" }) do
  for j, o in ipairs(OVER) do
    show({ kind = kind, hour = (i * 5 + j * 7) % 24, mood = o.mood, tool = o.tool, act = o.act, waited = o.waited, took = o.took, plan = { j, 4 + j * 3 }, turn = j * 250, team = j % 4, festival = ({ "halloween", "christmas", "spring", false })[(i + j) % 4 + 1] })
    for _ = 1, 8 do run(700); local f = SIM.frame; n = n + 1; if kind ~= "snow" and o.mood ~= "done" and o.act ~= "coffee" then for x = 1, 640, 2 do if f:sub(x, x + 1) ~= "\0\0" then error("touches the top edge: " .. kind .. " " .. o.mood .. " " .. (o.act or o.tool or "")) end end end end
    st()
  end
end

-- long Chinese session title (>48 bytes, <=96 bytes) is preserved and scrolls cleanly without clipping bleed
local function band(f, y0, y1, x0, x1)
  local o = {}
  for y = y0, y1 do o[#o + 1] = f:sub((y * 320 + x0) * 2 + 1, (y * 320 + x1) * 2) end
  return table.concat(o)
end
local function blank(f, y0, y1, x0, x1, what)
  n = n + 1
  local s = band(f, y0, y1, x0, x1)
  if s ~= string.rep("\0", #s) then error("bleed in " .. what) end
end
local title = "这是一个很长的中文会话标题用来测试跑马灯滚动效果"
eq(#title > 48 and #title <= 96, true, "title length")
eq(send({ s = "long", p = title, doing = "edit" }).ok, true, "long title status")
eq(st().sessions[1].project, title, "long title preserved")
-- Home page marquee (y = 208..231): label "Editing" at [26, 102), gap [102, 114), marquee [114, 294)
eq(SIM.json("POST", "/api/show", { page = 1, preview = { kind = "clear", hour = 14, festival = false, seconds = 60 } }).ok, true, "home clear")
run(500); local h0 = SIM.frame
local h0_lbl, h0_box = band(h0, 208, 231, 26, 102), band(h0, 208, 231, 114, 294)
blank(h0, 208, 231, 0, 26, "home left margin"); blank(h0, 208, 231, 102, 114, "home label gap"); blank(h0, 208, 231, 294, 320, "home right margin")
run(3000); local h1 = SIM.frame
local h1_lbl, h1_box = band(h1, 208, 231, 26, 102), band(h1, 208, 231, 114, 294)
blank(h1, 208, 231, 0, 26, "home left margin t+3"); blank(h1, 208, 231, 102, 114, "home label gap t+3"); blank(h1, 208, 231, 294, 320, "home right margin t+3")
eq(h0_lbl, h1_lbl, "home label untouched"); eq(h0_box ~= h1_box, true, "home marquee scrolls")
-- Claude sessions list page marquee (row 1 y = 28..51): dot [26, 38), gap [38, 48), marquee [48, 208), gap [208, 220), label [220, 296)
eq(SIM.json("POST", "/api/show", { page = 2 }).ok, true, "sessions page")
run(500); local c0 = SIM.frame
local c0_lbl, c0_box = band(c0, 28, 51, 220, 296), band(c0, 28, 51, 48, 208)
blank(c0, 28, 51, 38, 48, "sessions left gap"); blank(c0, 28, 51, 208, 220, "sessions right gap"); blank(c0, 28, 51, 296, 320, "sessions right margin")
run(3000); local c1 = SIM.frame
local c1_lbl, c1_box = band(c1, 28, 51, 220, 296), band(c1, 28, 51, 48, 208)
blank(c1, 28, 51, 38, 48, "sessions left gap t+3"); blank(c1, 28, 51, 208, 220, "sessions right gap t+3"); blank(c1, 28, 51, 296, 320, "sessions right margin t+3")
eq(c0_lbl, c1_lbl, "sessions label untouched"); eq(c0_box ~= c1_box, true, "sessions marquee scrolls")
send({ s = "long", gone = true })

-- a long name starts from its beginning whenever it comes into view, whatever the time; HEAD is how its first 6 characters look
local function page(p) eq(SIM.json("POST", "/api/show", { page = p, preview = { kind = "clear", hour = 14, festival = false, seconds = 600 } }).ok, true, "page " .. p); run(300) end
local function list_box() return band(SIM.frame, 28, 51, 48, 192) end
local function home_box(x) x = x or 114; return band(SIM.frame, 208, 231, x, x + 144) end
send({ s = "short", p = "这是一个很长", doing = "edit" }); page(2); local HEAD = list_box(); send({ s = "short", gone = true })
page(1)
for i = 1, 6 do
  run(1850 * i); send({ s = "at" .. i, p = title, doing = "edit" }); run(300)
  eq(home_box() == HEAD, true, "starts from the beginning, arrival " .. i); send({ s = "at" .. i, gone = true })
end
send({ s = "roll", p = title, doing = "edit" }); run(4000); eq(home_box() == HEAD, false, "has scrolled")
page(2); eq(list_box() == HEAD, true, "again on the sessions page"); run(4000); eq(list_box() == HEAD, false, "has scrolled there")
page(1); eq(home_box() == HEAD, true, "again back home"); run(4000)
send({ s = "roll", p = title, doing = "read" }); run(300); eq(home_box(120) == HEAD, false, "goes on when only the label changes")
send({ s = "roll", p = title .. "二", doing = "read" }); run(300); eq(home_box(120) == HEAD, true, "again with a new name"); run(4000)
send({ s = "roll", doing = "approval" }); run(3000); send({ s = "roll", doing = "edit" }); run(300); eq(home_box() == HEAD, true, "again after an alert")
-- past 96 bytes a name is cut at a whole character and says so
for _, q in ipairs({ { ("字"):rep(32), ("字"):rep(32) }, { ("字"):rep(33), ("字"):rep(31) .. "…" }, { "a" .. ("字"):rep(40), "a" .. ("字"):rep(30) .. "…" }, { ("x"):rep(97), ("x"):rep(93) .. "…" } }) do
  send({ s = "roll", p = q[1], doing = "edit" }); eq(st().sessions[1].project, q[2], "cut name"); eq(#q[2] <= 96, true, "fits")
end
send({ s = "roll", gone = true })
-- an error has its ten seconds, then a small cross in the corner, whatever the others do, until its session goes on or is forgotten
SIM.json("POST", "/api/show", { page = 1, preview = false })
local function cross() local function at(x) local i = (15 * 320 + x) * 2 + 1; return SIM.frame:sub(i, i + 1) end; return at(281) ~= "\0\0" and at(281) == at(293) and at(287) == "\0\0" end
send({ s = "e", ended = "error" }); run(500); eq(st().mood, "error", "error"); eq(cross(), false, "not while it is on"); run(10000); eq(st().mood ~= "error", true, "had its moment"); eq(cross(), true, "leaves a cross")
send({ s = "f", doing = "edit" }); run(500); eq(st().mood, "working", "another one is at work"); eq(cross(), true, "and the cross stays"); send({ s = "f", gone = true })
run(240000); eq(cross(), true, "after minutes"); send({ s = "e", doing = "edit" }); run(500); eq(cross(), false, "goes on"); eq(st().mood, "working", "goes on"); send({ s = "e", gone = true })
-- one that finishes while another is at work gets a nod, however long it took, and the other one's bricks and cups stay
send({ s = "e", p = "one", doing = "edit", secs = 400, plan = { 2, 5 } }); send({ s = "f", p = "two", doing = "edit", secs = 1500, plan = { 1, 9 } }); run(25000); send({ s = "e", doing = "edit", secs = 425, plan = { 2, 5 } }); run(21000)
send({ s = "e", doing = "edit", secs = 446, plan = { 2, 5 } }); send({ s = "f", ended = "done", secs = 1546 }); run(1500)
eq(st().mood, "done", "shown at once"); eq(doing().act, "nod", "only a nod"); eq(doing().bricks, 2, "bricks stay"); eq(doing().cups, 2, "cups stay"); run(4000); eq(st().mood, "working", "back to work"); eq(doing().bricks, 2, "the same wall")
send({ s = "e", ended = "done", secs = 451 }); run(500); eq(doing().act, "done", "the last one gets the party"); send({ s = "e", doing = "edit" }); run(500)
send({ s = "f", doing = "edit" }); send({ s = "g", doing = "question" }); run(500); send({ s = "f", ended = "done", secs = 90 }); run(500); eq(st().mood, "waiting", "waiting for you comes first"); for _, x in ipairs({ "e", "f", "g" }) do send({ s = x, gone = true }) end
do                                                         -- hours pass without a frame drawn
  local real, t = millis, 0; millis = function() return t end
  local c = dofile("/sd/apps/clawd-cubic/claude.lua")(SIM.utf8)
  c.status({ s = "e", ended = "error" }); eq(c.failed(), false, "fresh"); t = 14400000; c.tick(1); eq(c.failed(), true, "four hours"); t = t + 1; c.tick(1); eq(c.failed(), false, "forgotten"); eq(#c.list(), 0, "forgotten")
  millis = real
end
io.write("ok ", n, " status checks\n")
