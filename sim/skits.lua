-- Films one act: SKIT=name KIND=weather [SECS=8] -> <data>/film.rgb565, 20 frames a second.
-- name: a story, a resting pose, a gesture, a hop (filmed across the minute), tool.<icon>, mood.<mood>, sleepy.<scene>, pet or tilt;
--   sit+yawn is a gesture or a hop on top of a resting pose. lunch.tea is one part of a stay; bedtime.last runs on into the night. A timed act waits for its hour on the clock: sit+chime; HOUR=21 for another hour, HOUR=22 for 22:22.
-- ON=[year-]month-day: on that date, for the festivals: ON=10-31, ON=2027-2-6. BIRTHDAY=month-day: the birthday in the settings.
-- WORK: scenes that need more than a mood. next: what changes after two and a half seconds; steps: what comes after how many seconds, in place of what was. TOOL=web films work.* and sleepy.* over another tool.
local WORK = { ["mood.waiting"] = { mood = "waiting", act = "waiting" }, ["mood.knock"] = { mood = "waiting", act = "knock" }, ["mood.watch"] = { mood = "waiting", waited = 61 }, ["mood.asleep"] = { mood = "waiting", waited = 301 }, ["mood.bulb"] = { mood = "thinking", act = "bulb" }, ["mood.spark"] = { mood = "thinking", act = "spark" },
  ["mood.hourglass"] = { mood = "background", act = "hourglass" }, ["mood.coffee"] = { mood = "background", act = "coffee" }, ["mood.nod"] = { mood = "done", took = 20 }, ["mood.beat"] = { mood = "done", took = 1900 },
  ["work.wall"] = { tool = "pen", plan = { 5, 7 }, turn = 60, next = { plan = { 7, 7 } } }, ["work.cups"] = { tool = "read", turn = 897 }, ["work.tired"] = { tool = "pen", turn = 700 },
  ["work.band"] = { tool = "term", turn = 1300 }, ["work.crew"] = { tool = "pen", plan = { 2, 6 }, team = 1, turn = 60, next = { team = 3 } },
  ["sleepy.wake"] = { mood = "sleeping", late = true, steps = { [1.5] = { mood = "working", tool = "pen", act = "wake" } } }, ["sleepy.start"] = { mood = "sleeping", act = "doze", late = true, steps = { [4] = { mood = "working", tool = "read" } } },
  ["sleepy.back"] = { mood = "sleeping", late = true, steps = { [1.5] = { mood = "thinking", act = "wake" }, [2.6] = { mood = "done", took = 1 }, [7] = { mood = "sleeping" } } },
  ["sleepy.work"] = { mood = "working", tool = "pen", act = "work", late = true }, ["sleepy.band"] = { mood = "working", tool = "pen", act = "work", late = true, steps = { [2] = { mood = "working", tool = "pen", turn = 1200 } } },
  ["sleepy.hush"] = { mood = "working", tool = "pen", act = "work", late = true, steps = { [1.5] = { mood = "done", took = 90 } } }, ["sleepy.doze"] = { mood = "sleeping", act = "doze", late = true }, ["sleepy.sit"] = { mood = "sleeping", act = "sit", late = true }, ["sleepy.down"] = { mood = "sleeping", act = "down", late = true },
  ["sleepy.sign"] = { mood = "waiting", waited = 301, steps = { [3] = { mood = "working", tool = "pen" } } }, ["sleepy.needed"] = { mood = "sleeping", late = true, steps = { [1.5] = { mood = "waiting", act = os.getenv("ACT") or "knock", waited = tonumber(os.getenv("WAITED")) } } },
  ["sleepy.night"] = { mood = "sleeping", late = true, steps = { [2.5] = { mood = "working", tool = "pen", act = "wake" }, [15] = { mood = "done", took = 90 }, [19.5] = { mood = "sleeping" }, [28.5] = { mood = "working", tool = "read" }, [35] = { mood = "done", took = 20 }, [39.5] = { mood = "sleeping", act = "sit" }, [49.5] = { mood = "sleeping", act = "down" } } } }
