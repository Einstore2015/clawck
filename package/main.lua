-- Clawck: clock, weather, todos and coding agent companion.
local VERSION = "0.1.0"
local cur = app.current and app.current()
local DIR = (cur and type(cur.entry) == "string" and cur.entry:match("^(.*)/[^/]+$")) or "/sd/apps/clawd-cubic"
if DIR:sub(1, 1) ~= "/" then DIR = "/sd/apps/clawd-cubic" end
local BASE = app.route_base and app.route_base() or "/clawd-cubic"

local u8 = dofile(DIR .. "/u8.lua")
local G = dofile(DIR .. "/gfx.lua")(u8)
G.open(); G.load_fonts(DIR)
local store = dofile(DIR .. "/store.lua")(DIR, u8)
local lang = dofile(DIR .. "/lang.lua")
local claude, weather = dofile(DIR .. "/claude.lua")(u8, lang), dofile(DIR .. "/weather.lua")
local moon, festivals = dofile(DIR .. "/moon.lua"), dofile(DIR .. "/festivals.lua")
local hi = dofile(DIR .. "/hires.lua")(G)
local look = dofile(DIR .. "/flat.lua")(G, claude, weather, store, hi, DIR, moon, festivals, lang)
if time.ntpenabled and not time.ntpenabled() then pcall(time.initntp, "ntp.aliyun.com") end

local boot = millis()
local running, frame, tilt = true, nil, 0
local stats = { frames = 0, ms = 0, fps = 0, draw = 0, err = "" }
local override                      -- preview hook: {hour=, kind=, mood=, festival=, day=, moon=} for a few seconds
local mood, kind = "idle", "partly" -- what the agent is up to, and the weather
local function T() return (millis() - boot) / 1000 end

---------------------------------------------------------------- LED: amber pulse while an agent waits
local led_saved, led_on
local function led(want, t)
  if not (sys.setled and sys.getled) then return end
  if want then
    if not led_saved then led_saved = { sys.getled() } end
    local on = t % 1 < 0.5
    if on ~= led_on then led_on = on; sys.setled(on and 255 or 30, on and 90 or 8, 0) end
  elseif led_saved then
    if #led_saved >= 3 then sys.setled(led_saved[1], led_saved[2], led_saved[3]) else sys.setled() end
    led_saved, led_on = nil, nil
  end
end

---------------------------------------------------------------- frame
local MOOD = { thinking = "thinking", compact = "compact", background = "background", working = "working", waiting = "waiting", error = "error" }
local now, slow_at = nil, -10
local env = {}
local last = 0
local function draw()
  local t = T()
  local dt = math.min(0.15, t - last); last = t
  if not now or t - slow_at >= 0.25 then
    slow_at = t
    now = time.getlocal(); now.epoch = time.get()
    claude.tick(now.yday)
    weather.tick(store.city(), store.cfg.lang)
    if override and t > override.till then override = nil end
    local o = override or {}
    kind = o.kind or weather.ok and weather.kind or "partly"
    env.hour = o.hour or now.hour + now.min / 60
    env.lost = o.lost == true or not o.kind and weather.missing()
    env.festival, env.day, env.big = festivals.at(now.year, now.mon, now.day, store.cfg.birthday)
    if o.festival ~= nil then env.festival, env.day, env.big = festivals.named(o.festival, o.day) end
    env.moon, env.moon_by = moon.phase(now.epoch, weather.lunar())
    if o.moon then env.moon, env.moon_by = o.moon % 1, "preview" end
    env.tool, env.act = o.tool, o.act
    local s = claude.top()
    mood = s and (MOOD[s.state] or claude.fresh(s) and s.state) or "idle"
    env.work = claude.facts(s)
    if o.mood then local on = t - o.at; env.work = { plan = o.plan, team = o.team, turn = o.turn and o.turn + on, waited = (o.waited or 0) + on, took = o.took } end
    env.late = now.hour >= 23 or now.hour < 7
    if mood == "idle" and env.late then mood = "sleeping" end
    mood = o.mood or mood
    led(store.cfg.led and s and s.state == "waiting", t)
  end
  env.tilt = tilt
  look.draw(t, dt, now, env, mood, env.hour, kind)
end

local timer = tmr.create()
local PAD, PAD_EXIT = "ble-main", 0x1000 | 0x8000     -- Bluetooth gamepad SELECT or HOME
local pad_bound, pad_poll, pad_last
local function stop()
  if not running then return end
  running = false
  timer:unregister()
  key.off(); app.on("imu", nil)
  if pad_bound and controller and controller.on then pcall(controller.on, PAD, nil) end
  pad_bound, pad_poll = false, nil
  weather.stop()
  led(false, 0)
  if frame then frame.stop() end
