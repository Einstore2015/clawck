-- Gestures on the running app: which ones go with which outfit and pose, and what interrupts them. hours.lua: how often they turn up.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
local SKY = os.getenv("KIND")                              -- wind, hot: only the outfit part, under that sky. Neither can be previewed, so the forecast has to say so
if SKY == "wind" then SIM.wx = { temp = 20, code = 0, wind = 45 } elseif SKY == "hot" then SIM.wx = { temp = 38, code = 0 } else SKY = nil end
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
local function show(kind, name, mood) return post({ preview = { hour = kind == "night" and 21 or 12, kind = (kind == "night" or kind == SKY) and "clear" or kind, mood = mood or "idle", skit = name, seconds = 80000 } }) end
local function sec() return millis() // 1000 % 60 end
local function till(s) while sec() ~= s do run(50) end end
local gestures = SIM.acts("gestures")

-- what goes with what, written out by hand
local OUTFIT = { clear = "yawn scratch glasses sneeze stomp hum wave time nap nod no jelly", partly = "glance yawn scratch fly stretch sneeze stomp hum wave time wink nap clap nod no shrug jelly",
  rain = "glance yawn sneeze stomp hum wave time wink nap drip nod no jelly twirl blowout peekaboo frog", snow = "glance yawn stretch sneeze stomp hum wave time wink nap clap nod no shrug jelly flake rub", storm = "glance scratch stretch sneeze stomp hum wave time wink clap nod no shrug jelly shock shake shadow boo scoot",
  wind = "glance scratch stretch sneeze stomp hum wave time wink clap nod no shrug jelly weed leaf grit slip whee bird victory soar tangled", hot = "glance yawn scratch fly stretch sneeze stomp hum wave time wink nap clap nod no shrug jelly wipe tiptoe spout" }
OUTFIT.clear, OUTFIT.partly = OUTFIT.clear .. " poke inch glint polish toss flock", OUTFIT.partly .. " poke inch drum cycle turtle caught wiggle"
OUTFIT.cloudy, OUTFIT.fog, OUTFIT.night, OUTFIT.drizzle = OUTFIT.partly, OUTFIT.partly, OUTFIT.partly, OUTFIT.rain
local POSE = { sit = "glance yawn scratch fly glasses stretch sneeze hum wave time wink nap clap drip nod no shrug jelly", flop = "glance fly hum wave time wink nap clap poke inch drum glint flock", belly = "glance fly hum time wink nap cycle turtle", back = "stretch hum wave time caught wiggle" }
POSE.sit = POSE.sit .. " flake rub glint polish toss flock twirl blowout peekaboo"; POSE.stand, POSE.sit = POSE.sit .. " stomp shock shake weed leaf grit wipe tiptoe", POSE.sit .. " frog"
POSE.huddle, POSE.bundle = "glance stretch hum wave time wink nap clap drip nod no shrug jelly flake rub twirl blowout peekaboo", "glance stretch hum wave time wink nap clap nod no shrug jelly flake rub"
POSE.blanket, POSE.judge = "glance hum time wink shadow boo scoot", "glance yawn scratch sneeze hum wave time wink nod no jelly shock shake"
POSE.cling, POSE.hero = "glance hum time wink leaf slip whee bird", "hum time leaf victory soar tangled"
POSE.pool, POSE.fan = "glance fly hum wave time wink nap wipe spout", "glance yawn scratch fly stretch sneeze hum wave time wink nap clap nod no shrug jelly wipe"
-- A new gesture that nobody has put into the lists yet: enough if it can be seen at all, see below
local function new(name) for _, l in ipairs({ OUTFIT, POSE }) do for _, names in pairs(l) do if (" " .. names .. " "):find(" " .. name .. " ", 1, true) then return false end end end return true end
local function has(l, w) return (" " .. l .. " "):find(" " .. w .. " ", 1, true) ~= nil end
for _, m in ipairs(SIM.acts("moves").rest) do
  if not POSE[m.name] then io.write("new pose: ", m.name, " is not in POSE in sim/gestures.lua yet\n") end
  for kind, outfit in pairs(OUTFIT) do
    if POSE[m.name] and m.skies[kind] and (SKY or "") == ((kind == "wind" or kind == "hot") and kind or "") then
      show(kind, m.name); run(3500)
      for _, g in ipairs(gestures) do if not new(g.name) then
        local want = has(outfit, g.name) and has(POSE[m.name], g.name)
        if sec() > 40 then till(3) end
        eq(show(kind, g.name).ok, true, g.name)
        -- Up to a minute: a long one such as polish has to wait until he is back from his stroll, and be over before the minute turns
        local got; for _ = 1, want and 1200 or 4 do run(50); local d = doing(); if d == g.name then got = d; break end end
        eq(got, want and g.name or nil, g.name .. " / " .. m.name .. " / " .. kind)
        if got then eq(st().doing.rest, m.name, "the pose stays") end
      end end
    end
  end
