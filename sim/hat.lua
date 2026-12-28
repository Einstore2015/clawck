-- The Christmas hat on the running app: on which days, over which acts, and what he leaves alone while he wears it.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
SIM.date = { hour = 14, min = 28, mon = 12, day = 25 }
SIM.wx = { temp = 8, code = 3 }                             -- overcast: nothing else on screen is red
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(1000)
local function on(mon, day) SIM.date.mon, SIM.date.day = mon, day; SIM.run(400) end
local function show(p) p.mood = p.mood or "idle"; p.seconds = 80000; eq(SIM.json("POST", "/api/show", { page = 1, preview = p }).ok, true, "preview"); SIM.run(1500) end
local RED = string.pack("<I2", 0xFF >> 3 << 11 | 0x55 >> 2 << 5 | 0x48 >> 3)
local function hat()                                        -- enough red for a hat
  local f, c = SIM.frame, 0
  for i = 1, #f, 2 do if f:sub(i, i + 1) == RED then c = c + 1 end end
  return c > 700                                            -- the presents and the sleigh are red too, but smaller
end
show({ kind = "cloudy" })
eq(hat(), true, "Christmas Day"); on(12, 24); eq(hat(), true, "Christmas Eve")
on(12, 23); eq(hat(), false, "the day before"); on(12, 26); eq(hat(), false, "the day after"); on(11, 25); eq(hat(), false, "another month")
show({ kind = "cloudy", festival = "christmas" }); eq(hat(), true, "a preview on any day"); on(12, 25)
show({ kind = "cloudy", festival = false }); eq(hat(), false, "or without it")
for _, m in ipairs({ "thinking", "waiting", "done" }) do show({ kind = "cloudy", mood = m }); eq(hat(), true, m) end
for _, t in ipairs({ "read", "term", "web", "pen" }) do show({ kind = "cloudy", mood = "working", tool = t }); SIM.run(5000); eq(hat(), true, t) end
show({ kind = "cloudy" }); SIM.run(6000)
for _, p in ipairs({ "sit", "flop", "belly", "back" }) do show({ kind = "cloudy", skit = p }); eq(hat(), true, p) end
show({ kind = "cloudy", skit = "vacuum" }); SIM.run(1500); eq(SIM.ok().skit, "vacuum", "playing"); eq(hat(), false, "a story needs his head"); SIM.run(12000); eq(hat(), true, "back on")
show({ kind = "cloudy", skit = "lunch" }); SIM.run(1500); eq(SIM.ok().skit, "lunch", "lunch"); eq(hat(), true, "he eats with it on"); show({ kind = "cloudy" })
for page = 2, 4 do SIM.json("POST", "/api/show", { page = page }); SIM.run(500); n = n + 1; assert(SIM.frame:find(RED, 1, true), "small on page " .. page) end
-- Every sky draws, and no gesture reaches for the top of his head.
local head = {}; for _, g in ipairs(SIM.acts("gestures")) do for _, p in ipairs(g.uses) do if p == "head" then head[g.name] = true end end end
for _, k in ipairs({ "clear", "partly", "cloudy", "fog", "drizzle", "rain", "storm", "snow" }) do
  show({ kind = k })
  for _ = 1, 900 do SIM.run(500); SIM.date.min = millis() // 60000 % 59 + 1; local g = SIM.json("GET", "/api/state").doing.gesture; if g and head[g] then error(g .. " in a hat, " .. k) end end
  n = n + 1; SIM.ok()
end
show({ lost = true }); SIM.run(13000); SIM.ok()
io.write("ok ", n, " hat checks\n")
