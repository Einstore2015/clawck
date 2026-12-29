local n = 0
do -- u8 against the real library
  local u8 = dofile("/sd/apps/clawd-cubic/u8.lua")
  for _, s in ipairs({ "", "abc", "中文a°", "\u{1F600}x", "\xff", "\xe4\xb8", "a\xc0\x80", "\xed\xa0\x80", "\xf4\x90\x80\x80" }) do
    assert(u8.len(s) == (SIM.utf8.len(s) or nil), "u8.len " .. s)
  end
  assert(u8.head("中文abc", 3) == "中文a" and u8.head("中", 9) == "中")
end
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
-- settings saved by an older version, when there were several looks
file.putcontents("/sd/apps/clawd-cubic/data.json", '{"cfg":{"city":"北京","look":"scene","home_after":45}}')
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(1000)
local function st() return SIM.ok() end
local function post(p, b) return SIM.json("POST", p, b) end
eq(st().config.look, nil, "old look setting dropped"); eq(st().config.home_after, nil, "and the one for pages"); eq(st().config.lang, "en", "default lang"); eq(st().config.city, "北京", "the rest is kept"); eq(#SIM.req("GET", "/api/shot").body, 512 + 76800, "shot size"); eq(st().mood, "idle", "starts idle"); eq(st().weather.ok, true, "weather loaded"); eq(st().weather.kind, "clear", "kind")
-- previews must work with no Claude session at all
for _, m in ipairs({ "thinking", "working", "waiting", "done", "error" }) do post("/api/show", { preview = { mood = m } }); SIM.run(900); st() end
post("/api/show", { preview = false }); SIM.run(400)
-- state machine
local function ev(e, t, k, ms) SIM.ev("s1", "proj", e, t, k); SIM.run(ms or 400); return st() end
eq(ev("SessionStart").sessions[1].state, "idle", "start")
eq(ev("UserPromptSubmit").mood, "thinking", "prompt")
eq(ev("PreToolUse", "Bash").mood, "working", "tool")
eq(ev("PostToolUse", "Bash").mood, "thinking", "after tool")
eq(ev("PreToolUse", "AskUserQuestion").sessions[1].label, "Question", "question")
post("/api/config", { lang = "zh" }); eq(st().sessions[1].label, "有问题问你", "question zh")
post("/api/config", { lang = "fr" }); eq(st().config.lang, "zh", "invalid lang ignored")
post("/api/config", { lang = "en" }); eq(st().sessions[1].label, "Question", "question en")
eq(ev("PostToolUse", "AskUserQuestion").mood, "thinking", "answered")
SIM.ev("s2", "other", "UserPromptSubmit")
eq(ev("PermissionRequest", "Bash").mood, "waiting", "permission wins over other sessions")
assert(SIM.led[1] ~= 0, "LED pulses"); eq(ev("PostToolUse", "Bash").mood, "thinking", "granted")
eq(table.concat(SIM.led, ","), "0,60,5", "LED restored")
eq(ev("Notification", nil, "idle_prompt").mood, "thinking", "idle_prompt ignored")
SIM.ev("s2", nil, "SessionEnd")
eq(ev("Stop").mood, "done", "stop"); eq(st().today.done, 1, "count")
SIM.run(10000); eq(st().mood, "idle", "party ends"); SIM.run(90000); eq(st().sessions[1].state, "idle", "done decays")
eq(ev("StopFailure").mood, "error", "failure")
-- out-of-order delivery
post("/api/event", { s = "o", e = "PreToolUse", t = "Bash", n = 0x3FFFF000 }); post("/api/event", { s = "o", e = "PostToolUse", t = "Bash", n = 0x3FFFF800 })
post("/api/event", { s = "o", e = "PreToolUse", t = "Bash", n = 0x3FFFF400 })
for _, s in ipairs(st().sessions) do if s.project == "" then eq(s.state, "thinking", "late event dropped") end end
post("/api/event", { s = "o", e = "Stop", n = 12 }); local seen; for _, s in ipairs(st().sessions) do if s.project == "" then seen = s.state end end
eq(seen, "done", "counter wrap accepted")
-- hostile input
for _, b in ipairs({ "", "nope", "[1", '{"e":5}', '{"e":"Stop"}', "\255\254" }) do eq(post("/api/event", b).ok, false, "rejects " .. b) end
eq(post("/api/event", { s = "u", e = "SessionStart", p = "\xff\xfe坏" }).ok, true, "bad utf8 name survives")
for i = 1, 30 do SIM.ev("many" .. i, "p" .. i, "UserPromptSubmit") end
assert(#st().sessions <= 12, "session cap"); SIM.run(500); st()
-- what the web page shows of sessions and weather
post("/api/status", { s = "w", p = "web", doing = "edit", secs = 125, plan = { 3, 8 }, team = 2 }); local web; for _, s in ipairs(st().sessions) do if s.project == "web" then web = s end end
eq(web.turn, 125, "how long the turn runs"); eq(web.plan[1] .. "/" .. web.plan[2], "3/8", "plan"); eq(web.team, 2, "sub-agents"); post("/api/status", { s = "w", gone = true })
local w = st().weather; eq(w.missing, false, "weather is there"); eq(w.feels, -6, "feels"); eq(w.humid, 31, "humidity"); eq(w.wind, 9, "wind"); eq(#w.days, 3, "three days"); eq(w.days[2].kind, "snow", "tomorrow"); eq(w.days[2].lo .. "~" .. w.days[2].hi, "-8~1", "its range"); eq(w.days[2].pop, 65, "its chance of rain")
-- todos
eq(post("/api/todos", { todos = { { text = "  甲 " }, { text = "" }, { text = ("长"):rep(90) }, { text = "丙", done = true }, 5 } }).ok, true, "save todos")
local t = st().todos; eq(#t, 3, "blank and junk dropped"); eq(t[1].text, "甲", "trim"); eq(SIM.utf8.len(t[2].text), 60, "length cap")
eq(post("/api/todos", { todos = "x" }).ok, false, "todos type")
eq(post("/api/config", { city = "上海", led = false, lang = "zh" }).ok, true, "config")
SIM.run(9000); eq(st().city, "上海", "city"); eq(st().config.lang, "zh", "lang")
local again = loadfile and assert(loadfile(arg[2] .. "/store.lua"))()("/sd/apps/clawd-cubic", dofile("/sd/apps/clawd-cubic/u8.lua"))
eq(#again.todos, 3, "todos persisted"); eq(again.cfg.led, false, "config persisted"); eq(again.cfg.lang, "zh", "lang persisted")
post("/api/config", { lang = "en" })
eq(post("/api/todos", { todos = {} }).ok, true, "clear todos"); eq(#st().todos, 0, "cleared")
-- offline weather, every weather kind and hour draws
SIM.wx.offline = true; post("/api/config", { city = "Nowhere" }); SIM.run(2000); assert(st().weather.error, "offline reported")
for _, k in ipairs({ "clear", "partly", "cloudy", "fog", "drizzle", "rain", "storm", "snow" }) do
  for h = 0, 23, 3 do post("/api/show", { preview = { hour = h, kind = k, mood = ({ "idle", "working", "sleeping", "error" })[h % 4 + 1] } }); SIM.run(200); st() end
end
for _, code in ipairs({ "en", "zh" }) do post("/api/config", { lang = code }); SIM.run(19000); st() end      -- every line under the clock
post("/api/config", { lang = "en" })
for _, look in ipairs({ "scene", "holo", "flat", "nope" }) do eq(post("/api/config", { look = look }).ok, true, "old setting ignored"); eq(st().config.look, nil, "and not kept") end
-- every weather, hour and mood draws, and stays mostly black
for i, k in ipairs({ "clear", "partly", "cloudy", "fog", "drizzle", "rain", "storm", "snow" }) do
  for j, m in ipairs({ "idle", "thinking", "working", "waiting", "done", "error", "sleeping" }) do
    post("/api/show", { preview = { hour = (i * 7 + j * 5) % 24, kind = k, mood = m } }); SIM.imu(nil, (j - 4) * 12); SIM.run(700); st()
    local shot, lit = SIM.req("GET", "/api/shot").body, 0
    eq(#shot, 512 + 76800, "shot size")
    for p = 513, #shot, 97 do if shot:byte(p) ~= 0 then lit = lit + 1 end end
    lit = lit * 97 / 76800; assert(lit > 0.05 and lit < 0.45, k .. "/" .. m .. " lit share " .. lit)
    for x = 0, 319 do if shot:byte(513 + x) ~= 0 and k ~= "snow" and m ~= "done" then error("touches the top edge: " .. k .. "/" .. m) end end
  end
end
-- no weather: the lost world, in every mood, and back once there is an answer
do
  local W = dofile("/sd/apps/clawd-cubic/weather.lua")
  eq(W.missing(), false, "still asking"); SIM.run(9000); eq(W.missing(), true, "asked long enough")
  post("/api/show", { preview = false }); SIM.run(1000)
  local function lit() local s, n = SIM.req("GET", "/api/shot").body, 0; for p = 513, #s, 97 do if s:byte(p) ~= 0 then n = n + 1 end end return n * 97 / 76800 end
  for _, m in ipairs({ "idle", "thinking", "working", "waiting", "done", "error", "sleeping" }) do
    for _, h in ipairs({ 3, 12, 22 }) do post("/api/show", { preview = { lost = true, mood = m, hour = h } }); SIM.run(700); st(); local l = lit(); assert(l > 0.05 and l < 0.45, "lost/" .. m .. " " .. l) end
  end
  post("/api/show", { preview = { lost = true, mood = "idle", hour = 12, seconds = 200 } }); for _ = 1, 100 do SIM.run(500); st() end
  post("/api/show", { preview = false }); SIM.run(600); st()
  -- a real city, then none: he moves to the made-up place at once, and it is looked up once an hour, not every minute
  SIM.wx.offline = false; post("/api/config", { city = "上海", lang = "en" }); SIM.run(3000); eq(st().weather.ok, true, "cjk city in en")
  post("/api/config", { city = "Beijing", lang = "en" }); SIM.run(3000); eq(st().weather.ok, true, "real city"); eq(st().weather.city, "Beijing", "en city")
  local get, asked = http.get, 0; http.get = function(...) asked = asked + 1; return get(...) end
  post("/api/config", { city = "" }); SIM.run(3000); eq(st().city, "Mushroom Kingdom", "default city en"); eq(st().weather.ok, false, "no weather there"); eq(st().weather.missing, true, "and the web page knows"); eq(st().weather.error, "City not found: Mushroom Kingdom", "says why en")
  SIM.run(1800000); eq(asked, 1, "no nagging"); SIM.run(1900000); eq(asked, 2, "hourly"); st()
  post("/api/config", { lang = "zh" }); SIM.run(3000); eq(st().city, "蘑菇王国", "default city zh"); eq(st().weather.ok, false, "no weather zh"); eq(st().weather.error, "找不到城市 蘑菇王国", "says why zh")
  http.get = get; post("/api/config", { city = "北京", lang = "zh" }); SIM.run(3000); eq(st().weather.ok, true, "and back"); eq(st().weather.city, "北京", "zh city")
end
SIM.key(key.HOME, key.SHORT, 0); eq(SIM.exited, true, "HOME exits"); assert(next(SIM.routes) == nil, "routes released")
io.write("ok ", n, " checks\n")
