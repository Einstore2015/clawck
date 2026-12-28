-- Timed acts on the running app: through the hours of a day, at 11:11, from bed and into it, and when something else comes first.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
local off, wday = 0, 5                                    -- minutes between the clock on the wall and millis(); a Thursday
local function set() local m = (millis() // 60000 + off) % 1440; SIM.date = { hour = m // 60, min = m % 60, mon = 5, day = 9, wday = wday } end
local function run(ms) for _ = 1, ms // 50 do SIM.run(50); set() end end
local function sec() return millis() // 1000 % 60 end
local function clock(h, m, s) while sec() ~= s do SIM.run(50) end; off = h * 60 + m - millis() // 60000; set(); SIM.run(50); set() end
sleep(5300)                                               -- so that no 12-second round of the lost world begins with the minute
set(); dofile("/sd/apps/clawd-cubic/main.lua"); run(1000)
local function st() return SIM.ok() end
local function show(p) p.seconds = 80000; return SIM.json("POST", "/api/show", { page = 1, preview = p }).ok end
-- The timed acts from here on, as { name, second it started }. Stories may turn up by chance as well.
local NAMES, TIMED = { "chime", "twin", "bedtime", "lunch", "offwork", "wakeup", "platform" }, {}
for _, name in ipairs(NAMES) do TIMED[name] = true end
local function watch(secs)
  local l, was = {}, nil
  for _ = 1, secs * 4 do
    run(250); local s = st().skit
    if s ~= was and TIMED[s] then l[#l + 1] = { s, sec() } end; was = s
  end
  return l
end
local function ev(e, t) SIM.ev("s", "proj", e, t) end

show({ kind = "clear" })
for h = 0, 23 do
  clock((h + 23) % 24, 59, 57); local l = watch(30); local due = h == 7 and "wakeup" or h == 12 and "lunch" or h == 18 and "offwork" or h >= 8 and h <= 22 and "chime"
  eq(#l, due and 1 or 0, "timed acts at " .. h .. ":00"); if due then eq(l[1][1], due, "at " .. h); assert(l[1][2] <= 4, "late at " .. h .. ": " .. l[1][2]) end
end
for _, day in ipairs({ 7, 1 }) do                         -- the weekend has lunch, but no workday to end
  wday = day; clock(11, 59, 57); eq(watch(12)[1][1], "lunch", "lunch on day " .. day); clock(17, 59, 57); local l = watch(80); eq(#l == 1 and l[1][1], "chime", "18:00 on day " .. day)
end
wday = 5
for _, sky in ipairs({ { kind = "rain" }, { kind = "snow" }, { kind = "storm" }, { kind = "clear", lost = true } }) do      -- the lost world does not make it wait for its round to end
  show(sky); clock(14, 59, 57); local l = watch(12); eq(#l == 1 and l[1][1], "chime", "chime under " .. sky.kind); assert(l[1][2] <= 4, "on the dot under " .. sky.kind)
end
show({ kind = "partly", skit = "flop" }); clock(9, 59, 57); eq(watch(12)[1][1], "chime", "from a resting pose"); eq(st().doing.rest, "flop", "and back into it")
for _, q in ipairs({ { 11, 11, "twin" }, { 22, 22, "twin" }, { 9, 45, "platform" }, { 21, 45, "platform" }, { 10, 45 }, { 13, 13 }, { 0, 0 }, { 11, 12 } }) do
  clock(q[1], q[2], 0); off = off - 1; set(); while sec() ~= 57 do run(50) end; local l = watch(14); eq(l[1] and l[1][1], q[3], q[1] .. ":" .. q[2])
end

-- Claude, a hand and other pages come first
show({ kind = "partly" })
clock(14, 59, 50); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); eq(#watch(25), 0, "not while Claude works"); ev("SessionEnd"); local l = watch(15); eq(l[1] and l[1][1], "chime", "but still within the minute")
clock(14, 59, 50); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); watch(75); ev("SessionEnd"); eq(#watch(30), 0, "15:01 is too late")
clock(14, 59, 57); run(5500); eq(st().skit, "chime", "playing"); for _ = 1, 30 do SIM.imu(nil, 40) end; run(300); eq(st().skit, nil, "tilting interrupts"); for _ = 1, 40 do SIM.imu(nil, 0) end; eq(#watch(40), 0, "it does not start over")
SIM.req("POST", "/api/show", { page = 2 }); clock(14, 59, 57); eq(#watch(12), 0, "nor on another page"); SIM.req("POST", "/api/show", { page = 1 })

-- the end of the workday waits for him, ten minutes and no longer, and stays clear of the minute
for _, q in ipairs({ { 17, "offwork" } }) do
  clock(q[1], 59, 50); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); eq(#watch(4 * 60 + 5), 0, q[2] .. " waits"); while sec() ~= 52 do run(50) end; ev("SessionEnd")
  local l = watch(9 * 60); eq(#l == 1 and l[1][1], q[2], "late " .. q[2] .. ", once"); assert(l[1][2] <= 4, q[2] .. " starts with the next minute, not at " .. l[1][2])
  clock(q[1] + 1, 9, 30); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); watch(35); ev("SessionEnd"); eq(#watch(30), 0, q[2] .. " after ten past")
end

-- lunch: twenty minutes of it, hopping with the minute, and all eaten up in the end
local function part() return st().doing.part end
show({ kind = "rain" }); clock(11, 59, 57)
do
  local count, hops, was, over, hops_seen = {}, 0, nil, nil, nil
  for i = 1, 20 * 60 * 5 do
    run(200); local s, m, at = st(), SIM.date.min, sec(); local p = s.doing.part
    if p and p ~= was then count[p] = (count[p] or 0) + 1 end
    if i > 40 and SIM.date.hour == 12 then
      if s.skit then assert(s.skit == "lunch" and not over, "only lunch at 12:" .. m) elseif not over then over = m * 60 + at end
      if p ~= was and p == "stay" then assert(at < 59, was .. " across the minute") end
      if at == 58 then eq(p, m < 19 and "stay" or nil, "clear for the hop at 12:" .. m) elseif at == 59 and s.doing.hop and not hops_seen then hops, hops_seen = hops + 1, true elseif at < 59 then hops_seen = nil end
    end
    was = p
  end
  eq(count.first, 1, "sits down once"); eq(count.last, 1, "wraps up once"); eq(count.again, nil, "in one go"); eq(hops, 19, "a hop every minute")
  local bites = count.bite + count.gulp; assert(bites >= 6 and bites <= 7, "bites: " .. bites); assert(count.gulp == 2, "third bites: " .. count.gulp)
  assert(count.tea and count.daze and count.tea + count.daze + (count.offer or 0) >= 8, "not much going on"); assert(over and over >= 19 * 60 + 50 and over < 19 * 60 + 57, "over at 12:" .. tostring(over)); n = n + 4
end
-- and he comes back to it
clock(12, 5, 5); run(2000); eq(part(), "first", "a late start is a start"); run(8000); eq(part(), "stay", "seated")
local function post(b) return SIM.json("POST", "/api/show", b) end
post({ pet = true }); run(300); eq(st().skit, "lunch", "a pat does not disturb him"); run(3000)
ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); run(500); eq(st().skit, nil, "work does"); run(3000); ev("SessionEnd"); run(350); eq(part(), "again", "back to lunch"); run(1000); eq(part(), "stay", "where he left off")
post({ page = 2 }); run(500); eq(st().skit, nil, "another page"); post({ page = 1 }); run(1500); eq(part(), "stay", "and back")
for _ = 1, 30 do SIM.imu(nil, 40) end; run(500); eq(st().skit, nil, "he slides off"); for _ = 1, 40 do SIM.imu(nil, 0) end; run(6000); eq(part(), "stay", "and climbs back")
clock(12, 19, 20); run(1000); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); run(32000); ev("SessionEnd"); eq(#watch(20), 0, "too late to come back")
clock(12, 7, 10); run(9500); clock(15, 20, 10); run(500); eq(st().skit, nil, "the clock was set")

-- bedtime: nothing else from 22:50, and at 23:00 he sleeps on without a jump
local function top(f) return f:sub(1, 320 * 130 * 2) end
local function moved(a, b) if a == b then return 0 end; local k = 0; for i = 1, #a, 2 do if a:byte(i) ~= b:byte(i) or a:byte(i + 1) ~= b:byte(i + 1) then k = k + 1 end end return k end
for _, kind in ipairs({ "clear", "snow" }) do
  show({ kind = kind }); clock(22, 49, 57); run(5000); eq(part(), "first", "out comes the nightcap"); run(8000)
  while SIM.date.min < 59 or sec() < 47 do run(500); local s = st(); eq(s.skit, "bedtime", "sleepy"); assert(s.doing.part ~= "last" and s.doing.part ~= "first", "in between") end
  run(3000); eq(part(), "last", "off to bed"); eq(st().mood, "idle", "not asleep yet"); while sec() ~= 59 do run(50) end
  local was, left = top(SIM.frame), 8                     -- frames to look at once the night has taken over
  while left > 0 do
    run(50); local f = top(SIM.frame)
    if st().mood == "sleeping" then left = left - 1; local k = moved(was, f); assert(k < 3500, "a jump at 23:00: " .. k); n = n + 1 end      -- a breath is up to 2700 pixels, a jump over 5000
    was = f
  end
  local s = st(); eq(s.mood, "sleeping", "asleep"); eq(s.skit, nil, "the story is over"); eq(s.doing.hop, nil, "no hop"); eq(#watch(70), 0, "good night")
end
-- and at 7:00 the story takes over from the night
show({ kind = "snow" }); clock(6, 59, 50); eq(st().mood, "sleeping", "still asleep"); while sec() ~= 59 do run(50) end
do
  local was, left = top(SIM.frame), 8
  while left > 0 do
    run(50); local f = top(SIM.frame)
    if st().mood == "idle" then left = left - 1; eq(st().skit, "wakeup", "from the first frame"); local k = moved(was, f); assert(k < 3500, "a jump at 7:00: " .. k); n = n + 1 end
    was = f
  end
  run(12000); eq(st().skit, nil, "up"); eq(st().mood, "idle", "and awake")
end
clock(6, 59, 30); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); eq(#watch(35), 0, "Claude had him up already"); ev("SessionEnd"); eq(#watch(20), 0, "so there is no waking up")
clock(22, 59, 30); ev("UserPromptSubmit"); ev("PreToolUse", "Edit"); eq(#watch(22), 0, "still at work"); ev("SessionEnd"); eq(#watch(20), 0, "then straight to sleep"); eq(st().mood, "sleeping", "without the ceremony")
clock(15, 20, 5); show({ kind = "clear", mood = "idle" }); run(1000)
for _, name in ipairs({ "lunch", "bedtime" }) do                                -- a preview goes through all of it
  eq(show({ kind = "clear", mood = "idle", skit = name }), true, name); local seen, k = {}, 0
  for _ = 1, 85 * 4 do run(250); local p = part(); if p and not seen[p] then seen[p] = true; k = k + 1 end end
  eq(k, name == "lunch" and 8 or 7, "parts of " .. name); eq(st().skit, nil, name .. " ends")
end
for _, name in ipairs({ "lunch.tea", "bedtime.sheep" }) do eq(show({ kind = "clear", mood = "idle", skit = name }), true, name); run(500); eq(st().doing.part, name:match("%.(%w+)"), "just the one"); run(9000); eq(st().skit, nil, name .. " ends") end
for _, name in ipairs({ "chime", "twin", "offwork", "wakeup", "platform" }) do eq(show({ kind = "clear", mood = "idle", skit = name }), true, name); run(500); eq(st().skit, name, "on request"); run(14500); eq(st().skit, nil, name .. " ends") end
io.write("ok ", n, " timed checks\n")
