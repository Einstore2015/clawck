-- Gestures for storm, wind and heat, and for the poses that only they have. What a gesture is made of: gestures.lua
-- What they ask of the poses (moves.lua): P.hood, how far the blanket is open; P.blow, how hard it blows into the cape; P.wrap, it is over his face; P.loose, the hand he has lost his grip with
return function(K, T)
  local R, C, TOP = K.R, K.C, K.TOP
  local floor, sin, cos, abs, max, min = math.floor, math.sin, math.cos, math.abs, math.max, math.min
  local SKIN, LITE, DEEP, WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, WINE, SOOT, WOOD, BLUE = C.SKIN, C.LITE, C.DEEP, C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.WINE, C.SOOT, C.WOOD, C.BLUE
  local new, to, add, flat, tall, hand, QUIET, SOME = T.new, T.to, T.add, T.flat, T.tall, T.hand, T.QUIET, T.SOME
  local kit = K.kit; local props = kit.props(K)
  local span, arc, sm, lerp = kit.span, kit.arc, kit.sm, kit.lerp

  ---------------------------------------------------------- in a storm
  --- @section gestures
  --- @action shock
  --- @en Reaches down to the clock, gets an electric shock, and shakes its hand. | storm; less often
  --- @zh 伸手去碰时钟，被电了一下，直甩手。 | 雷雨，次数较少
  --- @film storm
  new("shock", 3.6, SOME, { "arm", "face", "body" }, { skies = { storm = 2 },      -- the air is charged: he touches the clock, and it bites
    pose = function(P, a, v)
      local s = v.side; local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      local q = span(a, 0.2, 0.9, 1, 1.05); to(P, arm, 14, q); to(P, reach, 4, q); if not P.sit then add(P, "sq", 10 * q); to(P, "lean", s * 8, q) end      -- bends down to it
      if a < 1 then P.lx, P.ly, P.eye = s * 6, 6, "open"
      elseif a < 1.5 then P.eye = "wide"; P[arm] = -22; P.lx = 0; P.dx = floor(a * 20) % 2 * 4 - 2
      elseif a < 2.5 then P.eye = "x"; P[arm] = -10 + sin(a * 26) * 10; P.lx = 0      -- ow ow ow
      elseif a < 3.3 then to(P, arm, -6, 1); P.eye = a % 0.4 < 0.1 and "blink" or "half"; P.lx, P.ly = s * 7, 2 end
      add(P, "up", 16 * arc(a, 1, 1.35))
    end,
    front = function(a, B, P, v)
      local s = v.side; local x = s < 0 and B.x + 4 or B.x + 114
      if a > 0.95 and a < 1.25 then                                      -- from the digit up to his hand
        local k = floor(a * 20) % 2 * 4
        for i = 0, 4 do R(x - 4 + (i + k // 4) % 2 * 8, TOP - 4 - i * 8, 8, 8, i % 2 == 0 and GOLD or WHITE) end
      end
      props.burst(x, TOP - 6, a, 1, GOLD, 8)
      if a > 1.5 and a < 2.5 then for i = 0, 1 do local q = (a * 2.4 + i / 2) % 1; R(x + s * (8 + q * 12), B[s < 0 and "al" or "ar"] - 2 - q * 14 + i * 10, 4, 4, GOLD) end end
    end })

  --- @action shake
  --- @en Shakes itself dry like a dog and is pleased, until a fat drop lands on its head. | storm; less often
  --- @zh 像小狗一样把水甩干，正得意，一大滴雨砸在头上。 | 雷雨，次数较少
  --- @film storm
  new("shake", 3.8, SOME, { "front", "body" }, { skies = { storm = 2 },  -- shakes himself dry like a dog. It lasts until the next drop
    pose = function(P, a)
      P.lx, P.ly = 0, 0
      local q = span(a, 0.4, 0.6, 1.6, 1.8)
      add(P, "sq", 8 * span(a, 0.1, 0.4, 0.5, 0.7)); if q > 0 then P.turn = 0.16 * q * sin(a * 24); add(P, "dx", q * (floor(a * 16) % 2 * 8 - 4)) end
      P.eye = a < 1.75 and "shut" or a < 2.6 and "happy" or a < 2.8 and "x" or a < 3.5 and "half" or "open"
      if a > 1.8 and tall(P) then P.mouth = a < 2.6 and "smile" or a < 3.5 and "flat" or nil end
      add(P, "sq", 8 * arc(a, 2.6, 2.85))
    end,
    front = function(a, B)
      for i = 0, 15 do                                                   -- off him in all directions
        local q = (a - 0.5 - i % 4 * 0.27) / 0.55
        if q > 0 and q < 1 then local g = i * 0.42 + 3.3; R(B.cx + cos(g) * (48 + q * 34), B.top + 26 + sin(g) * (30 + q * 26) + q * q * 24, 6 - q * 2, 6 - q * 2, i % 3 == 0 and WHITE or CYAN) end
      end
      if a > 2.35 and a < 2.6 then R(B.cx - 4, 10 + (B.top - 20) * (a - 2.35) / 0.25, 8, 14, CYAN) end
      props.burst(B.cx, B.top - 2, a, 2.6, CYAN, 9)
    end })

  ---------------------------------------------------------- under the blanket
  local BLANKET = { blanket = true }
  --- @action shadow
  --- @en Lights a torch under the blanket and plays with shadows: a rabbit, then a bird. | Under the blanket: storm; less often
  --- @zh 在毯子里打开手电筒玩手影：先是兔子，再是小鸟。 | 躲毯子时：雷雨，次数较少
  --- @film storm
  new("shadow", 5.6, SOME, {}, { skies = { storm = 2 }, poses = BLANKET,  -- lights a torch under there and plays with shadows: a rabbit, then a bird
    pose = function(P, a)
      to(P, "hood", 0, span(a, 0.2, 0.5, 4.6, 4.9)); P.lx, P.ly, P.dx = 0, -2, 0
      P.eye = a > 4.7 and a < 5.4 and "happy" or "open"
    end,
    front = function(a, B)
      if a < 0.8 or a > 4.5 then return end
      local x, y = B.cx, B.top + 20                                      -- as large as the blanket has room for
      props.disc(x, y, 22, AMBER); props.disc(x, y, 18, GOLD)
      if a < 1.1 then return end
      if a < 2.8 then                                                    -- it wiggles its ears, and hops
        local e, u = floor(a * 5) % 2 * 2, arc(a, 1.9, 2.15) * 4 + arc(a, 2.2, 2.45) * 4 - 2
        R(x - 8, y - 2 - u, 16, 14, SOOT); R(x - 8 - e, y - 14 - u, 4, 14, SOOT); R(x + 2 + e, y - 14 - u, 4, 14, SOOT); R(x + 2, y + 2 - u, 2, 2, GOLD); R(x + 8, y + 4 - u, 4, 4, SOOT)
      elseif a > 2.95 and a < 4.4 then                                   -- two hands, flapping
        local f = floor(a * 6) % 2 == 0 and -1 or 1
        R(x - 4, y - 2, 8, 10, SOOT); R(x - 2, y - 8, 6, 8, SOOT)
        for i = 1, 3 do R(x - 4 - i * 4, y + i * 3 * f, 4, 8 - i, SOOT); R(x + i * 4, y + i * 3 * f, 4, 8 - i, SOOT) end
      end
    end })

  --- @action boo
  --- @en Rises up as a ghost under the blanket. It is only Clawd. | Under the blanket: storm; less often
  --- @zh 顶着毯子冒出来扮鬼，原来只是 Clawd。 | 躲毯子时：雷雨，次数较少
  --- @film storm
  new("boo", 4.4, SOME, {}, { skies = { storm = 2 }, poses = BLANKET,    -- a ghost! No, only him
    pose = function(P, a)
      local q = span(a, 0.4, 0.8, 2.8, 2.95)
      to(P, "hood", 0, span(a, 0.1, 0.3, 2.85, 2.95)); P.dx, P.lx, P.ly = 0, 0, -2
      to(P, "sq", -8, q); P.lean = sin(a * 5) * 12 * q
      add(P, "up", 6 * arc(a, 2.85, 3.1)); P.eye = a > 2.8 and a < 4.1 and "happy" or "open"
    end,
    front = function(a, B, P)
      if a > 0.5 and a < 2.85 then
        local x, y, k = B.cx - (P.lean or 0) * 0.3, B.top + 14, floor(a * 5) % 2 * 4
        for s = -1, 1, 2 do R(x + s * 58 - 10, y - 2 + (s < 0 and k or 4 - k), 20, 18, WINE); R(x + s * 58 - 10, y - 2 + (s < 0 and k or 4 - k), 20, 4, C.PINK); R(x + s * 20 - 6, y, 12, 18, 0) end
        R(x - 6, y + 24, 12, 10, 0)
      end
      props.burst(B.cx, B.top + 20, a, 2.85, WHITE, 9)
    end })

  --- @action scoot
  --- @en The blanket tiptoes off, stops for a look, and runs back. | Under the blanket: storm; less often
  --- @zh 毯子踮着脚溜走，停下来看一眼，又跑了回来。 | 躲毯子时：雷雨，次数较少
  --- @film storm
  new("scoot", 5, SOME, {}, { skies = { storm = 2 }, poses = BLANKET,    -- the blanket tiptoes off, stops for a look, and runs back
    pose = function(P, a)
      local out, back = sm(a, 0.5, 2), sm(a, 3.4, 4.2)
      P.dx = -floor(28 * (out - back)) * 2
      to(P, "hood", 10, span(a, 0.2, 0.4, 2, 2.2)); if a > 3.4 and a < 4.3 then P.hood = 10 end
      local go = a > 0.5 and a < 2 or a > 3.4 and a < 4.2
      if go then P.up = floor(a * (a < 3 and 7 or 13)) % 2 * 4 + 4 end
      P.lx, P.ly = a < 2 and -6 or a < 2.7 and -6 or a < 3.4 and 6 or 0, -2
      P.eye = a > 2.9 and a < 3.4 and "wide" or a > 4.3 and a < 4.8 and "happy" or "open"
    end,
    front = function(a, B, P)
      if (P.up or 0) < 4 then return end
      local k = floor(a * (a < 3 and 7 or 13)) % 2
      for i = 0, 3 do R(B.x + 24 + i * 22, TOP - (P.up or 0) + 2, 8, (i + k) % 2 == 0 and P.up or 2, DEEP) end      -- his feet show
      if a > 3.4 then for i = 0, 2 do local p = (a * 3 + i / 3) % 1; R(B.x - 12 - p * 20, TOP - 6 - i * 4 - p * 6, 6 - p * 4, 4, SOFT) end end
    end })

  ---------------------------------------------------------- in the wind
  local function roll(a) return 20 + 280 * (a - 0.6) / 2.2 end           -- how far the tumbleweed has got
  --- @action weed
  --- @en A tumbleweed comes rolling along the clock, and Clawd jumps over it. | wind; less often, and only while standing
  --- @zh 一团风滚草沿着时钟滚过来，Clawd 跳了过去。 | 大风，次数较少，站着时才演
  --- @film wind
  new("weed", 4, SOME, { "feet", "body" }, { skies = { wind = 2 },       -- a tumbleweed comes rolling along the clock, and he jumps over it
    pose = function(P, a)
      local x, u = roll(a), arc(a, 1.55, 2.5)
      P.walk, P.dx = nil, 0
      P.lx = x < P.x and -8 or a < 3.4 and 8 or 0; P.ly = u > 0 and 8 or 2
      add(P, "sq", 10 * arc(a, 1.3, 1.6) + 8 * arc(a, 2.5, 2.75)); add(P, "up", 46 * u ^ 0.7); to(P, "lean", 0, min(1, u * 2))
      if u > 0 then P.al, P.ar = -18, -18 end
      P.eye = a > 0.8 and a < 2.5 and "wide" or a > 2.7 and a < 3.6 and "happy" or "open"
    end,
    front = function(a)
      if a < 0.6 or a > 2.8 then return end
      local x, y, g = roll(a), TOP - 16 - 12 * abs(sin(a * 7)) * (a > 1.5 and a < 2.5 and 0 or 1), a * 9      -- it hops too, but not under him
      props.disc(x, y, 16, WOOD); props.disc(x, y, 8, 0)
      for i = 0, 5 do local h = g + i * 1.047; for r = 5, 17, 4 do R(x + cos(h + r * 0.06) * r - 2, y + sin(h + r * 0.06) * r - 2, 4, 4, i % 2 == 0 and AMBER or WOOD) end end
    end })

  local LEAF, UP, OFF = K.shape("01110 11111 11211 01210 00200"), 0.9, 3.3
  --- @action leaf
  --- @en A leaf lands on its head. Clawd looks up and blows, then blows harder, and off it goes. | wind, in any pose
  --- @zh 一片叶子落在头上。抬眼看看，吹一口，再用力一吹，飞走了。 | 大风，什么姿势都行
  --- @film wind
  new("leaf", 4.4, QUIET, { "head" }, { skies = { wind = 2 },            -- one lands on his head and stays. He looks up at it, blows, blows harder, and off it goes
    pose = function(P, a)
      if a < UP or a > 4.1 then return end
      local puff = arc(a, 1.9, 2.3) + arc(a, 2.8, OFF)
      P.lx, P.ly = 0, flat(P) and -6 or -8
      P.eye = a < 1.1 and "blink" or puff > 0 and "shut" or a > OFF + 0.1 and "happy" or "open"
      add(P, "sq", 4 * arc(a, UP, 1.15) - 4 * arc(a, 2.4, 2.9)); if puff > 0 and tall(P) then P.mouth = "o" end
    end,
    front = function(a, B)
      local x, y = B.cx - 10, B.top - 16
      if a < UP then local q = a / UP; x, y = x - 150 * (1 - q), y - 50 * (1 - q) + sin(q * 12) * 10 * (1 - q)
      elseif a > OFF then local q = a - OFF; x, y = x + q * 190, y - q * 90 + sin(q * 14) * 8
      else y = y - 6 * arc(a, 1.95, 2.35) end
      if x < 290 and y > 4 then K.art(LEAF, x, y, 4, AMBER, WINE) end
      for _, s in ipairs({ 1.9, 2.8 }) do local q = (a - s) / 0.4; if q > 0 and q < 1 then for k = -1, 1 do R(B.cx + k * 10 - 2, B.top + 6 - q * 22, 4, 6, SOFT) end end end
    end })

  --- @action grit
  --- @en Gets something in its eye, rubs it, and blinks until it is out. | wind
  --- @zh 眼睛进了沙子，揉一揉，眨到出来为止。 | 大风
  --- @film wind
  new("grit", 3.8, QUIET, { "arm", "face", "front" }, { skies = { wind = 2 },      -- something in his eye: he rubs it, and blinks until it is out
    pose = function(P, a, v)
      local s, q = v.side, span(a, 0.5, 0.7, 2.2, 2.4)
      local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      P.lx, P.ly = 0, 0
      if q > 0.5 then P[arm], P[reach] = 0, -18 end                      -- tucked in: front draws it
      local one = a < 0.3 and "open" or a < 2.3 and "x" or a < 3.2 and (a % 0.3 < 0.15 and "blink" or "open") or "open"
      local other = a > 0.3 and a < 2.6 and "half" or "open"
      P.eye = s < 0 and { one, other } or { other, one }
      to(P, "lean", s * 6, q)
    end,
    front = function(a, B, P, v)
      local s = v.side; local x = B.ex + (s < 0 and 36 or 84)
      if span(a, 0.5, 0.7, 2.2, 2.4) > 0.5 then
        local dx, dy = sin(a * 17) * 5, cos(a * 17) * 3
        local l, r = s < 0 and B.L - 6 or x - 10 + dx, s < 0 and x + 10 + dx or B.R + 6
        R(l, B.ey + dy, r - l, 16, SKIN); R(l, B.ey + dy, r - l, 2, LITE); R(l, B.ey + 14 + dy, r - l, 2, DEEP); R(s < 0 and r or l - 2, B.ey + dy, 2, 16, DEEP)
      end
      if a > 2.4 and a < 3.3 then R(x - 2, B.ey + 16 + (a - 2.4) * 22, 4, 6, CYAN) end
    end })

  ---------------------------------------------------------- holding on
  local CLING, HERO = { cling = true }, { hero = true }
  local function lifted(P, n, q)                                         -- how far the wind has him up, 0..1, by the same figures as the pose, so that his hands stay where they are
    local g = (24 - P.sq) / 8; g = g + (n - g) * q
    local up = floor(g * 11) * 2
    P.up, P.sq, P.lean, P.al, P.ar = up, 24 - g * 8, g * 10, 10 + up + g * 8, 10 + up + g * 8
  end
  --- @action slip
  --- @en One hand comes off the clock. Clawd swings about by the other and just gets hold again. | Holding on: wind; less often
  --- @zh 一只手松开了，靠另一只手挂着乱晃，好不容易才重新抓住。 | 抱紧时钟时：大风，次数较少
  --- @film wind
  new("slip", 4.4, SOME, {}, { skies = { wind = 2 }, poses = CLING,      -- one hand comes off. He swings about by the other, and just gets hold again
    pose = function(P, a)
      lifted(P, 1, span(a, 0.3, 0.6, 2.7, 3.2))
      P.lx, P.ly = 0, -2
      if a > 0.6 and a < 2.5 then
        P.loose = -1; P.al = -4 + sin(a * 17) * 16; P.lx2 = 6; P.lean = 14 + sin(a * 6) * 6; P.walk = a * 2.6; add(P, "dx", floor(sin(a * 6) * 4) * 2)
        P.eye, P.lx = a < 2 and "wide" or "x", -6
      elseif a > 2.5 then P.walk = nil; P.eye = a < 2.8 and "shut" or a < 4 and "half" or "open" end
    end,
    front = function(a, B, P)
      if a > 0.6 and a < 1.3 then props.bang(B.L - 14, B.top - 2, GOLD) end
      if a > 1 and a < 2.5 then for k = 0, 2 do local p = (a * 1.7 + k / 3) % 1; R(B.R + p * 30, B.top + 4 - 40 * p * (1 - p) + k * 6, 4, 6, CYAN) end end
      props.burst(B.x + 6, TOP + 4, a, 2.5, WHITE, 7)
      local q = (a - 3) / 0.8; if q > 0 and q < 1 then for k = 0, 2 do R(B.R + 10 + q * 26 + k * 8, B.ey + 6 - q * 6 - k * 3, 6 - k, 6 - k, SOFT) end end      -- phew
    end })

  --- @action whee
  --- @en Finds out that being blown about is fun. | Holding on: wind; less often
  --- @zh 被风吹得飘起来，发现还挺好玩。 | 抱紧时钟时：大风，次数较少
  --- @film wind
  new("whee", 5, SOME, {}, { skies = { wind = 2 }, poses = CLING,        -- actually, this is fun
    pose = function(P, a)
      local q = span(a, 0.3, 0.9, 4, 4.6)
      lifted(P, 1.05 + sin(a * 5) * 0.2, q)
      P.dx = floor(sin(a * 2.5) * 5 * q) * 2
      if q > 0.4 then P.walk = a * 2; P.lx, P.ly, P.eye = 0, -8, "happy"; P.mouth = "smile" end
    end,
    front = function(a, B)
      for k = 0, 2 do local q = (a - 1 - k * 0.9) / 1.3; if q > 0 and q < 1 then props.note(B.R + 14 + q * 34, B.top + 8 - q * 34 + sin(q * 9) * 4, ({ RED, MINT, WHITE })[k + 1], k == 1) end end
    end })

  local function bird(x, y, f, dir)                                      -- f: wings up, down, or nil: folded
    x, y = floor(x / 2) * 2, floor(y / 2) * 2
    local function r(l, t, w, h, c) R(dir > 0 and x + l or x - l - w, y + t, w, h, c) end      -- facing right; turned round for the other side
    r(-10, -14, 16, 12, BLUE); r(0, -20, 12, 12, BLUE); r(-6, -4, 12, 4, WHITE); r(4, -8, 6, 4, WHITE); r(12, -16, 6, 4, GOLD); r(5, -17, 4, 4, 0); r(-18, -16, 8, 6, BLUE)
    if f == nil then r(-10, -12, 10, 6, CYAN) elseif f then r(-10, -26, 10, 14, CYAN) else r(-10, -8, 10, 12, CYAN) end
  end
  --- @action bird
  --- @en A small bird struggles against the wind and rests on its head, until the next gust takes it away. | Holding on: wind
  --- @zh 一只小鸟顶着风飞来，落在头上歇脚，下一阵风又把它吹走了。 | 抱紧时钟时：大风
  --- @film wind
  new("bird", 5.6, QUIET, { "head" }, { skies = { wind = 2 }, poses = CLING,     -- a small bird battles against the wind and sits down on his head to rest. The next gust takes it away again
    pose = function(P, a)
      lifted(P, a < 3.8 and 0 or 0.6 * span(a, 3.8, 4, 4.4, 4.9), sm(a, 0, 0.5) * (1 - sm(a, 5, 5.5)))
      P.walk, P.dx = nil, 0
      P.lx, P.ly = a < 1.8 and 6 or a < 3.9 and 0 or a < 5 and 8 or 0, a < 3.9 and -8 or -4
      P.eye = a > 1.8 and a < 2.1 and "blink" or a > 2.8 and a < 3.7 and "happy" or a > 3.9 and a < 4.7 and "wide" or "open"
    end,
    front = function(a, B)
      if a < 1.8 then local q = sm(a, 0, 1.8); bird(lerp(300, B.cx, q) + sin(a * 9) * 6, lerp(60, B.top, q) + sin(a * 13) * 5, floor(a * 14) % 2 == 0, -1)
      elseif a < 3.8 then bird(B.cx, B.top, nil, a % 1.2 < 0.6 and -1 or 1)
      elseif a < 4.7 then local q = (a - 3.8) / 0.9; bird(B.cx + q * 110, max(24, B.top - 50 * q + sin(q * 12) * 10), floor(a * 18) % 2 == 0, floor(a * 10) % 2 * 2 - 1) end
    end })

  ---------------------------------------------------------- in his cape
  --- @action victory
  --- @en Raises a fist to the sky, with a star on top of it. | In the cape: wind
  --- @zh 一只拳头举向天空，拳头上亮起一颗星。 | 披披风时：大风
  --- @film wind
  new("victory", 4, QUIET, {}, { skies = { wind = 2 }, poses = HERO,     -- one fist to the sky, and a star on top of it
    pose = function(P, a)
      local q = span(a, 0.2, 0.6, 3.2, 3.7)
      P.blow = max(P.blow, q); to(P, "lean", 0, q); to(P, "ar", 8, q)
      if q > 0.5 then P.al, P.lx2, P.lx, P.ly, P.eye, P.brow, P.mouth = 0, -18, -4, -3, a > 1.6 and a < 1.75 and "blink" or "open", "angry", "smile" end      -- tucked in: front draws it
    end,
    front = function(a, B)
      if span(a, 0.2, 0.6, 3.2, 3.7) <= 0.5 then return end
      local x = B.L - 14
      R(x, B.top - 14, 16, 48, SKIN); R(x, B.top + 32, 16, 2, DEEP); R(x + 14, B.top + 4, 2, 28, DEEP)
      R(x - 2, B.top - 24, 20, 16, SKIN); R(x - 2, B.top - 24, 20, 2, LITE); R(x - 2, B.top - 10, 20, 2, DEEP)
      local q = (a - 0.7) / 1.1; if q > 0 and q < 1 then props.star(x + 8, B.top - 28, floor(sin(q * 3.14) * 4 + 0.5) * 2, GOLD) end
      props.burst(x + 8, B.top - 28, a, 0.7, WHITE, 8)
    end })

  --- @action soar
  --- @en Really flies, as far as the next digit. Then the wind blows it back. | In the cape: wind; less often
  --- @zh 真的飞起来了！飞到隔壁数字，又被风吹了回来。 | 披披风时：大风，次数较少
  --- @film wind
  new("soar", 5.4, SOME, {}, { skies = { wind = 2 }, poses = HERO,       -- he really flies! As far as the next digit; then the wind blows him back
    pose = function(P, a)
      local q = span(a, 0.4, 1, 4.2, 4.6)
      P.blow = max(P.blow, span(a, 0, 0.3, 5, 5.3)); add(P, "sq", 10 * arc(a, 0.1, 0.5) + 12 * arc(a, 4.55, 4.9))
      P.up = 28 * q + sin(a * 6) * 4 * q
      P.dx = -floor(38 * sm(a, 0.6, 2.5) * (1 - sm(a, 3, 4.4))) * 2
      if a > 0.4 and a < 3 then P.lean, P.al, P.lx2, P.ar, P.lx, P.ly, P.eye, P.mouth = -22, -6, 14, 8, -6, -3, "happy", "smile"
      elseif a >= 3 and a < 4.6 then P.lean, P.al, P.lx2, P.ar, P.eye, P.mouth = 12, -12 + sin(a * 19) * 14, 0, -12 - sin(a * 19) * 14, "wide", "o"; P.walk = a * 2
      elseif a >= 4.6 then to(P, "lean", 0, 1 - sm(a, 5, 5.4)); P.eye, P.mouth = "half", "flat" end
    end,
    front = function(a, B)
      if a > 0.6 and a < 2.8 then for i = 0, 3 do local p = (a * 2.4 + i / 4) % 1; R(B.R + 30 + p * 30, B.top + 6 + i * 14, 22 - p * 10, 2, WHITE) end end
      local q = (a - 4.6) / 0.4; if q > 0 and q < 1 then for k = -1, 1, 2 do R(B.cx + k * (54 + q * 22) - 4, TOP - 6 - q * 8, 8, 4, SOFT) end end
    end })

  --- @action tangled
  --- @en The wind turns and blows the cape over its face. | In the cape: wind; less often
  --- @zh 风向一变，披风糊了一脸。 | 披披风时：大风，次数较少
  --- @film wind
  new("tangled", 4.8, SOME, {}, { skies = { wind = 2 }, poses = HERO,    -- the wind turns, and he has the cape in his face
    pose = function(P, a)
      P.wrap = a > 0.5 and a < 3; P.blow = a < 0.5 and 1 - a * 1.6 or a < 3 and 0 or max(P.blow, 1 - sm(a, 4.4, 4.8))
      if a > 0.3 and a < 3 then
        P.lean, P.lx, P.mouth = sin(a * 7) * 12, 0, nil; P.dx = floor(sin(a * 5) * 5) * 2; P.walk = a * 1.6
        P.al, P.lx2, P.ar, P.rx2 = -10 + sin(a * 18) * 16, 6, -10 - sin(a * 18) * 16, 6
      elseif a >= 3 and a < 4.5 then P.lean = -8; P.al, P.lx2, P.lx, P.ly = 4, 0, 0, 0; P.eye, P.mouth = a < 3.4 and "x" or a % 0.7 < 0.14 and "blink" or "half", "flat" end
    end,
    front = function(a, B)
      if a > 0.8 and a < 2.9 then for k = 0, 1 do R(B.L + 14 + k * 44, B.ey - 2 + sin(a * 15 + k * 2) * 4, 14, 6, WINE) end end      -- he is in there somewhere
      props.burst(B.cx + 20, B.top + 10, a, 3, WHITE, 9)
    end })

  ---------------------------------------------------------- in the heat
  --- @action wipe
  --- @en Wipes its brow and flicks the sweat away. | hot
  --- @zh 抹一把额头，把汗甩掉。 | 高温
  --- @film hot
  new("wipe", 3.4, QUIET, { "arm", "front" }, { skies = { hot = 2 },     -- wipes his brow and flicks the sweat away
    pose = function(P, a, v)
      local s = v.side; local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      P.lx = 0
      if a > 0.3 and a < 1.7 then P[arm], P[reach], P.eye = 0, -18, "shut"      -- tucked in: front draws it
      elseif a >= 1.7 and a < 2.3 then P[arm], P[reach] = 22 - 34 * span(a, 1.7, 1.85, 2, 2.3), 8; P.lx, P.eye = s * 6, "open"
      elseif a > 2.3 and a < 3.2 then P.eye = "half"; if tall(P) then P.mouth = "flat" end end
      add(P, "sq", 4 * arc(a, 2.3, 2.9))
    end,
    front = function(a, B, P, v)
      local s = v.side
      if a > 0.3 and a < 1.7 then                                        -- from the far side of his forehead to the near one
        local q = span(a, 0.5, 1.5, 9, 10); local x = B.cx - s * (30 - 58 * q)
        local l, r = min(x, s < 0 and B.L - 6 or B.R + 6), max(x, s < 0 and B.L - 6 or B.R + 6)
        R(l, B.top + 2, r - l, 14, SKIN); R(l, B.top + 2, r - l, 2, LITE); R(l, B.top + 14, r - l, 2, DEEP); R(s < 0 and r or l - 2, B.top + 2, 2, 14, DEEP)
      end
      local q = (a - 1.75) / 0.6
      if q > 0 and q < 1 then for i = 0, 5 do R((s < 0 and B.L - 26 or B.R + 22) + s * q * (14 + i * 9), B.al - 10 + (i % 3 - 1) * 12 * q - 18 * q + 60 * q * q, 6 - q * 2, 6 - q * 2, i % 2 == 0 and CYAN or WHITE) end end
    end })

  --- @action tiptoe
  --- @en The clock burns its feet, so it hops from one to the other, faster and faster. | hot; less often, and only while standing
  --- @zh 时钟烫脚，两只脚换着跳，越换越快。 | 高温，次数较少，站着时才演
  --- @film hot
  new("tiptoe", 3.8, SOME, { "feet", "body" }, { skies = { hot = 2 },    -- the clock burns his feet: faster and faster from one to the other
    pose = function(P, a)
      if a < 0.3 then P.ly, P.eye = 8, "open"; return end
      if a < 2.6 then
        local k = floor(3 * a + 1.4 * a * a) % 2
        P.lean, P.walk = k * 14 - 7, k / 9 + 0.01; add(P, "up", 4 + a * 2); P.al, P.ar = k == 0 and -14 or 4, k == 0 and 4 or -14      -- walk: only to say which feet are up
        P.eye, P.lx, P.ly = a < 1.6 and "wide" or "x", 0, a < 1.6 and 6 or 0
      elseif a < 3.5 then P.eye = "half"; add(P, "sq", 8 * arc(a, 2.6, 2.9)); if tall(P) then P.mouth = "flat" end end
    end,
    front = function(a, B)
      if a > 0.3 and a < 3.4 then for i = 0, 3 do local q = (a * 1.5 + i * 0.27) % 1; R(B.x + 22 + i * 24 + sin(q * 7 + i) * 4, TOP - 6 - q * 16, 6 - q * 2, 6 - q * 2, q < 0.5 and WHITE or SOFT) end end      -- it hisses
    end })

  --- @action spout
  --- @en Goes under, blows bubbles, and comes up with a fountain on its head. | In the pool: hot; less often
  --- @zh 沉到水下吐泡泡，再顶着一股喷泉冒出来。 | 泡泳池时：高温，次数较少
  --- @film hot
  new("spout", 5, SOME, {}, { skies = { hot = 2 }, poses = { pool = true },      -- goes under, blows bubbles, and comes up as a fountain
    pose = function(P, a)
      local d = span(a, 0.4, 0.9, 2.3, 2.5)
      P.dx = 0
      if a < 0.5 then P.eye, P.lx = "shut", 0 end                        -- takes a deep breath
      P.sq = (P.sq or 0) * (1 - d) + 46 * d - 4 * arc(a, 0, 0.5) + 8 * arc(a, 2.7, 4.3)      -- his feet stay where they are, or he comes out underneath
      if d > 0.1 then P.eye, P.al, P.ar, P.rx2 = d > 0.4 and "none" or "shut", -24, -24, -18 end
      if a > 2.45 and a < 4.3 then P.eye, P.lx, P.ly = "shut", 0, -2 elseif a >= 4.3 and a < 4.9 then P.eye, P.lx = "happy", 0 end
    end,
    front = function(a, B, P)
      local y = TOP - 28
      if a > 1 and a < 2.3 then for i = 0, 3 do local q = (a * 1.7 + i / 4) % 1; local r = 4 + i % 2 * 2; R(B.cx - 24 + i * 15, y - q * 8, r, r, q < 0.7 and WHITE or CYAN) end end
      props.burst(B.cx - 30, y, a, 0.6, CYAN, 6); props.burst(B.cx + 30, y, a, 2.4, CYAN, 7); props.burst(B.cx - 30, y, a, 2.4, WHITE, 7)
      if a > 2.8 and a < 4.4 then                                        -- up from the top of his head, and down on both sides
        for i = 0, 13 do
          local q = (a * 1.6 + i / 14) % 1; local s = i % 2 * 2 - 1
          if a - 2.8 > q * 0.6 and a < 4.4 - (1 - q) * 0.3 then R(B.cx - 3 + s * q * (20 + i % 3 * 10), B.top - 4 - 130 * q * (0.92 - q), 6, 8, i % 3 == 0 and WHITE or CYAN) end
        end
      end
    end })
end
