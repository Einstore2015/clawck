-- The moon: the formula against the real one, the forecast's figure when there is one, and a picture for each phase.
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
local function near(a, b, by, what) n = n + 1; if math.abs((a - b + 0.5) % 1 - 0.5) > by then error(("%s: expected %.4f, got %.4f"):format(what, b, a), 2) end end
local M = dofile("/sd/apps/clawd-cubic/moon.lua")

-- Two hours off at most. The first four are the new and full moons around New Year 2027.
for _, q in ipairs({ { 1796777520, 1.0000 }, { 1798075680, 0.4999 }, { 1799353440, 0.0000 }, { 1800620220, 0.5000 }, { 1907779260, 0.5000 }, { 1993896000, 0.2648 }, { 2142309600, 0.4168 } }) do near(M.at(q[1]), q[2], 0.0028, "formula at " .. q[1]) end
local t0, was, seen = 1798117431, nil, {}
for h = 0, 24 * 60 do                                       -- two months, hour by hour: never back, never a leap
  local p = M.at(t0 + h * 3600); if was then n = n + 1; assert((p - was) % 1 < 0.003, "smooth at hour " .. h) end
  was = p; seen[M.step(p)] = true
end
for k = 0, 7 do eq(seen[k], true, "phase " .. k .. " comes up") end
eq(M.step(0.99), 0, "almost new"); eq(M.step(0.06), 0, "just new"); eq(M.step(0.07), 1, "a crescent"); eq(M.step(0.5), 4, "full")

-- Pictures: lit from the right while it grows, from the left while it wanes.
local lit = {}
for k = 0, 7 do
  local rows, left, right = {}, 0, 0
  for r in M.rows(k):gmatch("%d+") do rows[#rows + 1] = r; for i = 1, #r do if r:sub(i, i):find("[12]") then if i <= #r // 2 then left = left + 1 else right = right + 1 end end end end
  eq(#rows, #rows[1], "square"); lit[k] = left + right
  if k > 0 and k < 4 then n = n + 1; assert(right > left, "growing on the right " .. k) elseif k > 4 then n = n + 1; assert(left > right, "waning on the left " .. k) end
  if k == 2 then eq(left, 0, "half") elseif k == 6 then eq(right, 0, "half") end
end
eq(lit[0], 0, "new is dark"); eq(M.rows(4):find("3"), nil, "full has no dark side")
for k = 1, 3 do eq(lit[k], lit[8 - k], "same light both ways"); n = n + 1; assert(lit[k] > lit[k - 1] and lit[k] < lit[4], "grows " .. k) end

-- Which figure is used. weather.lua on its own, so that hours can pass without drawing them.
local W = dofile("/sd/apps/clawd-cubic/weather.lua")
local function now() return M.phase(time.get(), W.lunar()) end
local function by() return select(2, now()) end
local function pass(ms, wx) SIM.wx = wx or SIM.wx; sleep(ms); W.tick("北京"); SIM.run(700) end
SIM.date = { hour = 21, min = 0, mon = 12, day = 24 }
pass(0, { offline = true }); eq(by(), "formula", "no network"); near(now(), M.at(time.get()), 0.0001, "formula")
pass(61000, { temp = 8, code = 0, moon = { 0.2, 0.24, 0.28 } })
eq(W.ok, true, "forecast in"); eq(by(), "forecast", "the forecast's own"); near(now(), 0.2 + 0.04 * 9 / 24, 0.001, "carried on from noon")
pass(1260000, { temp = 8, code = 0, moon = { 0.98, 0.02, 0.06 } }); near(now(), 0.995, 0.001, "over the new moon")
for _, bad in ipairs({ {}, { "x", "y" }, { 0.5 } }) do
  pass(1260000, { temp = 8, code = 0, moon = bad }); eq(W.ok, true, "weather without a moon"); eq(W.error, nil, "and no complaint"); eq(by(), "formula", "no usable figure")
end
pass(1260000, { temp = 8, code = 0, moon = { 0.2, 0.24, 0.28 } }); eq(by(), "forecast", "back again")
pass(7200000, { offline = true }); eq(by(), "forecast", "a forecast lasts a while"); near(now(), 0.2 + 0.04 * 11 / 24, 0.001, "and moves on")
pass(3700000); eq(by(), "formula", "a stale one is dropped"); near(now(), M.at(time.get()), 0.0001, "formula again")

-- On the running app: first without a network, then with one.
SIM.wx = { offline = true }
dofile("/sd/apps/clawd-cubic/main.lua")
local function moon() return SIM.ok().moon end
SIM.run(3000); eq(moon().by, "formula", "app without a network"); near(moon().phase, M.at(time.get()), 0.001, "app formula")

-- On screen, as a preview.
SIM.wx = { temp = 8, code = 0 }; SIM.run(65000); eq(moon().by, "forecast", "app with a forecast"); near(moon().phase, 0.505 + 0.039 * 9 / 24, 0.001, "app forecast")
local function colour(v) return string.pack("<I2", (v >> 16 & 255) * 0.82 // 1 >> 3 << 11 | (v >> 8 & 255) * 0.82 // 1 >> 2 << 5 | (v & 255) * 0.82 // 1 >> 3) end
local LIT = colour(0xFFF3CC)
local count = {}
for k = 0, 7 do
  eq(SIM.json("POST", "/api/show", { page = 1, preview = { kind = "clear", hour = 22, mood = "idle", moon = k / 8, seconds = 60 } }).ok, true, "preview"); SIM.run(600)
  eq(moon().by, "preview", "previewed"); near(moon().phase, k / 8, 0.0001, "previewed")
  local f, c = SIM.frame, 0
  for i = 1, #f, 2 do if f:sub(i, i + 1) == LIT then c = c + 1 end end
  count[k] = c
end
eq(count[0], 0, "nothing lit at new moon"); for k = 1, 4 do n = n + 1; assert(count[k] > count[k - 1], "more light " .. k) end; for k = 5, 7 do eq(count[k] < count[k - 1], true, "less light " .. k) end
SIM.json("POST", "/api/show", { preview = false }); SIM.run(500); eq(moon().by, "forecast", "preview over")
io.write("ok ", n, " moon checks\n")
