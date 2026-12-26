-- Festival weeks: the dates, what stands beside the clock and makes way, and the visitor in the sky. The hat at Christmas: hat.lua.
-- In three parts that run at once, see test.sh: KIND=sky draws everything under every sky, KIND=hats hops in every hat, otherwise the rest.
local part = os.getenv("KIND")
local ALL = { "birthday", "spring", "midautumn", "christmas", "halloween", "easter", "valentine", "koinobori", "coder" }
local n = 0
local function eq(a, b, what) n = n + 1; if a ~= b then error(("%s: expected %s, got %s"):format(what, tostring(b), tostring(a)), 2) end end
local function show(p) p.mood = p.mood or "idle"; p.kind = p.kind or "cloudy"; p.seconds = p.seconds or 80000; return SIM.json("POST", "/api/show", { page = 1, preview = p }) end
local function till(s) while time.getlocal().sec ~= s do SIM.run(250) end end

if part == "sky" then
  SIM.date = { hour = 14, min = 28, mon = 6, day = 28 }
  local load = dofile                                       -- no story by chance: some have props that come from above
  dofile = function(p)
    if not p:find("skits.lua", 1, true) then return load(p) end
    return function(K) local acts, timed = load(p)(K); for _, s in ipairs(acts) do s.when = function() return false end end return acts, timed end
  end
  dofile("/sd/apps/clawd-cubic/main.lua"); SIM.run(1000)
  -- By day and by night, and off the top edge. Snow falls from there and his umbrella reaches it.
  for _, name in ipairs(ALL) do for _, kind in ipairs({ "clear", "partly", "fog", "rain", "storm", "snow", "lost" }) do
    till(3); eq(show({ festival = name, kind = kind ~= "lost" and kind or "clear", lost = kind == "lost", hour = #kind % 2 == 0 and 22 or 12 }).ok, true, name)
    for _ = 1, 50 do SIM.run(550); n = n + 1; if kind ~= "snow" and kind ~= "rain" and SIM.frame:sub(1, 640):find("[^\0]") then error("touches the top edge: " .. name .. " " .. kind) end end
    eq(SIM.ok().festival.name, name, "on screen")
  end end
elseif part == "hats" then
  SIM.date = { hour = 14, min = 28, mon = 6, day = 28 }
  dofile("/sd/apps/clawd-cubic/main.lua"); SIM.run(1000)
  -- A hat stays on the screen as he hops, whatever the hop and whether he works or not.
  for _, name in ipairs(ALL) do for _, o in ipairs({ { skit = "spin" }, { mood = "working", tool = "pen" } }) do
    o.festival = name; till(50); show(o); till(58); local up = 0
    for _ = 1, 100 do SIM.run(50); if SIM.ok().doing.hop then up = up + 1 end; if SIM.frame:sub(1, 640):find("[^\0]") then error("a hop off the screen: " .. name .. " " .. (o.skit or o.mood)) end end
    n = n + 1; assert(up > 5, "he hopped")
  end end
else

local F = dofile("/sd/apps/clawd-cubic/festivals.lua")
-- The lunar dates were checked against exact new moons in Beijing time; the New Years of 2027 and 2030 are the ones that formulas get wrong.
local own
local function on(y, m, d, name, day, big) local a, b, c = F.at(y, m, d, own); local at = tostring(y) .. "-" .. m .. "-" .. d; eq(a, name, at); eq(b, day, at .. " day"); eq(c, big, at .. " big") end
on(2026, 10, 17); on(2026, 10, 18, "coder", -6, false); on(2026, 10, 24, "coder", 0, true); on(2026, 10, 25, "halloween", -6, false); on(2026, 10, 30, "halloween", -1, false); on(2026, 10, 31, "halloween", 0, true); on(2026, 11, 1)
on(2026, 12, 19); on(2026, 12, 20, "christmas", -5, false); on(2026, 12, 23, "christmas", -2, false); on(2026, 12, 24, "christmas", -1, true); on(2026, 12, 25, "christmas", 0, true); on(2026, 12, 26, "christmas", 1, false); on(2026, 12, 27)
on(2026, 2, 15); on(2026, 2, 16, "spring", -1, true); on(2026, 2, 17, "spring", 0, true); on(2026, 2, 22, "spring", 5, false); on(2026, 2, 23)
on(2027, 2, 4); on(2027, 2, 5, "spring", -1, true); on(2027, 2, 6, "spring", 0, true); on(2030, 2, 3, "spring", 0, true); on(2028, 1, 31, "spring", 5, false); on(2033, 2, 1, "spring", 1, false); on(2050, 1, 23, "spring", 0, true)
on(2027, 4, 28); on(2027, 4, 29, "koinobori", -6, false); on(2027, 5, 5, "koinobori", 0, true); on(2027, 5, 6)
on(2026, 9, 18); on(2026, 9, 19, "midautumn", -6, false); on(2026, 9, 25, "midautumn", 0, true); on(2027, 9, 15, "midautumn", 0, true); on(2028, 10, 3, "midautumn", 0, true); on(2050, 9, 30, "midautumn", 0, true)
for _, q in ipairs({ { 2026, 4, 5 }, { 2027, 3, 28 }, { 2028, 4, 16 }, { 2029, 4, 1 }, { 2030, 4, 21 }, { 2035, 3, 25 }, { 2038, 4, 25 } }) do on(q[1], q[2], q[3], "easter", 0, true) end
on(2051, 2, 1); on(2051, 10, 31, "halloween", 0, true); on(1970, 1, 2); on(nil, 1, 1)      -- past the tables, and before the clock is set
-- Weeks that overlap: a big day first, then the nearer one, then the one still to come.
on(2027, 2, 9, "spring", 3, false); on(2027, 2, 10, "valentine", -4, false); on(2027, 2, 11, "valentine", -3, false); on(2027, 2, 14, "valentine", 0, true)
on(2037, 2, 14, "spring", -1, true); on(2048, 2, 14, "spring", 0, true)      -- New Year's Eve and New Year's Day on Valentine's
-- A birthday, from the settings.
own = "05-20"; on(2027, 5, 13); on(2027, 5, 14, "birthday", -6, false); on(2027, 5, 20, "birthday", 0, true); on(2027, 5, 21)
own = "01-03"; on(2026, 12, 28, "birthday", -6, false); on(2027, 1, 3, "birthday", 0, true)      -- over New Year
own = "12-25"; on(2026, 12, 24, "christmas", -1, true); on(2026, 12, 25, "birthday", 0, true)
own = "02-29"; on(2028, 2, 29, "birthday", 0, true); on(2027, 3, 1, "birthday", 0, true); own = ""; on(2027, 5, 20); own = nil
local M = dofile("/sd/apps/clawd-cubic/moon.lua")
local function noon(y, m, d) local z = y - 1; local t = 0; for k = 1, m - 1 do t = t + ({ 31, y % 4 == 0 and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[k] end return 86400 * (365 * (y - 1970) + z // 4 - z // 100 + z // 400 - 477 + t + d - 1) + 4 * 3600 end      -- in Beijing
for y = 2026, 2050 do                                       -- a week each; New Year at a new moon and Mid-Autumn at a full one, Easter on a Sunday
  local days, day = {}, {}
  for m = 1, 12 do for d = 1, ({ 31, (y % 4 == 0) and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[m] do
    local name, k = F.at(y, m, d); if name then days[name] = (days[name] or 0) + 1; if k == 0 then day[name] = { m, d } end end
  end end
  for _, name in ipairs({ "midautumn", "christmas", "halloween", "easter", "koinobori", "coder" }) do eq(days[name], 7, name .. " " .. y) end
  n = n + 1; assert(days.spring >= 4 and days.spring + (days.valentine or 0) <= 14, "New Year and Valentine's " .. y)
  if y < 2038 then                                          -- 32-bit seconds end there
    local p, q = M.at(noon(y, table.unpack(day.spring))), M.at(noon(y, table.unpack(day.midautumn)))
    n = n + 2; assert(p < 0.03 or p > 0.97, "no new moon at New Year " .. y .. ": " .. p); assert(q > 0.44 and q < 0.54, "no full moon at Mid-Autumn " .. y .. ": " .. q)
    eq((noon(y, table.unpack(day.easter)) // 86400 + 4) % 7, 0, "Easter Sunday " .. y)
  end
end

-- On the running app, by the calendar.
SIM.wx = { temp = 8, code = 3 }                             -- overcast: grey and white
SIM.date = { hour = 14, min = 28, mon = 10, day = 28 }
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(2500)
local function colour(v) return string.pack("<I2", (v >> 16 & 255) >> 3 << 11 | (v >> 8 & 255) >> 2 << 5 | (v & 255) >> 3) end
local RUST, AMBER, GRAPE, RED, PINE = colour(0xD0641C), colour(0xFF9A2E), colour(0x8A5CE6), colour(0xFF5548), colour(0x2F8F5B)
local function count(c, x0, y0, x1, y1) local f, k = SIM.frame, 0; for y = y0, y1 - 1 do for x = x0, x1 - 1 do local i = (y * 320 + x) * 2 + 1; if f:sub(i, i + 1) == c then k = k + 1 end end end return k end
local function left(c) return count(c, 0, 132, 54, 200) end
local function right(c) return count(c, 266, 132, 320, 200) end
local function fest() return SIM.ok().festival end
eq(fest().name, "halloween", "by the calendar"); eq(fest().day, -3, "three days to go"); eq(fest().big, false, "not yet")
n = n + 2; assert(left(AMBER) > 100, "a small pumpkin"); assert(right(RUST) > 200, "a lantern")
eq(count(GRAPE, 0, 0, 320, 132), 0, "no hat before the day"); SIM.date.day = 31; SIM.run(500); eq(fest().big, true, "the day itself"); n = n + 1; assert(count(GRAPE, 0, 0, 320, 132) > 700, "a witch's hat")
SIM.date.mon, SIM.date.day = 11, 1; SIM.run(500); eq(fest(), nil, "over"); eq(right(RUST), 0, "all cleared away")
SIM.date.year, SIM.date.mon, SIM.date.day = 2027, 2, 6; SIM.run(1500); eq(fest().name, "spring", "a movable one"); n = n + 1; assert(left(RED) > 150 and right(RED) > 150, "two lanterns")

-- Previews: any festival on any day, and none during one.
eq(show({ festival = "christmas", day = -3 }).ok, true, "preview"); SIM.run(1500); eq(fest().name, "christmas", "previewed"); eq(fest().big, false, "an ordinary day of it"); n = n + 1; assert(right(PINE) > 40, "a tree")
eq(show({ festival = "christmas" }).ok, true, "the day itself"); SIM.run(500); eq(fest().big, true, "when no day is given")
eq(show({ festival = "tuesday" }).ok, false, "unknown"); eq(show({ festival = 5 }).ok, true, "nonsense is ignored"); SIM.run(500); eq(fest().name, "spring", "back to the calendar")
show({ festival = false }); SIM.run(500); eq(fest(), nil, "none")

-- They make way for the wall and the cups, each on its own side, and go down with the clock.
local function turnip(p) p.festival = "halloween"; show(p); SIM.run(2500) end
turnip({ mood = "working", tool = "pen", turn = 10 }); n = n + 1; assert(left(AMBER) > 100 and right(RUST) > 200, "both stay for a short turn")
turnip({ mood = "working", tool = "pen", turn = 10, plan = { 2, 5 } }); eq(left(AMBER), 0, "the wall needs the left"); n = n + 1; assert(right(RUST) > 200, "but not the right")
turnip({ mood = "working", tool = "pen", turn = 700 }); eq(right(RUST), 0, "the cups need the right"); n = n + 1; assert(left(AMBER) > 100, "but not the left")
turnip({ mood = "waiting" }); eq(left(AMBER) + right(RUST), 0, "down with the clock")
turnip({}); n = n + 1; assert(left(AMBER) > 100 and right(RUST) > 200, "and up again")
show({ festival = "halloween", skit = "peek" }); SIM.run(3000); eq(SIM.ok().skit, "peek", "he hides"); n = n + 1; assert(left(AMBER) > 100 and right(RUST) > 200, "the pumpkins do not")

-- The visitor: a ghost, three seconds after the festival comes on. It leaves when there is work.
local PINK = colour(0xFF7E9C)                                -- its cheeks
local function ghost() return count(PINK, 60, 10, 160, 132) > 20 end
show({ festival = false }); SIM.run(500); show({ festival = "halloween", day = -2 }); SIM.run(2000); eq(ghost(), false, "not yet"); SIM.run(5000); eq(ghost(), true, "there it is")
show({ festival = "halloween", day = -2, mood = "thinking" }); SIM.run(1500); eq(ghost(), false, "gone when he has to think")
show({ festival = "halloween", day = -2 }); SIM.run(1500)
local function visits(day) show({ festival = false }); SIM.run(500); show({ festival = "halloween", day = day }); local k, was = 0, false; for _ = 1, 240 do SIM.run(500); SIM.date.min = millis() // 60000 % 59 + 1; local g = ghost(); if g and not was then k = k + 1 end; was = g end return k end
local few, many = visits(-2), visits(0); n = n + 1; assert(few >= 1 and few <= 3 and many > few, "more of them on the day itself: " .. few .. ", " .. many)

-- The birthday from the settings page.
SIM.json("POST", "/api/show", { preview = false }); SIM.date.year, SIM.date.mon, SIM.date.day = 2027, 6, 18; SIM.run(500); eq(fest(), nil, "nothing on")
local function set(v) SIM.json("POST", "/api/config", { birthday = v }); SIM.run(500); return SIM.ok().config.birthday end
eq(set("6-20"), "06-20", "kept as month-day"); eq(fest().name, "birthday", "two days to go"); eq(fest().day, -2, "two days")
for _, bad in ipairs({ "13-1", "2-30", "0-5", "4-31", "soon", "2000-06-20", 620 }) do eq(set(bad), "06-20", "ignored: " .. bad) end
eq(sjson.decode(file.getcontents("/sd/apps/clawd-cubic/data.json")).cfg.birthday, "06-20", "saved"); eq(set("2-29"), "02-29", "a leap day"); eq(set(""), "", "none"); eq(fest(), nil, "and no cake")

end
io.write("ok ", n, " festival checks", part ~= "festivals" and " " .. (part or "") or "", "\n")
