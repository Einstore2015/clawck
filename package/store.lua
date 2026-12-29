-- Settings and todos, kept as JSON next to the app.
return function(dir, u8)
  local S = { todos = {}, cfg = { city = "", led = true, home_after = 45, birthday = "", lang = "en" } }
  local path = dir .. "/data.json"
  local function read(p)
    local raw = file.getcontents(p)
    local ok, d = pcall(sjson.decode, raw or "")
    return ok and type(d) == "table" and d or nil
  end
  local function trim(v, n)
    v = tostring(v or ""):gsub("%c", " "):match("^%s*(.-)%s*$")
    return u8.head(v, n)
  end
  function S.set_todos(list)
    local t = {}
    for _, it in ipairs(list) do
      if type(it) == "table" and type(it.text) == "string" and #t < 30 and u8.len(it.text) then
        local text = trim(it.text, 60)
        if text ~= "" then t[#t + 1] = { text = text, done = it.done == true } end
      end
    end
    S.todos = t
  end
  function S.set_cfg(c)
    if type(c.city) == "string" and u8.len(c.city) then S.cfg.city = trim(c.city, 40) end
    if type(c.led) == "boolean" then S.cfg.led = c.led end
    if type(c.birthday) == "string" then                   -- month-day; empty: none; anything else is ignored
      local m, d = c.birthday:match("^(%d%d?)%-(%d%d?)$"); m, d = tonumber(m), tonumber(d)
      if c.birthday == "" then S.cfg.birthday = "" elseif m and m >= 1 and m <= 12 and d >= 1 and d <= ({ 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[m] then S.cfg.birthday = ("%02d-%02d"):format(m, d) end
    end
    if type(c.home_after) == "number" then S.cfg.home_after = math.floor(math.max(0, math.min(600, c.home_after))) end
    if c.lang == "en" or c.lang == "zh" then S.cfg.lang = c.lang end
  end
  function S.save()
    local ok = file.putcontents(path .. ".tmp", sjson.encode({ cfg = S.cfg, todos = #S.todos > 0 and S.todos or nil }))
    if not ok then return false end
    file.remove(path)
    return file.rename(path .. ".tmp", path)
  end
  local d = read(path) or read(path .. ".tmp")
  if d then
    if type(d.cfg) == "table" then S.set_cfg(d.cfg) end
    if type(d.todos) == "table" then S.set_todos(d.todos) end
  end
  -- With no city set he lives somewhere no forecast covers, on purpose: see WX.lost in flat.lua.
  function S.city() return S.cfg.city ~= "" and S.cfg.city or (S.cfg.lang == "zh" and "蘑菇王国" or "Mushroom Kingdom") end
  function S.left() local n = 0; for _, t in ipairs(S.todos) do if not t.done then n = n + 1 end end; return n end
  function S.next_todo() for _, t in ipairs(S.todos) do if not t.done then return t.text end end end
  return S
end
