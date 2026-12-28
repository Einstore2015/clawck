-- What Clawd does between stories: how he rests, how he hops as the minute turns, and what he does while Claude uses a tool.
-- rest: { name, skies = { sky = weight }, busy = { part = true }, pose = f(P, a), front = f(a, B) }
--   laid over the weather's own pose P, so the outfit stays; no pose: on his feet. a: seconds since he settled
--   busy: parts of him that gestures cannot have meanwhile, see gestures.lua
-- hops: { name, dur, up, skies, weight, rest, pose = f(P, c), sync = true, sits = true }
--   c: seconds since :59, the digits turn at about 1; up: when he leaves his resting pose
--   sync: hold c at 1.1 until the digits have really turned; sits: he lands straight back in his resting pose
-- work: [icon] = { pose = f(t), front = f(t, B), still = true }, by the kind of tool, see TOOL_ICON in claude.lua: every kind there needs an entry
--   still: no hop at the minute
-- weight and rest work as in director.lua.
return function(K)
  local R, C, TOP = K.R, K.C, K.TOP
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local WHITE, SOFT, GOLD, CYAN, MINT, RED, WINE, STEEL, SLATE, BLUE, PINK = C.WHITE, C.SOFT, C.GOLD, C.CYAN, C.MINT, C.RED, C.WINE, C.STEEL, C.SLATE, C.BLUE, C.PINK
  local sm, arc, blink = K.kit.sm, K.kit.arc, K.kit.blink

  ------------------------------------------------------------ resting poses
  -- An outfit needs him upright: no lying on his back in sunglasses, no umbrella to lie under.
  local rest = {
    { name = "stand", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, rain = 1, drizzle = 1, snow = 1 } },
    { name = "sit", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, rain = 1, drizzle = 1, snow = 1 }, busy = { feet = true },
      pose = function(P, a)                                              -- on the edge, legs dangling
        local c = a % 10
        P.duck, P.sit, P.al, P.ar = 16, a, P.al or 14, P.ar or 14
        if c > 6 and c < 8.6 then P.lx, P.ly = 0, 5; if c > 6.6 and P.eye ~= "x" then P.eye = "happy" end end
      end },
    { name = "flop", skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 0.7 }, busy = { feet = true, body = true, mouth = true },
      pose = function(P, a)                                              -- flat on his belly, drumming along with the colon
        local c = a % 9
        P.duck, P.sq = 16, 24 - (P.sq or 0) - arc(c, 6, 7.6) * 8
        P.lx2, P.rx2, P.al, P.ar = 6, 6, K.colon() and 8 or 14, P.ar or 14
        P.lx, P.ly = c < 3 and -8 or c < 6 and 0 or 4, -2
        P.eye = c > 6 and c < 8.4 and "shut" or c % 2.7 > 2.5 and "blink" or "half"
      end,
      front = function(a, B)
        local q = (a % 9 - 7) / 1.4
        if q > 0 and q < 1 then for k = 0, 2 do R(B.L - 10 - q * 24 - k * 8, B.ey + 10 - q * 6 - k * 3, 6 - k, 6 - k, SOFT) end end
      end },
    { name = "belly", skies = { partly = 0.7, cloudy = 0.7, fog = 0.7, night = 0.5 }, busy = { feet = true, body = true, mouth = true, left = true, right = true },
      pose = function(P, a)                                              -- on his back, feet in the air
        local c = a % 8
        local kick = c > 2.4 and c < 4.4
        P.rot, P.sq, P.al, P.ar = 2, 6 + (P.sq or 0), -20, -20
        P.walk, P.lx, P.ly, P.eye = kick and a * 1.1 or nil, c > 5 and -4 or 3, -2, kick and "happy" or blink(a)
      end },
    { name = "back", skies = { partly = 0.5, cloudy = 0.5, fog = 0.5, night = 2 }, busy = { feet = true, face = true, mouth = true, head = true },
      pose = function(P, a)                                              -- his back to you; the shooting star comes at 5 of every 8 s
        local c = K.time() % 8
        P.turn = 1 - 0.56 * sm(c, 1, 1.4) * (1 - sm(c, 3.2, 3.6))
        P.al, P.ar, P.lx, P.ly, P.eye = 10, 10, 0, 0, c > 2 and c < 2.15 and "blink" or "open"
        if K.starry() and c > 5 and c < 6.6 then P.al = -24; P.up = arc(c, 5.05, 5.4) * 12 end
      end },
  }

  ------------------------------------------------------------ the hop as the minute turns
  local BARE = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1 }
  local hops = {
    { name = "hop", dur = 1.4, up = 0.8, weight = 10, rest = 1, sits = true,
      pose = function(P, c) local u = arc(c, 0.8, 1.4); if u > 0 then P.up = (P.up or 0) + 40 * u; P.al, P.ar = -20, -20 end end },
    { name = "spin", dur = 2.6, up = 0.5, weight = 2, rest = 900, skies = { clear = 1, partly = 1, cloudy = 1, fog = 1, night = 1, lost = 1 },
      pose = function(P, c)
        local q = sm(c, 0.75, 1.4)
        if c > 0.5 then P.sq = 10 * arc(c, 0.5, 0.8) + 10 * arc(c, 1.4, 1.7); P.up = 48 * arc(c, 0.75, 1.4); P.turn = q * 2 % 2 end
        if q > 0 and q < 1 then P.al, P.ar = -20, -20 elseif q >= 1 then P.eye, P.mouth, P.al, P.ar = "happy", "smile", -16, P.sip == nil and -16 or P.ar end
      end },
    { name = "late", dur = 4.6, up = 1.12, weight = 0.3, rest = 14400, skies = BARE, sync = true,
      pose = function(P, c)                                              -- busy humming; the new digits knock him into the air
        P.lx, P.ly = 0, 0
        if c < 1.15 then P.lx, P.ly = -6, -5; P.eye = "happy"; P.mouth = c % 0.6 < 0.3 and "o" or "flat"
        elseif c < 2.05 then P.up = 48 * arc(c, 1.12, 2.05); P.rot = floor((c - 1.15) / 0.225 + 0.5) * 3 % 4; P.eye = "wide"
        elseif c < 3 then P.sq = 16 * arc(c, 2.05, 2.5); P.eye, P.t, P.mouth = "dizzy", c, "flat"; P.lean = sin(c * 7) * 6
        else P.brow, P.mouth, P.ly, P.eye = "angry", "sad", 5, "open" end
      end },
  }

  ------------------------------------------------------------ Claude is using a tool
  local work = {}
  work.read = {                                                          -- reading code: a book
    pose = function(t)
      local c = t % 4.2
      return { x = 206, al = 16, ar = 16, lx2 = -10, rx2 = 10, ly = 2, lx = c < 3.4 and -5 + floor(c % 1.13 / 1.13 * 5) * 2.5 or 4, eye = c > 3.5 and c < 3.65 and "blink" or "open", sq = c > 3.4 and 4 or 0 }
    end,
    front = function(t, B)
      local c, x, y = t % 4.2, B.cx, TOP - 30
      R(x - 44, y - 2, 88, 30, WINE); R(x - 40, y - 4, 38, 28, WHITE); R(x + 2, y - 4, 38, 28, WHITE); R(x - 2, y - 2, 4, 28, SOFT)
      for i = 0, 3 do R(x - 34, y + 2 + i * 5, i % 2 == 0 and 26 or 18, 2, c < 3.4 and floor(c / 1.13) == i and GOLD or SLATE); R(x + 8, y + 2 + i * 5, i % 2 == 0 and 18 or 26, 2, SLATE) end
      local q = (c - 3.4) / 0.6
      if q > 0 and q < 1 then local w, z = 38 * cos(q * PI), y - 8 - sin(q * PI) * 8; R(x + 2 + min(0, w), z, abs(w), 30, WHITE); R(x + w, z, 2, 30, SOFT) end      -- the page turning
    end }
  work.term = {                                                          -- running a command: running
    pose = function(t) local s = sin(t * 18); return { x = 214, up = 10 + max(0, s) * 4, turn = -0.2, lean = -8, walk = t * 1.5, al = s * 10, ar = -s * 10, eye = blink(t) } end,
    front = function(t, B)
      R(150, TOP - 10, 124, 8, SLATE); R(150, TOP - 2, 6, 4, STEEL); R(268, TOP - 2, 6, 4, STEEL)
      for i = 0, 6 do R(152 + (i * 18 + t * 110) % 112, TOP - 10, 8, 2, WHITE) end
      R(144, TOP - 52, 4, 50, STEEL); R(114, TOP - 74, 48, 36, STEEL); R(118, TOP - 70, 40, 28, 0)                                       -- a terminal to watch
      R(122, TOP - 66, 4, 2, MINT); R(126, TOP - 64, 4, 2, MINT); R(122, TOP - 62, 4, 2, MINT); if t % 0.8 < 0.4 then R(132, TOP - 62, 8, 2, MINT) end
      for i = 0, 1 do R(122, TOP - 56 + i * 6, ({ 28, 16, 32, 22, 12 })[(floor(t * 5) + i) % 5 + 1], 2, i == 0 and SLATE or MINT) end
      for k = 0, 1 do local p = (t * 1.4 + k * 0.5) % 1; R(B.R + 2 + p * 24, B.ey - 4 - p * 10 + k * 8, 4, 6, CYAN) end
      for k = 0, 2 do local p = (t * 2.2 + k / 3) % 1; R(B.R + 14 + p * 30, B.ey + 6 + k * 14, 14, 2, SLATE) end
    end }
  -- how high the water stands at x; cx: where he is
  local function sea(t, x, cx) return 8 + 6 * sin(t * 3 + (x - 34) / 16 * 0.7) + max(0, 14 - abs(x - cx) / 6) end
  work.web = { still = true, sea = sea,                                  -- surfing the web
    pose = function(t) local s = sin(t * 1.9); return { x = 204 + sin(t * 0.8) * 10, up = 22 + sin(t * 1.9 + 1) * 8, lean = s * 9, turn = -0.14, al = -10 + s * 12, ar = -10 - s * 12, eye = t % 5 > 3.6 and "happy" or blink(t) } end,
    front = function(t, B)
      local s, y = sin(t * 1.9), B.bot + 16
      for i = 0, 11 do R(B.cx - 62 + i * 10, y - (i - 5.5) * s * 1.1 - (i == 0 and 4 or 0), 12, 6, i % 4 == 1 and RED or GOLD) end      -- the board
      for i = 0, 15 do
        local x = 34 + i * 16
        local h = sea(t, x, B.cx)
        R(x, TOP - h, 16, h, BLUE); R(x, TOP - h, 16, 4, CYAN); if i % 3 == floor(t * 3) % 3 then R(x + 4, TOP - h - 2, 8, 2, WHITE) end
      end
      for k = 0, 4 do local p = (t * 1.6 + k / 5) % 1; R(B.cx + 60 + p * 30, y - 4 - 80 * p * (1 - p) + k * 2, 6 - p * 3, 6 - p * 3, k % 2 == 0 and WHITE or CYAN) end
    end }
  work.pen = {                                                           -- changing code: a laptop
    pose = function(t) local k = floor(t * 10); return { x = 206, al = k % 2 == 1 and 14 or 22, ar = k % 2 == 1 and 22 or 14, lx = ({ -4, -2, 0, 2, 4 })[floor(t * 5) % 5 + 1], ly = 2, eye = blink(t), sq = k % 5 == 0 and 2 or 0 } end,
    front = function(t, B)
      K.laptop(B.cx, 40)
      K.layer(8)
      local cs, ws = { GOLD, WHITE, MINT, PINK }, { 36, 22, 44, 28, 16, 32 }
      for k = 0, 5 do local p = (t * 0.4 + k / 6) % 1; R(B.cx - 60 - ({ 44, 30, 52 })[k % 3 + 1] / 2 - k % 2 * 8, 118 - p * 98, ws[k + 1], 6, cs[k % 4 + 1]) end
    end }
  work.team = work.pen                                                   -- sending out sub-agents: the crew beside him tells the rest
  return { rest = rest, hops = hops, work = work }
end
