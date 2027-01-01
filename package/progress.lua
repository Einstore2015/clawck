-- How the work is going, on top of whatever scene is on. w, from main.lua: { id, plan = { done, total }, turn = seconds so far, round = which prompt of the day it is,
-- team = sub-agents, waited = seconds he has been waiting for you, took = seconds the finished turn took, aside = it finished while another one is at work }, each of them may be missing.
--   the wall, left of the clock: one brick for each step of the plan, a flag once it is complete
--   the cups, right of the clock: one more at each of CUPS. After TIRED he can hardly keep his eyes open, after BAND he ties a headband on.
--   the crew: a small Clawd for each sub-agent, three at most
-- acts: scenes that depend on how long something took, two more ways to think, the one for compacting the memory, two for waiting for the background, and a second way to ask for you. own: they run on their own clock, a: seconds since they started
--   alert = true: the clock sinks, he walks up close and a big sign comes up, all in the colour c; sign: he brings a sign of his own
--   bare = true: no festival hat meanwhile, he needs his head or the room above it
--   Without alert it is played on top of the clock like any other scene.
return function(K)
  local R, art, C, TOP, BOT, HOME, MARK = K.R, K.art, K.C, K.TOP, K.BOT, K.HOME, K.MARK
  local floor, sin, cos, abs, max, min, PI = math.floor, math.sin, math.cos, math.abs, math.max, math.min, 3.14159
  local M = {}
  local CUPS, TIRED, BAND = { 120, 300, 600, 900, 1200, 1800 }, 600, 1200
  local WATCH, ASLEEP = 60, 300                            -- seconds until he sits down with his watch, until he nods off
  local kit = K.kit; local props = kit.props(K)
  local clamp, lerp, sm, arc, blink = kit.clamp, kit.lerp, kit.sm, kit.arc, kit.blink

  -- Which scene a mood gets. grade(took): claude.lua; ask: the one a preview wants; hat: it is a festival
  -- Thinking: another one for each prompt, and the same all through the turn. "thinking" itself, the bubble, is in flat.lua.
  -- Waiting for the background: chance decides the first time, after that they take turns, and one lasts as long as the wait.
  local THINKS = { "thinking", "bulb", "spark" }
  local WAITS, turn, waits = { "hourglass", "coffee" }, nil, false
  local asked, knocks = false, true                        -- he is waiting for you; and this time he knocks
  function M.act(mood, w, grade, ask, hat)
    if mood ~= "background" then waits = false
    else
      if not waits then waits, turn = true, turn and 3 - turn or math.random(2) end
      for i, name in ipairs(WAITS) do if ask == name then turn = i end end
      return WAITS[turn]
    end
    if mood == "thinking" then
      for _, name in ipairs(THINKS) do if ask == name then return name end end
      local name = THINKS[(w.round or 0) % #THINKS + 1]
      return hat and M.acts[name] and M.acts[name].bare and mood or name      -- he keeps his hat on
    end
    if mood ~= "waiting" then asked = false
    else                                                   -- the first minute: he waves and knocks by turns, one way each time you are asked
      if not asked then asked, knocks = true, not knocks end
      if ask == "knock" or ask == mood then knocks = ask == "knock" end
      return (w.waited or 0) >= ASLEEP and "asleep" or (w.waited or 0) >= WATCH and "watch" or knocks and "knock" or mood
    end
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
  --- @section progress
  --- @action work.wall
  --- @en A wall grows left of the clock, one brick for each step of the plan. The next one blinks, and a flag goes up at the end. | The agent has a plan
  --- @zh 时钟左边砌墙，计划每完成一步多一块砖。下一块会闪，全部完成就插上旗子。 | agent 有计划
  --- @film partly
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
  --- @action work.cups
  --- @en Coffee mugs pile up right of the clock. | After 2, 5, 10, 15, 20 and 30 minutes
  --- @zh 时钟右边的咖啡杯越摞越高。 | 第 2、5、10、15、20、30 分钟
  --- @film partly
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
  --- @action work.tired
  --- @en Can hardly keep its eyes open, nods off and starts up again. | From 10 to 20 minutes
  --- @zh 眼皮打架，睡过去又惊醒。 | 10～20 分钟
  --- @film partly:8
  function M.pose(P, t, w)
    local m, c = w.turn or 0, t % 7
    if t > wall.at + FALL and t < wall.at + FALL + 1 and wall.q == 1 then P.eye, P.lx, P.ly = "happy", -8, 2; P.sq = (P.sq or 0) + 8 * arc(t - wall.at - FALL, 0, 0.3)      -- one more step done
    elseif m >= TIRED and m < BAND then
      if c < 3.6 then P.eye, P.ly = "half", -6            -- high enough to be seen over the laptop
      elseif c < 5.4 then P.eye, P.ly = "shut", -8; P.sq = (P.sq or 0) + 6 * sm(c, 3.6, 5.4)
      elseif c < 6 then P.eye = "wide"; P.up = (P.up or 0) + 10 * arc(c, 5.4, 5.7) end
    end
  end
  --- @action work.band
  --- @en Has tied on a headband and is wide awake. | After 20 minutes
  --- @zh 绑上头带，又精神了。 | 20 分钟以上
  --- @film partly:4
  function M.band(B, t, w)
    if (w.turn or 0) < BAND then return end
    local y, s = B.top + 6, sin(t * 4) > 0 and 2 or 0
    R(B.L, y, B.R - B.L, 6, C.BLUE); R(B.cx - 6, y, 12, 6, C.WHITE)
    R(B.R, y - 2, 6, 8, C.BLUE); R(B.R + 6, y + s, 10, 4, C.BLUE); R(B.R + 4, y + 6, 4, 8 + s, C.BLUE)
  end

  ------------------------------------------------------------ sub-agents
  --- @action work.crew
  --- @en Small Clawds drop in, up to three, and carry bricks if there is a wall. They float along when Clawd surfs. | One for each sub-agent
  --- @zh 天上掉下几只小 Clawd，最多三只。有墙时帮忙搬砖，冲浪时跟着漂。 | 每个分身一只
  --- @film partly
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
  -- Compacting: pages come out of his head into a case, he stamps it flat and zips it, and it goes back in as one small cube.
  local LOOP, PAGES, HITS, DOWN, ZIP, CUBE, IN = 9, 8, { 3.5, 4.1, 4.7 }, 5.6, 6.6, 7.3, 7.9      -- ZIP: when the zip is shut, CUBE: the cube is over his head, IN: and in it
  local spring = kit.spring
  local burst, palm = props.burst, props.palm
  local breathe = kit.breathe
  local BULB = K.shape("011110 121111 121111 111111 011110 001100 003300 003300")
  local STARS = { K.shape("00000 00000 00100 00000 00000"), K.shape("00000 00100 01110 00100 00000"), K.shape("00100 00100 11111 00100 00100"), K.shape("10101 01110 11111 01110 10101") }
  local THINK = { K.shape("111 010 010 010 010"), K.shape("101 101 111 101 101"), K.shape("111 010 010 010 111"), K.shape("1001 1101 1111 1011 1001"), K.shape("101 101 110 101 101") }
  local TOSS, CATCH, DROP = 3.75, 4.65, 8                  -- the hourglass leaves his hands, sits on his head, slips off
  local WIDE = { 10, 10, 8, 4, 2, 4, 8, 10, 10 }           -- half as wide as the hourglass is, row by row
  -- x: its middle, y: where it stands, q: how much has run through, k: quarter turns while it flies
  local function glass(x, y, q, k)
    k = (k or 0) % 4
    if k == 2 then q = 1 - q end
    local function r(a, b, w, h, c) if k % 2 == 1 then R(x - 22 + b, y - 22 + a, h, w, c) else R(x + a, y - 44 + b, w, h, c) end end
    r(-14, 0, 28, 4, C.WOOD); r(-14, 40, 28, 4, C.WOOD); r(-14, 0, 28, 2, C.AMBER)
    for i, w in ipairs(WIDE) do
      local b = i * 4
      r(-w - 2, b, w * 2 + 4, 4, C.CYAN); r(-w, b, w * 2, 4, 0)
      if i <= 4 and i > 4 * q or i >= 6 and i > 10 - 4 * q - 0.5 then r(-w, b, w * 2, 4, C.GOLD) end
    end
    if q > 0 and q < 1 and k == 0 then r(-1, 16, 2, 24, C.GOLD) end
  end
  local function lift(c) return K.kit.span(c, 1, 1.4, 2.1, 2.5) + K.kit.span(c, 3.6, 4, 4.9, 5.3) end      -- the mug on its way to his mouth
  local function case(c)                                   -- how high and how wide the case is
    if c > 8.5 then return 32 * sm(c, 8.5, 8.8), 96 end    -- the next one, just before the loop begins again
    local h, w = 32, 96 - 28 * sm(c, DOWN + 0.1, ZIP)
    for i, s in ipairs(HITS) do if c >= s then h = 32 - i * 7 + spring(c - s, 5); w = w + 2 * spring(c - s, 5) end end
    return h, w
  end
  M.acts = {
    -- Thinking, two: the light goes on over his head, and he is delighted, but it was not that good an idea.
    --- @section messages
    --- @action mood.bulb
    --- @en A bulb flickers over its head and lights up. Clawd is delighted, until it goes out again. | The same
    --- @zh 头上的灯泡闪几下，亮了，高兴地举手。没多久又灭了，还得接着想。 | 同上
    --- @film partly:8
    bulb = { own = true,
      pose = function(a)
        local c = a % 8
        local P = { x = 206, al = 10, ar = 10, sq = breathe(a), eye = blink(a), ly = -5, turn = 0.16 * sm(c, 0.2, 0.6) * (1 - sm(c, 5.9, 6.3)) }
        if c < 2.3 then P.al = 4 + 3 * sin(a * 3)          -- his hand at his chin
        elseif c < 3.2 then P.eye = "wide"; P.al = 4
        elseif c < 5.6 then P.al = -30 + 3 * sin(a * 9); P.eye = "happy"; P.mouth = "smile"; P.up = 14 * arc(c, 3.2, 3.6) + 8 * arc(c, 3.7, 4); P.sq = 8 * arc(c, 3.55, 3.75)
        elseif c < 6.3 then P.eye = "wide"
        else P.eye, P.mouth = c < 7.4 and "half" or P.eye, "flat"; P.sq = 8 * arc(c, 6.3, 7.4) end
        return P
      end,
      front = function(a, B)
        local c = a % 8
        local on = c >= 3.2 and c < 5.6
        local flick = (c > 2.3 and c < 3.2 or c > 5.6 and c < 6.2) and floor(c * 11) % 3 == 0
        local x, y = B.hat and B.L - 34 or B.cx - 12, max(16, B.top - 40)      -- beside the hat, if he wears one; never off the screen
        art(BULB, x, y, 4, on and C.GOLD or flick and C.AMBER or C.SLATE, (on or flick) and C.WHITE or C.STEEL, C.STEEL)
        if on then
          local s = floor(a * 5) % 2 * 2
          for _, q in ipairs({ { -14 - s, 8, 8, 4 }, { 30 + s, 8, 8, 4 }, { -10 - s, -6 - s, 6, 4 }, { 28 + s, -6 - s, 6, 4 }, { 10, -8 - s, 4, 6 } }) do R(x + q[1], y + q[2], q[3], q[4], C.GOLD) end
        end
        if c > 6.2 and c < 7.2 then for k = 0, 1 do local q = c - 6.2 - k * 0.2; if q > 0 then R(x + 6 + k * 8 + sin(q * 8) * 2, y - 4 - q * 10, 6 - q * 4, 6 - q * 4, C.SOFT) end end end      -- it has gone out
      end },
    -- Three: he paces up and down under the word. Star, word and dots after clawd-400 by khiqwq, no. 190.
    --- @action mood.spark
    --- @en Paces up and down under the word THINK, with a twinkling star and dots that come and go. | The same; not on a festival's big day, when it wears a hat
    --- @zh 在 THINK 下面来回踱步，旁边的小星星一闪一闪，省略号循环变长。 | 同上；节日当天戴着帽子时不演
    --- @film partly:6
    spark = { own = true, still = true, bare = true,
      pose = function(a)
        local c = a % 6
        local q = sm(c, 0, 1.4) - sm(c, 3, 4.4)            -- there and back
        local go = c < 1.4 or c > 3 and c < 4.4
        return { x = 198 + 16 * q, walk = go and a or nil, turn = 0.16 * (sm(c, 5.7, 6) + 1 - sm(c, 2.7, 3) - sm(c, 2.7, 3) * (1 - sm(c, 5.7, 6))), al = 8, ar = 8, ly = go and 2 or -6, sq = go and 0 or breathe(a), eye = blink(a) }
      end,
      front = function(a)
        local x, y, lit = 168, 22, floor(a * 9) % 16       -- lit: the letter the light is passing over
        art(STARS[({ 1, 2, 3, 4, 3, 2 })[floor(a * 7) % 6 + 1]], x - 26, y, 4, C.GOLD)
        for i, l in ipairs(THINK) do art(l, x, y, 4, lit == i and C.WHITE or abs(lit - i) == 1 and C.LITE or C.SKIN); x = x + l.w * 4 + 4 end
        for k = 0, floor(a * 2.5) % 4 - 1 do R(x + k * 8, y + 16, 4, 4, C.SKIN) end
        for k = 0, 5 do local p = (a * 0.35 + k * 0.29) % 1; if p < 0.85 then R(150 + k * 22 + sin(a + k * 2) * 4, 56 - p * 10 + k % 2 * 4, 2, 2, ({ C.CYAN, C.PINK, C.MINT })[k % 3 + 1]) end end
      end },
    --- @action mood.compact
    --- @en Pages fly out of its head into a case. Clawd stamps it flat, zips it up, and puts the small cube that is left back into its head. | The agent is compacting its memory
    --- @zh 纸页从脑袋里飞进箱子，跳上去踩扁，拉上拉链，剩下一个小方块，再放回脑袋里。 | agent 在整理记忆（压缩上下文）
    --- @film partly:9
    compact = { own = true, still = true, bare = true,
      pose = function(a)
        local c = a % LOOP
        local h, P = case(c), { x = 206, al = 8, ar = 8, eye = blink(a) }
        if c < 2.4 then                                    -- each page gives his head a small push
          local k = floor(c / 0.3)
          local side, q = k % 2 * 2 - 1, c % 0.3
          P.sq, P.lx, P.ly = 6 * arc(q, 0, 0.18), side * 4, -4
          if side < 0 then P.al = -14 else P.ar = -14 end
        elseif c < 3 then P.ly = 2; P.sq = 8 * sm(c, 2.75, 2.95); P.eye = c < 2.7 and "wide" or "open"      -- too much for the case
        elseif c < HITS[3] + 0.5 then
          local from, to = 3, HITS[1]
          for i = 1, 2 do if c >= HITS[i] then from, to = HITS[i] + 0.15, HITS[i + 1] end end
          P.y = -(c < HITS[1] and h * sm(c, 3, 3.3) or h)  -- up on the case from here, and down with it
          P.up = (from == 3 and 18 or 20) * arc(c, from, to)
          P.brow, P.eye = "angry", "open"
          if P.up > 2 then P.al, P.ar = -22, -22 end
          for _, s in ipairs(HITS) do P.sq = (P.sq or 0) + 14 * arc(c, s - 0.02, s + 0.2) end
          if c > HITS[3] + 0.1 then P.brow, P.eye = nil, "happy" end
        elseif c < DOWN then P.y = -h * (1 - sm(c, 5.3, DOWN)); P.up = 16 * arc(c, 5.2, DOWN); P.eye = "happy"
        elseif c < ZIP then local q = sm(c, DOWN + 0.1, ZIP); P.duck, P.al, P.ar, P.lx, P.ly, P.lean = 6, 14, 18, lerp(-8, 8, q), 6, lerp(-6, 6, q)
        elseif c < IN then local q = sm(c, ZIP + 0.1, CUBE); P.al, P.ar, P.ly = lerp(16, -26, q), lerp(16, -26, q), lerp(6, -8, q)
        else P.sq = 14 * arc(c, IN, IN + 0.3); P.eye = "happy"; P.mouth = c < 8.6 and "smile" or nil; P.al, P.ar = -8, -8 end
        return P
      end,
      front = function(a, B)
        local c = a % LOOP
        local h, w = case(c)
        if a < 0.6 then h = 32 * sm(a, 0.3, 0.6) end      -- the very first one
        local x, y, lines = 206 - w / 2, TOP - h, { C.CYAN, C.PINK, C.MINT }
        local function page(px, py, i, l) R(px - 8, py, 16, l or 20, C.WHITE); for k = 0, 2 do if 4 + k * 5 < (l or 20) - 2 then R(px - 5, py + 4 + k * 5, k == 2 and 6 or 10, 2, lines[(i + k) % 3 + 1]) end end end
        if c < ZIP or c > 8.5 then
          for i = 1, PAGES do                              -- in flight, then sticking out of the case until he has stamped them in
            local q = (c - i * 0.3 + 0.3) / 0.55
            local side = i % 2 * -2 + 1
            if q > 0 and q < 1 then page(206 + side * (26 * q + 150 * q * (1 - q)), lerp(B.top - 14, y - 4, q) - 90 * q * (1 - q), i)
            elseif q >= 1 and c < HITS[2] then local up = (c < HITS[1] and 3 + i * 0.6 or 3) + i * 5 % 3 * 2; page(206 + side * (6 + i * 4), y - up, i, up + 2) end
          end
          R(x, y, w, h, C.BLUE); R(x, y, w, 4, C.CYAN); R(x, TOP - 4, w, 4, C.SLATE)
          if c > HITS[3] and c < ZIP then                  -- the zip
            local tab = x + 4 + (w - 12) * sm(c, DOWN + 0.1, ZIP)
            for k = 0, w // 6 - 1 do R(x + 2 + k * 6, y + 4, 4, 2, x + 2 + k * 6 < tab and C.GOLD or C.SLATE) end
            R(tab, y + 2, 6, 10, C.GOLD); R(tab, y + 10, 6, 2, C.AMBER)
          elseif h > 14 then R(x + 8, y + 10, 4, 4, C.GOLD); R(x + w - 12, y + 10, 4, 4, C.GOLD) end
        elseif c < IN then                                 -- the cube, clipped by his head as it sinks in
          local head = B.top
          local cy = lerp(TOP - 20, head - 34, sm(c, ZIP + 0.1, CUBE)) + 36 * sm(c, IN - 0.25, IN)
          local l = c > IN - 0.25 and min(20, head - cy) or 20
          if l > 0 then R(194, cy, 24, l, C.BLUE); R(194, cy, 24, min(l, 4), C.CYAN); if l > 12 then R(194, cy + 8, 24, 4, C.GOLD) end end
        end
        for _, s in ipairs(HITS) do                        -- dust to both sides
          local q = (c - s) / 0.4
          if q > 0 and q < 1 then for k = -1, 1, 2 do R(206 + k * (52 + q * 14) - 3, TOP - 6 - q * 8, 6 - q * 2, 6 - q * 2, C.SOFT) end end
        end
        burst(206, TOP - 10, c, ZIP, C.GOLD); burst(B.cx, B.top - 8, c, IN, C.GOLD)
      end },
    -- Waiting for the background, one: he dozes over the hourglass, tosses it onto his head and balances it until it has run out again.
    --- @action mood.hourglass
    --- @en Dozes off over an hourglass, wakes when it has run out, tosses it up and balances it on its head until it is empty again. | The agent is waiting for a background task; takes turns with the coffee
    --- @zh 守着沙漏打瞌睡，漏完惊醒，把它抛起来用头顶住，摇摇晃晃直到又漏完。 | agent 在等后台任务，和喝咖啡轮流出现
    --- @film partly:9
    hourglass = { own = true, still = true,
      pose = function(a)
        local c = a % 9
        local P = { x = 206, al = 10, ar = 10, sq = breathe(a), eye = blink(a) }
        if c < 3.2 then
          P.ly = 4; P.eye = c > 2.4 and "shut" or c > 1.3 and "half" or P.eye
          P.sq = P.sq + 10 * sm(c, 1.3, 3)
        elseif c < TOSS then P.eye = "wide"; P.sq = 10 * sm(c, 3.5, TOSS); P.up = 8 * arc(c, 3.2, 3.45)
        elseif c < CATCH then P.al, P.ar, P.ly, P.sq = -24, -24, -8, 0
        elseif c < DROP then                               -- the longer it goes on, the more he sways
          local s = sin((c - CATCH) * 4.2)
          P.sq = 12 * arc(c, CATCH, CATCH + 0.3); P.lean = s * lerp(3, 11, (c - CATCH) / 3)
          P.al, P.ar, P.lx2, P.rx2 = 2 + s * 12, 2 - s * 12, 4, 4
          P.ly = -7; P.eye = c > 7.7 and "wide" or P.eye; P.mouth = c < 7.7 and "flat" or "o"
        elseif c < 8.4 then P.al, P.ar, P.eye = -6, -6, "wide"
        else P.eye, P.mouth = "happy", "smile"; P.sq = 10 * arc(c, 8.4, 8.7) end
        return P
      end,
      front = function(a, B)
        local c = a % 9
        local head = max(46, B.top - (B.hat and 14 or 0))      -- any higher and it leaves the screen
        if c < TOSS then glass(206, TOP, min(1, (c + 0.6) / 3.8))
        elseif c < CATCH then                              -- one and a half turns, so what was below is on top again
          local q = (c - TOSS) / (CATCH - TOSS)
          glass(lerp(206, B.cx, q), lerp(TOP, head, q) - 72 * q * (1 - q), 1, floor(q * 6 + 0.5))
        elseif c < DROP then glass(B.cx, head, min(1, (c - CATCH) / 3.1))
        elseif c < 8.4 then local q = (c - DROP) / 0.4; glass(206, lerp(head, TOP, q * q), 1, floor(q * 2 + 0.5))
        else glass(206, TOP, (c - 8.4) / 3.8) end
        burst(206, TOP - 24, c, 3.2, C.GOLD)
      end },
    -- Two: a sip, then all of it at once, which is too much. The mug is empty, and a pot comes down from above.
    --- @action mood.coffee
    --- @en Sips its coffee, downs the rest and gets the jitters. Only a drop is left, until a pot comes down from above and fills the mug again. | The agent is waiting for a background task; takes turns with the hourglass
    --- @zh 抿一口咖啡，再一口闷掉，激动得发抖。杯子只剩一滴，天上伸下来一个咖啡壶续杯。 | agent 在等后台任务，和玩沙漏轮流出现
    --- @film partly:10
    coffee = { own = true,
      pose = function(a)
        local c = a % 10
        local P = { x = 200, al = 12, ar = 4, rx2 = 4, sq = breathe(a), eye = blink(a), lx = 4 }
        if c < 1 then P.mouth, P.ly = c > 0.3 and "o" or nil, 2      -- blows on it
        elseif c < 2.5 then P.ar = 4 + 6 * lift(c); P.eye = lift(c) > 0.6 and "shut" or P.eye
        elseif c < 3.6 then P.eye, P.mouth = "happy", "smile"
        elseif c < 5.3 then P.eye = lift(c) > 0.5 and "shut" or "open"; P.lean = 7 * lift(c); P.sq = c > 4 and c < 5 and sin(c * 18) > 0 and 4 or 0
        elseif c < 6.4 then P.eye, P.mouth, P.lx = "wide", "flat", 0; P.dx = floor(a * 20) % 2 * 4 - 2; P.sq = -4; P.al = floor(a * 20) % 2 * 6
        elseif c < 7.6 then P.ar = -8; P.lx, P.ly = 8, 0; P.eye = c > 7.2 and "half" or "open"; P.mouth = c > 7 and "sad" or "flat"
        elseif c < 9.2 then P.ar = -2; P.lx, P.ly = 8, -6; P.eye = c < 8.1 and "wide" or "open"; P.mouth = c > 8.2 and "smile" or nil
        else P.eye, P.mouth = "happy", "smile" end
        return P
      end,
      front = function(a, B)
        local c = a % 10
        local up, over = lift(c), c > 6.5 and c < 7.6      -- over: upside down
        local x, y = lerp(B.R + 2, B.cx - 2, up), lerp(B.ar - 16, B.ey + (c > 3.6 and 12 or 18), up)
        if up > 0.2 then R(x + 18, y + 4, max(0, B.R - x - 10), 12, C.SKIN); R(x + 18, y + 14, max(0, B.R - x - 10), 2, C.DEEP) end      -- his arm, in front of him
        R(x, y, 20, 18, C.WHITE); R(x, over and y or y + 14, 20, 4, C.SOFT)
        R(x + 20, y + 4, 6, 2, C.WHITE); R(x + 24, y + 4, 2, 10, C.WHITE); R(x + 20, y + 12, 6, 2, C.WHITE)
        local full = c < 4.6 or c > 8.4
        if not over then R(x + 2, y, 16, 2, full and C.WOOD or C.SLATE) end
        if full and up == 0 then for k = 0, 2 do local p = (a * 0.6 + k / 3) % 1; R(x + 3 + k * 6 + sin(a * 4 + k * 2) * 2 + (c > 0.3 and c < 1 and p * 14 or 0), y - 6 - p * 18, 4, 6 - p * 4, C.SOFT) end end
        if over then local q = (c - 6.8) / 0.4; if q > 0 and q < 1 then R(x + 8, y + 18 + 34 * q * q, 4, 6, C.WOOD) end end
        if c > 5.3 and c < 6.4 then for k = 0, 1 do local s = floor(a * 12) % 2 * 4; R(B.L - 12 - s, B.top + 4 + k * 14, 8, 2, C.GOLD); R(B.R + 4 + s, B.top - 8 + k * 6, 8, 2, C.GOLD) end end
        local down = K.kit.span(c, 7.6, 8, 9, 9.3)
        if down > 0 then                                   -- the pot, spout to the left
          local px, py = x + 14, lerp(-40, 14, down)
          if c > 8.1 and c < 8.95 then R(px - 6, py + 12, 4, y - py - 10, C.WOOD) end
          R(px - 8, py + 8, 10, 4, C.STEEL); R(px, py, 28, 28, C.STEEL); R(px + 2, py + 10, 24, 14, C.WOOD); R(px + 4, py - 4, 20, 4, C.RED); R(px + 28, py + 4, 8, 4, C.RED); R(px + 32, py + 4, 4, 18, C.RED)
        end
      end },
    --- @action mood.knock
    --- @en Comes right up to the glass, knocks on it twice, looks whether you heard, and knocks again. | The same; takes turns with waving
    --- @zh 凑到玻璃跟前，叩叩敲两下，停下来看你听见没有，再敲。 | 同上，和挥手轮流出现
    --- @film partly:7
    knock = { own = true, alert = true, c = C.GOLD,                      -- waiting for you, the other way: right up to the glass, two knocks on it, and a look whether you heard
      pose = function(a)
        local c = (a - 0.5) % 3.2
        local hit = a > 0.5 and max(arc(c, 0.2, 0.42), arc(c, 0.55, 0.77)) or 0
        local P = { x = 106, u = 14, z = 9, al = -6, rx2 = -16, lx2 = -16, sq = 5 * hit, lx = 5, ly = 1, eye = "open" }
        if c > 1 then P.lx = c < 1.5 and 0 or c < 2 and -6 or c < 2.5 and 6 or 0; P.ly = -2; P.eye = c > 2.75 and c < 2.9 and "blink" or c < 1.5 and "wide" or "open"; P.lean = c > 1.5 and c < 2 and -6 or c >= 2 and c < 2.5 and 6 or 0 end
        return P
      end,
      front = function(a, B)
        palm(B.L + 2, B.al + 24, B.u)                      -- one hand to lean on
        local c = (a - 0.5) % 3.2
        local up = a > 0.5 and K.kit.span(c, 0, 0.18, 0.8, 1.05) or 0
        local hit = a > 0.5 and max(arc(c, 0.2, 0.42), arc(c, 0.55, 0.77)) or 0
        local x, y = lerp(B.R - 4, B.cx + 20, up), lerp(B.ar + 24, B.ey + 30, up) - 6 * (1 - hit) * up
        if up < 0.1 then palm(x, y, B.u)
        else
          local s = 14 + 3 * hit                           -- a fist, flattened as it lands
          R(x - s - 2, y - 14, s * 2 + 4, 30, C.DEEP); R(x - s, y - 14, s * 2, 28, C.LITE)
          for i = -1, 1 do R(x + i * 9 - 1, y - 12, 2, 10, C.DEEP) end
          for _, s in ipairs({ 0.3, 0.65 }) do             -- the sound of it
            local q = (c - s) / 0.3
            if q > 0 and q < 1 then for i = 0, 7 do local g = i * PI / 4 + 0.39; local r = 26 + q * 20; R(x + cos(g) * r - 4, y + sin(g) * r - 4, 8, 8, q < 0.6 and C.WHITE or C.GOLD) end end
          end
        end
      end },
    --- @action mood.watch
    --- @en Sits down and keeps an eye on its pocket watch, waving now and then. | Still waiting after 1 minute
    --- @zh 坐下来看怀表，偶尔朝你挥挥手。 | 等了 1 分钟以上
    --- @film partly
    watch = { own = true, alert = true, c = C.GOLD,                      -- waiting for a while: he sits down and looks at his watch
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
    --- @action mood.asleep
    --- @en Has nodded off, but holds up the sign. It droops, and Clawd pulls it up again. | Still waiting after 5 minutes
    --- @zh 睡着了，手里还举着牌子。牌子慢慢往下掉，又被它拽上去。 | 等了 5 分钟以上
    --- @film partly:10
    asleep = { own = true, alert = true, c = C.GOLD, sign = true,        -- waiting for ages: asleep, but the sign stays up
      pose = function(a) local c = a % 9; return { x = 104, duck = 20, sq = c > 7.8 and 2 or 8 + sin(a * 1.4) * 4, al = 8, ar = -4, rx2 = 6, eye = c > 7.9 and c < 8.7 and "half" or "shut", lx = 6 } end,
      front = function(a, B, _, _, mark)
        local c = a % 9
        local y, m = 58 + (c > 7.8 and 10 * (1 - sm(c, 7.8, 8)) or 10 * sm(c, 1, 7)), MARK[mark]      -- it droops, and he pulls it up again
        R(B.R + 48, y + 56, 4, B.ar + 28 - y - 56, C.WOOD); R(B.R + 18, B.ar + 4, 34, 6, C.SKIN)
        R(B.R + 18, y, 64, 56, C.GOLD); R(B.R + 18, y + 52, 64, 4, C.AMBER)
        art(m, B.R + 50 - m.w * 3, y + 6, 6, 0)
        for k = 0, 2 do local p = (a * 0.26 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 4 - p * 34, B.top - 8 - p * 60, p < 0.35 and 2 or p < 0.7 and 4 or 6, C.SOFT) end end
      end },
    --- @action mood.nod
    --- @en Nods twice and smiles. The clock stays where it is. | Done in under a minute
    --- @zh 点两下头，笑一笑，时钟不动。 | 不到 1 分钟就完成
    --- @film partly:4
    nod = { own = true,                                    -- a small thing done: no need to stop the clock for it
      pose = function(a)
        local q = arc(a, 0.35, 0.75) + arc(a, 0.85, 1.25)
        return { x = HOME, sq = 2 + 12 * q, ly = 6 * q, eye = a > 0.3 and "happy" or "open", mouth = a > 1.3 and "smile" or nil, ar = a > 1.3 and -16 - 6 * arc(a, 1.3, 1.6) or 8, al = 8 }
      end,
      front = function(a, B)
        if a > 1 then local u = a < 1.1 and 2 or 4; art(MARK.done, B.L - 40 - 4.5 * u, B.top + 6 - 3 * u - (a > 1.1 and floor(a * 3) % 2 * 2 or 0), u, C.MINT) end
      end },
    --- @action mood.beat
    --- @en Jumps for joy until its legs give way, next to all the cups. | Done after 20 minutes or more
    --- @zh 高兴得直蹦，然后腿一软瘫在地上，旁边是一摞杯子。 | 20 分钟以上才完成
    --- @film partly:10
    beat = { own = true, alert = true, c = C.MINT,                       -- a long haul: he jumps for joy until his legs give way
      pose = function(a)
        if a < 2.7 then local c = a % 0.9 / 0.9; local u = c < 0.75 and 4 * (c / 0.75) * (1 - c / 0.75) or 0; return { x = 116, up = u * (34 - a * 8), al = u > 0.05 and -34 or -10, ar = u > 0.05 and -34 or -10, eye = a < 1.8 and "happy" or "half", sq = c > 0.75 and 6 or 0 } end
        local q, c = sm(a, 2.7, 3.1), a % 5
        return { x = 116, duck = 20 * q, sq = 24 * q + (a > 3.1 and sin(a * 5) * 4 or 0), al = -34 + 28 * q, ar = -34 + 28 * q, lx2 = 10 * q, rx2 = 10 * q, ly = -10 * q, eye = c > 3.6 and c < 4.4 and "half" or "shut", mouth = a > 3.1 and (sin(a * 5) > 0 and "o" or "flat") or nil }
      end,
      front = function(a, B) if a > 3 then for k = 0, 1 do local p = (a * 0.8 + k * 0.5) % 1; R(k == 0 and B.L - 8 - p * 12 or B.R + 4 + p * 12, B.top - 4 - 14 * sin(p * PI), 4, 6, C.CYAN) end end end },
    --- @action mood.cancelled
    --- @en Shrugs, shuts the laptop and walks off with it. | You stopped the turn
    --- @zh 耸耸肩，合上电脑，夹着走了。 | 你中途取消
    --- @film partly:6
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
  M.names = { "mood.bulb", "mood.spark", "work.wall", "work.cups", "work.tired", "work.band", "work.crew", "mood.compact", "mood.hourglass", "mood.coffee", "mood.knock", "mood.watch", "mood.asleep", "mood.nod", "mood.beat", "mood.cancelled" }
  return M
end
