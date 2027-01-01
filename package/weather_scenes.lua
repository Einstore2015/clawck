-- The weather: what the sky looks like, what he wears and what he does when nothing else is going on. One scene for each sky, and SLEEP.
-- Returns
--   WX[sky], a scene: t is the time in seconds since the app started, the same for all of them
--     back(t, calm)    the sky, behind the digits. calm: a story is on, so no lightning close by
--     pose(t)          how he stands, see body.lua, and what he does all by himself. It has no memory, so that one can look ahead. More fields of the pose:
--                        up: how high he jumps; jolt: something startles or shakes him, no gesture goes with that; busy: the weather keeps him busy, while he is on his feet
--                        others are between pose and front of one scene, and gestures may set them, see gestures_weather.lua
--     front(t, B, P)   his outfit and what falls in front of him. B: where his parts are, see body.lua
--     fall(t)          only what falls, for when front is not drawn: during a story, and while he hops over from somewhere else
--     cap = true       snow on the digits
--     busy = { part = true }   what the outfit needs him for, see gestures.lua
--     room             how tall he can get: the lowest sq that still fits under his umbrella
--   SLEEP: the night, in the same way
--   rain(t, n, cover, c): n drops of the colour c. cover: { from x, to x, y }, where something keeps them off
--   strike(t): seconds since the last bolt. set_moon(phase): 0..1, before the night is drawn. LOST_LOOP: how long a round of the lost scene takes, in seconds
--   nightcap(x, y, f, k): for whoever is sleepy
-- The scenes are drawing code like the actions: see their films, sim/films.sh stand:rain.
return function(K)
  local kit, moon, R, ev, art, shape, layer, clawd, seed, feast, MARK, over_digit, TOP, BOT, HOME, C = K.kit, K.moon, K.R, K.ev, K.art, K.shape, K.layer, K.clawd, K.seed, K.feast, K.MARK, K.over_digit, K.TOP, K.BOT, K.HOME, K.C
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local props = kit.props(K)
  local clamp, lerp, blink = kit.clamp, kit.lerp, kit.blink
  local SKIN, DEEP, WHITE, SOFT, GOLD, AMBER, CYAN, RED, WINE, VIOLET, STEEL, SLATE, BLUE, PINK, BLUSH, WOOD, SOOT, PINE =
    C.SKIN, C.DEEP, C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.RED, C.WINE, C.VIOLET, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.BLUSH, C.WOOD, C.SOOT, C.PINE
  local SUN = shape("00111100 01111110 11111111 11111111 11111111 11111111 01111110 00111100")
  local CLOUD = shape("000011110000 001111111100 011111111110 111111111111 022222222220")
  local LEAF, MAPLE = shape("0110 1111 1121 0210"), shape("01110 11111 11211 01210 00200")
  local ZED = shape("1111 0010 0100 1111")
  local function cloud(x, y, u, c, d) art(CLOUD, x, y, u, c or WHITE, d or SOFT) end

  local function rain(t, n, cover, c)
    for i = 1, n do
      local q = seed[i]
      local x = 22 + q[1] * 276
      local hit = cover and x > cover[1] and x < cover[2] and cover[3] or over_digit(x) and TOP or BOT
      local p = (t * (1.1 + q[2] * 0.5) * (BOT / hit) ^ 0.5 + q[3]) % 1 * 1.1
      local y = 14 + p * (hit - 14)
      if y < hit - 10 then R(x, y, 2, 10, c) elseif y >= hit then R(x - 4, hit - 4, 2, 2, c); R(x + 4, hit - 6, 2, 2, c) end
    end
  end
  local WX = {}

  -- His round under a clear sky, in seconds. It begins with a sip and a stroll to the left end of the clock, then nothing much happens for a long while.
  -- The left end is in front of the sun, so he does not stay. 110 seconds and not two minutes, or he would be on his way at every other hop.
  local ROUND, SIPS, SIP = 110, { 4, 46, 78 }, 1.5         -- when he drinks, and for how long
  local OUT, BACK, WALK = 9, 16.4, 3.4                     -- he leaves, he turns back, and how long he walks each way
  local FAR = 102                                          -- where all four feet are on the hour, as they are on the minutes at HOME
  --- @section scenes
  --- @action clear
  --- @en Strolls and sips a drink. | Clear
  --- @zh 散步，喝饮料。 | 晴
  --- @film clear:18
  WX.clear = {
    back = function(t)
      art(SUN, 42, 24, 6, GOLD)
      -- Eight rays: the straight ones and the slanting ones grow in turn, 2 pixels at a time, once in seven seconds
      local long = ev(8 + 2.4 * sin(t * 0.9))              -- 6 to 10
      R(64, 20 - long, 4, long, AMBER); R(64, 76, 4, long, AMBER); R(38 - long, 46, long, 4, AMBER); R(94, 46, long, 4, AMBER)
      for k = 0, long < 10 and 1 or 0 do                   -- in steps, there are no slanting lines
        local a, b = 36 - k * 4, 92 + k * 4
        R(a, a - 18, 4, 4, AMBER); R(b, a - 18, 4, 4, AMBER); R(a, b - 18, 4, 4, AMBER); R(b, b - 18, 4, 4, AMBER)
      end
    end,
    pose = function(t)
      local c = t % ROUND
      local away = clamp((c - OUT) / WALK, 0, 1) - clamp((c - BACK) / WALK, 0, 1)      -- 0 at HOME, 1 at the far end
      local P = { x = lerp(HOME, FAR, away), eye = blink(t), sq = sin(t * 2.6) > 0.2 and 2 or 0, sip = false }
      if away > 0 and away < 1 then P.walk = t * 0.75 end      -- short steps, he is in no hurry
      for _, at in ipairs(SIPS) do if c >= at and c < at + SIP then P.sip = true end end
      P.ar = P.sip and -6 or 8
      return P
    end,
    front = function(t, B, P)
      local x, y, cx, cy = B.ex, B.ey + (P.slip or 0), B.x + (P.sip and 96 or 112), B.ar - 14
      if B.rot > 0 then cx, cy = B.R + 20, B.top + 8      -- sent flying: the drink sails along, black glasses would not show against the sky
      elseif B.face < 0.99 then
        R(B.L, y - 2, 88, 4, 0); x, cx = x + B.side * 30, B.cx - 8 + B.face * 60        -- the strap; the drink goes round with his hand
      end
      if B.rot == 0 and B.face > 0.5 and not P.bare then
        local k = P.askew or 0
        if k == 0 then R(x + 24, y - 2, 72, 4, 0) else R(x + 24, y - 2 + k, 36, 4, 0); R(x + 60, y - 2 - k, 36, 4, 0) end
        R(x + 24, y - 2 + k, 28, 20, 0); R(x + 68, y - 2 - k, 28, 20, 0)
        local g = t % 9 * 60                               -- a gleam runs over the glasses
        if g < 20 then R(x + 28 + g, y + 4, 4, 4, WHITE); R(x + 74 + g, y + 4, 4, 4, WHITE) end
        R(x + 28, y + 2 + k, 4, 2, SOFT); R(x + 72, y + 2 - k, 4, 2, SOFT)
      end
      if B.side > 0 and abs(B.face) < 0.7 then return end                                -- behind his back
      R(cx + 8, cy - 10, 2, 12, RED); R(cx, cy, 16, 18, CYAN); R(cx + 2, cy + (P.sip and 8 or 4), 12, P.sip and 8 or 12, AMBER)
    end }
  --- @action partly
  --- @en Looks around. | Partly cloudy
  --- @zh 左右看看。 | 多云
  --- @film partly
  WX.partly = { back = function(t) WX.clear.back(t); cloud(66 + sin(t * 0.4) * 8, 54, 6) end,
    pose = function(t) return { x = HOME, eye = blink(t), sq = sin(t * 2.4) > 0.2 and 2 or 0, lx = t % 9 > 6 and -6 or t % 9 > 3 and 4 or 0, ly = t % 9 > 6 and -4 or 0 } end }
  --- @action cloudy
  --- @en Looks around and waves now and then. | Overcast
  --- @zh 左右看看，偶尔挥手。 | 阴
  --- @film cloudy:12
  WX.cloudy = { back = function(t) cloud(34 + sin(t * 0.35) * 8, 24, 8); cloud(100 - sin(t * 0.3) * 8, 52, 5, STEEL, SLATE) end,
    pose = function(t) local P = WX.partly.pose(t); if t % 12 > 9 then P.ar = -14 + sin(t * 10) * 4; P.eye = "happy" end return P end }
  --- @action fog
  --- @en Looks around while fog drifts past. | Fog
  --- @zh 左右看看，雾从前面飘过。 | 雾
  --- @film fog
  WX.fog = { back = WX.cloudy.back, pose = WX.partly.pose,
    fall = function(t) for i = 0, 4 do R(30 + sin(t * 0.3 + i * 1.7) * 22 + i % 2 * 70, 96 + i * 20, 120, 4, i % 2 == 0 and STEEL or SLATE) end end }
  --- @action rain
  --- @en Same as drizzle. | Rain
  --- @zh 和小雨相同。 | 雨
  --- @film rain
  WX.rain = {
    back = function(t) cloud(26 + sin(t * 0.4) * 6, 20, 8, STEEL, SLATE); cloud(96 - sin(t * 0.3) * 6, 14, 5, SOFT, SLATE) end,
    pose = function(t)
      local c = t % 6.5
      local feel = c > 3 and c < 5
      return { x = 208, ar = -14, al = feel and -4 + sin(t * 9) * 2 or 6, lx2 = feel and 8 or 0, lx = feel and -8 or 0, eye = blink(t), sq = sin(t * 2) > 0.3 and 2 or 0 }
    end,
    front = function(t, B, P)
      local x, y = B.cx, B.top - 38 + (P.low or 0)
      if P.furled then layer(9); rain(t, 34, { B.L, B.R, B.top }, CYAN); return end      -- a gesture has it in hand
      R(B.R + 6, y + 24, 4, B.ar - y - 16, WHITE)
      if P.out then R(x - 2, y + 28, B.R + 12 - x, 4, WHITE) end                 -- the stick is bent too
      for i, w in ipairs({ 44, 88, 116, 136, 148 }) do
        local Y = y + (P.out and 4 - i or i - 2) * 8 - 4
        R(x - w / 2, Y, w, 8, RED)
        for k = -1, 1 do                                   -- three white panels go round, at rest only the middle one is in front
          local g = ((P.spin or 0) + k / 3) * 2 * PI; local c = cos(g)
          if c > 0 then local l, r = max(-w / 2, sin(g) * w / 2 - w * 0.17 * c), min(w / 2, sin(g) * w / 2 + w * 0.17 * c); R(x + l, Y, r - l, 8, WHITE) end
        end
      end
      if not P.out then for k = 0, 2 do R(x - 60 + k * 49, y + 28, 22, 4, WINE) end; R(x - 2, y - 18, 4, 6, WHITE) end
      layer(9); rain(t, 34, { x - 78, x + 76, y - 2 }, CYAN)
    end }
  --- @action drizzle
  --- @en Holds an umbrella and feels for rain. | Drizzle
  --- @zh 打伞，伸手接雨。 | 小雨
  --- @film drizzle
  WX.drizzle = { back = WX.rain.back, pose = WX.rain.pose, front = WX.rain.front }
  -- He has no neck, so it is slung across him: high on the left, the knot low on the right, both ends hanging outside his legs.
  -- Striped and nothing red, or it looks like a mouth.
  local function scarf(t, B, shake)
    local x, drop = B.L - (B.L - B.x - 2 * B.u) * 0.8, clamp(B.bot - B.top - 42, 4, 12)      -- flatter when he is squashed, to stay off his eyes
    local s = shake and floor(t * 20) % 2 * 8 - 4 or floor(sin(t * 2.2) * 1.4 + 0.5) * 2
    local function edge(X) return B.bot - 10 - drop * (92 - X) / 96 end                      -- its upper edge
    local k = edge(85)
    R(x + 90, k + 16, 12, 6, PINE); R(x + 90 + s, k + 22, 12, 4, PINE)                       -- the end behind
    R(x + 80, k + 16, 12, 6, C.LEAF); R(x + 80 + s, k + 22, 12, 4, WHITE); R(x + 80 + s, k + 26, 12, 4, C.LEAF)      -- the end in front
    for i = 0, 1 do R(x + 80 + s + i * 8, k + 30, 4, 4, C.LEAF) end
    for i = 0, 9 do
      local X, y, w = i * 8 - 4, edge(i * 8), i % 2 == 1
      R(x + X, y, 8, 16, w and WHITE or C.LEAF); R(x + X, y + 14, 8, 2, w and SOFT or PINE)
    end
    R(x + 76, k - 2, 18, 20, PINE); R(x + 78, k - 2, 14, 18, C.LEAF)                          -- the knot
    B.chin = edge(44)
  end
  --- @action snow
  --- @en Snow piles up on its head until it shakes it off. | Snow
  --- @zh 头上慢慢积雪，一阵抖掉。 | 雪
  --- @film snow:9
  WX.snow = { cap = true,
    back = function(t) cloud(34 + sin(t * 0.3) * 6, 22, 7); cloud(112, 16, 4, STEEL, SLATE) end,
    pose = function(t)
      local c = t % 9
      local sh, b = c > 8, c % 2.6 < 0.5
      return { x = HOME, dx = sh and (floor(t * 20) % 2 * 8 - 4) or b and floor(t * 18) % 2 * 2 or 0, al = 10, ar = 10, eye = sh and "x" or blink(t), sq = 2, jolt = sh }
    end,
    front = function(t, B)
      local c = t % 9
      local h = c > 8 and 0 or floor(c * 1.1) * 2
      if h > 0 and B.hat then R(B.L + 38, B.top - 24 - h // 4 * 2, 20, h // 4 * 2, WHITE)      -- it settles on the hat instead
      elseif h > 0 then R(B.L + 4, B.top - h, 80, h, WHITE); if h > 8 then R(B.L + 16, B.top - h - 4, 52, 4, WHITE) end end
      if c > 8 then for i = 1, 12 do local a, q = PI * (1 + seed[i][1]), (c - 8) * (60 + seed[i][2] * 50); R(B.cx + cos(a) * (30 + q), B.top + sin(a) * q + (c - 8) ^ 2 * 90, 6, 6, WHITE) end end
      B.scarf = function() scarf(t, B, c > 8) end; B.scarf()
      local p = t % 2.6
      if p < 1.1 then R(B.L - 26 - p * 14, B.ey + 12 - p * 8, p < 0.6 and 8 or 4, p < 0.6 and 6 or 4, SOFT) end
      layer(9); WX.snow.fall(t)
    end,
    fall = function(t)
      for i = 1, 34 do local q = seed[i]; R(20 + (q[1] * 280 + sin(t * 0.9 + i) * 9) % 280, 12 + (q[2] * 190 + t * (16 + q[3] * 20)) % 190, i % 3 == 0 and 2 or 4, i % 3 == 0 and 2 or 4, WHITE) end
    end }
  -- One bolt close by, two flickers far away, and time in between to do something else. Seconds since the bolt.
  local function strike(t) return t > 1 and t % 12 or 5 end
  --- @action storm
  --- @en Jumps at the lightning, curls up, peeks with one eye, then watches the clouds: was that another one? | Thunderstorm
  --- @zh 被闪电吓得跳起来，缩成一团，再偷偷睁一只眼，然后盯着云看：是不是又来了？ | 雷雨
  --- @film storm:13
  WX.storm = {
    back = function(t, calm)
      local c = calm and 5 or strike(t)
      local on, far = c < 0.1 or c > 0.2 and c < 0.28, c > 7 and c < 7.12 or c > 9.6 and c < 9.7 or c > 9.8 and c < 9.88
      cloud(24, 16, 9, on and WHITE or SLATE, on and SOFT or BLUE); cloud(108, 12, 6, on and WHITE or far and STEEL or SLATE, (on or far) and SOFT or BLUE)
      if c < 0.34 then for _, q in ipairs({ { 76, 58, 12, 14 }, { 68, 70, 12, 12 }, { 60, 80, 26, 8 }, { 70, 88, 12, 12 }, { 62, 98, 12, 12 }, { 56, 108, 8, 14 } }) do R(q[1], q[2], q[3], q[4], on and WHITE or GOLD) end end
    end,
    pose = function(t)
      local c = strike(t)
      if c < 0.45 then return { x = HOME, up = 30 * sin(c / 0.45 * PI), eye = "wide", al = -24, ar = -24, jolt = true } end
      if c < 2.9 then return { x = HOME, duck = 16, sq = 12, eye = "none", al = -12, ar = -12, lx2 = -18, rx2 = -18, dx = floor(t * 18) % 2 * 2, scared = 1, jolt = true } end
      if c < 4.1 then return { x = HOME, duck = 8, sq = 6, eye = { "open", "none" }, lx = -4, al = 2, ar = -8, rx2 = -18, scared = 2, jolt = true } end
      if c > 7 and c < 7.7 or c > 9.6 and c < 10.4 then return { x = HOME, eye = "wide", lx = -6, ly = -4, sq = 6, dx = floor(t * 18) % 2 * 2 } end      -- was that another one?
      return { x = HOME, eye = blink(t), lx = c > 5.4 and c < 6.4 and 5 or -6, ly = -4, sq = 2 }
    end,
    front = function(t, B, P)
      if P.scared then if P.scared == 1 then R(B.x + 24, B.ey, 22, 18, BLUSH) end; R(B.x + 76, B.ey, 22, 18, BLUSH) end
      layer(9); rain(t * 1.3, 34, nil, BLUE)
    end }
  --- @action wind
  --- @en Leans into the wind and gets a leaf in the face, until the wind lets up for a while. | Strong wind
  --- @zh 顶着风站，被一片树叶糊脸，过一阵风会小下来。 | 大风
  --- @film wind:18
  WX.wind = {
    back = function(t) cloud(24 + (t * 40) % 200, 20, 5, STEEL, SLATE); for i = 1, 6 do local q = seed[i]; R(20 + (t * (200 + i * 23) + i * 97) % 240, 24 + i * 24, 30 + i * 5, 2, SOFT) end end,
    pose = function(t)                                     -- two rounds of gusts, each with a leaf, then the wind lets up for six seconds
      local k = 1 - kit.span(t % 18, 11, 11.6, 17.4, 18)
      local g, c = (0.6 + 0.4 * sin(t * 1.7)) * k, t % 6
      if k < 0.5 then return { x = 206 + g * 10, lean = -6 - g * 12, eye = blink(t), lx = c > 2 and c < 4 and -6 or 0, al = g * -6, ar = -4, sq = sin(t * 2.4) > 0.2 and 2 or 0 } end
      return { x = 206 + g * 10, lean = -6 - g * 12, eye = (c > 2 and c < 3.3 or g > 0.75) and "x" or "half", al = g * -6, ar = -4, dx = floor(t * 14) % 2 * 2, walk = g > 0.8 and t or nil, busy = true, leaf = c > 1.6 and c < 3.6 and t % 18 < 12 }
    end,
    front = function(t, B, P)
      local c = t % 6
      if P.leaf then
        local x, y = B.ex + 30, B.ey - 10
        if c <= 2 then x = lerp(20, x, (c - 1.6) / 0.4) elseif c >= 3.3 then x = x + (c - 3.3) * 160; y = y - (c - 3.3) * 70 end
        art(MAPLE, x, y, 8, AMBER, WINE)
      end
      layer(9); WX.wind.fall(t)
    end,
    fall = function(t)
      for i = 1, 8 do local q = seed[i]; art(LEAF, 20 + (t * (120 + q[1] * 90) + q[2] * 280) % 270, 24 + q[3] * 160 + sin(t * 5 + i) * 12, i % 3 == 0 and 4 or 2, i % 2 == 0 and AMBER or RED, WINE) end
    end }
  WX.fog.front = WX.fog.fall
  --- @action hot
  --- @en Pants with its tongue out, slowly melts, then springs back. | Heat
  --- @zh 吐着舌头喘气，慢慢融化，再弹回来。 | 高温
  --- @film hot:20
  WX.hot = {
    back = function(t) local g = floor(t * 2) % 2; art(SUN, 32 - g * 4, 18 - g * 4, 9 + g, AMBER); art(SUN, 44, 30, 6, GOLD)
      for i = 0, 3 do for k = 0, 3 do R(134 + i * 34 + sin(t * 4 + k * 1.4 + i) * 4, 20 + k * 10 + i % 2 * 8, 4, 8, AMBER) end end end,
    pose = function(t)
      local c = t % 20 - 9                                 -- so far he only pants; then he melts
      if c < 0 then return { x = HOME, sq = 4 + floor(sin(t * 7) + 0.5) * 2, al = 6, ar = 6, eye = t % 5 < 2.4 and "half" or blink(t), ly = 2, pant = t % 5 < 2.4 } end
      local m = c < 1.2 and 0 or c < 4.5 and 1 - (1 - (c - 1.2) / 3.3) ^ 3 or c < 9.6 and 1 or c < 9.9 and 1 - (c - 9.6) / 0.3 or 0
      return { x = HOME, up = c > 9.7 and c < 10.3 and 24 * sin((c - 9.7) / 0.6 * PI) or 0, duck = m * 16, sq = m * 26, al = m * 8, ar = m * 8, eye = m > 0.1 and "half" or blink(t), ly = m * 2, melt = m, busy = true }
    end,
    front = function(t, B, P)
      local m = P.melt or 0
      if P.cool then return end                            -- he has found himself something better, see moves.lua
      if m > 0.15 then
        R(B.x + 4 - m * 14, TOP - m * 10, 112 + m * 28, m * 10 + 2, SKIN)
        for _, q in ipairs({ { -6, 22, 0 }, { 24, 10, 1.2 }, { 56, 26, 0.5 }, { 92, 12, 2 }, { 114, 24, 1.6 } }) do local l = q[2] * m * (0.85 + 0.15 * sin(t * 1.5 + q[3])); R(B.x + q[1], TOP, 8, l, SKIN); R(B.x + q[1] - 1, TOP + l - 4, 10, 6, DEEP) end
      end
      for k = 0, 1 do local p = (t * 0.7 + k * 0.5) % 1; R(k == 1 and B.R - 14 or B.L + 6, B.top + 4 + p * 26, 4, 8, CYAN) end
      if m > 0.6 or P.pant and P.eye == "half" then local o = floor(t * 3) % 2; R(B.cx - 6, B.ey + 20, 12, 4 + o * 2, 0); R(B.cx - 4, B.ey + 24 + o * 2, 8, 4, PINK) end
    end }
  local function stars(t) for i = 1, 14 do local q = seed[i]; if sin(t * (0.6 + q[1]) + i * 2) > -0.5 then local z = i % 4 == 0 and 4 or 2; R(24 + q[2] * 268, 16 + q[3] * 100, z, z, SOFT) end end end
  local disc, quarter
  local function wax(p) local k = moon.step(p); if k ~= quarter then quarter, disc = k, shape(moon.rows(k)) end end      -- a new picture only every few days
  --- @action night
  --- @en Watches the moon in its real phase, with a shooting star now and then. | Night
  --- @zh 看月亮，圆缺跟着真实月相，偶尔有流星。 | 夜晚
  --- @film night
  WX.night = {
    back = function(t)
      stars(t); art(disc, 48, 26, 4, C.CREAM, C.TAN, SOOT)
      local c = t % 8
      if c > 5 and c < 5.6 then local q = (c - 5) / 0.6; for k = 0, 4 do R(280 - q * 160 + k * 7, 16 + q * 60 - k * 2.4, k > 0 and 4 or 6, k > 0 and 2 or 4, WHITE) end end
    end,
    pose = function(t) return { x = HOME, eye = blink(t), lx = -6, ly = -4, sq = sin(t * 2) > 0.2 and 2 or 0 } end }
  local function nightcap(x, y, f, k)                      -- x: his left side, y: the top of his head, f: how far the bobble hangs, k: how large he is, see clawd()
    local c = feast.cap() or BLUE
    local function r(l, t, w, h, c) local a, b = ev(l * (k or 1)), ev(t * (k or 1)); R(x + a, y + b, ev((l + w) * (k or 1)) - a, ev((t + h) * (k or 1)) - b, c) end
    r(18, -6, 54, 8, WHITE); r(22, -14, 46, 8, c); r(30, -22, 38, 8, c); r(44, -28, 34, 8, c); r(70, f - 26, 14, 10, c); r(78, f - 20, 10, 10, WHITE)
  end
  --- @section poses
  --- @action mood.sleeping
  --- @en Sleeps in a nightcap. | At night, when nothing is going on
  --- @zh 戴着睡帽睡觉。 | 夜里没有事时
  --- @film night
  local SLEEP = {
    pose = function(t) return { x = HOME, duck = 16, sq = sin(t * 1.4) > 0 and 4 or 0, al = kit.LAP, ar = kit.LAP, eye = "shut" } end,
    front = function(t, B)
      local y, f = B.top, sin(t * 1.4) > 0 and 2 or 0
      nightcap(B.L, y, f)
      layer(9)
      for k = 0, 2 do local p = (t * 0.26 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 6 - p * 60, y - 6 - p * 52, p < 0.35 and 2 or p < 0.7 and 4 or 6, SOFT) end end
    end }

  -- No weather to be had: a game world whose map never loaded. Clawd bumps a mystery block
  -- for some weather and keeps getting the wrong thing.
  local PLANET = shape("0001111000 0111111110 0111111110 1111111111 1111111111 1111111111 1111111111 0111111110 0111111110 0001111000")
  local FISH, DUCK = shape("0001111000 0111111101 1311111111 1111111111 0111111101 0002222000"), shape("0011110000 0013110000 2211110000 0011110001 0111111111 0111221111 0011111110")
  local CACTUS = shape("00011000 01011000 01011010 01111010 00011110 00011000 02222220 00222200")
  local GIFT = {
    function(x, y, t) local f = floor(t * 6) % 2; art(FISH, x - 20, y - 24 - f * 6, 4, CYAN, BLUE, 0) end,
    function(x, y, t) art(DUCK, x - 20, y - 28 - floor(t * 3) % 2 * 2, 4, GOLD, AMBER, 0) end,
    function(x, y) art(CACTUS, x - 16, y - 32, 4, C.LEAF, WOOD) end,
    function(x, y, t) clawd({ x = x, y = y, u = 4, eye = "open", lx = 6, ly = -4, lean = sin(t * 2.4) * 6 }) end,
  }
  local function tiles(x, y, w, h, n) for j = 0, h - 1 do for i = 0, w - 1 do if (i + j + n) % 2 == 0 then R(x + i * 8, y + j * 8, 8, 8, PINK) else R(x + i * 8, y + j * 8, 8, 8, SOOT) end end end end
  local function planet(t, x, y)
    y = y + sin(t * 0.7) * 4
    art(PLANET, x, y, 5, VIOLET); R(x + 12, y + 10, 10, 6, PINK); R(x + 6, y + 34, 18, 4, PINK)
    tiles(x + 28, y + 26, 3, 3, floor(t * 1.5) % 2)                     -- the corner that never loaded
    R(x - 16, y + 26, 20, 4, GOLD); R(x - 4, y + 22, 58, 4, GOLD); R(x + 48, y + 18, 22, 4, GOLD)
  end
  local LOOP = 12
  --- @section scenes
  --- @action lost
  --- @en Bumps a question-mark block; what drops is never the weather. | No forecast
  --- @zh 顶问号方块，掉下来的总不是天气。 | 天气走丢了
  --- @film lost:12
  WX.lost = {
    back = function(t)
      -- rain that has its gravity upside down
      for i = 1, 16 do local q = seed[i]; R(22 + q[1] * 276, TOP - 6 - (t * (14 + q[2] * 22) + q[3] * 112) % 112, 2, i % 3 == 0 and 8 or 4, i % 2 == 0 and CYAN or PINK) end
      planet(t, 44, 22)
      local k = floor(t / 1.3)
      tiles(268 + k * 7 % 3 * 8, 92 - k * 5 % 4 * 8, 2, 1, k % 2)
    end,
    pose = function(t)
      local c = t % LOOP
      local P = { x = 190, eye = blink(t), sq = sin(t * 2.4) > 0.2 and 2 or 0 }
      if c < 2.4 then P.lean = c < 1.2 and -10 or 10; P.lx, P.ly = c < 1.2 and -6 or 6, -6
      elseif c < 2.8 then P.sq = 10; P.ly = -6
      elseif c < 3.4 then P.up = 26 * sin((c - 2.8) / 0.6 * PI); P.al, P.ar = -26, -26; P.ly = -6
      elseif c < 5 then P.eye = "wide"; P.lx = -6; P.ly = c < 4 and -4 or 4
      elseif c < 6.6 then P.eye = "half"; P.lx, P.ly = -8, 4; P.lean = -8
      elseif c < 7.8 then P.eye = "blink"; P.al, P.ar = -14, -14; P.sq = 0
      elseif c < 9 then P.eye = "wide"; P.lx = -8
      else P.lean = 8; P.lx, P.ly = 4, -4; P.ar = -26 + floor(t * 9) % 2 * 6; P.rx2 = -8 end
      return P
    end,
    front = function(t, B)
      local c, n = t % LOOP, floor(t / LOOP) % #GIFT + 1
      -- mystery block, dull once it has been hit
      local used = c > 3.05 and c < 10.4
      local y = min((B.hat and 10 or 16) - (c > 3.05 and c < 3.3 and 6 or 0), B.top - 26)
      R(178, y, 24, 24, used and WOOD or VIOLET); R(178, y, 24, 2, used and AMBER or WHITE); R(178, y + 22, 24, 2, used and WINE or BLUE)
      if not used then art(MARK.ask, 185, y + 5, 2, t % 1 < 0.5 and GOLD or WHITE) end
      if c > 3.05 and c < 8.8 then
        local q = clamp((c - 3.05) / 0.9, 0, 1)
        local x, z = lerp(170, n == 4 and 88 or 104, q), lerp(44, TOP, q) - 90 * q * (1 - q)
        if c < 7.8 or floor(t * 12) % 2 == 0 then GIFT[n](x, z, t) end
        if c > 7.8 then tiles(x - 20 + floor(t * 9) % 3 * 8, z - 32 + floor(t * 7) % 3 * 8, 3, 1, 0) end
      end
      if c < 2.4 or c > 5 and c < 6.6 or c > 9 then art(MARK.ask, 256, 36 - floor(t * 3) % 2 * 4, 4, GOLD) end
    end }

  -- What an outfit needs him for, see gestures.lua. A sky that is not listed keeps all of him busy.
  for k, busy in pairs({ clear = { face = true, right = true }, partly = {}, cloudy = {}, fog = {}, night = {}, rain = { right = true, head = true }, drizzle = { right = true, head = true }, snow = { head = true }, storm = {}, wind = {}, hot = {} }) do WX[k].busy = busy end
  WX.rain.room, WX.drizzle.room = -4, -4                    -- as tall as he can get before the umbrella leaves the screen

  return { WX = WX, SLEEP = SLEEP, rain = rain, strike = strike, set_moon = wax, LOST_LOOP = LOOP, nightcap = nightcap }
end
