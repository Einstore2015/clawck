-- Small things Clawd does every minute or two, on top of whatever pose he is in: outfit and pose stay as they are.
-- { name, dur, uses = { part, ... }, skies, poses, weight, rest, pose = f(P, a, v), front = f(a, B, P, v), dip = f(a), dots = f(a) }
--   uses: the parts of him it needs. It is not drawn while his outfit (`busy` in weather_scenes.lua) or his resting pose
--     (`busy` in moves.lua) needs one of them too. face: his eyes, in plain sight; mouth; head: the space on top of it;
--     left, right: that arm, arm: either of them; body: its height; feet: standing on them; front: not his back to you
--     none at all, {}: it goes with everything, so its pose has to look at P for how he lies (rot, duck, sit, squat, turn)
--   pose changes P, which already holds the outfit and the resting pose; a: seconds since it started
--   v is settled at the start: side, -1 or 1, a free arm if it uses one; inward, the side with more room
--   poses = { [resting pose] = true }: only in these, see moves.lua. It knows how he lies then, so uses is only for the outfit
--   dip: how far the two digits under him sink, in pixels; dots: the colon, as in skits.lua
-- skies, weight and rest work as in director.lua.
-- This file has the ones for any sky and for lying about; those that belong to one kind of weather, its outfit or its poses are in
--   gestures_weather.lua: clear skies, rain and snow; gestures_rough.lua: storm, wind and heat
return function(K)
  local R, C, TOP = K.R, K.C, K.TOP
  local floor, sin, cos, exp, abs, max, min = math.floor, math.sin, math.cos, math.exp, math.abs, math.max, math.min
  local SKIN, LITE, DEEP, WHITE, SOFT, GOLD, CYAN, MINT, PINK, VIOLET = C.SKIN, C.LITE, C.DEEP, C.WHITE, C.SOFT, C.GOLD, C.CYAN, C.MINT, C.PINK, C.VIOLET
  local QUIET, SOME, LOUD = { 1, 1200 }, { 0.7, 1800 }, { 0.4, 3600 }    -- weight and rest: the bigger the movement, the rarer
  local kit = K.kit; local props = kit.props(K)
  local span, arc, spring = kit.span, kit.arc, kit.spring
  local function to(P, k, v, q) local w = P[k] or 0; P[k] = w + (v - w) * q end      -- pull one part toward v
  local function add(P, k, v) P[k] = (P[k] or 0) + v end
  local function mouth(B, w, h)
    local y, under = B.ey + 22, 0
    if B.scarf then y = y - 4; if h > B.chin - y then h, under = B.chin - y, 4 end end      -- it goes on behind the scarf, which is drawn again on top
    if h > 0 then R(B.cx - w / 2, y, w, h + under, 0); if h > 6 then R(B.cx - w / 2 + 2, y + h - 4, w - 4, 4 + under, PINK) end end
    if B.scarf then B.scarf() end
  end
  local L = {}
  local function new(name, dur, how, uses, g) g.name, g.dur, g.uses, g.weight, g.rest = name, dur, uses, how[1], how[2]; L[#L + 1] = g end

  local function upright(P) return not P.rot and (P.sit or P.squat or not P.duck) end      -- what only looks right off his belly and off his back
  local function flat(P) return P.duck and not P.sit and not P.squat end
  local function tall(P) return upright(P) and not P.squat end           -- there is room for a mouth
  --- @section gestures
  --- @action glance
  --- @en Tilts its head, looks at you and blinks. | partly, cloudy, fog, drizzle, rain, snow, storm, wind, hot, night
  --- @zh 歪着头看你，眨眨眼。 | 多云、阴、雾、雨、雪、雷雨、大风、高温、夜晚
  --- @film partly
  new("glance", 3, QUIET, { "face" }, {                                  -- a look at you, head to one side
    pose = function(P, a, v)
      P.lx, P.ly = 0, flat(P) and kit.CHIN_UP or 0; if upright(P) then to(P, "lean", v.side * 16, span(a, 0.2, 0.45, 2.4, 2.8)) end
      add(P, "sq", 4 * arc(a, 0.05, 0.4))
      P.eye = (a > 0.8 and a < 0.92 or a > 1.1 and a < 1.22) and "blink" or a > 1.5 and a < 2.5 and "happy" or "open"
    end })

  --- @action yawn
  --- @en Yawns with a tear in its eye. | All that take gestures, except storm and wind; more often at night
  --- @zh 打个大哈欠，挤出一滴眼泪。 | 能演小动作的场景都有，雷雨和大风除外；夜晚更常见
  --- @film night
  new("yawn", 3.4, QUIET, { "mouth", "body" }, { skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, drizzle = 1, rain = 1, snow = 1, night = 2, hot = 1 },
    pose = function(P, a)
      local q = span(a, 0.5, 1.2, 2, 2.4)
      add(P, "sq", -8 * q); to(P, "lean", -6, q); P.lx, P.ly = 0, 0
      P.eye = a < 0.6 and "half" or a < 2.3 and "shut" or a < 2.9 and "half" or a < 3.05 and "blink" or "open"
    end,
    front = function(a, B, P, v)
      local q = span(a, 0.6, 1.2, 1.9, 2.3); if q > 0.05 then mouth(B, 8 + 14 * q, 4 + 14 * q) end
      if a > 1.9 and a < 3 then R(v.side < 0 and B.L + 10 or B.R - 14, B.ey + 12 + (a - 1.9) * 14, 4, 6, CYAN) end      -- a tear
    end })

  --- @action scratch
  --- @en Scratches its head with either hand. | clear (left hand only), partly, cloudy, fog, storm, wind, hot, night
  --- @zh 挠头，左右手都可能。 | 晴（只用左手）、多云、阴、雾、雷雨、大风、高温、夜晚
  --- @film cloudy
  new("scratch", 2.8, QUIET, { "head", "arm", "body" }, {
    pose = function(P, a, v)
      local s, q = v.side, span(a, 0, 0.3, 2.3, 2.7)
      local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      if q > 0.6 then P[arm], P[reach] = 0, -18 else to(P, arm, -30, q / 0.6) end      -- tucked in: front draws it raised
      to(P, "lean", s * 6, q); to(P, "lx", s * 6, q); to(P, "ly", -4, q)
      if a > 0.4 and a < 2.2 then P.eye = a % 1.1 < 0.12 and "blink" or "half" end
    end,
    front = function(a, B, P, v)
      local s = v.side; if span(a, 0, 0.3, 2.3, 2.7) <= 0.6 then return end
      local w, x = floor(a * 9) % 2 * 6, s < 0 and B.L - 14 or B.R - 2
      R(x, B.top - 12, 16, 46, SKIN); R(x, B.top + 32, 16, 2, DEEP)      -- up along his side, then in over his head
      local hx = s < 0 and x + w or x - 14 - w
      R(hx, B.top - 14, 30, 12, SKIN); R(hx, B.top - 14, 30, 2, LITE); R(hx + (s < 0 and 14 or 0), B.top - 2, 16, 2, DEEP)
      if w == 0 then R(B.cx + s * 14, B.top - 14, 4, 6, SOFT); R(B.cx + s * 6, B.top - 20, 4, 6, SOFT) end
    end })

  local function gnat(a) if a > 2.7 then return end local g = a * 3.4 + 2; return cos(g) * 62, -16 - 14 * sin(g * 2.6) - 12 * (1 - cos(g) ^ 2) end
  --- @action fly
  --- @en Follows a bug that circles it, lands on its head and flies off. When Clawd is on its back, the bug lands on a foot. | partly, cloudy, fog, hot, night
  --- @zh 盯着一只小虫绕圈，小虫落到头上，又飞走。四脚朝天时落在脚上。 | 多云、阴、雾、高温、夜晚
  --- @film partly
  new("fly", 4.4, QUIET, { "face", "head" }, { skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, hot = 1 },      -- it circles him, sits down on his head, and off it goes
    pose = function(P, a, v)
      local gx, flip = gnat(a), P.rot and -1 or 1                        -- on his back everything is upside down, and it sits on a foot
      if gx then P.lx, P.ly, P.eye = flip * v.side * max(-8, min(8, gx / 7)), -5 * flip, "open"
      elseif a < 3.5 then P.lx, P.ly, P.eye = 0, -6 * flip, (a < 2.9 or a % 0.4 >= 0.15) and "wide" or "blink"
      else P.lx, P.eye = 0, "happy" end
      P.walk = nil
      if P.rot then if a > 3.4 and a < 4.1 then P.walk = a end else add(P, "sq", 6 * arc(a, 3.4, 3.7)); add(P, "up", 10 * arc(a, 3.5, 3.8)) end
    end,
    front = function(a, B, P, v)
      local x, y = gnat(a)
      if not x then local q = max(0, a - 3.55); x, y = (B.rot == 2 and 16 or 8) + q * 130, -4 - q * 110 end
      x, y = B.cx + v.side * x, B.top + y
      R(x - 5, y - 8, 10, 8, VIOLET)
      if a > 2.7 and a < 3.55 then R(x - 7, y - 10, 6, 4, WHITE) else local f = floor(a * 18) % 2 * 4; R(x - 9, y - 14 + f, 6, 6, WHITE); R(x + 3, y - 14 + f, 6, 6, WHITE) end
    end })

  --- @action stretch
  --- @en Raises both arms, stretches up and slumps back. | partly, cloudy, fog, snow, storm, wind, hot, night
  --- @zh 举起双手伸懒腰，再一下子松下来。 | 多云、阴、雾、雪、雷雨、大风、高温、夜晚
  --- @film snow
  new("stretch", 3, SOME, { "left", "right", "body" }, {
    pose = function(P, a)
      local q, d = span(a, 0, 0.7, 1.8, 2), arc(a, 1.9, 2.5)
      for _, arm in ipairs({ "al", "ar" }) do to(P, arm, -34, q); to(P, arm, 10, d) end
      if P.squat and a < 2.8 then P.lx2, P.rx2 = 0, 0 end                 -- out from under the scarf
      add(P, "sq", 10 * d - 14 * q); if a > 0.9 and a < 1.8 then add(P, "dx", floor(a * 18) % 2 * 2) end
      P.eye = a > 0.3 and a < 2 and "shut" or a >= 2 and a < 2.8 and "happy" or P.eye
    end })

  --- @action sneeze
  --- @en Holds it back, then sneezes. Its sunglasses slip down if it wears any. | All that take gestures; less often
  --- @zh 憋了一会儿，打个喷嚏。戴着墨镜时会被震下来。 | 能演小动作的场景都有，次数较少
  --- @film rain
  new("sneeze", 2.8, LOUD, { "mouth", "body" }, {
    pose = function(P, a, v)
      local s, b, n = v.inward, span(a, 0.1, 0.5, 1.25, 1.35), span(a, 1.3, 1.38, 1.8, 2.3)
      add(P, "lean", s * (18 * n - 10 * b)); add(P, "sq", 6 * n - (8 + floor(a * 7) % 2 * 4) * b); add(P, "dx", s * floor(10 * n))
      P.eye = a > 0.2 and a < 1.3 and (a < 0.7 and "half" or "blink") or a >= 1.3 and a < 1.9 and "x" or a >= 1.9 and a < 2.5 and (a % 0.3 < 0.12 and "blink" or "open") or P.eye
      P.slip = 24 * span(a, 1.34, 1.42, 2.2, 2.4); to(P, "ly", -8, span(a, 1.3, 1.4, 2.2, 2.4))
    end,
    front = function(a, B, P, v)
      if a > 0.7 and a < 1.3 then mouth(B, 12, 10) elseif a >= 1.3 and a < 1.7 and P.sip == nil then mouth(B, 20, 8) end      -- his glasses are there by then
      local q, s = a - 1.32, v.inward
      if q > 0 and q < 0.5 then
        local z = q < 0.3 and 6 or 4
        for i = 0, 6 do local g = (i - 3) * 0.22; R((s < 0 and B.L - 6 or B.R) + s * q * (110 + i % 3 * 40) * cos(g), B.ey + 24 + q * 110 * sin(g) + q * q * 60, z, z, i % 2 == 0 and CYAN or WHITE) end
      end
    end })

  local function dip(a) return spring(a - 1.05, 12) end
  --- @action stomp
  --- @en Jumps on the two digits under its feet; they sink and spring back. | All that take gestures; less often, and only while standing
  --- @zh 跳起来一踩，脚下两个数字沉下去再弹回来。 | 能演小动作的场景都有，次数较少，站着时才演
  --- @film partly
  new("stomp", 2.6, LOUD, { "feet", "body" }, { dip = dip,               -- are they loose? two digits give way and spring back
    pose = function(P, a)
      add(P, "up", 26 * arc(a, 0.7, 1.05) - dip(a)); add(P, "sq", 10 * arc(a, 0.4, 0.75) + 12 * span(a, 1.05, 1.08, 1.12, 1.3))
      to(P, "al", -18, arc(a, 0.7, 1.15)); to(P, "ar", -18, arc(a, 0.7, 1.15)); P.lx = 0; to(P, "ly", 6, span(a, 0, 0.2, 1.7, 1.9))
      P.eye = a < 1.05 and "open" or a < 1.8 and "wide" or a < 2.5 and "happy" or P.eye
    end,
    front = function(a, B)
      local q = (a - 1.05) / 0.35
      if q > 0 and q < 1 then for k = -1, 1, 2 do R(B.cx + k * (54 + q * 22) - 4, TOP - 6 - q * 8, 8, 4, SOFT); R(B.cx + k * (50 + q * 12) - 2, TOP - 14 - q * 12, 4, 4, SOFT) end end
    end })

  ---------------------------------------------------------- light ones: they leave his height alone, so they also go with lying down
  local function spot(B, dx, dy)                                         -- a place on his face, from between the eyes; also when he is upside down
    if B.rot == 2 then return B.cx - dx, B.top + B.bot + 16 - B.ey - dy end
    return B.cx + dx, B.ey + dy
  end
  local function hand(B, s, d, y)                                        -- a forearm across his front, the hand d from the middle
    local x = s < 0 and B.L - 4 or B.cx + d
    local w = s < 0 and B.cx - d - x or B.R + 4 - x
    R(x, y, w, 14, SKIN); R(x, y, w, 2, LITE); R(x, y + 12, w, 2, DEEP); R(s < 0 and x + w or x - 2, y, 2, 14, DEEP)
  end

  --- @action hum
  --- @en Hums a tune with its eyes shut, and notes float up. | All that take gestures, in any pose
  --- @zh 闭着眼睛哼歌，音符一个个飘上去。 | 能演小动作的场景都有，什么姿势都行
  --- @film partly
  new("hum", 4.4, QUIET, {}, {                                             -- humming to himself, with his back to you as well
    pose = function(P, a)
      if a > 4 then return end
      local beat = a % 0.8 < 0.4
      add(P, "sq", beat and 4 or 0); P.lx = beat and -4 or 4; P.eye = a % 3.2 < 1.6 and "happy" or "shut"; if flat(P) then P.ly = -6 end
      if upright(P) and not P.turn then to(P, "lean", sin(a * 3.93) * 7, span(a, 0, 0.4, 3.5, 4)); if tall(P) then P.mouth = beat and "o" or "flat" end end
    end,
    front = function(a, B, P, v)
      local s, y = v.inward, B.rot == 2 and TOP - 44 or B.ey - 14
      for k = 0, 3 do
        local q = (a - 0.3 - k * 0.8) / 1.6
        if q > 0 and q < 1 then props.note((s < 0 and B.L - 34 or B.R + 18) + s * q * 34 + sin(q * 9 + k) * 5, y - q * 46, ({ GOLD, MINT, PINK })[k % 3 + 1], k % 2 == 1) end
      end
    end })

  --- @action wave
  --- @en Raises a hand and waves; with its back to you, over the shoulder. | All that take gestures, except when it lies on its back; clear and rain (left hand only)
  --- @zh 举起手朝你挥挥；背对你时头也不回地挥。 | 能演小动作的场景都有，四脚朝天时除外；晴天和雨天只用左手
  --- @film clear
  new("wave", 3, QUIET, { "arm" }, {
    pose = function(P, a, v)
      local s, q = v.side, span(a, 0, 0.3, 2.5, 2.8)
      local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      if P.turn then to(P, arm, -18 + sin(a * 13) * 7, q); return end    -- over his shoulder, without looking round
      if q > 0.6 then P[arm], P[reach] = flat(P) and -8 or 0, -18 else to(P, arm, -26, q / 0.6) end      -- tucked in: front draws it raised
      if upright(P) then to(P, "lean", -s * 6, q) end
      if q > 0.3 then P.lx, P.eye = 0, a > 0.5 and a < 2.4 and "happy" or "open" end
    end,
    front = function(a, B, P, v)
      if P.turn or span(a, 0, 0.3, 2.5, 2.8) <= 0.6 then return end
      local s = v.side; local x, w = s < 0 and B.L - 14 or B.R - 2, s * (floor(a * 7) % 2 * 10 - 2)
      local y = B.top + (P.low or 0)                                     -- not through an umbrella that is pulled down
      R(x, y + 6, 16, 18, SKIN); R(x, y + 22, 16, 2, DEEP)
      R(x + w, y - 14, 16, 22, SKIN); R(x + w, y - 14, 16, 2, LITE)
    end })

  --- @action time
  --- @en Looks down at the clock, first the hours, then the minutes. Its sunglasses go up on its forehead for that. | All that take gestures, in any pose
  --- @zh 低头瞄一眼时钟，先看小时，再看分钟。戴着墨镜时会先推到额头上。 | 能演小动作的场景都有，什么姿势都行
  --- @film partly
  new("time", 3.2, QUIET, {}, {                                          -- what time is it? first the hours, then the minutes under him
    pose = function(P, a)
      local q, flip = span(a, 0.1, 0.35, 2.2, 2.5), P.rot and -1 or 1
      if P.turn then to(P, "turn", 0.3, q) end                           -- his back to you: over his shoulder
      if q > 0.5 then
        P.lx, P.ly, P.eye = flip * (a < 1.2 and -6 or 4), flat(P) and 0 or (P.sip ~= nil and 12 or P.squat and 2 or 6) * flip,      -- lower with sunglasses above, higher with a scarf below
          (flat(P) or a > 1.14 and a < 1.24) and "half" or "open"
        P.walk = nil
      elseif a > 2.5 then P.lx, P.ly, P.eye = 0, P.rot and -2 or 0, a < 2.62 and "blink" or a < 3 and "happy" or "open" end
      P.slip = -(flat(P) and 12 or 22) * q                               -- his sunglasses go up, but not over the edge: black is a hole there
      if upright(P) and not P.turn then to(P, "lean", a < 1.2 and -12 or -4, q) end
    end })

  --- @action wink
  --- @en Winks, and a little star flies off. | partly, cloudy, fog, drizzle, rain, snow, storm, wind, hot, night
  --- @zh 朝你眨一只眼，飞出一颗小星星。 | 多云、阴、雾、小雨、雨、雪、雷雨、大风、高温、夜晚
  --- @film cloudy
  new("wink", 2.4, QUIET, { "face" }, {                                  -- at you, with a little star
    pose = function(P, a, v)
      if a > 2.2 then return end
      P.lx, P.ly, P.eye = 0, flat(P) and kit.CHIN_UP or 0, "open"
      if a > 0.6 and a < 1.5 then P.eye = v.side < 0 and { "happy", "open" } or { "open", "happy" } end
      if upright(P) then to(P, "lean", v.side * 9, span(a, 0.3, 0.6, 1.6, 2)); if a > 0.6 and a < 1.8 and tall(P) then P.mouth = "smile" end end
    end,
    front = function(a, B, P, v)
      local q = (a - 0.65) / 0.9
      if q <= 0 or q >= 1 then return end
      local x, y = spot(B, v.side * 36, -2); local z = q < 0.15 and 2 or q < 0.75 and 4 or 2
      x, y = x + (B.rot == 2 and -1 or 1) * v.side * q * 56, y - 40 * q * (1.6 - q)
      R(x - z * 2, y, z * 5, z, GOLD); R(x, y - z * 2, z, z * 5, GOLD); R(x - z, y - z, z * 3, z * 3, GOLD); R(x, y, z, z, WHITE)
    end })

  local POP = 3
  local function bubble(a)                                               -- how big it is, nil: not there. It breathes with him, once too often
    if a > 0.5 and a < POP then return a < 1.9 and 5 + 4 * sin((a - 0.5) * 4.3 - 1.2) or 3 + 13 * (a - 1.9) / 1.1 end
  end
  --- @action nap
  --- @en Nods off with a bubble at its nose, until the bubble pops. | All that take gestures, except storm and wind; not with its back to you
  --- @zh 打起瞌睡，鼻涕泡越吹越大，啪地破了，惊醒。 | 能演小动作的场景都有，雷雨和大风除外；背对你时不演
  --- @film partly
  new("nap", 4.4, QUIET, { "front" }, { skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, drizzle = 1, rain = 1, snow = 1, night = 1, hot = 1 },      -- nods off, until the bubble at his nose pops
    pose = function(P, a)
      P.lx, P.walk = 0, nil; if flat(P) then P.ly = -6 end
      if a < POP then add(P, "sq", floor(span(a, 0.1, 0.6, 2.9, 3) * (2 + sin(a * 4.3)) + 0.5) * 2); P.eye = a < 0.3 and "half" or "shut"
      else
        local b = a - POP                                                -- wide awake: what was that?
        add(P, "up", 10 * arc(b, 0, 0.25)); P.slip = flat(P) and 0 or 14 * span(b, 0, 0.1, 0.8, 1)
        P.eye = b < 0.8 and (flat(P) and "open" or "wide") or b % 0.3 < 0.12 and "blink" or "open"; if b > 0.3 and b < 0.8 then P.lx = b < 0.55 and -6 or 6 end
      end
    end,
    front = function(a, B, P, v)
      local r = bubble(a)
      if r then
        r = floor(r / 2 + 0.5) * 2; local x, y = spot(B, v.side * (4 + r), 14)
        props.disc(x, y, r, SOFT); if r > 4 then R(x - r / 2, y - r / 2, 4, 4, WHITE) end
      else local x, y = spot(B, v.side * 18, 14); props.burst(x, y, a, POP, WHITE, 7) end
    end })

  --- @action clap
  --- @en Claps its hands. | partly, cloudy, fog, snow, storm, wind, hot, night
  --- @zh 拍拍手。 | 多云、阴、雾、雪、雷雨、大风、高温、夜晚
  --- @film partly
  new("clap", 2.6, SOME, { "left", "right", "front" }, {
    pose = function(P, a)
      if a > 0.15 and a < 2.35 then
        local y = flat(P) and -8 or 0
        P.al, P.ar, P.lx2, P.rx2, P.lx, P.eye = y, y, -18, -18, 0, "happy"      -- tucked in: front draws them
        if flat(P) then P.ly = -10 end                                   -- looking over his hands
        add(P, "sq", a * 4 % 1 < 0.35 and 2 or 0)
      end
    end,
    front = function(a, B)
      if a <= 0.15 or a >= 2.35 then return end
      local c, y = a * 4 % 1, min(B.ey + 24, B.bot - 14)
      local d = c < 0.35 and 2 or 2 + 22 * sin((c - 0.35) / 0.65 * 3.14159)
      hand(B, -1, d, y); hand(B, 1, d, y)
      if c < 0.35 then local l = c < 0.18 and 0 or 4; for k = -1, 1 do R(B.cx + k * (12 + l) - 2, y - 10 - l + abs(k) * 4, 4, 6, GOLD) end end
    end })

  ---------------------------------------------------------- on his feet or sitting
  --- @action nod
  --- @en Nods twice and smiles. | All that take gestures; not lying down
  --- @zh 笑着点两下头。 | 能演小动作的场景都有，趴着、躺着时除外
  --- @film partly
  new("nod", 2.2, QUIET, { "front", "body" }, {
    pose = function(P, a)
      local d = arc(a, 0.3, 0.75) + arc(a, 0.85, 1.3)
      add(P, "sq", (P.squat and 5 or 8) * d); P.lx, P.ly = 0, (P.squat and 3 or 6) * d
      if a > 0.2 and a < 1.8 then P.eye, P.mouth = "happy", tall(P) and "smile" or nil end
    end })

  --- @action no
  --- @en Shakes its head with its eyes shut. | All that take gestures; not lying down
  --- @zh 闭着眼睛摇头。 | 能演小动作的场景都有，趴着、躺着时除外
  --- @film cloudy
  new("no", 2.4, QUIET, { "front", "body" }, {                           -- shakes his head, eyes shut: certainly not
    pose = function(P, a)
      if a > 0.2 and a < 2.1 then P.mouth, P.lx, P.eye = tall(P) and "flat" or nil, 0, a < 1.7 and "shut" or "open" end
      if a > 0.3 and a < 1.7 then P.turn = 0.15 * sin((a - 0.3) * 13.46) end      -- three times to and fro, and back in the middle
    end })

  --- @action shrug
  --- @en Lifts both hands: no idea. | partly, cloudy, fog, snow, storm, wind, hot, night; less often
  --- @zh 两手一摊：我也不知道。 | 多云、阴、雾、雪、雷雨、大风、高温、夜晚，次数较少
  --- @film partly
  new("shrug", 2.6, SOME, { "left", "right", "front", "body" }, {        -- no idea either
    pose = function(P, a, v)
      local q = span(a, 0.2, 0.42, 1.5, 1.7)
      for _, k in ipairs({ "al", "ar" }) do to(P, k, -12, q) end
      P.lx2, P.rx2 = 6 * q, 6 * q; add(P, "sq", 8 * arc(a, 1.6, 1.95) - 6 * q); to(P, "lean", v.side * 7, q)
      if q > 0.2 then P.lx, P.ly, P.eye, P.mouth = v.side * 5, -4, "half", tall(P) and "flat" or nil end
    end,
    front = function(a, B)
      if span(a, 0.2, 0.42, 1.5, 1.7) > 0.8 then for s = -1, 1, 2 do local x = s < 0 and B.L - 22 or B.R + 14; R(x, B.al - 6, 8, 8, SKIN); R(x, B.al - 6, 8, 2, LITE) end end      -- palms up
    end })

  local function wobble(q, n) return q > 0 and n * exp(-q * 2.4) * sin(q * 15) or 0 end
  --- @action jelly
  --- @en Pokes its belly and wobbles all over like jelly, then pokes it harder. | All that take gestures; less often, not lying down
  --- @zh 戳一下肚子，全身像果冻一样晃，觉得好玩，又用力戳一下。 | 能演小动作的场景都有，次数较少，趴着、躺着时除外
  --- @film partly
  new("jelly", 3.8, SOME, { "arm", "front", "body" }, {                  -- pokes his belly, and all of him wobbles. Once more, harder
    pose = function(P, a, v)
      local arm, reach = v.side < 0 and "al" or "ar", v.side < 0 and "lx2" or "rx2"
      if a > 0.2 and a < 2.1 then P[arm], P[reach] = 0, -18 end          -- tucked in: front draws it
      add(P, "sq", (P.squat and 0.5 or 1) * (wobble(a - 0.6, 10) + wobble(a - 1.75, 16))); add(P, "lean", v.side * (wobble(a - 0.7, 7) + wobble(a - 1.85, 12)))
      P.lx, P.ly = 0, a < 1.75 and 4 or 0
      P.eye = a < 0.6 and "open" or a < 1.1 and "wide" or a < 1.75 and "open" or a < 3.4 and "happy" or "open"
    end,
    front = function(a, B, P, v)
      if a > 0.2 and a < 2.1 then hand(B, v.side, 38 - 24 * max(arc(a, 0.4, 0.8), arc(a, 1.5, 2)), min(B.ey + 24, B.bot - 18)) end
    end })

  ---------------------------------------------------------- flat on his belly
  local FLOP, BELLY, BACK = { flop = true }, { belly = true }, { back = true }
  local function press(a) return a < 0.7 and 0 or a < 0.8 and (a - 0.7) * 160 or a < 1.7 and 16 or a < 2.6 and -34 * exp(-(a - 1.7) * 2.6) * abs(sin((a - 1.7) * 7)) or 0 end
  --- @action poke
  --- @en Pushes the upper dot of the colon down onto the lower one. It jumps back up, and Clawd is startled, then amused. | On its belly: clear, partly, cloudy, fog, night
  --- @zh 把冒号上面那个点往下按，一松手它弹得老高，先吓一跳，然后乐了。 | 趴着时：晴、多云、阴、雾、夜晚
  --- @film clear
  new("poke", 3.6, QUIET, { "left" }, { poses = FLOP,                    -- his hand lies right on the colon: he pushes the upper dot down, lets go, and it jumps
    dots = function(a) if a > 0.3 and a < 3 then return { { 152, TOP + 16 + press(a) }, { 152, TOP + 44, true } } end end,
    pose = function(P, a)
      if a < 0.2 or a > 3.3 then return end
      P.al = a < 0.45 and -4 or a < 1.7 and 8 + press(a) or a < 2.6 and -14 or 8      -- 8: the hand just touches the dot
      P.lx, P.ly = a < 2.8 and (P.sip ~= nil and -4 or -8) or 0, a > 1.7 and a < 2.3 and -6 or kit.CHIN_UP      -- wide eyes need the room above them
      P.eye = a < 1.6 and "open" or a < 2.2 and (P.sip == nil and "wide" or "open") or a < 3.1      -- wide eyes show above his sunglasses
        and "happy" or "open"
      if a > 1.7 and a < 1.95 then add(P, "up", 6 * arc(a, 1.7, 1.95)) end
    end })

  --- @action inch
  --- @en Crawls to the edge like a caterpillar, looks down into the gap, and backs off in a hurry. | On its belly: clear, partly, cloudy, fog, night
  --- @zh 像毛毛虫一样拱到边上，往缝里一看，赶紧退回来。 | 趴着时：晴、多云、阴、雾、夜晚
  --- @film partly
  new("inch", 4.6, QUIET, {}, { poses = FLOP,                            -- crawls like a caterpillar to the edge, looks down into the gap, and backs off in a hurry
    pose = function(P, a)
      local x = 0
      for k = 0, 2 do local s = 0.3 + k * 0.6; x = x + 8 * span(a, s + 0.3, s + 0.5, 9, 10); add(P, "sq", -12 * arc(a, s, s + 0.5)) end
      if a > 3.1 then x = max(0, 24 - (a - 3.1) * 60) end
      add(P, "dx", -floor(x / 2) * 2); P.lx, P.ly = P.sip ~= nil and -4 or -8, -4      -- his sunglasses must not stick out: black is a hole there
      P.eye = a < 2.1 and "open" or a < 2.6 and "half" or a < 3.7 and (P.sip == nil and "wide" or "open") or a < 4.3 and (a % 0.3 < 0.12 and "blink" or "open") or "half"
      if a > 3.1 and a < 3.5 then P.up = 4 * (floor(a * 14) % 2) end
      if a > 3.7 then P.lx = 0 end
    end,
    front = function(a, B) if a > 2.7 and a < 3.3 then props.bang(B.L - 8, B.top - 4, GOLD) end end })

  local function beat(a) return a > 0.3 and a < 2.5 and floor((a - 0.3) * 7) or nil end
  --- @action drum
  --- @en Plays a drum roll on the digits, pauses, and hits the last one with both hands. | On its belly: partly, cloudy, fog, night; less often
  --- @zh 在数字上敲一串鼓点，停一下，最后双手一起砸下去。 | 趴着时：多云、阴、雾、夜晚，次数较少
  --- @film partly
  new("drum", 4, SOME, { "left", "right" }, { poses = FLOP,              -- a roll on the digits, a pause, and the last one with both hands
    dip = function(a) return beat(a) and (a - 0.3) * 7 % 1 < 0.5 and 2 or spring(a - 2.95, 10) end,
    pose = function(P, a)
      local b = beat(a)
      if b then P.al, P.ar = b % 2 == 0 and 10 or -8, b % 2 == 0 and -8 or 10; P.eye, P.lx, P.ly = "shut", b % 2 == 0 and -4 or 4, -6
      elseif a > 0.3 and a < 3.6 then
        P.al = a < 2.9 and -16 or 10; P.ar, P.lx, P.ly, P.eye = P.al, 0, -6, a < 2.9 and "open" or "happy"
        add(P, "up", -spring(a - 2.95, 10))
      end
    end,
    front = function(a, B)
      local b = beat(a)
      if b and (a - 0.3) * 7 % 1 < 0.5 then local x = b % 2 == 0 and B.L - 14 or B.R + 10; R(x - 8, TOP - 10, 4, 6, GOLD); R(x + 6, TOP - 10, 4, 6, GOLD) end
      props.burst(B.L - 10, TOP - 6, a, 2.95, GOLD, 7); props.burst(B.R + 10, TOP - 6, a, 2.95, GOLD, 7)
    end })

  ---------------------------------------------------------- on his back
  --- @action cycle
  --- @en Rides a bicycle in the air, faster and faster, until it is out of breath. | On its back: partly, cloudy, fog, night
  --- @zh 在空中蹬自行车，越蹬越快，最后累得直喘。 | 四脚朝天时：多云、阴、雾、夜晚
  --- @film partly
  new("cycle", 4.6, QUIET, {}, { poses = BELLY,                          -- rides a bicycle in the air, faster and faster, until he is out of breath
    pose = function(P, a)
      if a > 0.2 and a < 3.1 then P.walk = 0.3 * a + 0.3 * a * a; P.dx = a > 2 and floor(a * 18) % 2 * 2 or 0; P.lx, P.ly, P.eye = 0, -2, a > 1.9 and "x" or "open"
      elseif a >= 3.1 and a < 4.4 then P.walk, P.lx, P.eye = nil, 0, "half"; add(P, "sq", floor(a * 5) % 2 * 4) end
    end,
    front = function(a, B)
      if a > 0.9 and a < 3.1 then                                        -- the wind, and then the sweat
        for i = 0, 2 do local q = (a * (1.2 + a * 0.4) + i / 3) % 1; R(B.R + 6 + q * 26, B.top - 14 + i * 12, 14 - q * 6, 2, SOFT) end
        if a > 1.8 then for i = 0, 1 do local q = (a * 2 + i / 2) % 1; R(B.L - 6 - q * 20, B.top + 4 - 30 * q * (1 - q) + i * 8 + q * 10, 4, 6, CYAN) end end
      elseif a > 3.2 and a < 4.2 then local q = a - 3.2; for k = 0, 2 do R(B.L - 24 - q * 20 - k * 8, TOP - 26 - q * 8 - k * 3, 6 - k, 6 - k, SOFT) end end
    end })

  --- @action turtle
  --- @en Wants to turn over, gets as far as its side and falls back, on one side and then the other. | On its back: partly, cloudy, fog, night; less often
  --- @zh 想翻身，翻到一半又倒回去；换一边，还是差一点。 | 四脚朝天时：多云、阴、雾、夜晚，次数较少
  --- @film partly
  new("turtle", 5, SOME, { "head" }, { poses = BELLY,                    -- wants to turn over, gets as far as his side, falls back. The other side, nearly! Oh well
    pose = function(P, a)
      local one, two = a > 0.9 and a < 1.5, a > 2.3 and a < 3.4
      P.walk = nil
      if one or two then
        P.rot, P.al, P.ar, P.sq = one and 1 or 3, 0, 0, 0                -- on his side, trembling
        P.dx = (one and -6 or 6) + floor(a * 18) % 2 * 2; P.lx, P.ly, P.eye = 0, 0, "wide"
      elseif a < 3.4 then P.dx = sin(a * 16) * 5 * (a > 0.2 and 1 or 0); P.walk = a * 1.6; P.lx, P.eye = 0, a > 1.5 and a < 1.8 and "x" or "open"      -- taking a swing
      else P.lx, P.eye = 0, a < 3.8 and "x" or a < 4.5 and "half" or "happy" end
      add(P, "sq", 12 * (arc(a, 1.5, 1.8) + arc(a, 3.4, 3.7)))
    end,
    front = function(a, B)
      for _, s in ipairs({ 1.5, 3.4 }) do local q = (a - s) / 0.4; if q > 0 and q < 1 then for k = -1, 1, 2 do R(B.cx + k * (60 + q * 20) - 4, TOP - 6 - q * 10, 8 - q * 4, 6 - q * 2, SOFT); R(B.cx + k * (56 + q * 12), TOP - 12 - q * 14, 4, 4, SOFT) end end end
    end })

  ---------------------------------------------------------- with his back to you
  --- @action caught
  --- @en Looks round on the sly, finds you watching, and turns back at once, whistling. | With its back to you: partly, cloudy, fog, night
  --- @zh 偷偷回头，发现你正看着，赶紧转回去吹口哨。 | 背对你时：多云、阴、雾、夜晚
  --- @film partly
  new("caught", 4.6, QUIET, {}, { poses = BACK,                          -- looks round on the sly, you are watching, and he has never been so interested in the sky
    pose = function(P, a)
      P.turn = 1 - 0.34 * span(a, 0.3, 1, 1.9, 2.02) - 0.34 * span(a, 1.15, 1.4, 1.9, 2.02)
      P.lx, P.ly, P.eye = 0, 0, a > 1.4 and "wide" or "open"
      add(P, "up", 10 * arc(a, 1.5, 1.75))
      if a > 2.3 and a < 4.3 then P.al, P.ar = 10, 10; add(P, "sq", a % 0.8 < 0.4 and 4 or 0) end
    end,
    front = function(a, B)
      if a > 1.45 and a < 2 then props.bang(B.L - 14, B.top + 4, GOLD) end
      for k = 0, 1 do local q = (a - 2.5 - k * 0.7) / 1.2; if q > 0 and q < 1 then props.note(B.L - 30 - q * 22, B.top + 8 - q * 40, k == 0 and MINT or GOLD, k == 1) end end      -- whistling
    end })

  --- @action wiggle
  --- @en Wiggles its bottom and thinks nobody can see. | With its back to you: partly, cloudy, fog, night; less often
  --- @zh 扭扭屁股，以为没人看见。 | 背对你时：多云、阴、雾、夜晚，次数较少
  --- @film partly
  new("wiggle", 3.4, SOME, {}, { poses = BACK,                           -- wiggles his bottom, and thinks nobody sees it
    pose = function(P, a)
      if a < 0.3 or a > 3 then return end
      local b = floor((a - 0.3) * 5) % 2
      P.turn = 1 + (b == 0 and 0.13 or -0.13); add(P, "dx", b == 0 and 4 or -4); add(P, "sq", 4 + 4 * abs(sin((a - 0.3) * 15.7)))
      P.al, P.ar, P.eye = b == 0 and -12 or 10, b == 0 and 10 or -12, "open"; P.walk = a * 0.55
    end })

  for _, file in ipairs({ "gestures_weather", "gestures_rough" }) do dofile(K.dir .. "/" .. file .. ".lua")(K, { new = new, to = to, add = add, flat = flat, tall = tall, hand = hand, QUIET = QUIET, SOME = SOME, LOUD = LOUD }) end
  return L
end