end

for _, g in ipairs(gestures) do if new(g.name) then
  local tried, got = {}, false
  for _, kind in ipairs(SKY and { SKY } or { "clear", "partly", "cloudy", "fog", "drizzle", "rain", "snow", "storm", "night" }) do
    local pose = "stand"; for _, m in ipairs(SIM.acts("moves").rest) do if g.poses and g.poses[m.name] and m.skies[kind] then pose = m.name end end
    if not got and (not g.skies or g.skies[kind]) and (not g.poses or g.poses[pose]) then
      tried[#tried + 1] = kind; show(kind, pose); run(3500); if sec() > 40 then till(3) end; show(kind, g.name)
      for _ = 1, 1200 do run(50); if doing() == g.name then got = true; break end end
    end
  end
  if #tried > 0 then eq(got, true, g.name .. " can be seen under " .. table.concat(tried, " or ") .. ", or are the parts it uses always taken? It can"); io.write("new gesture: ", g.name, " is not in OUTFIT and POSE in sim/gestures.lua yet\n") end
end end

if SKY then io.write("ok ", n, " gesture checks ", SKY, "\n"); return end

-- everything else comes first
local function start(kind, name) till(5); show(kind, "stand"); run(3500); show(kind, name); for _ = 1, 200 do run(50); if doing() == name then return end end; error(name .. " never started") end
start("partly", "yawn"); run(500); post({ pet = true }); run(100); eq(doing(), nil, "petting")
start("partly", "yawn"); run(500); for _ = 1, 30 do SIM.imu(nil, 30) end; run(100); eq(doing(), nil, "tilting"); for _ = 1, 40 do SIM.imu(nil, 0) end; run(8000)
start("partly", "scratch"); run(500); show("rain"); run(100); eq(doing(), nil, "it starts to rain")
start("partly", "stomp"); run(1200); show("partly", "box"); run(100); eq(doing(), nil, "a story asked for"); eq(st().skit, "box", "on stage"); run(9000)
start("partly", "stomp"); run(1200); show("partly", nil, "working"); run(100); eq(doing(), nil, "work")
start("partly", "yawn"); show("partly", "sneeze"); run(100); eq(doing(), "sneeze", "a preview over a gesture"); run(3200); eq(doing(), nil, "over")

till(56); show("partly", "stand"); run(500); show("partly", "yawn"); till(1); eq(doing(), nil, "not across the minute")
for _ = 1, 120 do if doing() == "yawn" then break end; run(50) end; eq(doing(), "yawn", "but right after it")      -- as soon as he has landed: being knocked off his feet takes 4.6 s
-- never in the lost world, never in his sleep
for _, lost in ipairs({ true, false }) do post({ preview = { hour = 12, kind = "clear", lost = lost, mood = lost and "idle" or "sleeping", seconds = 80000 } }); for _ = 1, 1800 do SIM.run(1000); assert(not doing(), "none when lost, none asleep") end; n = n + 1 end
io.write("ok ", n, " gesture checks\n")
