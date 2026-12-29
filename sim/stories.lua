-- Idle stories on the running app: each one plays through, anything else interrupts, and they turn up on their own.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(1000)
local function st() return SIM.ok() end
local function post(p, b) return SIM.json("POST", p, b) end
local function show(kind, name, mood) return post("/api/show", { preview = { hour = 14, kind = kind, mood = mood or "idle", skit = name, seconds = 80000 } }) end
eq(show("clear", "nope").ok, false, "unknown story")
local own = { clear = "sunspot", partly = "plane", cloudy = "doze", fog = "torch", drizzle = "catch", rain = "boat", storm = "zap", snow = "snowman" }
local names, taken = {}, {}; for _, mine in pairs(own) do taken[mine] = true end      -- every story; those in own have their turn below
for _, s in ipairs((SIM.acts("skits"))) do if not taken[s.name] then names[#names + 1] = s.name end end
assert(#names > 20, "stories found")
for kind, mine in pairs(own) do
  names[#names + 1] = mine
  for _, name in ipairs(names) do
    eq(show(kind, name).ok, true, name); SIM.run(1500); eq(st().skit, name, "playing"); SIM.run(9000); eq(st().skit, nil, name .. " ends")
  end
  names[#names] = nil
end
-- the ones that play with the glass leave the time alone: once under way, nothing but a few sparks touches the digits
do
  local function digits() local o = {}; for y = 156, 199 do for _, x in ipairs({ 54, 174 }) do o[#o + 1] = SIM.frame:sub((y * 320 + x) * 2 + 1, (y * 320 + x + 90) * 2) end end return table.concat(o) end
  while time.getlocal().sec > 2 do SIM.run(500) end
  for _, name in ipairs({ "breath", "magic", "mime" }) do show("partly", name); SIM.run(500); local was = digits(); for _ = 1, 30 do SIM.run(300); eq(digits() == was, true, name .. " in front of the digits") end; SIM.run(3000) end
end
show("rain", "boat"); SIM.run(3000); show("rain", nil, "working"); SIM.run(300); eq(st().skit, nil, "work interrupts")
show("rain", "boat"); SIM.run(3000); for _, k in ipairs({ key.LEFT, key.RIGHT }) do SIM.key(k, key.SHORT, 0); SIM.run(300); eq(st().skit, "boat", "left and right do nothing") end; SIM.key(key.UP, key.SHORT, 0); SIM.run(300); eq(st().skit, nil, "a pat interrupts"); SIM.run(2000)
show("clear", "box"); SIM.run(2000); for _ = 1, 30 do SIM.imu(nil, 40) end; SIM.run(300); eq(st().skit, nil, "tilting interrupts"); for _ = 1, 30 do SIM.imu(nil, 0) end
show("snow"); local seen, kinds, was = {}, 0, nil
for _ = 1, 3600 do
  SIM.run(1000); local now = st().skit
  if now and now ~= was then seen[#seen + 1] = now end
  if now then assert(time.getlocal().sec < 58, "story crosses the minute") end
  was = now
end
assert(#seen >= 10 and #seen <= 30, "stories in an hour: " .. #seen)
local own = 0
for i, s in ipairs(seen) do if s == "snowman" then own = own + 1 end; if i > 1 then assert(s ~= seen[i - 1], "same story twice running") end end
assert(own < #seen / 2, "the weather story no longer takes every other turn: " .. own .. " of " .. #seen)
eq(st().recent[1].name, seen[#seen], "state lists the latest story")
show("clear", nil, "sleeping"); for _ = 1, 600 do SIM.run(1000); eq(st().skit, nil, "asleep") end
post("/api/show", { preview = false }); SIM.run(400)
io.write("ok ", n, " story checks\n")
