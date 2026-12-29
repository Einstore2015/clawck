-- The director on its own: weeks of scheduling in a second, no drawing.
local floor = math.floor
local make = dofile("/sd/apps/clawd-cubic/director.lua")
local function noop() return {} end
SHOWN = { 1, 0, 0, 8 }                                    -- what the clock shows
local K = setmetatable({ kit = SIM.kit(), props = false, dir = "/sd/apps/clawd-cubic", C = setmetatable({}, { __index = function() return 1 end }), seed = {}, TOP = 132, HOME = 212, digit = function(i) return SHOWN[i] end }, { __index = function() return noop end })
local acts, n = dofile("/sd/apps/clawd-cubic/skits.lua")(K), 0
local function ok(v, what) n = n + 1; if not v then error(what, 2) end end
local DAY = 8 * 3600
-- Idle 8-hour days, checked every second. Returns the runs { name, t } in order.
local function idle(list, wx, days, cue)
  local d, runs, was = make(list, math.random), {}, nil
  for t = 0, days * DAY - 1 do
    local s, since = d.tick(t + 0.0, true, wx, t % 60, not cue or cue(t))
    if s and since ~= was then
      was = since; runs[#runs + 1] = { s.name, t }
      if t % 60 + s.dur >= 58 then error(s.name .. " crosses the minute") end
      if s.wx and s.wx ~= wx then error(s.name .. " under the wrong sky") end
      if cue and not cue(t) then error(s.name .. " off cue") end
    end
  end
  return runs
end
local function tally(runs)
  local count, last, gaps, kinds = {}, {}, {}, 0
  for _, r in ipairs(runs) do
    if not count[r[1]] then kinds = kinds + 1 end
    count[r[1]] = (count[r[1]] or 0) + 1
    if last[r[1]] then gaps[#gaps + 1] = r[2] - last[r[1]] end
    last[r[1]] = r[2]
  end
  table.sort(gaps)
  return count, kinds, gaps
end

-- How many stories can come up under a sky, right now
local function possible(sky)
  local n = 0
  for _, s in ipairs(acts) do if (not s.when or s.when()) and (s.skies and s.skies[sky] or not s.skies and (not s.wx or s.wx == sky)) then n = n + 1 end end
  return n
end
local seen = {}; for _, s in ipairs(acts) do ok(type(s.dur) == "number" and s.dur < 50 and not seen[s.name], "story " .. tostring(s.name)); seen[s.name] = true end

for _, k in ipairs({ { "clear", "sunspot" }, { "partly", "plane" }, { "night", "firefly" } }) do
  local runs = idle(acts, k[1], 20)
  local count, kinds, gaps = tally(runs)
  local share = count[k[2]] / #runs
  ok(kinds == possible(k[1]), k[1] .. ": all of them come up, not " .. kinds); ok(#runs / 20 > 110 and #runs / 20 < 140, k[1] .. ": stories a day " .. #runs / 20)
  ok(share > 0.07 and share < 0.22, k[1] .. ": share of its own story " .. share); ok(gaps[1] >= 450, k[1] .. ": shortest repeat " .. gaps[1])
  io.write(("%s: %.0f stories a day, own story %.0f%%, same story again after %d min (median), never under %.1f\n"):format(k[1], #runs / 20, share * 100, gaps[#gaps // 2] // 60, gaps[1] / 60))
end
do -- no weather: general stories only, and only between two rounds of the mystery block
  local count, kinds = tally(idle(acts, "lost", 5, function(t) return t % 12 < 1 end)); ok(kinds == possible("lost") and not count.sunspot and not count.breath, "lost")
end
do -- eyes in the holes of the digits need a hole
  SHOWN = { 1, 1, 1, 1 }; local count, kinds = tally(idle(acts, "clear", 5)); ok(kinds == possible("clear") and not count.peephole, "no holes in 11:11")
  SHOWN = { 1, 2, 5, 9 }; ok(tally(idle(acts, "clear", 5)).peephole, "one is enough"); SHOWN = { 1, 0, 0, 8 }
end
do -- breathing on the glass: now and then, more often when it snows, never when it is warm
  local function a_day(sky) return (tally(idle(acts, sky, 40)).breath or 0) / 40 end
  local snow, cloudy, hot, clear = a_day("snow"), a_day("cloudy"), a_day("hot"), a_day("clear")
  ok(snow > cloudy and snow < 12 and cloudy > 1 and cloudy < 7 and hot == 0 and clear == 0, ("breath a day: snow %.1f, cloudy %.1f"):format(snow, cloudy))
  io.write(("breath: %.1f times a day in the snow, %.1f under clouds\n"):format(snow, cloudy))
end
do -- one act alone keeps playing; none at all is fine too
  ok(#idle({ { name = "solo", dur = 8 } }, "clear", 1) > 20, "a pool of one"); ok(#idle({}, "clear", 1) == 0, "an empty pool")
end
do -- rare acts stay rare
  local list = { { name = "rare", dur = 8, weight = 0.05, rest = 3 * 86400 } }; for i, s in ipairs(acts) do list[i + 1] = s end
  local runs = idle(list, "clear", 60); local count = tally(runs)
  ok(count.rare and count.rare <= 30, "rare: " .. tostring(count.rare) .. " times in 60 days")
end
do -- interruptions, the weather turning while an act waits, playing on request
  local d = make({ { name = "a", dur = 8, wx = "clear" }, { name = "b", dur = 8, wx = "rain" } }, math.random)
  ok(not d.tick(0, true, "clear", 0, true), "calm start"); ok(not d.tick(60, true, "clear", 55, true), "waits for the minute")
  local s = d.tick(65, true, "rain", 0, true); ok(s and s.name == "b", "drops an act the weather overtook")
  ok(not d.tick(66, false), "interrupted"); ok(not d.playing(), "off stage"); ok(not d.tick(80, true, "clear", 20, true), "a breather first"); ok(d.tick(87, true, "clear", 27, true).name == "a", "then the next one")
  ok(d.play("b", 90) and d.playing() == "b" and not d.play("nope", 91), "on request")
  local l = d.recent(100); ok(#l == 3 and l[1].name == "b" and l[1].ago == 10 and l[3].name == "b", "recent, newest first")
  for i = 1, 20 do d.play("a", 100 + i) end; ok(#d.recent(200) == 10, "recent is capped")
end
do -- timed acts: on the dot, once in their moment, never by chance, and nothing else gets in the way
  local _, timed = dofile("/sd/apps/clawd-cubic/skits.lua")(K)
  local names = {}; for _, s in ipairs(timed) do names[s.name] = s; ok(not seen[s.name] and s.at and (s.stay or s.dur < 15), "timed " .. s.name) end
  for _, name in ipairs({ "lunch", "bedtime" }) do                       -- the stays
    local s = names[name]; ok(not s.stay.dur and s.stay.hops and #s.parts >= 3 and s.low < s.high, name)
    for _, p in ipairs({ s.first, s.again, s.last, table.unpack(s.parts) }) do ok(p.dur and p.dur < 15 and p.pose and p.front, name .. "." .. p.name) end
  end
  local function left(name, h, m, sec) return names[name].at({ hour = h, min = m, sec = sec, wday = 1 }) or "no" end
  ok(left("lunch", 11, 59, 59) == "no" and left("lunch", 12, 0, 0) == 1186 and left("lunch", 12, 19, 46) == 0 and left("lunch", 12, 19, 48) == "no" and left("lunch", 12, 20, 0) == "no", "time for lunch")
  ok(left("bedtime", 22, 49, 59) == "no" and left("bedtime", 22, 50, 0) == 588 and left("bedtime", 22, 59, 48) == 0 and left("bedtime", 22, 59, 50) == "no" and left("bedtime", 23, 0, 0) == "no", "bedtime")
  local function moments(name) local l = {}; for m = 0, 1439 do for _, sec in ipairs({ 0, 48 }) do local at = names[name].at({ hour = m // 60, min = m % 60, sec = sec, wday = 2 }); if at and at ~= "soon" then l[#l + 1] = ("%d:%02d:%02d"):format(m // 60, m % 60, sec) end end end return table.concat(l, " ") end
  ok(moments("twin") == "11:11:00 11:11:48 22:22:00 22:22:48", moments("twin"))
  ok(moments("wakeup") == "7:00:00", moments("wakeup"))
  ok(moments("platform") == "9:45:00 9:45:48 21:45:00 21:45:48", moments("platform"))
  for wday = 1, 7 do
    local work = wday > 1 and wday < 7
    for h = 0, 23 do
      ok(names.chime.at({ hour = h, min = 0, sec = 0, wday = wday }) == (h >= 8 and h <= 22 and h ~= 12 and not (work and h == 18)), "chime at " .. h); ok(not names.chime.at({ hour = h, min = 1, sec = 0, wday = wday }), "for a minute")
      ok((names.offwork.at({ hour = h, min = 5, sec = 0, wday = wday }) or false) == (work and h == 18), "offwork at " .. h)
    end
    for m = 0, 1439 do for _, sec in ipairs({ 0, 49 }) do local k = 0; for _, s in ipairs(timed) do if s.at({ hour = m // 60, min = m % 60, sec = sec, wday = wday }) then k = k + 1 end end; ok(k < 2, "two at once at minute " .. m) end end
  end
  for _, name in ipairs({ "offwork" }) do ok(names[name].dur + 46 + 1.25 < 58, name .. " crosses the minute") end
  local when = nil
  local d = make({ { name = "a", dur = 8, rest = 1 } }, math.random, { first = 1, low = 1, high = 1, timed = { { name = "x", dur = 8, at = function() return when end } } })
  local function tick(t, free, go) d.call(t, free and go ~= false, {}); local s = d.tick(t, free, "clear", t % 60, true); return s and s.name end
  tick(0, true); ok(tick(2, true) == "a" and not d.booked(), "nothing booked"); tick(11, true); when = "soon"
  for t = 12, 40 do ok(not tick(t, true) and d.booked() == "soon", "nothing starts just before") end
  when = true; ok(not tick(41, false) and d.booked() == true, "he is busy"); ok(not tick(42, true, false), "in mid-air"); ok(tick(57, true) == "x" and not d.booked(), "as soon as he is free, across the minute too")
  ok(not tick(58, false) and tick(59, true) ~= "x", "interrupted: gone"); for t = 60, 200 do ok(tick(t, true) ~= "x", "once") end
  when = nil; tick(201, false); when = true; ok(tick(202, true) == "x", "again next time")
  tick(203, false); when = "soon"; tick(204, true); ok(not d.booked(), "it has had its turn"); when = true; ok(tick(205, true) ~= "x", "in the same moment still")
  when = nil; tick(206, false); when = true; tick(207, false); when = nil; for t = 208, 400 do ok(tick(t, true) ~= "x", "missed, or by chance") end
  ok(d.play("x", 401) and d.playing() == "x", "on request")
end
do -- a stay: first, the parts by chance, last; back after an interruption, and never in the way of the hop
  local end_at, done, begun = nil, 0, 0
  local function p(name, dur) return { name = name, dur = dur, rest = 10, done = function() done = done + 1 end } end
  local s = { name = "s", low = 5, high = 9, begin = function() begun = begun + 1 end, first = p("first", 6), stay = { name = "stay" }, again = p("again", 0.5), last = p("last", 7), parts = { p("x", 4), p("y", 5) } }
  local t = 0
  s.at = function() return end_at and end_at - t > -2 and end_at - t or nil end
  local d = make({ { name = "a", dur = 8, rest = 1 } }, math.random, { first = 1, low = 1, high = 1, timed = { s } })
  local function tick(free, calm) t = t + 0.25; d.call(t, free and calm ~= false, { sec = floor(t) % 60 }); d.tick(t, free, "clear", floor(t) % 60, true); return d.part() end
  while t < 14 do tick(true) end; while d.playing() do tick(true) end
  end_at = 400; ok(tick(false) == nil and d.booked() == true, "he is busy"); ok(tick(true) == "first" and d.staying() and d.playing() == "s", "down he sits")
  local count, was, sw = {}, "first", 0
  while t < 399 do
    local q = tick(true, floor(t) % 60 ~= 59); ok(q, "all along"); if q ~= was then count[q] = (count[q] or 0) + 1; ok(q == "stay" or was == "stay", was .. " into " .. q); was = q end
    if t % 60 >= 58 then ok(q == "stay", q .. " in the way of the hop") end; if end_at - t < 1 then ok(q == "stay", "clear for the end") end
  end
  ok(count.x > 5 and count.y > 5 and not count.first and not count.again and not count.last, "x and y"); ok(done == count.stay and begun == 1, "each told when done")
  while t < 401 do tick(true) end; ok(d.part() == "last", "time to go"); while t < 409 do tick(true) end; ok(not d.staying(), "gone"); local k = 0; for _, r in ipairs(d.recent(t)) do if r.name == "s" then k = k + 1 end end; ok(k == 1, "listed once")
  end_at = nil; tick(true); end_at = t + 100; while d.part() ~= "first" do tick(true) end; ok(not tick(false), "interrupted"); ok(tick(true) == "again", "and back"); while t % 1 > 0 or d.part() ~= "stay" do tick(true) end; ok(begun == 2, "not from the start")
  end_at = nil; ok(tick(true) ~= "stay" and not d.staying(), "the clock was set"); for _ = 1, 200 do tick(true) end
  while d.playing() do tick(true) end; end_at = t + 7; ok(tick(true) == "again", "no time for the whole ceremony"); end_at = nil; tick(true); while d.playing() do tick(true) end; end_at = t + 4; tick(true); ok(not d.staying(), "nor for any")
  for k = 1, 25 do                                                       -- whenever the end comes, nothing is cut short for it
    end_at = nil; for _ = 1, 8 do tick(true) end; end_at = t + 40 + k * 1.75; local q
    while end_at - t > 0.25 do local p = tick(true, floor(t) % 60 ~= 59); if end_at - t > 0.25 then q = p end end
    ok(q == nil or q == "stay", tostring(q) .. " when it is time to go"); while d.staying() do tick(true) end
  end
  ok(d.play("s.y", t) and d.part() == "y" and not d.play("s.nope", t), "a part on request")
end
do -- drawing from other lists: a hop every minute, mostly the plain one
  local hops = SIM.acts("moves").hops
  local d, count = make({}, math.random), {}
  for m = 1, 20 * 480 do local h = d.pick(hops, m * 60.0, "clear"); count[h.name] = (count[h.name] or 0) + 1 end
  local spin, late = count.spin / 160, count.late / 20
  ok(spin > 3 and spin < 7, "spins an hour " .. spin); ok(late > 1.5 and late < 6, "late a day " .. late)
  for m = 1, 500 do local h = d.pick(hops, 1e6 + m * 60, "busy"); ok(h.name == "hop", "only the plain hop during work: give " .. h.name .. " the skies it is for") end
  for _, h in ipairs(hops) do if h.weight < 1 then local k = (count[h.name] or 0) / 20; ok(k > 1 and k < 12, h.name .. " a day " .. k) end end      -- easter eggs stay rare
  io.write(("hops: %.1f spins an hour; a day: knocked off his feet %.1f, flip %.1f, stumble %.1f, lazy %.1f\n"):format(spin, late, count.flip / 20, count.stumble / 20, count.lazy / 20))
end
do -- gestures: the options a second director takes, an act asked for, a cue that asks back
  local gestures = SIM.acts("gestures")
  local d = make(gestures, math.random, { first = 90, low = 60, high = 180, fits = function(g, wx) return not g.skies or g.skies[wx] end })
  local count, was, calls = {}, nil, 0
  for t = 0, 5 * DAY do
    local g, since = d.tick(t + 0.0, true, "clear", t % 60, function(g) calls = calls + 1; ok(g.dur, "the cue is asked about an act"); return true end)
    if g and since ~= was then was = since; ok(t >= 90 and t % 60 + g.dur < 58, g.name .. " crosses the minute"); count[g.name] = (count[g.name] or 0) + 1 end
  end
  local sum, l = 0, {}; for _, g in ipairs(gestures) do sum = sum + (count[g.name] or 0); l[#l + 1] = g.name .. " " .. (count[g.name] or 0) // 5 end
  ok(sum / 40 > 20 and sum / 40 < 30, "gestures an hour " .. sum / 40); ok(count.sneeze < count.scratch * 0.75, "the loud ones are rarer"); ok(calls == sum, "asked once each")
  io.write(("gestures: %.0f an hour; a day: %s\n"):format(sum / 40, table.concat(l, ", ")))
  d = make(gestures, math.random, { first = 90 }); ok(not d.ask("nope") and d.ask("yawn"), "asking"); ok(not d.tick(0, false), "not while he is busy"); ok(d.tick(5, true, "clear", 5, true).name == "yawn", "then at once")
  d.ask("fly"); ok(not d.tick(56, true, "clear", 56, true) and not d.tick(59, false) and d.tick(61, true, "clear", 1, true).name == "fly", "the hop at the minute only delays it"); d.tick(62, false)
  d.ask("yawn"); d.tick(63, true, "clear", 3, true); d.ask("sneeze"); ok(d.tick(66, true, "clear", 6, true).name == "sneeze", "a new wish cuts in"); ok(not d.tick(69, true, "clear", 9, true) and not d.tick(128, true, "clear", 8, true), "then back to normal")
end
do -- every action has its comment, and no comment is left without one. Whether the comments are complete: tools/build_catalog.py
  local moves, names = SIM.acts("moves"), {}
  local _, timed = dofile("/sd/apps/clawd-cubic/skits.lua")(K)
  for _, l in ipairs({ acts, timed, moves.rest, moves.hops, SIM.acts("gestures") }) do for _, s in ipairs(l) do names[s.name] = true; for _, p in ipairs(s.parts or {}) do names[s.name .. "." .. p.name] = true end; if s.last then names[s.name .. ".last"] = true end end end
  for _, file in ipairs({ "progress", "sleepy" }) do for _, name in ipairs(SIM.acts(file).names) do names[name] = true end end
  local F = dofile("/sd/apps/clawd-cubic/festivals.lua")   -- every festival comes round in a year
  for m = 1, 12 do for d = 1, 31 do local name = F.at(2027, m, d, "6-18"); if name then names[name] = true end end end
  local f = assert(io.popen("cat '" .. arg[2] .. "'/*.lua")); local code = f:read("a"); f:close()
  local comment = {}; for name in code:gmatch("%-%-%- @action ([%w.]+)") do comment[name] = true end
  for name in pairs(names) do ok(comment[name], name .. " has no comment with --- @action above it, see tools/build_catalog.py --help") end
  local shared = {}                                        -- two kinds of tool may share a scene: it needs one comment, under either name
  for icon, scene in pairs(moves.work) do shared[scene] = shared[scene] or {}; table.insert(shared[scene], "tool." .. icon); names["tool." .. icon] = true end
  for _, l in pairs(shared) do local found; for _, name in ipairs(l) do found = found or comment[name] end; ok(found, table.concat(l, " or ") .. " has no comment with --- @action above it") end
  -- Drawn by the engine itself, so they are in no list: the skies, five scenes of flat.lua and weather_scenes.lua, and what you do to him
  for name in ("clear partly cloudy fog drizzle rain storm snow wind hot night lost mood.sleeping mood.thinking mood.waiting mood.done mood.error pet tilt"):gmatch("%S+") do names[name] = true end
  for name in pairs(comment) do ok(names[name], "there is a comment for " .. name .. ", but no such action. A scene of progress.lua or sleepy.lua has to be in M.names there as well") end
end
io.write("ok ", n, " director checks\n")
