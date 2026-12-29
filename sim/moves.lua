-- Between stories: resting poses, the hop at the minute, and one scene per kind of tool. hours.lua: how often the pose changes.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
local SKY = os.getenv("KIND")                              -- wind, hot: only the poses, under that sky. Neither can be previewed, so the forecast has to say so
if SKY == "wind" then SIM.wx = { temp = 20, code = 0, wind = 45 } elseif SKY == "hot" then SIM.wx = { temp = 38, code = 0 } else SKY = nil end
SIM.date = { hour = 14, min = 1 }
-- Only what is asked for: no story by chance, and a clock that skips the hour, which he would strike.
local load = dofile
dofile = function(p)
  if not p:find("skits.lua", 1, true) then return load(p) end
  return function(K) local acts, timed = load(p)(K); for _, s in ipairs(acts) do s.when = function() return false end end return acts, timed end
end
dofile("/sd/apps/clawd-cubic/main.lua")
local function run(ms) for _ = 1, ms // 50 do SIM.run(50); SIM.date.min = millis() // 60000 % 59 + 1 end end      -- a clock whose minutes turn
run(1000)
local function st() return SIM.ok() end
local function post(p, b) return SIM.json("POST", p, b) end
local function show(kind, name, more) local p = { hour = kind == "night" and 21 or 12, kind = (kind == "night" or kind == SKY) and "clear" or kind, mood = "idle", skit = name, seconds = 80000 }; for k, v in pairs(more or {}) do p[k] = v end; return post("/api/show", { page = 1, preview = p }) end
local function till(sec) while time.getlocal().sec ~= sec do run(50) end end
local moves = SIM.acts("moves")

-- each pose under each sky: there where it fits, on his feet where it doesn't
for _, m in ipairs(moves.rest) do
  for _, kind in ipairs(SKY and { SKY } or { "clear", "partly", "cloudy", "fog", "night", "rain", "drizzle", "snow", "storm" }) do
    eq(show(kind, m.name).ok, true, m.name); run(2500); eq(st().doing.rest, m.skies[kind] and m.name or "stand", m.name .. " / " .. kind)
  end
end
if SKY then                                               -- an interruption, the minute, work, and back to the pose
  for _, m in ipairs(moves.rest) do if m.skies[SKY] and m.pose then
    show(SKY, m.name); run(1000); post("/api/show", { pet = true }); run(6000); eq(st().doing.rest, m.name, "after petting")
    till(57); till(3); run(3000); eq(st().doing.rest, m.name, "after the minute")
    show(SKY, nil, { mood = "working" }); run(3000); show(SKY); run(3000); eq(st().doing.rest, m.name, "after work")
  end end
  io.write("ok ", n, " move checks ", SKY, "\n"); return
end
show("rain", "huddle"); run(1000); show("snow"); run(500); eq(st().doing.rest, "stand", "each has its own way to crouch")
show("partly", "belly"); run(1000); show("rain"); run(500); eq(st().doing.rest, "stand", "up when it starts to rain")
-- petting, tilting, a story and work come first; he goes back to his pose afterwards
show("partly", "flop"); run(1000); post("/api/show", { pet = true }); run(6000); eq(st().doing.rest, "flop", "after petting")
for _ = 1, 30 do SIM.imu(nil, 30) end; run(3000); st(); for _ = 1, 40 do SIM.imu(nil, 0) end; run(9000); eq(st().doing.rest, "flop", "after a tilt")
show("partly", "box"); run(1000); eq(st().skit, "box", "a story over a pose"); run(9000); eq(st().skit, nil, "story over"); eq(st().doing.rest, "flop", "after a story")
show("partly", nil, { mood = "working" }); run(3000); show("partly"); run(3000); eq(st().doing.rest, "flop", "after work")
-- hops: a preview waits for the minute, is used once, and only under a sky where it fits
for _, q in ipairs({ { "late", "clear", "late" }, { "spin", "night", "spin" }, { "flip", "partly", "flip" }, { "stumble", "clear", "stumble" }, { "float", "night", "float" }, { "lazy", "rain", "lazy" }, { "splash", "rain", "splash" }, { "skid", "snow", "skid" }, { "late", "rain", "hop" } }) do
  till(20); show(q[2], "sit"); show(q[2], q[1]); till(58); eq(st().doing.hop, nil, "not before the minute"); eq(st().skit, nil, "no story near the minute")
  till(59); run(300); eq(st().doing.hop, q[3], q[1] .. " / " .. q[2]); till(6); eq(st().doing.hop, nil, "down again"); eq(st().doing.rest, "sit", "and seated")
