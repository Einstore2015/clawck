-- Open-Meteo client: one geocoding lookup per city, one forecast every 20 min.
local W = { ok = false, hours = {}, days = {}, city = "" }
local JSON = sjson
local OPT = { timeout = 15000, headers = { ["Accept-Encoding"] = "identity" } }
local LABEL = { clear = "Clear", partly = "Partly", cloudy = "Cloudy", fog = "Fog", drizzle = "Drizzle", rain = "Rain", storm = "Storm", snow = "Snow" }
W.LABEL = LABEL

local function kind(c)
  c = tonumber(c) or 3
  if c <= 1 then return "clear" elseif c == 2 then return "partly" elseif c == 3 then return "cloudy"
  elseif c == 45 or c == 48 then return "fog" elseif c >= 51 and c <= 57 then return "drizzle"
  elseif c >= 95 then return "storm" elseif (c >= 71 and c <= 77) or c == 85 or c == 86 then return "snow"
  elseif c >= 61 and c <= 82 then return "rain" end
  return "cloudy"
end
local function num(v) return type(v) == "number" and v or 0 end
local function round(v) return math.floor(num(v) + 0.5) end
local function clock(v) local h, m = tostring(v):match("T(%d%d):(%d%d)"); return h and tonumber(h) + tonumber(m) / 60 end
local function esc(s) return (s:gsub("[^%w%-%._~]", function(c) return string.format("%%%02X", c:byte()) end)) end
local function decode(code, body)
  if code ~= 200 then return nil, "HTTP " .. tostring(code) end
  local ok, d = pcall(JSON.decode, body)
  if ok and type(d) == "table" then return d end
  return nil, "bad JSON"
end

local gen, where, place = 0, nil, nil
local function fail(e) W.error = e; W.busy = false; W.next = millis() + 60000 end

local function apply(d)
  local c, h, y = d.current, d.hourly, d.daily
  if type(c) ~= "table" or type(h) ~= "table" or type(y) ~= "table" then return fail("forecast shape") end
  W.temp, W.feels, W.humid, W.wind = round(c.temperature_2m), round(c.apparent_temperature), round(c.relative_humidity_2m), round(c.wind_speed_10m)
  W.kind = kind(c.weather_code)
  W.hours, W.days = {}, {}
  for i = 1, #h.time do
    W.hours[i] = { h = tonumber(h.time[i]:match("T(%d%d)")), temp = round(h.temperature_2m[i]), pop = round(h.precipitation_probability[i]), kind = kind(h.weather_code[i]) }
  end
  for i = 1, #y.time do
    W.days[i] = { kind = kind(y.weather_code[i]), lo = round(y.temperature_2m_min[i]), hi = round(y.temperature_2m_max[i]), pop = round(y.precipitation_probability_max[i]) }
  end
  W.sunrise, W.sunset = clock(y.sunrise[1]), clock(y.sunset[1])
  W.snowy = W.kind == "snow"
  -- the moon comes as one figure a day, for noon local time: carry it on to now, see moon.lua
  local m, hour = y.moon_phase, clock(c.time)
  W.moon = nil
  if hour and type(m) == "table" and type(m[1]) == "number" and type(m[2]) == "number" then
    local rate = (m[2] - m[1]) % 1
    W.moon = { p = m[1] + rate * (hour - 12) / 24, rate = rate, at = time.get() }
  end
  W.ok, W.busy, W.error, W.at, W.next = true, false, nil, millis(), millis() + 1200000
end

function W.fetch(city, code)
  if W.busy or not http then return end
  code = code == "zh" and "zh" or "en"
  local key = city .. "\0" .. code
  gen = gen + 1
  local my = gen
  W.busy, W.started = true, millis()
  local function forecast()
    http.get("https://api.open-meteo.com/v1/forecast?latitude=" .. place[1] .. "&longitude=" .. place[2]
      .. "&timezone=auto&forecast_days=3&forecast_hours=12&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m"
      .. "&hourly=temperature_2m,precipitation_probability,weather_code"
      .. "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset,moon_phase", OPT, function(code, body)
      if my ~= gen then return end
      local d, e = decode(code, body)
      if not d then return fail(e) end
      local ok, err = pcall(apply, d)
      if not ok then fail(tostring(err)) end
    end)
  end
  if where == key and place then return forecast() end
  -- Open-Meteo's language=en index does not match Chinese city names, so query CJK names with language=zh.
  local qlang = city:find("[\228-\233]") and "zh" or code
  http.get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=" .. qlang .. "&format=json&name=" .. esc(city), OPT, function(http_code, body)
    if my ~= gen then return end
    local d, e = decode(http_code, body)
    if not d then return fail(e) end
    local r = type(d.results) == "table" and d.results[1]
    if type(r) ~= "table" then      -- no such place: drop the old city's sky, and ask again only once an hour
      fail((code == "zh" and "找不到城市 " or "City not found: ") .. city); W.next = millis() + 3600000
      W.ok, W.kind, W.snowy, W.city = false, nil, false, ""
      return
    end
    where, place = key, { string.format("%.3f", r.latitude), string.format("%.3f", r.longitude) }
    W.city = tostring(r.name)
    forecast()
  end)
end
function W.tick(city, code)
  local t = millis()
  code = code == "zh" and "zh" or "en"
  local key = city .. "\0" .. code
  if W.busy and t - W.started > 45000 then gen = gen + 1; fail("timeout") end
  if key ~= W.asked then W.asked = key; W.next = nil; W.busy = false; gen = gen + 1 end
  if not W.busy and (not W.next or t - W.next > 0) then W.fetch(city, code) end
end
-- Nothing trustworthy to show: the first try failed or drags on, or the last good answer is 3 hours old.
local born = millis()
function W.missing()
  if W.ok then return millis() - W.at > 10800000 end
  return W.error ~= nil or millis() - born > 8000
end
-- The moon as the forecast has it, while that can be trusted; moon.lua works it out otherwise.
function W.lunar() return not W.missing() and W.moon or nil end
function W.stop() gen = gen + 1 end
return W
