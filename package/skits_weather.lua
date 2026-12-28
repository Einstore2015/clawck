-- Stories for one kind of sky: weather[kind] = { story, ... }. What a story is made of: skits.lua
return function(K, props)
  local R, art, shape, C, TOP, HOME = K.R, K.art, K.shape, K.C, K.TOP, K.HOME
  local floor, sin, cos, max, min = math.floor, math.sin, math.cos, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.track, kit.blink_story, kit.breathe
  local path, near = kit.path, kit.near
  local line, disc, burst, above, zzz, sweat, mouth, bang, bug, HUH, sized, palm = props.line, props.disc, props.burst, props.above, props.zzz, props.sweat, props.mouth, props.bang, props.bug, props.HUH, props.sized, props.palm
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, STEEL, SLATE, BLUE, PINK, WOOD, BEAM, SOOT =
    C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.WOOD, C.BEAM, C.SOOT
  local layer = K.layer
  local weather = {}

  ------------------------------------------------------------ props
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

  ------------------------------------------------------------ partly, cloudy: the paper plane flies all round the clock and comes back
  local function fill(p, q, r, e, c, g)                     -- a triangle in rows of e pixels, g: how much fatter
    for y = floor(min(p[2], q[2], r[2]) / e) * e, max(p[2], q[2], r[2]), e do
      local m, l, h = y + e / 2, 999, -999
      for _, s in ipairs({ { p, q }, { q, r }, { r, p } }) do
        local u, v = s[1], s[2]
        if (u[2] <= m) ~= (v[2] <= m) then local x = u[1] + (v[1] - u[1]) * (m - u[2]) / (v[2] - u[2]); l, h = min(l, x), max(h, x) end
      end
      if h >= l then l, h = floor(l / e + 0.5) * e, floor(h / e + 0.5) * e; R(l - g, y - g, max(e, h - l) + 2 * g, e + 2 * g, c) end
    end
  end
  -- A folded sheet in space: its middle, where the nose points (x, y, towards us), and how far it rolls. We look at it from a little above.
  local LONG, DEEP = 25, 14                                 -- half its length beside Clawd; pixels to one step of z
  local function dart(x, y, z, fx, fy, fz, roll)
    local n = max(0.01, (fx * fx + fy * fy + fz * fz) ^ 0.5); fx, fy, fz = fx / n, fy / n, fz / n
    local d = -0.75 * fy + 0.66 * fz
    local ux, uy, uz = -d * fx, -0.75 - d * fy, 0.66 - d * fz
    n = max(0.01, (ux * ux + uy * uy + uz * uz) ^ 0.5); ux, uy, uz = ux / n, uy / n, uz / n
    local rx, ry, rz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
    local c, s = cos(roll), sin(roll)
    ux, uy, uz, rx, ry, rz = ux * c + rx * s, uy * c + ry * s, uz * c + rz * s, rx * c - ux * s, ry * c - uy * s, rz * c - uz * s
    local function at(f, r, u)                              -- each corner has a depth of its own, so the near end is larger
      local vz = fz * f + rz * r + uz * u
      local k = LONG * near(z + vz * LONG / DEEP)
      return { x + (fx * f + rx * r + ux * u) * k, y + (fy * f + ry * r + uy * u) * k }
    end
    local nose, tail, left, right, keel = at(1, 0, 0), at(-0.75, 0, 0), at(-1, -0.8, 0.2), at(-1, 0.8, 0.2), at(-0.8, 0, -0.5)
    local c1, c2, c3 = CYAN, BLUE, SLATE                    -- never white, the digits are
    if z < -3 then c1, c2 = BLUE, SOFT end                  -- paler far away
    local e = near(z) > 0.9 and 4 or 2
    local l, r = { left, c1 }, { right, c2 }
    if rz < 0 then l, r = r, l end                          -- the far wing first
    local parts = uz > 0 and { { keel, c3 }, l, r } or { l, r, { keel, c3 } }
    if z > 0 then for _, q in ipairs(parts) do fill(nose, tail, q[1], e, 0, 4) end end      -- a black edge, to stand out from the digits
    for _, q in ipairs(parts) do fill(nose, tail, q[1], e, q[2], 0) end
  end
  -- From his hand past the glass, back behind the digits and the cloud, over the top and into the back of his head
  local TOUR = { { 134, 84, 5 }, { 60, 104, 7 }, { 34, 152, 9.5 }, { 166, 164, 11 }, { 292, 148, 6 }, { 272, 160, -4 }, { 160, 160, -6 }, { 44, 146, -8 }, { 74, 104, -10 }, { 122, 66, -11 }, { 194, 28, -6 }, { 284, 42, 1 }, { 256, 88, 3 } }
  local THROW, HIT, LAND, GRAB, HIDE = 0.95, 6.25, 6.95, 7.6, 8.3
  weather.partly = { { name = "plane", dur = 9, weight = 1, skies = { partly = 2, cloudy = 1 },      -- cloudy has a story of its own as well
    pose = function(a)
      if a < THROW then
        local w, go = sm(a, 0.2, 0.7), sm(a, 0.76, THROW)
        return { x = HOME, eye = blink(a), sq = breathe(a), lean = 8 * w - 16 * go, al = -20 * w + 12 * go, lx2 = 4 - 6 * w + 12 * go, lx = -6 }
      elseif a < HIT then
        local P, x, y = { x = HOME, eye = blink(a), sq = breathe(a) }, path((a - THROW) / (HIT - THROW), TOUR)
        if a < 2.8 then P.lx = max(-8, min(8, (x - HOME) / 14)); P.ly = max(-4, min(6, (y - 90) / 10)); if a > 1.7 then P.eye = "wide"; P.lean = 10 * span(a, 1.8, 2.1, 2.4, 2.8) end
        elseif a < 4.7 then P.turn = -sm(a, 2.8, 3.2); P.up = arc(a, 2.8, 3.15) * 8       -- round to see where it went
        else P.turn = -1 + sm(a, 4.7, 5.1); P.lx = a < 5.7 and -8 or -4; P.ly = -5 end       -- gone
        return P
      elseif a < LAND then
        local k = 1 - sm(a, HIT, LAND)
        return { x = HOME - 8 * sm(a, HIT, HIT + 0.3), up = arc(a, HIT, HIT + 0.36) * 18, lean = -16 * k, eye = a < 6.75 and "x" or "half", al = -14 * k, ar = -18 * k }
      end
      local x, go = track(a, { LAND + 0.1, HOME - 8, 7.45, 168, 7.75, 168, 8.4, HOME })
      local reach = span(a, 7.4, GRAB, 7.65, 7.8)
      return { x = x, walk = go and a * 1.5 or nil, duck = reach * 10, lean = reach * -8, al = reach * 12, lx2 = reach * 10, lx = a < 7.7 and -8 or go and 4 or 0, ly = a < 7.7 and 4 or 0, eye = a < 7.3 and "open" or "happy", mouth = a > 7.8 and a < 8.8 and "smile" or nil }
    end,
    deep = function(a)
      if a >= THROW and a < HIT then
        local q = (a - THROW) / (HIT - THROW)
        local x, y, z = path(q, TOUR)
        return z, function()
          for k = 1, 4 do                                   -- a dotted trail
            local v = q - k * 0.016
            if v > 0 then local X, Y, Z = path(v, TOUR); local w = 5 * near(Z) - k * 0.6; R(X - w / 2, Y - w / 2, w, w, z > 0 and SOFT or SLATE) end
          end
          local x1, y1, z1 = path(max(0, q - 0.012), TOUR); local x2, y2, z2 = path(min(1, q + 0.012), TOUR); local x3, y3 = path(min(1, q + 0.06), TOUR)
          local fx, fy = x2 - x1, y2 - y1
          local turn = (fx * (y3 - y) - fy * (x3 - x)) / max(1, ((fx * fx + fy * fy) * ((x3 - x) ^ 2 + (y3 - y) ^ 2)) ^ 0.5)
          dart(x, y, z, fx, fy, (z2 - z1) * DEEP, turn * 0.8)      -- it leans into the bend
        end
      end
    end,
    front = function(a, B)
      if a < THROW then dart(B.x - 18, B.al - 2, 5, -1, -0.25, 0.2, 0)
      elseif a >= HIT and a < LAND then                     -- over his head and down onto the second digit
        local q = (a - HIT) / (LAND - HIT)
        dart(lerp(252, 124, q), lerp(84, TOP - 12, q) - 200 * q * (1 - q), 5, -1, lerp(-0.6, 0, q), 0.3, 5.933 * q)
      elseif a >= LAND and a < GRAB then dart(124, TOP - 12, 5, -1, 0, 0.3, -0.35)
      elseif a >= GRAB and a < HIDE then dart(B.x - 10, B.al - 2, 5, -1, -0.25, 0.2, 0) end      -- then it is behind his back
      burst(250, 84, a, HIT, GOLD, 8)
      if a > 5.4 and a < 6.15 then art(HUH, B.L + 6, B.top - 32 - floor(a * 4) % 2 * 4, 4, GOLD) end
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
  local function kite(x, y, a, s)                           -- s: its size, 1 while he holds it
    local B = sized(x, y, s)
    for i = 0, 4 do local w = 8 + i * 8; B(-w / 2, -24 + i * 6, w / 2, 6, RED); B(0, -24 + i * 6, w / 2, 6, GOLD) end; for i = 0, 3 do local w = 32 - i * 8; B(-w / 2, 6 + i * 6, w / 2, 6, GOLD); B(0, 6 + i * 6, w / 2, 6, RED) end
    for i = 1, 4 do B(4 + i * 5 + sin(a * 8 + i) * 3, 26 + i * 7, 6, 4, i % 2 == 0 and CYAN or PINK) end
  end
  local function aloft(a)                                   -- where the kite is; when the string snaps the wind takes it far away
    if a < 5.6 then return 72 + sin(a * 2.2) * 10, 52 + sin(a * 3.1) * 8, 4 end
    local q = a - 5.6
    return 68 - q * 18 + sin(q * 3) * 8, 48 - sm(q, 0, 2.6) * 22 + sin(a * 6) * 3, lerp(4, -14, q / 1.8)
  end
  weather.wind = { { name = "kite", dur = 8.4,
    pose = function(a)
      if a < 2.6 then return { x = HOME, lean = -6 - sin(a * 3) * 4, al = -20, lx2 = 2, lx = -6, ly = -6, eye = a > 0.8 and a < 2 and "happy" or "open", dx = floor(a * 14) % 2 * 2 } end
      if a < 5.6 then local q = sm(a, 2.6, 3.8); return { x = HOME - q * 28, lean = -14, up = q * 30 + sin(a * 7) * 5 * q, al = -26, ar = 10 + floor(a * 12) % 2 * 8, lx2 = 6, eye = a > 3 and "wide" or "open", lx = -4, ly = q > 0.6 and 4 or -6, walk = a * 2 } end
      if a < 5.9 then return { x = HOME - 28, up = 30 * (1 - ((a - 5.6) / 0.3) ^ 2), eye = "wide", al = -26, ar = -26 } end
      if a < 6.7 then return { x = HOME - 28, duck = 16, sq = 10, eye = "x", al = 10, ar = 10, lx2 = 6, rx2 = 6 } end
      return { x = HOME - 28, eye = "open", lx = -8, ly = -6, al = -24 + floor(a * 8) % 2 * 8, sq = breathe(a) }
    end,
    deep = function(a) local x, y, z = aloft(a); return z, function() kite(x, y, a, near(z)) end end,
    front = function(a, B)
      local x, y = aloft(a)
      if a < 5.6 then line(B.x + 4, B.al + 2, x, y + 4, SOFT) elseif a < 6.4 then line(B.x + 4, B.al + 2, B.x - 26, B.al + 14, SOFT) end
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

  ------------------------------------------------------------ chilly skies: he breathes on the glass you see him through
  -- He clings to it above the digits, mists his own face over, wipes one eye free and finds you looking. Embarrassed, he slides down.
  local NEAR, HAH, WIPE, SEEN, SLIP, BACK = 1.2, 2.9, 4.9, 5.7, 7, 8.1      -- on the glass, breathes out, wipes, sees you, slides, is back on the digits
  local MX, MY = 160, 60                                   -- the middle of the mist
  local function mist(a)
    local q = sm(a, HAH, HAH + 1.1) * (1 - sm(a, BACK - 0.2, 9.9))
    if q <= 0 then return end
    local wide = sm(a, WIPE, WIPE + 0.5) * 72              -- the clear streak, from its right end to the left
    for y = -56, 48, 8 do
      for k = 1, 2 do                                      -- a thin rim, thick inside
        local r = (k == 1 and 1 or 0.8) * q
        local w = 1 - ((y + 4) / (62 * r)) ^ 2
        w = w > 0 and floor(112 * r * w ^ 0.5 / 8 + 0.5) * 8 or 0
        if wide > 0 and y >= -32 and y < 8 then            -- in two pieces, left and right of the streak
          local x1 = 76; local x0 = x1 - floor(wide / 8 + 0.5) * 8
          K.fog(MX - w, MY + y, min(w + x0, w * 2), 8, 8, k == 1); K.fog(MX + x1, MY + y, w - x1, 8, 8, k == 1)
        else K.fog(MX - w, MY + y, w * 2, 8, 8, k == 1) end
      end
    end
  end
  weather.snow[#weather.snow + 1] = { name = "breath", dur = 10, weight = 0.3, skies = { snow = 2, fog = 1, cloudy = 1, drizzle = 1, rain = 1, night = 1, partly = 0.5 },
    pose = function(a)
      if a < 0.75 then return { x = HOME, eye = a > 0.2 and "wide" or "open", sq = 10 * sm(a, 0.4, 0.75) } end
      if a < NEAR then local q = (a - 0.75) / (NEAR - 0.75); return { x = lerp(HOME, 160, q), y = -16 * q, up = 26 * sin(q * 3.14159), u = q < 0.35 and 8 or q < 0.7 and 10 or 12, z = lerp(4, 9, q), eye = "wide", al = -24, ar = -24 } end
      if a >= BACK then
        local P = { x = 160, sq = 10 * arc(a, BACK, BACK + 0.3), eye = blink(a), lx = 0, ly = -8 }      -- looks up at what he has left there
        if a > 9 then P.x, P.walk, P.lx, P.ly = lerp(160, HOME, sm(a, 9, 9.8)), a < 9.8 and a or nil, 6, 0 end
        return P
      end
      local hit = arc(a, NEAR, NEAR + 0.35)
      local P = { x = 160, y = -16, u = 12, z = 9, sit = a * 0.8, sq = 8 * hit + breathe(a), lx2 = -16, rx2 = -16, eye = blink(a) }
      if a < 2.4 then P.lx = a < 1.6 and 0 or a < 2 and -6 or 6
      elseif a < HAH then P.sq = -6 * sm(a, 2.4, HAH); P.eye = "shut"
      elseif a < HAH + 1.1 then P.sq = 6; P.mouth, P.eye = "o", "half"
      elseif a < WIPE then P.lx = a < 4.4 and -6 or 6
      elseif a < SEEN then P.lx = 0; P.eye = "open"
      elseif a < SLIP then
        P.lx = a < SEEN + 0.25 and 4 or 0; P.eye = a < SEEN + 0.4 and "open" or a > 6.6 and a < 6.72 and "blink" or "wide"      -- there you are
      else
        local q = (a - SLIP) / (BACK - SLIP)               -- in two goes, with a stop in between
        P.y = -16 + 16 * (sm(q, 0, 0.35) * 0.4 + sm(q, 0.5, 0.8) * 0.6); P.eye = "happy"
        if q > 0.8 then P.u, P.z, P.sit = q > 0.9 and 8 or 10, q > 0.9 and 4 or 6, nil end
      end
      return P
    end,
    front = function(a, B)
      local on = a >= NEAR and a < SLIP + 0.88
      if on then
        if a > SEEN + 0.4 then R(B.L + 10, B.ey + 26, 18, 8, PINK); R(B.R - 28, B.ey + 26, 18, 8, PINK) end
        palm(B.L - 12, B.al + 4, B.u)
      end
      if a >= HAH and a < HAH + 1 then for k = 0, 2 do local p = ((a - HAH) * 1.6 + k / 3) % 1; R(B.cx - 6 + (k - 1) * p * 60, B.ey + 30 - p * 16, 8, 8, SOFT) end end
      layer(9); mist(a)
      if a > WIPE + 0.4 and a < 9 then for k = 0, 1 do local y = sm(a, WIPE + 0.4 + k * 0.5, 8.4 + k) * (40 - k * 14); R(MX + 14 + k * 44, MY + 10, 2, y, WHITE); R(MX + 12 + k * 44, MY + 8 + y, 6, 8, WHITE) end end
      if on then
        local w = a > WIPE - 0.2 and a < SEEN and sm(a, WIPE, WIPE + 0.5) or nil
        local x, y = B.R + 12, B.ar + 4
        if w then
          local q = a < WIPE and sm(a, WIPE - 0.2, WIPE) or 1 - sm(a, WIPE + 0.55, SEEN)
          x, y = lerp(x, MX + 68 - w * 64, q), lerp(y, MY - 12 + sin(a * 26) * 4, q)
          R(x + 8, y, max(0, B.R - x), 20, C.SKIN); R(x + 8, y + 20, max(0, B.R - x), 2, C.DEEP)
        end
        palm(x, y, B.u)
      end
      burst(160, TOP - 4, a, BACK, WHITE, 6)
    end }

  ------------------------------------------------------------ night: stop chasing and it comes to you
  -- After his first jump it hides behind the digits, after the second it comes right up to the glass
  local FLY = { { 60, 90, -4 }, { 130, 60, 3 }, { 150, 100, 4 }, { 98, 158, -5 }, { 150, 40, 4 }, { 104, 88, 10 }, { 62, 100, 4 }, { 140, 30, -3 }, { 194, 52, 5 } }
  local function glow(x, y, s, r, on, a)
    local B = sized(x, y, s)
    if on then disc(x, y, floor(r * s / 4 + 0.5) * 4, BEAM); B(-6, -6, 12, 12, AMBER) end
    local wing = -8 - floor(a * 16) % 2 * 2
    B(-4, -4, 8, 8, on and GOLD or SLATE); B(-6, wing, 4, 4, SOFT); B(2, wing, 4, 4, SOFT)
  end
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
    deep = function(a) if a < 6.2 then local x, y, z = path(a / 6.2, FLY); return z, function() glow(x, y, near(z), 12, sin(a * 7) > -0.4 or z < 0, a) end end end,      -- lit while it hides
    front = function(a, B) if a >= 6.2 then glow(B.cx, B.top - 6, 1, 16, true, a) end end } }

  return weather
end
