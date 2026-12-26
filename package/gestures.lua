-- Small things Clawd does every minute or two, on top of whatever pose he is in: outfit and pose stay as they are.
-- { name, dur, uses = { part, ... }, skies, weight, rest, pose = f(P, a, v), front = f(a, B, P, v), dip = f(a) }
--   uses: the parts of him it needs. It is not drawn while his outfit (`busy` in flat.lua) or his resting pose
--     (`busy` in moves.lua) needs one of them too. face: his eyes, in plain sight; mouth; head: the space on top of it;
--     left, right: that arm, arm: either of them; body: its height; feet: standing on them
--   pose changes P, which already holds the outfit and the resting pose; a: seconds since it started
--   v is settled at the start: side, -1 or 1, a free arm if it uses one; inward, the side with more room
--   dip: how far the two digits under him sink, in pixels
-- skies, weight and rest work as in director.lua.
return function(K)
  local R, C, TOP = K.R, K.C, K.TOP
  local floor, sin, cos, exp, max, min = math.floor, math.sin, math.cos, math.exp, math.max, math.min
  local SKIN, LITE, DEEP, WHITE, SOFT, CYAN, PINK, VIOLET = C.SKIN, C.LITE, C.DEEP, C.WHITE, C.SOFT, C.CYAN, C.PINK, C.VIOLET
  local QUIET, SOME, LOUD = { 1, 1200 }, { 0.7, 1800 }, { 0.4, 3600 }    -- weight and rest: the bigger the movement, the rarer
  local function sm(a, s, e) local q = max(0, min(1, (a - s) / (e - s))); return q * q * (3 - 2 * q) end
  local function span(a, s, i, o, e) return sm(a, s, i) * (1 - sm(a, o, e)) end
  local function arc(a, s, e) return a > s and a < e and sin((a - s) / (e - s) * 3.14159) or 0 end
  local function to(P, k, v, q) local w = P[k] or 0; P[k] = w + (v - w) * q end      -- pull one part toward v
  local function add(P, k, v) P[k] = (P[k] or 0) + v end
  local function mouth(B, w, h)
    local y, under = B.ey + 22, 0
    if B.scarf then y = y - 4; if h > B.chin - y then h, under = B.chin - y, 4 end end      -- it goes on behind the scarf, which is drawn again on top
    if h > 0 then R(B.cx - w / 2, y, w, h + under, 0); if h > 6 then R(B.cx - w / 2 + 2, y + h - 4, w - 4, 4 + under, PINK) end end
    if B.scarf then B.scarf() end
  end
  local L = {}
  local function new(name, dur, how, uses, g) g.name, g.dur, g.uses, g.weight, g.rest = name, dur, uses, how[1], how[2]; L[#L + 1] = g end

  new("glance", 3, QUIET, { "face", "body" }, {                          -- a look at you, head to one side
    pose = function(P, a, v)
      P.lean = v.side * 16 * span(a, 0.2, 0.45, 2.4, 2.8); P.lx, P.ly = 0, 0
      add(P, "sq", 4 * arc(a, 0.05, 0.4))
      P.eye = (a > 0.8 and a < 0.92 or a > 1.1 and a < 1.22) and "blink" or a > 1.5 and a < 2.5 and "happy" or "open"
    end })

  new("yawn", 3.4, QUIET, { "mouth", "body" }, { skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, drizzle = 1, rain = 1, snow = 1, night = 2 },
    pose = function(P, a)
      local q = span(a, 0.5, 1.2, 2, 2.4)
      add(P, "sq", -8 * q); to(P, "lean", -6, q); P.lx, P.ly = 0, 0
      P.eye = a < 0.6 and "half" or a < 2.3 and "shut" or a < 2.9 and "half" or a < 3.05 and "blink" or "open"
    end,
    front = function(a, B, P, v)
      local q = span(a, 0.6, 1.2, 1.9, 2.3); if q > 0.05 then mouth(B, 8 + 14 * q, 4 + 14 * q) end
      if a > 1.9 and a < 3 then R(v.side < 0 and B.L + 10 or B.R - 14, B.ey + 12 + (a - 1.9) * 14, 4, 6, CYAN) end      -- a tear
    end })

  new("scratch", 2.8, QUIET, { "head", "arm", "body" }, {
    pose = function(P, a, v)
      local s, q = v.side, span(a, 0, 0.3, 2.3, 2.7)
      local arm, reach = s < 0 and "al" or "ar", s < 0 and "lx2" or "rx2"
      if q > 0.6 then P[arm], P[reach] = 0, -18 else to(P, arm, -30, q / 0.6) end      -- tucked in: front draws it raised
      to(P, "lean", s * 6, q); to(P, "lx", s * 6, q); to(P, "ly", -4, q)
      if a > 0.4 and a < 2.2 then P.eye = a % 1.1 < 0.12 and "blink" or "half" end
    end,
    front = function(a, B, P, v)
      local s = v.side; if span(a, 0, 0.3, 2.3, 2.7) <= 0.6 then return end
      local w, x = floor(a * 9) % 2 * 6, s < 0 and B.L - 14 or B.R - 2
      R(x, B.top - 12, 16, 46, SKIN); R(x, B.top + 32, 16, 2, DEEP)      -- up along his side, then in over his head
      local hx = s < 0 and x + w or x - 14 - w
      R(hx, B.top - 14, 30, 12, SKIN); R(hx, B.top - 14, 30, 2, LITE); R(hx + (s < 0 and 14 or 0), B.top - 2, 16, 2, DEEP)
      if w == 0 then R(B.cx + s * 14, B.top - 14, 4, 6, SOFT); R(B.cx + s * 6, B.top - 20, 4, 6, SOFT) end
    end })

  local function gnat(a) if a > 2.7 then return end local g = a * 3.4 + 2; return cos(g) * 62, -16 - 14 * sin(g * 2.6) - 12 * (1 - cos(g) ^ 2) end
  new("fly", 4.4, QUIET, { "face", "head" }, {                           -- it circles him, sits down on his head, and off it goes
    pose = function(P, a, v)
      local gx, flip = gnat(a), P.rot and -1 or 1                        -- on his back everything is upside down, and it sits on a foot
      if gx then P.lx, P.ly, P.eye = flip * v.side * max(-8, min(8, gx / 7)), -5 * flip, "open"
      elseif a < 3.5 then P.lx, P.ly, P.eye = 0, -6 * flip, (a < 2.9 or a % 0.4 >= 0.15) and "wide" or "blink"
      else P.lx, P.eye = 0, "happy" end
      P.walk = nil
      if P.rot then if a > 3.4 and a < 4.1 then P.walk = a end else add(P, "sq", 6 * arc(a, 3.4, 3.7)); add(P, "up", 10 * arc(a, 3.5, 3.8)) end
    end,
    front = function(a, B, P, v)
      local x, y = gnat(a)
      if not x then local q = max(0, a - 3.55); x, y = (B.rot == 2 and 16 or 8) + q * 130, -4 - q * 110 end
      x, y = B.cx + v.side * x, B.top + y
      R(x - 5, y - 8, 10, 8, VIOLET)
      if a > 2.7 and a < 3.55 then R(x - 7, y - 10, 6, 4, WHITE) else local f = floor(a * 18) % 2 * 4; R(x - 9, y - 14 + f, 6, 6, WHITE); R(x + 3, y - 14 + f, 6, 6, WHITE) end
    end })

  new("glasses", 3.2, QUIET, { "left", "body" }, { skies = { clear = 1 },      -- a look over the top of them
    pose = function(P, a, v)
      local q = span(a, 0, 0.3, 2.6, 3)
      to(P, "al", -4, q); to(P, "lx2", -8, q); to(P, "ly", -8, q); to(P, "lean", v.side * 6, q)
      P.slip = 24 * span(a, 0.35, 0.6, 2.3, 2.5)
      if a > 0.4 and a < 2.4 then P.eye = (a > 1.1 and a < 1.22 or a > 1.4 and a < 1.52) and "blink" or "open" end
    end })

  new("stretch", 3, SOME, { "left", "right", "body" }, {
    pose = function(P, a)
      local q, d = span(a, 0, 0.7, 1.8, 2), arc(a, 1.9, 2.5)
      for _, arm in ipairs({ "al", "ar" }) do to(P, arm, -34, q); to(P, arm, 10, d) end
      add(P, "sq", 10 * d - 14 * q); if a > 0.9 and a < 1.8 then add(P, "dx", floor(a * 18) % 2 * 2) end
      P.eye = a > 0.3 and a < 2 and "shut" or a >= 2 and a < 2.8 and "happy" or P.eye
    end })

  new("sneeze", 2.8, LOUD, { "mouth", "body" }, {
    pose = function(P, a, v)
      local s, b, n = v.inward, span(a, 0.1, 0.5, 1.25, 1.35), span(a, 1.3, 1.38, 1.8, 2.3)
      P.lean = s * (18 * n - 10 * b); add(P, "sq", 6 * n - (8 + floor(a * 7) % 2 * 4) * b); add(P, "dx", s * floor(10 * n))
      P.eye = a > 0.2 and a < 1.3 and (a < 0.7 and "half" or "blink") or a >= 1.3 and a < 1.9 and "x" or a >= 1.9 and a < 2.5 and (a % 0.3 < 0.12 and "blink" or "open") or P.eye
      P.slip = 24 * span(a, 1.34, 1.42, 2.2, 2.4); to(P, "ly", -8, span(a, 1.3, 1.4, 2.2, 2.4))
    end,
    front = function(a, B, P, v)
      if a > 0.7 and a < 1.3 then mouth(B, 12, 10) elseif a >= 1.3 and a < 1.7 and P.sip == nil then mouth(B, 20, 8) end      -- his glasses are there by then
      local q, s = a - 1.32, v.inward
      if q > 0 and q < 0.5 then
        local z = q < 0.3 and 6 or 4
        for i = 0, 6 do local g = (i - 3) * 0.22; R((s < 0 and B.L - 6 or B.R) + s * q * (110 + i % 3 * 40) * cos(g), B.ey + 24 + q * 110 * sin(g) + q * q * 60, z, z, i % 2 == 0 and CYAN or WHITE) end
      end
    end })

  local function dip(a) local q = a - 1.05; return q > 0 and 12 * exp(-q * 5) * cos(q * 16) or 0 end
  new("stomp", 2.6, LOUD, { "feet", "body" }, { dip = dip,               -- are they loose? two digits give way and spring back
    pose = function(P, a)
      add(P, "up", 26 * arc(a, 0.7, 1.05) - dip(a)); add(P, "sq", 10 * arc(a, 0.4, 0.75) + 12 * span(a, 1.05, 1.08, 1.12, 1.3))
      to(P, "al", -18, arc(a, 0.7, 1.15)); to(P, "ar", -18, arc(a, 0.7, 1.15)); P.lx = 0; to(P, "ly", 6, span(a, 0, 0.2, 1.7, 1.9))
      P.eye = a < 1.05 and "open" or a < 1.8 and "wide" or a < 2.5 and "happy" or P.eye
    end,
    front = function(a, B)
      local q = (a - 1.05) / 0.35
      if q > 0 and q < 1 then for k = -1, 1, 2 do R(B.cx + k * (54 + q * 22) - 4, TOP - 6 - q * 8, 8, 4, SOFT); R(B.cx + k * (50 + q * 12) - 2, TOP - 14 - q * 12, 4, 4, SOFT) end end
    end })
  return L
end
