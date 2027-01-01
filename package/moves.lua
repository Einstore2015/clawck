-- What Clawd does between stories: how he rests, how he hops as the minute turns, and what he does while Claude uses a tool.
-- rest: { name, skies = { sky = weight }, busy = { part = true }, pose = f(P, a), front = f(a, B, P) }
--   laid over the weather's own pose P, so the outfit stays; no pose: on his feet. a: seconds since he settled
--   busy: parts of him that gestures cannot have meanwhile, see gestures.lua
--   In storm, wind and heat the weather's own pose is an act of its own: start with fresh(P). P.cool = true: the heat does not get to him
--   P.squat = true: he crouches (duck = 16, no sit), so he is not taken to lie on his belly; P.low: how far the umbrella is pulled down
-- hops: { name, dur, up, skies, weight, rest, pose = f(P, c), front = f(c, B), sync = true, sits = true, calm = true }
--   c: seconds since :59, the digits turn at about 1; up: when he leaves his resting pose, past dur: he stays in it
--   sync: hold c at 1.1 until the digits have really turned; sits: he lands straight back in his resting pose
--   calm: not if he is about to stroll off or shake off the snow, it takes him too long
-- work: [icon] = { pose = f(t), front = f(t, B), still = true }, by the kind of tool, see TOOL_ICON in claude.lua: every kind there needs an entry
--   still: no hop at the minute
-- weight and rest work as in director.lua.
return function(K)
  local R, C, TOP, HOME = K.R, K.C, K.TOP, K.HOME
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local WHITE, SOFT, GOLD, CYAN, MINT, RED, WINE, STEEL, SLATE, BLUE, PINK, AMBER, WOOD, SKIN, DEEP, SOOT = C.WHITE, C.SOFT, C.GOLD, C.CYAN, C.MINT, C.RED, C.WINE, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.AMBER, C.WOOD, C.SKIN, C.DEEP, C.SOOT
  local kit = K.kit; local props = kit.props(K)
  local sm, arc, span, blink, lerp = kit.sm, kit.arc, kit.span, kit.blink, kit.lerp
  local function fresh(P) for k in pairs(P) do P[k] = nil end; P.x = HOME end

  ------------------------------------------------------------ resting poses
  local NUM = { [4] = K.shape("101 101 111 001 001"), [7] = K.shape("111 001 010 010 010"), [8] = K.shape("111 101 111 101 111"), [9] = K.shape("111 101 111 001 111"), [10] = K.shape("10111 10101 10101 10101 10111") }
  local SCORES = { 9, 7, 10, 4, 8 }
  local function score() return SCORES[floor(K.time() / 12) % #SCORES + 1] end      -- a new one for every bolt
  local DUCK = K.shape("011000 211000 011001 011111 001110")
  local function gust(a) return max(0, sin(a * 1.1) * 0.75 + sin(a * 2.7) * 0.25) end      -- 0..1, with a rest in between
  local function dropped(a) return span(a % 11, 7.4, 7.6, 9.2, 10) end      -- the wind lets go of the hero
  local function away(a) return span(a % 9, 4.4, 5.4, 7.4, 8.4) end         -- the fan has turned away
  -- An outfit needs him upright: no lying on his back in sunglasses, no umbrella to lie under.
  local rest = {
    --- @section poses
    --- @action stand
    --- @en Stands and does the weather's own idle action. | All
    --- @zh 站着，做天气自己的待机动作。 | 全部
    --- @film partly
    { name = "stand", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, rain = 1, drizzle = 1, snow = 1, storm = 1, wind = 1, hot = 1 } },
    --- @action sit
    --- @en Sits on the edge of the clock, swings its legs and looks at its feet. | clear, partly, cloudy, fog, drizzle, rain, snow, night
    --- @zh 坐在时钟边上晃腿，低头看自己的脚。 | 晴、多云、阴、雾、雨、雪、夜晚
    --- @film rain clear snow
    { name = "sit", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, rain = 1, drizzle = 1, snow = 1 }, busy = { feet = true },
      pose = function(P, a)                                              -- on the edge, legs dangling
        local c = a % 10
        P.duck, P.sit, P.al, P.ar = 16, a, P.al or kit.LAP, P.ar or kit.LAP
        if c > 6 and c < 8.6 then P.lx, P.ly = 0, 5; if c > 6.6 and P.eye ~= "x" then P.eye = "happy" end end
      end },
    --- @action flop
    --- @en Lies on its belly, drums along with the colon and sighs now and then. | clear, partly, cloudy, fog, night
    --- @zh 趴着，跟着冒号的节拍敲数字，偶尔叹口气。 | 晴、多云、阴、雾、夜晚
    --- @film cloudy:9
    { name = "flop", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 0.7 }, busy = { feet = true, body = true, mouth = true },
      pose = function(P, a)                                              -- flat on his belly, drumming along with the colon
        local c = a % 9
        P.duck, P.sq = 16, 24 - (P.sq or 0) - arc(c, 6, 7.6) * 8
        P.lx2, P.rx2, P.al, P.ar = 6, 6, K.colon() and 8 or 14, P.ar or 14
        P.lx, P.ly = c < 3 and -8 or c < 6 and 0 or 4, kit.CHIN_UP
        P.eye = c > 6 and c < 8.4 and "shut" or c % 2.7 > 2.5 and "blink" or "half"
      end,
      front = function(a, B)
        local q = (a % 9 - 7) / 1.4
        if q > 0 and q < 1 then for k = 0, 2 do R(B.L - 10 - q * 24 - k * 8, B.ey + 10 - q * 6 - k * 3, 6 - k, 6 - k, SOFT) end end
      end },
    --- @action belly
    --- @en Lies on its back and kicks its legs when happy. | partly, cloudy, fog, night
    --- @zh 四脚朝天，高兴了蹬两下腿。 | 多云、阴、雾、夜晚
    --- @film partly
    { name = "belly", skies = { partly = 0.7, cloudy = 0.7, fog = 0.7, night = 0.5 }, busy = { feet = true, body = true, mouth = true, left = true, right = true },
      pose = function(P, a)                                              -- on his back, feet in the air
        local c = a % 8
        local kick = c > 2.4 and c < 4.4
        P.rot, P.sq, P.al, P.ar = 2, 6 + (P.sq or 0), -20, -20
        P.walk, P.lx, P.ly, P.eye = kick and a * 1.1 or nil, c > 5 and -4 or 3, -2, kick and "happy" or blink(a)
      end },
    --- @action back
    --- @en Watches the sky with its back to you and glances over its shoulder; at night it points at shooting stars. | partly, cloudy, fog, night (most often at night)
    --- @zh 背对你看天，不时回头瞄一眼；夜里有流星时抬手指。 | 多云、阴、雾、夜晚（夜晚更常见）
    --- @film night
    { name = "back", skies = { partly = 0.5, cloudy = 0.5, fog = 0.5, night = 2 }, busy = { feet = true, face = true, mouth = true, head = true, front = true },
      pose = function(P, a)                                              -- his back to you; the shooting star comes at 5 of every 8 s
        local c = K.time() % 8
        P.turn = 1 - 0.56 * sm(c, 1, 1.4) * (1 - sm(c, 3.2, 3.6))
        P.al, P.ar, P.lx, P.ly, P.eye = 10, 10, 0, 0, c > 2 and c < 2.15 and "blink" or "open"
        if K.starry() and c > 5 and c < 6.6 then P.al = -24; P.up = arc(c, 5.05, 5.4) * 12 end
      end },
    --- @action huddle
    --- @en Crouches with the umbrella pulled over its head, and lifts it now and then to see if it is still raining. | drizzle, rain
    --- @zh 蹲下来，把雨伞压低扣在头上；隔一会儿抬起伞，看看雨停了没有。 | 小雨、雨
    --- @film rain:11
    { name = "huddle", skies = { rain = 1.2, drizzle = 1 }, busy = { feet = true, mouth = true },
      pose = function(P, a)                                              -- crouching with the umbrella pulled over his head; now and then he lifts it: still raining?
        local c = a % 11
        local q = span(c, 6.6, 7, 9, 9.4)
        P.duck, P.squat, P.sq, P.low = 16, true, 12 - 6 * q + (P.sq or 0), 12 * (1 - q)
        P.al, P.lx2, P.ar = 10 - 14 * q, 8 * q, -2 - 8 * q
        P.lx, P.ly = -6 * q, -6 * q
        P.dx = c > 2.4 and c < 3.6 and floor(a * 18) % 2 * 2 or 0
        P.eye = c > 3.6 and c < 5.4 and "half" or c > 9.4 and c < 10.2 and "shut" or blink(a)
      end },
    --- @action bundle
    --- @en Curls up with the scarf round it, arms tucked in, and follows a snowflake with its eyes. | snow
    --- @zh 裹紧围巾缩成一团，手也收起来，只用眼睛追着一片雪花往下看。 | 雪
    --- @film snow:12
    { name = "bundle", skies = { snow = 1.2 }, busy = { feet = true, mouth = true },
      pose = function(P, a)                                              -- a ball with a scarf round it, only the eyes move
        local c, shake = a % 12, P.eye == "x"
        P.duck, P.squat, P.sq = 16, true, 12 + sin(a * 1.6) * 2
        if shake then return end                                         -- the snow still has to come off his head
        P.al, P.ar, P.lx2, P.rx2 = 0, 0, -18, -18
        if c < 4.5 then P.lx, P.ly, P.eye = 0, -5, c < 4 and "shut" or "half"
        elseif c < 9 then local q = (c - 4.5) / 4.5; P.lx, P.ly, P.eye = sin(q * 9) * 7, -9 + q * 9, blink(a)      -- after one snowflake, all the way down
        else P.lx, P.ly, P.eye = 0, 0, c < 9.6 and "happy" or blink(a) end
      end },
    --- @action blanket
    --- @en Hides under a blanket and peeks out. Whenever lightning strikes, the blanket goes over its eyes as well. | storm
    --- @zh 躲在毯子里，只露出眼睛。一打闪电，连眼睛也盖上。 | 雷雨
    --- @film storm:13
    { name = "blanket", skies = { storm = 1.2 }, busy = { feet = true, mouth = true, head = true, left = true, right = true, body = true, front = true },
      pose = function(P, a)                                              -- under a blanket; at every bolt it goes over his eyes as well
        local c = K.strike()
        fresh(P)
        P.duck, P.squat, P.sq, P.al, P.ar, P.lx2, P.rx2 = 16, true, 12, 0, 0, -18, -18
        P.hood = c < 0.25 and 24 or c < 3 and 0 or c < 4.4 and 10 or 24  -- how far it is open
        P.up = 14 * arc(c, 0, 0.35); P.dx = c > 0.35 and c < 4.1 and floor(a * 18) % 2 * 2 or 0
        P.lx, P.ly = c < 7.8 and -6 or c < 9.4 and 5 or -6, c < 4.4 and 0 or -2
        P.eye = c < 0.25 and "wide" or c < 4.4 and "open" or blink(a)
      end,
      front = function(a, B, P)
        local h, ln, y0 = P.hood or 24, P.lean or 0, B.top - 6
        local y1, n = B.ey + 8 - h / 2, 8                                -- y1: the opening, around his eyes
        local d = (TOP - (P.up or 0) - y0) / n
        for i = 0, n - 1 do                                              -- in slices, so that it leans with him
          local y, x = y0 + i * d, B.x + 60 + ln * (n - i) / n
          local w = ({ 42, 48, 50, 50, 50, 50, 52, 58 })[i + 1]
          local function slice(l, r, t, b) t, b = floor(t / 2 + 0.5) * 2, floor(b / 2 + 0.5) * 2; if b > t then R(x + l, t, r - l, b - t, WINE) end end      -- whole edges, or cracks open up
          slice(-w, w, y, min(y + d, y1)); slice(-w, w, max(y, y1 + h), y + d)
          slice(-w, -36, max(y, y1), min(y + d, y1 + h)); slice(36, w, max(y, y1), min(y + d, y1 + h))
        end
        local x = B.x + 60 + ln
        R(x - 42, y0, 84, 4, PINK)
        if h > 0 then R(x - 36, y1 - 4, 72, 4, PINK) end                 -- the hem
        for _, q in ipairs({ { -44, 14 }, { 38, 20 }, { -46, 34 }, { 42, 38 }, { -26, 44 }, { 0, 46 }, { 24, 44 } }) do R(B.x + 60 + ln * 0.5 + q[1], y0 + q[2], 6, 6, PINK) end
        for i = 0, 7 do R(B.x + i * 16 - 2, TOP - (P.up or 0) - 4, 8, 6, PINK) end      -- the fringe
      end },
    --- @action judge
    --- @en Sits on the clock with the best view of the storm and holds up a score for every bolt. | storm
    --- @zh 坐在时钟上看闪电，每劈一道就举牌打个分。 | 雷雨
    --- @film storm:13
    { name = "judge", skies = { storm = 1 }, busy = { feet = true, right = true },
      pose = function(P, a)                                              -- has the best seat in the house, and gives every bolt a score
        local c, n = K.strike(), score()
        fresh(P)
        P.duck, P.sit, P.al, P.ar, P.lx, P.ly = 16, a, kit.LAP, kit.LAP, -6, -5
        P.eye = c < 0.5 and "wide" or c < 1.2 and "half" or blink(a); P.up = 8 * arc(c, 0, 0.3)
        if c > 0.5 and c < 1.2 then P.lx, P.ly, P.lean = 4, -6, 6        -- let me think
        elseif c >= 1.2 and c < 4.1 then
          P.ar, P.lx, P.ly = -10, 0, 0
          if n > 7 then P.eye, P.mouth = "happy", "smile" else P.eye, P.mouth = "half", "flat" end
        elseif c > 10.6 then P.lean, P.sq = -8, 2 end                    -- any moment now
      end,
      front = function(a, B)
        local c = K.strike(); local q = span(c, 1.2, 1.4, 3.8, 4.1)
        if q <= 0.1 then return end
        local n, x, y = score(), B.x + 118, lerp(B.ar, B.ar - 50, q)
        R(x - 2, y + 24, 4, B.ar + 8 - y - 24, WOOD); R(x - 18, y - 4, 36, 30, SOFT); R(x - 16, y - 2, 32, 26, WHITE)
        K.art(NUM[n], x - NUM[n].w * 2, y + 1, 4, n > 7 and RED or SLATE)
      end },
    --- @action cling
    --- @en Lies flat and holds on to the clock with both hands while the gusts lift the rest of it into the air. | wind
    --- @zh 趴着，两手抱紧时钟，阵风一来，身子被掀到半空。 | 大风
    --- @film wind:12
    { name = "cling", skies = { wind = 1.2 }, busy = { feet = true, body = true, mouth = true, left = true, right = true },
      pose = function(P, a)                                              -- flat on the clock, holding on with both hands while the gusts lift the rest of him
        local g = gust(a); local up = floor(g * 11) * 2
        fresh(P)
        P.duck, P.up, P.sq, P.lean, P.dx = 16, up, 24 - g * 8, g * 10, up > 2 and floor(a * 16) % 2 * 2 or 0
        P.al, P.ar, P.lx2, P.rx2 = 10 + up + g * 8, 10 + up + g * 8, 6, 6      -- the hands stay where they are
        P.walk = up > 2 and a * 1.5 or nil
        P.lx, P.ly, P.eye = g > 0.1 and 0 or -8, -2, up > 12 and "x" or up > 2 and "half" or blink(a)
      end,
      front = function(a, B, P)
        if (P.up or 0) > 2 then for s = -1, 1, 2 do                      -- his arms, stretched
          local x, y = s < 0 and B.x or B.x + 106, s < 0 and B.al or B.ar
          if P.loose ~= s then R(x, B.bot - 16, 14, y - B.bot + 18, SKIN); R(x + (s < 0 and 12 or 0), B.bot, 2, max(2, y - B.bot), DEEP) end
        end end
      end },
    --- @action hero
    --- @en Leans on the wind in a cape, until the wind lets go for a moment and it nearly falls over. | wind
    --- @zh 披着披风靠在风上，风忽然一停，差点摔倒。 | 大风
    --- @film wind:11
    { name = "hero", skies = { wind = 1 }, busy = { feet = true, body = true, face = true, left = true, right = true },
      pose = function(P, a)                                              -- leans on the wind with a cape on, until it lets go of him for a moment
        local q, c = dropped(a), a % 11
        fresh(P)
        P.lean = lerp(-20 + sin(a * 3) * 3, 8 * sin((c - 7.4) * 7) - 6, q)
        P.al, P.lx2, P.ar = lerp(-8 + sin(a * 5) * 2, -10 + sin(a * 19) * 14, q), 12 * (1 - q), lerp(6, -10 - sin(a * 19) * 14, q)
        P.lx, P.ly, P.eye = -6, q > 0.5 and 3 or -3, q > 0.3 and "wide" or c > 10 and "blink" or c % 5 < 2.6 and "happy" or blink(a)
        if q < 0.2 then P.mouth = "smile" end
        P.blow = 1 - q                                                   -- how hard it blows into the cape
      end,
      front = function(a, B, P)
        if P.wrap then                                                   -- right over his face
          for i = 0, 6 do R(B.L - 8 + i * 15 + (P.lean or 0) * -0.3, B.top - 6 + sin(a * 14 + i) * 2, 16, 46 + sin(a * 11 + i * 1.3) * 5, i % 3 == 2 and WINE or RED) end
          return
        end
        local k = P.blow or 0
        for i = 0, 8 do
          local w = sin(a * 12 - i * 0.8) * (1 + i * 0.7) * k
          R(B.R - 4 + i * lerp(1, 6, k), B.top + 12 + i * lerp(4, 0.6, k) + w, lerp(10, 8, k), lerp(14, 26 + i, k), i % 4 == 3 and WINE or RED)
        end
        R(B.R - 12, B.top + 8, 12, 8, GOLD)      -- the clasp
      end },
    --- @action pool
    --- @en Dozes in a paddling pool, looks after the rubber duck and splashes about. | hot
    --- @zh 泡在充气泳池里打盹，看看小黄鸭，再扑腾几下水花。 | 高温
    --- @film hot:12
    { name = "pool", skies = { hot = 1.2 }, busy = { feet = true, body = true, mouth = true, left = true },
      pose = function(P, a)                                              -- sits in a paddling pool; now and then he kicks the water about
        local c = a % 12
        fresh(P)
        P.cool, P.duck, P.squat, P.sq, P.up = true, 16, true, 6 + floor(sin(a * 1.5) + 0.5) * 2, 14
        P.al, P.lx2, P.ar, P.rx2 = 8, -18, 10, 4
        P.eye = c < 5 and "shut" or c < 7.5 and blink(a) or c < 10 and "happy" or blink(a)
        P.lx, P.ly = c > 5 and c < 7.5 and -8 or 0, c > 5 and c < 7.5 and 3 or 0      -- a look at the duck
        if c > 7.5 and c < 10 then P.dx = floor(a * 10) % 2 * 2 end
      end,
      front = function(a, B)
        local c, y, l, w = a % 12, TOP - 24, HOME - 84, 160
        R(l + 6, y - 4, w - 12, 10, CYAN)
        for i = 0, 5 do R(l + 12 + (i * 27 + a * 9) % 128, y - 4 + i % 2 * 2, 12, 2, WHITE) end
        local x, dy = l + 14 + sin(a * 0.6) * 6, floor(sin(a * 2.2) + 0.5) * 2
        K.art(DUCK, x, y - 20 + dy, 4, GOLD, RED); R(x + 6, y - 16 + dy, 4, 4, 0)
        for i = 0, 9 do R(l + i * 16, y + 4, 16, 18, i % 2 == 0 and WHITE or BLUE) end      -- blown up: a fat ring at the top, another at the bottom
        R(l - 4, y + 2, w + 8, 8, BLUE); R(l - 2, y + 2, w + 4, 2, CYAN); R(l - 4, TOP - 6, w + 8, 6, BLUE)
        if c > 7.5 and c < 10.2 then for k = 0, 7 do local p = (a * 1.5 + k * 0.29) % 1; R(B.cx + (k % 2 * 2 - 1) * (18 + k * 4 + p * 22), y - 4 - 130 * p * (1 - p) * (0.6 + k % 3 * 0.25), 4, 6, k % 3 == 0 and WHITE or CYAN) end end
      end },
    --- @action fan
    --- @en Sits in front of a fan and goes "aaah". The fan turns away, and Clawd leans after it. | hot
    --- @zh 坐在风扇前“啊——”。风扇转开了，身子也跟着歪过去。 | 高温
    --- @film hot:9
    { name = "fan", skies = { hot = 1 }, busy = { feet = true },
      pose = function(P, a)                                              -- in front of a fan. It turns away, and he goes after it
        local q = away(a)
        fresh(P)
        P.cool, P.duck, P.sit, P.al, P.ar = true, 16, a, kit.LAP, kit.LAP
        P.lean = -4 - 18 * q; P.lx, P.ly = -5 - 3 * q, 0
        P.eye = q > 0.4 and "half" or a % 9 < 4 and a % 9 > 0.4 and "happy" or blink(a)
        P.mouth = q > 0.4 and "flat" or a % 9 > 1.4 and a % 9 < 3.6 and "o" or nil      -- aaaah
        P.dx = P.mouth == "o" and floor(a * 14) % 2 * 2 or 0
      end,
      front = function(a, B)
        local q = away(a)
        local x, y, w = 124, 86, floor(lerp(36, 20, q) / 2) * 2          -- narrower when it looks the other way
        R(x - 16, TOP - 4, 32, 4, STEEL); R(x - 2, y + 18, 4, 26, STEEL)
        R(x - w / 2 - 2 + 6 * q, y - 14, w + 4, 28, SLATE); R(x - w / 2 + 4 + 6 * q, y - 20, w - 8, 40, SLATE); R(x - w / 2 + 2 + 6 * q, y - 12, w - 4, 24, SOOT)
        local k = w / 36; local X = x + 6 * q
        if floor(a * 12) % 2 == 0 then R(X - 14 * k, y - 3, 28 * k, 6, CYAN); R(X - 3 * k, y - 14, 6 * k, 28, CYAN)
        else for _, d in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do R(X + d[1] * 8 * k - 4 * k, y + d[2] * 8 - 4, 8 * k, 8, CYAN) end end
        R(X - 3 * k, y - 3, 6 * k, 6, WHITE)
        for i = 0, 3 do                                                  -- the breeze
          local p = (a * 1.8 + i * 0.27) % 1
          if q < 0.3 then R(x + 22 + p * 22, y - 14 + i * 9, 12 - p * 4, 2, SOFT) elseif q > 0.7 then R(x - 24 - p * 22, y - 14 + i * 9, 12 - p * 4, 2, SOFT) end
        end
      end },
  }

  ------------------------------------------------------------ the hop as the minute turns
  local BARE = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1 }
  local hops = {
    --- @section minute
    --- @action hop
    --- @en Hops while the digits flip. | Usually
    --- @zh 跳起来，等数字翻过去。 | 平时
    --- @film partly
    { name = "hop", dur = 1.4, up = 0.8, weight = 10, rest = 1, sits = true,
      pose = function(P, c) local u = arc(c, 0.8, 1.4); if u > 0 then P.up = (P.up or 0) + 40 * u; P.al, P.ar = -20, -20 end end },
    --- @action spin
    --- @en Spins in the air and lands with a smile. | A few times an hour; clear, partly, cloudy, fog, night, lost
    --- @zh 转着圈跳，落地笑一下。 | 每小时几次；晴、多云、阴、雾、夜晚、天气走丢了
    --- @film clear
    { name = "spin", dur = 2.6, up = 0.5, weight = 2, rest = 900, skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, lost = 1 },
      pose = function(P, c)
        local q = sm(c, 0.75, 1.4)
        if c > 0.5 then P.sq = 10 * arc(c, 0.5, 0.8) + 10 * arc(c, 1.4, 1.7); P.up = 48 * arc(c, 0.75, 1.4); P.turn = q * 2 % 2 end
        if q > 0 and q < 1 then P.al, P.ar = -20, -20 elseif q >= 1 then P.eye, P.mouth, P.al, P.ar = "happy", "smile", -16, P.sip == nil and -16 or P.ar end
      end },
    --- @action late
    --- @en Is busy humming and forgets, gets knocked into the air, is dizzy, then cross. | A few times a day; clear, partly, cloudy, fog, night
    --- @zh 光顾着哼歌忘了跳，被数字顶飞，头晕，然后生气。 | 每天几次；晴、多云、阴、雾、夜晚
    --- @film cloudy clear
    { name = "late", dur = 4.6, up = 1.12, weight = 0.3, rest = 14400, skies = BARE, sync = true,
      pose = function(P, c)                                              -- busy humming; the new digits knock him into the air
        P.lx, P.ly = 0, 0
        if c < 1.15 then P.lx, P.ly = -6, -5; P.eye = "happy"; P.mouth = c % 0.6 < 0.3 and "o" or "flat"
        elseif c < 2.05 then P.up = 48 * arc(c, 1.12, 2.05); P.rot = floor((c - 1.15) / 0.225 + 0.5) * 3 % 4; P.eye = "wide"
        elseif c < 3 then P.sq = 16 * arc(c, 2.05, 2.5); P.eye, P.t, P.mouth = "dizzy", c, "flat"; P.lean = sin(c * 7) * 6
        else P.brow, P.mouth, P.ly, P.eye = "angry", "sad", 5, "open" end
      end },
    --- @action flip
    --- @en Turns a somersault over the digits, lands on its feet and takes a bow. | About once an hour; clear, partly, cloudy, fog, night
    --- @zh 翻个跟头越过数字，稳稳落地，再鞠一躬。 | 每小时一次左右；晴、多云、阴、雾、夜晚
    --- @film partly
    { name = "flip", dur = 3.4, up = 0.4, weight = 0.4, rest = 3600, skies = BARE, calm = true,
      pose = function(P, c)                                              -- a somersault, and a bow for the audience
        if c < 0.4 then return end
        local q = (c - 0.72) / 0.78
        P.walk, P.lx, P.ly = nil, 0, 0
        P.sq = 12 * arc(c, 0.4, 0.76) + 14 * arc(c, 1.5, 1.8); P.up = 40 * arc(c, 0.72, 1.5)
        if q > 0 and q < 1 then P.rot = floor(q * 4 + 0.5) % 4; P.al, P.ar, P.eye = -14, -14, "open"
        elseif c >= 1.5 then
          local bow = span(c, 2.2, 2.45, 2.85, 3.1)
          P.al = -18 + 28 * bow; if P.sip == nil then P.ar = P.al end
          P.sq = P.sq + 12 * bow; P.ly = 8 * bow; P.eye, P.mouth = bow > 0.3 and "shut" or "happy", bow < 0.3 and "smile" or nil
        end
      end },
    --- @action stumble
    --- @en Comes down too close to the edge, flails its arms, and just makes it back. | A few times a day; clear, partly, cloudy, fog, night
    --- @zh 落地时太靠边，挥着胳膊晃了半天，总算站稳。 | 每天几次；晴、多云、阴、雾、夜晚
    --- @film partly
    { name = "stumble", dur = 4.4, up = 0.8, weight = 0.25, rest = 7200, skies = BARE, calm = true,
      pose = function(P, c)                                              -- comes down too close to the edge, flails, and just makes it back
        if c < 0.8 then return end
        P.x = P.x + 16 * sm(c, 0.8, 1.35) * (1 - sm(c, 3, 3.4)); P.up = 40 * arc(c, 0.8, 1.35); P.walk = nil
        if c < 1.35 then P.al, P.ar = -20, -20
        elseif c < 3 then
          local w = c - 1.35
          P.lean = 6 + 16 * sin(w * 5.7); P.walk = c * 0.7; P.eye, P.lx, P.ly = "wide", 4, 4
          P.al, P.ar = -8 + sin(w * 17) * 16, -8 - sin(w * 17) * 16
        elseif c < 3.4 then P.walk, P.eye = c, "wide"
        else P.sq = 10 * span(c, 3.4, 3.6, 3.9, 4.3); P.eye, P.ly = c < 4.1 and "shut" or "open", 0; if c < 4.1 then P.mouth = "flat" end end
      end,
      front = function(c, B)
        if c > 1.5 and c < 3 then for k = 0, 2 do local p = (c * 1.7 + k / 3) % 1; R(k == 1 and B.L - 8 - p * 24 or B.R + 4 + p * 24, B.top + 4 - 40 * p * (1 - p) + k * 4 + p * 14, 4, 6, CYAN) end end
        local q = (c - 3.6) / 0.6
        if q > 0 and q < 1 then for k = 0, 2 do R(B.L - 22 - q * 24 - k * 8, B.ey + 16 - q * 6 - k * 3, 6 - k, 6 - k, SOFT) end end      -- phew
      end },
    --- @action lazy
    --- @en Can't be bothered to hop, or even to get up. Sinks along with the old digits, gets a push from the new ones, and opens one eye. | A few times a day; clear, partly, cloudy, fog, drizzle, rain, snow, night
    --- @zh 懒得跳，躺着的话连起身都省了。跟着旧数字往下一沉，又被新数字顶回来，睁开一只眼看看。 | 每天几次；晴、多云、阴、雾、小雨、雨、雪、夜晚
    --- @film partly
    { name = "lazy", dur = 3.4, up = 99, weight = 0.25, rest = 7200, sync = true, calm = true,
      skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, rain = 1, drizzle = 1, snow = 1 },
      pose = function(P, c)                                              -- can't be bothered: sinks along with the old digit, gets a push from the new one, and one eye opens
        P.up = (P.up or 0) - 14 * span(c, 1.1, 1.2, 1.22, 1.4) + 12 * arc(c, 1.34, 1.7)
        P.sq = (P.sq or 0) + 8 * arc(c, 1.7, 1.95)
        if not P.rot and not P.turn then P.lean = (P.lean or 0) + 9 * span(c, 1.1, 1.2, 1.25, 1.5) end      -- the last digit goes first
        P.eye = c < 1.9 and (c < 0.3 and "half" or "shut") or c < 2.7 and { "half", "shut" } or c < 3.1 and "shut" or "half"
        P.lx = 0
      end },
    --- @action float
    --- @en Weighs next to nothing by moonlight: rises slowly, hangs in the air and drifts down again. | Now and then; night
    --- @zh 月光下轻飘飘的：慢慢升起来，在半空停一会儿，再慢慢落下。 | 偶尔；夜晚
    --- @film night
    { name = "float", dur = 4.4, up = 0.6, weight = 1, rest = 3600, skies = { night = 1 },
      pose = function(P, c)                                              -- by moonlight he weighs next to nothing
        if c < 0.6 then return end
        local q = (c - 0.85) / 2.75
        P.sq = 12 * arc(c, 0.6, 0.95) + 6 * arc(c, 3.6, 4.1); P.lx, P.ly = 0, 0
        if q > 0 and q < 1 then
          P.up = 46 * sin(q * PI) ^ 0.7; P.walk = c * 0.35; P.lean = sin(q * 9) * 6; P.sq = P.sq - 6 * sin(q * PI)
          P.al, P.ar = -12 + sin(c * 4) * 8, -12 - sin(c * 4) * 8; P.lx, P.ly = -6, q < 0.5 and -6 or 5; P.eye = q > 0.25 and q < 0.7 and "happy" or "open"
        elseif q >= 1 then P.eye, P.mouth = "happy", "smile" end
      end },
    --- @action splash
    --- @en Lands right in a puddle, and jumps in once more because it was fun. | About twice an hour; drizzle, rain
    --- @zh 一脚踩进水洼，水花四溅，觉得好玩，又踩一次。 | 每小时两次左右；小雨、雨
    --- @film rain
    { name = "splash", dur = 3.6, up = 0.5, weight = 1.2, rest = 1800, skies = { rain = 1, drizzle = 1 }, calm = true,
      pose = function(P, c)                                              -- right into the puddle on top of the digits, and once more because it was fun
        if c < 0.5 then return end
        P.al, P.lx2, P.lx, P.ly = 8, 0, 0, 0
        P.sq = 12 * arc(c, 0.5, 0.8) + 14 * arc(c, 1.4, 1.75) + 10 * arc(c, 2.3, 2.6); P.up = 26 * arc(c, 0.75, 1.4) + 18 * arc(c, 1.85, 2.3)
        if P.up > 4 then P.al = -20; P.eye = c < 1.4 and "open" or "happy" elseif c > 1.4 then P.eye = c < 1.8 and "x" or "happy" end
        if c > 1.8 then P.mouth = "smile" end
      end,
      front = function(c, B)
        for k, s in ipairs({ 1.4, 2.3 }) do
          local q, n = c - s, k == 1 and 1 or 0.7
          if q > 0 and q < 0.7 then
            for i = 0, 9 do                                              -- up and out on both sides, back down onto the digits
              local dir, v = i % 2 * 2 - 1, i // 2
              local y = TOP - 4 - (150 + v * 42) * n * q + 420 * q * q
              if y < TOP then R(B.cx + dir * (34 + (50 + (4 - v) * 26) * n * q), y, v % 2 == 0 and 6 or 4, 8, v == 1 and WHITE or CYAN) end
            end
            if q < 0.3 then for dir = -1, 1, 2 do R(B.cx + dir * (50 + q * 90) - 10, TOP - 6, 20, 4, WHITE) end end
          end
        end
      end },
    --- @action skid
    --- @en Lands on ice, runs on the spot, and ends up sitting down. | About twice an hour; snow
    --- @zh 落在冰上打滑，原地狂跑，最后一屁股坐下。 | 每小时两次左右；雪
    --- @film snow
    { name = "skid", dur = 4.6, up = 0.8, weight = 2, rest = 900, skies = { snow = 1 }, calm = true,
      pose = function(P, c)                                              -- ice! he runs on the spot, and down he sits
        if c < 0.8 then return end
        P.dx, P.lx, P.ly = 0, 0, 0
        if c < 1.35 then P.up = 40 * arc(c, 0.8, 1.35); P.al, P.ar = -20, -20
        elseif c < 2.5 then
          local w = c - 1.35
          P.walk = c * 2.4; P.lean = sin(w * 8.5) * 16; P.x = P.x - sin(w * 5.5) * 12; P.eye = "wide"
          P.al, P.ar = -8 + sin(w * 19) * 16, -8 - sin(w * 19) * 16
        elseif c < 2.8 then P.up = 22 * arc(c, 2.5, 2.8); P.al, P.ar, P.eye = -24, -24, "wide"
        elseif c < 4.2 then
          P.duck, P.sit, P.al, P.ar = 16, 0, 14, 14                      -- on his bottom, legs out in front
          P.sq = 16 * arc(c, 2.8, 3.1); P.eye = c < 3.4 and "x" or c < 3.9 and (c % 0.3 < 0.12 and "blink" or "open") or "happy"
        else P.up = 10 * arc(c, 4.2, 4.5) end
      end,
      front = function(c, B)
        local q = (c - 2.8) / 0.6
        if q > 0 and q < 1 then for i = 0, 7 do local dir, v = i % 2 * 2 - 1, i // 2; R(B.cx + dir * (44 + q * (20 + v * 9)), TOP - 8 - v * 5 - 26 * q * (1.5 - q), 6 - q * 3, 6 - q * 3, WHITE) end end
      end },
  }

  ------------------------------------------------------------ Claude is using a tool
  local work = {}
  --- @section messages
  --- @action tool.read
  --- @en Reads a book line by line and turns the page. | Reading and searching files
  --- @zh 看书，一行行看完再翻页。 | 读文件、搜索
  --- @film partly
  work.read = {                                                          -- reading code: a book
    pose = function(t)
      local c = t % 4.2
      return { x = 206, al = 16, ar = 16, lx2 = -10, rx2 = 10, ly = 2, lx = c < 3.4 and -5 + floor(c % 1.13 / 1.13 * 5) * 2.5 or 4, eye = c > 3.5 and c < 3.65 and "blink" or "open", sq = c > 3.4 and 4 or 0 }
    end,
    front = function(t, B)
      local c, x, y = t % 4.2, B.cx, TOP - 30
      R(x - 44, y - 2, 88, 30, WINE); R(x - 40, y - 4, 38, 28, WHITE); R(x + 2, y - 4, 38, 28, WHITE); R(x - 2, y - 2, 4, 28, SOFT)
      for i = 0, 3 do R(x - 34, y + 2 + i * 5, i % 2 == 0 and 26 or 18, 2, c < 3.4 and floor(c / 1.13) == i and GOLD or SLATE); R(x + 8, y + 2 + i * 5, i % 2 == 0 and 18 or 26, 2, SLATE) end
      local q = (c - 3.4) / 0.6
      if q > 0 and q < 1 then local w, z = 38 * cos(q * PI), y - 8 - sin(q * PI) * 8; R(x + 2 + min(0, w), z, abs(w), 30, WHITE); R(x + w, z, 2, 30, SOFT) end      -- the page turning
    end }
  --- @action tool.term
  --- @en Runs on a treadmill in front of a terminal. | Running commands, and any tool not sorted elsewhere
  --- @zh 在跑步机上跑，前面摆着终端。 | 跑命令，以及没有归类的工具
  --- @film partly
  work.term = {                                                          -- running a command: running
    pose = function(t) local s = sin(t * 18); return { x = 214, up = 10 + max(0, s) * 4, turn = -0.2, lean = -8, walk = t * 1.5, al = s * 10, ar = -s * 10, eye = blink(t) } end,
    front = function(t, B)
      R(150, TOP - 10, 124, 8, SLATE); R(150, TOP - 2, 6, 4, STEEL); R(268, TOP - 2, 6, 4, STEEL)
      for i = 0, 6 do R(152 + (i * 18 + t * 110) % 112, TOP - 10, 8, 2, WHITE) end
      R(144, TOP - 52, 4, 50, STEEL); R(114, TOP - 74, 48, 36, STEEL); R(118, TOP - 70, 40, 28, 0)                                       -- a terminal to watch
      R(122, TOP - 66, 4, 2, MINT); R(126, TOP - 64, 4, 2, MINT); R(122, TOP - 62, 4, 2, MINT); if t % 0.8 < 0.4 then R(132, TOP - 62, 8, 2, MINT) end
      for i = 0, 1 do R(122, TOP - 56 + i * 6, ({ 28, 16, 32, 22, 12 })[(floor(t * 5) + i) % 5 + 1], 2, i == 0 and SLATE or MINT) end
      for k = 0, 1 do local p = (t * 1.4 + k * 0.5) % 1; R(B.R + 2 + p * 24, B.ey - 4 - p * 10 + k * 8, 4, 6, CYAN) end
      for k = 0, 2 do local p = (t * 2.2 + k / 3) % 1; R(B.R + 14 + p * 30, B.ey + 6 + k * 14, 14, 2, SLATE) end
    end }
  -- how high the water stands at x; cx: where he is
  local function sea(t, x, cx) return 8 + 6 * sin(t * 3 + (x - 34) / 16 * 0.7) + max(0, 14 - abs(x - cx) / 6) end
  --- @action tool.web
  --- @en Surfs. | Looking things up on the web, MCP tools
  --- @zh 冲浪。 | 查网页、MCP 工具
  --- @film partly
  work.web = { still = true, sea = sea,                                  -- surfing the web
    pose = function(t) local s = sin(t * 1.9); return { x = 204 + sin(t * 0.8) * 10, up = 22 + sin(t * 1.9 + 1) * 8, lean = s * 9, turn = -0.14, al = -10 + s * 12, ar = -10 - s * 12, eye = t % 5 > 3.6 and "happy" or blink(t) } end,
    front = function(t, B)
      local s, y = sin(t * 1.9), B.bot + 16
      for i = 0, 11 do R(B.cx - 62 + i * 10, y - (i - 5.5) * s * 1.1 - (i == 0 and 4 or 0), 12, 6, i % 4 == 1 and RED or GOLD) end      -- the board
      for i = 0, 15 do
        local x = 34 + i * 16
        local h = sea(t, x, B.cx)
        R(x, TOP - h, 16, h, BLUE); R(x, TOP - h, 16, 4, CYAN); if i % 3 == floor(t * 3) % 3 then R(x + 4, TOP - h - 2, 8, 2, WHITE) end
      end
      for k = 0, 4 do local p = (t * 1.6 + k / 5) % 1; R(B.cx + 60 + p * 30, y - 4 - 80 * p * (1 - p) + k * 2, 6 - p * 3, 6 - p * 3, k % 2 == 0 and WHITE or CYAN) end
    end }
  --- @action tool.pen
  --- @en Types on a laptop while code floats up. | Editing code, and starting sub-agents
  --- @zh 敲笔记本电脑，代码往上飘。 | 改代码，以及派分身
  --- @film partly
  work.pen = {                                                           -- changing code: a laptop
    pose = function(t) local k = floor(t * 10); return { x = 206, al = k % 2 == 1 and 14 or 22, ar = k % 2 == 1 and 22 or 14, lx = ({ -4, -2, 0, 2, 4 })[floor(t * 5) % 5 + 1], ly = 2, eye = blink(t), sq = k % 5 == 0 and 2 or 0 } end,
    front = function(t, B)
      K.laptop(B.cx, 40)
      K.layer(8)
      local cs, ws = { GOLD, WHITE, MINT, PINK }, { 36, 22, 44, 28, 16, 32 }
      for k = 0, 5 do local p = (t * 0.4 + k / 6) % 1; R(B.cx - 60 - ({ 44, 30, 52 })[k % 3 + 1] / 2 - k % 2 * 8, 118 - p * 98, ws[k + 1], 6, cs[k % 4 + 1]) end
    end }
  work.team = work.pen                                                   -- sending out sub-agents: the crew beside him tells the rest
  return { rest = rest, hops = hops, work = work }
end
