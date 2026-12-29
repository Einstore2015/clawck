-- Stories for one kind of sky: weather[kind] = { story, ... }. Here the calm skies; rain and snow are in skits_wet.lua, storm, wind and heat in skits_rough.lua. What a story is made of: skits.lua
return function(K, props)
  local R, art, C, TOP, HOME = K.R, K.art, K.C, K.TOP, K.HOME
  local floor, sin, cos, max, min = math.floor, math.sin, math.cos, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.track, kit.blink_story, kit.breathe
  local path, near = kit.path, kit.near
  local line, disc, burst, above, zzz, sweat, mouth, bang, bug, HUH, sized = props.line, props.disc, props.burst, props.above, props.zzz, props.sweat, props.mouth, props.bang, props.bug, props.HUH, props.sized
  local WHITE, SOFT, GOLD, AMBER, CYAN, RED, STEEL, SLATE, BLUE, PINK, BEAM = C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.RED, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.BEAM
  local layer = K.layer
  local weather = {}

  ------------------------------------------------------------ clear: follow the warm patch of sun
  local SPOT, NAP = { 0, 206, 0.7, 206, 1.9, 118, 4.9, 118, 5.7, 206 }, { 1.3, HOME, 2.7, 118, 6.2, 118, 7.3, 206 }
  --- @section sky
  --- @action sunspot
  --- @en Naps in a patch of sun; it moves away, so Clawd gets up and follows. | clear
  --- @zh 追着一块阳光睡午觉，阳光挪走了，又爬起来追过去。 | 晴
  --- @film clear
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

  ------------------------------------------------------------ clear: his sunglasses make a burning glass
  -- The spot lies on a straight line from the sun through the left lens, so it runs ahead of him: two digits turn gold, the third is the one he stands on.
  local FOCUS = { 1.3, HOME, 2.1, 180, 3.1, 180, 3.8, 194, 4.6, 194, 5.4, 222 }
  local OFF, SHINE, OUCH, SAT, NOSE = 0.8, 2.2, 6.7, 7.3, 8.5      -- takes them off, light comes through, his foot burns, he sits down, they land on his nose
  local function shades(x, y, frame, glass) R(x - 36, y - 2, 72, 4, frame); for i = 0, 1 do R(x - 36 + i * 44, y - 2, 28, 20, frame); R(x - 32 + i * 44, y + 2, 20, 12, glass); R(x - 32 + i * 44, y + 2, 4, 2, SOFT) end end
  local function focus(a) local lens = track(a, FOCUS) - 108; return lens, 66 + (lens - 66) * 2.47 end
  --- @action lens
  --- @en Takes off its sunglasses to use them as a burning glass and turns the digits golden, until the spot reaches its own foot. | clear
  --- @zh 摘下墨镜当放大镜，光点照到哪个数字，哪个就变金色，最后照到了自己脚上。 | 晴
  --- @film clear
  weather.clear[2] = { name = "lens", dur = 9.4,
    digits = function(a)
      local gold = {}
      if a > SHINE and a < OUCH then local _, x = focus(a); for i = 1, 4 do gold[i] = x > K.DX[i] and x < K.DX[i] + 40 end end
      return nil, gold
    end,
    pose = function(a)
      local x, go = track(a, FOCUS)
      if a < OUCH then
        local P = { x = x, walk = go and a or nil, eye = blink(a), sq = breathe(a), al = -6 * sm(a, OFF - 0.4, OFF), lx = a > 1.2 and -8 or 0, ly = a > SHINE and 5 or 0 }
        if a < OFF then P.lx2 = -10 * sm(a, OFF - 0.4, OFF) end                    -- his hand is at the glasses
        if a > SHINE and a < 2.7 then P.eye = "wide" elseif a > 4 and a < 4.6 or a > 5.4 and a < 6.3 then P.eye, P.mouth = "happy", "smile" end
        if a > 6.3 then P.eye, P.lx, P.ly = "half", 0, 6 end                       -- something smells
        P.up = arc(a, 2.4, 2.75) * 10
        return P
      elseif a < SAT then return { x = x, up = arc(a, OUCH, SAT) * 46, eye = "wide", mouth = "o", al = -24, ar = -24 } end
      if a < NOSE then return { x = x, duck = 16, sq = 4, al = 10, ar = 12, lx = -8, ly = 6, eye = a % 0.5 < 0.32 and "half" or "blink", mouth = "o" } end
      return { x = x, duck = 16 * (1 - sm(a, NOSE + 0.2, 9)), sq = 6 * arc(a, NOSE, NOSE + 0.3), al = 6, ar = 6 }
    end,
    back = function(a)
      if a < SHINE or a > OUCH then return end
      local lens, x = focus(a)
      for y = 72, 80, 4 do local q = (y - 48) / 34; local w = lerp(14, 22, q); R(lerp(66, lens, q) - w / 2, y, w, 4, BEAM) end
      for y = 92, TOP - 4, 4 do local q = (y - 82) / 50; local w = lerp(24, 4, q); R(lerp(lens, x, q) - w / 2, y, w, 4, y > 116 and GOLD or AMBER) end
    end,
    front = function(a, B)
      if a < OFF then shades(B.ex + 60, B.ey, 0, 0)
      elseif a < OUCH then local q = sm(a, OFF, OFF + 0.4); shades(lerp(B.ex + 60, B.x - 26, q), lerp(B.ey, 74, q), STEEL, a > SHINE and WHITE or BLUE)
      elseif a < NOSE then local q = (a - OUCH) / (NOSE - OUCH); shades(lerp(136, B.ex + 60, q), lerp(74, B.ey, q) - 330 * q * (1 - q), STEEL, BLUE)
      else shades(B.ex + 60, B.ey, 0, 0) end
      if a > SHINE and a < OUCH then
        local _, x = focus(a)
        R(x - 6, TOP - 2, 12, 6, WHITE); R(x - 10 - floor(a * 10) % 2 * 4, TOP, 4, 2, GOLD); R(x + 6 + floor(a * 10) % 2 * 4, TOP, 4, 2, GOLD)
      end
      if a > 5.7 and a < 7.4 then for k = 0, 2 do local p = (a * 0.9 + k / 3) % 1; local w = p < 0.5 and 8 or 6; R(164 + sin(p * 6 + k) * 4 - k * 4, TOP - 10 - p * 50, w, w, SLATE) end end
      burst(188, TOP - 4, a, OUCH, AMBER, 8)
      if a > OUCH and a < SAT then R(B.x + 24, B.bot + 6, 8, 10, RED) end
      if a > SAT and a < NOSE + 0.2 then                                           -- he blows on it
        R(B.L - 14, TOP - 12, 20, 10, C.DEEP); R(B.L - 18, TOP - 14, 8, 14, RED)
        if a < NOSE then local p = a * 2 % 1; R(lerp(B.cx - 14, B.L - 10, p), lerp(B.ey + 24, TOP - 16, p), 6, 4, WHITE) end
      end
    end }

  ------------------------------------------------------------ clear: a soap bubble comes up to the glass, with somebody in it
  local BLOW, FREE, NEAR, STOP, LEAN, POP = 0.8, 2.3, 3.8, 5.8, 7.2, 8.2      -- blows, lets go, it is at the glass, he stops waving, leans in, gone
  local DRIFT = { { 116, 94, 5 }, { 112, 74, 7 }, { 106, 72, 11 } }
  local function film(x, y, r, a)                           -- the skin of the bubble, a shimmer goes round it
    local n = max(12, floor(r * 1.6))
    for i = 0, n - 1 do
      local g = i * 6.283 / n
      local s = sin(g * 2 + a * 1.5)
      R(x + cos(g) * r * (1 + sin(a * 5) * 0.03) - 2, y + sin(g) * r * (1 - sin(a * 5) * 0.03) - 2, 4, 4, s > 0.6 and PINK or s < -0.7 and WHITE or CYAN)
    end
    for i = 0, 3 do local g = 3.6 + i * 0.2; R(x + cos(g) * r * 0.8 - 2, y + sin(g) * r * 0.8 - 2, 4, 4, WHITE) end
  end
  local function wave(a) return -20 + sin(a * 11) * 8 end
  --- @action bubble
  --- @en Blows a soap bubble and waves at the upside-down reflection in it. When Clawd stops, the reflection goes on waving. | clear
  --- @zh 吹出一个大泡泡，跟里面倒着的影子挥手。它停了，影子还在挥。 | 晴
  --- @film clear
  weather.clear[3] = { name = "bubble", dur = 9.6,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a) }
      if a < FREE then
        local q = sm(a, 0.4, BLOW)
        P.al, P.lx2, P.lx = -2 * q, -4 * q, -6 * q
        if a > BLOW then P.eye, P.mouth, P.sq = "half", "o", 6 * sm(a, BLOW, FREE) end
      elseif a < NEAR then P.lx, P.ly = -8, -4; P.eye = a > 2.6 and a < 3.3 and "happy" or "open"
      elseif a < 4.4 then P.eye, P.lx, P.up = "wide", -6, arc(a, NEAR, 4.1) * 10       -- there is somebody in it
      elseif a < STOP then P.eye, P.lx, P.al = "happy", -4, wave(a)
      elseif a < LEAN then P.eye, P.lx = a > 6.5 and "wide" or "open", -8              -- it is still waving
      elseif a < POP then local q = sm(a, LEAN, LEAN + 0.5); P.x, P.walk, P.lean, P.lx, P.eye = lerp(HOME, 194, q), q < 1 and a or nil, -16 * q, -8, "wide"
      elseif a < POP + 0.6 then local q = sm(a, POP, POP + 0.25); P.x, P.lean, P.eye, P.al, P.ar, P.up = lerp(194, HOME, q), lerp(-16, 12, q), "x", -20, -20, arc(a, POP, POP + 0.4) * 18
      else P.lean, P.lx, P.eye = 12 * (1 - sm(a, 8.8, 9.1)), -6, a < 9.1 and "wide" or blink(a) end
      return P
    end,
    deep = function(a)
      if a < BLOW or a > POP then return end
      if a < FREE then local r = lerp(3, 22, sm(a, BLOW, FREE)); return 5, function() film(138 - r, 94, r, a) end end
      local x, y, z = path(min(1, sm(a, FREE, NEAR)), DRIFT)
      return z, function()
        local r = 20 * near(z)
        y = y + sin(a * 2) * 3
        local P = { x = x, y = y + r * 0.42, u = max(2, floor(r / 11)), rot = 2, eye = blink(a) }      -- upside down, as in a real one
        if a > 4.4 and a < LEAN + 0.2 then P.al, P.eye = wave(a), "happy" elseif a > LEAN then P.eye = "wide"; P.x = x + 8 * sm(a, LEAN, 7.7) end
        K.clawd(P); film(x, y, r, a)
      end
    end,
    front = function(a, B)
      if a > 0.4 and a < 3 then local x, y = B.x - 14, B.al; R(x, y, 4, 16, RED); R(x + 10, y, 4, 16, RED); R(x, y, 14, 4, RED); R(x, y + 12, 14, 4, RED) end
      if a > BLOW and a < FREE then for k = 0, 1 do local p = (a * 2 + k * 0.5) % 1; R(lerp(B.cx - 16, B.x + 2, p), lerp(B.ey + 26, B.al + 6, p), 4, 4, WHITE) end end
      if a > 6.4 and a < LEAN then art(HUH, B.L + 8, B.top - 32 - floor(a * 4) % 2 * 4, 4, GOLD) end
      local q = (a - POP) / 0.6
      if q > 0 and q < 1 then layer(9); for i = 1, 16 do local g = i * 0.393; local r = 50 + q * 30; R(106 + cos(g) * r, 72 + sin(g) * r * 0.9 + q * q * 26, q < 0.5 and 6 or 4, q < 0.5 and 6 or 4, i % 3 == 0 and PINK or CYAN) end end
    end }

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
  --- @action plane
  --- @en Throws a paper plane. It sweeps past the glass, goes round behind the digits and the cloud, and hits Clawd from behind. | partly, cloudy
  --- @zh 扔出纸飞机，它从眼前掠过，绕到数字和云后面，再从背后戳中自己。 | 多云、阴
  --- @film partly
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
  --- @action doze
  --- @en Nods off standing up, nearly falls off the clock, then acts as if nothing happened. | cloudy
  --- @zh 站着打瞌睡，差点栽下时钟，惊醒后假装没事。 | 阴
  --- @film cloudy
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
  --- @action torch
  --- @en Finds a bug with its flashlight, and the bug shines one back. | fog
  --- @zh 用手电照到一只虫子，虫子也掏出手电照它。 | 雾
  --- @film fog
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

  ------------------------------------------------------------ night: stop chasing and it comes to you
  -- After his first jump it hides behind the digits, after the second it comes right up to the glass
  local FLY = { { 60, 90, -4 }, { 130, 60, 3 }, { 150, 100, 4 }, { 98, 158, -5 }, { 150, 40, 4 }, { 104, 88, 10 }, { 62, 100, 4 }, { 140, 30, -3 }, { 194, 52, 5 } }
  local function glow(x, y, s, r, on, a)
    local B = sized(x, y, s)
    if on then disc(x, y, floor(r * s / 4 + 0.5) * 4, BEAM); B(-6, -6, 12, 12, AMBER) end
    local wing = -8 - floor(a * 16) % 2 * 2
    B(-4, -4, 8, 8, on and GOLD or SLATE); B(-6, wing, 4, 4, SOFT); B(2, wing, 4, 4, SOFT)
  end
  --- @action firefly
  --- @en Can't catch a firefly, which hides behind the digits and comes right up to the glass; once Clawd gives up, the firefly lands on its head. | night
  --- @zh 怎么跳都抓不到萤火虫，它一会儿躲到数字后面，一会儿凑到眼前；不追了，它自己落到头上。 | 夜晚
  --- @film night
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