end
local function leave() stop(); pcall(app.exit) end
local spent, since = 0, millis()
timer:alarm(50, tmr.ALARM_AUTO, function()
  if app.exiting() then stop(); return end
  if pad_poll then
    local ok, st = pcall(pad_poll, PAD)
    local mask = ok and type(st) == "table" and st.connected ~= false and type(st.buttons) == "number" and (math.floor(st.buttons) & PAD_EXIT) or 0
    if pad_last and (mask & ~pad_last) ~= 0 then leave(); return end
    pad_last = mask
  end
  local a = millis()
  local ok, err = pcall(draw)
  if not ok and stats.err ~= err then stats.err = tostring(err); print("draw", err) end
  stats.draw = millis() - a
  hi.present()
  stats.frames = stats.frames + 1; spent = spent + millis() - a
  if stats.frames % 40 == 0 then
    local n = millis()
    stats.fps = math.floor(40000 / math.max(1, n - since)); stats.ms = spent // 40
    since, spent = n, 0
  end
end)

---------------------------------------------------------------- input
key.on(function(code, ev)
  if code == key.HOME and (ev == key.SHORT or (key.LONG_START and ev == key.LONG_START)) then leave()
  elseif ev == key.SHORT and (code == key.UP or code == key.DOWN) then look.pet(T()) end
end)
if controller and controller.on then
  local ok, val, err = pcall(controller.on, PAD, function(_, st)
    if type(st) == "table" and st.connected ~= false
      and type(st.pressed) == "number" and (st.pressed & PAD_EXIT) ~= 0 then leave() end
  end)
  pad_bound = ok and val ~= false and not err
end
pad_poll = not pad_bound and controller and controller.state
app.on("imu", function(_, roll) if type(roll) == "number" then tilt = tilt * 0.7 + math.max(-4, math.min(4, roll / 8)) * 0.3 end end)

---------------------------------------------------------------- web
frame = dofile(DIR .. "/web.lua")(BASE, DIR, {
  event = function(b) return claude.event(b) end,
  status = function(b) return claude.status(b) end,
  todos = function(b)
    if type(b.todos) ~= "table" then return false, "todos must be a list" end
    store.set_todos(b.todos)
    if not store.save() then return false, "SD write failed" end
  end,
  config = function(b)
    store.set_cfg(b)
    if not store.save() then return false, "SD write failed" end
  end,
  show = function(b)
    local t = T()
    if b.pet then look.pet(t) end
    if b.preview == false then override = nil
    elseif type(b.preview) == "table" then
      local p = b.preview
      if type(p.festival) ~= "string" and p.festival ~= false then p.festival = nil end
      if p.festival and not festivals.named(p.festival, 0) then return false, "unknown festival" end
      override = { hour = tonumber(p.hour), kind = weather.LABEL[p.kind] and p.kind or nil, mood = type(p.mood) == "string" and p.mood or nil,
        tool = type(p.tool) == "string" and p.tool or nil, act = type(p.act) == "string" and p.act or nil, lost = p.lost == true, festival = p.festival, day = math.floor(tonumber(p.day) or 0), moon = tonumber(p.moon), at = t,
        plan = claude.plan(p.plan), team = tonumber(p.team), turn = tonumber(p.turn), waited = tonumber(p.waited), took = tonumber(p.took), till = t + math.min(86400, tonumber(p.seconds) or 10) }
      slow_at = -10
      if type(p.skit) == "string" and not look.play(p.skit, t) then return false, "unknown skit" end
    end
  end,
  shot = function() return G.palette() .. hi.shot() end,
  state = function()
    local list = {}
    for i, s in ipairs(claude.list()) do list[i] = { project = s.name, state = s.state, label = claude.describe(s, store.cfg.lang), tool = s.tool, team = s.team, plan = s.plan, seconds = (millis() - s.since) // 1000, turn = s.turn and (millis() - s.turn) // 1000 or nil } end
    return { ok = true, version = VERSION, mood = mood, skit = look.playing(), recent = look.recent(T()), doing = look.doing(), todos = store.todos, config = store.cfg, city = store.city(),
      sessions = list, today = claude.today,
      weather = { ok = weather.ok, missing = weather.missing(), city = weather.city, temp = weather.temp, feels = weather.feels, humid = weather.humid, wind = weather.wind, kind = weather.kind, days = weather.days, error = weather.error, sunrise = weather.sunrise, sunset = weather.sunset },
      festival = env.festival and { name = env.festival, day = env.day, big = env.big } or nil,
      moon = { phase = env.moon, by = env.moon_by },
      stats = { fps = stats.fps, frame_ms = stats.ms, draw_ms = stats.draw, error = stats.err, lua_kb = math.floor(collectgarbage("count")), tilt = math.floor(tilt * 100) / 100, uptime = math.floor(T()) } }
  end,
})