-- Without SECS, stories and hops are filmed until they end, everything else for 8 seconds.
local base, name = os.getenv("SKIT"):match("^(%w+)%+(%w+)$")
name = name or os.getenv("SKIT")
local kind, secs = os.getenv("KIND") or "clear", tonumber(os.getenv("SECS") or "")
local code = { clear = 0, partly = 2, cloudy = 3, fog = 45, drizzle = 53, rain = 63, storm = 95, snow = 73, wind = 0, hot = 0, night = 0, lost = 0 }
SIM.wx = { temp = kind == "hot" and 38 or kind == "snow" and -4 or 20, code = code[kind] or error("there is no sky called " .. kind .. ", only clear, partly, cloudy, fog, drizzle, rain, storm, snow, wind, hot, night and lost", 0), wind = kind == "wind" and 45 or 8 }
SIM.date = { hour = kind == "night" and 21 or 14, min = 28, mon = 5, day = 9 }
if os.getenv("ON") then local m, d = os.getenv("ON"):match("(%d+)%-(%d+)$"); SIM.date.year, SIM.date.mon, SIM.date.day = tonumber(os.getenv("ON"):match("^(%d+)%-%d+%-")), tonumber(m), tonumber(d) end
local timed = ({ chime = { 14, 59, 58 }, twin = { 11, 10, 58 }, bedtime = { 22, 49, 58 }, ["bedtime.last"] = { 22, 59, 46 }, lunch = { 11, 59, 58 }, offwork = { 17, 59, 58 }, wakeup = { 6, 59, 56 }, platform = { 9, 44, 58 } })[name]      -- hour, minute, second the film starts
if timed then local h = tonumber(os.getenv("HOUR") or ""); if h then timed[1] = h; if name == "twin" then timed[2] = h - 1 end end; SIM.date.hour, SIM.date.min = timed[1], timed[2] end
if name == "peephole" then SIM.date.hour, SIM.date.min = 10, 8 end                  -- plenty of holes to look through
local hop = false; for _, m in ipairs(SIM.acts("moves").hops) do hop = hop or m.name == name end
if hop then                                                                         -- the first random story would come right after it, at the end of the film
  local load = dofile
  dofile = function(p)
    if not p:find("skits.lua", 1, true) then return load(p) end
    return function(K) local acts, timed = load(p)(K); for _, s in ipairs(acts) do s.when = function() return false end end return acts, timed end
  end
end
dofile("/sd/apps/clawd-cubic/main.lua")
if os.getenv("BIRTHDAY") then SIM.json("POST", "/api/config", { birthday = os.getenv("BIRTHDAY") }) end
SIM.run(2000)
local tool, mood = name:match("^tool%.(%w+)$"), name:match("^mood%.(%w+)$")
local work = WORK[name]
if work and work.late then SIM.date.hour = 23; SIM.run(3000) end      -- asleep
local function set() tool = work.tool and (os.getenv("TOOL") or work.tool); mood = work.mood end
if work then set() end
local stay, part = name:match("^(%w+)%.(%w+)$"); if tool or mood or timed then part = nil end
local touch = name == "pet" or name == "tilt"
if hop then SIM.run((57 - time.getlocal().sec) * 1000 + 500); SIM.date.min = 29 end
local function show(skit)
  if not SIM.json("POST", "/api/show", { preview = { kind = ({ wind = "clear", hot = "clear", night = "clear", lost = "clear" })[kind] or kind, lost = kind == "lost",
    mood = tool and "working" or mood or not timed and "idle" or nil, tool = tool, act = work and work.act, skit = skit, seconds = 120,
    plan = work and work.plan, turn = work and work.turn, team = work and work.team, waited = work and work.waited, took = work and work.took } }).ok then error("there is no action called " .. tostring(skit) .. ", see docs/actions.md", 0) end
end
local gesture; for _, g in ipairs(SIM.acts("gestures")) do if g.name == name then gesture = true; base = base or g.poses and next(g.poses) end end      -- some go with one pose only
local lead = {}
if hop then if base then show(base) end; show(name)
elseif gesture then                                                                     -- it waits until he has settled; film the half second before it
  show(base); SIM.run(3500); show(name)
  for i = 1, 600 do SIM.run(50); lead[#lead + 1] = SIM.frame; if #lead > 10 then table.remove(lead, 1) end; if SIM.json("GET", "/api/state").doing.gesture == name then break end; if i == 600 then error(name .. " never started under " .. kind .. ": it is not made for that sky, or something it uses is taken there, see `uses` at the top of package/gestures.lua", 0) end end
elseif timed then show(base); SIM.run((timed[3] - time.getlocal().sec) * 1000)
else show(not (tool or mood or touch) and name or nil) end
local f = assert(io.open(arg[3] .. "/film.rgb565", "wb"))
local n, seen, over = #lead, false, nil
f:write(table.concat(lead))
while n < (secs or over or timed and 18 or (hop or not (tool or mood or touch)) and 12 or 8) * 20 do
  n = n + 1
  if work and work.next and n == 50 then for k, v in pairs(work.next) do work[k] = v end; work.turn = work.turn + 2.5; show() end
  if work and work.steps and work.steps[(n - 1) / 20] then local s = work.steps; work = s[(n - 1) / 20]; work.steps = s; set(); show() end
  if name == "pet" and n == 20 then SIM.req("POST", "/api/show", { pet = true }) end
  if name == "tilt" then SIM.imu(nil, n > 20 and n <= 70 and -24 or n > 70 and n <= 110 and 24 or 0) end
  SIM.run(50); f:write(SIM.frame)
  if hop and time.getlocal().sec == 0 then SIM.date.min = 30 end
  if timed and time.getlocal().sec == 0 and SIM.date.min == timed[2] then SIM.date.min = timed[2] + 1; if timed[2] == 59 then SIM.date.hour, SIM.date.min = SIM.date.hour + 1, 0 end end
  if not over and not tool and not mood and not touch then                -- half a second more once it is over
    local st = SIM.json("GET", "/api/state")
    local on = part and st.doing.part == part or st.skit == name or st.doing.hop == name or st.doing.gesture == name
    if on then seen = true elseif seen then over = n / 20 + 0.5 elseif n == 40 and not hop and not timed then over = 8 end
  end
end
f:close(); SIM.ok()
