-- Stories the clock starts: at = f(now), see director.lua. What a story is made of: skits.lua
return function(K, props)
  local R, C, TOP, HOME = K.R, K.C, K.TOP, K.HOME
  local floor, sin, cos, max = math.floor, math.sin, math.cos, math.max
  local kit = K.kit
  local lerp, sm, span, arc, spring, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.spring, kit.track, kit.blink_story, kit.breathe
  local line, burst, note, bang, platform = props.line, props.burst, props.note, props.bang, props.platform
  local WHITE, GOLD, AMBER, CYAN, MINT, WINE, STEEL, PINK, WOOD = C.WHITE, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.WINE, C.STEEL, C.PINK, C.WOOD
  local timed = {}

  ------------------------------------------------------------ timed: the hour is struck
  local function weekday(now) return now.wday > 1 and now.wday < 7 end                                       -- 1 is Sunday
  -- held in his left hand: 0 upright, 1 on its way down, 2 on the digit
  local function mallet(x, y, k, s)
    if k == 0 then
      R(x - 3, y - 36 * s, 6, 36 * s + 4, WOOD); y = y - 36 * s
      R(x - 16, y - 12, 32, 16, AMBER); R(x - 16, y - 12, 32, 4, GOLD); R(x - 16, y - 12, 4, 16, WINE); R(x + 12, y - 12, 4, 16, WINE)
    elseif k == 1 then
      for i = 0, 4 do R(x - 4 - i * 6, y - 4 - i * 6, 8, 8, WOOD) end
      for i = -1, 1 do R(x - 36 + i * 8, y - 36 - i * 8, 14, 14, i == 0 and AMBER or GOLD) end
    else
      R(x - 28, y - 3, 30, 6, WOOD)
      R(x - 40, y - 18, 16, 32, AMBER); R(x - 40, y - 18, 4, 32, GOLD); R(x - 40, y - 18, 16, 4, WINE); R(x - 40, y + 10, 16, 4, WINE)
    end
  end
  local HIT = 1.4
  --- @section timed
  --- @action chime
  --- @en Taps the hour with a mallet. The digits give a little and notes float up. | On the hour, 8:00 to 22:00, except for lunch and the end of the workday
  --- @zh 用小木槌敲一下小时，数字微微一沉，飘出几个音符。 | 8 点到 22 点的整点，午饭和下班除外
  --- @film partly
  timed[#timed + 1] = { name = "chime", dur = 4.4, 
    at = function(now) return now.min == 0 and now.hour >= 8 and now.hour <= 22 and now.hour ~= 12 and not (now.hour == 18 and weekday(now)) end,      -- lunch and offwork have those
    digits = function(a) return { spring(a - HIT - 0.1, 6), spring(a - HIT, 12) } end,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a) }
      if a < HIT - 0.1 then P.al = -14 * sm(a, 0.2, 0.6); P.lx, P.ly = -6 * sm(a, 0.1, 0.4), 5 * sm(a, 0.1, 0.4); P.lean = 8 * sm(a, 0.8, 1.2)
      elseif a < 2 then
        P.sq = 6 * (1 - sm(a, 1.6, 2)); P.lean = -6; P.lx, P.ly = -6, 5; P.al = a < HIT and 6 or 26 - P.sq - (a > 1.55 and 6 * sm(a, 1.55, 1.8) or 0); P.eye = a < 1.6 and "blink" or "open"
      elseif a < 3 then P.lean = -6 * (1 - sm(a, 2, 2.2)); P.lx, P.ly = -6, -5; P.eye = "happy"; P.al = a < 2.7 and -10 or -10 * (1 - sm(a, 2.7, 3))
      elseif a < 4 then P.sq = 8 * arc(a, 3.1, 3.5); P.eye, P.mouth = "happy", "smile" end
      return P
    end,
    front = function(a, B, P)
      local s = span(a, 0.3, 0.6, 2.7, 2.95)
      if s > 0.1 then mallet(B.x + (P.lean or 0) * 0.55 + 4, B.al + 8, a > HIT - 0.1 and a < 2 and (a < HIT and 1 or 2) or 0, s) end
      burst(124, TOP - 6, a, HIT, GOLD, 7)
      for k = 0, 2 do
        local q = (a - HIT - 0.05 - k * 0.25) / 1.7
        if q > 0 and q < 1 and (q < 0.8 or floor(a * 12) % 2 == 0) then note(100 - k * 26 + sin(q * 7 + k) * 6, 100 - q * 74 + k * 6, ({ GOLD, MINT, PINK })[k + 1], k == 1) end
      end
    end }

  ------------------------------------------------------------ timed: four of a kind, 11:11 and 22:22
  local COUNT = { 0.4, HOME, 0.7, 226, 1.2, 226, 1.6, 190, 2.1, 190, 2.6, 124, 3.1, 124, 3.4, 94 }
  local NOD, LAND = { 3.5, 2.7, 1.7, 0.8 }, { 5.5, 5.5, 6.2, 6.2 }                                           -- when he gets to each digit; when he comes down on it
  --- @action twin
  --- @en Counts the digits with a nod for each, finds all four the same, and hops back over them in delight. | 11:11 and 22:22
  --- @zh 逐个点头数数字，发现四个全一样，高兴得从数字上蹦回来。 | 11:11、22:22
  --- @film partly
  timed[#timed + 1] = { name = "twin", dur = 7.8, at = function(now) return now.min == now.hour and now.hour % 11 == 0 and now.hour > 0 end,
    digits = function(a)
      local dip, gold = {}, {}
      for i = 1, 4 do dip[i] = a < LAND[i] and spring(a - NOD[i], 10) or spring(a - LAND[i], 12); gold[i] = a > NOD[i] and a < 6.8 + i * 0.12 end
      return dip, gold
    end,
    pose = function(a)
      if a < 4 then
        local x, go = track(a, COUNT)
        local P = { x = x, walk = go and a or nil, eye = blink(a), sq = breathe(a), lx = go and -6 or 0, ly = 5 * sm(a, 0.1, 0.3) }
        for i = 1, 4 do local q = arc(a, NOD[i] - 0.05, NOD[i] + 0.35); if q > 0 then P.sq, P.ly, P.lx, P.eye = 10 * q, 8, (K.DX[i] + 20 - x) / 5, "open" end end
        return P
      end
      if a < 5 then return { x = 94, eye = a > 4.5 and a < 4.62 and "blink" or "wide", sq = -6 * span(a, 4, 4.1, 4.4, 4.6) + 10 * arc(a, 4.75, 5.1), mouth = "o", al = -8, ar = -8 } end
      local P = { x = lerp(94, 150, (a - 5) / 0.5), eye = "happy", mouth = "smile", al = -24, ar = -24 }
      if a < 5.5 then P.up = 46 * arc(a, 5, 5.5)
      elseif a < 5.7 then P.x = 150; P.sq = 10 * arc(a, 5.5, 5.7)
      elseif a < 6.2 then P.x = lerp(150, HOME, (a - 5.7) / 0.5); P.up = 46 * arc(a, 5.7, 6.2)
      else P.x = HOME; P.sq = 10 * arc(a, 6.2, 6.5); if a > 7 then P.al, P.ar, P.mouth = nil, nil, a < 7.4 and "smile" or nil end; if a > 7.4 then P.eye = "open" end end
      return P
    end,
    front = function(a, B)
      if a > 4 and a < 4.75 then bang(B.cx, B.top - 8, GOLD) end
      burst(94, 70, a, 5.1, GOLD, 8); burst(74, TOP - 8, a, 5.5, CYAN, 7); burst(150, 46, a, 5.75, PINK, 8); burst(286, 78, a, 6.2, GOLD, 8); burst(124, TOP - 12, a, 6.3, MINT, 7); burst(HOME, 34, a, 6.45, WHITE, 8)
    end }

  ------------------------------------------------------------ timed: the end of the workday
  local function ten(now, h) return now.hour == h and now.min < 10 and (now.sec < 46 or "soon") end      -- ten minutes for it, but not across the minute
  local ENTER, SLAM, TOSS = 2.5, 3.3, 3.9
  --- @action offwork
  --- @en Hits Enter, slams the laptop shut and throws it over its shoulder, then hops and whistles. | 18:00 to 18:10, Monday to Friday
  --- @zh 敲下回车，啪地合上电脑，往肩后一扔，蹦两下，吹起口哨。 | 18:00～18:10，周一到周五
  --- @film partly
  timed[#timed + 1] = { name = "offwork", dur = 8.4, at = function(now) return weekday(now) and ten(now, 18) end,
    digits = function(a) local q = spring(a - SLAM, 10); return { 0, 0, q, q } end,
    back = function(a)                                                   -- over his shoulder
      local q = (a - TOSS) / 0.9
      if q > 0 and q < 1 then
        local x, y, g = lerp(HOME, 336, q), lerp(TOP - 20, 30, q) - 130 * q * (1 - q), q * 7
        line(x - cos(g) * 42, y - sin(g) * 42, x + cos(g) * 42, y + sin(g) * 42, STEEL, 8)
      end
    end,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a), y = spring(a - SLAM, 10) }
      if a < 0.8 then P.lx, P.ly = -6 * span(a, 0.05, 0.2, 0.5, 0.7), 4
      elseif a < 2.1 then local k = floor(a * 16); P.al, P.ar = k % 2 == 1 and 12 or 22, k % 2 == 1 and 22 or 12; P.lx, P.ly = ({ -4, -2, 0, 2, 4 })[floor(a * 8) % 5 + 1], 2; P.sq = k % 4 == 0 and 2 or 0
      elseif a < ENTER then P.al, P.ar, P.ly, P.sq = 18, lerp(16, -30, sm(a, 2.1, 2.35)), 2, -4
      elseif a < SLAM - 0.3 then P.al, P.ar, P.ly = 18, 22, 2; P.sq = 8 * arc(a, ENTER, 2.75); P.eye = a > 2.65 and "happy" or "open"
      elseif a < TOSS - 0.15 then local q = sm(a, SLAM - 0.25, SLAM); P.al, P.ar = lerp(-20, 20, q), lerp(-20, 20, q); P.sq = 10 * arc(a, SLAM, SLAM + 0.3); P.eye = a < SLAM and "open" or "blink"
      elseif a < 4.8 then P.al, P.ar = -28, -28; P.sq = 8 * arc(a, TOSS - 0.15, TOSS + 0.1); P.eye, P.ly = "happy", 0
      elseif a < 5.3 then P.up, P.al, P.ar, P.eye, P.mouth = 36 * arc(a, 4.8, 5.3), -26, -26, "happy", "smile"
      elseif a < 5.5 then P.sq, P.al, P.ar, P.eye, P.mouth = 10 * arc(a, 5.3, 5.5), -20, -20, "happy", "smile"
      elseif a < 6.1 then P.up, P.turn, P.al, P.ar, P.eye, P.mouth = 44 * arc(a, 5.5, 6.1), sm(a, 5.5, 6.05) * 2 % 2, -24, -24, "happy", "smile"
      elseif a < 7.9 then local s = sin((a - 6.1) * 6); P.sq = 10 * arc(a, 6.1, 6.3); P.lean = s * 7 * span(a, 6.2, 6.5, 7.5, 7.9); P.al, P.ar = s * 8, -s * 8; P.eye, P.mouth = "happy", a < 7.7 and "o" or nil end
      return P
    end,
    front = function(a, B)
      if a > 0.15 and a < TOSS then
        local h = 40 * sm(a, 0.6, 0.85) * (1 - sm(a, SLAM - 0.2, SLAM))
        K.laptop(lerp(-60, HOME, sm(a, 0.15, 0.55)), max(4, h), spring(a - SLAM, 10))
      end
      burst(HOME + 40, TOP - 16, a, ENTER, MINT, 8)
      burst(HOME - 54, TOP - 6, a, SLAM, WHITE, 6); burst(HOME + 54, TOP - 6, a, SLAM, WHITE, 6)
      burst(150, 60, a, 5, CYAN, 8); burst(278, 52, a, 5.7, PINK, 8); burst(136, 84, a, 5.9, GOLD, 8)
      for k = 0, 2 do                                                    -- whistling
        local q = (a - 6.4 - k * 0.35) / 1.2
        if q > 0 and q < 1 then note(B.L - 26 - q * 34, 88 - q * 50 + sin(q * 8) * 4, ({ MINT, GOLD, CYAN })[k + 1], k == 1) end
      end
    end }

  ------------------------------------------------------------ timed: good morning, from the pose the night left him in
  local OFF, HAND = 3.9, 4.75                                            -- the cap leaves his head, and lands in his hand
  --- @action wakeup
  --- @en Opens one eye, shuts it again, then gets up after all: off with the nightcap, a long stretch and two hops. | 7:00, if it was asleep
  --- @zh 睁开一只眼，又闭上，最后还是起来了：摘掉睡帽，伸个大懒腰，蹦两下。 | 7:00，前提是它在睡觉
  --- @film partly
  timed[#timed + 1] = { name = "wakeup", dur = 9.2, at = function(now) return now.hour == 7 and now.min == 0 and now.sec < 2 and not now.up end,      -- up: work had him out of bed, see sleepy.lua
    back = function(a) if a >= HAND and a < 5.4 then local q = sm(a, 4.95, 5.35); K.nightcap(lerp(HOME - 124, HOME - 44, q), 100 - 8 * arc(a, HAND, 5) + 6 * q, 0) end end,
    pose = function(a, t)
      if a < 1.2 then return K.sleep.pose(t) end
      local lie = 1 - sm(a, 2.9, 3.3)
      local P = { x = HOME, eye = "half", sq = breathe(a * 0.7), duck = 16 * lie, al = kit.LAP * lie, ar = kit.LAP * lie }
      if a < 1.9 then P.eye, P.lx = { "open", "shut" }, -4                -- one eye. Not yet
      elseif a < 2.5 then P.eye = "shut"; P.sq = 4
      elseif a < 3.5 then P.eye = a > 3.3 and a < 3.42 and "blink" or "half"
      elseif a < OFF then P.sq = 12 * arc(a, 3.5, OFF); P.eye = "blink"
      elseif a < HAND then P.sq = -8 * arc(a, OFF, 4.2); P.al, P.lx, P.ly, P.eye = -20 + 28 * sm(a, 4.4, HAND), -5, -8 + 10 * sm(a, 4.3, HAND), "open"
      elseif a < 5.4 then P.al, P.lx, P.ly, P.eye = 8 * (1 - sm(a, 4.95, 5.35)), -7, 2, "open"
      elseif a < 7.6 then                                                -- a good long stretch
        local q, d = span(a, 5.4, 6.1, 6.95, 7.15), arc(a, 7.05, 7.6)
        P.al, P.ar, P.sq = 10 * d - 34 * q, 10 * d - 34 * q, 10 * d - 14 * q; P.dx = a > 6.1 and a < 6.95 and floor(a * 18) % 2 * 2 or 0
        P.eye = a < 7.15 and "shut" or "happy"; P.mouth = q > 0.5 and "o" or nil
      elseif a < 8.8 then P.up = 24 * arc(a, 7.6, 8) + 24 * arc(a, 8.15, 8.55); P.sq = 8 * arc(a, 8, 8.15) + 8 * arc(a, 8.55, 8.75); P.al, P.ar, P.eye, P.mouth = -24, -24, "happy", "smile"
      else P.eye = "open" end
      return P
    end,
    front = function(a, B, P, t)
      if a < 1.2 then return K.sleep.front(t, B) end
      if a < OFF then K.nightcap(B.L, B.top, a > 3.5 and -2 or 0)
      elseif a < HAND then local q = (a - OFF) / (HAND - OFF); K.nightcap(lerp(B.L, HOME - 124, q), lerp(B.top, 100, q) - 170 * q * (1 - q), -4) end
      burst(140, 70, a, 7.75, GOLD, 8); burst(284, 64, a, 8.3, GOLD, 8)
    end }

  ------------------------------------------------------------ timed: 9 3/4 o'clock is 9:45. The wall of mime, in skits_any.lua, lets him through
  local WALL, CART, RUN, EDGE, IN, STOP, OFF = 20, 1, 2.9, 3.75, 4.6, 5.6, 7.6      -- where it stands; the cart comes, he runs, is at the wall, comes back in, stops, sends the cart off
  local function trolley(x, a, go)                         -- from its middle
    local s = go and floor(a * 14) % 2 * 2 or 0
    R(x - 28, TOP - 12, 58, 4, STEEL); R(x + 26, TOP - 54, 4, 46, STEEL); R(x + 26, TOP - 54, 12, 4, STEEL)
    for k = -1, 1, 2 do R(x + k * 20 - 4, TOP - 8, 10, 8, C.SLATE); R(x + k * 20 - 1 + s, TOP - 5, 2, 2, WHITE) end
    R(x - 26, TOP - 38 - s, 50, 26, WOOD); R(x - 26, TOP - 38 - s, 50, 2, AMBER); R(x - 16, TOP - 38 - s, 4, 26, AMBER); R(x + 10, TOP - 38 - s, 4, 26, AMBER)
    R(x - 18, TOP - 54 - s, 34, 16, C.BLUE); R(x - 18, TOP - 54 - s, 34, 2, CYAN); R(x - 6, TOP - 58 - s, 10, 4, C.BLUE)
  end
  -- The wall ripples where something goes through
  local function ripple(x, a, s, e)
    local q = span(a, s, s + 0.15, e, e + 0.35)
    if q > 0 then for k = 0, 9 do local y = 40 + k * 9; R(x - 2 + sin(a * 14 + k * 0.9) * 6 * q, y, 6, 9, (k + floor(a * 10)) % 3 == 0 and WHITE or k % 2 == 0 and CYAN or C.BLUE) end end
  end
  --- @action platform
  --- @en A sign comes down: 9¾. Clawd shuts its eyes, runs at the invisible wall with a luggage trolley, goes straight through, and comes back in on the other side. | 9:45 and 21:45, a quarter to ten: 9¾ o'clock
  --- @zh 降下一块“9¾”站牌。它闭上眼，推着行李车冲向那堵看不见的墙，直接穿了过去，从画面另一边出来。 | 9:45、21:45，也就是 9¾ 点
  --- @film partly
  timed[#timed + 1] = { name = "platform", dur = 9.6, nosky = true, at = function(now) return now.hour % 12 == 9 and now.min == 45 end,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a) }
      if a < CART then P.lx, P.ly = -8 * sm(a, 0.3, 0.5), -6 * sm(a, 0.3, 0.5); P.eye = a > 0.5 and "wide" or "open"
      elseif a < 1.9 then P.lx, P.ly = 8 - 16 * sm(a, 1.2, 1.8), 0; P.up = 10 * arc(a, 1.2, 1.5)
      elseif a < RUN then                                  -- takes a run-up, and a deep breath
        P.x = HOME + 16 * sm(a, 1.9, 2.4); P.walk = a < 2.4 and -a or nil; P.lx, P.al, P.lx2, P.ar = -8, 4, 8, 4; P.sq = -6 * span(a, 2.4, 2.6, 2.7, 2.85) + 8 * sm(a, 2.75, RUN); P.eye = a > 2.45 and "shut" or "open"
      elseif a < IN then P.x = HOME + 16 - 330 * ((a - RUN) / 1.25) ^ 1.6; P.walk = a * 2.4; P.lean, P.lx2, P.al, P.ar, P.lx, P.eye, P.sq = -10, 8, 4, 4, -8, "shut", 0
      elseif a < STOP then P.x = lerp(HOME + 230, HOME, 1 - (1 - (a - IN) / (STOP - IN)) ^ 2); P.walk = a * 2; P.lean, P.lx2, P.al, P.ar, P.lx, P.eye, P.sq = lerp(-10, 8, sm(a, 5.2, STOP)), 8, 4, 4, -8, "shut", 0
      elseif a < 6.7 then P.lean = 8 * (1 - sm(a, STOP, 5.8)); P.eye = a < 5.95 and { "open", "shut" } or "wide"; P.lx = a < 6 and -4 or a < 6.35 and -8 or 8
      elseif a < OFF then P.up = 24 * arc(a, 6.7, 7.1) + 14 * arc(a, 7.15, 7.45); P.al, P.ar, P.eye, P.mouth = -24, -24, "happy", "smile"
      elseif a < 9 then P.lx, P.lx2, P.al, P.eye = -8, 12 * arc(a, OFF, OFF + 0.3), a < OFF + 0.3 and 4 or -20 + sin(a * 14) * 6, "happy" end      -- a push, and he waves after it
      return P
    end,
    back = function(a)
      local y = lerp(-54, 10, sm(a, 0.15, 0.5)) - 64 * sm(a, 8.6, 9.1) + 4 * arc(a, 0.5, 0.7)
      if y > -53 then                                      -- the sign, on a bracket at the wall
        R(WALL, y - 4, 78, 4, STEEL); R(WALL + 14, y, 2, 6, STEEL); R(WALL + 58, y, 2, 6, STEEL)
        R(WALL + 2, y + 6, 76, 48, WHITE); R(WALL + 4, y + 8, 72, 44, C.BLUE); platform(WALL + 8, y + 16, 4, WHITE)
      end
    end,
    front = function(a, B)
      local x, go = nil, true
      if a > CART and a < 1.9 then x = lerp(380, HOME - 88, sm(a, CART, 1.8))
      elseif a >= 1.9 and a < STOP then x = B.L - 44 - (a >= RUN and a < IN and 4 or 0); go = a < 2.4 or a > RUN
      elseif a >= STOP and a < OFF + 0.1 then x, go = HOME - 88, false
      elseif a >= OFF + 0.1 then x = HOME - 88 - 170 * (a - OFF - 0.1) ^ 1.3 end
      if x and x > -40 then trolley(x, a, go) end
      if a > RUN and a < IN or a > OFF then R(-20, 50, WALL + 20, TOP - 50, 0) end      -- beyond the wall there is nothing to be seen
      ripple(WALL, a, 3.3, EDGE); ripple(WALL, a, 8.2, 8.7)
      ripple(300, a, IN, 5.05)
      if a > IN and a < 5.4 then R(302, 50, 40, TOP - 50, 0) end
      burst(WALL + 6, 90, a, EDGE, CYAN, 9); burst(140, 44, a, 6.85, GOLD, 8); burst(270, 56, a, 7.2, MINT, 8)
    end }

  return timed
end
