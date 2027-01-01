-- Stays: he settles in for a while, lunch takes twenty minutes. The fields: skits.lua and director.lua
-- Every part begins and ends in the pose of its stay, which goes by the common time t, so that they join up.
-- Names of parts for a preview: lunch.tea, bedtime.sheep
return function(K, props)
  local R, art, shape, C, TOP, HOME = K.R, K.art, K.shape, K.C, K.TOP, K.HOME
  local floor, sin, max, min = math.floor, math.sin, math.max, math.min
  local kit = K.kit
  local lerp, sm, span, arc, blink, breathe, yawning = kit.lerp, kit.sm, kit.span, kit.arc, kit.blink_story, kit.breathe, kit.yawning
  local burst, above, zzz, sweat, mouth, bang, gape = props.burst, props.above, props.zzz, props.sweat, props.mouth, props.bang, props.gape
  local WHITE, SOFT, GOLD, CYAN, MINT, STEEL, BLUE, SKIN, DEEP, WOOD, SOOT = C.WHITE, C.SOFT, C.GOLD, C.CYAN, C.MINT, C.STEEL, C.BLUE, C.SKIN, C.DEEP, C.WOOD, C.SOOT
  local stays = {}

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

  --- @section timed
  --- @action lunch
  --- @en Sits down with three rice balls and has a leisurely lunch. | 12:00 to 12:20
  --- @zh 坐下来，摆开三个饭团，慢慢吃。 | 12:00～12:20
  --- @film partly:10
  stays[#stays + 1] = { name = "lunch", low = 8, high = 20, hat = true,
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
      --- @section stays
      --- @action lunch.bite
      --- @en Takes a bite and chews. | 6 times, spread over the lunch
      --- @zh 咬一口，嚼一嚼。 | 6 次，分散在整顿饭里
      --- @film partly
      { name = "bite", dur = 4.4, weight = 4, rest = 30, when = function() return eaten % 3 < 2 and eaten < goal() end, done = function() eaten = eaten + 1 end, set = function() eaten = 0 end,
        pose = nibble, front = function(a, B) plate(2 - eaten // 3, 0); nibbled(a, B) end },
      --- @action lunch.gulp
      --- @en Stuffs the rest into its cheeks and takes the next rice ball from the plate. | Twice
      --- @zh 把剩下的全塞进腮帮子，再从盘里拿下一个。 | 2 次
      --- @film partly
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
      --- @action lunch.tea
      --- @en Takes a sip of hot tea and sighs. | Now and then
      --- @zh 喝口热茶，舒服地叹口气。 | 偶尔
      --- @film partly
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
      --- @action lunch.offer
      --- @en Holds the rice ball out to you, thinks again, and hugs it. | Less often
      --- @zh 把饭团递给你，想了想，又抱回去了。 | 较少
      --- @film partly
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
      --- @action lunch.daze
      --- @en Stares into space until a grain of rice drops. | Now and then
      --- @zh 望着天发呆，直到掉了一粒米。 | 偶尔
      --- @film partly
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
    --- @action lunch.last
    --- @en Finishes everything, then finds one last grain on its cheek. | 12:19:46
    --- @zh 全部吃完，发现脸上还粘着一粒米。 | 12:19:46
    --- @film partly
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
  local OUT, CAP = 3.4, 3.4 + props.CAP                                  -- he reaches for the cap, it is on his head
  local SHEEP = shape("01111000 11111122 11111122 11111100 01111000 02002000")
  local function dozy(t) return kit.dozy(t, HOME) end
  local function capped(t, B, dy, f) K.nightcap(B.L, B.top + (dy or 0), f or sin(t * 1.4) > 0 and 2 or 0) end
  --- @section timed
  --- @action bedtime
  --- @en Yawns, tosses its nightcap up and catches it on its head, then sits there getting sleepier. | 22:50 to 23:00
  --- @zh 打个大哈欠，把睡帽抛起来用头接住，然后坐着越来越困。 | 22:50～23:00
  --- @film night:11
  stays[#stays + 1] = { name = "bedtime", low = 10, high = 24, drowsy = true,      -- if there is work he takes his cap along, see sleepy.lua
    at = function(now) if now.hour == 22 and now.min >= 50 then local left = 59 * 60 + 48 - now.min * 60 - now.sec; return left > -2 and left end end,
    first = { name = "first", dur = 7.4,                                 -- out comes the nightcap
      back = function(a) props.cap_out(a - OUT) end,
      pose = function(a, t)
        local P = { x = HOME, eye = "half", sq = breathe(a * 0.7) }
        if a < OUT then yawning(P, a, 0.8); if a < 0.4 then P.eye = "open" end
        elseif a < 6 then props.cap_on(P, a - OUT); if a >= CAP then P.eye, P.mouth = "happy", a > 5.4 and "smile" or nil end
        else local q = sm(a, 6.1, 6.6); P = dozy(t); P.duck, P.al, P.ar, P.up = 16 * q, kit.LAP * q, kit.LAP * q, 14 * arc(a, 6.05, 6.65); P.lean = P.lean * sm(a, 6.4, 7.4); if q < 1 then P.sit = nil end end
        return P
      end,
      front = function(a, B, P, t)
        if a < OUT then gape(a, B, 0.9) elseif a < CAP then props.cap_up(a - OUT, B)
        else capped(t, B, 0, a < CAP + 0.3 and -4 or nil) end
      end },
    stay = { name = "stay", hops = true, pose = function(_, t) return dozy(t) end, front = function(_, B, _, t) capped(t, B) end },
    again = { name = "again", dur = 0.5, pose = function(a, t) local P = dozy(t); P.up = 14 * arc(a, 0, 0.5); return P end, front = function(_, B, _, t) capped(t, B) end },
    parts = {
      --- @section stays
      --- @action bedtime.yawn
      --- @en Yawns. | Now and then
      --- @zh 打哈欠。 | 偶尔
      --- @film night
      { name = "yawn", dur = 3.6, rest = 120, pose = function(a, t) local P = dozy(t); yawning(P, a, 0.3); return P end, front = function(a, B, _, t) capped(t, B); gape(a, B, 0.4) end },
      --- @action bedtime.nod
      --- @en Nods off, nearly tips over, and wakes with a start. | More often
      --- @zh 点着头睡过去，差点歪倒，一下惊醒。 | 较常见
      --- @film night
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
      --- @action bedtime.slip
      --- @en The nightcap slides over its eyes, and it pushes it back up. | Less often
      --- @zh 睡帽滑下来盖住眼睛，再推回去。 | 较少
      --- @film night
      { name = "slip", dur = 5.6, weight = 0.8, rest = 200,              -- who turned off the light?
        pose = function(a, t)
          local P, w = dozy(t), span(a, 1.7, 1.9, 3.1, 3.3)
          P.lean = P.lean * (1 - span(a, 0, 0.6, 4.6, 5.6))
          if a > 1.4 and a < 3.1 then P.eye, P.mouth = "none", "o"; P.al, P.ar = lerp(kit.LAP, -4 + floor(a * 7) % 2 * 10, w), lerp(kit.LAP, -4 + floor(a * 7 + 1) % 2 * 10, w); P.dx = floor(a * 7) % 2 * 2
          elseif a >= 3.1 and a < 3.6 then P.al, P.ar, P.eye, P.sq = -26, -26, "wide", 8 * arc(a, 3.1, 3.4)
          elseif a >= 3.6 and a < 4.6 then P.eye, P.mouth = a > 3.9 and a < 4.02 and "blink" or "open", "flat"; P.ly = -6 end
          return P
        end,
        front = function(a, B, _, t) capped(t, B, 16 * sm(a, 0.4, 0.6) + 18 * sm(a, 1.2, 1.4) - 34 * sm(a, 3.1, 3.3)) end },
      --- @action bedtime.sheep
      --- @en Counts sheep. The third one does it. | Less often
      --- @zh 数羊，数到第三只就睡着了。 | 较少
      --- @film night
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
    --- @action bedtime.last
    --- @en Yawns once more and falls asleep, just in time for 23:00. | 22:59:48
    --- @zh 再打一个哈欠，睡着，正好 23:00。 | 22:59:48
    --- @film night:16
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

  return stays
end
