-- Festival weeks: which one it is today, and what it looks like.
-- To add one: a line in LIST for its dates, and an entry in scenes() for its looks.
local M = {}

------------------------------------------------------------ dates
-- on = f(year, own): month and day. Any rule will do: a fixed date, "the fourth Thursday of November", or a table. own: the birthday in the settings.
-- from, to: the days of its week, counted from that day. eve: the first of the big days, which run up to the day itself.
local function fixed(m, d) return function() return m, d end end
-- Lunar New Year, 2026 to 2050, as month * 100 + day. Not worked out from moon.lua: the new moon of 2027 comes four minutes
-- before midnight in Beijing and that of 2030 seven minutes after, so a formula that is an hour off gets the day wrong.
local LUNAR = { 217, 206, 126, 213, 203, 123, 211, 131, 219, 208, 128, 215, 204, 124, 212, 201, 122, 210, 130, 217, 206, 126, 214, 202, 123 }
-- The 15th day of the 8th lunar month, checked in the same way.
local AUTUMN = { 925, 915, 1003, 922, 912, 1001, 919, 908, 927, 916, 1004, 924, 913, 1002, 920, 910, 928, 917, 1005, 925, 915, 1004, 922, 911, 930 }
local function listed(t) return function(y) local v = t[y - 2025]; if v then return v // 100, v % 100 end end end
local function easter(y)                                   -- the Sunday after the first full moon of spring, by the church's reckoning
  local a, b, c = y % 19, y // 100, y % 100
  local h = (19 * a + b - b // 4 - (b - (b + 8) // 25 + 1) // 3 + 15) % 30
  local l = (32 + 2 * (b % 4) + 2 * (c // 4) - h - c % 4) % 7
  local n = h + l - 7 * ((a + 11 * h + 22 * l) // 451) + 114
  return n // 31, n % 31 + 1
end
local function birthday(_, own) local m, d = (own or ""):match("^(%d+)%-(%d+)$"); return tonumber(m), tonumber(d) end

-- The first in the list wins where big days fall together.
local LIST = {
  { name = "birthday", on = birthday, from = -6, to = 0 },
  { name = "spring", on = listed(LUNAR), from = -1, to = 5, eve = -1 },
  { name = "midautumn", on = listed(AUTUMN), from = -6, to = 0 },
  { name = "christmas", on = fixed(12, 25), from = -5, to = 1, eve = -1 },
  { name = "halloween", on = fixed(10, 31), from = -6, to = 0 },
  { name = "easter", on = easter, from = -6, to = 0 },
  { name = "valentine", on = fixed(2, 14), from = -6, to = 0 },
  { name = "koinobori", on = fixed(5, 5), from = -6, to = 0 },      -- Children's Day in Japan, and the Golden Week before it
  { name = "coder", on = fixed(10, 24), from = -6, to = 0 },         -- 1024, the programmers' day in China
}
local function number(y, m, d)                             -- days on one long count
  if m < 3 then y, m = y - 1, m + 12 end
  return 365 * y + y // 4 - y // 100 + y // 400 + (153 * m - 457) // 5 + d
end
local function big(f, day) return day >= (f.eve or 0) and day <= 0 end

-- The festival of a date: its name, days from the day itself (-6 is six days to go), whether it is a big day. nil: an ordinary day.
-- Where weeks overlap, a big day comes first, then the festival that is nearer, then the one still to come.
function M.at(y, m, d, own)
  if not y then return end
  local today, best, day, rank = number(y, m, d), nil, nil, 99
  for _, f in ipairs(LIST) do
    for Y = y - 1, y + 1 do                                 -- a week may run over New Year
      local mon, date = f.on(Y, own)
      local k = mon and today - number(Y, mon, date)
      if k and k >= f.from and k <= f.to then
        local r = big(f, k) and -1 or math.abs(k) + (k > 0 and 0.5 or 0)
        if r < rank then best, day, rank = f, k, r end
      end
    end
  end
  if best then return best.name, day, rank < 0 end
end
-- The same for a preview by name.
function M.named(name, day) for _, f in ipairs(LIST) do if f.name == name then return name, day, big(f, day) end end end

------------------------------------------------------------ looks
-- All week: something on either side of the clock, and now and then a visitor in the sky. On the big days he dresses up and it comes more often.
-- Each entry is a function, called when its week begins: only the pictures of one festival are held in memory. It returns
-- { left = f(t), right = f(t), sky = f(a, n, away, moonlit), dur, hat = f(B, t), hangs, cap = colour of his nightcap }
--   left and right draw with put() and box(), which stop at the ground; a: seconds since the visitor came, n: how many came before
--   away: 0 to 1, he has something else to do and it leaves; moonlit: the moon is in the sky; hat and cap are for the big days, and a hat keeps his head busy
--   hangs: how far the hat comes down from the top of his head, 4 pixels if it is not given
function M.scenes(K)
  local R, art, shape, seed, C, TOP, BOT = K.R, K.art, K.shape, K.seed, K.C, K.TOP, K.BOT
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, WINE, PINK, LEAF, PINE, WOOD, RUST, GRAPE, PLUM, CREAM =
    C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.WINE, C.PINK, C.LEAF, C.PINE, C.WOOD, C.RUST, C.GRAPE, C.PLUM, C.CREAM
  local STEEL, SLATE, BLUE, SOOT, TAN = C.STEEL, C.SLATE, C.BLUE, C.SOOT, C.TAN
  local kit = K.kit; local props = kit.props(K)
  local clamp, sm = kit.clamp, kit.sm
  local sunk = 0                                           -- how far the side being drawn has gone into the ground
  local function box(x, y, w, h, c) y = y + sunk; if y < BOT then R(x, y, w, min(h, BOT - y), c) end end
  local function put(s, x, y, c, u) u = u or 2; for _, q in ipairs(s.f) do box(x + q[1] * u, y + q[2] * u, q[3] * u, q[4] * u, c[q[5]]) end end
  -- In the sky, with a black rim, so that it stands out from sun and clouds; behind the clock, and off the top edge of the screen.
  -- s: a sprite, which is a shape that knows its outline, or a list of { sprite, dx, dy }.
  local function sprite(str) local s = shape(str); s.rim = shape((str:gsub("[1-9]", "1"))); return s end
  local function fly(s, x, y, c, u)
    for pass = 1, 2 do
      local rim = pass == 1 and 2 or 0
      for _, p in ipairs(s.f and { { s, 0, 0 } } or s) do for _, q in ipairs((pass == 1 and p[1].rim or p[1]).f) do
        local Y = y + p[3] + q[2] * u
        local y0, y1 = max(6, Y - rim), min(TOP, Y + q[4] * u + rim)
        if y1 > y0 then R(x + p[2] + q[1] * u - rim, y0, q[3] * u + rim * 2, y1 - y0, rim > 0 and 0 or c[q[5]]) end
      end end
    end
  end
  -- Several of them, one after another, from behind the clock up and away. each = f(k, x, y)
  local function rise(a, away, n, each)
    for k = 0, n - 1 do
      local b = (a - k * 0.9) / 5
      if b > 0 and b < 1 then each(k, 60 + k * 37 % 88 + sin(b * 6 + k) * 6, TOP + 4 - b * 150 + away * 140) end
    end
  end
  -- A hat 7 cells high: its last row lies on his forehead. From behind it is mirrored, and in a tumble it comes off and sails along.
  local function hat(str, dx) return { [1] = shape(str), [-1] = shape((str:gsub("%d+", string.reverse))), dx = dx } end
  local function wear(h, B, c1, c2, c3)
    local u, m = 4 * B.k, B.face < 0 and -1 or 1
    local x, y = B.L + h.dx * u, B.top - 6 * u - (B.rot > 0 and 10 or 0)
    art(h[m], x, y, u, c1, c2, c3)
    return x, y, u, m
  end

  local S = {}
  ---------------------------------------- Halloween: jack-o'-lanterns, and a ghost behind the clock
  --- @section festivals
  --- @action halloween
  --- @en A jack-o'-lantern glows, and a little ghost comes up from behind the clock. On the day, a witch's hat. | Halloween, October 25–31
  --- @zh 南瓜灯亮着，小幽灵从时钟后面冒出来。当天戴女巫帽。 | 万圣节，10 月 25～31 日
  --- @film 10-31
  function S.halloween()
    local JACK = shape([[0000000044000000 0000000440000000 0002221221222000 0222212222122220 0111111111111110 1113111111113111 1133311111133311
      1333331111333331 1111111331111111 1111111111111111 1331331331331331 1133333333333311 0111331331331110 0001111111111000]])
    local TINY = shape("000000440000 000004400000 001121121100 011211112110 112111111211 112111111211 112111111211 011211112110 001121121100")
    local GHOST = { sprite("001111100 011111110 111111111 113311331 113311331 111111111 141111141 111133111 111111111 111111112 121112112 020002002"),
      sprite("001111100 011111110 111111111 113311331 113311331 111111111 141111141 111133111 111111111 211111111 211211121 200200020") }
    local WITCH = hat("00000000000000000111000000 00000000000111111120000000 00000000001111111200000000 00000000011111111120000000 00000000033333333330000000 00000000111111111112000000 11111111111111111111111111", -2)
    return { dur = 11, cap = GRAPE,
      right = function(t)
        local lit = seed[floor(t * 7) % 60 + 1][1] > 0.22 and GOLD or CREAM      -- a candle inside
        put(JACK, 269, BOT - 28, { RUST, AMBER, lit, PINE })
      end,
      left = function() put(TINY, 24, BOT - 18, { AMBER, RUST, GOLD, PINE }) end,
      sky = function(a, n, away)                             -- up from behind the clock, a look around, and down again
        local up = sm(a, 0, 1.6) * (1 - sm(a, 9.4, 11)) * (1 - away)
        if up > 0 then fly(GHOST[floor(a * 3) % 2 + 1], 94 + sin(a * 0.8 + n) * 14, TOP - up * 74 + sin(a * 2.1) * 4 * up, { WHITE, SOFT, 0, PINK }, 4) end
      end,
      hat = function(B) local x, y, u, m = wear(WITCH, B, GRAPE, PLUM, AMBER); R(x + (m > 0 and 12 or 11) * u, y + 4 * u, 3 * u, u, GOLD) end }
  end

  ---------------------------------------- Christmas: a tree, presents, and the sleigh
  --- @action christmas
  --- @en A tree and presents, and Santa's sleigh flies past. A Santa hat on the 24th and 25th. | Christmas, December 20–26
  --- @zh 圣诞树和礼物摆在两边，圣诞老人驾着雪橇飞过。24、25 日戴圣诞帽。 | 圣诞节，12 月 20～26 日
  --- @film 12-25
  function S.christmas()
    local TREE = shape([[00000000100000000 00000001110000000 00000011111000000 00000111111100000 00000211111200000 00000011111000000 00000111111100000 00001111111110000 00011111111111000
      00022111111122000 00000111111100000 00001111111110000 00011111111111000 00111111111111100 01111111111111110 02221111111112220 00000003330000000 00000003330000000 00000003330000000]])
    local STAR = shape("00100 11111 01110 01010")
    local GIFT = shape("0033003300 0003333000 1111331111 2222332222 1111331111 1111331111 1111331111")
    local BOX = shape("111113311111 222223322222 111113311111 111113311111 333333333333 111113311111 111113311111")
    local LIGHTS = { { 8, 3 }, { 6, 7 }, { 10, 8 }, { 4, 13 }, { 8, 12 }, { 12, 14 }, { 7, 15 } }
    local SLEIGH = sprite([[0000000000000000000000000202000 0022000000000000000000000020200 0222200000000000000000000022000 0222211000001000000000000222200 4111111100011000220000022200000
      4111111111111333332222222200000 0111111111110000022222222000000 0011111111100000020020020200000 3003003003000000020020020020000 0333333333330000000000000000000]])
    local SANTA = hat("0000000001111110000000 0000000011111111110000 0000000111111111111000 0000001111111113111100 0000011111111133111100 0002222222222222000000 0002222222222222000000", 0)
    return { dur = 9, cap = RED,
      right = function(t)
        put(TREE, 268, BOT - 38, { LEAF, PINE, WOOD })
        for i, q in ipairs(LIGHTS) do local on = floor(t * 1.5 + i * 0.5) % 2 == 0; box(268 + q[1] * 2, BOT - 38 + q[2] * 2, 2, 2, on and ({ RED, GOLD, CYAN, PINK })[i % 4 + 1] or WHITE) end
        put(STAR, 280, BOT - 44, { GOLD })
      end,
      left = function() put(BOX, 22, BOT - 14, { GRAPE, PLUM, GOLD }); put(GIFT, 26, BOT - 28, { RED, WINE, GOLD }) end,
      sky = function(a, _, away)
        local x, y = -70 + a / 9 * 400, 66 - sm(a, 0, 5) * 56 + sin(a * 5) * 2 - away * 90      -- over his hat
        for k = 1, 7 do local w = seed[k]; if (a * 2 + w[1]) % 1 > 0.3 then R(x - k * 9 - w[2] * 6, y + 12 + w[3] * 12, 2, 2, k % 2 == 0 and WHITE or GOLD) end end
        fly(SLEIGH, x, y, { RED, TAN, GOLD, TAN }, 2)
      end,
      hat = function(B, t)
        local x, y, u, m = wear(SANTA, B, RED, WHITE, WINE)
        R(x + (m > 0 and 17 or 2) * u, y + 5 * u + (sin(t * 2.2) > 0 and 2 or 0), 3 * u, 3 * u, WHITE)      -- the bobble
      end }
  end

  ---------------------------------------- Lunar New Year: lanterns, and fireworks
  --- @action spring
  --- @en Lanterns hang on both sides of the clock, and fireworks go off in the sky. | Lunar New Year, from the eve to the 6th day of the new year
  --- @zh 时钟两边挂上灯笼，天上放烟花。 | 春节，除夕到初六
  --- @film 2027-2-6
  function S.spring()
    local LANTERN = shape("000033333000 000333333300 001121112110 011211121121 112111211121 112111211121 112111211121 011211121121 001121112110 000333333300 000033333000")
    local BLOOM = { { 116, 50 }, { 140, 74 }, { 284, 62 }, { 128, 44 }, { 104, 84 } }
    local function lantern(t, x, dir)                        -- from a pole on the outside
      local pole = x + (dir > 0 and 28 or -6)
      box(pole, BOT - 62, 2, 62, WOOD); box(dir > 0 and x + 10 or pole, BOT - 62, 20, 2, WOOD)
      local s = floor(sin(t * 1.3 + dir) * 1.4 + 0.5) * 2
      box(x + 11, BOT - 60, 2, 6, GOLD); put(LANTERN, x + s / 2, BOT - 54, { RED, WINE, GOLD })
      for i = 0, 2 do box(x + 8 + i * 4 + s, BOT - 32, 2, i == 1 and 14 or 10, i == 1 and GOLD or RED) end
    end
    return { dur = 5.5, cap = RED,
      right = function(t) lantern(t, 270, 1) end,
      left = function(t) lantern(t, 24, -1) end,
      sky = function(a, n, away)
        if away > 0 then return end
        for k = 0, 2 do
          local p, b = BLOOM[(n * 3 + k) % #BLOOM + 1], a - k * 1.3
          local c = ({ RED, GOLD, CYAN, MINT, PINK })[(n + k * 2) % 5 + 1]
          if b > 0 and b < 0.7 then local q = 1 - (1 - b / 0.7) ^ 2; for i = 0, 2 do local y = TOP - (TOP - p[2]) * q + i * 6; if y < TOP - 4 then R(p[1], y, 2, 4, i == 0 and WHITE or AMBER) end end
          elseif b >= 0.7 and b < 2.4 then
            local q = (b - 0.7) / 1.7
            local r, z = 38 * (1 - (1 - q) ^ 3), q < 0.5 and 4 or 2
            for i = 1, 12 do if q < 0.65 or (i + floor(b * 12)) % 2 == 0 then
              local g = i * PI / 6
              R(p[1] + cos(g) * r, p[2] + sin(g) * r + q * q * 14, z, z, q < 0.12 and WHITE or c)
              if i % 2 == 0 then R(p[1] + cos(g) * r * 0.55, p[2] + sin(g) * r * 0.55 + q * q * 10, z, z, GOLD) end
            end end
          end
        end
      end }
  end

  ---------------------------------------- Valentine's Day: a rose, chocolates, and hearts
  local function heart() return sprite("0110110 1111111 1211111 1111111 0111110 0011100 0001000") end
  --- @action valentine
  --- @en A rose, a box of chocolates and hearts floating up. On the day, a headband with hearts on springs. | Valentine's Day, February 8–14
  --- @zh 一枝玫瑰，一盒巧克力，爱心往天上飘。当天戴弹簧爱心发箍。 | 情人节，2 月 8～14 日
  --- @film 2027-2-14
  function S.valentine()
    local HEART = heart()
    local ROSE = shape([[00011111000 00122222100 01211112210 01212212210 01221122210 01122221110 00111111100 00031113000 00000300000 00000300000 00330300000 03443300000 00344300000
      00033303300 00000334430 00000344300 00000333000 00000300000 00055555000 00566666700 00566666700 00566666700 00566666700 00056667000 00055555000]])
    local CHOCS = shape([[001111000111100 012222101222210 122222212222221 122222222222221 122222222222221 122222222222221 012222222222210 001222222222100 000122222221000
      000012222210000 000001222100000 000000121000000 000000010000000]])
    return { dur = 10, cap = PINK,
      right = function(t)
        put(ROSE, 274, BOT - 50, { RED, WINE, LEAF, PINE, WHITE, CYAN, BLUE })
        local c = t % 9; if c > 5 then local q = c - 5; box(276 + sin(q * 3) * 4, BOT - 40 + q * 10, 4, 2, RED) end      -- a petal comes down
      end,
      left = function()
        put(CHOCS, 20, BOT - 26, { PINK, WINE })
        for i, q in ipairs({ { 5, 6 }, { 21, 6 }, { 13, 8 }, { 8, 14 }, { 18, 14 } }) do box(20 + q[1], BOT - 26 + q[2], 6, 4, i % 2 == 0 and WOOD or CREAM); box(20 + q[1], BOT - 26 + q[2], 2, 2, i % 2 == 0 and TAN or WHITE) end
      end,
      sky = function(a, _, away) rise(a, away, 6, function(k, x, y) fly(HEART, x, y, { k % 2 == 0 and PINK or RED, WHITE }, k % 3 == 0 and 4 or 2) end) end,
      hat = function(B, t)                                 -- hearts on springs
        local k, y, z = B.k, B.top - (B.rot > 0 and 10 or 0), B.k < 1 and 2 or 2 * floor(B.k + 0.8)
        R(B.L + 8 * k, y - 4 * k, 72 * k, 4 * k, PINK)
        for s = -1, 1, 2 do
          local x, w = B.cx + s * 24 * k, sin(t * 3 + s) * 4 * k
          for i = 0, 3 do R(x + (i % 2 * 2 - 2) * k + w * i / 4, y - (7 + i * 2) * k, 4 * k, 2, SOFT) end
          art(HEART, x + w - 3.5 * z, y - 11 * k - 6 * z, z, RED, WHITE)
        end
      end }
  end

  ---------------------------------------- Easter: painted eggs, a chick, and a rabbit behind the clock
  local function ears()                                    -- a rabbit's; now and then one of them flops
    local up = hat("0000011000000001100000 0000122100000012210000 0000122100000012210000 0000122100000012210000 0000122100000012210000 0000122100000012210000 0000111100000011110000", 0)
    local flop = hat("0000011000000000000000 0000122100000001111100 0000122100000012221110 0000122100000012211110 0000122100000012210110 0000122100000012210000 0000111100000011110000", 0)
    return function(B, t) wear(t % 5 > 3.7 and flop or up, B, WHITE, PINK) end
  end
  --- @action easter
  --- @en An egg wobbles until a chick looks out, and a rabbit peeks over the clock. On the day, rabbit ears. | Easter, the six days before and Easter Sunday
  --- @zh 一颗蛋晃着晃着探出只小鸡，兔子从时钟后面偷看。当天戴兔耳朵。 | 复活节，前六天到复活节当天
  --- @film 2027-3-28
  function S.easter()
    local TOPS = shape("00000111100000 00011111111000 00111121111100 01111111111110 01211111112110 11111111111111 11111121111111 01100110011001")
    local CUP = shape("10011001100110 11111111111111 11121111112111 11111111111112 11111121111122 01111111111220 00111111122200 00011222220000")
    local CHICK = shape("0001111000 0011111100 0111111110 0131111310 0111221110 1111221111 1111111111 1111111111")
    local EGG = shape("000111000 001111100 011111110 022222220 111111111 131313131 113131311 222222222 111111111 011111110 001111100")
    local BUNNY = sprite("01100000110 12100000121 12100000121 12100000121 12110001121 01111111110 11111111111 11311111311 11311111311 14411211441 11113131111 11111111111 01111111110")
    return { dur = 10, cap = MINT,
      right = function(t)                                  -- it wobbles, and out looks a chick
        local c = t % 10
        local up = (sm(c, 5, 5.4) * (1 - sm(c, 8.6, 9))) * 14 // 2 * 2
        local w = c > 3.6 and c < 5 and floor(c * 10) % 2 * 2 or 0
        if up > 0 then put(CHICK, 275, BOT - 16 - up, { GOLD, AMBER, 0 }); if c > 6.8 and c < 7 then box(279, BOT - 10 - up, 14, 2, GOLD) end end
        put(CUP, 271 + w, BOT - 16, { CREAM, TAN }); put(TOPS, 271 + w, BOT - 30 - up, { CREAM, TAN })
      end,
      left = function()
        put(EGG, 33, BOT - 24, { CYAN, WHITE, GRAPE }); put(EGG, 18, BOT - 22, { PINK, WHITE, GOLD })
        for i = 0, 8 do box(17 + i * 4, BOT - 4 - i * 7 % 3 * 2, 2, 8, i % 2 == 0 and LEAF or PINE) end
      end,
      sky = function(a, n, away)                           -- first here, then there
        local second = a > 5
        local b = second and a - 5 or a
        local up = sm(b, 0, 0.5) * (1 - sm(b, 3.8, 4.3)) * (1 - away)
        if up > 0 then fly(BUNNY, ((n % 2 == 0) == second and 104 or 66) + sin(b * 2) * 3, TOP - up * 48, { WHITE, PINK, 0, PINK }, 4) end
      end,
      hat = ears() }
  end

  ---------------------------------------- Children's Day in Japan: carp streamers, and one that got away
  --- @action koinobori
  --- @en Carp streamers flutter in the wind, and one that got away swims across the sky. On the day, a paper helmet. | Children's Day, April 29 – May 5, as in Japan
  --- @zh 鲤鱼旗迎风飘，有一条溜走了，从天上游过去。当天戴纸头盔。 | 日本儿童节，4 月 29 日～5 月 5 日
  --- @film 5-5
  function S.koinobori()
    -- A carp in upright slices that ripple one after the other.
    local CARP = "01111111110011 13311212121111 34311121211110 33311212121110 13311121211111 01111111110011"
    local function slices(str)
      local l = {}
      for i, q in ipairs({ { 1, 4 }, { 5, 7 }, { 8, 10 }, { 11, 14 } }) do l[i] = { sprite((str:gsub("%d+", function(r) return r:sub(q[1], q[2]) end))), q[1] - 1 } end
      return l
    end
    local HANG = slices("01111111110011 13311221121111 34311221121110 33311221121110 13311221121111 01111111110011")      -- plainer, there are three of them
    local SWIM = slices((CARP:gsub("%d+", string.reverse)))
    local COAT = { { SLATE, STEEL, WHITE, 0 }, { RED, PINK, WHITE, 0 }, { BLUE, CYAN, WHITE, 0 } }
    local IRIS = shape("000010000 000111000 010111010 111131111 211333112 210131012 200111002 000020000")
    local KABUTO = hat("2000000000330000000002 2200000003333000000022 0220000011331100000220 0022000111111110002200 0002211111111111122000 0111111111111111111110 1111111111111111111111", 0)
    return { dur = 10, cap = BLUE,
      right = function(t)
        box(268, BOT - 64, 2, 64, WOOD)
        local w = floor(t * 6) % 2 == 0                    -- the wheel on top
        box(268, BOT - 68, 2, 2, GOLD)
        for i = 0, 3 do local x, y = i % 2 * 2 - 1, i // 2 * 2 - 1; if w then box(268 + x * 4, BOT - 68 + y * 4, 2, 2, GOLD) else box(268 + (i < 2 and x * 4 or 0), BOT - 68 + (i < 2 and 0 or x * 4), 2, 2, AMBER) end end
        for k = 1, 3 do for i, q in ipairs(HANG) do put(q[1], 270 + q[2] * 2, BOT - 74 + k * 16 + floor(sin(t * 4 - i * 1.1 + k) * (i - 1) * 0.6 + 0.5) * 2, COAT[k]) end end
      end,
      left = function(t)                                   -- irises, for the same day
        for i, q in ipairs({ { 20, 30 }, { 24, 50 }, { 34, 40 }, { 42, 26 }, { 48, 34 } }) do box(q[1], BOT - q[2], 2, q[2], i % 2 == 0 and LEAF or PINE) end
        local s = sin(t * 1.3) > 0 and 2 or 0
        put(IRIS, 16 + s, BOT - 60, { GRAPE, PLUM, GOLD }); put(IRIS, 32 + s, BOT - 46, { GRAPE, PLUM, GOLD }); box(24, BOT - 44, 2, 44, LEAF); box(40, BOT - 30, 2, 30, LEAF)
      end,
      sky = function(a, n, away)
        local x, y, l = -60 + a / 10 * 390, 58 - sm(a, 0, 5.5) * 50 + sin(a * 1.6) * 4 - away * 90, {}
        for i, q in ipairs(SWIM) do l[i] = { q[1], q[2] * 4, floor(sin(a * 6 + i * 1.1) * (4 - i) * 0.7 + 0.5) * 2 } end
        fly(l, x, y, COAT[n % 3 + 1 == 1 and 2 or n % 3 == 1 and 3 or 1], 4)
      end,
      hat = function(B) wear(KABUTO, B, BLUE, GOLD, AMBER) end }
  end

  ---------------------------------------- Mid-Autumn: mooncakes, the rabbit with its mortar, and the full moon, or sky lanterns if that is up already
  --- @action midautumn
  --- @en The jade rabbit pounds its mortar next to a mooncake while a big full moon rises. On the day, rabbit ears. | Mid-Autumn, the six days before and the day itself
  --- @zh 玉兔在月饼对面捣药，一轮大圆月升起来。当天戴兔耳朵。 | 中秋节，前六天到中秋当天
  --- @film 2027-9-15
  function S.midautumn()
    local RABBIT = shape("0011011000 0011011000 0012012000 0012012000 0011111100 0111111110 0111111310 0111111110 0011111110 0111111000 1111111100 1111111100 1111111100 0111111110")
    local MORTAR = shape("1111111 0111110 0112110 0011100 0111110")
    local CAKE = shape([[000110111011000 001111111111100 011122222221110 111221111122111 011211131112110 112113131311211 112111333111211 112133333331211
      112111333111211 112113131311211 011211131112110 111221111122111 011122222221110 001111111111100 000110111011000]])
    local LAMP = sprite("0111110 1111111 1222221 1222221 1233321 0133310 0044400")
    local FULL = sprite(K.moon.rows(4))
    return { dur = 12, cap = AMBER, hat = ears(),
      right = function() put(CAKE, 270, BOT - 34, { AMBER, RUST, GOLD }); box(268, BOT - 4, 34, 2, WHITE); box(274, BOT - 2, 22, 2, SOFT) end,
      left = function(t)
        local c = t % 1.1
        local up = floor((c < 0.6 and sm(c, 0, 0.6) or 1 - (c - 0.6) / 0.12) * 5 + 0.5) * 2
        if up < 0 then up = 0 end
        box(43, BOT - 28 - up, 4, 22, TAN); put(MORTAR, 38, BOT - 10, { WOOD, RUST }); put(RABBIT, 18, BOT - 28, { WHITE, PINK, 0 })
        box(32, BOT - 20 - up, 14, 4, WHITE); if up == 0 and c > 0.7 and c < 0.85 then box(38, BOT - 14, 2, 2, WHITE); box(50, BOT - 14, 2, 2, WHITE) end
      end,
      sky = function(a, _, away, moonlit)
        if moonlit then rise(a, away, 6, function(k, x, y) fly(LAMP, x, y, { AMBER, GOLD, CREAM, WOOD }, k % 3 == 0 and 4 or 2) end) return end
        local up = sm(a, 0, 3) * (1 - sm(a, 9, 12)) * (1 - away)
        if up > 0 then fly(FULL, 76, TOP - up * 106, { CREAM, TAN, TAN }, 6) end
      end }
  end

  ---------------------------------------- the programmers' day: an old computer, a mug, noughts and ones
  --- @action coder
  --- @en An old computer types away, the coffee steams, and noughts and ones rain down. On the day, headphones. | Programmers' Day, October 18–24, because of 1024
  --- @zh 老电脑自己敲着代码，咖啡冒着热气，天上掉下 0 和 1。当天戴耳机。 | 程序员节，10 月 18～24 日，取 1024 的意思
  --- @film 10-24
  function S.coder()
    local BIT = { [0] = sprite("111 101 101 101 111"), sprite("010 110 010 010 111") }
    local CODE = { { 2, 10 }, { 4, 14 }, { 4, 8 }, { 6, 12 }, { 4, 10 }, { 2, 4 }, { 2, 16 }, { 4, 6 } }
    return { dur = 9, cap = MINT, hangs = 36,
      right = function(t)
        box(268, BOT - 46, 34, 36, CREAM); box(300, BOT - 46, 2, 36, TAN); box(268, BOT - 12, 34, 2, TAN); box(272, BOT - 42, 26, 22, SOOT)
        local n, q = floor(t * 0.8), t * 0.8 % 1            -- it writes a line, and the others move up
        for i = 0, 3 do local l = CODE[(n + i) % #CODE + 1]; box(272 + l[1], BOT - 40 + i * 5 // 2 * 2, i == 3 and floor(l[2] * min(1, q * 1.4) / 2) * 2 or l[2], 2, (n + i) % 3 == 0 and GOLD or MINT) end
        if t % 0.8 < 0.5 then box(272 + 2, BOT - 24, 4, 2, WHITE) end
        box(288, BOT - 16, 10, 2, SLATE); box(272, BOT - 16, 2, 2, t % 2 < 1 and MINT or RED)
        box(266, BOT - 8, 38, 8, SOFT); for i = 0, 7 do box(269 + i * 4, BOT - 6, 2, 2, SLATE) end; box(275, BOT - 3, 18, 2, SLATE)
      end,
      left = function(t)
        box(22, BOT - 24, 22, 24, WHITE); box(24, BOT - 24, 18, 4, WOOD); box(22, BOT - 2, 22, 2, SOFT)
        box(44, BOT - 18, 6, 2, WHITE); box(48, BOT - 18, 2, 12, WHITE); box(44, BOT - 8, 6, 2, WHITE)
        box(28, BOT - 14, 2, 2, GRAPE); box(26, BOT - 12, 2, 2, GRAPE); box(28, BOT - 10, 2, 2, GRAPE); box(36, BOT - 14, 2, 2, GRAPE); box(38, BOT - 12, 2, 2, GRAPE); box(36, BOT - 10, 2, 2, GRAPE); box(32, BOT - 14, 2, 6, GRAPE)
        for k = 0, 2 do local p = (t * 0.5 + k / 3) % 1; box(27 + k * 5 + sin(t * 3 + k * 2) * 2, BOT - 30 - p * 16, 2, 6 - p * 4, SOFT) end
      end,
      sky = function(a, n, away)
        for k = 0, 6 do
          local w = seed[k + 1 + n % 5 * 7]
          if (k + 1) / 8 > away then for i = 0, 3 do
            local y = -20 + (a - w[1] * 3) * (26 + w[2] * 14) - i * 14
            if y >= 8 and y + 10 <= TOP then fly(BIT[(k * 5 + i * 3 + floor(a * 2 + w[3] * 4)) % 2], 60 + k * 13, y // 2 * 2, { i == 0 and WHITE or i < 3 and MINT or PINE }, 2) end
          end end
        end
      end,
      hat = function(B, t)                                 -- headphones
        local k, f = B.k, max(0.12, abs(B.face))
        local y = B.top - (B.rot > 0 and 10 or 0)
        R(B.cx - 43 * k * f, y - 8 * k, 86 * k * f, 6 * k, STEEL)
        for s = -1, 1, 2 do
          local x = B.cx + s * 46 * k * f
          R(x - 4 * k, y - 4 * k, 8 * k, 18 * k, STEEL); R(x - 7 * k, y + 12 * k, 14 * k, 24 * k, GRAPE); R(x - 7 * k, y + 12 * k, 14 * k, 4 * k, WHITE); R(x - 2 * k, y + 22 * k, 4 * k, 6 * k, t % 1 < 0.5 and MINT or CYAN)
        end
      end }
  end

  ---------------------------------------- a birthday: cake, and balloons
  --- @action birthday
  --- @en A cake with candles, and balloons floating up. On the day, a party hat. | Your birthday, the six days before and the day itself
  --- @zh 蛋糕上点着蜡烛，气球往天上飘。当天戴派对帽。 | 你的生日，前六天到生日当天
  --- @film 6-18
  function S.birthday()
    local CAKE = shape([[00011111111111000 00012112112121000 00022222222222000 00023222322232000 01111111111111110 01211211211211210 02222222222222220 02322232223222320
      02222222222222220 44444444444444444]])
    local BALLOON = sprite("001111100 011111110 112111111 121111111 111111111 111111111 011111110 001111100 000010000")
    local CONE = hat("0000000000330000000000 0000000003333000000000 0000000001111000000000 0000000022222200000000 0000000111111110000000 0000002222222222000000 0000011111111111100000", 0)
    local HUES = { RED, CYAN, GOLD, MINT, GRAPE, PINK }
    return { dur = 10, cap = GOLD,
      right = function(t)
        put(CAKE, 268, BOT - 20, { WHITE, PINK, CYAN, SOFT })
        for i = 0, 2 do
          local x, f = 276 + i * 8, floor(t * 6 + i * 1.7) % 3
          box(x, BOT - 30, 2, 10, ({ CYAN, GOLD, MINT })[i + 1]); box(x, BOT - 34 - (f == 0 and 2 or 0), 2, f == 0 and 4 or 2, GOLD); box(x, BOT - 32, 2, 2, f == 1 and CREAM or AMBER)
        end
      end,
      left = function(t)
        for i, q in ipairs({ { 18, 64, RED }, { 35, 56, CYAN }, { 25, 44, GOLD } }) do
          local s = floor(sin(t * 1.4 + i * 1.8) * 1.2 + 0.5) * 2
          local x, y = q[1] + s, BOT - q[2]
          for k = 0, 6 do local w = q[2] - 22; box(x + 8 + (26 - x) * k / 6, y + 18 + w * k / 7, 2, w / 7 + 1, SOFT) end
          put(BALLOON, x, y, { q[3], WHITE })
        end
        box(30, BOT - 6, 10, 6, GRAPE); box(30, BOT - 6, 10, 2, PLUM)
      end,
      sky = function(a, n, away) rise(a, away, 6, function(k, x, y) local c = HUES[(k + n) % 6 + 1]; fly(BALLOON, x, y, { c, WHITE }, k % 3 == 0 and 4 or 2) end) end,
      hat = function(B) wear(CONE, B, CYAN, GOLD, PINK) end }
  end

  ---------------------------------------- on stage
  local FIRST, OFTEN, SELDOM = 3, 25, 60                    -- seconds until the first visitor, and from one to the next: on the big days, in the rest of the week
  local now, name, great, since, gone = nil, nil, false, 0, 0
  local low = { 1, 1 }                                     -- left and right: 0 standing, 1 in the ground
  local F = {}
  -- Every frame first: the festival, if there is one.
  function F.set(t, n, grand) if n ~= name then name, now, since, gone, low[1], low[2] = n, n and S[n](), t, 0, 1, 1 end; great = grand end
  -- Behind him. free: he has nothing else to do.
  function F.sky(t, dt, free, moonlit)
    if not now then return end
    gone = clamp(gone + (free and -dt or dt) * 2, 0, 1)
    local a = t - since - FIRST
    local every = great and OFTEN or SELDOM
    if a >= 0 and gone < 1 and a % every < now.dur then now.sky(a % every, floor(a / every), gone, moonlit) end
  end
  -- Beside the clock. left, right: that side is needed for something else, down: how far the clock has sunk, 0 to 1.
  function F.side(t, dt, left, right, down)
    if not now then return end
    for k, taken in ipairs({ left, right }) do
      low[k] = clamp(low[k] + (taken and dt or -dt) * 3, 0, 1)
      sunk = max(low[k], down) * 70
      if sunk < 66 then now[k == 1 and "left" or "right"](t) end
    end
  end
  function F.hatted() return great and now ~= nil and now.hat ~= nil end
  -- off: he lies on his back, and it stands on the clock beside him.
  function F.hat(B, t, off)
    if off then local L = B.L - 104; B = { L = L, R = L + 88, cx = L + 44, top = TOP - (now.hangs or 4), rot = 0, face = 1, side = 0, k = 1 } end
    now.hat(B, t)
  end
  function F.cap() return great and now and now.cap end
  return F
end
return M
