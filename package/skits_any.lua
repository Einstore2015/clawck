-- Stories for every sky, with a plain Clawd: no scarf, umbrella or snow. What a story is made of: skits.lua
return function(K, props)
  local R, art, shape, sparks, C, TOP, HOME = K.R, K.art, K.shape, K.seed, K.C, K.TOP, K.HOME
  local floor, sin, cos, max, min = math.floor, math.sin, math.cos, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.track, kit.blink_story, kit.breathe
  local disc, burst, note, mouth, bug, HUH, palm, platform = props.disc, props.burst, props.note, props.mouth, props.bug, props.HUH, props.palm, props.platform
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, WINE, STEEL, SLATE, PINK, SKIN, DEEP, LEAF, WOOD, SOOT =
    C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.WINE, C.STEEL, C.SLATE, C.PINK, C.SKIN, C.DEEP, C.LEAF, C.WOOD, C.SOOT
  local any = {}

  ------------------------------------------------------------ any: a lift from the robot vacuum
  local VAC = { 0.4, -50, 2.4, 128, 2.9, HOME, 3.4, HOME, 5.2, 104, 5.5, 104, 7.1, HOME, 7.4, HOME, 8.6, 380 }
  --- @section any
  --- @action vacuum
  --- @en Takes a ride on a robot vacuum, bumps into something, hops off and waves goodbye. | All
  --- @zh 搭扫地机器人兜风，撞了一下，下车挥手告别。 | 全部
  --- @film partly
  any[#any + 1] = { name = "vacuum", dur = 8.8,
    pose = function(a)
      local x, go = track(a, VAC)
      if a < 2.3 then return { x = HOME, eye = a > 1.7 and "wide" or blink(a), lx = -8, ly = 4, sq = breathe(a) } end
      if a < 3 then return { x = HOME, up = 16 * sm(a, 2.3, 3) + arc(a, 2.3, 3) * 34, eye = "wide", al = -22, ar = -22 } end
      if a < 7.4 then local l = go and (a < 5.3 and 8 or -8) or 0; return { x = x, up = 16, lean = l, eye = a < 3.6 and "wide" or a > 5.15 and a < 5.6 and "blink" or "happy", al = go and -16 + floor(a * 8) % 2 * 4 or 0, ar = go and -16 - floor(a * 8) % 2 * 4 or 0, lx = -l / 2 } end
      return { x = HOME, up = a < 8 and 16 * (1 - sm(a, 7.6, 8)) + arc(a, 7.4, 8) * 30 or 0, eye = a < 8 and "wide" or "happy", ar = a > 8 and -22 + floor(a * 9) % 2 * 8 or -8, lx = 6 }
    end,
    back = function(a)
      local x = track(a, VAC)
      R(x - 38, TOP - 12, 76, 8, SLATE); R(x - 32, TOP - 16, 64, 4, STEEL); R(x - 38, TOP - 4, 76, 2, SOOT); R(x - 26, TOP - 4, 8, 4, SOFT); R(x + 18, TOP - 4, 8, 4, SOFT)
      R(x - 6, TOP - 12, 12, 4, a > 5.1 and a < 5.6 and RED or MINT)
    end,
    front = function(a) burst(62, TOP - 14, a, 5.15, GOLD, 6) end }

  ------------------------------------------------------------ any: tug of war over a cookie
  local GUEST = { 0.5, -40, 2, 104, 5, 104, 5.3, 92, 6.2, 92, 7.8, -40 }
  local COOKIE = shape("0111110 1111211 1211111 1111111 1112111 1111121 0111110")
  local LEFT, RIGHT = shape("01110 11110 12110 11100 11110 11110 01110"), shape("00110 00211 01111 01111 00111 01121 00110")
  --- @action cookie
  --- @en Fights a bug over a cookie until it snaps, and each gets half. | All
  --- @zh 和虫子抢饼干，饼干断成两半，一人一半。 | 全部
  --- @film cloudy
  any[#any + 1] = { name = "cookie", dur = 8.4,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), lx = -4, al = 14, lx2 = 2, sq = breathe(a) }
      if a < 1.6 then P.eye = a > 0.6 and "happy" or "open"; P.lx = 0
      elseif a < 2.2 then P.eye = "wide"; P.lx, P.ly = -8, 6
      elseif a < 4.8 then local s = sin(a * 9); P.dx = s * 5; P.lean = 6 + s * 4; P.lx, P.ly = -8, 4; P.duck = 4; P.eye = a > 3.6 and "blink" or "open"; P.lx2 = 8 - s * 3
      elseif a < 5.4 then P.eye = "wide"; P.lean = 10 * (1 - sm(a, 5, 5.4)); P.x = HOME + 8; P.ar = -16; P.lx2 = 0
      elseif a < 6.3 then P.lx, P.ly = -8, 6
      else P.eye = "happy"; P.lx2 = -2; P.al = 6; P.up = arc(a, 7.6, 8) * 8 end
      return P
    end,
    front = function(a, B)
      local x = track(a, GUEST)
      local pull = a > 2.2 and a < 4.8
      if a > 0.5 and a < 7.8 then bug(x + (pull and sin(a * 9) * 5 or 0), TOP, a > 6.2 and -1 or 1, a, a < 2 or pull or a > 6.2) end
      if a < 4.8 then art(COOKIE, (pull and 120 + sin(a * 9) * 5 or B.x - 24), (pull and TOP - 30 or B.al - 10), 4, AMBER, WINE)
      else
        art(LEFT, x + (a > 6.2 and -8 or 12), TOP - (a > 6.2 and 50 or 34), 4, AMBER, WINE)
        if a < 7.6 then art(RIGHT, a > 6.3 and lerp(B.x - 10, B.cx - 8, sm(a, 6.3, 6.7)) or B.x - 10, a > 6.3 and lerp(B.al - 10, B.ey + 20, sm(a, 6.3, 6.7)) or B.al - 10, a > 7.2 and 2 or 4, AMBER, WINE) end
        if a > 6.7 and a < 7.6 then for k = 0, 2 do local p = (a * 2 + k / 3) % 1; R(B.cx - 14 + k * 12, B.ey + 40 + p * 20, 4, 4, AMBER) end end
      end
      burst(130, TOP - 18, a, 4.8, AMBER, 8)
    end }

  ------------------------------------------------------------ any: hay fever
  --- @action flower
  --- @en Waters a flower until it blooms, sniffs it, and sneezes off all the petals. | All
  --- @zh 浇水浇出一朵花，凑近一闻，喷嚏把花瓣全打飞了。 | 全部
  --- @film partly
  any[#any + 1] = { name = "flower", dur = 8.6, nosky = true,
    pose = function(a)
      local P = { x = 200, eye = blink(a), lx = -6, sq = breathe(a) }
      if a > 0.5 and a < 2.2 then P.al = -4; P.lx2 = 6; P.ly = 4 elseif a < 3.6 then P.eye = a > 2.6 and "wide" or "open"; P.ly = -4
      elseif a < 4.8 then P.eye = "happy"; P.lean = -10 * sm(a, 3.8, 4.3)
      elseif a < 5.5 then P.eye = "blink"; P.lean = lerp(-10, 14, sm(a, 4.8, 5.4)); P.sq = -4; P.ar = -10; P.lx = 0
      elseif a < 6 then P.eye = "x"; P.lean = -20; P.dx = -8; P.al, P.ar = 10, -10
      elseif a < 7.4 then P.eye = "wide"; P.lx = -8 else P.eye = "half"; P.lx = 0; P.ar = 8; P.rx2 = -10 end
      return P
    end,
    back = function(a, t)
      local s = span(a, 2, 3.4, 8, 8.6)
      local top = 112 - 62 * s
      local sway = sin(t * 2) * 3 - (a > 5.5 and a < 6.2 and 16 or 0)
      if s > 0.02 then
        for k = 0, 9 do R(92 + sway * k / 9, lerp(112, top, k / 9), 6, (112 - top) / 9 + 4, LEAF) end
        for k, q in ipairs({ 0.25, 0.5, 0.75 }) do if s > q then local y = 112 - 62 * q; R(k % 2 == 1 and 76 or 98, y, 18, 6, LEAF); R(k % 2 == 1 and 78 or 104, y - 4, 10, 4, LEAF) end end
        local b = sm(a, 3.2, 3.7) * s
        local x, y = 95 + sway, top
        if a < 5.55 then for i = 0, 7 do local g = i * 0.785; local z = 14 * b; R(x + cos(g) * 16 * b - z / 2, y + sin(g) * 16 * b - z / 2, z, z, i % 2 == 0 and PINK or WHITE) end end
        if b > 0 then R(x - 8 * b, y - 8 * b, 16 * b, 16 * b, GOLD) end
      end
      local z = sm(a, 0, 0.35) * (1 - sm(a, 8.2, 8.6))
      R(95 - 18 * z, 112, 36 * z, 6, AMBER); R(95 - 14 * z, 118, 28 * z, TOP - 118, WOOD)
    end,
    front = function(a, B)
      if a > 0.5 and a < 2.2 then
        R(B.x - 26, B.al - 2, 26, 16, CYAN); R(B.x - 40, B.al + 2, 14, 4, CYAN); R(B.x - 42, B.al - 2, 6, 10, SOFT); R(B.x - 20, B.al - 8, 14, 4, CYAN)
        for k = 0, 3 do local p = (a * 2 + k / 4) % 1; R(B.x - 42 + k * 2 - p * 4, B.al + 8 + p * 14, 2, 4, WHITE) end
      end
      if a > 5 and a < 5.5 then mouth(B, 14, 14) elseif a >= 5.5 and a < 6 then mouth(B, 22, 8) end
      if a > 5.5 and a < 7.4 then
        local q = a - 5.5
        for i = 1, 8 do local g = sparks[i]; local y = 50 + (g[2] - 0.6) * 60 * min(1, q * 3) + q * q * 24; if y < TOP - 6 then R(95 - min(1, q * 2.5) * g[1] * 70 + sin(a * 5 + i) * 6 + i * 3, y, 10, 8, i % 2 == 0 and PINK or WHITE) end end
        if q < 0.4 then for i = 0, 3 do R(B.L - 14 - q * 120 - i * 8, B.ey + 16 + i * 7, 20, 2, SOFT) end end
      end
      if a > 7.4 then R(B.cx - 12, B.ey + 18, 28, 16, WHITE); R(B.cx - 12, B.ey + 30, 28, 4, SOFT); R(B.cx + 14, B.ey + 22, 34, 10, SKIN); R(B.cx + 14, B.ey + 30, 34, 2, DEEP) end
    end }

  ------------------------------------------------------------ any: bubble gum
  --- @action gum
  --- @en Blows a gum bubble big enough to lift it, until it pops all over its face. | All
  --- @zh 泡泡糖越吹越大，带着它离地，然后破了糊一脸。 | 全部
  --- @film cloudy
  any[#any + 1] = { name = "gum", dur = 7.6,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a), lx = 0 }
      if a < 1 then P.sq = floor(a * 8) % 2 * 4; P.dx = 0
      elseif a < 4.4 then local q = sm(a, 3, 4.2); P.eye = a > 2.8 and "wide" or a % 0.9 < 0.4 and "blink" or "open"; P.lx = -4; P.ly = 2; P.up = q * 22 + (q > 0.5 and sin(a * 8) * 2 or 0); P.al, P.ar = q * -14, q * -14; if q > 0.1 then P.walk = a end
      elseif a < 4.65 then P.up = 22 * (1 - ((a - 4.4) / 0.25) ^ 2); P.eye = "none"; P.al, P.ar = -24, -24
      elseif a < 5.8 then P.eye = "none"; P.sq = a < 4.9 and 10 or 2; P.duck = a < 4.9 and 6 or 0
      elseif a < 6.5 then P.eye = "none"; P.al = -8; P.ar = -8; P.lx2, P.rx2 = -14, -14; P.dx = floor(a * 16) % 2 * 4 - 2
      else P.eye = a < 6.8 and "blink" or "happy" end
      return P
    end,
    front = function(a, B)
      if a < 1 then mouth(B, floor(a * 8) % 2 == 0 and 10 or 16, 4)
      elseif a < 4.4 then
        local r = 4 + 10 * sm(a, 1, 1.5) + 12 * sm(a, 1.9, 2.4) + 16 * sm(a, 2.8, 3.4) + (a > 3.6 and floor(a * 14) % 2 * 2 or 0)
        local x, y = B.cx - 6 - r, B.ey + 26
        disc(x, y, floor(r / 2) * 2 + 2, 0); disc(x, y, floor(r / 2) * 2, PINK); if r > 12 then R(x - r * 0.5, y - r * 0.6, r * 0.3, 6, WHITE); R(x - r * 0.62, y - r * 0.4, 4, r * 0.3, WHITE) end
        if r <= 12 then mouth(B, 8, 4) end
      elseif a < 6.5 then
        local s = 1 - sm(a, 6.1, 6.5)
        R(B.L + 6, B.ey - 8, 76 * s, 34, PINK); R(B.L + 14, B.ey - 14, 52 * s, 8, PINK); R(B.L + 10, B.ey + 24, 16 * s, 12, PINK); R(B.L + 46, B.ey + 24, 12 * s, 18, PINK)
        if a > 5 and a < 6.1 then for _, e in ipairs({ 32, 80 }) do R(B.ex + e - 2, B.ey + 4, 12, a % 0.8 < 0.15 and 2 or 10, WHITE); R(B.ex + e + 2, B.ey + 6, 4, a % 0.8 < 0.15 and 0 or 6, 0) end end
      end
      burst(150, 90, a, 4.4, PINK, 10)
    end }

  ------------------------------------------------------------ any: hide and seek behind the clock
  --- @action peek
  --- @en Hides behind the clock, peeks out on both sides, then jumps out. | All
  --- @zh 躲到时钟后面，左右探头，再突然跳出来。 | 全部
  --- @film partly
  any[#any + 1] = { name = "peek", dur = 7.6, behind = true,
    pose = function(a)
      if a < 0.6 then return { x = HOME, eye = "open", lx = a > 0.3 and 6 or -6 } end
      if a < 1.5 then return { x = HOME, up = a < 0.95 and arc(a, 0.6, 1.3) * 26 or lerp(26, -90, sm(a, 0.95, 1.4)), eye = "happy", al = -24, ar = -24 } end
      if a < 3.2 then return { x = 96, up = -90 + 52 * span(a, 1.7, 2, 2.9, 3.1), eye = blink(a), lx = a < 2.4 and -8 or 8, al = 0, ar = 0 } end
      if a < 4.7 then return { x = 186, up = -90 + 52 * span(a, 3.4, 3.6, 4.4, 4.6), eye = a > 3.9 and a < 4.1 and "blink" or "open", lx = a < 4 and 8 or -8 } end
      if a < 5 then return { x = 150, up = -90, eye = "none" } end
      if a < 5.8 then return { x = 150, up = a < 5.4 and lerp(-90, 34, sm(a, 5, 5.4)) or 34 * (1 - ((a - 5.4) / 0.4) ^ 2), eye = "happy", al = -26, ar = -26 } end
      return { x = 150, eye = a < 7 and "happy" or blink(a), sq = a < 6 and 8 or breathe(a), al = a > 6 and a < 7 and -20 + floor(a * 9) % 2 * 8 or 0 }
    end,
    front = function(a) burst(150, 60, a, 5.3, GOLD, 9) end }

  ------------------------------------------------------------ any: just a box
  local SNEAK = { 1.9, HOME, 3, 128, 4.3, 128, 5.4, HOME }
  --- @action box
  --- @en Gets covered by a cardboard box and sneaks around under it. | All
  --- @zh 被纸箱扣住，顶着箱子偷偷挪过去，再挪回来。 | 全部
  --- @film cloudy
  any[#any + 1] = { name = "box", dur = 7.8,
    pose = function(a)
      local x, go = track(a, SNEAK)
      if a < 1.4 then return { x = HOME, eye = a > 0.9 and "wide" or blink(a), ly = -6 * sm(a, 0.5, 0.9), sq = a > 1.25 and 8 or breathe(a) } end
      if a < 5.9 then return { x = x, eye = "none", al = 6, ar = 6, walk = go and a * 1.3 or nil } end
      return { x = HOME, up = arc(a, 6, 6.5) * 16, eye = "happy", al = a < 7 and -26 or 0, ar = a < 7 and -26 or 0, sq = breathe(a) }
    end,
    front = function(a, B)
      local x, go = track(a, SNEAK)
      local y, h = 46, 80
      if a < 0.9 then return elseif a < 1.3 then y = lerp(-90, 46, ((a - 0.9) / 0.4) ^ 2) elseif a > 5.9 then y = 46 - (a - 5.9) * 330; x = x + (a - 5.9) * 60 end
      if y < -h then return end
      if go then y = y - floor(a * 11) % 2 * 2 end
      R(x - 64, y, 128, h, WOOD); R(x - 64, y, 128, 6, AMBER); R(x - 8, y + 6, 16, 20, AMBER); R(x - 64, y + h - 4, 128, 4, WINE)
      R(x - 38, y + 32, 28, 16, 0); R(x + 10, y + 32, 28, 16, 0)
      if a > 1.6 and a < 5.9 and a % 1.7 > 0.15 then local l = go and (a < 3.5 and -6 or 6) or sin(a * 5) > 0 and 6 or -6; R(x - 28 + l, y + 36, 8, 8, WHITE); R(x + 20 + l, y + 36, 8, 8, WHITE) end
      R(x + 34, y + 56, 6, 12, WINE); R(x + 44, y + 56, 6, 12, WINE)
      if a > 3 and a < 4.3 then art(HUH, x + 76, y - 6 + (floor(a * 3) % 2) * 4, 4, GOLD) end
    end }

  ------------------------------------------------------------ any: headphones on
  --- @action dance
  --- @en Puts on headphones, dances, and strikes a pose. | All
  --- @zh 戴上耳机跳舞，最后摆个姿势。 | 全部
  --- @film partly
  any[#any + 1] = { name = "dance", dur = 7.4,
    pose = function(a)
      if a < 0.8 then return { x = HOME, eye = a > 0.4 and "blink" or "open", al = -18 * sm(a, 0.2, 0.6), ar = -18 * sm(a, 0.2, 0.6) } end
      if a > 6.2 then return { x = 176, eye = "happy", al = -30, ar = 12, lx2 = 6, lean = -8, sq = a < 6.4 and 6 or 0 } end
      local b = (a - 0.8) * 2.2
      local s, q = floor(b) % 2 == 0 and 1 or -1, b % 1
      return { x = HOME - 36 * sm(a, 0.8, 5) + s * 4, lean = s * 9 * sin(q * 3.14159), up = q < 0.5 and arc(q, 0, 0.5) * 10 or 0, sq = q > 0.5 and 8 * arc(q, 0.5, 1) or 0, al = s > 0 and -26 or 8, ar = s > 0 and 8 or -26, eye = a % 3 > 2.2 and "happy" or "shut", walk = b / 3 }
    end,
    front = function(a, B)
      if a < 0.4 then return end
      local l, r = B.L, B.R
      R(l + 2, B.top - 8, 84, 6, STEEL); R(l - 4, B.top - 4, 8, 16, STEEL); R(r - 4, B.top - 4, 8, 16, STEEL)
      R(l - 12, B.ey - 4, 14, 24, CYAN); R(r - 2, B.ey - 4, 14, 24, CYAN); R(l - 12, B.ey - 4, 14, 4, WHITE); R(r - 2, B.ey - 4, 14, 4, WHITE)
      if a > 0.9 and a < 6.4 then
        for k = 0, 3 do
          local p = (a * 0.45 + k / 4) % 1
          local x, y, c = (k % 2 == 0 and l - 40 or r + 22) + sin(p * 8 + k) * 8, 104 - p * 76, ({ GOLD, MINT, PINK, CYAN })[k + 1]
          note(x, y, c, k % 2 == 0)
        end
      end
      burst(B.x - 4, B.al - 6, a, 6.25, GOLD, 8)
    end }

  ------------------------------------------------------------ any: eyes in the holes of the digits
  local HOLE = { [0] = { { 12, 12, 16, 44 } }, [6] = { { 12, 40, 16, 16 } }, [8] = { { 12, 12, 16, 16 }, { 12, 40, 16, 16 } }, [9] = { { 12, 12, 16, 16 } } }      -- pixels from the digit's top left corner
  local function holes() local l = {}; for i = 1, 4 do if HOLE[K.digit(i)] then l[#l + 1] = i end end return l end
  local LOOKS = { { 1.7, 3.6, function(a) return a < 2.4 and -4 or a < 3 and 4 or 0 end }, { 4, 5.8, function(a) return a < 4.7 and 4 or a < 5.2 and -4 or 0 end }, { 6.1, 7.7, function() return 0 end, wink = true } }
  --- @action peephole
  --- @en Hides behind the clock and looks at you through the holes in the digits. | All, if the time has a 0, 6, 8 or 9
  --- @zh 躲到时钟后面，从数字的洞里偷看你。 | 全部，时间里要有 0、6、8 或 9
  --- @film cloudy
  any[#any + 1] = { name = "peephole", dur = 9.6, behind = true, when = function() return #holes() > 0 end,
    pose = function(a)
      if a < 0.5 then return { x = HOME, eye = "open", sq = 10 * arc(a, 0.1, 0.55) } end
      if a < 1.2 then return { x = HOME, up = a < 0.8 and arc(a, 0.5, 1.1) * 26 or lerp(26, -90, sm(a, 0.8, 1.2)), eye = "happy", al = -24, ar = -24 } end
      if a < 8 then return { x = 160, up = -100, eye = "none" } end
      if a < 8.7 then return { x = 124, up = a < 8.4 and lerp(-90, 30, sm(a, 8, 8.4)) or 30 * (1 - ((a - 8.4) / 0.3) ^ 2), eye = "happy", al = -26, ar = -26 } end
      return { x = 124, sq = 8 * arc(a, 8.7, 9), eye = "happy" }
    end,
    front = function(a) burst(124, 70, a, 8.3, GOLD, 8) end,
    over = function(a)
      local l = holes()
      for k, look in ipairs(LOOKS) do
        local i = l[(k - 1) % max(1, #l) + 1]
        if i and a > look[1] and a < look[2] then
          for n, q in ipairs(HOLE[K.digit(i)]) do
            local x, y, up = K.DX[i] + q[1], TOP + q[2], min(1, (a - look[1]) / 0.15, (look[2] - a) / 0.15)
            R(x, y + q[4] * (1 - up), 16, q[4] * up, SKIN)
            if up == 1 then
              local shut, Y = a % 1.3 > 1.15 or look.wink and n == 1 and a > 6.6 and a < 7.3, q[4] > 20 and y + 12 or y + 2
              R(x + 4 + look[3](a), Y + (shut and 6 or 0), 8, shut and 4 or 12, 0)
            end
          end
        end
      end
    end }

  ------------------------------------------------------------ any: football with half a colon
  local function ball(a)
    if a < 1.5 then return 152, TOP + 16 end
    if a < 2 then local q = (a - 1.5) / 0.5; return lerp(152, 194, q), lerp(TOP + 16, TOP - 72, q) - 60 * q * (1 - q) end
    if a < 5 then local q = (a - 2) % 0.75 / 0.75; return 194 + sin((a - 2) * 2.1) * 10, TOP - 78 - 136 * q * (1 - q) end      -- four headers
    if a < 5.6 then local q = (a - 5) / 0.6; return 194 + q * 6, TOP - 78 - q * 120 end
    if a < 7.2 then return 158, -40 end
    return 152, a < 7.7 and lerp(-30, TOP + 16, ((a - 7.2) / 0.5) ^ 2) or TOP + 16 - 14 * arc(a, 7.7, 8)
  end
  --- @action ball
  --- @en Borrows half of the colon as a ball, heads it a few times and kicks it out of sight until it drops back into place. | All
  --- @zh 借冒号的上半个当球，顶几下，一脚踢没影，等它掉回原位。 | 全部
  --- @film partly
  any[#any + 1] = { name = "ball", dur = 9,
    dots = function(a) if a > 1.3 and a < 8.1 then return { { 152, TOP + 44, true } } end end,
    pose = function(a)
      local x, go = track(a, { 0.3, HOME, 1.1, 200, 6.4, 200, 7, 216, 8.5, 216, 8.9, HOME })      -- out of the way before it comes down
      local P = { x = x, walk = go and a or nil, eye = blink(a), sq = breathe(a) }
      if a < 1.1 then P.turn = -0.2 * span(a, 0.2, 0.3, 1, 1.1); P.ly = 4
      elseif a < 1.6 then P.duck, P.lean, P.al, P.lx2, P.lx, P.ly = 10, -10, 16, 10, -8, 6
      elseif a < 2 then P.al, P.ar, P.ly = -22, -22, -8
      elseif a < 5 then P.x = 200 + sin((a - 2) * 2.1) * 10; P.sq = (a - 2) % 0.75 < 0.14 and 10 or 0; P.ly = -7; P.al, P.ar = -6 + sin(a * 8) * 6, -6 - sin(a * 8) * 6; P.eye = a > 3.4 and "happy" or "open"
      elseif a < 5.4 then P.up = arc(a, 5, 5.4) * 16; P.al, P.ar, P.eye, P.ly = -24, -24, "wide", -8
      elseif a < 7.1 then P.ly, P.eye = -8, a > 6.2 and a < 6.35 and "blink" or "open"; P.mouth = a > 5.8 and "o" or nil; P.lean = a > 6.4 and -6 or 0
      elseif a < 7.8 then P.eye, P.lx, P.ly, P.lx2 = "wide", -8, 6, -8
      else P.eye, P.mouth, P.up, P.al, P.ar = "happy", a < 8.7 and "smile" or nil, arc(a, 8, 8.4) * 12, a < 8.7 and -18 or 0, a < 8.7 and -18 or 0 end
      return P
    end,
    front = function(a)
      if a > 1.3 and a < 8.1 then local x, y = ball(a); K.layer(a > 2.1 and a < 7.2 and 4 or 0); R(x, y, 12, 12, C.DIG); R(x, y, 12, 4, C.EDGE) end
      burst(158, TOP + 20, a, 7.7, WHITE, 6)
    end }

  ------------------------------------------------------------ any: a black cloth, and black is what the prism does not show
  -- Whatever is under it is gone, but his feet stick out. He pulls them up, the cloth drops, and there is nobody there. Then he looks in from outside.
  local OVER, GONE, OOPS, DROP, PEEK, HOP = 1.9, 2.5, 4, 4.9, 6, 7.7      -- the cloth comes down, he is hidden, he notices his feet, it falls, he looks in, jumps back
  --- @action magic
  --- @en Makes itself vanish under a black cloth, but its feet stick out. It pulls them up, the cloth drops, and nobody is there, until it looks in from outside the picture. | All; seldom
  --- @zh 用黑布把自己变没，两只脚却露在外面。把脚也收上去，布落下来，真的没人了，然后它从画面外面探进头来。 | 全部，较少
  --- @film partly
  any[#any + 1] = { name = "magic", dur = 9.4, weight = 0.5, rest = 7200,
    pose = function(a)
      if a < OVER then local s = sm(a, 0.5, 0.8); return { x = HOME, eye = a < 1.2 and blink(a) or "happy", sq = breathe(a), ar = -22 * s, al = -22 * sm(a, 1.5, 1.8), lx = a < 0.5 and 0 or 6 * (1 - sm(a, 1.2, 1.5)), mouth = a > 1.2 and "smile" or nil } end
      if a < GONE then return { x = HOME, eye = "shut", al = 8, ar = 8 } end
      if a < DROP then                                     -- only his feet can be seen: a proud little dance, a halt, and up they go
        return { x = HOME, eye = "none", al = 8, ar = 8, walk = a > 2.9 and a < 3.7 and a * 0.8 or nil, dx = a > OOPS and a < 4.45 and floor(a * 18) % 2 * 2 or 0, up = 18 * sm(a, 4.5, 4.65) }
      end
      if a < PEEK then return { x = -110, eye = "none" } end
      if a < HOP - 0.4 then
        local q = span(a, PEEK, PEEK + 0.35, HOP - 0.75, HOP - 0.45)
        return { x = lerp(-110, 56, q), u = 14, z = 9, lean = 8 * q, lx2 = -16, rx2 = -16, eye = a < 6.7 and "open" or a < 6.85 and "blink" or "happy", lx = 4, mouth = a > 6.85 and "smile" or nil }
      end
      if a < HOP then return { x = -110, eye = "none" } end
      local q = min(1, (a - HOP) / 0.7)
      return { x = lerp(-60, HOME, q), up = 44 * sin(q * 3.14159), eye = "happy", al = q < 1 and -26 or -20 * (1 - sm(a, 8.9, 9.2)), ar = q < 1 and -26 or -20 * (1 - sm(a, 8.9, 9.2)), sq = q == 1 and 10 * arc(a, HOP + 0.7, HOP + 1) + breathe(a) or 0, mouth = a < 9.1 and "smile" or nil }
    end,
    front = function(a, B)
      if a < 0.6 or a > HOP + 0.7 then burst(HOME, 60, a, HOP + 0.7, GOLD, 9); if a < 0.6 then return end end
      -- l, r, t, b: where the cloth hangs. Black inside, only its edge and two folds show.
      local l, r, t, b = 0, 0, 0, 0
      if a < OVER then                                     -- held up at his side, half of it over the sky
        local s, up = sm(a, 0.6, 0.9), sm(a, 1.5, OVER)
        l, r = lerp(B.R - 2, HOME - 66, up), lerp(B.R - 2 + 56 * s, HOME + 66, up); t = lerp(B.ar - 6, 14, up); b = t + lerp(62 * s, 16, up)
      elseif a < DROP then l, r, t, b = HOME - 66, HOME + 66, lerp(14, 38, sm(a, OVER, GONE)), lerp(30, TOP - 20, ((min(a, GONE) - OVER) / (GONE - OVER)) ^ 2)
      elseif a < HOP + 0.7 then local q = min(1, (a - DROP) / 0.4) ^ 2; l, r, t, b = HOME - 66 - 4 * q, HOME + 66 + 4 * q, lerp(38, TOP - 8, q), lerp(TOP - 20, TOP, q)
      else return end
      local flat, c = b - t < 12, a < GONE and C.SLATE or SOOT
      R(l, t, r - l, b - t, 0)
      R(l, t, r - l, 2, C.SLATE); R(l, t, 2, b - t, c); R(r - 2, t, 2, b - t, c)
      local n = max(1, floor((r - l) / 12 + 0.5)); local w = (r - l) / n
      for i = 0, n - 1 do                                  -- a wavy hem
        local d = flat and 0 or (i + floor(a * 4)) % 2 * 4
        R(l + i * w, b, w, d, 0); R(l + i * w, b + d - (flat and 2 or 0), w + 2, 2, C.SLATE)
      end
      if not flat then for i = 1, 3 do local x = l + (r - l) * i / 4 + (i - 2) * 4; R(x, t + (b - t) * 0.35, 2, (b - t) * 0.5, SOOT) end end
      if a > 1.4 and a < DROP and a < 3.4 then burst(HOME - 78, 60, a, GONE, GOLD, 7); burst(HOME + 78, 76, a, GONE + 0.15, WHITE, 6) end
      if a > OOPS and a < 4.5 then art(HUH, HOME + 74, 44 - floor(a * 6) % 2 * 2, 4, GOLD) end
      if a > PEEK + 0.2 and a < HOP - 0.6 then K.layer(9); palm(B.R + 8, B.al + 16, 14) end
    end }

  ------------------------------------------------------------ any: a wall that nobody can see
  -- He walks into it, feels his way along the glass like a mime, and leans on it where it ends. For what it is, see platform in skits_timed.lua.
  local WALL, BUMP, PAT, LEAN, FALL = 20, 1.7, 3.5, 6.1, 6.9      -- where it stands; he hits it, feels his way, leans on it, falls over
  local PATS = 7
  --- @action mime
  --- @en Walks into a wall that nobody can see, feels its way along the glass like a mime, leans on it, and falls over where it ends. Look closely at what lights up when it hits the wall. | All
  --- @zh 一头撞上看不见的墙，像演哑剧一样扶着玻璃摸过去，往墙上一靠，墙没了，摔一跤。撞墙的那一下，留意亮起来的是什么。 | 全部
  --- @film partly
  any[#any + 1] = { name = "mime", dur = 9.3, nosky = true,
    pose = function(a)
      local P = { eye = blink(a), sq = breathe(a) }
      if a < BUMP then P.x = lerp(HOME, WALL + 60, a < 0.2 and 0 or (a - 0.2) / (BUMP - 0.2)); P.walk, P.turn, P.lx, P.eye, P.sq = a > 0.2 and a * 1.2 or nil, -0.2 * sm(a, 0.1, 0.3), -4, "happy", 0
      elseif a < 3 then
        local q = a - BUMP
        P.x = WALL + 60 + 22 * sm(a, BUMP, BUMP + 0.3); P.up = 14 * arc(a, BUMP, BUMP + 0.35); P.lean = 14 * (1 - sm(a, BUMP + 0.3, BUMP + 0.7)); P.duck = 14 * sm(a, BUMP + 0.3, BUMP + 0.5) * (1 - sm(a, 2.75, 3))
        P.eye = q < 0.15 and "x" or "dizzy"; P.t = a; P.sq = 8 * arc(a, BUMP, BUMP + 0.2)
      elseif a < PAT then P.x = lerp(WALL + 82, WALL + 62, sm(a, 3, 3.2)); P.lx, P.eye, P.al, P.lx2 = -8, "wide", -4, 4 * arc(a, 3.2, 3.45)
      elseif a < LEAN then                                 -- one hand after the other
        local n = (a - PAT) / (LEAN - PAT) * PATS
        P.x = lerp(WALL + 62, 204, (floor(n) + sm(n % 1, 0.4, 1)) / PATS); P.walk = n % 1 > 0.4 and a or nil
        P.lx2, P.rx2 = -16, -16; P.lx, P.ly = floor(n) % 2 == 0 and -4 or 6, -2; P.eye = a > 5.4 and "open" or blink(a)
      elseif a < FALL then local q = sm(a, LEAN, LEAN + 0.25); P.x = 204 + 4 * q; P.lean = 18 * q; P.eye, P.mouth, P.rx2, P.ar, P.al = a > 6.7 and "wide" or "happy", a < 6.7 and "smile" or "o", 4, -6, 10
      elseif a < 8.3 then                                  -- nothing there
        local q = sm(a, FALL, FALL + 0.25)
        P.x = lerp(208, 226, q); P.rot = q > 0.5 and 1 or 0; P.lean = q <= 0.5 and 20 or nil; P.eye = a < 7.2 and "x" or a < 7.8 and "half" or "blink"; P.sq = 0
      else P.x = lerp(226, HOME, sm(a, 8.3, 8.7)); P.up = 26 * arc(a, 8.3, 8.7); P.eye = a < 8.9 and "happy" or "open"; P.sq = 8 * arc(a, 8.7, 8.9) end
      return P
    end,
    back = function(a) if a > BUMP and a < BUMP + 1.1 and (a < BUMP + 0.8 or floor(a * 12) % 2 == 0) then platform(4, 22, 4, a < BUMP + 0.5 and C.SLATE or SOOT) end end,
    front = function(a, B)
      burst(WALL, B.top + 28, a, BUMP, WHITE, 8)
      if a > BUMP + 0.4 and a < 2.9 then for k = 0, 2 do local g = a * 5 + k * 2.1; R(B.cx + cos(g) * 40 - 3, B.top - 12 + sin(g) * 6, 6, 6, k == 0 and WHITE or GOLD) end end
      if a >= PAT and a < LEAN + 0.6 then                  -- where he has touched the glass it mists over for a moment
        local n = (a - PAT) / (LEAN - PAT) * PATS
        K.layer(9)
        for i = 0, min(PATS - 1, floor(n)) do
          local old = n - i
          local x, y = lerp(WALL + 62, 204, i / PATS) + (i % 2 == 0 and -54 or 38), i % 2 == 0 and 60 or 88
          if old < 5.5 and x + 20 < B.L then K.fog(x, y, 16, 14, 2, old > 3.5); for k = 0, 2 do K.fog(x + k * 6, y - 6, 4, 6, 2, old > 3.5) end end
        end
        K.layer(4)
        if a < LEAN then
          local i, lift = floor(n), arc(n % 1, 0.4, 1)
          local s = i % 2 == 0 and -1 or 1                 -- the left hand high, the right one low; while one rests the other moves on
          palm(B.cx + 46 * s, s < 0 and 66 or 94, 8); palm(B.cx - 46 * s, (s < 0 and 94 or 66) - 8 * lift, 8)
        end
      end
      burst(256, TOP - 12, a, FALL + 0.2, SOFT, 7)
      if a > 7.2 and a < 8.2 then art(HUH, 168, 64 - floor(a * 3) % 2 * 2, 4, GOLD) end
    end }

  return any
end
