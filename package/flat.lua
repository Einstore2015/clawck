-- Puts every frame together: what wins when several things happen, and what is drawn in which order.
-- Pure 2D pixel art for the prism: rectangles on a grid of 2 pixels, and black is transparent. Nothing rotates;
-- depth comes from layers that slide apart as the cube tilts (sky behind, digits, Clawd, weather in front).
-- H.draw at the end goes through the seven steps of a frame. Their order matters: what comes later covers what came before.
-- Returns, for main.lua:
--   draw(t, dt, now, env, mood, hour, kind)   t: seconds since the app started, dt: since the last frame, now: the date and time, hour: 0..24, for the light,
--                                             mood: what Claude is up to, kind: the weather, env: everything else main.lua knows
--   pet(t), play(name, t)                     a pat; a preview, true if there is such a thing
--   playing(), recent(t), doing()             what is on, for GET state
return function(G, claude, weather, store, hi, dir, moon, festivals, lang)
  local H = {}
  local floor, sin, abs, max, min, random, PI = math.floor, math.sin, math.abs, math.max, math.min, math.random, 3.14159
  local kit = dofile(dir .. "/kit.lua")
  local clamp, lerp, blink = kit.clamp, kit.lerp, kit.blink

  ------------------------------------------------------------ drawing
  -- How deep things are. The further from 0, the more a layer slides as the cube tilts.
  local SKY, FAR, DIGITS, CLAWD, SIGN, FRONT = -9, -5, 0, 4, 8, 9
  local spread = 0                                         -- how far the layers are apart right now, and to which side
  local shift_x, shift_y = 0, 0                            -- where the current layer is
  local function ev(v) return floor(v / 2 + 0.5) * 2 end
  local function layer(z) shift_x = ev(spread * z) end
  local function R(x, y, w, h, c)
    if w > 0 and h > 0 then hi.rect(ev(x + shift_x), ev(y + shift_y), max(2, ev(w)), max(2, ev(h)), c) end
  end
  local palette = dofile(dir .. "/palette.lua")(G, kit)
  local C = palette.C
  -- Mist on the glass over whatever is drawn so far. It keeps to a grid of its own cells, so that several pieces fit together.
  local function fog(x, y, w, h, cell, thin)
    if w > 0 and h > 0 then hi.fog(ev(x) + shift_x, ev(y) + shift_y, ev(w), ev(h), cell, thin and palette.THIN_MIST or palette.MIST) end
  end
  local shapes = dofile(dir .. "/shapes.lua")(R)
  local art, MARK = shapes.art, shapes.MARK
  local dial = dofile(dir .. "/clock.lua")(R, ev, kit, palette, shapes.DIGITS)
  local TOP, BOT = dial.TOP, dial.BOT
  local HOME = 212                                         -- where he stands when nothing is going on
  local clawd = dofile(dir .. "/body.lua")(R, ev, kit, C)

  -- A laptop from behind, for whoever is at work. h: how far the lid is up, 40 is open; dy: how far it is below the edge of the clock
  local function laptop(x, h, dy)
    local y = TOP + (dy or 0)
    R(x - 38, y - 4 - h, 76, h, C.STEEL)
    R(x - 34, y - h, 68, h - 8, C.SLATE)
    if h > 30 then R(x - 6, y - h + 10, 12, 12, C.WHITE) end
    R(x - 50, y - 4, 100, 4, C.WHITE)
  end

  ------------------------------------------------------------ state
  -- F, this frame: the steps below fill it in for each other. One table for all frames, so every step sets all of its fields, to nil as well.
  local F = { t = 0 }
  -- S, what is remembered from one frame to the next. Times are in seconds, like t.
  local S = {
    second = nil,                                          -- now.sec of the last frame
    act = nil,                                             -- the name of what he does for Claude, for GET state
    scene = nil, scene_at = 0,                             -- what is on, and since when
    story_at = nil,                                        -- when the story that is on began, to tell it from the next run of the same one
    carries_on = nil,                                      -- he goes into this scene from where he is, without a hop
    from = nil,                                            -- where he was when it began: { x, y, u, rest }
    last = { x = HOME, y = TOP },                          -- where he was in the last frame, in the same way
    sink = 0,                                              -- 0..1, how far the clock is down for an alert
    slide = 0, slide_speed = 0,                            -- how far he has slid down the tilted cube, in pixels
    petted_until = nil,
    rest = nil, rest_at = nil, next_rest_at = nil,         -- the resting pose (nil: on his feet), since when, and when he takes another
    up_until = nil,                                        -- something got him on his feet
    hop = nil, hop_at = nil, hop_minute = nil,             -- the hop at the minute, its start, and the minute that was shown then
    wished_hop = nil,                                      -- a preview, for the next time
    gesture = nil, gesture_at = nil, gesture_how = nil,    -- the gesture, its start, and what was settled for it
    tool = nil, tool_at = nil,                             -- the kind of tool he is busy with, and since when
  }
  local function petted(t) return S.petted_until and t < S.petted_until end

  ------------------------------------------------------------ the other files
  local seed = {}                                          -- where each drop, flake and star is, the same all the time
  for i = 1, 60 do seed[i] = { random(), random(), random() } end

  -- K: what everything that draws gets to work with
  local K = {
    dir = dir, kit = kit, moon = moon,
    R = R, ev = ev, art = art, shape = shapes.shape, layer = layer, fog = fog,      -- how to draw
    C = C, MARK = MARK, seed = seed,                       -- colours, signs, and random numbers that stay the same: seed[1..60][1..3], 0..1
    TOP = TOP, BOT = BOT, HOME = HOME,                     -- the edges of the digits, and where he stands
    DX = dial.DX, digit = dial.shown, cells = dial.cells, over_digit = dial.over_digit,      -- the digits, see clock.lua
    clawd = clawd, laptop = laptop,
  }
  local feast = festivals.scenes(K)
  K.feast = feast
  local scenes = dofile(dir .. "/weather_scenes.lua")(K)
  local WX, SLEEP = scenes.WX, scenes.SLEEP
  K.sleep, K.nightcap = SLEEP, scenes.nightcap
  -- For the poses between stories, which have only a time of their own
  function K.time() return F.t end
  function K.strike() return scenes.strike(F.t) end
  function K.colon() return dial.colon_on(F.t) end
  function K.starry() return F.sky == "night" end

  local new_director = dofile(dir .. "/director.lua")
  local stories, timed = dofile(dir .. "/skits.lua")(K)
  local director = new_director(stories, random, { timed = timed })
  local moves = dofile(dir .. "/moves.lua")(K)
  local sleepy = dofile(dir .. "/sleepy.lua")(K)
  local progress = dofile(dir .. "/progress.lua")(K)

  -- Gestures have a director of their own, by the same rule. A gesture fits if it suits the sky and the resting pose, and if nothing else needs the same part of him.
  local function gesture_fits(g, sky)
    local outfit = (WX[sky] or WX.cloudy).busy
    if not outfit then return false end
    if g.skies and not g.skies[sky] then return false end
    if g.poses and not g.poses[S.rest and S.rest.name or "stand"] then return false end
    local pose = S.rest and S.rest.busy or {}
    for _, part in ipairs(g.uses) do
      if outfit[part] or pose[part] then return false end
      if part == "head" and feast.hatted() then return false end
      if part == "arm" and (outfit.left or pose.left) and (outfit.right or pose.right) then return false end
    end
    return true
  end
  local gestures = new_director(dofile(dir .. "/gestures.lua")(K), random, { first = 90, low = 60, high = 180, fits = gesture_fits })

  ------------------------------------------------------------ scenes for what Claude is up to
  -- ACTS: on top of the clock, by the names that progress.lua and sleepy.lua give them. ALERTS: the clock sinks and he walks up close, all in the colour c.
  local ALERT_X = 116
  local ACTS = {
    --- @section messages
    --- @action mood.thinking
    --- @en A thought bubble appears. | The agent is thinking, or waiting for the model. Each prompt gets the next of the three: bubble, bulb, spark
    --- @zh 头上冒出思考气泡。 | agent 在思考，或在等模型。气泡、灯泡、THINK 三种，每次提问换下一种
    --- @film partly
    thinking = {                                           -- a bubble with three dots that bounce
      pose = function(t) return { x = 214, eye = blink(t), lx = 4, ly = -4, ar = -10 + sin(t * 2) * 3, rx2 = -4, sq = sin(t * 2.4) > 0.2 and 2 or 0 } end,
      front = function(t, B)
        layer(SIGN)
        local x, y = B.L - 92, max(6, B.top - 46) + (sin(t * 2) > 0 and 2 or 0)      -- not off the screen when he hops
        R(x - 4, y, 84, 32, 0); R(x, y - 4, 76, 40, 0)
        R(x, y + 4, 76, 24, C.WHITE); R(x + 4, y, 68, 32, C.WHITE); R(x + 4, y + 28, 68, 4, C.SOFT)
        for k = 0, 2 do R(x + 13 + k * 20, y + 11 - floor(max(0, sin(t * 4.5 - k * 0.9)) * 3) * 2, 10, 10, C.VIOLET) end
        R(B.L - 20, B.top - 10, 10, 10, C.WHITE); R(B.L - 8, B.top + 2, 6, 6, C.WHITE)
      end },
    working = moves.work.pen,
  }
  local ALERTS = {
    --- @action mood.waiting
    --- @en The clock sinks and Clawd comes to the front and waves. When the agent asks a question, the exclamation mark becomes a question mark. | The agent needs your approval or an answer
    --- @zh 时钟沉下去，它走到前面挥手。agent 提问时，感叹号换成问号。 | 等你确认或回答
    --- @film partly:4
    waiting = { c = C.GOLD, pose = function(t)             -- two jumps every 1.8 seconds, and he waves all the time
      local c = t % 1.8
      return { x = ALERT_X, up = c < 0.6 and 18 * abs(sin(c / 0.3 * PI)) or 0, ar = floor(t * 6) % 2 == 1 and -34 or -22, rx2 = 2, lx = 4, ly = -2, eye = blink(t) }
    end },
    --- @action mood.done
    --- @en Jumps with its arms up under falling confetti. | Done in 1 to 20 minutes, or nobody knows how long it took
    --- @zh 举手蹦跳，撒彩纸。 | 1～20 分钟完成，或不知道用了多久
    --- @film partly:5
    done = { c = C.MINT, pose = function(t)                -- jumps for joy
      local c = t % 0.9 / 0.9
      local u = c < 0.75 and 4 * (c / 0.75) * (1 - c / 0.75) or 0
      return { x = ALERT_X, up = u * 34, al = u > 0.05 and -34 or -10, ar = u > 0.05 and -34 or -10, eye = "happy", sq = c > 0.75 and 6 or 0 }
    end },
    --- @action mood.error
    --- @en Lies flat with crossed-out eyes. | Error
    --- @zh 趴在地上，眼睛变成叉。 | 出错
    --- @film partly:4
    error = { c = C.RED, pose = function(t)                -- slumped, with a twitch now and then
      return { x = ALERT_X, eye = "x", duck = 8, sq = 10 + sin(t * 3) * 3, al = 12, ar = 12, dx = t % 1.2 < 0.3 and floor(t * 24) % 2 * 6 - 3 or 0 }
    end },
  }
  for name, scene in pairs(progress.acts) do if scene.alert then ALERTS[name] = scene else ACTS[name] = scene end end
  for name, scene in pairs(sleepy.acts) do ACTS[name] = scene end

  ------------------------------------------------------------ for main.lua
  H.playing, H.recent = director.playing, director.recent
  --- @section touch
  --- @action pet
  --- @en Bounces happily, with hearts. | Press Up or Down
  --- @zh 开心地蹦，冒出爱心。 | 按上或下
  --- @film partly
  function H.pet(t) S.petted_until = t + 1.6 end
  -- Preview by name: a story at once, a resting pose at once, a gesture as soon as he is free, or a hop the next time the minute turns.
  function H.play(name, t)
    if director.play(name, t) then return true end
    for _, rest in ipairs(moves.rest) do
      if rest.name == name then S.rest, S.rest_at, S.next_rest_at = rest, t, t + 300; return true end
    end
    if gestures.ask(name) then return true end
    for _, hop in ipairs(moves.hops) do
      if hop.name == name then S.wished_hop = hop; return true end
    end
    return false
  end
  function H.doing()
    local bricks, cups, crew = progress.doing()
    local tired, cap = sleepy.doing()
    return { act = S.act, sleepy = tired, cap = cap, bricks = bricks, cups = cups, crew = crew, rest = S.rest and S.rest.name or "stand", gesture = gestures.playing(), part = director.part(), hop = S.hop and S.hop.name or nil, tool = S.tool }
  end

  ------------------------------------------------------------ step 1: which sky it is, and its colours
  local function look_at_sky()
    local GALE, HEAT = 38, 35                              -- km/h, degrees
    local TWILIGHT = 0.7                                   -- hours: night begins that long after sunset and ends that long before sunrise
    local GOLDEN = 1                                       -- hours: the light is warm that long before sunset and after sunrise
    local hour, kind = F.hour, F.kind
    local sunrise, sunset = weather.sunrise or 6.5, weather.sunset or 18
    local night = hour < sunrise - TWILIGHT or hour > sunset + TWILIGHT
    local sky = kind
    if F.env.lost then sky = "lost"
    elseif kind == "clear" or kind == "partly" then        -- under a sky like that, wind, heat and the night count for more
      if weather.ok and weather.wind >= GALE then sky = "wind"
      elseif weather.ok and weather.temp >= HEAT and not night then sky = "hot"
      elseif night then sky = "night" end
    end
    local colours = sky
    if sky ~= "lost" then
      if night then colours = sky == "night" and "moon" or "night"      -- the moon is only out in a clear sky
      elseif (sky == "clear" or sky == "partly") and (hour < sunrise + GOLDEN or hour > sunset - GOLDEN) then colours = "dusk" end
    end
    palette.light(colours, night)
    if sky == "night" then scenes.set_moon(F.env.moon) end
    F.sky, F.sky_scene = sky, WX[sky] or WX.cloudy
  end

  ------------------------------------------------------------ step 2: what wins
  -- Tools come and go in a blink, so he keeps at one for a few seconds before he changes.
  local function current_tool(session)
    local STAY = 4                                         -- seconds
    local t, mood = F.t, F.mood
    if mood ~= "working" and mood ~= "thinking" then S.tool = nil; return end
    local want = F.env.tool                                -- a preview
    if not want and session and session.icon and (session.state == "working" or session.used and millis() - session.used < STAY * 1000) then want = session.icon end
    if not want and mood == "working" then want = "pen" end
    if want ~= S.tool and (not S.tool or t - S.tool_at >= STAY) then S.tool, S.tool_at = want, t end
    return S.tool
  end

  local bits = {}                                          -- confetti: x, y, speed across and down, colour
  local PAPER = { C.GOLD, C.CYAN, C.MINT, C.PINK, C.WHITE }
  local function throw_confetti()
    for i = 1, 40 do
      local across, down = random(-110, 110), random(-190, -60)
      bits[i] = { x = 130, y = 110, across = across, down = down, c = PAPER[random(1, 5)] }
    end
  end

  local function choose_scene()
    local t, env, mood, now = F.t, F.env, F.mood, F.now
    local work, busy = env.work or {}, claude.BUSY[mood] or false
    local stay = director.act()
    local bed = stay and stay.drowsy and director.part() ~= "first"
    local act = progress.act(mood, work, claude.grade, env.act, feast.hatted() or sleepy.hatted())
    act = sleepy.tick(t, { mood = mood, act = act, busy = busy, turn = work.turn, aside = work.aside, late = env.late, bed = bed, ask = env.act })
    local session, alert, nap = claude.top(), ALERTS[act], sleepy.scene()
    F.capped = sleepy.capped()
    now.up = sleepy.up()                                   -- for the timed stories
    S.act = act
    if S.rest and not S.rest.skies[F.sky] then S.rest = nil end

    -- From the top, the first one that applies. The table in section 4 of docs/animation.md
    local tool = current_tool(session)
    local scene
    if alert then scene = alert
    elseif nap then scene = nap
    elseif tool then scene = moves.work[tool] or ACTS.working
    elseif ACTS[act] then scene = ACTS[act]
    elseif mood == "sleeping" then scene = SLEEP
    else scene = F.sky_scene end

    -- Nothing going on: the director may have a story
    local free = scene == F.sky_scene and abs(F.tilt) <= 1.2 and (not petted(t) or director.staying())      -- a pat is no reason to get up from lunch
    director.call(t, free and not S.hop and not S.gesture and S.slide == 0, now)
    local cue = not S.hop and not S.gesture and (F.sky ~= "lost" or t % scenes.LOST_LOOP < 1)
    local story, began = director.tick(t, free, F.sky, now.sec, cue)
    if story then
      scene = story
      if began ~= S.story_at then S.story_at = began; S.scene = nil end
    end

    if scene ~= S.scene then                               -- a new one: he hops over from wherever he was
      local before, last = S.scene, S.last
      S.carries_on = story or scene.on or scene == SLEEP and before and before.asleep and t - S.scene_at >= before.asleep
      S.scene, S.scene_at = scene, t
      S.from = { x = last.x, y = last.y, u = last.u or 8, rest = last.rest }
      if mood == "done" and alert then throw_confetti() end
    end
    S.sink = clamp(S.sink + (alert and 1 or -1) * F.dt * 2.6, 0, 1)      -- down or up in about 0.4 seconds

    F.work, F.busy, F.act, F.session = work, busy, act, session
    F.scene, F.alert, F.nap, F.story = scene, alert, nap, story
    F.mark = mood == "waiting" and session and session.state == "waiting" and session.ask and "ask" or mood      -- see MARK in shapes.lua
    F.idle = scene == F.sky_scene                          -- he has nothing to do but be out in the weather
    F.age = t - S.scene_at                                 -- seconds since the scene began
    F.scene_t = (story or scene.own) and F.age or t        -- stories run on their own clock, the weather on the common one
    F.arrived = S.carries_on or F.age > 0.35               -- he has as good as landed: props may come out
  end

  ------------------------------------------------------------ step 3: behind him
  -- A prop with a depth of its own is drawn between whatever it is between.
  local function draw_prop(from, to)
    local z = F.prop_z
    if z and z >= from and z < to then layer(z); F.prop() end
  end

  local function draw_clock(dip, dots, gold)
    dial.draw(F.now, F.t, S.sink, F.sky_scene.cap, dip, dots, gold)
    local left, right = progress.taken()
    feast.side(F.t, F.dt, left, right, S.sink)
  end

  local function draw_behind()
    local OFF = -110                                       -- so far up, the sky is off the screen
    local t, scene, story, age = F.t, F.scene, F.story, F.age
    F.prop_z, F.prop = nil, nil
    if scene.deep then F.prop_z, F.prop = scene.deep(F.scene_t, t) end

    if S.sink < 0.5 then
      draw_prop(-99, SKY)
      layer(SKY)
      if story and story.nosky then                        -- it moves up out of the way, and is back by the end
        shift_y = ev(OFF * (age < story.dur - 1 and clamp(age / 0.6, 0, 1) or clamp((story.dur - age) / 0.6, 0, 1)))
      end
      if shift_y > OFF then F.sky_scene.back(t, story) end
      shift_y = 0
      layer(FAR); feast.sky(t, F.dt, F.idle, F.sky == "night")
    end
    draw_prop(SKY, DIGITS)

    layer(DIGITS)
    local dip, gold, dots                                  -- what a story or a gesture does to the digits, see clock.lua
    if story and scene.dots then dots = scene.dots(age) end
    if story and scene.digits then dip, gold = scene.digits(age) end
    local gesture = S.gesture
    if gesture then
      local c = (t - S.gesture_at) * S.gesture_how.rate
      if gesture.dip then                                  -- the two he stands on
        local q, first = gesture.dip(c), S.last.x > 160 and 3 or 1
        dip = { [first] = q, [first + 1] = q }
      end
      if gesture.dots then dots = gesture.dots(c) end
    end
    if S.sink < 1 and not scene.behind then draw_clock(dip, dots, gold) end
  end

  ------------------------------------------------------------ step 4: his pose
  -- The weather's pose has no memory, so one can look ahead: false if something is about to jolt him, whatever pose he is in,
  -- or if he is on his feet and about to stroll off or busy with the weather.
  local function calm(dur)
    local resting = S.rest and S.rest.pose
    for ahead = 0, dur + 0.5, 0.5 do
      local q = F.sky_scene.pose(F.t + ahead)
      if q.jolt or (q.walk or q.busy) and not resting then return false end
    end
    return true
  end

  -- He hops as the minute turns under him: from :59 on, the digits follow a second later.
  local function start_hop(P)
    local t, scene, story, now = F.t, F.scene, F.story, F.now
    if F.turning and not F.alert and (scene.hops or not story and not scene.still and not P.duck) then
      local wished = S.wished_hop
      S.wished_hop = nil
      local fits = wished and F.idle and (not wished.skies or wished.skies[F.sky])
      S.hop = fits and wished or director.pick(moves.hops, t, F.idle and F.sky or "busy")
      S.hop_at, S.hop_minute = t, now.min
      if S.hop ~= wished and S.hop.calm and not calm(S.hop.dur) then S.hop = director.pick(moves.hops, t, "busy") end      -- the plain one
    end
    if S.hop and (F.alert or story and not scene.hops or S.hop.skies and not F.idle) then S.hop = nil end
  end

  local SETTLE = 0.35                                      -- seconds: the little hop from one resting pose into the next
  local function hop_on(P)
    local hop, t, now = S.hop, F.t, F.now
    if not hop then return end
    if hop.sync then                                       -- hold it at 1.1 seconds until the digits have really turned, and go on from 1
      if S.hop_minute ~= now.min then S.hop_at, S.hop_minute = t - 1, now.min
      elseif now.sec == 59 then S.hop_at = max(S.hop_at, t - 1.1) end
    end
    if t - S.hop_at < hop.dur then hop.pose(P, t - S.hop_at)
    else
      S.hop = nil
      if hop.up < hop.dur then S.rest_at = hop.sits and t - SETTLE or t end      -- back into his resting pose, some land right in it
    end
  end

  -- How he spends the time under this sky: P is the weather's own pose, and a resting pose may go on top. Returns it if he is in it.
  local function settle(P)
    local t = F.t
    if abs(F.tilt) > 1 or S.slide ~= 0 or petted(t) then S.up_until = t + 3 end      -- he gets up for that
    if S.up_until and t >= S.up_until then S.up_until, S.rest_at = nil, t end

    S.next_rest_at = S.next_rest_at or t + random(180, 360)
    if t >= S.next_rest_at and F.age > 3 and not S.hop and not S.gesture and not S.up_until and not P.walk and abs(P.x - HOME) < 12 then
      local other = director.pick(moves.rest, t, F.sky)
      S.next_rest_at = t + random(180, 360)
      if other and other ~= S.rest then S.rest, S.rest_at = other, t end
    end

    local rest, q = S.rest, S.rest_at and (t - S.rest_at) / SETTLE or 1
    local sits = rest and rest.pose
    if sits then P.x, P.walk = HOME, nil end
    if q < 1 then P.up = 14 * sin(q * PI)
    elseif sits and not S.up_until and not (S.hop and t - S.hop_at >= S.hop.up) and director.booked() ~= true then      -- true: a timed story waits for him to get up
      rest.pose(P, t - S.rest_at)
      return rest
    end
  end

  -- A gesture on top of that. Everything that varies is settled as it starts. Returns it and its time, while it lasts.
  local function gesture_on(P)
    local t, outfit = F.t, F.sky_scene
    local free = F.age > 3 and not S.hop and not S.up_until and not (S.rest_at and t - S.rest_at < 1) and not director.booked()
    local gesture, began = gestures.tick(t, free, F.sky, F.now.sec, function(g) return calm(g.dur) end)
    if gesture and began ~= S.gesture_at then
      S.gesture_at = began
      local side = random() < 0.5 and -1 or 1
      local rate = 1 + random() * 0.2                      -- a little faster or slower each time
      for _, part in ipairs(gesture.uses) do
        if part == "arm" and (outfit.busy.right or S.rest and S.rest.busy and S.rest.busy.right) then side = -1 end      -- his right hand is full
      end
      S.gesture_how = { side = side, inward = P.x > 160 and -1 or 1, rate = rate }
    end
    S.gesture = gesture
    if not gesture then return end
    local c = (t - began) * S.gesture_how.rate
    if c >= gesture.dur then return end
    if P.sip then P.sip, P.ar = false, 8 end               -- no drinking meanwhile
    P.pant = nil                                           -- and his tongue in
    gesture.pose(P, c, S.gesture_how)
    if outfit.room then P.sq = max(P.sq or 0, outfit.room) end
    return gesture, c
  end

  -- F.tilt is 0 when level, and 4 at most. He leans into it, slides downhill once it gets steep, and walks back when it is level again.
  --- @action tilt
  --- @en Leans and slides downhill, then walks back once level. | Tilt the device
  --- @zh 歪着身子滑下去，放平后走回来。 | 倾斜设备
  --- @film partly
  local function slide(P)
    local STEEP = 1.2
    local SLIDE_L, SLIDE_R = 92, 228                       -- as far as he slides before he bumps into the edge
    local tilt, dt = F.tilt, F.dt
    if not F.alert then
      if abs(tilt) > STEEP and not P.duck then
        S.slide_speed = clamp(S.slide_speed + tilt * dt * 260, -200, 200)      -- pixels a second: the steeper, the sooner he is fast, but no faster than 200
        S.slide = S.slide + S.slide_speed * dt
        P.walk = F.t * 2
        local least, most = SLIDE_L - P.x, SLIDE_R - P.x
        if S.slide < least or S.slide > most then
          S.slide = clamp(S.slide, least, most)
          S.slide_speed = -S.slide_speed * 0.25            -- bounces off
        end
        if abs(tilt) > 2 then P.eye = "wide"; P.al, P.ar = -14, -14 end
      else
        S.slide_speed = 0
        if S.slide ~= 0 then
          local step = min(abs(S.slide), dt * 80)          -- back at 80 pixels a second
          S.slide = S.slide - (S.slide > 0 and step or -step)
          P.walk = F.t
        end
      end
      P.x = P.x + S.slide
    end
    if abs(tilt) > 0.4 then
      P.lean = clamp((P.lean or 0) - tilt * 4, -20, 20)
      P.lx = (P.lx or 0) + clamp(tilt * 2, -6, 6)
    end
  end

  -- The way over from where he was when the scene began, in one hop.
  local function hop_over(P)
    local HOP_OVER = 0.5                                   -- seconds
    local from = S.from
    if F.age >= HOP_OVER or not from then return end
    if S.carries_on and not from.rest and from.x == P.x and from.y == P.y then return end      -- he is there already
    local q = F.age / HOP_OVER
    local arc = abs(from.y - P.y) > 20 and 176 or 50       -- a quarter of that is how high he hops: 44 pixels down to the front or back up, else 12
    P.x, P.y = lerp(from.x, P.x, q), lerp(from.y, P.y, q) - arc * q * (1 - q)
    if from.u ~= P.u and q < 0.5 then P.u = from.u end     -- larger or smaller from the top of the hop on
    P.duck = nil
  end

  local function hold_pose()
    local GROUND = 194                                     -- where he stands for an alert, up close
    local t, scene, alert = F.t, F.scene, F.alert
    local P = scene.pose(F.scene_t, t)
    if F.busy and not F.nap then progress.pose(P, t, F.work); sleepy.pose(P, t, F.work, scene) end
    start_hop(P)
    F.rest = F.idle and settle(P) or nil
    hop_on(P)
    if F.idle then F.gesture, F.gesture_t = gesture_on(P)
    else
      gestures.tick(t, false)
      F.gesture, F.gesture_t, S.gesture = nil, nil, nil
    end

    if (feast.hatted() or F.capped) and not F.story and (P.up or 0) > 20 then P.up = 20 + (P.up - 20) * 0.35 end      -- above 20 pixels only a third as high, or the hat would leave the screen
    P.y = (alert and GROUND or TOP) + (P.y or 0) - (P.up or 0)
    P.u = P.u or alert and 10 or 8                         -- an action may bring him closer: u for his size, z for the layer
    if petted(t) then
      P.eye = "happy"
      if (P.duck or 0) > 10 then P.duck = 8 end
      P.y = P.y - 16 * abs(sin(t * 9))
    end
    slide(P)
    hop_over(P)
    local last = S.last
    last.x, last.y, last.u, last.rest = P.x, P.y, P.u, F.rest
    F.pose = P
  end

  ------------------------------------------------------------ step 5: himself, and everything in front of him
  local function draw_clawd()
    local t, scene, story, idle, busy, sky, age = F.t, F.scene, F.story, F.idle, F.busy, F.sky, F.age
    local P, work, outfit = F.pose, F.work, F.sky_scene
    draw_prop(DIGITS, CLAWD)
    layer(CLAWD)
    if (story or scene.own) and scene.back then scene.back(age, t) end
    if P.z then layer(P.z) end
    local B = clawd(P)

    -- What he wears. A hat goes off for stories, which need his head, and under an umbrella
    B.hat = (feast.hatted() or F.capped) and (not story or director.act().hat) and scene ~= SLEEP and not scene.bare and not (idle and outfit.room)
    if B.hat and F.capped then sleepy.cap(t, B, P)
    elseif B.hat then feast.hat(B, F.scene_t, F.rest and P.rot == 2) end
    if busy and not F.capped then progress.band(B, t, work) end

    -- The scene, and what goes on around him while there is work
    if scene.front and F.arrived then scene.front(F.scene_t, B, P, t, F.mark) end
    if F.prop and F.arrived then draw_prop(CLAWD, 99); layer(CLAWD) end
    if not story then
      local surf = scene == moves.work.web and scene.sea   -- the crew surfs along
      progress.crew(t, busy and work.team or 0, work.plan, surf and function(time, x) return surf(time, x, B.cx) end)
      layer(DIGITS); progress.side(t, F.dt, work, busy, F.act == "hush" and "nod" or F.act)
      layer(CLAWD); if busy or idle then sleepy.front(t, B, work, scene) end
    end

    -- What he does on top of it
    if F.rest and F.rest.front then layer(CLAWD); F.rest.front(t - S.rest_at, B, P) end
    if F.gesture and F.gesture.front then layer(CLAWD); F.gesture.front(F.gesture_t, B, P, S.gesture_how) end
    if S.hop and S.hop.front then layer(CLAWD); S.hop.front(t - S.hop_at, B) end

    if scene.behind then                                   -- he is behind the digits: they come last, on black
      layer(DIGITS)
      R(-20, TOP, 360, 240 - TOP, 0)
      draw_clock()
      if scene.over then scene.over(age) end
    end

    -- The weather goes on in front, unless its own scene draws it: then it does so from the moment he has landed
    local on_its_way = age <= 0.35
    if outfit.fall and (story or idle and on_its_way) then layer(FRONT); outfit.fall(t) end
    if not F.alert and (not idle or on_its_way) and (sky == "rain" or sky == "storm" or sky == "drizzle") then
      layer(FRONT)
      local drops = floor(24 * (story and scene.rain and scene.rain(age) or 1))
      scenes.rain(t, drops, { B.L, B.R, min(B.top, TOP) }, sky == "storm" and C.BLUE or C.CYAN)
    end
    F.body = B
  end

  ------------------------------------------------------------ step 6: signs and effects
  local HEART = shapes.shape("01010 11111 01110 00100")
  local function draw_effects()
    local t, dt, alert, B = F.t, F.dt, F.alert, F.body
    if alert and F.age > 0.3 and not F.scene.sign then      -- some bring a sign of their own
      layer(SIGN)
      local small = F.mark == "done" or F.mark == "error"  -- wide ones, with smaller cells
      local sign, u = MARK[F.mark], small and 8 or 12
      local bob = F.mark == "error" and 0 or floor(t * 3) % 2 * 4
      if F.age < 0.42 then u = u - 4 end                   -- pops up
      art(sign, 240 - sign.w * u / 2, 104 - sign.h * u / 2 - bob, u, alert.c)
    end

    layer(FRONT)
    for i = #bits, 1, -1 do                                -- confetti, turning as it falls
      local bit = bits[i]
      bit.down = bit.down + 230 * dt
      bit.x, bit.y = bit.x + bit.across * dt, bit.y + bit.down * dt
      if bit.y > 200 or bit.x < 16 or bit.x > 300 then table.remove(bits, i)
      else R(bit.x, bit.y, 6, sin(t * 9 + i) > 0 and 6 or 2, bit.c) end
    end
    if petted(t) then                                      -- three hearts, one after another
      for k = 0, 2 do
        local q = t - (S.petted_until - 1.6) - k * 0.18
        if q > 0 and q < 1.1 then art(HEART, B.cx - 42 + k * 32, B.top - 16 - q * 30, 4, C.PINK) end
      end
    end

    -- Glitches: two bands of the picture jump sideways, one each way
    if F.mood == "error" and t % 1.2 < 0.3 then
      local y = 90 + floor(t * 30) % 70
      hi.slip(y, y + 12, 10); hi.slip(y + 20, y + 28, -8)
    end
    if F.sky == "lost" and not alert and t % 5.3 < 0.16 then
      local y = 24 + floor(t / 5.3) * 37 % 90
      hi.slip(y, y + 10, 8); hi.slip(y + 18, y + 24, -6)
    end
  end

  ------------------------------------------------------------ step 7: the line under the clock
  local LINE_Y, MIDDLE = 208, 160
  local LEFT, RIGHT = dial.DX[1], dial.DX[4] + dial.WIDTH  -- it is as wide as the clock above, one thing in each corner
  local LINE_L, LINE_R = 26, 294                           -- as far as it may go when that is not enough
  local GAP = 12                                           -- at least, between two things
  local TINT = { idle = C.SOFT, thinking = C.VIOLET, working = C.CYAN, compact = C.AMBER, background = C.VIOLET, waiting = C.GOLD, done = C.MINT, error = C.RED, cancelled = C.SOFT }
  -- Both draw from x on, or up to x if you say so, and return how wide it is. f12 leaves 2 pixels free after each letter: they may stick out on the right.
  local function thin(s, x, c, up_to)
    local w = G.width(s) * 2
    hi.text_clip(s, up_to and x + 2 - w or x, LINE_Y, 0, 320, c)
    return w
  end
  local function heavy(s, x, c, up_to)
    local w = G.width(s, G.heavy) * 2
    hi.text_clip(s, up_to and x - w or x, LINE_Y - 2, 0, 320, c, G.heavy)
    return w
  end

  -- A name too long for its box scrolls. It starts from the beginning when it changes, or comes into view, not when it only moves.
  local rolls = setmetatable({}, { __mode = "k" })         -- session -> { name, from: when it started, at: when it was last drawn }
  local function marquee(session, name, x0, x1, c)
    local t = F.t
    if name == "" or x1 <= x0 then return end
    local w = G.width(name) * 2
    if w <= x1 - x0 then hi.text_clip(name, x0, LINE_Y, x0, x1, c); return end
    local roll = rolls[session]
    if not roll or roll.name ~= name or t - roll.at > 1 then
      roll = { name = name, from = t }
      rolls[session] = roll
    end
    roll.at = t
    local round = w + 36                                   -- the name and a gap, then it comes again
    local phase = (t - roll.from) % (1.2 + round / 32)     -- it rests for 1.2 seconds, then goes 32 pixels a second, two at a time
    local x = x0 - (phase > 1.2 and floor((phase - 1.2) * 16) * 2 or 0)
    hi.text_clip(name, x, LINE_Y, x0, x1, c)
    if x + round < x1 then hi.text_clip(name, x + round, LINE_Y, x0, x1, c) end
  end

  -- While somebody works: what Claude does on the left, in which session on the right
  local function draw_work(L)
    local mood, session = F.mood, F.session
    local label = session and session.state ~= "idle" and claude.describe(session, store.cfg.lang) or L.claude[mood]
    local name = session and session.name or ""
    local need = G.width(label) * 2 + GAP + G.width(name) * 2
    local x0, x1 = LEFT, RIGHT
    if name ~= "" and need > RIGHT - LEFT then             -- too long for the corners: it grows to both sides
      x0 = max(LINE_L, ev((LEFT + RIGHT - need) / 2))
      x1 = min(LINE_R, x0 + need)
    end
    local label_w = thin(label, x0, TINT[mood])
    if need <= LINE_R - LINE_L then thin(name, x1, C.SOFT, true)
    else marquee(session, name, x0 + label_w + GAP, x1, C.SOFT) end
  end

  -- While nobody works: the date on the left, the temperature on the right. ranged: how cold and how warm it gets today, in place of the temperature
  local function draw_date(L, ranged)
    local quiet, free = palette.quiet(), RIGHT             -- free: up to where there is room for the day of the week
    if weather.ok and not F.env.lost then
      if ranged then
        local today = weather.days[1]
        free = RIGHT - thin(today.lo .. "~" .. today.hi .. "°", RIGHT, quiet, true)
      else free = RIGHT - heavy(weather.temp .. "°", RIGHT, C.EDGE, true) end
    end
    local month, day = L:date(F.now)
    local x = LEFT
    if month then x = x + thin(month, x, C.EDGE) + 6 end
    x = x + heavy(day, x, C.EDGE) + GAP
    local wday = L.wday[F.now.wday]
    if x + G.width(wday) * 2 + GAP <= free then thin(wday, x, quiet) end      -- a long date and a long range: the day of the week steps aside
  end

  -- A message has the line for itself. It begins below the clock, and further to the left if it is long. tail: what must not be cut off
  local LONGEST = (LINE_R - LINE_L) // 2                   -- G.width counts pixels of the font, which are two of the screen
  local function draw_message(s, tail)
    s = G.fit(s, LONGEST - G.width(tail)) .. tail
    thin(s, min(LEFT, LINE_R - G.width(s) * 2), C.EDGE)
  end

  -- They take turns, in seconds. Most of the time it is the date and the temperature; without a message they stay for longer.
  local CALM, SHARED, RANGE, MESSAGE = 24, 12, 6, 12
  local function draw_idle(L)
    local lost, todo = F.env.lost, store.next_todo()
    local first = (lost or todo) and SHARED or CALM
    local second = lost and MESSAGE or weather.ok and RANGE or 0
    local q = F.t % (first + second + (todo and MESSAGE or 0))
    if q >= first + second then draw_message(todo, "")
    elseif lost and q >= first then draw_message(store.city(), L.lost_tail)
    else draw_date(L, q >= first) end
  end

  local function draw_line()
    local mood, session, alert, language = F.mood, F.session, F.alert, store.cfg.lang
    local L = lang.of(language)
    layer(DIGITS)
    if alert then
      local words
      if mood == "waiting" then words = session and session.state == "waiting" and claude.describe(session, language) or L.claude.waiting
      elseif mood == "done" then words = L.done_alert end
      hi.text(words or L.claude.error, MIDDLE, LINE_Y, alert.c)
    elseif ACTS[F.act] then draw_work(L)
    else draw_idle(L) end
    if claude.failed() then art(MARK.error, 280, 14, 2, C.RED) end      -- a small cross in the corner for a session that failed
  end

  ------------------------------------------------------------ a frame
  function H.draw(t, dt, now, env, mood, hour, kind)
    F.t, F.dt, F.now, F.env, F.mood, F.hour, F.kind = t, dt, now, env, mood, hour, kind
    F.tilt = env.tilt or 0
    F.turning = now.sec == 59 and S.second == 58           -- the minute is about to turn
    S.second = now.sec
    hi.clear()
    shift_x = 0
    spread = clamp(sin(t * 0.5) * 0.55 + F.tilt * 0.4, -1.6, 1.6)      -- the layers sway a little even when nobody moves the cube
    feast.set(t, env.festival, env.big)

    look_at_sky()
    choose_scene()
    draw_behind()
    hold_pose()
    draw_clawd()
    draw_effects()
    draw_line()
  end
  return H
end
