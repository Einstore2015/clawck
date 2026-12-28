-- Stories for one kind of sky: weather[kind] = { story, ... }. What a story is made of: skits.lua
return function(K, props)
  local R, art, shape, C, TOP, HOME = K.R, K.art, K.shape, K.C, K.TOP, K.HOME
  local floor, sin, max, min = math.floor, math.sin, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.track, kit.blink_story, kit.breathe
  local line, disc, burst, above, zzz, sweat, mouth, bang, bug = props.line, props.disc, props.burst, props.above, props.zzz, props.sweat, props.mouth, props.bang, props.bug
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, STEEL, SLATE, BLUE, PINK, WOOD, BEAM, SOOT =
    C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.WOOD, C.BEAM, C.SOOT
  local weather = {}

  ------------------------------------------------------------ props
  local function path(q, p)                                                                                -- smooth curve through points
    local n = #p - 1
    local i = min(n - 1, floor(q * n)); local u = q * n - i
    local a, b, c, d = p[max(1, i)], p[i + 1], p[i + 2], p[min(n + 1, i + 3)]
    local function at(k) return 0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u * u * u) end
    return at(1), at(2)
  end
  local function beanie(x, y) R(x - 20, y - 8, 40, 8, WHITE); R(x - 16, y - 18, 32, 10, BLUE); R(x - 10, y - 24, 20, 6, BLUE); R(x - 5, y - 32, 10, 8, WHITE) end

  ------------------------------------------------------------ clear: follow the warm patch of sun
  local SPOT, NAP = { 0, 206, 0.7, 206, 1.9, 118, 4.9, 118, 5.7, 206 }, { 1.3, HOME, 2.7, 118, 6.2, 118, 7.3, 206 }
  weather.clear = { { name = "sunspot", dur = 9,
    back = function(a)
      local x, s = track(a, SPOT), span(a, 0, 0.4, 8.5, 9)
      for k = 0, 6 do local w = lerp(40, 128, k / 6) * s; R(lerp(72, x, k / 6) - w / 2, 76 + k * 8, w, 8, BEAM) end
      R(x - 62 * s, TOP - 4, 124 * s, 4, GOLD)
    end,
    pose = function(a)
      local x, go = track(a, NAP)
      local lie = span(a, 2.8, 3.2, 5.8, 6.1) + sm(a, 7.4, 7.8)
      local P = { x = x, walk = go and a or nil, duck = lie * 16, sq = breathe(a) * (1 + lie), al = lie * 12, ar = lie * 12, eye = blink(a), lx = a < 2.8 and -6 or 0, ly = a < 1.3 and 4 or 0 }
      if a > 3.1 and a < 5.4 or a > 7.8 then P.eye = "shut" elseif a >= 5.4 and a < 6.2 then P.eye = "half"; P.lx = 4; P.dx = floor(a * 18) % 2 * 2 end
      if a > 6.2 and a < 7.3 then P.lx = 6 end
      return P
    end,
    front = function(a, B) if a > 3.3 and a < 5.4 or a > 7.9 then zzz(a, B) end end } }

  ------------------------------------------------------------ partly: the paper plane comes back
  local GLIDE = { { 140, 84 }, { 84, 78 }, { 38, 62 }, { 46, 32 }, { 120, 24 }, { 214, 28 }, { 278, 38 }, { 290, 68 }, { 262, 88 } }
  local PL, PR = shape("0000011 0011110 1111100 0012200 0001000"), shape("1100000 0111100 0011111 0022100 0001000")
  weather.partly = { { name = "plane", dur = 7,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a) }
      if a < 1.1 then P.al = lerp(0, -20, sm(a, 0.3, 0.8)); P.lx2 = 4; P.lx = -4
      elseif a < 3.5 then
        local x = path((a - 1.1) / 2.4, GLIDE)
        P.al = a < 1.5 and 12 or 4; P.lx2 = a < 1.4 and 10 or 0; P.lx = max(-8, min(8, (x - HOME) / 14)); P.ly = -6
        if a > 3 then P.eye = "wide"; P.lx = 4; P.ly = 0 end
      elseif a < 4.3 then P.eye = "x"; P.lean = -14 * (1 - sm(a, 3.5, 4.2)); P.dx = -6 * (1 - sm(a, 3.5, 4)); P.al, P.ar = 8, 8
      elseif a < 5.4 then P.eye = "half"; P.lx, P.ly = 8, 4
      else P.eye = "happy"; P.al, P.ar = -10, -10; P.up = arc(a, 5.4, 5.8) * 8 end
      return P
    end,
    front = function(a, B)
      if a < 1.1 then art(PL, B.x - 36, B.al - 22, 6, CYAN, BLUE)
      elseif a < 3.5 then
        local q = (a - 1.1) / 2.4
        local x, y = path(q, GLIDE); local n = path(min(1, q + 0.03), GLIDE)
        for k = 1, 3 do if q > k * 0.05 then local u, v = path(q - k * 0.05, GLIDE); R(u, v + 6, 4, 2, SLATE) end end
        art(n < x and PL or PR, x - 21, y - 14, 6, CYAN, BLUE)
      else
        local q = min(1, (a - 3.5) / 0.4)
        art(PL, lerp(250, 262, q), lerp(78, TOP - 26, q * q), 6, CYAN, BLUE)
      end
      burst(258, 84, a, 3.5, GOLD, 7)
    end } }

  ------------------------------------------------------------ cloudy: nods off and nearly falls off the clock
  weather.cloudy = { { name = "doze", dur = 7.2,
    pose = function(a)
      if a < 3.5 then
        local d = sm(a, 1.7, 3.4)
        return { x = HOME + d * 24, lean = d * 20, eye = a < 0.7 and "open" or a < 1.5 and "half" or "shut", sq = 2 + (sin(a * 3) > 0 and 4 or 0), al = 10, ar = 10 - d * 8, ly = 4 * sm(a, 0.6, 1.5), y = d * 6 }
      elseif a < 4.5 then
        local q = sm(a, 3.6, 4.4)
        return { x = lerp(HOME + 24, 204, q), lean = 20 * (1 - q), up = arc(a, 3.55, 4.4) * 40, eye = "wide", al = -16 + floor(a * 16) % 2 * 14, ar = -2 - floor(a * 16) % 2 * 14, walk = a * 2, y = 0 }
      end
      return { x = 204, eye = a < 5 and "wide" or a < 6.4 and blink(a) or "happy", lx = a < 5 and 0 or a < 5.6 and -8 or a < 6.4 and 8 or 0, sq = a < 4.7 and 8 or breathe(a), ar = a > 6.4 and -22 + floor(a * 9) % 2 * 4 or 0 }
    end,
    front = function(a, B)
      if a > 1.5 and a < 3.4 then zzz(a, B) end
      if a > 3.5 and a < 4 then bang(B.cx, B.top - 6, GOLD) end
      if a > 4.5 and a < 6.4 then sweat(B, a) end
    end } }

  ------------------------------------------------------------ fog: somebody else has a torch too
  local function beam(x, y, dir, n, slope, grow) for i = 0, n do local h, m = 6 + i * grow, y + i * slope; above(x + dir * i * 8 - 4, m - h / 2, 8, h, BEAM) end end
  weather.fog = { { name = "torch", dur = 8.2,
    back = function(a)
      if a > 0.6 and a < 4.8 then beam(136, 98, -1, 13, a < 2.6 and sin(a * 2.6) * 3 or 1.4, 3) end
      if a > 5.2 and a < 7.4 then beam(106, 112, 1, 11, -2, 3.4) end
    end,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), al = 2, lx2 = 2, lx = -6, sq = breathe(a) }
      if a < 2.6 then P.ly = sin(a * 2.6) * 4; P.al = sin(a * 2.6) * 4 end
      if a > 4.6 and a < 5.2 then P.lx = 0; P.eye = "half" end
      if a > 3 and a < 4.2 then P.eye = "wide"; P.up = arc(a, 3.05, 3.5) * 24; P.ar = -20 end
      if a > 5.2 and a < 7.4 then P.eye = a > 5.6 and "x" or "wide"; P.lean = 8; P.lx = 0; P.ar = 4 end
      if a >= 7.4 then P.eye = "half" end
      return P
    end,
    front = function(a, B)
      R(B.x - 14, B.al + 2, 20, 10, STEEL); R(B.x - 18, B.al, 6, 14, a > 0.6 and a < 4.8 and GOLD or SLATE)
      if a > 2.6 then
        local x = a > 7.4 and lerp(76, -30, sm(a, 7.4, 8.2)) or 76
        bug(x, TOP - arc(a, 3.05, 3.4) * 18, a > 7.4 and -1 or 1, a, a > 7.4)
        if a > 4.9 and a < 7.4 then R(94, TOP - 24, 10, 6, STEEL); R(102, TOP - 26, 4, 10, a > 5.2 and GOLD or SLATE) end
      end
      if a > 3.05 and a < 3.9 then bang(76, TOP - 42, GOLD); bang(B.cx, B.top - 4, GOLD) end
    end } }

  ------------------------------------------------------------ drizzle: catching drops with an open mouth
  local CATCH = { 1.1, HOME, 1.9, 184, 2.4, 184, 2.9, 202 }
  local function drop(x, y) R(x - 2, y - 14, 4, 6, CYAN); R(x - 4, y - 8, 8, 8, CYAN); R(x - 4, y - 6, 2, 4, WHITE) end
  weather.drizzle = { { name = "catch", dur = 7.6,
    pose = function(a)
      local x, go = track(a, CATCH)
      local P = { x = x, walk = go and a * 1.6 or nil, eye = "open", ly = -6, lx = a < 2.4 and -6 or 0, sq = breathe(a), al = 6, ar = 6 }
      if a > 2 and a < 2.5 then P.eye = "half"; P.ly = 4 end
      if a > 3.8 and a < 4.8 then P.eye = "happy"; P.ly = 0; P.up = arc(a, 3.9, 4.3) * 12; P.al, P.ar = -14, -14 end
      if a > 5.7 and a < 6.8 then P.eye = "x"; P.ly = 0; P.dx = floor(a * 20) % 2 * 6 - 3; P.al, P.ar = -16, 10; P.lx2 = -10 end
      if a >= 6.8 then P.eye = "half"; P.ly = 0 end
      return P
    end,
    front = function(a, B)
      if a > 0.5 and a < 2 or a > 2.6 and a < 3.8 or a > 4.8 and a < 5.7 then mouth(B, 20, 14) elseif a > 3.8 and a < 4.8 then mouth(B, 12, 4) end
      if a > 1.2 and a < 2 then drop(112, lerp(24, TOP, ((a - 1.2) / 0.8) ^ 2)) end
      if a > 3 and a < 3.8 then drop(B.cx, lerp(20, B.ey + 32, ((a - 3) / 0.8) ^ 2)) end
      if a > 5 and a < 5.7 then drop(B.ex + 36, lerp(20, B.ey + 6, ((a - 5) / 0.7) ^ 2)) end
      burst(112, TOP - 4, a, 2, CYAN, 5); burst(B.ex + 36, B.ey + 6, a, 5.7, CYAN, 7)
    end } }

  ------------------------------------------------------------ rain: all aboard, briefly
  local SAIL = { 0.5, -80, 2.9, 128, 3.7, 128, 5.2, 176 }
  weather.rain = { { name = "boat", dur = 8,
    back = function(a) local s = sm(a, 5.2, 6.2) * 44; local x = track(a, SAIL); for i = 0, 5 do above(x - 6 - i * 5, 62 + i * 8 + s, 12 + i * 10, 8, SOFT) end end,
    pose = function(a)
      local bx, go = track(a, SAIL)
      local wet = sm(a, 5.3, 6.2)
      if a < 3 then return { x = HOME, eye = blink(a), lx = -8, ly = 2, sq = breathe(a), al = a > 1.6 and -18 + floor(a * 8) % 2 * 6 or 0 } end
      if a < 3.6 then local q = (a - 3) / 0.6; return { x = lerp(HOME, 128, q), up = 12 * q + 44 * sin(q * 3.14159), eye = "happy", al = -20, ar = -20 } end
      local P = { x = bx, up = 12 * (1 - wet), eye = a < 5.2 and "happy" or a < 6.2 and "wide" or "half", al = go and a < 5.2 and -14 or 4, ar = go and a < 5.2 and -14 or 4, duck = wet * 14, ly = a > 6.2 and 0 or 0 }
      if a > 6.2 then P.al, P.ar = 14, 14 end
      return P
    end,
    front = function(a, B, _, t)
      local x, s = track(a, SAIL), sm(a, 5.2, 6.2) * 44 + (sin(a * 3) > 0 and 2 or 0)
      for i = 0, 3 do above(x - 74 + i * 8, 102 + i * 8 + s, 148 - i * 16, 8, i == 0 and WHITE or i < 3 and SOFT or STEEL) end
      local h = 8 * span(a, 0, 0.8, 7.5, 8)
      for i = 0, 16 do local w = sin(t * 3 + i * 0.9) > 0 and 2 or 0; above(24 + i * 16, TOP - h - w, 16, h + w, BLUE); if h > 4 then above(24 + i * 16, TOP - h - w, 16, 2, CYAN) end end
      if a > 5.4 and a < 7 then for k = 0, 3 do local p = (a * 1.3 + k * 0.27) % 1; R(x - 50 + k * 32, TOP - 8 - p * 26, 6, 6, CYAN) end end
    end } }

  ------------------------------------------------------------ storm: lightning smudges the clock
  local WIPE = { 2.3, HOME, 3.2, 190, 6.8, 190 }
  weather.storm = { { name = "zap", dur = 7.6,
    back = function(a)
      if a > 0.9 and a < 1.3 and floor(a * 20) % 3 ~= 0 then for _, q in ipairs({ { 122, 56, 14, 18 }, { 114, 72, 14, 14 }, { 106, 84, 30, 8 }, { 118, 92, 14, 14 }, { 110, 104, 14, 14 }, { 116, 116, 8, 16 } }) do R(q[1], q[2], q[3], q[4], GOLD) end end
      if a > 1 then K.cells(2, 0, 40 * (1 - sm(a, 3.5, 6)), 0, 30, SOOT) end
    end,
    pose = function(a)
      if a < 0.9 then return { x = HOME, eye = blink(a), lx = -6, ly = -4, sq = breathe(a) } end
      if a < 1.6 then return { x = HOME, up = arc(a, 0.95, 1.5) * 34, eye = "wide", al = -24, ar = -24 } end
      if a < 2.3 then return { x = HOME, eye = "wide", lx = -8, ly = 4, dx = floor(a * 18) % 2 * 2, sq = 4 } end
      if a < 3.3 then local x, go = track(a, WIPE); return { x = x, walk = go and a or nil, eye = "open", lx = -8, ly = 6 } end
      if a < 6.1 then return { x = 190, duck = 16, sq = 4, al = 18, lx2 = 14 + sin(a * 11) * 10, ar = 8, eye = "open", lx = -8, ly = 6 } end
      return { x = 190, eye = "happy", up = arc(a, 6.2, 6.6) * 14, al = -18, ar = -18 }
    end,
    front = function(a, B)
      if a > 1.2 and a < 4 then for k = 0, 2 do local p = (a * 0.7 + k / 3) % 1; local z = p < 0.5 and 10 or 6; R(112 + k * 10 + sin(p * 6 + k) * 4, TOP - 8 - p * 40, z, z, SLATE) end end
      if a > 3.3 and a < 6.1 then R(B.x - 32 - sin(a * 11) * 10, B.al + 4, 20, 14, MINT); R(B.x - 32 - sin(a * 11) * 10, B.al + 4, 20, 4, WHITE) end
      burst(124, TOP - 6, a, 1, GOLD, 8); burst(124, TOP + 8, a, 6.1, WHITE, 6); burst(112, TOP + 24, a, 6.4, WHITE, 5)
    end } }

  ------------------------------------------------------------ snow: the snowman's hat changes heads
  local function ball(x, y, w, h) if w > 6 and h > 6 then R(x - w / 2 - 2, y - h + 4, w + 4, h - 4, 0); R(x - w / 2, y - h + 4, w, h - 8, WHITE); R(x - w / 2 + 4, y - h, w - 8, h, WHITE); R(x - w / 2 + 4, y - 4, w - 8, 4, SOFT); R(x + w / 2 - 4, y - h / 2, 4, h / 2 - 4, SOFT) end end
  local BUILD, HAT = { 0.3, HOME, 1, 180 }, { { 96, 72 }, { 56, 50 }, { 96, 44 }, { 150, 44 }, { 180, 60 } }
  weather.snow = { { name = "snowman", dur = 8.4, nosky = true,
    pose = function(a)
      local x, go = track(a, BUILD)
      local P = { x = x, walk = go and a or nil, eye = blink(a), lx = -8, ly = 4, sq = breathe(a) }
      if a > 1 and a < 3.4 then P.duck = a < 2.3 and 10 or 0; P.al = (a < 2.3 and 14 or -2) + floor(a * 9) % 2 * 6; P.lx2 = 8 end
      if a >= 3.4 and a < 4 then P.al = -18; P.lx2 = 6 end
      if a >= 4 and a < 4.7 then P.eye = "happy"; P.lx = 0; P.al, P.ar = -10, -10 end
      if a >= 4.7 and a < 6.1 then P.eye = "wide"; P.ly = -6; P.lx = lerp(-8, 0, sm(a, 5, 6)); P.lean = -8 end
      if a >= 6.1 then P.eye = a < 6.6 and "blink" or "happy"; P.lx = 0; P.ly = 0; P.sq = a < 6.4 and 8 or 2; P.up = arc(a, 6.9, 7.3) * 10; P.al, P.ar = a > 6.8 and -14 or 4, a > 6.8 and -14 or 4 end
      return P
    end,
    front = function(a, B)
      local s = 1 - sm(a, 7.9, 8.4)
      local y = TOP - 4
      ball(96, y, 52 * sm(a, 1, 2.2) * s, 36 * sm(a, 1, 2.2) * s); ball(96, y - 32 * s, 36 * sm(a, 2.4, 3.1) * s, 28 * sm(a, 2.4, 3.1) * s)
      if a > 3.2 and a < 8 then
        local up = a > 4.8 and a < 6.6
        R(86, y - 52, 4, up and 8 or 4, 0); R(102, y - 52, 4, up and 8 or 4, 0); R(94, y - 46, 14, 4, AMBER)
        if a > 4.8 then R(94, y - 40, 6, up and 6 or 2, 0) end
        R(66, y - 28, 8, 2, WOOD); R(118, y - 28, 8, 2, WOOD)
      end
      if a > 3.6 and a < 4.7 then beanie(96, 72)
      elseif a >= 4.7 and a < 6.1 then beanie(path((a - 4.7) / 1.4, HAT)) elseif a >= 6.1 then beanie(B.cx, B.top + 4) end
      if a > 4.5 and a < 5.9 then for i = 1, 6 do R(20 + ((a - 4.5) * 260 + i * 47) % 270, 24 + i * 16, 34, 2, SOFT) end end
    end } }

  ------------------------------------------------------------ wind: the kite flies him
  local function kite(x, y, a) for i = 0, 4 do local w = 8 + i * 8; R(x - w / 2, y - 24 + i * 6, w / 2, 6, RED); R(x, y - 24 + i * 6, w / 2, 6, GOLD) end; for i = 0, 3 do local w = 32 - i * 8; R(x - w / 2, y + 6 + i * 6, w / 2, 6, GOLD); R(x, y + 6 + i * 6, w / 2, 6, RED) end
    for i = 1, 4 do R(x + 4 + i * 5 + sin(a * 8 + i) * 3, y + 26 + i * 7, 6, 4, i % 2 == 0 and CYAN or PINK) end end
  weather.wind = { { name = "kite", dur = 8.4,
    pose = function(a)
      if a < 2.6 then return { x = HOME, lean = -6 - sin(a * 3) * 4, al = -20, lx2 = 2, lx = -6, ly = -6, eye = a > 0.8 and a < 2 and "happy" or "open", dx = floor(a * 14) % 2 * 2 } end
      if a < 5.6 then local q = sm(a, 2.6, 3.8); return { x = HOME - q * 28, lean = -14, up = q * 30 + sin(a * 7) * 5 * q, al = -26, ar = 10 + floor(a * 12) % 2 * 8, lx2 = 6, eye = a > 3 and "wide" or "open", lx = -4, ly = q > 0.6 and 4 or -6, walk = a * 2 } end
      if a < 5.9 then return { x = HOME - 28, up = 30 * (1 - ((a - 5.6) / 0.3) ^ 2), eye = "wide", al = -26, ar = -26 } end
      if a < 6.7 then return { x = HOME - 28, duck = 16, sq = 10, eye = "x", al = 10, ar = 10, lx2 = 6, rx2 = 6 } end
      return { x = HOME - 28, eye = "open", lx = -8, ly = -6, al = -24 + floor(a * 8) % 2 * 8, sq = breathe(a) }
    end,
    front = function(a, B)
      local x, y = 72 + sin(a * 2.2) * 10, 52 + sin(a * 3.1) * 8
      if a > 5.6 then local q = a - 5.6; x, y = 68 - q * 26, 48 - q * 34 + sin(a * 6) * 4 end
      if a < 5.6 then line(B.x + 4, B.al + 2, x, y + 4, SOFT) elseif a < 6.4 then line(B.x + 4, B.al + 2, B.x - 26, B.al + 14, SOFT) end
      if y > -40 then kite(x, y, a) end
      burst(110, 70, a, 5.6, WHITE, 6)
    end } }

  ------------------------------------------------------------ hot: one bite of ice lolly
  weather.hot = { { name = "lolly", dur = 8,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a), al = -4, lx = -4 }
      if a > 1 and a < 1.7 then P.eye = "blink"; P.lean = -6; P.lx = 0 elseif a >= 1.7 and a < 2.7 then P.eye = "happy"; P.lx = 0
      elseif a >= 2.7 and a < 3.1 then P.lean = -6 elseif a >= 3.1 and a < 4.6 then P.eye = "wide"; P.lx = -8; P.ly = a > 3.4 and 6 or 0
      elseif a >= 4.6 then local q = sm(a, 4.8, 6); P.eye = "half"; P.lx = a < 6 and -6 or 0; P.duck = q * 14; P.sq = q * 10; P.al = -4 + q * 8; P.ar = q * 12 end
      return P
    end,
    front = function(a, B)
      local near = max(arc(a, 1, 1.7), arc(a, 2.6, 3.3))
      local x, y = B.x + 2 + near * 18, B.al - 6
      R(x + 4, y - 8, 4, 18, WOOD)
      local bit = a > 1.4
      local function ice(ix, iy) if not bit then R(ix - 4, iy - 40, 20, 8, PINK) else R(ix + (4 - 8), iy - 38, 8, 6, PINK) end; R(ix - 6, iy - 32, 24, 14, PINK); R(ix - 6, iy - 18, 24, 12, CYAN); R(ix - 4, iy - 32, 4, 20, WHITE) end
      if a < 3.1 then ice(x, y); local p = a * 0.8 % 1; R(x + 2, y - 4 + p * 24, 4, 4, CYAN)
      elseif a < 3.5 then ice(B.x + 2, lerp(y, TOP + 6, ((a - 3.1) / 0.4) ^ 2))
      else
        local q = sm(a, 3.5, 5)
        R(B.x - 12 - q * 14, TOP - 4, 40 + q * 28, 4, PINK); R(B.x - 6 - q * 6, TOP - 8 + q * 4, 28 + q * 12, 6, CYAN)
        for i, w in ipairs({ 6, 26, 40 }) do R(B.x - 24 + w, TOP, 6, 16 * q * (i == 2 and 1 or 0.6), PINK) end
      end
      burst(B.x + 6, TOP - 6, a, 3.5, PINK, 7)
      if a > 5.2 then for k = 0, 1 do local p = (a * 0.8 + k * 0.5) % 1; R(B.ex + (k == 0 and 34 or 82), B.ey + 18 + p * 14, 4, 6, CYAN) end end
    end } }

  ------------------------------------------------------------ night: stop chasing and it comes to you
  local FLY = { { 60, 90 }, { 130, 60 }, { 150, 100 }, { 100, 50 }, { 150, 40 }, { 110, 80 }, { 80, 50 }, { 150, 30 }, { 194, 52 } }
  weather.night = { { name = "firefly", dur = 9,
    pose = function(a)
      if a < 4.6 then
        local x = path(a / 6.2, FLY)
        local j = max(arc(a, 1.2, 1.8), arc(a, 2.9, 3.6))
        return { x = lerp(HOME, 190, sm(a, 0.6, 1.2)), walk = a > 0.6 and a < 1.2 and a or nil, up = j * 36, al = j > 0 and -26 or 0, lx2 = j * 12, lx = max(-8, min(4, (x - 190) / 10)), ly = -4, eye = blink(a), sq = j == 0 and breathe(a) or 0 }
      end
      local d = sm(a, 4.6, 5)
      return { x = 190, duck = d * 16, sq = breathe(a) + 2, al = 10, ar = 10, eye = a < 6.2 and (a < 5.6 and "half" or "open") or a < 6.9 and "open" or a < 8.4 and "happy" or "shut", ly = a > 6.2 and -6 or 0, lx = a < 6.2 and 4 or 0 }
    end,
    front = function(a, B)
      local x, y
      if a < 6.2 then x, y = path(a / 6.2, FLY) else x, y = B.cx, B.top - 6 end
      local on = a > 6.2 or sin(a * 7) > -0.4
      if on then disc(x, y, a > 6.2 and 16 or 12, BEAM); R(x - 6, y - 6, 12, 12, AMBER) end
      R(x - 4, y - 4, 8, 8, on and GOLD or SLATE); R(x - 6, y - 8 - floor(a * 16) % 2 * 2, 4, 4, SOFT); R(x + 2, y - 8 - floor(a * 16) % 2 * 2, 4, 4, SOFT)
    end } }

  return weather
end
