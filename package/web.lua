-- HTTP API under /clawd-cubic (see docs/api.md for the contract).
return function(base, dir, h)
  local routes = {}
  local function json(v, status)
    return { status = status or "200 OK", type = "application/json; charset=utf-8", headers = { ["Cache-Control"] = "no-store" }, body = sjson.encode(v) }
  end
  local function body(req)
    local parts, size = {}, 0
    while true do
      local c = req.getbody()
      if not c or c == "" then break end
      size = size + #c
      if size > 16384 then return nil end
      parts[#parts + 1] = c
    end
    local ok, v = pcall(sjson.decode, table.concat(parts))
    return ok and type(v) == "table" and v or nil
  end
  local function add(method, path, fn)
    local err = httpd.dynamic(method, base .. path, function(req)
      local ok, res = pcall(fn, req)
      if ok then return res end
      print("web error", res)
      return json({ ok = false, error = "internal error" }, "500 Internal Server Error")
    end)
    if err then print("route", path, err) else routes[#routes + 1] = { method, base .. path } end
  end
  local function post(path, fn)
    add(httpd.POST, path, function(req)
      local b = body(req)
      if not b then return json({ ok = false, error = "JSON body required" }, "400 Bad Request") end
      local ok, err = fn(b)
      if ok == false then return json({ ok = false, error = err }, "400 Bad Request") end
      return json({ ok = true, note = err })
    end)
  end
  pcall(httpd.start, { webroot = "/sd", auto_index = httpd.INDEX_NONE, max_handlers = 128 })
  local function page()
    return { status = "200 OK", type = "text/html; charset=utf-8", headers = { ["Cache-Control"] = "no-cache" }, body = file.getcontents(dir .. "/web.html") or "missing web.html" }
  end
  add(httpd.GET, "", page); add(httpd.GET, "/", page)
  add(httpd.GET, "/api/state", function() return json(h.state()) end)
  add(httpd.GET, "/api/shot", function() return { status = "200 OK", type = "application/octet-stream", headers = { ["Cache-Control"] = "no-store" }, body = h.shot() } end)
  post("/api/event", h.event); post("/api/status", h.status); post("/api/todos", h.todos); post("/api/config", h.config); post("/api/show", h.show)
  return { stop = function() for _, r in ipairs(routes) do pcall(httpd.unregister, r[1], r[2]) end; routes = {} end }
end
