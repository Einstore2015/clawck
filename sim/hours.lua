-- Left alone for four hours under one sky, KIND=partly|clear|rain|snow|storm|wind|hot. Resting poses change now and then and never fidget;
-- gestures turn up as often as they should, and never across the minute, a story, a hop, a stroll or a change of pose.
local kind = os.getenv("KIND") or "partly"
local want = { poses = 0, gestures = ({ partly = 20, clear = 12, rain = 12, snow = 14, storm = 12, wind = 10, hot = 14 })[kind] }
for _, m in ipairs(SIM.acts("moves").rest) do if m.skies[kind] then want.poses = want.poses + 1 end end      -- all of them come up
if kind == "wind" then SIM.wx = { temp = 20, code = 0, wind = 45 } elseif kind == "hot" then SIM.wx = { temp = 38, code = 0 } end      -- these two come from the forecast
SIM.date = { hour = 14, min = 0, mon = 5, day = 9 }      -- no festival, see hat.lua
viper.compile_c = function() return function() return 0 end end      -- only the timing matters: pixels are left out to save time
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(1000)
local function sec() return millis() // 1000 % 60 end
local function set() local n, s = 0, {}; return function(k) if k and not s[k] then s[k] = true; n = n + 1 end return n end end
local DUR = {}; for _, g in ipairs(SIM.acts("gestures")) do DUR[g.name] = g.dur end
assert(SIM.json("POST", "/api/show", { preview = { hour = 12, kind = (kind == "wind" or kind == "hot") and "clear" or kind, mood = "idle", seconds = 80000 } }).ok)
local poses, gestures, runs = set(), set(), 0
local was, since, last, rest, settled = nil, 0, nil, "stand", millis()
local cut                                                   -- a timed story came over the last one, such as the one on the hour: then the next may follow sooner
for i = 1, 4 * 3600 * 2 do
  SIM.run(500); SIM.date.min = millis() // 60000 % 60
  local s = SIM.ok(); local g, t = s.doing.gesture, millis()
  if s.doing.rest ~= rest then
    assert(t - settled > 175000, rest .. " for only " .. (t - settled) // 1000 .. " s"); assert(not g, "the pose changed under " .. tostring(g))
    rest, settled = s.doing.rest, t
  end
  poses(rest)
  if g then
    assert(not s.skit and not s.doing.hop and not s.doing.tool, g .. " along with something else"); assert(sec() < 58, g .. " across the minute")
    if g ~= was then
      if last and not cut then assert(t - last > 59000, "two in a row after " .. (t - last) // 1000 .. " s") end
      runs, since = runs + 1, t; gestures(g)
    end
    if kind == "clear" and rest == "stand" then local c = t / 1000 % 110; assert(not (c > 9.5 and c < 12.4 or c > 16.9 and c < 19.8), g .. " on a stroll") end      -- OUT and BACK in weather_scenes.lua
    last = t
  elseif was then cut = s.skit ~= nil; assert(t - since <= (DUR[was] + 0.6) * 1000, was .. " goes on for too long") end
  was = g
end
assert(poses() == want.poses, "poses in four hours of " .. kind .. ": " .. poses()); assert(gestures() >= want.gestures,      -- some only go with a pose that may not come up
   "kinds of gesture in four hours of " .. kind .. ": " .. gestures())
assert(runs / 4 > 8 and runs / 4 < 30, "gestures an hour " .. runs / 4)
io.write(("ok %s: %d poses, %d gestures, %.0f gestures an hour\n"):format(kind, poses(), gestures(), runs / 4))
