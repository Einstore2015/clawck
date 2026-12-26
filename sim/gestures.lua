-- Gestures on the running app: which ones go with which outfit and pose, and what interrupts them. hours.lua: how often they turn up.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
SIM.date = { hour = 14, min = 1, mon = 5, day = 9 }      -- no festival: a hat keeps his head busy, see hat.lua
-- Only what is asked for: no story by chance, and a clock that skips the hour, which he would strike.
local load = dofile
dofile = function(p)
  if not p:find("skits.lua", 1, true) then return load(p) end
  return function(K) local acts, timed = load(p)(K); for _, s in ipairs(acts) do s.when = function() return false end end return acts, timed end
end
dofile("/sd/apps/clawd-cubic/main.lua")
local function run(ms) for _ = 1, ms // 50 do SIM.run(50); SIM.date.min = millis() // 60000 % 59 + 1 end end
run(1000)
local function st() return SIM.ok() end
local function doing() return st().doing.gesture end
local function post(b) return SIM.json("POST", "/api/show", b) end
local function show(kind, name, mood) return post({ page = 1, preview = { hour = kind == "night" and 21 or 12, kind = kind == "night" and "clear" or kind, mood = mood or "idle", skit = name, seconds = 80000 } }) end
local function sec() return millis() // 1000 % 60 end
local function till(s) while sec() ~= s do run(50) end end
local gestures = dofile("/sd/apps/clawd-cubic/gestures.lua")({ C = {} })

-- what goes with what, written out by hand
local OUTFIT = { clear = "yawn scratch glasses sneeze stomp", partly = "glance yawn scratch fly stretch sneeze stomp", rain = "glance yawn sneeze stomp", snow = "glance yawn stretch sneeze stomp", storm = "" }
OUTFIT.cloudy, OUTFIT.fog, OUTFIT.night, OUTFIT.drizzle = OUTFIT.partly, OUTFIT.partly, OUTFIT.partly, OUTFIT.rain
local POSE = { stand = "glance yawn scratch fly glasses stretch sneeze stomp", sit = "glance yawn scratch fly glasses stretch sneeze", flop = "fly", belly = "fly", back = "stretch" }
local function has(l, w) return (" " .. l .. " "):find(" " .. w .. " ", 1, true) ~= nil end
for _, m in ipairs(dofile("/sd/apps/clawd-cubic/moves.lua")({ C = {} }).rest) do
  for kind, outfit in pairs(OUTFIT) do
    if m.skies[kind] or kind == "storm" and m.name == "stand" then
      show(kind, m.name); run(3500)
      for _, g in ipairs(gestures) do
        local want = has(outfit, g.name) and has(POSE[m.name], g.name)
        if sec() > 40 then till(3) end
        eq(show(kind, g.name).ok, true, g.name)
        local got; for _ = 1, want and 220 or 4 do run(50); local d = doing(); if d == g.name then got = d; break end end
        eq(got, want and g.name or nil, g.name .. " / " .. m.name .. " / " .. kind)
        if got then eq(st().doing.rest, m.name, "the pose stays") end
      end
    end
  end
end

-- everything else comes first
local function start(kind, name) till(5); show(kind, "stand"); run(3500); show(kind, name); for _ = 1, 200 do run(50); if doing() == name then return end end; error(name .. " never started") end
start("partly", "yawn"); run(500); post({ pet = true }); run(100); eq(doing(), nil, "petting")
start("partly", "yawn"); run(500); for _ = 1, 30 do SIM.imu(nil, 30) end; run(100); eq(doing(), nil, "tilting"); for _ = 1, 40 do SIM.imu(nil, 0) end; run(8000)
start("partly", "scratch"); run(500); show("rain"); run(100); eq(doing(), nil, "it starts to rain")
start("partly", "stomp"); run(1200); show("partly", "box"); run(100); eq(doing(), nil, "a story asked for"); eq(st().skit, "box", "on stage"); run(9000)
start("partly", "stomp"); run(1200); show("partly", nil, "working"); run(100); eq(doing(), nil, "work")
start("partly", "yawn"); run(500); post({ page = 2 }); run(100); eq(doing(), nil, "another page"); post({ page = 1 }); run(100); eq(doing(), nil, "it is not made up for")
start("partly", "yawn"); show("partly", "sneeze"); run(100); eq(doing(), "sneeze", "a preview over a gesture"); run(3200); eq(doing(), nil, "over")

till(56); show("partly", "stand"); run(500); show("partly", "yawn"); till(1); eq(doing(), nil, "not across the minute")
for _ = 1, 120 do if doing() == "yawn" then break end; run(50) end; eq(doing(), "yawn", "but right after it")      -- as soon as he has landed: being knocked off his feet takes 4.6 s
-- never in a storm, never in his sleep
for _, kind in ipairs({ "storm", "clear" }) do show(kind, nil, kind == "clear" and "sleeping" or nil); for _ = 1, 1800 do SIM.run(1000); assert(not doing(), "none in a storm, none asleep") end; n = n + 1 end
io.write("ok ", n, " gesture checks\n")
