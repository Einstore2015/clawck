-- What the demos at the top of docs/gallery.html need to know about how actions are chosen, for tools/build_gallery.py.
-- It asks the director and flat.lua themselves, so the page has no copy of their rules that could fall behind. One line each:
--   story name dur rest sky=chance ...   the chance it has under each sky when it has not played for a while, at 14:28, the time in the films
--   outfit sky part ...                  what the outfit keeps busy
--   pose name part,... sky ...           what the pose keeps busy, or -, and where it is found
--   gesture name part,...                what it uses, or -
--   mix sky pose gesture ...             the gestures that go with that pose under that sky
local function inside(f, name)                             -- a local that f uses
  for i = 1, 255 do local n, v = debug.getupvalue(f, i); if n == name then return v elseif not n then break end end
  error("sim/rules.lua looks for " .. name .. " in the director or in flat.lua, and it is no longer there", 0)
end
local stories, gestures, story_chance, story_fits, gesture_fits, moves, scenes
local load = dofile
dofile = function(p)
  local m = load(p)
  if p:find("/director.lua", 1, true) then
    return function(acts, random, o)
      local M = m(acts, random, o)
      if o.fits then gestures, gesture_fits = acts, o.fits
      else stories = acts; local draw = inside(M.pick, "draw"); story_chance, story_fits = inside(draw, "chance"), inside(draw, "fits") end
      return M
    end
  end
  local function keep(name, to) if p:find("/" .. name .. ".lua", 1, true) then return function(...) local r = m(...); to(r); return r end end end
  return keep("moves", function(r) moves = r end) or keep("weather_scenes", function(r) scenes = r end) or m
end
SIM.date = { hour = 14, min = 28, mon = 5, day = 9 }       -- no festival: a hat keeps his head busy
dofile("/sd/apps/clawd-cubic/main.lua"); SIM.run(2500); SIM.ok()

local SKIES = { "clear", "partly", "cloudy", "fog", "drizzle", "rain", "snow", "storm", "wind", "hot", "night" }
local function line(...) io.write(table.concat({ ... }, " "), "\n") end
local function parts(set) local l = {}; for k in pairs(set or {}) do l[#l + 1] = k end; table.sort(l); return l end
local function joined(l) return #l > 0 and table.concat(l, ",") or "-" end
for _, s in ipairs(stories) do
  local l = {}
  for _, sky in ipairs(SKIES) do if story_fits(s, sky) then l[#l + 1] = ("%s=%.3g"):format(sky, story_chance(s, 0, sky)) end end
  line("story", s.name, s.dur, s.rest or inside(story_chance, "REST"), table.unpack(l))
end
for _, sky in ipairs(SKIES) do line("outfit", sky, table.unpack(parts(scenes.WX[sky].busy))) end
for _, g in ipairs(gestures) do line("gesture", g.name, joined(g.uses)) end
local S = inside(gesture_fits, "S")                        -- flat.lua's own memory: S.rest is the pose he is in
for _, pose in ipairs(moves.rest) do
  line("pose", pose.name, joined(parts(pose.busy)), table.unpack(parts(pose.skies)))
  for _, sky in ipairs(SKIES) do if pose.skies[sky] then
    local l = {}; S.rest = pose
    for _, g in ipairs(gestures) do if gesture_fits(g, sky) then l[#l + 1] = g.name end end
    line("mix", sky, pose.name, table.unpack(l))
  end end
end
