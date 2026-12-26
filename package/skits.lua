-- Little idle stories: a calm setup, an action, a reaction, then back.
-- weather[kind] belong to one kind of sky; any[] play under every sky with a plain Clawd
-- (no scarf, umbrella or snow), so each needs drawing only once.
-- A skit: { name, dur, pose = f(a, t), back = f(a, t), front = f(a, B, P, t), behind = true, nosky = true, weight, rest }
--   a: seconds since it started, B: where Clawd's parts ended up
--   behind: the digits hide him, over = f(a): drawn on top of them; nosky: sun and clouds move up out of the way
--   dots = f(a): { { x, y, dark }, ... } to draw instead of the colon while he borrows one, nil: the usual colon
--   digits = f(a): two tables by digit, how far it sinks and whether it is golden
--   weight, rest, when: how often it comes up and what it needs, see director.lua (optional)
-- timed[] is a second list: the clock starts them, at = f(now), see director.lua. asleep: from this second on he sleeps, so the night can take over
--   A stay goes on for minutes: first, stay, parts, last, again are skits of their own. hops = true: he hops as the minute turns
return function(K)
  local R, art, shape, sparks, C = K.R, K.art, K.shape, K.seed, K.C
  local TOP, HOME = K.TOP, K.HOME
  local floor, sin, cos, exp, abs, max, min = math.floor, math.sin, math.cos, math.exp, math.abs, math.max, math.min
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, WINE, STEEL, SLATE, BLUE, PINK, SKIN, DEEP, LITE, VIOLET, LEAF, WOOD, BEAM, SOOT =
    C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.WINE, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.SKIN, C.DEEP, C.LITE, C.VIOLET, C.LEAF, C.WOOD, C.BEAM, C.SOOT

  ------------------------------------------------------------ timing
  local function lerp(a, b, q) return a + (b - a) * q end
  local function sm(a, s, e) local q = max(0, min(1, (a - s) / (e - s))); return q * q * (3 - 2 * q) end      -- 0..1, soft ends
  local function span(a, s, i, o, e) return sm(a, s, i) * (1 - sm(a, o, e)) end                              -- up, hold, down
  local function arc(a, s, e) return a > s and a < e and sin((a - s) / (e - s) * 3.14159) or 0 end           -- one hop
  local function track(a, k)                                                                               -- { time, x, time, x, ... } -> x, moving
    if a <= k[1] then return k[2], false end
    for i = 1, #k - 3, 2 do if a < k[i + 2] then return lerp(k[i + 1], k[i + 3], sm(a, k[i], k[i + 2])), k[i + 1] ~= k[i + 3] end end
    return k[#k], false
  end
  local function path(q, p)                                                                                -- smooth curve through points
    local n = #p - 1
    local i = min(n - 1, floor(q * n)); local u = q * n - i
    local a, b, c, d = p[max(1, i)], p[i + 1], p[i + 2], p[min(n + 1, i + 3)]
    local function at(k) return 0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u * u * u) end
    return at(1), at(2)
  end
  local function blink(a) return a % 2.7 > 2.55 and "blink" or "open" end
  local function breathe(a) return sin(a * 2.6) > 0.2 and 2 or 0 end

  ------------------------------------------------------------ props
  local function line(x1, y1, x2, y2, c, w)
    local n = max(1, floor(max(abs(x2 - x1), abs(y2 - y1)) / 4))
    for i = 0, n do R(lerp(x1, x2, i / n), lerp(y1, y2, i / n), w or 2, w or 2, c) end
  end
  local function disc(x, y, r, c) for k = -r, r - 4, 4 do local w = (r * r - (k + 2) * (k + 2)) ^ 0.5; R(x - w, y + k, w * 2, 4, c) end end
  local function burst(x, y, a, s, c, n)                                                                     -- short ring of sparks
    local q = (a - s) / 0.45
    if q > 0 and q < 1 then for i = 1, n or 6 do local g = i * 6.283 / (n or 6); R(x + cos(g) * (8 + q * 22), y + sin(g) * (8 + q * 18), q < 0.6 and 6 or 4, q < 0.6 and 6 or 4, c) end end
  end
  local function above(x, y, w, h, c) if y < TOP then R(x, y, w, min(h, TOP - y), c) end end                -- cut off by the digits
  local function note(x, y, c, two) R(x, y + 14, 8, 6, c); R(x + 6, y, 4, 16, c); R(x + 6, y, 10, 4, c); if two then R(x + 14, y, 4, 12, c); R(x + 8, y + 12, 8, 6, c) end end
  local function spring(q, n) return q > 0 and n * exp(-q * 5) * cos(q * 16) or 0 end                        -- a digit that has been hit
  local ZED = shape("1111 0010 0100 1111")
  local function zzz(a, B) for k = 0, 2 do local p = (a * 0.4 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 6 - p * 50, B.top - 6 - p * 40, p < 0.4 and 2 or 4, SOFT) end end end
  local function sweat(B, a) local p = a * 1.6 % 1; R(B.R - 8, B.top + 4 + p * 16, 4, 8, CYAN) end
  local function mouth(B, w, h) R(B.cx - w / 2, B.ey + 22, w, h, 0); if h > 6 then R(B.cx - w / 2 + 2, B.ey + 18 + h, w - 4, 4, PINK) end end
  local function bang(x, y, c) R(x - 2, y - 18, 6, 12, c); R(x - 2, y - 4, 6, 4, c) end
  local function bug(x, y, dir, a, run)
    x = floor(x)
    for i = 0, 2 do R(x - 12 + i * 10, y - 4 - (run and (floor(a * 14) + i) % 2 * 2 or 0), 4, 4, SOFT) end
    R(x - 16, y - 18, 32, 14, VIOLET); R(x - 10, y - 24, 20, 6, VIOLET); R(x - 10, y - 24, 20, 2, SOFT)
    R(x + dir * 9 - 4, y - 18, 8, 8, WHITE); R(x + dir * 11 - 2, y - 16, 4, 4, 0)
    R(x + dir * 12 - 1, y - 30, 2, 10, SOFT); R(x + dir * 14 - 2, y - 32, 4, 4, SOFT)
  end
  local function beanie(x, y) R(x - 20, y - 8, 40, 8, WHITE); R(x - 16, y - 18, 32, 10, BLUE); R(x - 10, y - 24, 20, 6, BLUE); R(x - 5, y - 32, 10, 8, WHITE) end

  local weather, any, timed = {}, {}, {}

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

  ------------------------------------------------------------ any: a lift from the robot vacuum
  local VAC = { 0.4, -50, 2.4, 128, 2.9, HOME, 3.4, HOME, 5.2, 104, 5.5, 104, 7.1, HOME, 7.4, HOME, 8.6, 380 }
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
  local HUH = shape("0110 1001 0010 0100 0000 0100")
  local SNEAK = { 1.9, HOME, 3, 128, 4.3, 128, 5.4, HOME }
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
  timed[#timed + 1] = { name = "wakeup", dur = 9.2, at = function(now) return now.hour == 7 and now.min == 0 and now.sec < 2 end,
    back = function(a) if a >= HAND and a < 5.4 then local q = sm(a, 4.95, 5.35); K.nightcap(lerp(HOME - 124, HOME - 44, q), 100 - 8 * arc(a, HAND, 5) + 6 * q, 0) end end,
    pose = function(a, t)
      if a < 1.2 then return K.sleep.pose(t) end
      local lie = 1 - sm(a, 2.9, 3.3)
      local P = { x = HOME, eye = "half", sq = breathe(a * 0.7), duck = 16 * lie, al = 14 * lie, ar = 14 * lie }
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

  ------------------------------------------------------------ stays: he settles in for a while, see director.lua
  -- Every part begins and ends in the pose of its stay, which goes by the common time t, so that they join up.
  -- Names of parts for a preview: lunch.tea, bedtime.sheep

  ------------------------------------------------------------ stay: lunch, three rice balls in twenty minutes
  local RICE = { shape("00011000 00111100 00111100 01111110 01122110 11222211 11222211"),
    shape("00011000 00110000 00110000 01110000 01122010 11222211 11222211"), shape("00000000 00100000 01100000 01100000 01120000 11220000 11222000") }
  local SPOT, REACH = { 50, 82, 114 }, { 4, 8, 14 }                      -- on the plate; how far he holds each stage out, as there is less and less of it
  local eaten, minute = 0, 0                                             -- bites so far, three to a ball; how late it is
  local function goal() return min(8, 1 + minute * 8 // 18) end          -- the ninth is for the end
  local function rice(n, x, y) for _, q in ipairs(RICE[n].f) do above(x + q[1] * 4, y + q[2] * 4, q[3] * 4, q[4] * 4, q[5] == 1 and WHITE or SOOT) end end
  local function plate(n, dy) above(46, TOP - 4 + dy, 104, 4, WOOD); for i = 1, n do rice(1, SPOT[i], TOP - 32 + dy) end end
  local function hand(B, n, q) rice(n, lerp(B.L - 50, B.cx - 40, q), lerp(B.al - 12, B.ey + 12, q)) end
  local function steam(x, y, a) for k = 0, 2 do local p = (a * 0.9 + k / 3) % 1; R(x + k * 8 + sin(a * 5 + k * 2) * 3, y - 6 - p * 20, 4, 8 - p * 4, SOFT) end end
  local function crumbs(B, q) if q > 0 and q < 0.5 then for k = 0, 4 do above(B.cx - 14 + (k - 2) * q * 70, B.ey + 26 - k % 2 * 4 - q * 40 + q * q * 200, 4, 4, WHITE) end end end
  local function cheeks(B)
    for s = 0, 1 do local x = s == 0 and B.L - 6 or B.R - 2; R(x, B.ey + 14, 8, 18, SKIN); R(x, B.ey + 30, 8, 2, DEEP) end
    R(B.cx - 6, B.ey + 24, 12, 4, 0)
  end
  local function lunching(t, n)
    local c = t % 17
    local food, sky = c > 4 and c < 6, c > 10 and c < 12.5
    return { x = HOME, duck = 16, sit = t * 0.8, al = 2, ar = 14, lx2 = REACH[n], sq = breathe(t), eye = blink(t), lx = food and -7 or sky and 6 or 0, ly = food and 3 or sky and -5 or 0 }
  end
  local function bring(a) return span(a, 0.2, 0.55, 0.65, 0.95) end      -- to his mouth and back, teeth at 0.6
  local function eating(P, a, n)                                         -- true while it is at his mouth
    local q = bring(a); if q <= 0 then return a < 0.6 end
    P.lx2, P.al, P.lean, P.lx, P.ly, P.eye = lerp(REACH[n], -14, q), lerp(2, 14, q), -5 * q, -4, 0, a < 0.6 and "open" or "happy"
    return true
  end
  local function nibble(a, t)
    local n = eaten % 3 + 1
    local P = lunching(t, a < 0.6 and n or min(3, n + 1))
    if eating(P, a, n) then return P end
    P.lx, P.ly = 0, 0
    if a < 3.4 then local k = floor(a * 6) % 2; P.sq, P.mouth, P.eye = k * 4, k == 0 and "flat" or nil, eaten % 2 == 0 and "happy" or "shut"      -- chewing
    elseif a < 4.1 then P.eye, P.mouth = "happy", "smile" end
    return P
  end
  local function nibbled(a, B)
    local n, q = eaten % 3 + 1, bring(a)
    if q > 0.3 and a < 0.6 then mouth(B, 16, 14) end
    hand(B, a < 0.6 and n or min(3, n + 1), q); crumbs(B, a - 0.6)
  end
  local function gobble(P, a)                                            -- all that is left, at once
    if a < 0.6 then eating(P, a, 3)
    elseif a < 2.1 then P.lx2, P.lx, P.ly = 0, 0, 0; P.sq = floor(a * 9) % 2 * 4; P.eye = a < 0.9 and "wide" or "shut"
    else P.lx2, P.lx, P.ly = 0, 0, 0; P.sq = 8 * arc(a, 2.35, 2.6) - 8 * arc(a, 2.1, 2.35); P.eye, P.mouth = "happy", "smile" end
    return P
  end
  local function gobbled(a, B)
    local q = bring(a)
    if a < 0.6 then if q > 0.3 then mouth(B, 16, 14) end; hand(B, eaten % 3 + 1, q) elseif a < 2.1 then cheeks(B) end
    crumbs(B, a - 0.6)
  end
  local function fetch(P, a) local q = span(a, 0, 0.35, 0.45, 0.8); P.lx2, P.al, P.lean, P.lx, P.ly, P.eye = lerp(a < 0.4 and 0 or REACH[1], 20, q), 2 + 6 * q, -8 * q, -8, 3, "open" end      -- the next one off the plate
  local function fetched(a, B, i) local q = sm(a, 0.4, 0.8); rice(1, lerp(SPOT[i], B.L - 50, q), lerp(TOP - 32, B.al - 12, q) - 60 * q * (1 - q)) end
  local function cup(x, y) R(x, y, 18, 16, MINT); R(x + 18, y + 4, 4, 8, MINT); R(x, y, 18, 2, WHITE); R(x, y + 14, 18, 2, BLUE) end
  local GRAB = 1.6

  timed[#timed + 1] = { name = "lunch", low = 8, high = 20,
    at = function(now) if now.hour == 12 and now.min < 20 then minute = now.min; local left = 19 * 60 + 46 - now.min * 60 - now.sec; return left > -2 and left end end,
    begin = function() eaten = 0 end,
    first = { name = "first", dur = 7.2, done = function() eaten = 1 end,
      pose = function(a, t)
        if a >= 2.8 then return nibble(a - 2.8, t) end
        local P, q = lunching(t, 1), sm(a, 0.7, 1.1)
        P.duck, P.sit, P.up, P.lx2, P.al = 16 * q, q == 1 and P.sit or nil, 14 * arc(a, 0.65, 1.2), 0, 2 * q; P.lx, P.ly = -7 * sm(a, 0.1, 0.4), 4
        if a > GRAB then if a < GRAB + 0.8 then fetch(P, a - GRAB) else P.lx2, P.eye = REACH[1], "happy" end end
        return P
      end,
      front = function(a, B)
        plate(a < GRAB + 0.4 and 3 or 2, 40 * (1 - sm(a, 0.2, 0.7)))
        if a >= 2.8 then nibbled(a - 2.8, B) elseif a >= GRAB + 0.4 then fetched(a - GRAB, B, 3) end
        if a > 0.7 and a < 2.8 then steam(a < GRAB and 88 or 122, a < GRAB and 100 or 88, a) end
      end },
    stay = { name = "stay", hops = true, pose = function(_, t) return lunching(t, eaten % 3 + 1) end, front = function(_, B) plate(2 - eaten // 3, 0); hand(B, eaten % 3 + 1, 0) end },
    again = { name = "again", dur = 0.5, pose = function(a, t) local P = lunching(t, eaten % 3 + 1); P.up = 14 * arc(a, 0, 0.5); return P end, front = function(_, B) plate(2 - eaten // 3, 0); hand(B, eaten % 3 + 1, 0) end },
    parts = {
      { name = "bite", dur = 4.4, weight = 4, rest = 30, when = function() return eaten % 3 < 2 and eaten < goal() end, done = function() eaten = eaten + 1 end, set = function() eaten = 0 end,
        pose = nibble, front = function(a, B) plate(2 - eaten // 3, 0); nibbled(a, B) end },
      { name = "gulp", dur = 5.6, weight = 4, rest = 30, when = function() return eaten % 3 == 2 and eaten < goal() end, done = function() eaten = eaten + 1 end, set = function() eaten = 2 end,
        pose = function(a, t)
          if a < 2.9 then return gobble(lunching(t, 3), a) end
          local P = lunching(t, 1)
          if a < 3.7 then fetch(P, a - 2.9) elseif a < 5 then P.eye, P.lx, P.ly = "happy", -4, 2 end
          return P
        end,
        front = function(a, B)
          local n = 2 - eaten // 3
          plate(a < 3.3 and n or n - 1, 0)
          if a < 2.9 then gobbled(a, B) elseif a >= 3.3 then fetched(a - 2.9, B, n) end
        end },
      { name = "tea", dur = 6, weight = 1.2, rest = 100,
        back = function(a) if a < 0.5 or a > 5.5 then cup(lerp(226, 266, a < 0.5 and sm(a, 0.1, 0.5) or 1 - sm(a, 5.5, 5.9)), 94) end end,      -- from behind him
        pose = function(a, t)
          local P, w, q = lunching(t, eaten % 3 + 1), span(a, 0.1, 0.5, 5.5, 5.9), span(a, 1.3, 1.7, 3, 3.4)
          P.ar, P.rx2 = lerp(lerp(14, 4, w), 12, q), lerp(6 * w, -14, q); P.lx, P.ly = 6 * w * (1 - q), 2 * w * (1 - q); P.lean = 6 * q
          if q > 0.5 then P.eye = "shut"; P.sq = floor(a * 4) % 2 * 2 elseif a > 3.4 and a < 4.8 then P.eye, P.mouth, P.lx, P.ly = "happy", a < 4.3 and "o" or "smile", 0, -2 end
          return P
        end,
        front = function(a, B)
          plate(2 - eaten // 3, 0); hand(B, eaten % 3 + 1, 0)
          if a >= 0.5 and a <= 5.5 then
            local q = span(a, 1.3, 1.7, 3, 3.4); cup(lerp(B.R + 10, B.cx - 6, q), lerp(B.ar - 10, B.ey + 16, q))
            if a < 1.3 then steam(B.R + 10, B.ar - 10, a) end
          end
          for k = 0, 2 do local q = (a - 3.5 - k * 0.12) / 0.9; if q > 0 and q < 1 then R(B.cx + 14 + q * 22 + k * 4, B.ey + 20 - q * 26 - k * 4, 8 - k * 2, 8 - k * 2, SOFT) end end      -- aah
        end },
      { name = "offer", dur = 5.6, weight = 0.8, rest = 200,             -- some for you? On second thoughts
        pose = function(a, t)
          local n = eaten % 3 + 1
          local P = lunching(t, n)
          if a < 2.3 then local q = sm(a, 0.3, 0.7); P.lx2, P.al, P.rx2, P.lx, P.ly = lerp(REACH[n], -12, q), lerp(2, 14, q), -12 * q, 0, -4 * q; if a > 0.6 then P.eye = a < 1.5 and "happy" or "open" end
          elseif a < 3.1 then P.lx2, P.al, P.rx2, P.lx, P.ly, P.eye = -12, 14, -12, 0, a < 2.8 and 4 or -4, a < 2.8 and "open" or "wide"
          elseif a < 4.9 then local q = span(a, 3.1, 3.25, 4.5, 4.9); P.lx2, P.al, P.lean, P.lx, P.eye = lerp(REACH[n], -12, q), lerp(2, 12, q), 12 * q, 7 * q, a > 3.6 and a < 4.4 and "shut" or "open" end
          return P
        end,
        front = function(a, B)
          plate(2 - eaten // 3, 0)
          local n, q, h = eaten % 3 + 1, span(a, 0.3, 0.7, 2.95, 3.1), span(a, 3.1, 3.25, 4.5, 4.9)
          if q > 0.5 then art(RICE[n], B.cx - 24, B.ey + 16 + floor(a * 2.5) % 2 * 2, 6, WHITE, SOOT) else hand(B, n, h * 0.8) end      -- held out to you, so it is bigger
          if a > 2.3 and a < 3 then sweat(B, a) end
        end },
      { name = "daze", dur = 7.6, weight = 1, rest = 150,                -- miles away, until something drops
        pose = function(a, t)
          local P, q = lunching(t, eaten % 3 + 1), span(a, 0.2, 0.9, 5, 5.15)
          P.lx, P.ly, P.lean = -6 * q, -7 * q, 7 * q; P.mouth = a > 1.2 and a < 5 and "flat" or nil; P.eye = a > 2.6 and a < 2.95 and "shut" or a > 4 and a < 5 and "half" or a > 5 and a < 5.4 and "wide" or "open"
          if a > 5.4 and a < 6.5 then P.lx, P.ly = -7, 6 elseif a > 6.5 then P.eye = a < 6.7 and "blink" or "open" end
          return P
        end,
        front = function(a, B)
          plate(2 - eaten // 3, 0); hand(B, eaten % 3 + 1, 0)
          if a > 4.5 and a < 5.5 then local q = a - 4.5; R(B.L - 34, q < 0.45 and TOP - 24 + q * q * 118 or TOP - 4 - 40 * (q - 0.45) * (1 - q), 4, 4, WHITE) end
        end },
    },
    last = { name = "last", dur = 6.6, set = function() eaten = 8 end,      -- the last mouthful, and one more grain
      pose = function(a, t)
        if a < 2.8 then return gobble(lunching(t, 3), a) end
        local P, up = lunching(t, 3), sm(a, 4.3, 4.6)
        P.lx2, P.lx, P.ly, P.al = 0, 0, 0, 2 * (1 - up)
        if a < 3 then P.eye, P.mouth = "happy", "smile"
        elseif a < 3.7 then P.lx, P.ly, P.eye = 6 * sm(a, 3, 3.15), 5 * sm(a, 3, 3.15), "open"
        elseif a < 3.95 then P.eye, P.mouth, P.lx = "blink", "o", 4
        elseif a < 6 then P.eye, P.mouth = "happy", "smile"; P.up = 22 * arc(a, 4.2, 4.75); if a > 4.2 then P.al, P.ar = -14, -14 end end
        P.duck, P.ar = 16 * (1 - up), P.ar == 14 and 14 * (1 - up) or P.ar; if up > 0 then P.sit = nil end
        return P
      end,
      front = function(a, B)
        if a < 3 then plate(2 - eaten // 3, 40 * sm(a, 2.3, 2.9)) end
        gobbled(a, B)
        if a > 0.7 and a < 3.8 then R(B.cx + 22, B.ey + 20 - (a > 3 and 5 * sm(a, 3, 3.15) or 0), 6, 6, WHITE) end
        burst(B.cx + 25, B.ey + 20, a, 3.8, WHITE, 5)
      end } }

  ------------------------------------------------------------ stay: sleepy, until 23:00 finds him asleep
  local CAP = 5.1
  local SHEEP = shape("01111000 11111122 11111122 11111100 01111000 02002000")
  local function dozy(t) return { x = HOME, duck = 16, sit = t * 0.3, sq = sin(t * 1.4) > 0 and 4 or 0, al = 14, ar = 14, eye = t % 4.3 > 4 and "blink" or "half", ly = 3, lean = sin(t * 0.8) * 5 } end
  local function capped(t, B, dy, f) K.nightcap(B.L, B.top + (dy or 0), f or sin(t * 1.4) > 0 and 2 or 0) end
  local function gape(a, B, s)                                           -- a yawn that starts at s
    local q = span(a, s, s + 0.7, s + 1.7, s + 2.2); if q > 0.05 then mouth(B, 8 + 18 * q, 4 + 16 * q) end
    if a > s + 1.7 and a < s + 2.6 then R(B.R - 14, B.ey + 12 + (a - s - 1.7) * 16, 4, 6, CYAN) end
  end
  local function yawning(P, a, s)
    local q = span(a, s, s + 0.7, s + 1.8, s + 2.3); P.sq, P.lean, P.al, P.ar = lerp(P.sq, -10, q), lerp(P.lean or 0, -8, q), lerp(P.al or 0, -4, q), lerp(P.ar or 0, -4, q)
    if a > s and a < s + 2.2 then P.eye = "shut" end
  end
  timed[#timed + 1] = { name = "bedtime", low = 10, high = 24,
    at = function(now) if now.hour == 22 and now.min >= 50 then local left = 59 * 60 + 48 - now.min * 60 - now.sec; return left > -2 and left end end,
    first = { name = "first", dur = 7.4,                                 -- out comes the nightcap
      back = function(a) if a > 3.4 and a < 4.15 then K.nightcap(lerp(HOME - 44, HOME - 124, sm(a, 3.4, 3.85)), 106 - 14 * sm(a, 3.5, 3.9) + 16 * arc(a, 3.95, 4.3), 0) end end,      -- from behind him
      pose = function(a, t)
        local P = { x = HOME, eye = "half", sq = breathe(a * 0.7) }
        if a < 3.4 then yawning(P, a, 0.8); if a < 0.4 then P.eye = "open" end
        elseif a < 4.3 then P.al = 8 - 14 * sm(a, 3.5, 3.9) + 16 * arc(a, 3.95, 4.3); P.lx, P.ly = -7, 2      -- and up it goes
        elseif a < CAP then P.al, P.ar, P.lx, P.ly, P.eye = -20, -6, -4, -8, "open"
        elseif a < 6 then P.sq = 12 * arc(a, CAP, CAP + 0.35); P.eye, P.mouth = "happy", a > 5.4 and "smile" or nil
        else local q = sm(a, 6.1, 6.6); P = dozy(t); P.duck, P.al, P.ar, P.up = 16 * q, 14 * q, 14 * q, 14 * arc(a, 6.05, 6.65); P.lean = P.lean * sm(a, 6.4, 7.4); if q < 1 then P.sit = nil end end
        return P
      end,
      front = function(a, B, P, t)
        if a < 3.4 then gape(a, B, 0.9) elseif a < 4.15 then return
        elseif a < CAP then local q = (a - 4.15) / (CAP - 4.15); K.nightcap(lerp(B.L - 80, B.L, q), lerp(100, B.top, q) - 170 * q * (1 - q), -4)
        else capped(t, B, 0, a < CAP + 0.3 and -4 or nil) end
      end },
    stay = { name = "stay", hops = true, pose = function(_, t) return dozy(t) end, front = function(_, B, _, t) capped(t, B) end },
    again = { name = "again", dur = 0.5, pose = function(a, t) local P = dozy(t); P.up = 14 * arc(a, 0, 0.5); return P end, front = function(_, B, _, t) capped(t, B) end },
    parts = {
      { name = "yawn", dur = 3.6, rest = 120, pose = function(a, t) local P = dozy(t); yawning(P, a, 0.3); return P end, front = function(a, B, _, t) capped(t, B); gape(a, B, 0.4) end },
      { name = "nod", dur = 7.6, weight = 1.5, rest = 90,                -- off he goes, and nearly over the edge
        pose = function(a, t)
          local P, q = dozy(t), sm(a, 1, 4.3)
          if a < 4.4 then P.lean = lerp(P.lean, 22, q); P.sq = P.sq + 8 * q; P.eye = a > 1 and "shut" or "half"; P.ly = 3 + 4 * q
          elseif a < 5 then P.lean, P.up, P.al, P.ar, P.eye, P.ly, P.sq = 22 * (1 - sm(a, 4.4, 4.6)), 14 * arc(a, 4.4, 4.8), -16, -16, "wide", 0, 0
          elseif a < 6.6 then P.lean, P.eye, P.ly, P.lx = 0, a < 6.3 and "open" or "blink", 0, a < 5.6 and -8 or a < 6.2 and 8 or 0
          else P.lean = P.lean * sm(a, 6.6, 7.6) end
          return P
        end,
        front = function(a, B, _, t)
          capped(t, B, -14 * arc(a, 4.4, 4.85), a > 4.4 and a < 4.8 and -4 or nil)
          if a > 1.8 and a < 4.3 then zzz(a, B) end
          if a > 4.45 and a < 5.1 then bang(B.L - 14, B.top + 4, GOLD) end
        end },
      { name = "slip", dur = 5.6, weight = 0.8, rest = 200,              -- who turned off the light?
        pose = function(a, t)
          local P, w = dozy(t), span(a, 1.7, 1.9, 3.1, 3.3)
          P.lean = P.lean * (1 - span(a, 0, 0.6, 4.6, 5.6))
          if a > 1.4 and a < 3.1 then P.eye, P.mouth = "none", "o"; P.al, P.ar = lerp(14, -4 + floor(a * 7) % 2 * 10, w), lerp(14, -4 + floor(a * 7 + 1) % 2 * 10, w); P.dx = floor(a * 7) % 2 * 2
          elseif a >= 3.1 and a < 3.6 then P.al, P.ar, P.eye, P.sq = -26, -26, "wide", 8 * arc(a, 3.1, 3.4)
          elseif a >= 3.6 and a < 4.6 then P.eye, P.mouth = a > 3.9 and a < 4.02 and "blink" or "open", "flat"; P.ly = -6 end
          return P
        end,
        front = function(a, B, _, t) capped(t, B, 16 * sm(a, 0.4, 0.6) + 18 * sm(a, 1.2, 1.4) - 34 * sm(a, 3.1, 3.3)) end },
      { name = "sheep", dur = 8.4, weight = 0.8, rest = 260,             -- the third one does it
        back = function(a)
          for k = 0, 2 do
            local q = (a - 0.3 - k * 1.9) / 2.2
            if q > 0 and q < 1 then local h = q * 3 % 1; art(SHEEP, lerp(-34, 190, q), TOP - 24 - 72 * h * (1 - h), 4, WHITE, STEEL) end
          end
        end,
        pose = function(a, t)
          local P, k = dozy(t), min(2, max(0, floor((a - 0.3) / 1.9)))
          local q = ((a - 0.3) % 1.9) / 1.9
          P.lean = P.lean * (1 - span(a, 0, 0.5, 7.6, 8.4))
          if a < 6.2 then P.lx, P.ly, P.eye = -8 + 4 * q, 1, k == 0 and "open" or k == 1 and "half" or q < 0.35 and "half" or "shut" elseif a < 7.6 then P.eye = "shut"; P.lean = 10 * span(a, 6.2, 6.8, 7.3, 7.6) end
          return P
        end,
        front = function(a, B, _, t) capped(t, B); if a > 6 and a < 7.6 then zzz(a, B) end end },
    },
    last = { name = "last", dur = 14, asleep = 9.9,                      -- twelve seconds to go
      pose = function(a, t)
        if a >= 9.9 then return K.sleep.pose(t) end
        local P, q = dozy(t), sm(a, 7.4, 9.4)
        if a < 3.2 then yawning(P, a, 0.4) end
        P.lean = P.lean * (1 - q); P.eye = a > 7.6 and "shut" or a > 5.4 and { "shut", "half" } or P.eye
        if a > 8.6 then P.sit = nil; P.up = 6 * arc(a, 8.6, 8.9) end      -- he pulls up his legs
        return P
      end,
      front = function(a, B, _, t)
        if a >= 9.9 then return K.sleep.front(t, B) end
        capped(t, B); gape(a, B, 0.5)
      end } }

  local acts = {}
  local function add(l, kind) for _, s in ipairs(l) do s.wx = kind; acts[#acts + 1] = s end end
  for kind, l in pairs(weather) do add(l, kind) end
  add(any)
  table.sort(acts, function(a, b) return a.name < b.name end)        -- pairs() has no fixed order
  return acts, timed
end
