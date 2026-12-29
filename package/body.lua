-- Clawd's body. An action says how he holds himself, clawd() draws him that way and tells where his parts ended up.
-- Takes R (draws one rectangle), ev (rounds to the grid of 2 pixels), kit and the colours C. Returns clawd(p) -> B.
--
-- p, the pose. Only x and y have to be there. "Left" is the left of the screen.
--   x, y     his middle, and the ground he stands on; dx: moves him sideways, for a tremble
--   u        his size: he is 15 u wide with his arms and 9 u high. 8 is the usual; 4 is a small one, 12 is right at the glass
--   duck     how far his body sinks between his legs, in pixels; at 2 u it sits on the ground
--   sq       how far he is squashed from above, in pixels; below 0 he stretches
--   lean     how far his top leans to the right, in pixels
--   al, ar   how far his left and right arm hang down; below 0 they are raised
--   lx2, rx2 how far they reach out; below 0 they are pulled in
--   lx, ly   where he looks, to the right and down
--   eye      open, wide, blink, shut, half, happy, x, dizzy (needs t, the seconds) or none; { left, right } for one each
--   mouth    o, flat, smile or sad; nil: none to be seen. brow: anything, and he frowns
--   walk     seconds: his feet step. sit: seconds, his legs dangle over the edge; needs duck = 16
--   turn     half turns on the spot, 1 shows his back
--   rot      quarter turns to the right: 1 and 3 on his side, 2 on his head. Not together with lean, turn or sit
-- al, ar, lx2, rx2, lx and ly are in pixels at the usual size and grow with him.
--
-- B, where his parts are, in pixels:
--   L, R, cx  the left and right edge of his body, and its middle, all at the top, where a hat goes. top, bot: its upper and lower edge
--   x         where his left hand begins when he stands straight
--   ex, ey    where his eyes are counted from: ey is their upper edge, the left one begins at ex + 4 u, the right one at ex + 10 u
--   al, ar    the upper edges of his arms
--   u, k      his size, and the same compared with the usual one, for props that grow with him
--   side, face  how far he has turned: face is 1 towards us and -1 away from us, side is 1 or -1 in between
--   rot       as in p. While he lies on his side, L, R, top and bot are the edges of what one sees
return function(R, ev, kit, C)
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local clamp = kit.clamp
  local SKIN, LITE, DEEP, WHITE, BLUSH = C.SKIN, C.LITE, C.DEEP, C.WHITE, C.BLUSH
  local BLACK = 0                                          -- a hole: one looks through his eyes and his mouth

  -- His build, in u. Across: an arm of 2, the body, an arm of 2.
  local BODY_L, BODY_R, BODY_W, MIDDLE = 2, 13, 11, 7.5
  local BODY_H, LEG_H = 7, 2
  local LEGS = { 3, 5, 9, 11 }                             -- where they begin
  local ARM, ARM_DOWN = 2, 3                               -- how large an arm is, and how far below the top it begins
  local EYE_L, EYE_R, EYE_DOWN = 4, 10, 2
  -- How much of a lean these go along with. His top goes all the way, his feet stay.
  local ARMS_LEAN, EYES_LEAN, MOUTH_LEAN = 0.55, 0.7, 0.8

  -- { x, y, w, h } from the middle of his mouth, in pixels at the usual size
  local MOUTH = {
    o = { { -5, -2, 10, 10 } },
    flat = { { -8, 2, 16, 4 } },
    smile = { { -10, 0, 4, 4 }, { -6, 4, 12, 4 }, { 6, 0, 4, 4 } },
    sad = { { -10, 4, 4, 4 }, { -6, 0, 12, 4 }, { 6, 4, 4, 4 } },
  }
  -- Eyes drawn with dots, { across, down } from the middle of the eye
  local HAPPY = { { -2, 2 }, { -1, 1 }, { 0, 0 }, { 1, 1 }, { 2, 2 } }
  local CROSSED = { { -1, 0 }, { 1, 0 }, { 0, 1 }, { -1, 2 }, { 1, 2 } }

  -- In place of R while he lies on his side or stands on his head: takes a rectangle of him upright and turns it about his middle.
  local function tumbled(rot, u, top, y, middle)
    local from = (top + y) / 2                             -- the height of his middle while upright, and now
    local to = rot == 2 and (top + y) / 2 or y - 5.5 * u
    return function(X, Y, w, h, c)
      local a, b = X - middle, Y - from
      if rot == 1 then a, b, w, h = -(b + h), a, h, w
      elseif rot == 3 then a, b, w, h = b, -(a + w), h, w
      else a, b = -(a + w), -(b + h) end
      R(middle + a, to + b, w, rot == 2 and h or min(h, y - to - b), c)      -- on his side he lies on one arm: nothing goes below the ground
    end
  end

  -- One eye. x, y: its upper left corner, w: how wide it looks, dot: the size of a dot
  local function draw_eye(part, kind, x, y, w, u, k, dot, t)
    local function dots(list) for _, q in ipairs(list) do part(x + w / 2 - dot / 2 + q[1] * dot, y + q[2] * dot, dot, dot, BLACK) end end
    if kind == "wide" then
      part(x - 2, y - 4 * k, w + 4, 22 * k, BLACK)
      part(x, y - 2 * k, 4, 4, WHITE)                      -- a gleam
    elseif kind == "blink" then part(x, y + 8 * k, w, 4 * k, BLACK)
    elseif kind == "shut" then part(x - 4 * k, y + 10 * k, w * 2, 4 * k, BLACK)
    elseif kind == "half" then part(x, y + 8 * k, w, u, BLACK)
    elseif kind == "happy" then dots(HAPPY)
    elseif kind == "x" then dots(CROSSED)
    elseif kind == "dizzy" then                            -- a white dot goes round the four corners, twice a second
      local corner = floor(t * 8) % 4
      part(x - 4, y, w + 8, 2 * u, BLACK)
      part(x - 2 + ((corner == 1 or corner == 2) and 6 or 0), y + 2 + (corner > 1 and 6 or 0), 6, 6, WHITE)
    elseif kind ~= "none" then part(x, y, w, 2 * u, BLACK) end
  end

  return function(p)
    local u, rot, angle = p.u or 8, (p.rot or 0) % 4, (p.turn or 0) * PI
    local k = u / 8
    local x, y = ev(p.x) - ev(MIDDLE * u) + (p.dx or 0), p.y
    local bot = y - LEG_H * u + (p.duck or 0)
    local top = bot - BODY_H * u + (p.sq or 0)
    local h, middle = bot - top, x + MIDDLE * u
    local left, right = x + BODY_L * u, x + BODY_R * u
    local lean = rot == 0 and p.lean or 0
    local side, face = sin(angle), cos(angle)
    local turned = abs(side) > 0.02 or face < 0            -- less than that does not show
    local part = rot > 0 and tumbled(rot, u, top, y, middle) or R

    ---------------------------------------------------------- legs
    for i, column in ipairs(LEGS) do
      local leg = x + column * u
      if p.sit then                                        -- the left pair and the right pair swing in turn, towards us: shorter then, and the sole shows
        local swing = max(0, sin(p.sit * 3.2 + (i > 2 and 2.6 or 0) + i % 2 * 0.5)) * k
        R(leg, bot, u, 2 * u + 2 - swing * 8, DEEP)
        if swing > 0.2 then R(leg - 1, bot + 2 * u - 4 - swing * 8, u + 2, 6 * k, BLUSH) end
      else                                                 -- walking: every other foot is up, 9 steps a second
        local up = p.walk and (floor(p.walk * 9) + i) % 2 == 1 and u // 2 or 0
        part(leg, bot - 2, u, y - bot + 2 - up, DEEP)
      end
    end

    ---------------------------------------------------------- arms
    local al, ar = top + ARM_DOWN * u + (p.al or 0) * k, top + ARM_DOWN * u + (p.ar or 0) * k
    local arms_x = lean * ARMS_LEAN
    -- Turned: they travel round the body. The far one is drawn before it, the near one after it.
    local function arms_around(near)
      for s = -1, 1, 2 do
        local X, Y = middle + arms_x + s * face * 6.5 * u - u, s < 0 and al or ar
        if (-s * side > 0.25) == near then
          if near then R(X - 2, Y, 2, 2 * u, DEEP) end
          R(X, Y, ARM * u, ARM * u, SKIN)
          R(X, Y + ARM * u - 2, ARM * u, 2, DEEP)
          if near then R(X, Y, ARM * u, 2, LITE) end
        end
      end
    end
    if turned then arms_around(false)
    else                                                   -- 2 pixels of each are behind the body, so that no gap opens
      local out_l, out_r = (p.lx2 or 0) * k, (p.rx2 or 0) * k
      part(x + arms_x - out_l, al, ARM * u + 2 + max(0, out_l), ARM * u, SKIN)
      part(right - 2 + arms_x + min(0, out_r), ar, ARM * u + 2 + max(0, out_r), ARM * u, SKIN)
      if rot == 0 then                                     -- their shade
        R(x + arms_x - out_l, al + ARM * u - 2, ARM * u + max(0, out_l), 2, DEEP)
        R(right + arms_x + min(0, out_r), ar + ARM * u - 2, ARM * u + max(0, out_r), 2, DEEP)
      end
    end

    ---------------------------------------------------------- body
    -- The side of the box: widest halfway round, with 2 u, gone face on and in profile. It is behind him while he faces us, ahead of him once we see his back.
    local side_w = turned and ev(abs(side * face) * 4 * u) or 0
    local side_x = x + (side * face < 0 and BODY_R * u - side_w or BODY_L * u)
    if abs(lean) > 1 then                                  -- leaning: seven slices, each a little further than the one below
      for i = 0, 6 do
        local shift, Y = lean * (7 - i) / 7, top + h * i / 7
        R(left + shift, Y, BODY_W * u, h / 7 + 2, SKIN)
        if side_w > 0 then R(side_x + shift, Y, side_w, h / 7 + 2, DEEP) end
      end
      R(left + lean, top, BODY_W * u, 4, LITE)
    else
      part(left, top, BODY_W * u, h, SKIN)
      if side_w > 0 then R(side_x, top, side_w, h, DEEP) end
      -- Light from above and shade below, whichever way up he is
      if rot % 2 == 0 then
        local upper = rot == 2 and y - h or top
        R(left, upper, BODY_W * u, 4, LITE)
        R(left, upper + h - 4, BODY_W * u, 4, DEEP)
      else
        local X = rot == 3 and middle - (y - top) / 2 or middle + (y - top) / 2 - h
        R(X, y - BODY_W * u, h, 4, LITE)
        R(X, y - 4, h, 4, DEEP)
      end
    end

    ---------------------------------------------------------- face
    local ey, ex = top + EYE_DOWN * u + (p.ly or 0) * k, x + (p.lx or 0) * k + lean * EYES_LEAN
    local dot = u >= 10 and 6 or max(2, u // 2)            -- always whole
    for i = 1, 2 do
      local kind = type(p.eye) == "table" and p.eye[i] or p.eye
      local X, w = ex + (i == 1 and EYE_L or EYE_R) * u, u
      if turned then                                       -- they slide round too, narrower near the edge, and are gone behind it
        local at = angle + (i == 1 and -0.577 or 0.577)    -- asin(3 / 5.5): 3 u beside the middle on a body with a radius of 5.5 u
        if cos(at) <= 0.2 then kind = "none" end
        w = max(4, u * min(1, cos(at) / 0.8))              -- 0.8: just under what it is face on, so there they have their full width
        X = clamp(ex + MIDDLE * u + sin(at) * 5.5 * u - w / 2, left + lean * EYES_LEAN, right + lean * EYES_LEAN - w)
      end
      draw_eye(part, kind, X, ey, w, u, k, dot, p.t)
      if p.brow and kind ~= "none" then                    -- three dots, down towards the middle
        for j = -1, 1 do part(X + w / 2 - dot / 2 + j * dot, ey - 10 * k + (i == 1 and j or -j) * 4 * k, dot, 4 * k, DEEP) end
      end
    end
    if turned then arms_around(true) end
    if p.mouth and face > 0.4 then                         -- not once he has turned too far to see it
      for _, q in ipairs(MOUTH[p.mouth]) do
        part(middle + lean * MOUTH_LEAN + ((p.lx or 0) + q[1]) * k + side * 5.5 * u, ey + 2 * u + (4 + q[2]) * k, q[3] * k, q[4] * k, BLACK)
      end
    end

    local B = { x = x, top = top, bot = bot, ey = ey, ex = ex, L = left + lean, R = right + lean, al = al, ar = ar, cx = middle + lean, k = k, u = u, side = side, face = face, rot = rot }
    if rot % 2 == 1 then B.top, B.bot, B.L, B.R = y - BODY_W * u, y, middle - h / 2, middle + h / 2 end
    return B
  end
end
