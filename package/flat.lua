-- Everything on screen: pure 2D pixel art for the prism. Nothing rotates; depth comes from
-- layers that slide apart as the cube tilts (sky behind, digits, Clawd, weather in front).
-- Drawn only with rectangles on a 2-pixel grid. Black is transparent.
return function(G, claude, weather, store, hi, dir, moon, festivals, lang)
  local H = {}
  local floor, sin, cos, abs, max, min, random, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, math.random, 3.14159
  local text = hi.text
  local function ev(v) return floor(v / 2 + 0.5) * 2 end
  local kit = dofile(dir .. "/kit.lua")
  local clamp, lerp, blink = kit.clamp, kit.lerp, kit.blink
  local OX, OY, par = 0, 0, 0
  local function R(x, y, w, h, c) if w > 0 and h > 0 then hi.rect(ev(x + OX), ev(y + OY), max(2, ev(w)), max(2, ev(h)), c) end end
  local function layer(z) OX = ev(par * z) end
  -- Mist on the glass over whatever is drawn so far. It keeps to a grid of its own cells, so that several pieces fit together.
  local function fog(x, y, w, h, cell, thin) if w > 0 and h > 0 then hi.fog(ev(x) + OX, ev(y) + OY, ev(w), ev(h), cell, thin and 64 or 32) end end

  ------------------------------------------------------------ colour
  local SKIN, LITE, DEEP, WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, WINE, VIOLET, STEEL, SLATE, BLUE, DIG, EDGE, LOW, PINK, BLUSH, LEAFY, WOOD, BEAM, SOOT, PINE, MOONLIT, CRATER, RUST, GRAPE, PLUM =
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
  local base = { 0xF28260, 0xFFB294, 0xC95B40, 0xFFFFFF, 0xA8BCE0, 0xFFD23F, 0xFF9A2E, 0x4FDCFF, 0x5BF0A4, 0xFF5548, 0xB8283C, 0xB08CFF,
    0xD3DEEC, 0x8498BA, 0x5F8EE8, 0, 0, 0, 0xFF7E9C, 0xB9543C, 0x5CC86E, 0xA8693F, 0x5A4A1C, 0x343B52, 0x2F8F5B, 0xFFF3CC, 0xDCC58E, 0xD0641C, 0x8A5CE6, 0x5B36A8 }
  -- One colour family per kind of weather, so a glance at the clock already tells it.
  local family = { clear = { 0xFFFFFF, 0xBFE8FF, 0x3E8FC8 }, dusk = { 0xFFD9A0, 0xFFF1D4, 0xC8623C }, night = { 0x7480EE, 0xAEB8FF, 0x363C98 },
    cloudy = { 0xD6E0EE, 0xFFFFFF, 0x66789A }, rain = { 0x9CCBF5, 0xE0F2FF, 0x3A6C9C }, snow = { 0x5E8CF0, 0x8FB2FF, 0x2C4CA0 },
    storm = { 0x9C9CF0, 0xD2D2FF, 0x4A4A9C }, hot = { 0xFFC24A, 0xFFEAA8, 0xD0601E }, wind = { 0xF0C98A, 0xFFEBC8, 0x9A6430 }, lost = { 0xD48CFF, 0xF6DCFF, 0x5A2E92 } }
  local shade
  local function light(f, night)
    if shade == f .. tostring(night) then return end
    shade = f .. tostring(night)
    local c = family[f]
    base[DIG], base[EDGE], base[LOW] = c[1], c[2], 0
    for k = 0, 16, 8 do base[LOW] = base[LOW] | floor((c[1] >> k & 255) * 0.55 + (c[3] >> k & 255) * 0.45) << k end
    local k = night and 0.82 or 1
    for i, v in ipairs(base) do G.color(i, (v >> 16 & 255) * k, (v >> 8 & 255) * k, (v & 255) * k) end
    for i = 0, #base do                                    -- the same colours behind mist, for fog(): 32 and up thick, 64 and up thin
      local v = base[i] or 0
      for n, m in ipairs({ i == 0 and 0.55 or 0.76, 0.3 }) do G.color(n * 32 + i, lerp(v >> 16 & 255, 206, m) * k, lerp(v >> 8 & 255, 222, m) * k, lerp(v & 255, 244, m) * k) end
    end
  end

  ------------------------------------------------------------ bitmaps
  -- {f = blocks x,y,w,h ; t = exposed top edges x,y,w}, in cells
  local function shape(str)
    local rows, s = {}, { f = {}, t = {} }
    for r in str:gmatch("%d+") do rows[#rows + 1] = r end
    s.w, s.h = #rows[1], #rows
    local y = 1
    while y <= #rows do
      local e = y
      while e < #rows and rows[e + 1] == rows[y] do e = e + 1 end
      local x = 1
      while x <= s.w do
        local k, n = rows[y]:sub(x, x), x
        while n < s.w and rows[y]:sub(n + 1, n + 1) == k do n = n + 1 end
        if k ~= "0" then
          s.f[#s.f + 1] = { x - 1, y - 1, n - x + 1, e - y + 1, tonumber(k) }
          for i = x, n do
            if y == 1 or rows[y - 1]:sub(i, i) == "0" then
              local l = s.t[#s.t]
              if l and l[2] == y - 1 and l[1] + l[3] == i - 1 then l[3] = l[3] + 1 else s.t[#s.t + 1] = { i - 1, y - 1, 1 } end
            end
          end
        end
        x = n + 1
      end
      y = e + 1
    end
    return s
  end
  local function art(s, x, y, u, c1, c2, c3)
    for _, q in ipairs(s.f) do R(x + q[1] * u, y + q[2] * u, q[3] * u, q[4] * u, q[5] == 1 and c1 or q[5] == 2 and c2 or c3) end
  end
  -- Arcade digits, 10x17 cells: heavy strokes, clipped corners, the lower part in a darker tone.
  local D = {}
  do
    local o, f, lr, r, l, L, Rr, m = "0111111110", "1111111111", "1110000111", "0000000111", "1110000000", "0111111111", "1111111110", "0000111000"
    for d, rows in pairs({ [0] = { o, f, f, lr, lr, lr, lr, lr, lr, lr, lr, lr, lr, lr, f, f, o },
      { "0001111000", "0011111000", "0111111000", "0111111000", m, m, m, m, m, m, m, m, m, m, f, f, f },
      { Rr, f, f, r, r, r, r, L, f, Rr, l, l, l, l, f, f, f },
      { Rr, f, f, r, r, r, r, "0011111110", "0011111110", "0011111110", r, r, r, r, f, f, Rr },
      { lr, lr, lr, lr, lr, lr, lr, f, f, L, r, r, r, r, r, r, r },
      { f, f, f, l, l, l, l, Rr, f, f, r, r, r, r, f, f, Rr },
      { L, f, f, l, l, l, l, Rr, f, f, lr, lr, lr, lr, f, f, o },
      { f, f, f, r, r, r, r, "0000001111", "0000011110", "0000011100", "0000111100", m, m, m, m, m, m },
      { o, f, f, lr, lr, lr, lr, o, o, o, lr, lr, lr, lr, f, f, o },
      { o, f, f, lr, lr, lr, lr, f, f, L, r, r, r, r, f, f, Rr } }) do
      for y = 11, 17 do rows[y] = rows[y]:gsub("1", "2") end
      local g, t = shape(table.concat(rows, " ")), {}
      for _, q in ipairs(g.t) do if q[2] <= 2 or q[3] > 2 then t[#t + 1] = q end end      -- no glints on the small notches
      g.t = t; D[d] = g
    end
  end
  local SUN = shape("00111100 01111110 11111111 11111111 11111111 11111111 01111110 00111100")
  local MOON = shape("00111100 01111000 11110000 11110000 11110000 11111001 01111111 00111110")
  local CLOUD = shape("000011110000 001111111100 011111111110 111111111111 022222222220")
  local LEAF, MAPLE = shape("0110 1111 1121 0210"), shape("01110 11111 11211 01210 00200")
  local HEART = shape("01010 11111 01110 00100")
  local MARK = { ask = shape("01110 11011 00011 00110 00100 00000 00100"), waiting = shape("011 011 011 011 011 000 011"),
    done = shape("000000011 000000110 110001100 011011000 001110000 000100000"), error = shape("1100011 0110110 0011100 0011100 0110110 1100011") }
  local ZED = shape("1111 0010 0100 1111")
  local function cloud(x, y, u, c, d) art(CLOUD, x, y, u, c or WHITE, d or SOFT) end

  local TOP, BOT, CELL = 132, 200, 4                        -- the digits: where they begin and end, and their pixels
  local seed = {}
  for i = 1, 60 do seed[i] = { random(), random(), random() } end

  ------------------------------------------------------------ Clawd
  -- p: x centre, y feet, u unit, duck, sq, lean, dx, al/ar arm drop, lx2/rx2 arm reach, lx/ly gaze, eye (name or pair), walk
  --    turn: half turns on the spot, 1 shows his back; rot: quarter turns onto his side or head (no lean, no turn)
  --    sit: seconds, legs dangle over the edge (needs duck = 16); mouth: see MOUTH; brow = "angry"
  local MOUTH = { o = { { -5, -2, 10, 10 } }, flat = { { -8, 2, 16, 4 } }, smile = { { -10, 0, 4, 4 }, { -6, 4, 12, 4 }, { 6, 0, 4, 4 } }, sad = { { -10, 4, 4, 4 }, { -6, 0, 12, 4 }, { 6, 4, 4, 4 } } }
  local function clawd(p)
    local u, rot, phi = p.u or 8, (p.rot or 0) % 4, (p.turn or 0) * PI
    local k, x, y = u / 8, ev(p.x) - ev(7.5 * u) + (p.dx or 0), p.y
    local bot = y - 2 * u + (p.duck or 0)
    local top, ln = bot - 7 * u + (p.sq or 0), rot == 0 and p.lean or 0
    local h, mid, side, face = bot - top, x + 7.5 * u, sin(phi), cos(phi)
    local turned = abs(side) > 0.02 or face < 0
    local r = R
    if rot > 0 then                                    -- every part goes through here and is turned about his middle
      local oy, cy = (top + y) / 2, rot == 2 and (top + y) / 2 or y - 5.5 * u
      r = function(X, Y, w, l, c)
        local a, b = X - mid, Y - oy
        if rot == 1 then a, b, w, l = -(b + l), a, l, w elseif rot == 3 then a, b, w, l = b, -(a + w), l, w else a, b = -(a + w), -(b + l) end
        R(mid + a, cy + b, w, rot == 2 and l or min(l, y - cy - b), c)      -- on his side he lies on one arm
      end
    end
    for i, c in ipairs({ 3, 5, 9, 11 }) do
      if p.sit then
        local s = max(0, sin(p.sit * 3.2 + (i > 2 and 2.6 or 0) + i % 2 * 0.5)) * k
        R(x + c * u, bot, u, 2 * u + 2 - s * 8, DEEP); if s > 0.2 then R(x + c * u - 1, bot + 2 * u - 4 - s * 8, u + 2, 6 * k, BLUSH) end
      else
        local up = p.walk and (floor(p.walk * 9) + i) % 2 == 1 and u // 2 or 0
        r(x + c * u, bot - 2, u, y - bot + 2 - up, DEEP)
      end
    end
    local ax = ln * 0.55
    local al, ar, e1, e2 = top + 3 * u + (p.al or 0) * k, top + 3 * u + (p.ar or 0) * k, (p.lx2 or 0) * k, (p.rx2 or 0) * k
    local function arms(front)                         -- turned: they travel round the body, first the far one, later the near one
      for s = -1, 1, 2 do
        local X, Y = mid + ax + s * face * 6.5 * u - u, s < 0 and al or ar
        if (-s * side > 0.25) == front then
          if front then R(X - 2, Y, 2, 2 * u, DEEP) end
          R(X, Y, 2 * u, 2 * u, SKIN); R(X, Y + 2 * u - 2, 2 * u, 2, DEEP); if front then R(X, Y, 2 * u, 2, LITE) end
        end
      end
    end
    if turned then arms(false)
    else
      r(x + ax - e1, al, 2 * u + 2 + max(0, e1), 2 * u, SKIN); r(x + 13 * u - 2 + ax + min(0, e2), ar, 2 * u + 2 + max(0, e2), 2 * u, SKIN)
      if rot == 0 then R(x + ax - e1, al + 2 * u - 2, 2 * u + max(0, e1), 2, DEEP); R(x + 13 * u + ax + min(0, e2), ar + 2 * u - 2, 2 * u + max(0, e2), 2, DEEP) end
    end
    -- The side of the box: widest halfway round, gone face on and in profile. It is behind him while he faces us, ahead of him once we see his back.
    local sw = turned and ev(abs(side * face) * 4 * u) or 0
    local sx = x + (side * face < 0 and 13 * u - sw or 2 * u)
    if abs(ln) > 1 then
      for i = 0, 6 do
        local l, Y = ln * (7 - i) / 7, top + h * i / 7
        R(x + 2 * u + l, Y, 11 * u, h / 7 + 2, SKIN); if sw > 0 then R(sx + l, Y, sw, h / 7 + 2, DEEP) end
      end
      R(x + 2 * u + ln, top, 11 * u, 4, LITE)
    else
      r(x + 2 * u, top, 11 * u, h, SKIN)
      if sw > 0 then R(sx, top, sw, h, DEEP) end
      if rot % 2 == 0 then local z = rot == 2 and y - h or top; R(x + 2 * u, z, 11 * u, 4, LITE); R(x + 2 * u, z + h - 4, 11 * u, 4, DEEP)
      else local X = rot == 3 and mid - (y - top) / 2 or mid + (y - top) / 2 - h; R(X, y - 11 * u, h, 4, LITE); R(X, y - 4, h, 4, DEEP) end
    end
    local ey, ex = top + 2 * u + (p.ly or 0) * k, x + (p.lx or 0) * k + ln * 0.7
    local z = u >= 10 and 6 or max(2, u // 2)          -- pixel of the drawn-on eyes, always whole
    for j = 1, 2 do
      local e = type(p.eye) == "table" and p.eye[j] or p.eye
      local X, w = ex + (j == 1 and 4 or 10) * u, u
      if turned then                                   -- they slide round too, narrower near the edge, and are gone behind it
        local g = phi + (j == 1 and -0.577 or 0.577)
        if cos(g) <= 0.2 then e = "none" end
        w = max(4, u * min(1, cos(g) / 0.8)); X = clamp(ex + 7.5 * u + sin(g) * 5.5 * u - w / 2, x + 2 * u + ln * 0.7, x + 13 * u + ln * 0.7 - w)
      end
      local function px(l) for _, q in ipairs(l) do r(X + w / 2 - z / 2 + q[1] * z, ey + q[2] * z, z, z, 0) end end
      if e == "wide" then r(X - 2, ey - 4 * k, w + 4, 22 * k, 0); r(X, ey - 2 * k, 4, 4, WHITE)
      elseif e == "blink" then r(X, ey + 8 * k, w, 4 * k, 0)
      elseif e == "shut" then r(X - 4 * k, ey + 10 * k, w * 2, 4 * k, 0)
      elseif e == "half" then r(X, ey + 8 * k, w, u, 0)
      elseif e == "happy" then px({ { -2, 2 }, { -1, 1 }, { 0, 0 }, { 1, 1 }, { 2, 2 } })
      elseif e == "x" then px({ { -1, 0 }, { 1, 0 }, { 0, 1 }, { -1, 2 }, { 1, 2 } })
      elseif e == "dizzy" then local n = floor(p.t * 8) % 4; r(X - 4, ey, w + 8, 2 * u, 0); r(X - 2 + ((n == 1 or n == 2) and 6 or 0), ey + 2 + (n > 1 and 6 or 0), 6, 6, WHITE)
      elseif e ~= "none" then r(X, ey, w, 2 * u, 0) end
      if p.brow and e ~= "none" then for i = -1, 1 do r(X + w / 2 - z / 2 + i * z, ey - 10 * k + (j == 1 and i or -i) * 4 * k, z, 4 * k, DEEP) end end
    end
    if turned then arms(true) end
    if p.mouth and face > 0.4 then for _, q in ipairs(MOUTH[p.mouth]) do r(mid + ln * 0.8 + ((p.lx or 0) + q[1]) * k + side * 5.5 * u, ey + 2 * u + (4 + q[2]) * k, q[3] * k, q[4] * k, 0) end end
    local B = { x = x, top = top, bot = bot, ey = ey, ex = ex, L = x + 2 * u + ln, R = x + 13 * u + ln, al = al, ar = ar, cx = mid + ln, k = k, u = u, side = side, face = face, rot = rot }
    if rot % 2 == 1 then B.top, B.bot, B.L, B.R = y - 11 * u, y, mid - h / 2, mid + h / 2 end
    return B
  end

  local feast = festivals.scenes({ kit = kit, moon = moon, R = R, art = art, shape = shape, seed = seed, TOP = TOP, BOT = BOT, C = { WHITE = WHITE, SOFT = SOFT, GOLD = GOLD, AMBER = AMBER, CYAN = CYAN, MINT = MINT, RED = RED, WINE = WINE,
    BLUE = BLUE, PINK = PINK, LEAFY = LEAFY, PINE = PINE, WOOD = WOOD, RUST = RUST, GRAPE = GRAPE, PLUM = PLUM, CREAM = MOONLIT, TAN = CRATER, STEEL = STEEL, SLATE = SLATE, SOOT = SOOT } })

  ------------------------------------------------------------ clock: the stage he stands on
  local DX, COLON = { 54, 104, 174, 224 }, { { 152, TOP + 16 }, { 152, TOP + 44, true } }
  local dg = {}
  for i = 1, 4 do dg[i] = { t = -9 } end
  -- dip: how far each digit sinks under his feet; gold: { [i] = true }, the digits that light up; dots: { { x, y, dark }, ... } instead of the colon, while he borrows one
  local function digits(now, t, sink, snow, dip, dots, gold)
    local set = { now.hour // 10, now.hour % 10, now.min // 10, now.min % 10 }
    local HUE, DARK = GOLD, AMBER
    if gold and shade:find("^hot") then HUE, DARK = CYAN, BLUE end      -- gold would not show there
    local function cut(x, y, w, h, c) if y < BOT then R(x, y, w, min(h, BOT - y), c) end end
    for i, g in ipairs(dg) do
      if g.v ~= set[i] then g.old = g.v; g.v = set[i]; g.t = g.old and t or -9 end
      local a, v, o = t - g.t, g.v, 0
      if a < 0.16 then v = g.old; o = 90 * a / 0.16 elseif a < 0.6 then local q = (a - 0.16) / 0.44; o = 90 * (1 - (1 + 2.4 * (q - 1) ^ 3 + 1.4 * (q - 1) ^ 2)) end
      o = ev(o + (dip and dip[i] or 0) + clamp(sink * 1.45 - (i - 1) * 0.15, 0, 1) * 90)
      if o < 70 then
        local x, y, lit = DX[i], TOP + o, gold and gold[i]
        for _, q in ipairs(D[v].f) do cut(x + q[1] * CELL, y + q[2] * CELL, q[3] * CELL, q[4] * CELL, q[5] == 1 and (lit and HUE or DIG) or lit and DARK or LOW) end
        for _, q in ipairs(D[v].t) do
          local X, Y, w = x + q[1] * CELL, y + q[2] * CELL, q[3] * CELL
          if not snow then cut(X, Y, w, 4, lit and WHITE or EDGE)
          elseif q[3] > 2 then
            cut(X - 2, Y - 4, w + 4, 8, WHITE)
            for k = 0, w // 12 - 1 do cut(X + k * 12, Y + 4, 6, k % 2 == 0 and 4 or 2, WHITE) end      -- icicles
          end
        end
      end
    end
    local o = sink * 90
    for _, q in ipairs(dots or t % 1 < 0.55 and COLON or {}) do cut(q[1], q[2] + o, 12, 12, q[3] and LOW or DIG); cut(q[1], q[2] + o, 12, 4, q[3] and DIG or EDGE) end
  end
  -- repaint part of one digit (pixels from its top left corner), e.g. to dirty it
  local function cells(i, x, w, y, h, c)
    local v = dg[i].v
    if not v then return end
    for _, q in ipairs(D[v].f) do
      local x0, y0 = max(q[1] * CELL, x), max(q[2] * CELL, y)
      R(DX[i] + x0, TOP + y0, min((q[1] + q[3]) * CELL, x + w) - x0, min((q[2] + q[4]) * CELL, y + h) - y0, c)
    end
  end
  local function over_digit(x) for _, d in ipairs(DX) do if x >= d and x < d + 40 then return true end end return x >= 152 and x < 164 end

  ------------------------------------------------------------ weather acts
  local function rain(t, n, cover, c)
    for i = 1, n do
      local q = seed[i]
      local x = 22 + q[1] * 276
      local hit = cover and x > cover[1] and x < cover[2] and cover[3] or over_digit(x) and TOP or BOT
      local p = (t * (1.1 + q[2] * 0.5) * (BOT / hit) ^ 0.5 + q[3]) % 1 * 1.1
      local y = 14 + p * (hit - 14)
      if y < hit - 10 then R(x, y, 2, 10, c) elseif y >= hit then R(x - 4, hit - 4, 2, 2, c); R(x + 4, hit - 6, 2, 2, c) end
    end
  end
  local HOME = 212
  local WX = {}
  WX.clear = {
    back = function(t)
      local f = floor(t * 2) % 2
      art(SUN, 42, 24, 6, GOLD)
      for _, q in ipairs(f == 1 and { { 64, 14, 4, 6 }, { 64, 76, 4, 6 }, { 30, 46, 8, 4 }, { 94, 46, 8, 4 } } or { { 34, 18, 6, 6 }, { 92, 18, 6, 6 }, { 34, 72, 6, 6 }, { 92, 72, 6, 6 } }) do R(q[1], q[2], q[3], q[4], AMBER) end
    end,
    pose = function(t)
      local c = t % 18
      local P = { x = HOME, eye = blink(t), sq = sin(t * 2.6) > 0.2 and 2 or 0 }
      if c > 7 and c < 9.6 then P.x = lerp(HOME, 102, (c - 7) / 2.6); P.walk = t elseif c >= 9.6 and c < 14.6 then P.x = 102
      elseif c >= 14.6 and c < 17.2 then P.x = lerp(102, HOME, (c - 14.6) / 2.6); P.walk = t end
      P.sip = not P.walk and c % 4.6 > 2.6 and c % 4.6 < 3.9
      P.ar = P.sip and -6 or 8
      return P
    end,
    front = function(t, B, P)
      local x, y, cx, cy = B.ex, B.ey + (P.slip or 0), B.x + (P.sip and 96 or 112), B.ar - 14
      if B.rot > 0 then cx, cy = B.R + 20, B.top + 8      -- sent flying: the drink sails along, black glasses would not show against the sky
      elseif B.face < 0.99 then
        R(B.L, y - 2, 88, 4, 0); x, cx = x + B.side * 30, B.cx - 8 + B.face * 60        -- the strap; the drink goes round with his hand
      end
      if B.rot == 0 and B.face > 0.5 and not P.bare then
        local k = P.askew or 0
        if k == 0 then R(x + 24, y - 2, 72, 4, 0) else R(x + 24, y - 2 + k, 36, 4, 0); R(x + 60, y - 2 - k, 36, 4, 0) end
        R(x + 24, y - 2 + k, 28, 20, 0); R(x + 68, y - 2 - k, 28, 20, 0)
        local g = t % 4 * 60
        if g < 20 then R(x + 28 + g, y + 4, 4, 4, WHITE); R(x + 74 + g, y + 4, 4, 4, WHITE) end
        R(x + 28, y + 2 + k, 4, 2, SOFT); R(x + 72, y + 2 - k, 4, 2, SOFT)
      end
      if B.side > 0 and abs(B.face) < 0.7 then return end                                -- behind his back
      R(cx + 8, cy - 10, 2, 12, RED); R(cx, cy, 16, 18, CYAN); R(cx + 2, cy + (P.sip and 8 or 4), 12, P.sip and 8 or 12, AMBER)
    end }
  WX.partly = { back = function(t) WX.clear.back(t); cloud(66 + sin(t * 0.4) * 8, 54, 6) end,
    pose = function(t) return { x = HOME, eye = blink(t), sq = sin(t * 2.4) > 0.2 and 2 or 0, lx = t % 9 > 6 and -6 or t % 9 > 3 and 4 or 0, ly = t % 9 > 6 and -4 or 0 } end }
  WX.cloudy = { back = function(t) cloud(34 + sin(t * 0.35) * 8, 24, 8); cloud(100 - sin(t * 0.3) * 8, 52, 5, STEEL, SLATE) end,
    pose = function(t) local P = WX.partly.pose(t); if t % 12 > 9 then P.ar = -14 + sin(t * 10) * 4; P.eye = "happy" end return P end }
  WX.fog = { back = WX.cloudy.back, pose = WX.partly.pose,
    fall = function(t) for i = 0, 4 do R(30 + sin(t * 0.3 + i * 1.7) * 22 + i % 2 * 70, 96 + i * 20, 120, 4, i % 2 == 0 and STEEL or SLATE) end end }
  WX.rain = {
    back = function(t) cloud(26 + sin(t * 0.4) * 6, 20, 8, STEEL, SLATE); cloud(96 - sin(t * 0.3) * 6, 14, 5, SOFT, SLATE) end,
    pose = function(t)
      local c = t % 6.5
      local feel = c > 3 and c < 5
      return { x = 208, ar = -14, al = feel and -4 + sin(t * 9) * 2 or 6, lx2 = feel and 8 or 0, lx = feel and -8 or 0, eye = blink(t), sq = sin(t * 2) > 0.3 and 2 or 0 }
    end,
    front = function(t, B, P)
      local x, y = B.cx, B.top - 38 + (P.low or 0)
      if P.furled then layer(9); rain(t, 34, { B.L, B.R, B.top }, CYAN); return end      -- a gesture has it in hand
      R(B.R + 6, y + 24, 4, B.ar - y - 16, WHITE)
      if P.out then R(x - 2, y + 28, B.R + 12 - x, 4, WHITE) end                 -- the stick is bent too
      for i, w in ipairs({ 44, 88, 116, 136, 148 }) do
        local Y = y + (P.out and 4 - i or i - 2) * 8 - 4
        R(x - w / 2, Y, w, 8, RED)
        for k = -1, 1 do                                   -- three white panels go round, at rest only the middle one is in front
          local g = ((P.spin or 0) + k / 3) * 2 * PI; local c = cos(g)
          if c > 0 then local l, r = max(-w / 2, sin(g) * w / 2 - w * 0.17 * c), min(w / 2, sin(g) * w / 2 + w * 0.17 * c); R(x + l, Y, r - l, 8, WHITE) end
        end
      end
      if not P.out then for k = 0, 2 do R(x - 60 + k * 49, y + 28, 22, 4, WINE) end; R(x - 2, y - 18, 4, 6, WHITE) end
      layer(9); rain(t, 34, { x - 78, x + 76, y - 2 }, CYAN)
    end }
  WX.drizzle = { back = WX.rain.back, pose = WX.rain.pose, front = WX.rain.front }
  -- He has no neck, so it is slung across him: high on the left, the knot low on the right, both ends hanging outside his legs.
  -- Striped and nothing red, or it looks like a mouth.
  local function scarf(t, B, shake)
    local x, drop = B.L - (B.L - B.x - 2 * B.u) * 0.8, clamp(B.bot - B.top - 42, 4, 12)      -- flatter when he is squashed, to stay off his eyes
    local s = shake and floor(t * 20) % 2 * 8 - 4 or floor(sin(t * 2.2) * 1.4 + 0.5) * 2
    local function edge(X) return B.bot - 10 - drop * (92 - X) / 96 end                      -- its upper edge
    local k = edge(85)
    R(x + 90, k + 16, 12, 6, PINE); R(x + 90 + s, k + 22, 12, 4, PINE)                       -- the end behind
    R(x + 80, k + 16, 12, 6, LEAFY); R(x + 80 + s, k + 22, 12, 4, WHITE); R(x + 80 + s, k + 26, 12, 4, LEAFY)      -- the end in front
    for i = 0, 1 do R(x + 80 + s + i * 8, k + 30, 4, 4, LEAFY) end
    for i = 0, 9 do
      local X, y, w = i * 8 - 4, edge(i * 8), i % 2 == 1
      R(x + X, y, 8, 16, w and WHITE or LEAFY); R(x + X, y + 14, 8, 2, w and SOFT or PINE)
    end
    R(x + 76, k - 2, 18, 20, PINE); R(x + 78, k - 2, 14, 18, LEAFY)                          -- the knot
    B.chin = edge(44)
  end
  WX.snow = { cap = true,
    back = function(t) cloud(34 + sin(t * 0.3) * 6, 22, 7); cloud(112, 16, 4, STEEL, SLATE) end,
    pose = function(t)
      local c = t % 9
      local sh, b = c > 8, c % 2.6 < 0.5
      return { x = HOME, dx = sh and (floor(t * 20) % 2 * 8 - 4) or b and floor(t * 18) % 2 * 2 or 0, al = 10, ar = 10, eye = sh and "x" or blink(t), sq = 2, jolt = sh }
    end,
    front = function(t, B)
      local c = t % 9
      local h = c > 8 and 0 or floor(c * 1.1) * 2
      if h > 0 and B.hat then R(B.L + 38, B.top - 24 - h // 4 * 2, 20, h // 4 * 2, WHITE)      -- it settles on the hat instead
      elseif h > 0 then R(B.L + 4, B.top - h, 80, h, WHITE); if h > 8 then R(B.L + 16, B.top - h - 4, 52, 4, WHITE) end end
      if c > 8 then for i = 1, 12 do local a, q = PI * (1 + seed[i][1]), (c - 8) * (60 + seed[i][2] * 50); R(B.cx + cos(a) * (30 + q), B.top + sin(a) * q + (c - 8) ^ 2 * 90, 6, 6, WHITE) end end
      B.scarf = function() scarf(t, B, c > 8) end; B.scarf()
      local p = t % 2.6
      if p < 1.1 then R(B.L - 26 - p * 14, B.ey + 12 - p * 8, p < 0.6 and 8 or 4, p < 0.6 and 6 or 4, SOFT) end
      layer(9); WX.snow.fall(t)
    end,
    fall = function(t)
      for i = 1, 34 do local q = seed[i]; R(20 + (q[1] * 280 + sin(t * 0.9 + i) * 9) % 280, 12 + (q[2] * 190 + t * (16 + q[3] * 20)) % 190, i % 3 == 0 and 2 or 4, i % 3 == 0 and 2 or 4, WHITE) end
    end }
  -- One bolt close by, two flickers far away, and time in between to do something else. Seconds since the bolt.
  local function strike(t) return t > 1 and t % 12 or 5 end
  WX.storm = {
    back = function(t, calm)
      local c = calm and 5 or strike(t)
      local on, far = c < 0.1 or c > 0.2 and c < 0.28, c > 7 and c < 7.12 or c > 9.6 and c < 9.7 or c > 9.8 and c < 9.88
      cloud(24, 16, 9, on and WHITE or SLATE, on and SOFT or BLUE); cloud(108, 12, 6, on and WHITE or far and STEEL or SLATE, (on or far) and SOFT or BLUE)
      if c < 0.34 then for _, q in ipairs({ { 76, 58, 12, 14 }, { 68, 70, 12, 12 }, { 60, 80, 26, 8 }, { 70, 88, 12, 12 }, { 62, 98, 12, 12 }, { 56, 108, 8, 14 } }) do R(q[1], q[2], q[3], q[4], on and WHITE or GOLD) end end
    end,
    pose = function(t)
      local c = strike(t)
      if c < 0.45 then return { x = HOME, up = 30 * sin(c / 0.45 * PI), eye = "wide", al = -24, ar = -24, jolt = true } end
      if c < 2.9 then return { x = HOME, duck = 16, sq = 12, eye = "none", al = -12, ar = -12, lx2 = -18, rx2 = -18, dx = floor(t * 18) % 2 * 2, scared = 1, jolt = true } end
      if c < 4.1 then return { x = HOME, duck = 8, sq = 6, eye = { "open", "none" }, lx = -4, al = 2, ar = -8, rx2 = -18, scared = 2, jolt = true } end
      if c > 7 and c < 7.7 or c > 9.6 and c < 10.4 then return { x = HOME, eye = "wide", lx = -6, ly = -4, sq = 6, dx = floor(t * 18) % 2 * 2 } end      -- was that another one?
      return { x = HOME, eye = blink(t), lx = c > 5.4 and c < 6.4 and 5 or -6, ly = -4, sq = 2 }
    end,
    front = function(t, B, P)
      if P.scared then if P.scared == 1 then R(B.x + 24, B.ey, 22, 18, BLUSH) end; R(B.x + 76, B.ey, 22, 18, BLUSH) end
      layer(9); rain(t * 1.3, 34, nil, BLUE)
    end }
  WX.wind = {
    back = function(t) cloud(24 + (t * 40) % 200, 20, 5, STEEL, SLATE); for i = 1, 6 do local q = seed[i]; R(20 + (t * (200 + i * 23) + i * 97) % 240, 24 + i * 24, 30 + i * 5, 2, SOFT) end end,
    pose = function(t)                                     -- two rounds of gusts, each with a leaf, then the wind lets up for six seconds
      local k = 1 - kit.span(t % 18, 11, 11.6, 17.4, 18)
      local g, c = (0.6 + 0.4 * sin(t * 1.7)) * k, t % 6
      if k < 0.5 then return { x = 206 + g * 10, lean = -6 - g * 12, eye = blink(t), lx = c > 2 and c < 4 and -6 or 0, al = g * -6, ar = -4, sq = sin(t * 2.4) > 0.2 and 2 or 0 } end
      return { x = 206 + g * 10, lean = -6 - g * 12, eye = (c > 2 and c < 3.3 or g > 0.75) and "x" or "half", al = g * -6, ar = -4, dx = floor(t * 14) % 2 * 2, walk = g > 0.8 and t or nil, busy = true, leaf = c > 1.6 and c < 3.6 and t % 18 < 12 }
    end,
    front = function(t, B, P)
      local c = t % 6
      if P.leaf then
        local x, y = B.ex + 30, B.ey - 10
        if c <= 2 then x = lerp(20, x, (c - 1.6) / 0.4) elseif c >= 3.3 then x = x + (c - 3.3) * 160; y = y - (c - 3.3) * 70 end
        art(MAPLE, x, y, 8, AMBER, WINE)
      end
      layer(9); WX.wind.fall(t)
    end,
    fall = function(t)
      for i = 1, 8 do local q = seed[i]; art(LEAF, 20 + (t * (120 + q[1] * 90) + q[2] * 280) % 270, 24 + q[3] * 160 + sin(t * 5 + i) * 12, i % 3 == 0 and 4 or 2, i % 2 == 0 and AMBER or RED, WINE) end
    end }
  WX.fog.front = WX.fog.fall
  WX.hot = {
    back = function(t) local g = floor(t * 2) % 2; art(SUN, 32 - g * 4, 18 - g * 4, 9 + g, AMBER); art(SUN, 44, 30, 6, GOLD)
      for i = 0, 3 do for k = 0, 3 do R(134 + i * 34 + sin(t * 4 + k * 1.4 + i) * 4, 20 + k * 10 + i % 2 * 8, 4, 8, AMBER) end end end,
    pose = function(t)
      local c = t % 20 - 9                                 -- so far he only pants; then he melts
      if c < 0 then return { x = HOME, sq = 4 + floor(sin(t * 7) + 0.5) * 2, al = 6, ar = 6, eye = t % 5 < 2.4 and "half" or blink(t), ly = 2, pant = t % 5 < 2.4 } end
      local m = c < 1.2 and 0 or c < 4.5 and 1 - (1 - (c - 1.2) / 3.3) ^ 3 or c < 9.6 and 1 or c < 9.9 and 1 - (c - 9.6) / 0.3 or 0
      return { x = HOME, up = c > 9.7 and c < 10.3 and 24 * sin((c - 9.7) / 0.6 * PI) or 0, duck = m * 16, sq = m * 26, al = m * 8, ar = m * 8, eye = m > 0.1 and "half" or blink(t), ly = m * 2, melt = m, busy = true }
    end,
    front = function(t, B, P)
      local m = P.melt or 0
      if P.cool then return end                            -- he has found himself something better, see moves.lua
      if m > 0.15 then
        R(B.x + 4 - m * 14, TOP - m * 10, 112 + m * 28, m * 10 + 2, SKIN)
        for _, q in ipairs({ { -6, 22, 0 }, { 24, 10, 1.2 }, { 56, 26, 0.5 }, { 92, 12, 2 }, { 114, 24, 1.6 } }) do local l = q[2] * m * (0.85 + 0.15 * sin(t * 1.5 + q[3])); R(B.x + q[1], TOP, 8, l, SKIN); R(B.x + q[1] - 1, TOP + l - 4, 10, 6, DEEP) end
      end
      for k = 0, 1 do local p = (t * 0.7 + k * 0.5) % 1; R(k == 1 and B.R - 14 or B.L + 6, B.top + 4 + p * 26, 4, 8, CYAN) end
      if m > 0.6 or P.pant and P.eye == "half" then local o = floor(t * 3) % 2; R(B.cx - 6, B.ey + 20, 12, 4 + o * 2, 0); R(B.cx - 4, B.ey + 24 + o * 2, 8, 4, PINK) end
    end }
  local function stars(t) for i = 1, 14 do local q = seed[i]; if sin(t * (0.6 + q[1]) + i * 2) > -0.5 then local z = i % 4 == 0 and 4 or 2; R(24 + q[2] * 268, 16 + q[3] * 100, z, z, SOFT) end end end
  local disc, quarter
  local function wax(p) local k = moon.step(p); if k ~= quarter then quarter, disc = k, shape(moon.rows(k)) end end      -- a new picture only every few days
  WX.night = {
    back = function(t)
      stars(t); art(disc, 48, 26, 4, MOONLIT, CRATER, SOOT)
      local c = t % 8
      if c > 5 and c < 5.6 then local q = (c - 5) / 0.6; for k = 0, 4 do R(280 - q * 160 + k * 7, 16 + q * 60 - k * 2.4, k > 0 and 4 or 6, k > 0 and 2 or 4, WHITE) end end
    end,
    pose = function(t) return { x = HOME, eye = blink(t), lx = -6, ly = -4, sq = sin(t * 2) > 0.2 and 2 or 0 } end }
  local function nightcap(x, y, f)                         -- x: his left side, y: the top of his head, f: how far the bobble hangs
    local c = feast.cap() or BLUE
    R(x + 18, y - 6, 54, 8, WHITE); R(x + 22, y - 14, 46, 8, c); R(x + 30, y - 22, 38, 8, c); R(x + 44, y - 28, 34, 8, c); R(x + 70, y - 26 + f, 14, 10, c); R(x + 78, y - 20 + f, 10, 10, WHITE)
  end
  local function laptop(x, h, dy)                          -- from behind, h: how far the lid is up, 40 is open
    local y = TOP + (dy or 0)
    R(x - 38, y - 4 - h, 76, h, STEEL); R(x - 34, y - h, 68, h - 8, SLATE); if h > 30 then R(x - 6, y - h + 10, 12, 12, WHITE) end
    R(x - 50, y - 4, 100, 4, WHITE)
  end
  local SLEEP = {
    pose = function(t) return { x = HOME, duck = 16, sq = sin(t * 1.4) > 0 and 4 or 0, al = 14, ar = 14, eye = "shut" } end,
    front = function(t, B)
      local y, f = B.top, sin(t * 1.4) > 0 and 2 or 0
      nightcap(B.L, y, f)
      layer(9)
      for k = 0, 2 do local p = (t * 0.26 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 6 - p * 60, y - 6 - p * 52, p < 0.35 and 2 or p < 0.7 and 4 or 6, SOFT) end end
    end }

  -- No weather to be had: a game world whose map never loaded. Clawd bumps a mystery block
  -- for some weather and keeps getting the wrong thing.
  local PLANET = shape("0001111000 0111111110 0111111110 1111111111 1111111111 1111111111 1111111111 0111111110 0111111110 0001111000")
  local FISH, DUCK = shape("0001111000 0111111101 1311111111 1111111111 0111111101 0002222000"), shape("0011110000 0013110000 2211110000 0011110001 0111111111 0111221111 0011111110")
  local CACTUS = shape("00011000 01011000 01011010 01111010 00011110 00011000 02222220 00222200")
  local GIFT = {
    function(x, y, t) local f = floor(t * 6) % 2; art(FISH, x - 20, y - 24 - f * 6, 4, CYAN, BLUE, 0) end,
    function(x, y, t) art(DUCK, x - 20, y - 28 - floor(t * 3) % 2 * 2, 4, GOLD, AMBER, 0) end,
    function(x, y) art(CACTUS, x - 16, y - 32, 4, LEAFY, WOOD) end,
    function(x, y, t) clawd({ x = x, y = y, u = 4, eye = "open", lx = 6, ly = -4, lean = sin(t * 2.4) * 6 }) end,
  }
  local function tiles(x, y, w, h, n) for j = 0, h - 1 do for i = 0, w - 1 do if (i + j + n) % 2 == 0 then R(x + i * 8, y + j * 8, 8, 8, PINK) else R(x + i * 8, y + j * 8, 8, 8, SOOT) end end end end
  local function planet(t, x, y)
    y = y + sin(t * 0.7) * 4
    art(PLANET, x, y, 5, VIOLET); R(x + 12, y + 10, 10, 6, PINK); R(x + 6, y + 34, 18, 4, PINK)
    tiles(x + 28, y + 26, 3, 3, floor(t * 1.5) % 2)                     -- the corner that never loaded
    R(x - 16, y + 26, 20, 4, GOLD); R(x - 4, y + 22, 58, 4, GOLD); R(x + 48, y + 18, 22, 4, GOLD)
  end
  local LOOP = 12
  WX.lost = {
    back = function(t)
      -- rain that has its gravity upside down
      for i = 1, 16 do local q = seed[i]; R(22 + q[1] * 276, TOP - 6 - (t * (14 + q[2] * 22) + q[3] * 112) % 112, 2, i % 3 == 0 and 8 or 4, i % 2 == 0 and CYAN or PINK) end
      planet(t, 44, 22)
      local k = floor(t / 1.3)
      tiles(268 + k * 7 % 3 * 8, 92 - k * 5 % 4 * 8, 2, 1, k % 2)
    end,
    pose = function(t)
      local c = t % LOOP
      local P = { x = 190, eye = blink(t), sq = sin(t * 2.4) > 0.2 and 2 or 0 }
      if c < 2.4 then P.lean = c < 1.2 and -10 or 10; P.lx, P.ly = c < 1.2 and -6 or 6, -6
      elseif c < 2.8 then P.sq = 10; P.ly = -6
      elseif c < 3.4 then P.up = 26 * sin((c - 2.8) / 0.6 * PI); P.al, P.ar = -26, -26; P.ly = -6
      elseif c < 5 then P.eye = "wide"; P.lx = -6; P.ly = c < 4 and -4 or 4
      elseif c < 6.6 then P.eye = "half"; P.lx, P.ly = -8, 4; P.lean = -8
      elseif c < 7.8 then P.eye = "blink"; P.al, P.ar = -14, -14; P.sq = 0
      elseif c < 9 then P.eye = "wide"; P.lx = -8
      else P.lean = 8; P.lx, P.ly = 4, -4; P.ar = -26 + floor(t * 9) % 2 * 6; P.rx2 = -8 end
      return P
    end,
    front = function(t, B)
      local c, n = t % LOOP, floor(t / LOOP) % #GIFT + 1
      -- mystery block, dull once it has been hit
      local used = c > 3.05 and c < 10.4
      local y = min((B.hat and 10 or 16) - (c > 3.05 and c < 3.3 and 6 or 0), B.top - 26)
      R(178, y, 24, 24, used and WOOD or VIOLET); R(178, y, 24, 2, used and AMBER or WHITE); R(178, y + 22, 24, 2, used and WINE or BLUE)
      if not used then art(MARK.ask, 185, y + 5, 2, t % 1 < 0.5 and GOLD or WHITE) end
      if c > 3.05 and c < 8.8 then
        local q = clamp((c - 3.05) / 0.9, 0, 1)
        local x, z = lerp(170, n == 4 and 88 or 104, q), lerp(44, TOP, q) - 90 * q * (1 - q)
        if c < 7.8 or floor(t * 12) % 2 == 0 then GIFT[n](x, z, t) end
        if c > 7.8 then tiles(x - 20 + floor(t * 9) % 3 * 8, z - 32 + floor(t * 7) % 3 * 8, 3, 1, 0) end
      end
      if c < 2.4 or c > 5 and c < 6.6 or c > 9 then art(MARK.ask, 256, 36 - floor(t * 3) % 2 * 4, 4, GOLD) end
    end }

  -- What an outfit needs him for, see gestures.lua. A sky that is not listed keeps all of him busy.
  for k, busy in pairs({ clear = { face = true, right = true }, partly = {}, cloudy = {}, fog = {}, night = {}, rain = { right = true, head = true }, drizzle = { right = true, head = true }, snow = { head = true }, storm = {}, wind = {}, hot = {} }) do WX[k].busy = busy end
  WX.rain.room, WX.drizzle.room = -4, -4                    -- as tall as he can get before the umbrella leaves the screen

  ------------------------------------------------------------ idle stories
  local acts, timed = dofile(dir .. "/skits.lua")({ kit = kit, clawd = clawd, fog = fog, dir = dir, sleep = SLEEP, nightcap = nightcap, laptop = laptop, R = R, art = art, shape = shape, seed = seed, cells = cells, layer = layer, digit = function(i) return dg[i].v end, DX = DX, TOP = TOP, HOME = HOME,
    C = { DIG = DIG, EDGE = EDGE, WHITE = WHITE, SOFT = SOFT, GOLD = GOLD, AMBER = AMBER, CYAN = CYAN, MINT = MINT, RED = RED, WINE = WINE, STEEL = STEEL, SLATE = SLATE, BLUE = BLUE,
      PINK = PINK, SKIN = SKIN, DEEP = DEEP, LITE = LITE, VIOLET = VIOLET, LEAF = LEAFY, WOOD = WOOD, BEAM = BEAM, SOOT = SOOT } })
  local direct = dofile(dir .. "/director.lua")
  local director = direct(acts, random, { timed = timed })
  H.playing, H.recent = director.playing, director.recent

  ------------------------------------------------------------ between stories
  local clock, sky = 0, nil                                -- this frame's time and sky
  local moves = dofile(dir .. "/moves.lua")({ kit = kit, R = R, art = art, shape = shape, layer = layer, laptop = laptop, TOP = TOP, HOME = HOME, time = function() return clock end, strike = function() return strike(clock) end, colon = function() return clock % 1 < 0.55 end, starry = function() return sky == "night" end,
    C = { WHITE = WHITE, SOFT = SOFT, GOLD = GOLD, CYAN = CYAN, MINT = MINT, RED = RED, WINE = WINE, STEEL = STEEL, SLATE = SLATE, BLUE = BLUE, PINK = PINK, AMBER = AMBER, VIOLET = VIOLET, WOOD = WOOD, SKIN = SKIN, DEEP = DEEP, SOOT = SOOT } })

  ------------------------------------------------------------ what Claude is up to
  local ACT = {
    thinking = { pose = function(t) return { x = 214, eye = blink(t), lx = 4, ly = -4, ar = -10 + sin(t * 2) * 3, rx2 = -4, sq = sin(t * 2.4) > 0.2 and 2 or 0 } end,
      front = function(t, B)
        layer(8)
        local x, y = B.L - 92, max(6, B.top - 46) + (sin(t * 2) > 0 and 2 or 0)      -- not off the screen when he hops
        R(x - 4, y, 84, 32, 0); R(x, y - 4, 76, 40, 0)
        R(x, y + 4, 76, 24, WHITE); R(x + 4, y, 68, 32, WHITE); R(x + 4, y + 28, 68, 4, SOFT)
        for k = 0, 2 do R(x + 13 + k * 20, y + 11 - floor(max(0, sin(t * 4.5 - k * 0.9)) * 3) * 2, 10, 10, VIOLET) end
        R(B.L - 20, B.top - 10, 10, 10, WHITE); R(B.L - 8, B.top + 2, 6, 6, WHITE)
      end },
    working = moves.work.pen }
  -- Alerts: the clock sinks and he walks up close (bigger units, same crisp grid).
  local EV = {
    waiting = { c = GOLD, pose = function(t) local c = t % 1.8; return { x = 116, up = c < 0.6 and 18 * abs(sin(c / 0.3 * PI)) or 0, ar = floor(t * 6) % 2 == 1 and -34 or -22, rx2 = 2, lx = 4, ly = -2, eye = blink(t) } end },
    done = { c = MINT, pose = function(t) local c = t % 0.9 / 0.9; local u = c < 0.75 and 4 * (c / 0.75) * (1 - c / 0.75) or 0; return { x = 116, up = u * 34, al = u > 0.05 and -34 or -10, ar = u > 0.05 and -34 or -10, eye = "happy", sq = c > 0.75 and 6 or 0 } end },
    error = { c = RED, pose = function(t) return { x = 116, eye = "x", duck = 8, sq = 10 + sin(t * 3) * 3, al = 12, ar = 12, dx = t % 1.2 < 0.3 and floor(t * 24) % 2 * 6 - 3 or 0 } end } }

  local progress = dofile(dir .. "/progress.lua")({ kit = kit, R = R, art = art, shape = shape, clawd = clawd, laptop = laptop, MARK = MARK, TOP = TOP, BOT = BOT, HOME = HOME,
    C = { WHITE = WHITE, SOFT = SOFT, GOLD = GOLD, AMBER = AMBER, CYAN = CYAN, MINT = MINT, RED = RED, WINE = WINE, STEEL = STEEL, SLATE = SLATE, BLUE = BLUE, PINK = PINK, SKIN = SKIN, DEEP = DEEP, LITE = LITE, WOOD = WOOD, SOOT = SOOT } })
  for name, a in pairs(progress.acts) do if a.alert then EV[name] = a else ACT[name] = a end end

  ------------------------------------------------------------ pages
  local TINT = { idle = SOFT, thinking = VIOLET, working = CYAN, compact = AMBER, background = VIOLET, waiting = GOLD, done = MINT, error = RED, cancelled = SOFT }
  local function left(s, x, y, c) text(s, x + G.width(s), y, c) end
  local function right(s, x, y, c) text(s, x - G.width(s), y, c) end
  -- A name too long for its box scrolls. It starts from the beginning when it changes, or comes into view (where: which page), not when it only moves.
  local rolls = setmetatable({}, { __mode = "k" })            -- session -> { name, page, when it started, when it was last drawn }
  local function marquee(who, where, s, x0, x1, y, c, t)
    local box = x1 - x0
    if s == "" or box <= 0 then return end
    local w = G.width(s) * 2
    if w <= box then hi.text_clip(s, x0, y, x0, x1, c); return end
    local r = rolls[who]
    if not r or r.s ~= s or r.where ~= where or t - r.at > 1 then r = { s = s, where = where, from = t }; rolls[who] = r end
    r.at = t
    local period = w + 36
    local phase = (t - r.from) % (1.2 + period / 32)
    local off = phase > 1.2 and floor((phase - 1.2) * 16) * 2 or 0
    local x = x0 - off
    hi.text_clip(s, x, y, x0, x1, c)
    if x + period < x1 then hi.text_clip(s, x + period, y, x0, x1, c) end
  end
  local function small(t, p) p.u = 4; p.x, p.y = p.x or 160, p.y or 214; local B = clawd(p); if feast.hatted() then feast.hat(B, t) end return B end
  local function page_todo(t)
    local l, n, L = store.todos, 0, lang.of(store.cfg.lang)
    for _, it in ipairs(l) do
      if not it.done and n < 4 then
        local y, on = 28 + n * 36, n == 0
        R(28, y + 4, 16, 16, on and GOLD or SLATE); R(32, y + 8, 8, 8, 0)
        left(G.fit(it.text, 118), 56, y, on and WHITE or SOFT); n = n + 1
      end
    end
    if n == 0 then text(#l == 0 and L.no_todos or L.all_done, 160, 60, MINT); text(L.rest, 160, 96, SOFT) end
    layer(4); small(t, { eye = n == 0 and "happy" or blink(t), ly = -4, ar = sin(t * 5) > 0 and -10 or 0, sq = sin(t * 2.4) > 0.2 and 2 or 0 })
  end
  local function page_claude(t)
    local l, L = claude.list(), lang.of(store.cfg.lang)
    if #l == 0 then text(L.no_sessions, 160, 70, WHITE) end
    for i = 1, min(4, #l) do
      local s, y = l[i], 28 + (i - 1) * 36
      local c, label = TINT[s.state] or SOFT, claude.describe(s, store.cfg.lang)
      if (s.state == "idle" or s.state == "done" or s.state == "error") or t % 0.9 < 0.6 then R(26, y + 6, 12, 12, c) end
      marquee(s, "list", s.name ~= "" and s.name or "session", 48, 296 - G.width(label) * 2 - 12, y, WHITE, t); right(label, 296, y, c)
    end
    layer(4); small(t, { eye = blink(t), ly = -4, sq = sin(t * 2.4) > 0.2 and 2 or 0 })
  end
  local function icon(kind, x, y, night)
    if kind == "clear" then art(night and MOON or SUN, x + 4, y, 4, GOLD) return end
    if kind == "partly" then art(SUN, x + 14, y - 2, 3, GOLD) end
    local wet = kind == "rain" or kind == "storm" or kind == "drizzle"
    cloud(x, y + 6, 4, wet and STEEL or WHITE, SLATE)
    if wet then for i = 0, 3 do R(x + 8 + i * 9, y + 28 + i % 2 * 4, 2, 8, CYAN) end elseif kind == "snow" then for i = 0, 3 do R(x + 8 + i * 9, y + 30 + i % 2 * 5, 4, 4, WHITE) end end
    if kind == "storm" then R(x + 22, y + 26, 8, 6, GOLD); R(x + 18, y + 32, 8, 6, GOLD) end
  end
  local function page_sky(t, night, lost, now)
    local L = lang.of(store.cfg.lang)
    if lost or not weather.ok then text(lost and G.fit(store.city(), L.lost_fit) .. L.lost_tail or L.checking, 160, 44, WHITE); if lost then layer(-9); planet(t, 134, 98) end; layer(4); small(t, { eye = blink(t), ly = -4, lean = lost and (t % 3 < 1.5 and -4 or 4) or 0 }) return end
    icon(weather.kind, 34, 30, night)
    left(weather.temp .. "° " .. L.weather[weather.kind], 96, 28, WHITE); left(L.feels .. weather.feels .. "°", 96, 58, SOFT)
    right(L.humid(weather.humid), 296, L.humid_y, CYAN)
    for i = 2, 3 do
      local d = weather.days[i]
      if d then local x = i == 2 and 30 or 172; icon(d.kind, x, 108); left(L:forecast_day(now, i), x + 56, 104, GOLD); left(d.lo .. "~" .. d.hi .. "°", x + 10, 150, WHITE) end
    end
    layer(4); small(t, { eye = blink(t), ly = -4 })
  end

  ------------------------------------------------------------ direction
  local S = { sink = 0, slide = 0, sv = 0, t0 = 0, last = { x = HOME, y = TOP } }
  local bits = {}
  -- Gestures have a director of their own, by the same rule.
  local little
  do
    local list = dofile(dir .. "/gestures.lua")({ kit = kit, dir = dir, R = R, art = art, shape = shape, TOP = TOP, C = { SKIN = SKIN, LITE = LITE, DEEP = DEEP, WHITE = WHITE, SOFT = SOFT, GOLD = GOLD, CYAN = CYAN, MINT = MINT, PINK = PINK, VIOLET = VIOLET, AMBER = AMBER, WINE = WINE, WOOD = WOOD, RED = RED, STEEL = STEEL, SLATE = SLATE, SOOT = SOOT, BLUE = BLUE, LEAF = LEAFY } })
    little = direct(list, random, { first = 90, low = 60, high = 180, fits = function(g, wx)
      local w, m = (WX[wx] or WX.cloudy).busy, S.rest and S.rest.busy or {}
      if not w or g.skies and not g.skies[wx] or g.poses and not g.poses[S.rest and S.rest.name or "stand"] then return false end
      for _, part in ipairs(g.uses) do
        if w[part] or m[part] or part == "head" and feast.hatted() or part == "arm" and (w.left or m.left) and (w.right or m.right) then return false end
      end
      return true
    end })
  end
  function H.pet(t) S.petted = t + 1.6 end
  -- Preview by name: a story at once, a resting pose at once, a gesture as soon as he is free, or a hop the next time the minute turns.
  function H.play(name, t)
    if director.play(name, t) then return true end
    for _, m in ipairs(moves.rest) do if m.name == name then S.rest, S.sat, S.move = m, t, t + 300; return true end end
    if little.ask(name) then return true end
    for _, m in ipairs(moves.hops) do if m.name == name then S.encore = m; return true end end
    return false
  end
  function H.doing()
    local bricks, cups, crew = progress.doing()
    return { act = S.now, bricks = bricks, cups = cups, crew = crew, rest = S.rest and S.rest.name or "stand", gesture = little.playing(), part = director.part(), hop = S.hop and S.hop.name or nil, tool = S.job }
  end
  -- Tools come and go in a blink, so he keeps at one for a few seconds before he changes.
  local STAY = 4
  local function job(t, mood, s, tool)
    if mood ~= "working" and mood ~= "thinking" then S.job = nil; return end
    local want = tool or s and s.icon and (s.state == "working" or s.used and millis() - s.used < STAY * 1000) and s.icon or mood == "working" and "pen" or nil
    if want ~= S.job and (not S.job or t - S.since >= STAY) then S.job, S.since = want, t end
    return S.job
  end
  -- How he spends the time under this sky: P is the weather's own pose, and a resting pose may go on top.
  local SETTLE = 0.35                                      -- the little hop from one resting pose into the next
  local function settle(P, t, wx, a, tilt)
    if abs(tilt) > 1 or S.slide ~= 0 or S.petted and t < S.petted then S.up = t + 3 end      -- he gets up for that
    if S.up and t >= S.up then S.up, S.sat = nil, t end
    S.move = S.move or t + random(180, 360)
    if t >= S.move and a > 3 and not S.hop and not S.gest and not S.up and not P.walk and abs(P.x - HOME) < 12 then
      local m = director.pick(moves.rest, t, wx)
      S.move = t + random(180, 360)
      if m and m ~= S.rest then S.rest, S.sat = m, t end
    end
    local m, q = S.rest, S.sat and (t - S.sat) / SETTLE or 1
    if m and m.pose then P.x, P.walk = HOME, nil end
    if q < 1 then P.up = 14 * sin(q * PI) elseif m and m.pose and not S.up and not (S.hop and t - S.hopped >= S.hop.up) and director.booked() ~= true then m.pose(P, t - S.sat); return m end
  end
  -- The weather's pose has no memory, so one can look ahead: false if something is about to jolt him, whatever pose he is in,
  -- or if he is on his feet and about to stroll off or busy with the weather.
  local function calm(W, t, dur)
    for k = 0, dur + 0.5, 0.5 do local q = W.pose(t + k); if q.jolt or (q.walk or q.busy) and not (S.rest and S.rest.pose) then return false end end
    return true
  end
  -- A gesture on top of that. Everything that varies is settled as it starts.
  local function gesture(P, t, wx, a, sec, W)
    local free = a > 3 and not S.hop and not S.up and not (S.sat and t - S.sat < 1) and not director.booked()
    local g, began = little.tick(t, free, wx, sec, function(g) return calm(W, t, g.dur) end)
    if g and began ~= S.gest_at then
      S.gest_at = began
      S.how = { side = random() < 0.5 and -1 or 1, inward = P.x > 160 and -1 or 1, rate = 1 + random() * 0.2 }
      for _, part in ipairs(g.uses) do if part == "arm" and (W.busy.right or S.rest and S.rest.busy and S.rest.busy.right) then S.how.side = -1 end end
    end
    S.gest = g
    local c = g and (t - began) * S.how.rate
    if not g or c >= g.dur then return end
    if P.sip then P.sip, P.ar = false, 8 end                  -- no drinking meanwhile
    P.pant = nil                                            -- and his tongue in
    g.pose(P, c, S.how)
    if W.room then P.sq = max(P.sq or 0, W.room) end
    return g, c
  end
  function H.draw(t, dt, now, env, mood, page, hour, kind)
    hi.clear(); OX = 0; feast.set(t, env.festival, env.big)
    local turning = now.sec == 59 and S.sec == 58; S.sec = now.sec
    local r, s0 = weather.sunrise or 6.5, weather.sunset or 18
    local night = hour < r - 0.7 or hour > s0 + 0.7
    local tilt = env.tilt or 0
    par = clamp(sin(t * 0.5) * 0.55 + tilt * 0.4, -1.6, 1.6)
    local wx = kind
    if env.lost then wx = "lost"
    elseif (kind == "clear" or kind == "partly") and weather.ok then
      if weather.wind >= 38 then wx = "wind" elseif weather.temp >= 35 and not night then wx = "hot" elseif night then wx = "night" end
    elseif night and (kind == "clear" or kind == "partly") then wx = "night" end
    local f = wx == "lost" and wx or night and "night" or (wx == "clear" or wx == "partly") and (hour < r + 1 or hour > s0 - 1) and "dusk" or wx
    light(({ partly = "clear", drizzle = "rain", fog = "cloudy" })[f] or f, night)

    if page ~= 1 then
      director.tick(t, false); little.tick(t, false); S.hop, S.gest = nil, nil
      if page == 2 then page_claude(t) elseif page == 3 then page_sky(t, night, env.lost, now) else page_todo(t) end
      return
    end
    local work, busy = env.work or {}, claude.BUSY[mood] or false
    local act = progress.act(mood, work, claude.grade, env.act, feast.hatted())
    local s, alert = claude.top(), EV[act]
    S.now = act
    local W = WX[wx] or WX.cloudy
    clock, sky = t, wx
    if wx == "night" then wax(env.moon) end
    if S.rest and not S.rest.skies[wx] then S.rest = nil end
    local tool = job(t, mood, s, env.tool)
    local M = alert or tool and (moves.work[tool] or ACT.working) or ACT[act] or mood == "sleeping" and SLEEP or W
    local free = M == W and abs(tilt) <= 1.2 and (not (S.petted and t < S.petted) or director.staying())      -- a pat is no reason to get up from lunch
    director.call(t, free and not S.hop and not S.gest and S.slide == 0, now)
    local skit, began = director.tick(t, free, wx, now.sec, not S.hop and not S.gest and (wx ~= "lost" or t % LOOP < 1))
    if skit then M = skit; if began ~= S.cue then S.cue = began; S.act = nil end end
    -- new act: hop over from wherever he was
    if M ~= S.act then
      S.on = skit or M == SLEEP and S.act and S.act.asleep and t - S.t0 >= S.act.asleep      -- he carries on from where he is
      S.act = M; S.t0 = t; S.from = { S.last.x, S.last.y, S.last.u or 8, S.last.rest }; if mood == "done" and alert then for i = 1, 40 do bits[i] = { 130, 110, random(-110, 110), random(-190, -60), ({ GOLD, CYAN, MINT, PINK, WHITE })[random(1, 5)] } end end
    end
    S.sink = clamp(S.sink + (alert and 1 or -1) * dt * 2.6, 0, 1)
    local a = t - S.t0

    local z, thing                                          -- a prop with a depth of its own is drawn between whatever it is between
    if M.deep then z, thing = M.deep((skit or M.own) and a or t, t) end
    local function deep(from, to) if z and z >= from and z < to then layer(z); thing() end end
    if S.sink < 0.5 then
      deep(-99, -9)
      layer(-9)
      if skit and skit.nosky then OY = ev(-110 * (a < skit.dur - 1 and clamp(a / 0.6, 0, 1) or clamp((skit.dur - a) / 0.6, 0, 1))) end
      if OY > -110 then W.back(t, skit) end
      OY = 0
      layer(-5); feast.sky(t, dt, M == W, wx == "night")
    end
    deep(-9, 0)
    layer(0)
    local function stage(...) digits(now, t, S.sink, W.cap, ...); local l, r = progress.taken(); feast.side(t, dt, l, r, S.sink) end
    local dip, gold, dots = nil, nil, skit and M.dots and M.dots(a) or nil
    if skit and M.digits then dip, gold = M.digits(a) end
    if S.gest and S.gest.dip then local q, k = S.gest.dip((t - S.gest_at) * S.how.rate), S.last.x > 160 and 3 or 1; dip = { [k] = q, [k + 1] = q } end      -- the two he stands on
    if S.gest and S.gest.dots then dots = S.gest.dots((t - S.gest_at) * S.how.rate) end
    if S.sink < 1 and not M.behind then stage(dip, dots, gold) end

    local T = (skit or M.own) and a or t      -- stories run on their own clock
    local P = M.pose(T, t)
    if busy then progress.pose(P, t, work) end
    -- he hops as the minute turns under him
    if turning and not alert and (M.hops or not skit and not M.still and not P.duck) then
      local m = S.encore; S.encore = nil
      S.hop, S.hopped, S.min = m and M == W and (not m.skies or m.skies[wx]) and m or director.pick(moves.hops, t, M == W and wx or "busy"), t, now.min
      if S.hop ~= m and S.hop.calm and not calm(W, t, S.hop.dur) then S.hop = director.pick(moves.hops, t, "busy") end      -- the plain one
    end
    if S.hop and (alert or skit and not M.hops or S.hop.skies and M ~= W) then S.hop = nil end
    local rest = M == W and settle(P, t, wx, a, tilt) or nil
    if S.hop then
      local m = S.hop
      if m.sync then if S.min ~= now.min then S.hopped, S.min = t - 1, now.min elseif now.sec == 59 then S.hopped = max(S.hopped, t - 1.1) end end
      if t - S.hopped < m.dur then m.pose(P, t - S.hopped) else S.hop = nil; if m.up < m.dur then S.sat = m.sits and t - SETTLE or t end end
    end
    local g, c
    if M == W then g, c = gesture(P, t, wx, a, now.sec, W) else little.tick(t, false); S.gest = nil end
    if feast.hatted() and not skit and (P.up or 0) > 20 then P.up = 20 + (P.up - 20) * 0.35 end      -- lower, or the hat would leave the screen
    P.y = (alert and 194 or TOP) + (P.y or 0) - (P.up or 0)
    P.u = P.u or alert and 10 or 8                          -- an action may bring him closer: u for his size, z for the layer
    if S.petted and t < S.petted then P.eye = "happy"; if (P.duck or 0) > 10 then P.duck = 8 end; P.y = P.y - 16 * abs(sin(t * 9)) end
    -- lean into a tilt, then slide downhill; walk back when level
    if not alert then
      if abs(tilt) > 1.2 and not P.duck then
        S.sv = clamp(S.sv + tilt * dt * 260, -200, 200); S.slide = S.slide + S.sv * dt; P.walk = t * 2
        local lo, up = 92 - P.x, 228 - P.x
        if S.slide < lo or S.slide > up then S.slide = clamp(S.slide, lo, up); S.sv = -S.sv * 0.25 end
        if abs(tilt) > 2 then P.eye = "wide"; P.al, P.ar = -14, -14 end
      else
        S.sv = 0
        if S.slide ~= 0 then local d = min(abs(S.slide), dt * 80); S.slide = S.slide - (S.slide > 0 and d or -d); P.walk = t end
      end
      P.x = P.x + S.slide
    end
    if abs(tilt) > 0.4 then P.lean = clamp((P.lean or 0) - tilt * 4, -20, 20); P.lx = (P.lx or 0) + clamp(tilt * 2, -6, 6) end
    if a < 0.5 and S.from and not (S.on and not S.from[4] and S.from[1] == P.x and S.from[2] == P.y) then
      local q = a / 0.5
      P.x, P.y = lerp(S.from[1], P.x, q), lerp(S.from[2], P.y, q) - (abs(S.from[2] - P.y) > 20 and 176 or 50) * q * (1 - q)
      if S.from[3] ~= P.u and q < 0.5 then P.u = S.from[3] end
      P.duck = nil
    end
    S.last.x, S.last.y, S.last.u, S.last.rest = P.x, P.y, P.u, rest
    deep(0, 4)
    layer(4)
    if skit and M.back then M.back(a, t) end
    if P.z then layer(P.z) end
    local B = clawd(P)
    B.hat = feast.hatted() and (not skit or director.act().hat) and M ~= SLEEP and not M.bare and not (M == W and W.room)      -- stories need his head, and so does an umbrella
    if B.hat then feast.hat(B, T, rest and P.rot == 2) end
    if busy then progress.band(B, t, work) end
    local mark = mood == "waiting" and s and s.state == "waiting" and s.ask and "ask" or mood
    if M.front and (S.on or a > 0.35) then M.front(T, B, P, t, mark) end
    if thing and (S.on or a > 0.35) then deep(4, 99); layer(4) end
    if not skit then
      local sea = M == moves.work.web and M.sea
      progress.crew(t, busy and work.team or 0, work.plan, sea and function(t, x) return sea(t, x, B.cx) end)
      layer(0); progress.side(t, dt, work, busy, act); layer(4)
    end
    if rest and rest.front then layer(4); rest.front(t - S.sat, B, P) end
    if g and g.front then layer(4); g.front(c, B, P, S.how) end
    if S.hop and S.hop.front then layer(4); S.hop.front(t - S.hopped, B) end
    if M.behind then layer(0); R(-20, TOP, 360, 240 - TOP, 0); stage(); if M.over then M.over(a) end end
    if W.fall and (skit or M == W and a <= 0.35) then layer(9); W.fall(t) end
    if not alert and (M ~= W or a <= 0.35) and (wx == "rain" or wx == "storm" or wx == "drizzle") then layer(9); rain(t, floor(24 * (skit and M.rain and M.rain(a) or 1)), { B.L, B.R, min(B.top, TOP) }, wx == "storm" and BLUE or CYAN) end
    if alert and a > 0.3 and not M.sign then
      layer(8)
      local k = mark
      local m, u = MARK[k], (k == "done" or k == "error") and 8 or 12
      local bob = k == "error" and 0 or floor(t * 3) % 2 * 4
      local grow = a < 0.42 and u - 4 or u
      art(m, 240 - m.w * grow / 2, 104 - m.h * grow / 2 - bob, grow, alert.c)
    end
    layer(9)
    for i = #bits, 1, -1 do
      local b = bits[i]
      b[4] = b[4] + 230 * dt; b[1], b[2] = b[1] + b[3] * dt, b[2] + b[4] * dt
      if b[2] > 200 or b[1] < 16 or b[1] > 300 then table.remove(bits, i) else R(b[1], b[2], 6, sin(t * 9 + i) > 0 and 6 or 2, b[5]) end
    end
    if S.petted and t < S.petted then for k = 0, 2 do local q = t - (S.petted - 1.6) - k * 0.18; if q > 0 and q < 1.1 then art(HEART, B.cx - 42 + k * 32, B.top - 16 - q * 30, 4, PINK) end end end
    if mood == "error" and t % 1.2 < 0.3 then local y = 90 + floor(t * 30) % 70; hi.slip(y, y + 12, 10); hi.slip(y + 20, y + 28, -8) end
    if wx == "lost" and not alert and t % 5.3 < 0.16 then local y = 24 + floor(t / 5.3) * 37 % 90; hi.slip(y, y + 10, 8); hi.slip(y + 18, y + 24, -6) end

    layer(0)
    local L = lang.of(store.cfg.lang)
    if alert then text(mood == "waiting" and (s and s.state == "waiting" and claude.describe(s, store.cfg.lang) or L.claude.waiting) or mood == "done" and L.done_alert or L.claude.error, 160, 208, alert.c)
    elseif ACT[act] then
      local label = s and s.state ~= "idle" and claude.describe(s, store.cfg.lang) or L.claude[mood]
      local name = s and s.name or ""
      local lw, nw = G.width(label), G.width(name)
      local w = lw + (name ~= "" and 6 or 0) + nw
      if w * 2 <= 268 then
        left(label, 160 - w, 208, TINT[mood]); right(name, 160 + w, 208, WHITE)
      else
        left(label, 26, 208, TINT[mood]); marquee(s, "home", name, 26 + lw * 2 + 12, 294, 208, WHITE, t)
      end
    else
      local lines = { L:date(now) }
      if env.lost then lines[2] = G.fit(store.city(), L.lost_fit) .. L.lost_tail elseif weather.ok then lines[2] = L.weather[weather.kind] .. " " .. weather.temp .. "°  " .. weather.days[1].lo .. "~" .. weather.days[1].hi .. "°" end
      local td = store.next_todo()
      if td then lines[#lines + 1] = G.fit(td, 136) end
      text(lines[floor(t / 6) % #lines + 1], 160, 208, EDGE)
    end
    if claude.failed() then art(MARK.error, 280, 14, 2, RED) end      -- a small cross in the corner for a session that failed
  end
  return H
end
