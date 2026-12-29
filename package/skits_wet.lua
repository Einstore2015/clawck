-- Stories for rain and snow: weather[kind] = { story, ... }, like skits_weather.lua. What a story is made of: skits.lua
return function(K, props)
  local R, C, TOP, HOME = K.R, K.C, K.TOP, K.HOME
  local floor, sin, cos, max, min = math.floor, math.sin, math.cos, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, track, blink, breathe = kit.lerp, kit.sm, kit.span, kit.arc, kit.track, kit.blink_story, kit.breathe
  local path, near = kit.path, kit.near
  local disc, burst, above, mouth, palm = props.disc, props.burst, props.above, props.mouth, props.palm
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, STEEL, SLATE, BLUE, PINK, WOOD = C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.STEEL, C.SLATE, C.BLUE, C.PINK, C.WOOD
  local layer = K.layer
  local weather = {}

  ------------------------------------------------------------ props
  local function beanie(x, y) R(x - 20, y - 8, 40, 8, WHITE); R(x - 16, y - 18, 32, 10, BLUE); R(x - 10, y - 24, 20, 6, BLUE); R(x - 5, y - 32, 10, 8, WHITE) end

  ------------------------------------------------------------ drizzle: catching drops with an open mouth
  local CATCH = { 1.1, HOME, 1.9, 184, 2.4, 184, 2.9, 202 }
  local function drop(x, y) R(x - 2, y - 14, 4, 6, CYAN); R(x - 4, y - 8, 8, 8, CYAN); R(x - 4, y - 6, 2, 4, WHITE) end
  --- @section sky
  --- @action catch
  --- @en Catches a raindrop in its mouth, and the next one in the eye. | drizzle
  --- @zh 张嘴接雨滴，接到一滴，下一滴砸进眼睛。 | 小雨
  --- @film drizzle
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
  --- @action boat
  --- @en Boards a paper boat that goes soggy and sinks. | rain
  --- @zh 跳上纸船，船泡软了，慢慢沉下去。 | 雨
  --- @film rain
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

  ------------------------------------------------------------ drizzle, rain: somebody left the tap running
  local TO_TAP, SHUT, DRY, BREAK, OVER = { 1.3, HOME, 2.1, 172, 3.6, 172, 4, 184 }, 2.3, 3.4, 6.5, 7.7      -- walks there; starts turning, dry; the tap gives way, the gush is over
  local BOW = { RED, AMBER, GOLD, MINT, BLUE }
  --- @action tap
  --- @en Finds a tap under the cloud, turns the rain off and is proud of its rainbow, until the tap blows off and soaks it. | drizzle, rain
  --- @zh 发现云下面有个水龙头，拧上，雨真的停了，还出了彩虹；正得意，龙头崩飞，喷了它一脸。 | 小雨、雨
  --- @film rain
  weather.rain[2] = { name = "tap", dur = 9.2, weight = 2, skies = { drizzle = 1, rain = 1 },
    rain = function(a) return a < BREAK and 1 - sm(a, SHUT + 0.3, DRY) or 1.6 end,       -- worse than before
    back = function(a)
      local q = sm(a, DRY + 0.3, 4.6) * (1 - sm(a, BREAK, BREAK + 0.4))
      if q > 0 then for i, c in ipairs(BOW) do local r = 66 - i * 6; for k = 0, floor(40 * q) do local g = 3.14159 * (1 + k / 40); above(240 + cos(g) * r - 4, TOP + 4 + sin(g) * r, 8, 8, c) end end end
    end,
    pose = function(a)
      local x, go = track(a, TO_TAP)
      local P = { x = x, walk = go and a or nil, eye = "half", sq = breathe(a), lx = -6, ly = -6 }
      if a > 0.8 and a < SHUT then P.eye = a < 1.3 and "wide" or "open" end
      if a >= 2.1 and a < DRY then local turn = sin(a * 14); P.sq, P.al, P.lx2, P.eye, P.dx = -8, -16 + turn * 4, 4, a > SHUT and "shut" or "open", turn > 0 and 2 or 0      -- on tiptoe
      elseif a >= DRY and a < 4 then P.eye, P.lx, P.ly = "open", 0, -6                 -- it has really stopped
      elseif a >= 4 and a < 5.8 then P.eye, P.mouth, P.lx, P.ly, P.al, P.ar, P.up = "happy", "smile", 0, 0, -18, -18, arc(a, 4.1, 4.5) * 14 + arc(a, 4.6, 5) * 14
      elseif a >= 5.8 and a < BREAK then P.eye, P.lx, P.ly = "wide", -8, -4
      elseif a >= BREAK and a < OVER then P.x, P.lean, P.eye, P.al, P.ar, P.dx, P.lx, P.ly = lerp(184, 198, sm(a, BREAK, 7)), 14, "x", -20 + floor(a * 14) % 2 * 8, -14, floor(a * 20) % 2 * 4, 0, 0
      elseif a >= OVER then P.x, P.lx, P.ly, P.al, P.ar, P.mouth, P.eye = 198, 0, 0, 12, 12, "flat", a % 1.1 < 0.15 and "blink" or "half"; if a > 8.5 then P.lx = -8; P.ly = -4 end end
      return P
    end,
    front = function(a, B)
      local y = lerp(-20, 0, sm(a, 0.2, 0.7)) + 62
      if a > 0.2 then
        local jolt = a > 5.5 and a < BREAK and floor(a * 20) % 2 * 6 - 3 or 0
        local gone = a > BREAK
        R(76, y - 6, 10, 16, STEEL); R(76, y - 6, 4, 16, WHITE)                          -- the pipe, up into the cloud
        if not gone then
          local x = 80 + jolt
          R(x - 14, y + 8, 32, 12, STEEL); R(x - 14, y + 8, 32, 4, WHITE); R(x - 14, y + 16, 10, 12, STEEL); R(x + 18, y + 11, 8, 6, SLATE)
          local h = a > SHUT and a < DRY and floor(a * 9) % 2 == 0 and 10 or 24
          R(x + 24, y + 14 - h / 2, 8, h, RED); R(x + 24, y + 14 - h / 2, 8, 4, PINK)
          local w = 8 * (1 - sm(a, SHUT + 0.3, DRY))
          if a > 0.8 and w > 1 then R(x - 9 - w / 2, y + 28, w, TOP - y - 28, CYAN); for k = 0, 2 do R(x - 18 + k * 8 - floor(a * 10) % 2 * 2, TOP - 6 - (k + floor(a * 10)) % 2 * 4, 4, 4, WHITE) end end
          if a > DRY and a < DRY + 0.5 then drop(71, lerp(y + 30, TOP, ((a - DRY) * 2) ^ 2)) end      -- the last one
          if jolt ~= 0 then for k = 0, 3 do local p = (a * 3 + k / 4) % 1; R(x + (k - 1.5) * (8 + p * 24), y + 10 - p * 14 + p * p * 30, 4, 4, CYAN) end end
        else
          local q = a - BREAK
          if q < 1 then R(80 + q * 260, y + 8 - q * 130 + q * q * 120, 26, 12, STEEL); R(104 + q * 280, y - q * 170 + q * q * 90, 8, 22, RED) end      -- the tap, and its handle
          if a < OVER then
            local s = sm(a, BREAK, BREAK + 0.2); local e = lerp(86, B.L + 10, s)
            for X = 78, e, 8 do local v = floor(sin(X * 0.2 - a * 40) * 2) * 2; local h = 14 + (X - 78) * 0.16; R(X, y + 8 + v + (X - 78) * 0.05, 8, h, BLUE); R(X, y + 10 + v + (X - 78) * 0.05, 8, h * 0.45, CYAN); if (X // 8 + floor(a * 20)) % 4 == 0 then R(X, y + 12 + v, 8, 4, WHITE) end end
            if s == 1 then for k = 0, 9 do local p = (a * 2.4 + k * 0.1) % 1; local g = 2 + k * 0.44; R(B.L + 14 + cos(g) * p * 56, y + 18 + sin(g) * p * 40 + p * p * 40, 6, 6, k % 3 == 0 and WHITE or CYAN) end end
          else drop(81, lerp(y + 14, TOP, (a * 1.4 % 1) ^ 2)) end
        end
      end
      if a > OVER then for k = 0, 3 do local p = (a * 1.3 + k * 0.29) % 1; R(B.L + 6 + k * 24, B.top + 8 + p * 50, 4, 8, CYAN) end end
      burst(80, y + 12, a, BREAK, WHITE, 8)
    end }

  ------------------------------------------------------------ snow: the snowman's hat changes heads
  local function ball(x, y, w, h) if w > 6 and h > 6 then R(x - w / 2 - 2, y - h + 4, w + 4, h - 4, 0); R(x - w / 2, y - h + 4, w, h - 8, WHITE); R(x - w / 2 + 4, y - h, w - 8, h, WHITE); R(x - w / 2 + 4, y - 4, w - 8, 4, SOFT); R(x + w / 2 - 4, y - h / 2, 4, h / 2 - 4, SOFT) end end
  local BUILD, HAT = { 0.3, HOME, 1, 180 }, { { 96, 72 }, { 56, 50 }, { 96, 44 }, { 150, 44 }, { 180, 60 } }
  --- @action snowman
  --- @en Gives a snowman a hat, and the wind blows it onto Clawd's own head. | snow
  --- @zh 给雪人戴上帽子，风又把帽子吹到自己头上。 | 雪
  --- @film snow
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

  ------------------------------------------------------------ snow: a snowball fight with somebody behind the digits
  -- Each flight: when, where it goes (x, y, depth) and how big it is. There and back, larger every time; the last one is larger than he is.
  local FLIGHTS = { { 1.2, 1.8, { { 140, 70, 5 }, { 108, 40, 0 }, { 84, 160, -7 } }, 9 }, { 2.3, 2.95, { { 84, 160, -7 }, { 116, 44, 0 }, { 190, 82, 6 } }, 11 },
    { 4.1, 4.7, { { 140, 66, 5 }, { 108, 34, 0 }, { 84, 160, -7 } }, 16 }, { 5.2, 5.85, { { 84, 160, -7 }, { 116, 40, 0 }, { 184, 78, 6 } }, 20 },
    { 6.7, 7.6, { { 96, 160, -7 }, { 116, 40, -2 }, { 206, 66, 7 } }, 44 } }
  local BURIED, OUT = 7.6, 9.2
  local function round(x, y, r) disc(x, y, r + 4, 0); disc(x, y, r, SOFT); disc(x - r * 0.12, y - r * 0.12, floor(r * 0.86 / 4 + 0.5) * 4, WHITE) end
  --- @action snowball
  --- @en Has a snowball fight with somebody behind the digits. Each ball that comes back is larger, and the last one buries it up to the eyes. | snow
  --- @zh 跟数字后面的什么人打雪仗，对方扔回来的一个比一个大，最后一个把它埋得只剩两只眼睛。 | 雪
  --- @film snow
  weather.snow[2] = { name = "snowball", dur = 9.8, nosky = true,
    pose = function(a)
      local P = { x = HOME, eye = blink(a), sq = breathe(a), lx = -8 }
      for i, n in ipairs({ 0.2, 3.3 }) do                                          -- makes one, throws it, waits
        local go = FLIGHTS[i * 2 - 1][1]
        if a > n and a < go - 0.25 then P.duck, P.al, P.lx2, P.ly = 8, 10 + floor(a * 9) % 2 * 6, 6, 6
        elseif a >= go - 0.25 and a < go then P.lean, P.al = 10, -24
        elseif a >= go and a < go + 0.3 then P.lean, P.al, P.lx2 = -12, 2, 8
        elseif a >= go + 0.3 and a < go + 0.9 then P.eye, P.al = "happy", -14 + floor(a * 9) % 2 * 4 end
        local q = a - FLIGHTS[i * 2][2]
        if q > -0.3 and q <= 0 then P.eye = "wide"
        elseif q > 0 and q < 0.55 then P.lean, P.eye, P.dx, P.lx, P.al, P.ar = 10 + i * 4 - q * 20, "x", floor(q * 5) * -2 + 6 * i, 0, -16, -16 end
      end
      if a >= 6.4 and a < BURIED then P.eye, P.ly, P.al, P.ar = "wide", a < 7 and 0 or -8, a > 7 and -18 or 0, a > 7 and -18 or 0; P.dx = a > 7 and floor(a * 20) % 2 * 2 or 0
      elseif a >= BURIED then P.lx, P.duck = 0, a < OUT and 8 or 0; if a >= OUT then P.eye, P.dx = a < 9.5 and "x" or "open", a < 9.5 and floor(a * 20) % 2 * 8 - 4 or 0 end end
      return P
    end,
    deep = function(a)
      for _, f in ipairs(FLIGHTS) do
        if a >= f[1] and a < f[2] then local x, y, z = path((a - f[1]) / (f[2] - f[1]), f[3]); return z, function() round(x, y, max(4, floor(f[4] * near(z) / 4 + 0.5) * 4)) end end
      end
    end,
    front = function(a, B)
      for i, n in ipairs({ 0.2, 3.3 }) do                                          -- it grows between his hands
        local go = FLIGHTS[i * 2 - 1][1]
        if a > n + 0.2 and a < go then local r = floor(lerp(1, i * 2 + 0.6, (a - n - 0.2) / 0.6)) * 4; if a < go - 0.25 then round(B.x - 6, TOP - r, r) else round(B.x + 2, B.al - r, r) end end
        local hit = FLIGHTS[i * 2][2]
        if a > hit and a < hit + 0.3 then disc(B.L + 24, B.ey + 12, 12 + i * 4, WHITE) end
        burst(B.L + 24, B.ey + 10, a, hit, WHITE, 6 + i * 3)
        if a > hit + 0.3 and a < hit + 0.9 then R(B.L + 12, B.ey - 6 + (a - hit) * 30, 24, 8, WHITE); R(B.L + 20, B.ey + (a - hit) * 34, 8, 12, WHITE) end      -- it slides down his face
      end
      if a >= BURIED then
        local s = 1 - sm(a, OUT, OUT + 0.3); local h = floor((84 - 8 * arc(a, BURIED, BURIED + 0.35)) * s / 4) * 4
        for y = 4, h, 4 do local w = floor(74 * (1 - (y / (h + 6)) ^ 2.4) ^ 0.5 / 2) * 2; R(B.cx - w, TOP - y, w * 2, 4, WHITE); R(B.cx + w * 0.72, TOP - y, w * 0.28, 4, SOFT) end
        if s == 1 then                                                            -- all there is to see of him
          local e, dx = a < 8 and "wide" or a % 0.9 < 0.12 and "blink" or "open", a > 8.3 and (a < 8.7 and -6 or 6) or 0
          for k = -1, 1, 2 do local x = B.cx + k * 24 + dx - 4; if e == "blink" then R(x, TOP - 44, 8, 4, 0) elseif e == "wide" then R(x - 2, TOP - 54, 12, 20, 0); R(x, TOP - 52, 4, 4, WHITE) else R(x, TOP - 50, 8, 16, 0) end end
        end
        burst(B.cx - 60, TOP - 20, a, BURIED, WHITE, 9); burst(B.cx + 50, TOP - 30, a, BURIED, WHITE, 9)
        local q = (a - OUT) / 0.5
        if q > 0 and q < 1 then for i = 1, 14 do local g = i * 0.45; R(B.cx + cos(g) * (40 + q * 60), TOP - 40 + sin(g) * (30 + q * 40) + q * q * 40, 8, 8, WHITE) end end
      end
    end }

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
  --- @action breath
  --- @en Clings to the glass and breathes on it until its face is a blur, wipes one eye free, finds you looking, and slides down in embarrassment. The mist takes a moment to clear. | partly, cloudy, fog, drizzle, rain, night; more often in snow
  --- @zh 扒在玻璃上哈气，把自己的脸糊没了，擦开一道露出一只眼睛，发现你正看着它，不好意思地滑下去。水汽过一会儿才散。 | 多云、阴、雾、小雨、雨、夜晚；雪天更常见
  --- @film snow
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

  return weather
end
