-- Gestures for the calm skies, rain and snow: they go with the sunglasses, the umbrella, or the snow itself. What a gesture is made of: gestures.lua
-- What they ask of the sunglasses and the umbrella (WX in weather_scenes.lua):
--   P.slip: how far the glasses are down his nose; P.askew: how crooked; P.bare: not on his nose, front draws them
--   P.low: how far the umbrella is pulled down; P.spin: turns; P.out: blown inside out; P.furled: not over his head, front draws it
return function(K, T)
  local R, C, TOP = K.R, K.C, K.TOP
  local floor, sin, abs, max, min = math.floor, math.sin, math.abs, math.max, math.min
  local SKIN, LITE, DEEP, WHITE, SOFT, GOLD, CYAN, MINT, RED, WINE, STEEL, SOOT = C.SKIN, C.LITE, C.DEEP, C.WHITE, C.SOFT, C.GOLD, C.CYAN, C.MINT, C.RED, C.WINE, C.STEEL, C.SOOT
  local new, to, add, flat, tall, hand, QUIET, SOME, LOUD = T.new, T.to, T.add, T.flat, T.tall, T.hand, T.QUIET, T.SOME, T.LOUD
  local kit = K.kit; local props = kit.props(K)
  local span, arc, sm, lerp = kit.span, kit.arc, kit.sm, kit.lerp

  ---------------------------------------------------------- in sunglasses
  --- @section gestures
  --- @action glasses
  --- @en Lowers its sunglasses for a look at you. | clear
  --- @zh 拉下墨镜瞄你一眼。 | 晴
  --- @film clear
  new("glasses", 3.2, QUIET, { "left", "body" }, { skies = { clear = 1 },      -- a look over the top of them
    pose = function(P, a, v)
      local q = span(a, 0, 0.3, 2.6, 3)
      to(P, "al", -4, q); to(P, "lx2", -8, q); to(P, "ly", -8, q); to(P, "lean", v.side * 6, q)
      P.slip = 24 * span(a, 0.35, 0.6, 2.3, 2.5)
      if a > 0.4 and a < 2.4 then P.eye = (a > 1.1 and a < 1.22 or a > 1.4 and a < 1.52) and "blink" or "open" end
    end })

  local function shades(x, y, glass)                                     -- off his nose they need a frame: black is a hole there. x, y: their middle, the upper edge
    R(x - 36, y - 2, 72, 4, STEEL)
    for i = 0, 1 do R(x - 36 + i * 44, y - 2, 28, 20, STEEL); R(x - 34 + i * 44, y, 24, 16, glass); if glass == SOOT then R(x - 32 + i * 44, y + 2, 4, 2, SOFT) end end
  end
  --- @action glint
  --- @en Its sunglasses slide down, one finger pushes them back up, and a lens flashes. | clear
  --- @zh 墨镜往下滑，用一根手指推回去，镜片闪了一下。 | 晴
  --- @film clear
  new("glint", 3.2, QUIET, { "left" }, { skies = { clear = 1.5 },        -- they slide down, he pushes them up with one finger, and a lens flashes
    pose = function(P, a)
      P.slip = 10 * span(a, 0.2, 0.7, 1, 1.12); P.lx = 0
      if a > 0.7 and a < 1.5 then P.al, P.lx2 = 0, -18 end               -- tucked in: front draws it
      if a > 1.1 and a < 2.8 then if tall(P) then P.mouth = "smile"; to(P, "lean", 6, span(a, 1.1, 1.3, 2.4, 2.8)) end end
      P.eye = "open"
    end,
    front = function(a, B, P)
      if a > 0.7 and a < 1.5 then
        local y = B.ey + 14 + (P.slip or 0)
        R(B.L - 6, y, 32, 14, SKIN); R(B.L - 6, y, 32, 2, LITE); R(B.L - 6, y + 12, 32, 2, DEEP);
        R(B.L + 20, y - 8, 8, 12, SKIN); R(B.L + 28, y - 6, 2, 10, DEEP)
      end
      local q = (a - 1.15) / 0.9
      if q > 0 and q < 1 then props.star(B.ex + 92, B.ey, floor(sin(q * 3.14) * 4 + 0.5) * 2, GOLD) end
    end })

  --- @action polish
  --- @en Takes off its sunglasses, breathes on them, rubs them clean and holds them up to the sun. | clear; less often, not lying down
  --- @zh 摘下墨镜，哈口气，擦干净，再举起来对着太阳照一照。 | 晴，次数较少，趴着时除外
  --- @film clear
  new("polish", 5.2, SOME, { "left", "front", "body" }, { skies = { clear = 1.5 },      -- takes them off, breathes on them, rubs them clean, and holds them up to the sun
    pose = function(P, a)
      if a < 0.3 then return end
      P.bare = a > 0.5 and a < 4.5
      P.lx, P.ly = a > 0.9 and a < 4.1 and -6 or 0, a > 1.9 and a < 3.1 and 6 or 0
      P.eye = a < 1.9 and "half" or a < 3.1 and "open" or a < 4.4 and (a % 0.4 < 0.2 and "blink" or "half") or "open"      -- it is bright without them
      P.al, P.lx2 = -4, 0
      if a > 1.2 and a < 1.8 and tall(P) then P.mouth = "o"; to(P, "lean", -6, arc(a, 1.1, 1.9)) end
      if a > 1.9 and a < 3.1 then P.al, P.lx2 = 0, -18 end               -- tucked in: front draws it
      if a > 3.1 and a < 4.1 then P.al = -20 end
      if a > 4.5 and tall(P) then P.mouth = "smile" end
    end,
    front = function(a, B, P)
      if not P.bare then return end
      local ox, oy, bx, by, ux, uy = B.x - 22, B.al - 2, B.cx - 8 + sin(a * 16) * 8, min(B.ey + 24, TOP - 20), B.x - 28, B.top - 10      -- in his hand, at his belly, up in the sun
      local q = sm(a, 0.5, 0.85); local x, y = lerp(B.ex + 60, ox, q), lerp(B.ey, oy, q)
      if a > 1.8 then q = sm(a, 1.8, 2); x, y = lerp(ox, bx, q), lerp(oy, by, q) end
      if a > 3.05 then q = sm(a, 3.05, 3.3); x, y = lerp(bx, ux, q), lerp(by, uy, q) end
      if a > 4.1 then q = sm(a, 4.1, 4.5); x, y = lerp(ux, B.ex + 60, q), lerp(uy, B.ey, q) end
      shades(x, y, a > 1.45 and a < 2.5 and SOFT or SOOT)
      if a > 1.9 and a < 3.1 then hand(B, -1, 12 - (x - B.cx), y + 8) end
      if a > 1.2 and a < 1.8 then for i = 0, 3 do local p = (a - 1.2) / 0.6 - i * 0.12; if p > 0 and p < 1 then R(lerp(B.cx - 20, ox + 10, p) - 4, B.ey + 22 + (i % 2) * 6 - p * 6, 8, 6, WHITE) end end end
      if a > 3.35 and a < 4.1 then props.star(x - 22, y + 4, floor(arc(a, 3.35, 4.1) * 4 + 0.5) * 2, GOLD) end
    end })

  local UP, DOWN, SET = 0.6, 1.8, 3.1                                    -- in the air, on his nose, straight again
  --- @action toss
  --- @en Flips its sunglasses into the air and catches them with its face. They land crooked, so it shakes them straight. | clear; less often, not lying down
  --- @zh 把墨镜抛到空中，用脸接住。戴歪了，晃几下晃正。 | 晴，次数较少，趴着时除外
  --- @film clear
  new("toss", 4.4, SOME, { "left", "body" }, { skies = { clear = 1.5 },  -- flips them up in the air and catches them with his nose. Nearly: they are crooked, and he shakes them straight
    pose = function(P, a)
      P.lx, P.eye = 0, a < 2.6 and "open" or "shut"
      add(P, "sq", 6 * arc(a, 0.2, UP) + 8 * arc(a, DOWN, 2.1))
      if a > 0.3 and a < 0.9 then P.al, P.lx2 = a < UP and 0 or -26, 0 end
      if a > UP and a < DOWN then P.bare = true; P.ly, P.lean = -8, lerp(-6, 0, (a - UP) / 1.2); P.eye = "open"
      elseif a >= DOWN and a < SET then
        P.askew = 8
        if a > 2.5 then P.askew = floor(a * 12) % 2 == 0 and 6 or -4; P.dx = floor(a * 16) % 2 * 6 - 3 end
        if tall(P) then P.mouth = "flat" end
      elseif a >= SET and a < 4.2 and tall(P) then P.mouth = "smile" end
    end,
    front = function(a, B, P)
      if P.bare then
        local q = (a - UP) / (DOWN - UP); local x, y = B.ex + 60, B.ey - 4 * min(B.ey - 14, 70) * q * (1 - q)
        local k = floor(a * 14) % 4                                      -- turning over: from the front, edge on, from below, edge on
        if k % 2 == 1 then R(x - 36, y + 6, 72, 4, STEEL) elseif k == 0 then shades(x, y, SOOT)
        else for i = 0, 1 do R(x - 36 + i * 44, y - 2, 28, 20, STEEL); R(x - 34 + i * 44, y, 24, 16, SOOT) end; R(x - 36, y + 14, 72, 4, STEEL) end
      end
      props.burst(B.ex + 60, B.ey, a, DOWN, WHITE, 7)
      local q = (a - SET) / 0.8; if q > 0 and q < 1 then props.star(B.ex + 28, B.ey, floor(sin(q * 3.14) * 3 + 0.5) * 2, GOLD) end
    end })

  --- @action flock
  --- @en Birds fly past on your side of the screen. You only see them in its lenses. | clear, in any pose
  --- @zh 一群鸟从你这边飞过，只在镜片的倒影里看得见。 | 晴，什么姿势都行
  --- @film clear
  new("flock", 4.8, QUIET, {}, { skies = { clear = 1.5 },                -- birds fly past on your side of the glass: they only show in his lenses
    pose = function(P, a)
      local q = sm(a, 0.4, 3.4)
      P.slip, P.lx, P.eye = 0, (a < 4.3 and -6 + 12 * q or 6 * (1 - sm(a, 4.3, 4.7))), "open"
      if tall(P) then P.lean = (-8 + 16 * q) * span(a, 0.1, 0.5, 4.2, 4.7); if a > 3.4 and a < 4.4 then P.mouth = "smile" end end
    end,
    front = function(a, B)
      for k = 0, 1 do
        local x, y = B.ex + 16 + (a - 0.4 - k * 0.9) * 36, B.ey + 6 + sin(a * 3 + k) * 2
        local f = floor(a * 6 + k) % 2 * 2 - 1                           -- wings up, wings down
        for i = -2, 2 do
          local X, Y = x + i * 4, min(B.ey + 14, max(B.ey, y - (abs(i) - 1) * 4 * f))
          if X >= B.ex + 26 and X <= B.ex + 46 or X >= B.ex + 70 and X <= B.ex + 90 then R(X, Y, 4, 2, WHITE) end      -- not outside the lenses
        end
      end
    end })

  ---------------------------------------------------------- under the umbrella
  --- @action drip
  --- @en The umbrella leaks: one drop runs down its forehead, and as it looks up, the next one hits it in the eye. | drizzle, rain
  --- @zh 雨伞漏水：一滴顺着额头流下来，抬头一看，下一滴正中眼睛。 | 小雨、雨
  --- @film rain
  new("drip", 3.6, QUIET, { "face" }, { skies = { rain = 1, drizzle = 1 },      -- his umbrella leaks: one down the forehead, and as he looks up, one in the eye
    pose = function(P, a, v)
      P.lx2, P.al, P.lx, P.ly = 0, 6, 0, 0                               -- no feeling for rain meanwhile, there is enough of it
      add(P, "sq", 4 * arc(a, 0.5, 0.75) + 8 * arc(a, 1.85, 2.1))
      P.eye = a > 0.95 and a < 1.15 and "blink" or a > 1.85 and a < 2.75 and "x" or a > 2.75 and (a < 3.3 and "half" or "blink") or "open"
      if a > 1.15 and a < 1.85 then P.lx, P.ly = v.side * 4, -8 end
      if a > 2.25 and a < 2.75 then P.dx = floor(a * 20) % 2 * 6 - 3 end      -- shakes it off
      if a > 2.75 and a < 3.4 and tall(P) then P.mouth = "flat" end
    end,
    front = function(a, B, P, v)
      local x, ey = B.x + (v.side < 0 and 34 or 82), B.ey
      if a > 0.5 and a < 1 then local y = B.top + 2 + (P.low or 0) * 0.5; R(x, y + (ey - 6 - y) * (a - 0.5) * 2, 4, 8, CYAN) end
      if a > 1.7 and a < 1.85 then R(x, B.top + (ey - B.top) * (a - 1.7) / 0.15, 6, 10, CYAN) end
      props.burst(x + 2, ey + 6, a, 1.85, CYAN, 6); props.burst(B.cx, B.top + 14, a, 2.3, CYAN, 9)
    end })

  local function dome(B, P) return B.top - 38 + (P.low or 0) end         -- where the umbrella is, as in WX.rain.front
  --- @action twirl
  --- @en Spins the umbrella, and drops fly off all round. | drizzle, rain
  --- @zh 转起雨伞，水珠甩了一圈。 | 小雨、雨
  --- @film rain
  new("twirl", 3.8, QUIET, {}, { skies = { rain = 1.5, drizzle = 1.5 },  -- spins the umbrella on its stick, and the drops fly off all round
    pose = function(P, a)
      P.spin = 4 * sm(a, 0.3, 3.4); P.al, P.lx2, P.lx, P.ly = 6, 0, 0, P.squat and -3 or 0
      add(P, "ar", sin(a * 14) * 2 * span(a, 0.3, 0.6, 3, 3.4)); P.low = (P.low or 0) + 2
      P.eye = a > 0.5 and a < 3.3 and "happy" or "open"; if a > 0.6 and a < 3.4 and tall(P) then P.mouth = "smile" end
    end,
    front = function(a, B, P)
      local y = dome(B, P) + 22
      for i = 0, 11 do
        local q, s = (a * 1.7 + i * 0.29) % 1, i % 2 * 2 - 1
        if a - q / 1.7 > 0.7 and a - q / 1.7 < 3 then R(B.cx + s * (76 + q * (22 + i % 3 * 10)), y - 40 * q * (0.7 - q) - i % 3 * 6, 6, 4, i % 3 == 0 and WHITE or CYAN) end
      end
    end })

  local FLIP, SNAP = 0.9, 3
  --- @action blowout
  --- @en A gust turns the umbrella inside out. Clawd shakes it until it snaps back, and all the water in it comes down. | drizzle, rain; less often
  --- @zh 一阵风把伞吹翻了。使劲晃，伞啪地弹回来，积的水全浇在身上。 | 小雨、雨，次数较少
  --- @film rain
  new("blowout", 5.2, LOUD, { "front", "body" }, { skies = { rain = 1.5, drizzle = 1.5 },      -- a gust turns it inside out, he stands in the rain, and when it snaps back all the water in it comes down
    pose = function(P, a)
      P.al, P.lx2, P.lx, P.ly = 6, 0, 0, P.squat and -3 or 0
      to(P, "low", 0, span(a, 0.3, FLIP, 4.4, 5)); P.out = a > FLIP and a < SNAP; if P.out and tall(P) then P.low = 4 end      -- standing, it would touch the top of the screen
      if a < FLIP then P.lean = 10 * sm(a, 0.2, FLIP); P.lx = -6; P.eye = a > 0.4 and "wide" or "open"
      elseif a < 1.4 then P.lean = 10 * (1 - sm(a, FLIP, 1.4)); P.eye = "wide"
      elseif a < 1.9 then P.ly, P.eye = -6, "open"                       -- oh
      elseif a < SNAP then P.eye = "x"; P.ar = -14 + floor(a * 12) % 2 * 6; add(P, "low", floor(a * 12) % 2 * 4)      -- he shakes it
      else
        add(P, "sq", 10 * arc(a, SNAP, 3.4)); P.eye = a < 3.5 and "x" or a < 4.7 and (a % 0.8 < 0.15 and "blink" or "half") or "open"
        if a < 4.7 and tall(P) then P.mouth = "flat" end
      end
    end,
    front = function(a, B, P)
      if a > 0.2 and a < 1.5 then for i = 0, 5 do local p = (a * 2.2 + i * 0.37) % 1; R(24 + p * 230, 22 + i * 17, 40, 2, i % 2 == 0 and WHITE or SOFT) end end
      if P.out then for i = 0, 5 do local p = (a * 2.4 + i * 0.41) % 1; R(B.L + 6 + i * 15, B.top - 4 - 26 * p * (1 - p), 4, 4, CYAN) end      -- the rain on his head
        if a > 1.4 then R(B.cx - 60, dome(B, P) - 14, 120, 4, CYAN); R(B.cx - 40 + sin(a * 5) * 10, dome(B, P) - 14, 24, 2, WHITE) end end
      local q = (a - SNAP) / 0.7
      if q > 0 and q < 1 then for i = 0, 13 do local s = i % 2 * 2 - 1; R(B.cx + s * (8 + i * 4 + q * 14), min(B.top - 10 + q * (40 + i * 3) + (i > 9 and 0 or q * q * 24), TOP - 8), 6, 10, i % 3 == 0 and WHITE or CYAN) end end
      if a > 3.7 and a < 4.8 then for i = 0, 1 do local p = (a * 1.3 + i / 2) % 1; R(i == 0 and B.L + 4 or B.R - 8, B.top + 14 + p * 30, 4, 6, CYAN) end end
    end })

  local wheel                                                            -- the umbrella from above: eight panels, made when it is first needed
  local function panels()
    local rows = {}
    for y = -7, 7 do local r = {}; for x = -7, 7 do r[#r + 1] = x * x + y * y > 56 and "0" or x * x + y * y < 2 and "3" or floor((math.atan(y, x) / 0.7854 + 8.5) % 8) % 2 == 0 and "1" or "2" end; rows[#rows + 1] = table.concat(r) end
    return K.shape(table.concat(rows, " "))
  end
  --- @action peekaboo
  --- @en Hides behind the umbrella and peeks out on one side, then on the other. | drizzle, rain; less often
  --- @zh 躲到伞后面，从一边探出头，再从另一边探出头。 | 小雨、雨，次数较少
  --- @film rain
  new("peekaboo", 5, SOME, { "front" }, { skies = { rain = 1.5, drizzle = 1.5 },      -- hides behind the umbrella, and peeps round one side of it and then the other
    pose = function(P, a)
      P.al, P.lx2, P.lx, P.ly = 6, 0, 0, P.squat and -3 or 0
      if a < 0.4 then P.low = (P.low or 0) + a * 40; return end
      P.furled = a < 4.1
      if P.furled then P.al, P.ar, P.lx2, P.rx2 = 0, 0, -18, -18 end     -- tucked in: his hands are behind it
      P.lx = a > 1.1 and a < 2.3 and -6 or a > 2.4 and a < 3.6 and 6 or 0
      P.eye = a < 2.2 and (a > 1.7 and a < 1.85 and "blink" or "open") or "happy"
      add(P, "up", 8 * arc(a, 4.1, 4.4)); if a > 4.1 and tall(P) then P.mouth = "smile" end
    end,
    front = function(a, B, P)
      if P.furled then
        wheel = wheel or panels()
        local dx = 48 * span(a, 1.1, 1.4, 2.1, 2.4) - 48 * span(a, 2.4, 2.7, 3.4, 3.7)      -- away from the side he looks round
        local odd = dx ~= 0 and floor(abs(dx) / 12) % 2 == 1             -- it rolls along
        K.art(wheel, B.cx - 45 + dx, TOP - 92 - 12 * (1 - sm(a, 0.4, 0.6)), 6, odd and WHITE or RED, odd and RED or WHITE, WINE)
      end
      props.burst(B.cx, B.top - 20, a, 4.1, CYAN, 10)
    end })

  local FROG = K.shape("01110000001110 13010000001031 13011111111031 11111111111111 10000000000001 01222222222210 11012222221011 11100000000111")
  --- @action frog
  --- @en A frog lands on the umbrella and croaks, until Clawd tips it off. | Sitting: drizzle, rain; less often
  --- @zh 一只青蛙跳到伞顶呱呱叫，最后 Clawd 把伞一斜，让它滑了下去。 | 坐着时：小雨、雨，次数较少
  --- @film rain
  new("frog", 5.6, SOME, {}, { skies = { rain = 1.5, drizzle = 1.5 }, poses = { sit = true },      -- a frog lands on his umbrella and makes itself at home, until he tips it off. Standing, there is no room for it above him
    pose = function(P, a, v)
      P.al, P.lx2, P.lx = 14, 0, 0
      P.low = (P.low or 0) + 6 * arc(a, 1, 1.3)
      P.eye = a > 1 and a < 1.5 and "wide" or a % 1.6 > 1.48 and "blink" or "open"
      if a > 1 and a < 3.2 then P.ly = -8 end                            -- who is up there?
      P.lean = v.inward * 14 * span(a, 3, 3.3, 3.8, 4.1)
      if a > 3.3 and a < 4.6 then P.lx, P.ly = v.inward * 8, 0 elseif a > 4.6 and a < 5.4 then P.eye, P.mouth = "happy", "smile" end
    end,
    front = function(a, B, P, v)
      local s = v.inward; local x, y, up = B.cx, dome(B, P) - 14, 0
      if a < 0.3 then return elseif a < 1 then local q = (a - 0.3) / 0.7; x, y = x + s * 130 * (1 - q), y + 60 * (1 - q) - 60 * q * (1 - q)
      elseif a > 3.15 then
        local q = min(1, (a - 3.15) / 0.35); x, y = x + s * 46 * q, y + 22 * q * q      -- down the slope, and off
        if a > 3.5 then q = (a - 3.5) / 0.8; if q > 1 then return end; x, y = x + s * 90 * q, y + 130 * q * q - 70 * q end
      else up = arc(a, 1.6, 1.9) + arc(a, 2.2, 2.5) end
      x, y = floor(x / 2) * 2, max(4, floor((y - 16) / 2) * 2)
      R(x - 12, y + 2, 24, 8, 0); K.art(FROG, x - 14, y, 2, C.LEAF, MINT, WHITE)
      if up > 0 then R(x - 6, y + 10, 12, 4 + up * 4, WHITE); for k = -1, 1, 2 do R(x + k * (18 + up * 6) - 2, y + 4, 4, 2, GOLD); R(x + k * (18 + up * 6) - 2, y + 10, 4, 2, GOLD) end end      -- ribbit
    end })

  ---------------------------------------------------------- in the snow
  --- @action flake
  --- @en Catches a big snowflake, and it melts before Clawd has had a good look. | snow
  --- @zh 伸手接住一片大雪花，还没看够就化了。 | 雪
  --- @film snow
  new("flake", 4.4, QUIET, { "face", "arm" }, { skies = { snow = 2 },    -- catches a big snowflake, and it is gone before he has had a good look
    pose = function(P, a, v)
      local s, q = v.side, span(a, 0.3, 0.6, 3.5, 3.8)
      to(P, s < 0 and "al" or "ar", -4, q); to(P, s < 0 and "lx2" or "rx2", 8, q)
      P.lx = s * 7 * span(a, 0.2, 0.5, 3.4, 3.7); P.ly = a < 1.8 and -9 + 9 * max(0, a - 0.4) / 1.4 or 0
      P.eye = a > 1.9 and a < 2.5 and "happy" or a > 2.5 and a < 3.3 and "wide" or a > 3.3 and a < 3.9 and "half" or "open"
      if P.squat then P.ly = min(P.ly, -3) end
    end,
    front = function(a, B, P, v)
      local s = v.side
      local x, y = s < 0 and B.L - 18 or B.R + 18, (s < 0 and B.al or B.ar) - 8      -- just above his hand
      if a < 2.6 then
        local q = min(1, a / 1.8); local z = a < 1.8 and 6 or a < 2.2 and 4 or 2      -- it shrinks, then drips
        x, y = x + sin(q * 9.42) * 14, 12 + (y - 12) * q
        R(x - z / 2, y - z * 2, z, z * 4, WHITE); R(x - z * 2, y - z / 2, z * 4, z, WHITE)
        for i = -1, 1, 2 do for k = -1, 1, 2 do R(x + i * z * 1.25 - 1, y + k * z * 1.25 - 1, 2, 2, SOFT) end end
      elseif a < 3.4 then local q = max(0, a - 2.9); R(x - 2, y + (q > 0 and 20 + q * q * 160 or 2), 4, q > 0 and 6 or 4, CYAN) end
    end })

  --- @action rub
  --- @en Rubs its cold hands, breathes on them and rubs again. | snow
  --- @zh 手冷，搓一搓，哈口气，再搓一搓。 | 雪
  --- @film snow
  new("rub", 3.8, QUIET, { "left", "right", "front" }, { skies = { snow = 2 },      -- cold hands: rubs them, breathes on them, rubs again
    pose = function(P, a)
      if a <= 0.15 or a >= 3.5 then return end
      local blow = a > 1.5 and a < 2.3
      P.al, P.ar, P.lx2, P.rx2, P.lx, P.dx = 0, 0, -18, -18, 0, blow and 0 or floor(a * 16) % 2 * 2      -- tucked in: front draws them
      P.ly = blow and -8 or -4; P.eye = blow and "shut" or a > 2.3 and "happy" or "half"; add(P, "sq", blow and 4 or 0)
    end,
    front = function(a, B)
      if a <= 0.15 or a >= 3.5 then return end
      local y, blow = min(B.ey + 24, B.bot - 16), a > 1.5 and a < 2.3
      local k = blow and 0 or floor(a * 9) % 2 * 6 - 3
      hand(B, -1, 1, y + k); hand(B, 1, 1, y - k)
      if blow then for i = 0, 3 do local q = (a - 1.5) / 0.8 - i * 0.15; if q > 0 and q < 0.6 then R(B.cx + (i % 2 * 2 - 1) * (6 + q * 30) - 4, y - 6 - q * 26 - i * 2, 8 - q * 6, 6 - q * 4, WHITE) end end end
    end })
end
