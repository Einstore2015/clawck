-- Little idle stories: a calm setup, an action, a reaction, then back.
-- This file puts the lists together, the stories are in
--   skits_weather.lua: weather[kind], for one kind of sky
--   skits_any.lua: any[], under every sky with a plain Clawd (no scarf, umbrella or snow), so each needs drawing only once
--   skits_timed.lua: timed[], the clock starts them
--   stays.lua: stays[], the clock starts them too, and they go on for minutes
-- Timing and shared props: kit.lua
-- A skit: { name, dur, pose = f(a, t), back = f(a, t), front = f(a, B, P, t), behind = true, nosky = true, weight, rest }
--   a: seconds since it started, B: where Clawd's parts ended up
--   behind: the digits hide him, over = f(a): drawn on top of them; nosky: sun and clouds move up out of the way
--   dots = f(a): { { x, y, dark }, ... } to draw instead of the colon while he borrows one, nil: the usual colon
--   digits = f(a): two tables by digit, how far it sinks and whether it is golden
--   hat = true: his festival hat stays on, otherwise he takes it off for the story; for a stay it goes with first, stay, ...
--   weight, rest, when: how often it comes up and what it needs, see director.lua (optional)
-- timed[] and stays[] make up a second list: the clock starts them, at = f(now), see director.lua. asleep: from this second on he sleeps, so the night can take over
--   A stay goes on for minutes: first, stay, parts, last, again are skits of their own. hops = true: he hops as the minute turns
return function(K)
  local props = K.kit.props(K)
  local function from(name) return dofile(K.dir .. "/" .. name .. ".lua")(K, props) end
  local acts, timed = {}, from("skits_timed")
  for _, s in ipairs(from("stays")) do timed[#timed + 1] = s end
  local function add(l, kind) for _, s in ipairs(l) do s.wx = kind; acts[#acts + 1] = s end end
  for kind, l in pairs(from("skits_weather")) do add(l, kind) end
  add(from("skits_any"))
  table.sort(acts, function(a, b) return a.name < b.name end)        -- pairs() has no fixed order
  return acts, timed
end
