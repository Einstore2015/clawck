-- How the work is going, on top of whatever scene is on. w, from main.lua: { id, plan = { done, total }, turn = seconds so far,
-- team = sub-agents, waited = seconds he has been waiting for you, took = seconds the finished turn took, aside = it finished while another one is at work }, each of them may be missing.
--   the wall, left of the clock: one brick for each step of the plan, a flag once it is complete
--   the cups, right of the clock: one more at each of CUPS. After TIRED he can hardly keep his eyes open, after BAND he ties a headband on.
--   the crew: a small Clawd for each sub-agent, three at most
-- acts: scenes that depend on how long something took. own: they run on their own clock, a: seconds since they started
return function(K)
  local R, art, C, TOP, BOT, HOME, MARK = K.R, K.art, K.C, K.TOP, K.BOT, K.HOME, K.MARK
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local M = {}
  local CUPS, TIRED, BAND = { 120, 300, 600, 900, 1200, 1800 }, 600, 1200
  local WATCH, ASLEEP = 60, 300                            -- seconds until he sits down with his watch, until he nods off
  local function clamp(v, a, b) return v < a and a or v > b and b or v end
  local function lerp(a, b, q) return a + (b - a) * clamp(q, 0, 1) end
  local function sm(a, s, e) local q = clamp((a - s) / (e - s), 0, 1); return q * q * (3 - 2 * q) end
  local function arc(a, s, e) return a > s and a < e and sin((a - s) / (e - s) * PI) or 0 end
  local function blink(t) return t % 3.4 > 3.24 and "blink" or "open" end

  -- Which scene a mood gets. grade(took): claude.lua
  function M.act(mood, w, grade)
    if mood == "waiting" then return (w.waited or 0) >= ASLEEP and "asleep" or (w.waited or 0) >= WATCH and "watch" or mood end
    return mood == "done" and (w.aside and "nod" or grade(w.took)) or mood
  end

  ------------------------------------------------------------ beside the clock
  -- Things pile up from the ground and sink into it when they are no longer needed.
  local function cut(x, y, w, h, c) if y < BOT then R(x, y, w, min(h, BOT - y), c) end end
  local function pile() return { n = 0, at = -9, q = 0 } end
  local wall, cups = pile(), pile()
  local FALL = 0.45
  local function count(p, t, n, id)                        -- what is new falls into place, but not when another session comes on
    if p.id ~= id then p.id, p.n, p.at = id, n, -9 elseif n > p.n then p.old, p.n, p.at = p.n, n, t else p.n = n end
  end
  local function above(p, t, i)                            -- how high piece i still is
    local q = (t - p.at) / FALL
    return q < 1 and i > p.old and 80 * (1 - q * q) or 0
  end
  local function dust(p, t, x, w, y) local q = (t - p.at - FALL) / 0.35; if q > 0 and q < 1 then for s = 0, 1 do cut(x + s * w - 2 + (s * 2 - 1) * q * 8, y - 2 - q * 4, 4, 4, C.SOFT) end end end
  local function bricks(plan)                              -- laid, of how many: up to 10 lie one to a course, up to 20 in pairs, and more share them
    local n = min(plan[2], 20)
    return plan[2] > 20 and plan[1] * 20 // plan[2] or plan[1], n
  end
  local function draw_wall(t, sink)
    local plan = wall.plan
    local n, all = bricks(plan)
    local per = all > 10 and 2 or 1
    local w = per == 1 and 26 or 12
    for i = 1, all do
      local x, y = 24 + (i - 1) % per * 14, BOT - (i - 1) // per * 10 - 8 + sink
      if i <= n then y = y - above(wall, t, i); cut(x, y, w, 8, C.RED); cut(x, y + 6, w, 2, C.WINE)
        if per == 1 then for j = i % 2 * 6 + 6, 20, 12 do cut(x + j, y, 2, 6, C.WINE) end end      -- joints, staggered
      else
        local c = i == n + 1 and t % 1 < 0.5 and C.STEEL or C.SOOT      -- the one he is working on
        cut(x, y, w, 2, c); cut(x, y + 6, w, 2, c); cut(x, y, 2, 8, c); cut(x + w - 2, y, 2, 8, c)
      end
    end
    if n > 0 then dust(wall, t, 24, 26, BOT - (n - 1) // per * 10 + sink) end
    if n == all then
      local q = clamp((t - wall.at - FALL) / 0.4, 0, 1)
      local y, s = BOT - ((all - 1) // per + 1) * 10 - 20 * q + sink, sin(t * 5) > 0 and 2 or 0
      cut(36, y, 2, 20 * q, C.WHITE)
      if q == 1 then cut(38, y, 8, 8, C.GOLD); cut(46, y + s, 8, 8, C.GOLD); cut(46, y + s + 6, 8, 2, C.AMBER) end
    end
  end
  local function draw_cups(t, sink)
    for i = 1, cups.n do
      local x, y = 278 + (cups.n > 3 and sin(t * 1.7) * (i - 1) * 0.8 or 0), BOT - i * 14 + 2 + sink - above(cups, t, i)
      local h = i % 2 == 1 and x + 14 or x - 6              -- the handle, now on this side, now on that
      cut(x, y, 14, 12, C.WHITE); cut(x + 2, y, 10, 2, C.WOOD); cut(x, y + 10, 14, 2, C.SOFT)
      cut(h, y + 2, 6, 2, C.WHITE); cut(h, y + 8, 6, 2, C.WHITE); cut(i % 2 == 1 and h + 4 or h, y + 2, 2, 8, C.WHITE)
      if i == cups.n and cups.fresh and sink == 0 then for k = 0, 1 do local p = (t * 0.7 + k * 0.5) % 1; R(x + 3 + k * 6 + sin(t * 4 + k * 2) * 2, y - 6 - p * 12, 2, 6 - p * 4, C.SOFT) end end
    end
    if cups.n > 0 then dust(cups, t, 276, 18, BOT - (cups.n - 1) * 14 + sink) end
  end
  -- busy: he is at work; act: the scene that is on
  function M.side(t, dt, w, busy, act)
    local build, drink = (busy or act == "nod" and not w.aside) and w.plan, busy and w.turn or act == "beat" and w.took
    if build then wall.plan = w.plan; count(wall, t, (bricks(w.plan)), (w.id or "") .. w.plan[2]) end
    if drink then
      local n = 0; for i, s in ipairs(CUPS) do if drink >= s then n = i end end
      count(cups, t, n, w.id); cups.fresh = n > 0 and drink - CUPS[n] < 40
    end
    if act == "nod" and w.aside then dt = 0 end           -- what the one at work has piled up stays
    wall.q, cups.q = clamp(wall.q + (build and dt or -dt) * 3, 0, 1), clamp(cups.q + (drink and dt or -dt) * 3, 0, 1)
    if wall.q > 0 then draw_wall(t, (1 - wall.q) * 124) end
    if cups.q > 0 then draw_cups(t, (1 - cups.q) * 100) end
  end

  ------------------------------------------------------------ how he takes it
  function M.pose(P, t, w)
    local m, c = w.turn or 0, t % 7
    if t > wall.at + FALL and t < wall.at + FALL + 1 and wall.q == 1 then P.eye, P.lx, P.ly = "happy", -8, 2; P.sq = (P.sq or 0) + 8 * arc(t - wall.at - FALL, 0, 0.3)      -- one more step done
    elseif m >= TIRED and m < BAND then
      if c < 3.6 then P.eye, P.ly = "half", -6            -- high enough to be seen over the laptop
      elseif c < 5.4 then P.eye, P.ly = "shut", -8; P.sq = (P.sq or 0) + 6 * sm(c, 3.6, 5.4)
      elseif c < 6 then P.eye = "wide"; P.up = (P.up or 0) + 10 * arc(c, 5.4, 5.7) end
    end
  end
  function M.band(B, t, w)
    if (w.turn or 0) < BAND then return end
    local y, s = B.top + 6, sin(t * 4) > 0 and 2 or 0
    R(B.L, y, B.R - B.L, 6, C.BLUE); R(B.cx - 6, y, 12, 6, C.WHITE)
    R(B.R, y - 2, 6, 8, C.BLUE); R(B.R + 6, y + s, 10, 4, C.BLUE); R(B.R + 4, y + 6, 4, 8 + s, C.BLUE)
  end

  ------------------------------------------------------------ sub-agents
  local crew = {}
  -- sea(t, x): how high the water stands, when he surfs
  function M.crew(t, n, plan, sea)
    for i = 1, 3 do
      local c = crew[i]
      if i <= n then if not c or c.out then c = { at = t + i * 0.12 }; crew[i] = c end elseif c and not c.out then c.out = t end
      local q = c and (c.out and 1 - (t - c.out) / 0.5 or clamp((t - c.at) / 0.5, 0, 1))
      if q and q <= 0 and c.out then crew[i] = nil
      elseif q and q > 0 then
        local p = (t * 0.45 + i * 0.37) % 1                -- to the wall and back
        local x, left = 39 + i * 31 + cos(p * 2 * PI) * 5, p < 0.5
        local y = TOP - (sea and sea(t, x) - 2 or 0) - 130 * (1 - q) ^ 2
        local load = plan and left and not sea and q == 1
        K.clawd({ x = x, y = y, u = 2, eye = (t + i) % 3.1 > 2.9 and "blink" or "open", lx = left and -6 or 6, walk = not sea and q == 1 and t + i * 0.2 or nil,
          al = (load or q < 1) and -22 or 0, ar = (load or q < 1) and -22 or 0, sq = c.at and t - c.at > 0.5 and t - c.at < 0.65 and 4 or 0 })
        if load then R(x - 6, y - 24, 12, 4, C.RED); R(x - 6, y - 20, 12, 2, C.WINE) end
        if sea then R(x - 16, y - 2, 32, 4, i % 2 == 0 and C.PINK or C.GOLD) end
      end
    end
  end

  ------------------------------------------------------------ scenes
  local FACE = K.shape("00111100 01222210 12222221 12222221 12222221 12222221 01222210 00111100")
  local ZED = K.shape("1111 0010 0100 1111")
  M.acts = {
    watch = { own = true, c = C.GOLD,                      -- waiting for a while: he sits down and looks at his watch
      pose = function(a)
        local c = a % 8
        local hi = c > 5.4 and c < 7.4
        return { x = 116, duck = 20, sq = sin(a * 2.2) > 0.2 and 2 or 0, al = hi and -30 + sin(a * 12) * 6 or 14, ar = 6 - 6 * arc(c, 0.4, 1), rx2 = 4, lx = hi and 0 or 8, ly = hi and -2 or 4,
          eye = hi and "open" or c > 3 and c < 4.6 and "half" or blink(a) }
      end,
      front = function(a, B)
        local x, y = B.R + 14, B.ar - 8 - 6 * arc(a % 8, 0.4, 1)
        R(x + 12, y - 6, 8, 6, C.AMBER); art(FACE, x, y, 4, C.GOLD, C.WHITE)
        for k = 1, 3 do R(x + 15 + sin(a * 1.2) * k * 3, y + 15 - cos(a * 1.2) * k * 3, 2, 2, 0) end
        for k = 1, 2 do R(x + 15 + sin(a * 0.1 + 2) * k * 3, y + 15 - cos(a * 0.1 + 2) * k * 3, 2, 2, C.RED) end
        R(x + 15, y + 15, 2, 2, 0)
      end },
    asleep = { own = true, c = C.GOLD, sign = true,        -- waiting for ages: asleep, but the sign stays up
      pose = function(a) local c = a % 9; return { x = 104, duck = 20, sq = c > 7.8 and 2 or 8 + sin(a * 1.4) * 4, al = 8, ar = -4, rx2 = 6, eye = c > 7.9 and c < 8.7 and "half" or "shut", lx = 6 } end,
      front = function(a, B, _, _, mark)
        local c = a % 9
        local y, m = 58 + (c > 7.8 and 10 * (1 - sm(c, 7.8, 8)) or 10 * sm(c, 1, 7)), MARK[mark]      -- it droops, and he pulls it up again
        R(B.R + 48, y + 56, 4, B.ar + 28 - y - 56, C.WOOD); R(B.R + 18, B.ar + 4, 34, 6, C.SKIN)
        R(B.R + 18, y, 64, 56, C.GOLD); R(B.R + 18, y + 52, 64, 4, C.AMBER)
        art(m, B.R + 50 - m.w * 3, y + 6, 6, 0)
        for k = 0, 2 do local p = (a * 0.26 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 4 - p * 34, B.top - 8 - p * 60, p < 0.35 and 2 or p < 0.7 and 4 or 6, C.SOFT) end end
      end },
    nod = { own = true,                                    -- a small thing done: no need to stop the clock for it
      pose = function(a)
        local q = arc(a, 0.35, 0.75) + arc(a, 0.85, 1.25)
        return { x = HOME, sq = 2 + 12 * q, ly = 6 * q, eye = a > 0.3 and "happy" or "open", mouth = a > 1.3 and "smile" or nil, ar = a > 1.3 and -16 - 6 * arc(a, 1.3, 1.6) or 8, al = 8 }
      end,
      front = function(a, B)
        if a > 1 then local u = a < 1.1 and 2 or 4; art(MARK.done, B.L - 40 - 4.5 * u, B.top + 6 - 3 * u - (a > 1.1 and floor(a * 3) % 2 * 2 or 0), u, C.MINT) end
      end },
    beat = { own = true, c = C.MINT,                       -- a long haul: he jumps for joy until his legs give way
      pose = function(a)
        if a < 2.7 then local c = a % 0.9 / 0.9; local u = c < 0.75 and 4 * (c / 0.75) * (1 - c / 0.75) or 0; return { x = 116, up = u * (34 - a * 8), al = u > 0.05 and -34 or -10, ar = u > 0.05 and -34 or -10, eye = a < 1.8 and "happy" or "half", sq = c > 0.75 and 6 or 0 } end
        local q, c = sm(a, 2.7, 3.1), a % 5
        return { x = 116, duck = 20 * q, sq = 24 * q + (a > 3.1 and sin(a * 5) * 4 or 0), al = -34 + 28 * q, ar = -34 + 28 * q, lx2 = 10 * q, rx2 = 10 * q, ly = -10 * q, eye = c > 3.6 and c < 4.4 and "half" or "shut", mouth = a > 3.1 and (sin(a * 5) > 0 and "o" or "flat") or nil }
      end,
      front = function(a, B) if a > 3 then for k = 0, 1 do local p = (a * 0.8 + k * 0.5) % 1; R(k == 0 and B.L - 8 - p * 12 or B.R + 4 + p * 12, B.top - 4 - 14 * sin(p * PI), 4, 6, C.CYAN) end end end },
    cancelled = { own = true, still = true,                -- called off: a shrug, then he packs up and leaves
      pose = function(a)
        local q, go = arc(a, 0.4, 1.7), max(0, a - 2.7)
        return { x = 206 + go * 74, walk = go > 0 and a or nil, al = 18 - 34 * min(1, q * 2), ar = 18 - 34 * min(1, q * 2), lx2 = 6 * q, rx2 = 6 * q, lean = go > 0 and 4 or 0, lx = go > 0 and 6 or 0, sq = -4 * min(1, q * 2) + 8 * arc(a, 2.2, 2.7),
          eye = a < 0.4 and "wide" or a < 1.8 and "half" or blink(a), mouth = a > 0.4 and a < 2.4 and "flat" or nil }
      end,
      front = function(a, B)
        if a < 2.2 then K.laptop(206, 40 * (1 - sm(a, 1.7, 2.1)))
        else local y = lerp(TOP - 8, B.ar + 6, sm(a, 2.2, 2.6)); R(B.cx - 40, y, 80, 6, C.STEEL); R(B.cx - 40, y + 6, 80, 2, C.SLATE) end
      end },
  }
  -- Is there a wall on the left, are there cups on the right? A festival's decorations make way, see festivals.lua.
  function M.taken() return wall.q > 0, cups.q > 0 and cups.n > 0 end
  function M.doing() return wall.q > 0.5 and wall.n or nil, cups.q > 0.5 and cups.n or nil, #crew end
  M.names = { "work.wall", "work.cups", "work.tired", "work.band", "work.crew", "mood.watch", "mood.asleep", "mood.nod", "mood.beat", "mood.cancelled" }
  return M
end