end
till(20); show("partly", "belly"); show("partly", "lazy"); till(1); eq(st().doing.hop, "lazy", "too lazy"); eq(st().doing.rest, "belly", "even to get up"); till(6)
till(40); show("clear", "late"); till(59); run(1500); post("/api/show", { page = 2 }); run(8000); post("/api/show", { page = 1 }); run(100); eq(st().doing.hop, nil, "another page drops the hop")
till(40); show("clear", "late"); till(59); run(1300); show("clear", nil, { mood = "thinking" }); run(300); eq(st().doing.hop, nil, "so does work"); show("clear"); run(500)
for _, m in ipairs({ "storm", "snow", "fog" }) do show(m); for _ = 1, 3 do till(58); till(2); st() end end

-- tools, from real events
post("/api/show", { preview = false }); run(500)
local function ev(e, t) SIM.ev("s", "proj", e, t) end
local function tool() return st().doing.tool end
ev("UserPromptSubmit"); run(500); eq(tool(), nil, "just thinking")
ev("PreToolUse", "Read"); run(50); ev("PostToolUse", "Read"); run(400); eq(st().mood, "thinking", "read in a blink"); eq(tool(), "read", "the book stays"); run(3000); eq(tool(), "read", "for a while"); run(1500); eq(tool(), nil, "then he puts it down")
ev("PreToolUse", "Grep"); run(50); ev("PostToolUse", "Grep"); run(1000); ev("PreToolUse", "Bash"); run(500); eq(tool(), "read", "no juggling"); run(3000); eq(tool(), "term", "then the next one")
run(60000); eq(tool(), "term", "as long as it runs"); ev("PostToolUse", "Bash"); run(300); eq(tool(), nil, "and stops with it")
for t, icon in pairs({ Edit = "pen", WebSearch = "web", Agent = "team" }) do ev("PreToolUse", t); run(5000); eq(tool(), icon, t); till(58); till(3); st(); ev("PostToolUse", t); run(300) end
ev("PreToolUse", "AskUserQuestion"); run(400); eq(st().mood, "waiting", "a question"); eq(tool(), nil, "is no tool"); ev("PostToolUse", "AskUserQuestion"); run(400); eq(tool(), nil, "nor once answered")
ev("PreToolUse", "Bash"); run(400); ev("Stop"); run(400); eq(tool(), nil, "done")
SIM.run(200000)
for _, icon in ipairs({ "read", "term", "web", "pen", "team", "nonsense" }) do for _, k in ipairs({ "clear", "rain", "snow" }) do show(k, nil, { mood = "working", tool = icon }); run(1000); eq(tool(), icon, "preview"); show(k); run(300) end end
-- every kind of tool has a scene of its own; without one he would sit at the laptop and nobody would notice
local claude = dofile("/sd/apps/clawd-cubic/claude.lua")(SIM.utf8)
local function scene(icon, from) eq(moves.work[icon] ~= nil, true, "a scene for " .. icon .. ", from " .. from) end
for t, icon in pairs(claude.TOOL_ICON) do scene(icon, t) end
for d, v in pairs(claude.DOING) do if v[2] then scene(v[2], d) end end
io.write("ok ", n, " move checks\n")
