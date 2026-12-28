-- The director decides which story plays and when. It knows nothing about drawing.
-- An act: { name, dur, wx = the one sky it belongs to (nil: any), weight, rest, when = f() }
--   skies = { sky = weight factor } in place of wx: several skies; when: is it possible right now?
--   chance = weight * freshness. Playing drops freshness to 0; it stays there for a quarter
--   of `rest` (seconds), then climbs back to 1. That alone keeps repeats apart, however few
--   acts there are. Rare acts want a small weight and a rest of days.
-- Timed acts stay out of the draw. at = f(now): true while it is their moment, "soon" while it is close, when nothing else may start.
--   Each plays once in its moment, as soon as he is free, or not at all. They may run across the minute.
-- A stay is a timed act that goes on for minutes. at = f(now): the seconds left until he has to wrap it up, nil outside its time.
--   first: how it begins, stay: what he does all along (no dur), last: how it ends, again: how he takes it up after an interruption
--   parts: small things in between, drawn like stories, low to high seconds apart
--   begin = f(): it starts afresh; done = f(): a part has played to its end; set = f(): a part is about to be previewed on its own
local max, min = math.max, math.min
-- o changes the defaults for another list: first, low, high, and fits = f(act, sky). o.timed: the timed acts.
return function(acts, random, o)
  local M = {}
  o = o or {}
  local FIRST, LOW, HIGH, AGAIN = o.first or 60, o.low or 120, o.high or 300, 20      -- seconds: after start, between acts, after an interruption
  local WEIGHT, OWN, REST = 1, 2, 1800                    -- defaults; OWN: weight of an act made for this sky
  local MINUTE = 58 - 1.25                                -- the digits must not turn over mid-story; sec is whole and up to a quarter second old
  local now, since, ready, due, wish                      -- playing, its start, drawn but waiting for its cue, time of the next draw, asked for
  local last, log = {}, {}                                -- start of each act's latest run; the latest runs, newest first
  local timed, had, booked = o.timed or {}, {}, false     -- had: played in this moment; booked: a timed act waits for its moment ("soon") or for him (true)
  local held, left, calm, tour                            -- the stay he is in, seconds until its end, he is on his seat; a preview: { i = next part, only = just the one }

  local fits = o.fits or function(s, wx)
    if s.when and not s.when() then return false end
    if s.skies then return s.skies[wx] end
    return not s.wx or s.wx == wx
  end
  local function chance(s, t, wx)
    local rest = s.rest or REST
    local fresh = last[s] and max(0, min(1, ((t - last[s]) / rest - 0.25) / 0.75)) or 1
    return (s.weight or s.wx and OWN or WEIGHT) * (s.skies and s.skies[wx] or 1) * fresh
  end
  local function draw(acts, t, wx)
    local sum = 0
    for _, s in ipairs(acts) do if fits(s, wx) then sum = sum + chance(s, t, wx) end end
    if sum <= 0 then return end
    local r, pick = random() * sum, nil
    for _, s in ipairs(acts) do
      local c = fits(s, wx) and chance(s, t, wx) or 0
      if c > 0 then pick = s; r = r - c; if r < 0 then break end end
    end
    return pick
  end
  local function played(s, t) last[s] = t; table.insert(log, 1, { s, t }); log[11] = nil end
  local function start(s, t) now, since, ready, wish, held, tour = s, t, nil, nil, nil, nil; played(s, t) end
  local function enter(s, part, t) held, now, since, ready, due = s, part, t, nil, t + random(s.low, s.high) end
  -- The course of a stay: a part is over, it is time for the next one, or time to go.
  local function carry(t, wx, sec)
    local s = held
    if now.dur and t - since >= now.dur then
      if now.done then now.done() end
      if now == s.last or tour and tour.only then now, held, tour = nil, nil, nil; due = t + random(LOW, HIGH); return end
      now, since, due = s.stay, t, t + (tour and 1.5 or random(s.low, s.high))
    end
    if now == s.last then return end
    if tour and tour.i > #s.parts and now == s.stay and t >= due then left = 0 end
    if left <= 0 then now, since = s.last, t
    elseif now == s.stay and calm and t >= due then
      local p = tour and s.parts[tour.i] or not tour and draw(s.parts, t, wx)
      if p and sec + p.dur < MINUTE and p.dur + 1.25 < left then
        now, since, last[p] = p, t, t
        if tour then tour.i = tour.i + 1; if p.set then p.set() end end
      elseif not tour then due = t + 3 end
    end
  end

  -- Timed acts, every frame before tick. free: he could start right now. now: what the clock shows.
  function M.call(t, free, clock)
    booked, calm = false, free
    if held then
      left = tour and 1e9 or held.at(clock)
      if not left and now ~= held.last then now, held = nil, nil; due = t + AGAIN end      -- the clock was set
    end
    for _, s in ipairs(timed) do
      local at = s.at(clock)
      if not at then had[s] = nil
      elseif s == held then
      elseif s.stay then
        if at > 5 then
          local short = at < s.first.dur + 2
          if not free or now or not had[s] and not short and clock.sec + s.first.dur >= MINUTE then booked = true
          else
            left = at; enter(s, (had[s] or short) and s.again or s.first, t)
            if not had[s] then had[s] = true; played(s, t); if s.begin then s.begin() end end
            booked = false; return
          end
        end
      elseif had[s] then                                    -- once is enough
      elseif at == "soon" then booked = booked or at
      else
        if free and not now then had[s] = true; start(s, t); booked = false; return end
        booked = true
      end
    end
  end
  function M.booked() return booked end
  function M.staying() return held ~= nil end
  function M.part() return held and now.name end
  -- Call every frame. free: nothing else wants Clawd, sec: seconds into the minute,
  -- cue: false while the scene is in the middle of something, or f(act) to ask that. Returns the act on stage and its start.
  function M.tick(t, free, wx, sec, cue)
    if not free then now, ready, held, tour = nil, nil, nil, nil; due = max(due or 0, t + AGAIN); return end
    due = due or t + FIRST
    if held then carry(t, wx, sec); return now, since end
    if now and t - since >= now.dur then now = nil; due = t + random(LOW, HIGH) end
    if wish then now, ready, due = nil, wish, t end               -- kept until it starts, so an interruption only delays it
    if not now and not booked and t >= due then
      if ready and not fits(ready, wx) then ready, wish = nil, nil end      -- the weather turned while it waited
      ready = ready or draw(acts, t, wx)
      if not ready then due = t + AGAIN
      elseif sec + ready.dur < MINUTE and (cue == true or cue and cue(ready)) then start(ready, t) end
    end
    return now, since
  end
  -- One draw from another list by the same rule: resting poses, hops. It counts as played.
  function M.pick(list, t, wx) local s = draw(list, t, wx); if s then last[s] = t end return s end
  function M.play(name, t)
    for _, l in ipairs({ acts, timed }) do for _, s in ipairs(l) do if s.name == name and not s.stay then start(s, t); return true end end end
    for _, s in ipairs(timed) do                                  -- a stay: once through all its parts; or name.part
      if s.stay then
        if s.name == name then enter(s, s.first, t); tour = { i = 1 }; played(s, t); if s.begin then s.begin() end; return true end
        local function only(p) if s.name .. "." .. p.name == name then enter(s, p, t); tour = { i = 1, only = true }; if p.set then p.set() end; return true end end
        if only(s.first) or only(s.last) then return true end
        for _, p in ipairs(s.parts) do if only(p) then return true end end
      end
    end
    return false
  end
  -- As soon as he is free, if it fits.
  function M.ask(name) for _, s in ipairs(acts) do if s.name == name then wish = s; return true end end return false end
  function M.act() return held or now end                  -- the story, or the whole stay he is in, nil between them
  function M.playing() local s = M.act(); return s and s.name end
  function M.recent(t)
    local l = {}
    for i, r in ipairs(log) do l[i] = { name = r[1].name, ago = math.floor(t - r[2]) } end
    return l
  end
  return M
end
