-- Stories for storm, wind and heat: weather[kind] = { story, ... }, like skits_weather.lua. What a story is made of: skits.lua
return function(K, props)
  local R, C, TOP, HOME = K.R, K.C, K.TOP, K.HOME
  local floor, sin, cos, max, min = math.floor, math.sin, math.cos, math.max, math.min
  local kit = K.kit
  local lerp, sm, arc, track, blink, breathe = kit.lerp, kit.sm, kit.arc, kit.track, kit.blink_story, kit.breathe
  local near = kit.near
  local line, disc, burst, above, mouth, bang, sized = props.line, props.disc, props.burst, props.above, props.mouth, props.bang, props.sized
  local WHITE, SOFT, GOLD, AMBER, CYAN, MINT, RED, STEEL, SLATE, PINK, WOOD, SOOT = C.WHITE, C.SOFT, C.GOLD, C.AMBER, C.CYAN, C.MINT, C.RED, C.STEEL, C.SLATE, C.PINK, C.WOOD, C.SOOT
  local layer = K.layer
  local weather = {}

  ------------------------------------------------------------ storm: lightning smudges the clock
  local WIPE = { 2.3, HOME, 3.2, 190, 6.8, 190 }
  --- @section sky
  --- @action zap
  --- @en Lightning blackens a digit and Clawd wipes it clean. | storm
  --- @zh 闪电把数字熏黑，它拿布擦干净。 | 雷雨
  --- @film storm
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

  ------------------------------------------------------------ storm: he is struck himself, and stays charged for a while
  -- Whatever digit he steps on lights up, until he steps on the colon.
  local STRUCK, LIVE, SHORT, SOOTY, CLEAN = 0.9, 1.8, 5.9, 6.4, 8.5
  local STEPS = { { 2.3, 244 }, { 3.1, 194 }, { 3.7, 244 }, { 4.2, 194 }, { 4.6, 244 }, { 5, 194 }, { 5.5, 158 } }      -- quicker and quicker
  local function on_step(a)                                 -- where he is, how high
    local x = HOME
    for _, s in ipairs(STEPS) do
      if a < s[1] then return x, 0 end
      if a < s[1] + 0.35 then return lerp(x, s[2], (a - s[1]) / 0.35), arc(a, s[1], s[1] + 0.35) * 22 end
      x = s[2]
    end
    return x, 0
  end
  local function whole(B, c) R(B.L, B.top, 88, B.bot - B.top, c); R(B.x, B.al, 18, 16, c); R(B.x + 102, B.ar, 18, 16, c); for _, i in ipairs({ 24, 40, 72, 88 }) do R(B.x + i, B.bot, 8, 16, c) end end
  local function bones(B)
    whole(B, SOOT)
    R(B.L + 8, B.top + 4, 72, 28, WHITE); R(B.L + 14, B.top + 12, 14, 14, SOOT); R(B.L + 60, B.top + 12, 14, 14, SOOT); R(B.L + 42, B.top + 22, 4, 6, SOOT)
    for i = 0, 5 do R(B.L + 22 + i * 8, B.top + 32, 4, 6, WHITE) end
    R(B.L + 40, B.top + 40, 8, 16, WHITE); R(B.L + 24, B.top + 42, 40, 4, WHITE); R(B.L + 28, B.top + 50, 32, 4, WHITE)
    R(B.x + 2, B.al + 6, 18, 4, WHITE); R(B.x + 100, B.ar + 6, 18, 4, WHITE)
    for _, i in ipairs({ 26, 42, 74, 90 }) do R(B.x + i, B.bot, 4, 14, WHITE) end
  end
  local function crackle(x, y, k, c) local s = k % 2 * 2 - 1; R(x, y, 8, 4, c); R(x + 6 * s, y + 4, 4, 6, c); R(x + 8 * s, y + 10, 8, 4, c) end
  --- @action static
  --- @en Is struck by lightning and lights up every digit it steps on, until it touches the colon and is left black with soot. | storm
  --- @zh 被雷劈中，带着静电踩到哪个数字哪个就亮，玩得正开心，碰到冒号，全身熏黑。 | 雷雨
  --- @film storm
  weather.storm[2] = { name = "static", dur = 9,
    digits = function(a)
      local gold, x, up = {}, on_step(a)
      if a > SHORT and a < SOOTY then for i = 1, 4 do gold[i] = floor(a * 16 + i) % 2 == 0 end
      elseif a > STEPS[1][1] and a < SHORT and up == 0 then gold[x > 220 and 4 or 3] = x > 180 end
      return nil, gold
    end,
    dots = function(a) if a > SHORT and a < SOOTY then return floor(a * 16) % 2 == 0 and { { 152, TOP + 16 }, { 152, TOP + 44 } } or {} elseif a >= SOOTY and a < CLEAN then return { { 152, TOP + 16, true }, { 152, TOP + 44, true } } end end,
    pose = function(a)
      if a < STRUCK then return { x = HOME, eye = blink(a), ly = a > 0.4 and -8 or 0, sq = breathe(a) } end
      if a < 1.7 then return { x = HOME, up = 8, eye = "wide", al = -22, ar = -22, dx = floor(a * 20) % 2 * 4 - 2 } end
      local x, up = on_step(a)
      if a < SHORT then
        local P = { x = x, up = up, eye = "happy", al = -14 - up / 2, ar = -14 - up / 2, sq = up == 0 and 4 or 0, mouth = "smile" }
        if a < STEPS[1][1] then P.eye, P.mouth, P.al, P.ar, P.lx, P.sq = "wide", nil, -4, -4, a < 2 and -6 or 6, 0 end      -- looks at his hands
        return P
      elseif a < SOOTY then return { x = x, up = 6, eye = "wide", al = -22, ar = -22, dx = floor(a * 20) % 2 * 6 - 3 } end
      local cough = max(arc(a, 7, 7.25), arc(a, 7.6, 7.85))
      if a < CLEAN - 0.4 then return { x = x, sq = cough * 10, al = 10, ar = 10, sooty = true } end
      return { x = x, eye = a < CLEAN and "x" or "open", dx = a < CLEAN and floor(a * 20) % 2 * 8 - 4 or 0, al = 4, ar = 4, sooty = a < CLEAN - 0.15 }
    end,
    front = function(a, B, P)
      if a > STRUCK and a < 1.25 and floor(a * 20) % 3 ~= 0 then for _, q in ipairs({ { 218, -6, 14, 20 }, { 208, 12, 14, 12 }, { 200, 22, 32, 8 }, { 216, 28, 12, 12 }, { 208, 38, 14, 16 } }) do R(q[1], q[2], q[3], q[4], a < 1.05 and WHITE or GOLD) end end
      if a > STRUCK and a < 1.7 and floor(a * 12) % 2 == 0 or a > SHORT and a < SHORT + 0.3 and floor(a * 12) % 2 == 0 then bones(B) end
      if a > 1.5 and a < SHORT then                         -- sparks all over him
        for k = 0, 3 do local n = floor(a * 9) * 5 + k * 7; if n % 3 > 0 then crackle(k % 2 == 0 and B.x - 10 + n % 5 * 4 or B.R - 2 + n % 5 * 4, B.top - 8 + n * 13 % 52, n, n % 2 == 0 and GOLD or WHITE) end end
        local x, up = on_step(a)
        if a > STEPS[1][1] and up == 0 then for _, s in ipairs(STEPS) do burst(x, TOP - 4, a, s[1] + 0.35, GOLD, 7) end end
      end
      if a > SHORT and a < SOOTY then for k = 0, 2 do line(152 + k * 5, TOP + 16, B.x + 20 + k * 36, TOP - 16 - floor(a * 20 + k) % 3 * 6, floor(a * 20 + k) % 2 == 0 and GOLD or WHITE, 4) end end
      burst(158, TOP + 14, a, SHORT, WHITE, 10)
      if P.sooty then
        whole(B, SOOT); R(B.L, B.top, 88, 4, SLATE)
        local shut = a % 1.3 > 1.15 or (P.sq or 0) > 4
        for k = 0, 1 do R(B.ex + 32 + k * 48, B.ey + (shut and 8 or 0), 10, shut and 4 or 16, WHITE); if not shut then R(B.ex + 34 + k * 48, B.ey + 6, 6, 8, 0) end end
        for i = 0, 3 do local p = (a * 0.7 + i / 4) % 1; R(B.L + 8 + i * 22 + sin(p * 6 + i) * 4, B.top - 10 - p * 34, p < 0.5 and 8 or 4, p < 0.5 and 8 or 4, SLATE) end
        for _, s in ipairs({ 7, 7.6 }) do local q = (a - s) / 0.7; if q > 0 and q < 1 then R(B.cx - 6, B.ey + 24, 12, 6, 0); for k = 0, 2 do local w = 8 + q * 8 - k * 2; R(B.cx - 16 - q * (34 + k * 16), B.ey + 22 - q * (8 + k * 8), w, w, STEEL) end end end      -- he coughs smoke
      end
      if a > CLEAN - 0.4 and a < CLEAN + 0.2 then for i = 1, 12 do local g, q = i * 0.524, a - CLEAN + 0.4; R(B.cx + cos(g) * (46 + q * 60), B.ey + 10 + sin(g) * (26 + q * 50) + q * q * 60, 6, 6, i % 2 == 0 and SOOT or SLATE) end end
    end }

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
  --- @action kite
  --- @en Flies a kite, gets lifted by it, and drops when the string snaps; the kite is blown far away. | wind
  --- @zh 放风筝，反被风筝拽上天，线断了摔下来，风筝越飘越远。 | 大风
  --- @film wind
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

  ------------------------------------------------------------ wind: it picks him up, and he flies from a digit like a flag
  local GUST, FLY, LULL, FALL, BACK = 1.7, 2.3, 5.3, 5.7, 7.2      -- the wind gets stronger, he hangs on, it stops, he notices, it comes back from the other side
  local function flag(x, y, a, k)                           -- x, y: his top left corner; k: how hard it blows. He is cut into strips, and a wave runs through them
    local function dy(i) return sin(a * 15 - i * 0.75) * k * (1 + i * 0.75) end
    for _, i in ipairs({ 1, 3, 7, 9 }) do line(x + i * 8, y + 52 + dy(i), x + i * 8 + 14 * k, y + 64 + dy(i + 2), C.DEEP, 8) end
    for i = 11, 12 do R(x + i * 8, y + 22 + dy(i), 8, 14, C.SKIN); R(x + i * 8, y + 36 + dy(i), 8, 2, C.DEEP) end
    for i = 0, 10 do local Y = y + dy(i); R(x + i * 8, Y, 8, 56, C.SKIN); R(x + i * 8, Y, 8, 4, C.LITE); R(x + i * 8, Y + 52, 8, 4, C.DEEP) end
    for _, i in ipairs({ 2, 8 }) do
      local X, Y = x + i * 8, y + 16 + dy(i)
      if k < 0.5 then R(X - 2, Y - 4, 12, 22, 0); R(X, Y - 2, 4, 4, WHITE) else for _, q in ipairs({ { -1, 0 }, { 1, 0 }, { 0, 1 }, { -1, 2 }, { 1, 2 } }) do R(X + 2 + q[1] * 4, Y + q[2] * 4, 4, 4, 0) end end
    end
    R(x + 38, y + 38 + dy(5), 12, k > 0.5 and 10 or 4, 0)
  end
  local function gale(a, dir) for i = 1, 9 do local w = 50 + i * 7; local p = (a * (420 + i * 40) + i * 83) % 380; local x = dir > 0 and p - 60 or 320 - p; local l = max(20, x); R(l, 22 + i * 47 % 104, min(300, x + w) - l, 2, i % 3 == 0 and WHITE or SOFT) end end
  --- @action flag
  --- @en A gust sweeps it off its feet and it flies from a digit like a flag. The wind drops, and so does Clawd; then it blows from the other side. | wind
  --- @zh 被大风吹得双脚离地，抓着数字像旗子一样飘。风一停就摔下来，刚站稳，风又从另一边来了。 | 大风
  --- @film wind
  weather.wind[2] = { name = "flag", dur = 9,
    pose = function(a)
      if a < GUST then local q = sm(a, 0.5, GUST); return { x = lerp(HOME, 190, q), lean = -8 - q * 8, walk = a > 0.5 and a * 0.8 or nil, eye = a % 1 > 0.6 and "x" or "half", al = -4, dx = floor(a * 14) % 2 * 2 } end
      if a < FLY then local q = (a - GUST) / (FLY - GUST); return { x = lerp(190, 202, q), lean = lerp(-16, 18, q), up = q * q * 26, eye = "wide", al = 6, lx2 = q * 12, ar = -22, walk = a * 2 } end
      if a < FALL then return { x = 200, y = 210 } end      -- below the screen: he is drawn as a flag instead
      local q = (a - FALL) / 0.25
      if q < 1 then return { x = 200, up = 24 * (1 - q * q), eye = "wide", al = -24, ar = -24 } end
      if a < 6.7 then return { x = 200, duck = 16, sq = a < 6.1 and 24 or 16, al = 12, ar = 12, lx2 = 8, rx2 = 8, eye = a < 6.4 and "x" or "half" } end
      if a < BACK then local u = sm(a, 6.7, 7); return { x = 200, duck = 16 * (1 - u), sq = 16 * (1 - u), eye = "half", dx = a > 7 and floor(a * 20) % 2 * 4 or 0 } end
      local s = sm(a, BACK, 8.6)
      return { x = lerp(200, 104, s), lean = -20 * (1 - sm(a, 8.6, 9)), walk = a < 8.6 and a * 2.4 or nil, eye = a < 7.6 and "wide" or a < 8.6 and "x" or "half", al = -20 + floor(a * 14) % 2 * 8, ar = -10 }
    end,
    front = function(a, B)
      if a > GUST and a < LULL then layer(9); gale(a, 1); layer(4) elseif a > BACK and a < 8.7 then layer(9); gale(a, -1); layer(4) end
      if a >= FLY and a < FALL then
        local k = 1 - sm(a, LULL, LULL + 0.15)              -- when it stops he stays up there for a moment
        local y = 52 + sin(a * 4) * 4 * k + (1 - k) * 2
        line(140, TOP - 8, 160, y + 30, C.SKIN, 12); flag(160, y, a, k); R(134, TOP - 12, 18, 14, C.SKIN); R(134, TOP, 18, 4, C.DEEP)
      end
      if a > LULL + 0.1 and a < FALL then bang(204, 44, GOLD) end
      burst(150, TOP - 4, a, FALL + 0.25, WHITE, 7); burst(250, TOP - 4, a, FALL + 0.25, WHITE, 7)
    end }

  ------------------------------------------------------------ hot: one bite of ice lolly
  --- @action lolly
  --- @en One bite and the ice lolly drops and melts. Clawd wilts too. | hot
  --- @zh 冰棍刚咬一口就掉了，化成一滩，它也蔫了。 | 高温
  --- @film hot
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

  ------------------------------------------------------------ hot: hot enough to fry an egg on the clock
  local PAN, TOSS, ON, LICK, GONE = { 1.2, HOME, 2, 190 }, 5, 6.1, 7.4, 8.3      -- walks to the pan; stamps, they land on his eyes, the tongue comes out, eaten
  local CRACK = { 2.6, 3.5 }
  local function egg(x, y, w, look) disc(x, y, w, WHITE); R(x - w - 2, y - 2, 4, 8, WHITE); R(x + w - 4, y + 2, 8, 6, WHITE); disc(x + look, y, 8, GOLD); R(x + look - 4, y - 6, 4, 4, WHITE) end      -- from above
  --- @action egg
  --- @en Fries two eggs on the clock, tosses them, and they land on its eyes. After some thought, it has a lick. | hot
  --- @zh 在时钟上煎两个蛋，一颠，正好落在自己眼睛上。想了想，舔了一口。 | 高温
  --- @film hot
  weather.hot[2] = { name = "egg", dur = 9.4,
    digits = function(a) return { 0, 14 * arc(a, TOSS, TOSS + 0.3), 0, 0 } end,
    pose = function(a)
      local x, go = track(a, PAN)
      local foot = floor(a * 5) % 2                         -- the clock burns his feet
      local P = { x = x, walk = go and a or nil, eye = blink(a), lean = a < TOSS - 0.4 and (foot * 8 - 4) or 0, up = a < TOSS - 0.4 and foot * 4 or 0, lx = a > 1.2 and -8 or 0, ly = a > 1.2 and 5 or 4 }
      for _, c in ipairs(CRACK) do if a > c - 0.6 and a < c + 0.2 then P.al = lerp(-16, 6, sm(a, c - 0.2, c)); P.lx2 = 10; P.lean, P.up = 0, 0 end end
      if a > 4.1 and a < TOSS - 0.4 then P.eye, P.mouth = "happy", "smile"
      elseif a >= TOSS - 0.4 and a < TOSS then P.up, P.eye, P.al, P.ar = 26 * sm(a, TOSS - 0.4, TOSS - 0.15) * (1 - sm(a, TOSS - 0.15, TOSS)), "open", -20, -20      -- a stamp, and up they go
      elseif a >= TOSS and a < ON then P.sq, P.lx, P.ly, P.al, P.ar = 8 * arc(a, TOSS, TOSS + 0.3), lerp(-8, 0, (a - TOSS) / 0.6), -8, 6, 6; P.eye = "open"
      elseif a >= ON then
        P.lx, P.ly, P.eye, P.sq, P.al, P.ar = 0, 0, "none", 10 * arc(a, ON, ON + 0.3), 8, 8
        if a < 6.8 then P.al, P.ar = -18, -18 elseif a >= GONE then P.eye, P.mouth, P.up, P.al, P.ar = "happy", "smile", arc(a, 8.5, 8.9) * 12, -12, -12 end
      end
      return P
    end,
    back = function(a) for i = 0, 2 do for k = 0, 2 do above(106 + i * 14 + sin(a * 5 + k * 1.5 + i) * 3, TOP - 14 - k * 10 - (a * 14 + i * 4) % 10, 4, 6, AMBER) end end end,
    front = function(a, B)
      for i, c in ipairs(CRACK) do
        local x = 90 + i * 24
        if a > c - 0.6 and a < c then R(B.x - 16, B.al - 8, 16, 20, WHITE); R(B.x - 18, B.al - 4, 20, 12, WHITE); R(B.x - 2, B.al - 2, 4, 12, SOFT)      -- in his hand
        elseif a >= c and a < c + 0.35 then
          local q = (a - c) / 0.35
          R(B.x - 24 - q * 12, B.al - 4 - q * 14, 12, 10, WHITE); R(B.x + 2 + q * 8, B.al - 4 - q * 16, 12, 10, WHITE); R(lerp(B.x - 12, x, q) - 6, lerp(B.al + 8, TOP - 12, q * q), 12, 10, GOLD)
        end
        if a >= c + 0.35 and a < TOSS then
          local w = 24 * sm(a, c + 0.35, c + 0.7)
          R(x - w / 2, TOP - 6, w, 8, WHITE); R(x - w / 2 + 2, TOP + 2, 4, 4, WHITE); R(x - 6, TOP - 12, 12, 8, GOLD); R(x - 4, TOP - 12, 4, 2, WHITE)
          for k = 0, 1 do local p = (a * 2.6 + k * 0.5 + i * 0.3) % 1; R(x - 12 + k * 20, TOP - 10 - p * 12, 4, 4, p < 0.5 and WHITE or SOFT) end
        elseif a >= TOSS and a < GONE then
          local q = lerp(0, 1, (a - TOSS) / (ON - TOSS))
          local X, Y = lerp(x, B.ex + 36 + (i - 1) * 48, q), lerp(TOP - 8, B.ey + 8, q) - 200 * q * (1 - q)
          if q < 1 and floor(a * 12 + i) % 3 == 0 then R(X - 16, Y - 2, 32, 6, WHITE); R(X - 6, Y - 8, 12, 6, GOLD)      -- turning over
          else egg(X, Y, 16, a > 6.8 and a < 7.1 and -4 or a >= 7.1 and a < LICK and 4 or 0) end      -- he thinks it over
        end
      end
      if a > LICK and a < GONE then                         -- the tongue goes up to the left one
        local q = sm(a, LICK, 7.7); local w = sin(a * 14) * 4
        R(B.cx - 8, B.ey + 26, 16, 6, 0)
        line(B.cx - 4, B.ey + 28, lerp(B.cx - 4, B.ex + 42 + w, q), lerp(B.ey + 28, B.ey + 12, q), PINK, 10)
      end
      burst(B.ex + 36, B.ey + 8, a, GONE, GOLD, 7); burst(B.ex + 84, B.ey + 8, a, GONE, GOLD, 7)
    end }

  return weather
end
