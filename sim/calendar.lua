-- What docs/gallery.html needs to know about the festivals, for tools/build_gallery.py.
-- Prints the weeks of every year in the tables, "year name from to day": from and to as month * 100 + day, day: how far the first of them is from the festival itself.
-- Saves a frame of each festival -> <data>/<name>.rgb565; the page cuts its icons out of them.
-- Prints the hats of the big days as blocks, "hat name x y w h colour", from the left end and the top of his head.
local F = dofile("/sd/apps/clawd-cubic/festivals.lua")
for y = 2026, 2050 do
  local name, from, to, day
  local function done() if name then io.write(y, " ", name, " ", from, " ", to, " ", day, "\n") end end
  for m = 1, 12 do for d = 1, ({ 31, y % 4 == 0 and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[m] do
    local n, k = F.at(y, m, d)
    if n ~= name then done(); name, from, day = n, m * 100 + d, k end
    to = m * 100 + d
  end end
  done()
end
SIM.wx = { temp = 20, code = 3 }                            -- mild, or he shivers into the picture
SIM.date = { hour = 14, min = 28, mon = 6, day = 28 }
local K, palette, load = nil, {}, dofile                    -- what flat.lua hands to festivals.lua, and the colours by number
dofile = function(p)
  local m = load(p)
  if p:find("/gfx.lua", 1, true) then return function(...) local G = m(...); local set = G.color; G.color = function(i, r, g, b) palette[i] = ("%02x%02x%02x"):format(r // 1 | 0, g // 1 | 0, b // 1 | 0); return set(i, r, g, b) end return G end end
  if p:find("/festivals.lua", 1, true) then local scenes = m.scenes; m.scenes = function(k) K = k; return scenes(k) end end
  return m
end
dofile("/sd/apps/clawd-cubic/main.lua"); SIM.run(2500)
local NAMES = { "spring", "valentine", "easter", "koinobori", "midautumn", "coder", "halloween", "christmas", "birthday" }
for _, name in ipairs(NAMES) do
  assert(SIM.json("POST", "/api/show", { preview = { festival = name, kind = "cloudy", mood = "idle", seconds = 60 } }).ok, name)
  SIM.run(4000); SIM.save(name)                             -- they have come up by then, and no petal is falling from the rose
end
SIM.ok()
local hat = {}; for k, v in pairs(K) do hat[k] = v end; hat.props = nil      -- a set of its own, drawn with the R below
local function even(v) return math.floor(v / 2 + 0.5) * 2 end
hat.R = function(x, y, w, h, c) if w > 0 and h > 0 then io.write("hat ", hat.name, " ", even(x), " ", even(y), " ", math.max(2, even(w)), " ", math.max(2, even(h)), " ", palette[c], "\n") end end
hat.art = function(s, x, y, u, ...) local c = { ... }; for _, q in ipairs(s.f) do hat.R(x + q[1] * u, y + q[2] * u, q[3] * u, q[4] * u, c[q[5]]) end end
local stage = F.scenes(hat)
for _, name in ipairs(NAMES) do
  hat.name = name; stage.set(0, name, true)
  if stage.hatted() then stage.hat({ L = 0, R = 88, cx = 44, top = 0, rot = 0, face = 1, side = 0, k = 1 }, 1) end
end
