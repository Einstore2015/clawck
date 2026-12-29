-- Runs package/main.lua on a virtual clock. usage: host sim.lua <package> <data dir> <scenario.lua>
local pkg, data, scenario = arg[2], arg[3], arg[4]
local DEV = "/sd/apps/clawd-cubic"
local clock, epoch0 = 0, 1798117431
SIM = { hour = nil, frame = nil }
millis = function() return clock end
sleep = function(ms) clock = clock + ms return true end
local function map(p)
  if p == DEV .. "/data.json" or p == DEV .. "/data.json.tmp" then return data .. "/" .. p:match("[^/]+$") end
  if p:sub(1, #DEV) == DEV then return pkg .. p:sub(#DEV + 1) end
  return data .. "/missing" .. p:gsub("/", "_")
end
-- Scenarios get a real city; CITY= (empty) runs with the app's own default.
do local p = data .. "/data.json"; local f = io.open(p); if f then f:close() else f = assert(io.open(p, "w")); f:write('{"cfg":{"city":"' .. (os.getenv("CITY") or "北京") .. '"}}'); f:close() end end
local rawdofile = dofile
dofile = function(p) return rawdofile(map(p)) end
file = {
  getcontents = function(p) local f = io.open(map(p), "rb"); if not f then return nil end; local s = f:read("a"); f:close(); return s end,
  putcontents = function(p, s) local f = io.open(map(p), "wb"); if not f then return nil end; f:write(s); f:close(); return true end,
  remove = function(p) os.remove(map(p)) end,
  rename = function(a, b) return os.rename(map(a), map(b)) and true or false end,
  exists = function(p) local f = io.open(map(p), "rb"); if f then f:close() end; return f ~= nil end,
}
-- JSON (enough for the app)
local function enc(v)
  local t = type(v)
  if t == "table" then
    local o = {}
    if #v > 0 then for i, x in ipairs(v) do o[i] = enc(x) end; return "[" .. table.concat(o, ",") .. "]" end
    for k, x in pairs(v) do if x ~= nil then o[#o + 1] = enc(tostring(k)) .. ":" .. enc(x) end end
    return "{" .. table.concat(o, ",") .. "}"
  elseif t == "string" then return '"' .. v:gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"'
  elseif t == "function" then error("cannot encode function") end
  return tostring(v)
end
local function dec(s)
  local p = 1
  local val
  local function ws() p = s:find("%S", p) or #s + 1 end
  local function str()
    local o = {}; p = p + 1
    while true do
      local a = s:find('["\\]', p) or error("string"); o[#o + 1] = s:sub(p, a - 1)
      if s:sub(a, a) == '"' then p = a + 1; return table.concat(o) end
      local c = s:sub(a + 1, a + 1); p = a + 2
      if c == "u" then o[#o + 1] = SIM.utf8.char(tonumber(s:sub(p, p + 3), 16)); p = p + 4 else o[#o + 1] = ({ n = "\n", t = "\t", r = "\r" })[c] or c end
    end
  end
  function val()
    ws(); local c = s:sub(p, p)
    if c == "{" then
      local o = {}; p = p + 1; ws(); if s:sub(p, p) == "}" then p = p + 1 return o end
      while true do ws(); local k = str(); ws(); assert(s:sub(p, p) == ":", "colon"); p = p + 1; o[k] = val(); ws(); local d = s:sub(p, p); p = p + 1; if d == "}" then return o end; assert(d == ",", "comma") end
    elseif c == "[" then
      local o = {}; p = p + 1; ws(); if s:sub(p, p) == "]" then p = p + 1 return o end
      while true do o[#o + 1] = val(); ws(); local d = s:sub(p, p); p = p + 1; if d == "]" then return o end; assert(d == ",", "comma") end
    elseif c == '"' then return str() end
    local w = s:match("^[%w%.%+%-]+", p) or error("json"); p = p + #w
    if w == "true" then return true elseif w == "false" then return false elseif w == "null" then return sjson.null_value end
    return math.tointeger(tonumber(w)) or tonumber(w) or error("number " .. w)
  end
  local v = val(); ws(); assert(p > #s, "trailing"); return v
end
sjson = { encode = enc, decode = dec, null_value = io.stdout }
-- timers
local timers = {}
tmr = { ALARM_SINGLE = 0, ALARM_AUTO = 1, now = function() return clock * 1000 end, create = function()
  local t = {}
  function t:alarm(ms, mode, fn) self.ms, self.mode, self.fn, self.at = ms, mode, fn, clock + ms; timers[self] = true; return true end
  function t:unregister() timers[self] = nil end
  t.stop = t.unregister
  return t
end }
local ids = 0
lv_scr_act = function() return 0 end
lv_obj_clean = function() end
LV_IMG_CF_TRUE_COLOR = 4
lv_canvas_create = function() ids = ids + 1 return ids end
lv_canvas_frame_begin = function() end
lv_canvas_frame_end = function() end
lv_canvas_blit_rgb565 = function(_, _, _, w, h, d) assert(#d == w * h * 2); SIM.frame = d end
key = { LEFT = 1, RIGHT = 2, UP = 3, DOWN = 4, HOME = 5, SHORT = 11, LONG_START = 12, START = 10, on = function(f) SIM.key = f end, off = function() SIM.key = nil end }
app = { current = function() return { id = "clawd-cubic", entry = DEV .. "/main.lua" } end, route_base = function() return "/clawd-cubic" end,
  exiting = function() return false end, exit = function() SIM.exited = true return true end, on = function(n, f) SIM[n] = f end }
SIM.led = { 0, 60, 5 }
sys = { getled = function() return table.unpack(SIM.led) end, setled = function(...) SIM.led = { ... } end }
wifi = { sta = { getip = function() return "192.168.1.3" end } }
time = { get = function() return epoch0 + clock // 1000, 0 end, ntpenabled = function() return true end,
  getlocal = function()
    local d = SIM.date or {}
    return { year = d.year or 2026, mon = d.mon or 12, day = d.day or 24, wday = d.wday or 5, yday = 358, hour = d.hour or 14, min = d.min or 28, sec = clock // 1000 % 60, dst = 0 }
  end }
local routes = {}
httpd = { GET = "GET", POST = "POST", INDEX_NONE = 0, start = function() end, unregister = function(m, r) routes[m .. r] = nil end, dynamic = function(m, r, f) routes[m .. r] = f end }
SIM.routes = routes
function SIM.req(m, path, body)
  local f = assert(routes[m .. "/clawd-cubic" .. path], "no route " .. path)
  local sent = false
  return f({ getbody = function() if sent then return nil end; sent = true; return body and (type(body) == "table" and enc(body) or body) end })
end
function SIM.json(...) return dec(SIM.req(...).body) end
-- weather fixtures
SIM.wx = { temp = -2, code = 1 }
http = { get = function(url, _, cb)
  local t = tmr.create()
  t:alarm(300, 0, function()
    if SIM.wx.offline then return cb(-1, nil) end
    if url:find("%E8%98%91%E8%8F%87", 1, true) or url:find("Mushroom", 1, true) then return cb(200, '{"generationtime_ms":0.2}') end      -- 蘑菇王国 / Mushroom Kingdom is on no map
    if url:find("geocoding") then
      -- Match Open-Meteo: language=en does not find CJK city names.
      if url:find("language=en", 1, true) and url:find("%%E[4-9]") then return cb(200, '{"generationtime_ms":0.2}') end
      return cb(200, '{"results":[{"name":"' .. (url:find("language=zh", 1, true) and "北京" or "Beijing") .. '","latitude":39.9075,"longitude":116.39723}]}')
    end
    local h = { time = {}, temperature_2m = {}, precipitation_probability = {}, weather_code = {} }
    for i = 1, 12 do h.time[i] = string.format("2026-12-24T%02d:00", (13 + i) % 24); h.temperature_2m[i] = SIM.wx.temp + 3 * math.sin(i / 3); h.precipitation_probability[i] = i > 7 and 60 or 0; h.weather_code[i] = 1 end
    local w, d = SIM.wx, SIM.date or {}
    cb(200, enc({ current = { time = string.format("2026-12-24T%02d:%02d", d.hour or 14, d.min or 28), temperature_2m = w.temp + 0.3, relative_humidity_2m = 31, apparent_temperature = w.temp - 4.2, weather_code = w.code, wind_speed_10m = w.wind or 9.4 }, hourly = h,
      daily = { time = { "a", "b", "c" }, weather_code = { w.code, 71, 2 }, temperature_2m_max = { w.temp + 4.4, 1.2, 5 }, temperature_2m_min = { w.temp - 5.5, -8.1, -3 }, precipitation_probability_max = { 0, 65, 10 },
        sunrise = { "2026-12-24T07:33", "", "" }, sunset = { "2026-12-24T16:54", "", "" }, moon_phase = w.moon or { 0.505, 0.544, 0.583 } } }))
  end)
end }
-- One of the modules that hold actions, without a screen: only for the names, times and skies in its lists.
function SIM.kit() return dofile(DEV .. "/kit.lua") end
function SIM.acts(name) return dofile(DEV .. "/" .. name .. ".lua")({ C = {}, kit = SIM.kit(), dir = DEV, shape = function() end }) end
function SIM.run(ms)
  local stop = clock + ms
  while true do
    local nxt
    for t in pairs(timers) do if t.at <= stop and (not nxt or t.at < nxt.at) then nxt = t end end
    if not nxt then break end
    clock = math.max(clock, nxt.at)
    if nxt.mode == 1 then nxt.at = nxt.at + nxt.ms else timers[nxt] = nil end
    nxt.fn()
    if SIM.each then SIM.each() end
  end
  clock = stop
end
function SIM.save(name)
  local f = assert(io.open(data .. "/" .. name .. ".rgb565", "wb")); f:write(SIM.frame); f:close()
end
function SIM.ok()
  local st = SIM.json("GET", "/api/state"); assert(st.stats.error == "" or st.stats.error == nil, st.stats.error); return st
end
function SIM.ev(s, p, e, t, k) return SIM.json("POST", "/api/event", { s = s, p = p, e = e, t = t, k = k }) end
math.randomseed(7)
print = SIM.quiet and function() end or print
SIM.utf8, utf8 = utf8, nil        -- not in the firmware
rawdofile(scenario)
