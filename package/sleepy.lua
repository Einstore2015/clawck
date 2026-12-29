-- Sleepy: work got him out of bed. It is one state for all of it, so whatever wakes him, he takes it the same way:
--   asleep -> wake or start -> at work with the nightcap on, less and less sleepy -> hush -> doze, standing -> sit -> down -> asleep
-- What gets him into it: work while he sleeps; work during bedtime, see stays.lua; and your answer after he fell asleep over the sign, by day and without a cap.
-- What you have to see is never held up: when he needs you, or something failed, he goes straight there, with the cap on.
-- scenes: he is at work, or it is night and nothing to do. acts: in place of how a turn ends, see progress.lua. Their fields:
--   own, still, bare: see progress.lua; on = true: he carries on from the pose he is in, without a hop; dur; asleep: from this second on he lies there as in the night
--   P.cap = { dx, dy }: where the cap is, seen from its place on his head
return function(K)
  local R, art, C, HOME, MARK = K.R, K.art, K.C, K.HOME, K.MARK
  local floor, sin, min, PI = math.floor, math.sin, math.min, 3.14159
  local kit = K.kit
  local lerp, sm, arc, span, yawning = kit.lerp, kit.sm, kit.arc, kit.span, kit.yawning
  local props = kit.props(K)
  local zzz, bang, note, gape = props.zzz, props.bang, props.note, props.gape
  local SOUND, BAND = 300, 1200                            -- seconds until he sleeps so soundly that waking up is a story; into a turn until a headband takes the place of the cap
  -- Between two jobs: what comes after how many seconds. Ten minutes in all, as you may be reading, or thinking about what to ask next. Both end while he is at his calmest, see LOOP and ROUND
  local NEXT = { doze = { 180, "sit" }, sit = { 420, "down" } }
  local NOD, YAWN = 7.5, 15                                -- at work: how often he nods off, later on how often he yawns
  -- heavy: how many times he nods off, light: how long he goes on yawning after that. By what woke him.
  local HOW = { sleep = { 8, 180 }, doze = { 3, 60 }, sign = { 3, 30 }, bed = { 4, 150 } }
  HOW.sit, HOW.down = HOW.doze, HOW.doze
  local M = {}
  -- scene, at: what he plays, since when; was: what he did a frame ago, "sleep" "doze" "sit" "down" "sign" or nil; up: he has been at work, so he dozes for a while before he lies down
  -- slept: since when he lies there; cap: he wears it; off: when he threw it away; from: since when he is sleepy at work, how: one of HOW, late: that has yet to begin
  local D = { t = 0 }

  local function shut(P) return P.turn and "blink" or "shut" end      -- turned to the side, a wide one would stick out of his face
  local function lids(P) if P.eye == "open" then P.eye = "half" elseif P.eye == "blink" then P.eye = shut(P) end end      -- anything else he does with his eyes means something

  ------------------------------------------------------------ he is woken
  local RISE = 1.5                                         -- until then he is still lying there, and may sleep on
  local ZED = K.shape("1111 0010 0100 1111")
  local LOOP, QUIET, TIP = 34, 24, 5.6                     -- dozing: how long a round takes, how long he just stands there, when he nearly falls over
  local ROUND, CALM, SOON, POP = 30, 22, 19.5, 5           -- sitting: how long a round takes, how long nothing happens, where the first round starts, when the bubble pops
  local LAND, LIE, GONE = props.CAP, 4.6, 6.3              -- lying down: the cap is on, he lies down, he is asleep
  local scenes, acts = {}, {}
  --- @section night
  --- @action sleepy.wake
  --- @en Opens one eye, shuts it, then jumps up. The nightcap comes down over its eyes, and it pushes it up again. | Work comes after it has slept for 5 minutes or more
  --- @zh 睁开一只眼，又闭上，突然弹起来。睡帽掉下来盖住眼睛，再推上去。 | 睡了 5 分钟以上，来活了
  --- @film night:9
  scenes.wake = { own = true, still = true, on = true, dur = 3.4,      -- one eye. No. Wait, work! And up he jumps, and the cap comes down over his eyes
    pose = function(a, t)
      local P, b = K.sleep.pose(t), a - RISE
      if b < 0 then
        if a > 0.35 and a < 1 then P.eye, P.lx = { "half", "shut" }, -4 elseif a > 1.3 then P.eye = "wide" end
        return P
      end
      local w = span(b, 0.55, 0.65, 1.1, 1.3)              -- in the dark
      P = { x = HOME, up = 16 * arc(b, 0, 0.45), sq = 10 * arc(b, 0.42, 0.65), eye = b < 0.55 and "wide" or b < 1.25 and "none" or "half", cap = { 0, -10 * arc(b, 0.05, 0.5) + 26 * w } }
      if b < 0.45 then P.al, P.ar = -22, -22
      elseif b < 1.1 then P.al, P.ar, P.dx, P.mouth = floor(b * 9) % 2 * 12 - 8, floor(b * 9 + 1) % 2 * 12 - 8, floor(b * 9) % 2 * 2, "o"
      elseif b < 1.4 then P.al, P.ar = -24, -24            -- he pushes it up again
      else P.al, P.ar, P.dx, P.ly = 6, 6, b > 1.5 and b < 1.8 and floor(b * 16) % 2 * 4 - 2 or 0, 2 end
      return P
    end,
    front = function(a, B) if a > 1.3 and a < 2 then bang(B.L - 14, B.top + 6, C.GOLD) end end }
  --- @action sleepy.start
  --- @en Gives a start and looks round. | Work comes while it dozes, on its feet or sitting, or has only just gone to sleep; you answer after it fell asleep over the sign, then without a cap
  --- @zh 一激灵，左右看看。 | 站着或坐着打瞌睡、刚躺下时来活；举着牌子睡着后等到了你的回答，这时不戴睡帽
  --- @film night:8
  scenes.start = { own = true, still = true, on = true, dur = 1.2,      -- he was only dozing: a start, and he is with you
    pose = function(a)
      local q, w = D.low and 1 - sm(a, 0, 0.15) or 0, span(a, 0, 0.08, 0.4, 0.55)
      return { x = HOME, duck = 16 * q, up = 14 * arc(a, 0, 0.4), sq = 6 * arc(a, 0.38, 0.6), al = 6 - 24 * w, ar = 6 - 24 * w, cap = { 0, -10 * arc(a, 0.05, 0.45) },
        eye = a < 0.55 and "wide" or a < 0.95 and "open" or "half", lx = a > 0.55 and a < 0.75 and -6 or a >= 0.75 and a < 0.95 and 6 or 0 }
    end,
    front = function(a, B) if a < 0.6 then bang(B.L - 14, B.top + 6, C.GOLD) end end }
  --- @action sleepy.back
  --- @en Opens one eye, sees a tick, and sleeps on. | The work is over before it has got up
  --- @zh 睁一只眼，看到打了勾，接着睡。 | 还没起来，活就完了
  --- @film night:8
  acts.back = { own = true, still = true, bare = true, on = true, asleep = 0,      -- over before he was up: he need not have looked
    pose = function(a, t) local P = K.sleep.pose(t); if a < 0.8 then P.eye, P.lx = { "half", "shut" }, -4 end return P end,
    front = function(a, B, _, t, mark) K.sleep.front(t, B); if mark == "done" and a > 0.2 then local u = a < 0.3 and 2 or 4; art(MARK.done, B.R + 28 - 4.5 * u, B.top + 4 - 3 * u, u, C.MINT) end end }

  ------------------------------------------------------------ the work is done, and it is the middle of the night
  local SHH = { K.shape("0111 1000 0110 0001 1110"), K.shape("1001 1001 1111 1001 1001") }
  --- @action sleepy.hush
  --- @en Is about to cheer, remembers what time it is, puts a finger to its lips and yawns. | Done at night, however long it took
  --- @zh 正要欢呼，想起是半夜，手指竖在嘴边“嘘”，再打个哈欠。 | 夜里完成，不论用了多久
  --- @film night:7
  acts.hush = { own = true, still = true,                  -- hooray! Shh, they are all asleep
    pose = function(a)
      local P = { x = HOME, al = 8, ar = 8, sq = kit.breathe(a * 0.7), eye = a % 3.4 > 3.2 and "shut" or "half" }
      if a < 0.8 then
        local q = sm(a, 0.05, 0.3)
        P.al, P.ar, P.up, P.sq, P.eye, P.mouth = 8 - 34 * q, 8 - 34 * q, 10 * arc(a, 0.1, 0.5), 0, a < 0.5 and "happy" or "wide", a < 0.5 and "smile" or "o"
      elseif a < 2.1 then P.rx2, P.ar, P.eye, P.sq, P.lx = -16, 14, "open", 4, a < 1.2 and 0 or a < 1.6 and -6 or a < 2 and 6 or 0
      else yawning(P, a, 2.15); P.lean = (P.lean or 0) + 3 * sin((a - 4.5) * 0.9) * sm(a, 4.5, 5.5) end
      return P
    end,
    front = function(a, B, _, _, mark)
      if a > 0.15 and mark == "done" then local u = a < 0.25 and 2 or 4; art(MARK.done, B.R + 28 - 4.5 * u, B.top + 6 - 3 * u, u, C.MINT) end
      if a > 0.8 and a < 2.1 then                          -- a finger on his lips
        local x, y = B.cx + (a < 1.2 and 0 or a < 1.6 and -4 or a < 2 and 4 or 0), B.ey + 14
        R(x - 4, y, 8, 20, C.DEEP); R(x - 2, y + 2, 4, 18, C.LITE)
        R(x - 6, y + 14, 22, 16, C.DEEP); R(x - 4, y + 16, 18, 12, C.LITE); R(x + 12, y + 18, B.R - x - 12, 10, C.SKIN); R(x + 12, y + 28, B.R - x - 12, 2, C.DEEP)
        for i = 0, 2 do if a > 0.95 + i * 0.12 then art(SHH[min(2, i + 1)], B.L - 70 + i * 20, B.top + 14 - i * 4 - (a - 0.95) * 6, 4, C.SOFT) end end
      end
      gape(a, B, 2.25)
    end }

  ------------------------------------------------------------ between two jobs, on his feet
  --- @action sleepy.doze
  --- @en Sleeps on its feet and leans further and further. Nearly falls over, looks round and whistles as if nothing had happened. | Night, for three minutes after the last work
  --- @zh 站着打瞌睡，越来越歪，差点摔倒，左右看看，吹口哨假装没睡。 | 夜里干完活后的头 3 分钟
  --- @film night:12
  scenes.doze = { own = true, still = true, on = true,                -- leans further and further, until he nearly falls over. Asleep? Who, him?
    pose = function(a, t)
      local n, b = floor((a + QUIET) / LOOP), (a + QUIET) % LOOP      -- the first round starts with the fun part
      local P = { x = HOME, sq = sin(t * 1.4) > 0 and 4 or 0, al = 12, ar = 12, eye = "shut", ly = 3 }
      if b < QUIET then P.lean = 5 * sin(b * PI / 4); return P end
      local c, dir = b - QUIET, n % 2 == 0 and -1 or 1
      if c < 0.9 then P.eye = c > 0.5 and c < 0.65 and "shut" or "half"
      elseif c < TIP then local q = (c - 0.9) / (TIP - 0.9); P.lean = dir * (26 * q ^ 1.6 + 2 * sin(a * 3.2) * sin(q * PI)); P.sq = P.sq + 6 * q; P.ly = 3 + 3 * q; P.eye = c < 1.6 and "half" or "shut"
        P[dir < 0 and "lx2" or "rx2"] = -10 * q; P.lx = -4 * dir * q      -- or this arm would come off, and an eye stick out
      elseif c < 6.2 then
        local b = c - TIP
        P.lean, P.up, P.sq, P.al, P.ar, P.eye, P.ly, P.cap = dir * 26 * (1 - sm(b, 0, 0.12)), 12 * arc(b, 0, 0.4), 0, -18, -18, "wide", 0, { 0, -10 * arc(b, 0.05, 0.45) }
      elseif c < 8.3 then                                  -- a look round, and he whistles as if nothing had happened
        P.al, P.ar, P.sq, P.ly, P.eye = 4, 4, 0, c < 7.3 and 0 or -6, c > 7.3 and "happy" or "open"
        P.lx = c < 6.7 and -8 or c < 7.2 and 8 or 0; if c > 7.3 then P.mouth = "o" end
      elseif c < 9.3 then P.eye = "half" end
      return P
    end,
    front = function(a, B)
      local c = (a + QUIET) % LOOP - QUIET
      if c < 0 or c > 1.9 and c < TIP - 0.2 then zzz(a * 0.8, B) end
      if c > TIP and c < 6.2 then bang(B.L - 16, B.top + 4, C.GOLD) end
      for k = 0, 1 do local q = (c - 7.4 - k * 0.4) / 1; if q > 0 and q < 1 then note(B.R + 6 + q * 18, B.top + 6 - q * 26 + k * 4, k == 0 and C.MINT or C.CYAN) end end
    end }
  --- @action sleepy.sit
  --- @en Has sat down and sleeps on. Now a bubble grows at its nose and pops, now it checks with one eye. | For seven minutes after that
  --- @zh 坐下来接着睡。有时鼻涕泡越吹越大，啪地破了；有时睁一只眼，看看有没有活。 | 之后的 7 分钟
  --- @film night:10
  scenes.sit = { own = true, still = true, on = true,                 -- standing is hard work, so he sits down. Mostly he just sleeps there; now a bubble pops, now he checks with one eye
    pose = function(a, t)
      local P, n, c = kit.dozy(t, HOME), floor((a + SOON) / ROUND), (a + SOON) % ROUND - CALM
      P.eye = "shut"
      if a < 0.5 then P.up, P.lean = 14 * arc(a, 0, 0.5), P.lean * sm(a, 0.2, 0.5); if a < 0.25 then P.sit, P.duck, P.al, P.ar = nil, 0, 12, 12 end return P end
      if c < 0 then return P end
      P.lean = P.lean * (1 - span(c, 0, 0.6, 7, 8))
      if n % 2 == 0 then
        if c > POP and c < POP + 1.9 then
          local b = c - POP
          P.up, P.ly, P.eye, P.lx = 8 * arc(b, 0, 0.25), 0, b < 0.4 and "wide" or b < 0.9 and "open" or "half", b > 0.4 and b < 0.65 and -6 or b >= 0.65 and b < 0.9 and 6 or 0
        end
      elseif c > 1 and c < 4.4 then P.eye, P.lx, P.ly = { "half", "shut" }, c < 2.6 and -6 or 4, c < 2.6 and 0 or 3 end      -- any work? And how late is it?
      return P
    end,
    front = function(a, B)
      local n, c = floor((a + SOON) / ROUND), (a + SOON) % ROUND - CALM
      if a > 0.6 and (c < 0 or n % 2 == 1 and (c < 0.8 or c > 5) or c > POP + 2.2) then zzz(a * 0.7, B) end
      if n % 2 == 1 then return end
      if c > 0.6 and c < POP then                          -- it breathes with him, once too often
        local r = floor((c < 3.6 and 5 + 4 * sin((c - 0.6) * 4.2 - 1.2) or 2 + 14 * (c - 3.6) / (POP - 3.6)) / 2 + 0.5) * 2
        props.disc(B.cx + 4 + r, B.ey + 18, r, C.SOFT); if r > 4 then R(B.cx + 4 + r / 2, B.ey + 18 - r / 2, 4, 4, C.WHITE) end
      end
      props.burst(B.cx + 20, B.ey + 18, c, POP, C.WHITE, 7)
    end }
  -- skip: the cap is on already
  --- @action sleepy.down
  --- @en Puts on the nightcap if it has lost it, yawns and lies down. | Ten minutes without work
  --- @zh 睡帽丢了就先戴上，打个哈欠，躺下。 | 10 分钟没有活
  --- @film night:10
  scenes.down = { own = true, still = true, on = true,                -- no more work, then. The cap, a yawn, and down
    pose = function(a, t)
      a = a + D.skip
      if a >= GONE then return K.sleep.pose(t) end
      local P = kit.dozy(t, HOME)
      if a < LAND + 0.4 then props.cap_on(P, a) else yawning(P, a, 2.2) end
      P.lean = P.lean * (1 - sm(a, 4, LIE))
      if a > LIE then P.sit, P.up = nil, 6 * arc(a, LIE, LIE + 0.3); if a > 5.5 then P.eye = "shut" end end      -- he pulls up his legs
      return P
    end,
    back = function(a) props.cap_out(a + D.skip) end,
    front = function(a, B, _, t)
      a = a + D.skip
      if a >= GONE then return K.sleep.front(t, B) end
      props.cap_up(a, B); gape(a, B, 2.3)
    end }
  M.acts = acts

  ------------------------------------------------------------ what comes when
  local function play(name, t) D.scene, D.at = name, t; if name == "down" then D.skip = D.cap and LAND + 0.4 or 0; scenes.down.asleep = GONE - D.skip; scenes.down.dur = scenes.down.asleep + 0.6 end end
  local function toss(t) D.cap, D.off = false, t end
  -- Once a frame, before he is drawn. Returns the act there is to be. o: { mood, act = what progress.lua says, busy, turn, aside,
  -- late = it is night, bed = he was in his bedtime a frame ago, ask = a preview: "wake" "start" "work" "doze" "sit" "down" }
  function M.tick(t, o)
    local mood, was, act = o.mood, D.was, o.act
    D.t, D.busy = t, o.busy
    if o.ask ~= D.asked then
      D.asked = o.ask
      if o.ask == "wake" then was, D.slept = "sleep", t - SOUND elseif o.ask == "start" then was, D.cap = "doze", true elseif o.ask == "work" then was, o.bed = nil, true
      elseif NEXT[o.ask] or o.ask == "down" then D.cap, D.up = D.cap or o.ask ~= "down", true; play(o.ask, t) end
    end
    if not o.busy then D.kept = nil end
    if mood == "idle" then
      if NEXT[was] or was == "down" then D.left = t end
      D.idle = D.idle or t
      D.scene, D.up, D.slept, D.was, D.how, D.late = nil, nil, nil, nil, nil, nil
      if D.cap then if o.bed then D.cap = false elseif t - D.idle > 0.25 then toss(t) end end      -- a moment to see whether he goes back to bed, where he takes care of it himself
      return act
    end
    D.idle = nil
    if mood == "sleeping" then
      if D.up then
        if D.scene ~= "down" and not NEXT[D.scene] then play("doze", t) end
        local n = NEXT[D.scene]; if n and t - D.at >= n[1] then play(n[2], t) end
        if D.scene == "down" then
          if not D.cap and t - D.at + D.skip >= LAND then D.cap = true end
          if t - D.at >= scenes.down.dur then D.scene, D.up = nil, nil end
        end
      end
      D.was = D.up and D.scene or "sleep"
      if D.was == "sleep" then D.cap, D.scene, D.slept = false, nil, D.slept or t end
      return act
    end
    local a = D.at and t - D.at or 0
    if was == "sleep" then D.cap = true end
    if o.busy then
      if was or o.bed then
        D.how, D.from = HOW[was or "bed"], t
        D.low = was ~= "doze" and was ~= "sign"
        if o.bed then D.cap = true else play(was == "sleep" and t - (D.slept or t) >= SOUND and "wake" or "start", t) end
      elseif D.scene and a >= scenes[D.scene].dur then D.scene, D.from = nil, t end
      if D.late then D.from, D.late = t, nil end
      if D.cap and not D.scene and (o.turn or 0) >= BAND then D.kept = true; toss(t) end
      D.was, D.up, D.slept = nil, true, nil
      return act
    end
    if (mood == "done" or mood == "cancelled") and (D.scene == "back" or D.scene == "wake" and a < RISE) then D.scene, D.was, D.up, D.slept = "back", "sleep", nil, t; return "back" end
    if was == "sleep" or o.bed then D.how, D.cap, D.late = HOW[o.bed and "bed" or was], true, true end      -- he is needed at once, and sleepy later, when he is back at work
    D.scene, D.up, D.slept, D.was = nil, true, nil, act == "asleep" and "sign" or nil
    return mood == "done" and not o.aside and (o.late or D.cap) and "hush" or act
  end
  function M.scene() return scenes[D.scene] end
  -- How it shows while he works, on top of what he does. scene: what that is; one with a story of its own only gets heavy lids
  --- @action sleepy.work
  --- @en Works in its nightcap and nods off over it, then only yawns now and then, then is awake. The cap stays, until a headband takes its place after 20 minutes. | At work after any of these, or if work comes during bedtime
  --- @zh 戴着睡帽干活，干着干着睡过去；后来只是偶尔打哈欠，再后来就清醒了。睡帽一直戴着，满 20 分钟才换成头带。 | 被叫醒之后干活时；睡前犯困时来活
  --- @film night:10
  function M.pose(P, t, w, scene)
    if D.off and t - D.off < 0.3 then P.al = -26 end
    if not D.how or D.scene or (w.turn or 0) >= 600 then return end      -- 10 minutes: from then on he is tired, see progress.lua
    local a = t - D.from
    local n = D.how[1] * NOD
    if a < n then
      local c = a % NOD
      if scene.own or c < 3 or c > 5.9 then lids(P); if not scene.own then P.ly = -6 end      -- high enough to be seen over the laptop
      elseif c < 5.3 then
        local q = sm(c, 3, 5)
        P.eye, P.ly, P.lx, P.sq, P.lean = shut(P), -6 + 2 * q, 0, 12 * q, (P.lean or 0) + (floor(a / NOD) % 2 == 0 and -16 or 16) * q
        if not P.walk then P.al, P.ar = 18, 18 end
      else P.eye, P.ly, P.lx, P.up, P.cap = "wide", -6, 0, (P.up or 0) + 8 * arc(c, 5.3, 5.65), { 0, -8 * arc(c, 5.33, 5.75) } end
    elseif a < n + D.how[2] then
      local c = (a - n) % YAWN
      if c > 7 and c < 12 then lids(P); if not scene.own then P.ly = -6 end elseif c > 12 and not scene.own then yawning(P, c, 12.2); P.ly = c < 14.5 and -6 or P.ly end
    end
  end
  function M.front(t, B, w, scene)
    if D.off and t - D.off < 0.6 then local q = (t - D.off) / 0.6; K.nightcap(B.L - 80 * q, B.top - 30 * q - 90 * q * q, -4, B.k) end      -- there it goes
    if not D.how or D.scene or scene.own or (w.turn or 0) >= 600 then return end
    local a, n = t - D.from, D.how[1] * NOD
    if a < n then
      local c = a % NOD - 3.4                              -- on the right, on the left there is code or a bubble
      for k = 0, 1 do local p = (c * 0.8 - k * 0.5) % 1; if c > k * 0.6 and c < 1.8 then art(ZED, HOME + 46 + p * 30, B.top - 2 - p * 34, p < 0.4 and 2 or 4, C.SOFT) end end
    elseif a < n + D.how[2] then gape((a - n) % YAWN, B, 12.3) end
  end
  function M.capped() return D.cap or false end
  function M.hatted() return D.cap or D.kept or false end   -- for as long as the turn lasts, so that he does not change his mind about how to think
  function M.cap(t, B, P)
    if D.scene == "down" and t - D.at + D.skip >= GONE then return end      -- the night has a cap of its own
    local c = P.cap
    K.nightcap(B.L + (c and c[1] * B.k or 0), B.top + (c and c[2] * B.k or 0), c and c[2] < -2 and -4 or sin(t * 1.4) > 0 and 2 or 0, B.k)
  end
  -- Is he up, though it is night and there is nothing to do? Or was he until just now, as the night was over. Then there is no waking up.
  function M.up() return NEXT[D.was] ~= nil or D.was == "down" or D.left ~= nil and D.t - D.left < 5 end
  function M.doing()
    local a = D.busy and D.how and not D.scene and D.t - D.from
    return D.scene or a and (a < D.how[1] * NOD and "heavy" or a < D.how[1] * NOD + D.how[2] and "light") or nil, D.cap or nil
  end
  M.names = { "sleepy.wake", "sleepy.start", "sleepy.back", "sleepy.work", "sleepy.hush", "sleepy.doze", "sleepy.sit", "sleepy.down" }
  return M
end
