-- Turns what the computer reports into per-session state: Claude Code hook events (event), or how a session stands now (status).
return function(u8, lang)
local M = { sessions = {}, today = { day = 0, prompts = 0, tools = 0, done = 0 } }
local now = millis

local TOOL_ICON = { Bash = "term", BashOutput = "term", KillShell = "term", Edit = "pen", Write = "pen", MultiEdit = "pen", NotebookEdit = "pen",
  Read = "read", Grep = "read", Glob = "read", LS = "read", ToolSearch = "read", WebFetch = "web", WebSearch = "web", Task = "team", Agent = "team" }
local EN_TOOL = { term = "Running", pen = "Editing", read = "Reading", web = "Browsing", team = "Subagent" }
local EN_LABEL = { idle = "Idle", thinking = "Thinking", model = "Model...", working = "Working", writing = "Writing", waiting = "Needs OK", ask = "Question", done = "Done", error = "Error", compact = "Compacting", background = "Background", cancelled = "Cancelled" }
local LABEL = lang and lang.en.claude or EN_LABEL
local RANK = { waiting = 6, error = 5, working = 4, compact = 4, thinking = 3, background = 3, done = 2, cancelled = 2, idle = 1 }
local BUSY = { thinking = true, working = true, compact = true, background = true }
-- status: what a session is doing -> { state, icon, label, ask }. A word that is not here counts as working.
local DOING = { thinking = { "thinking" }, waiting_model = { "thinking", label = "model" }, waiting_background = { "background" }, compacting = { "compact" },
  approval = { "waiting" }, question = { "waiting", ask = true }, read = { "working", "read" }, search = { "working", "read" }, execute = { "working", "term" }, fetch = { "working", "web" },
  edit = { "working", "pen" }, writing = { "working", "pen", label = "writing" }, working = { "working", "term", label = "working" } }
M.LABEL, M.TOOL_ICON, M.DOING, M.BUSY = LABEL, TOOL_ICON, DOING, BUSY

local function clean(v, n, tail)                             -- at most n bytes, whole characters; tail: what marks a cut
  v = tostring(type(v) == "string" and v or ""):gsub("%c", " ")
  if #v > n then
    tail = tail or ""
    v = v:sub(1, n - #tail)
    while #v > 0 and not u8.len(v) do v = v:sub(1, -2) end
    v = v .. tail
  end
  return v
end

local function set(s, state)
  if s.state ~= state then s.state = state; s.since = now() end
end

-- The session a message is about, new or known; nil and what to answer if there is nothing more to do.
local function find(e, gone)
  local id, t = clean(e.s, 40), now()
  if id == "" then return nil, false, "no session" end
  local s = M.sessions[id]
  -- Hooks run in parallel processes, so an older message can arrive late.
  local n = math.type(e.n) == "integer" and e.n or nil
  if s and n and s.n then
    local d = n - s.n
    if d < 0 and d > -60000 then return nil, true, "stale" end
  end
  if gone then M.sessions[id] = nil; return nil, true end
  if not s then
    local count, oldest = 0, nil
    for k, v in pairs(M.sessions) do count = count + 1; if not oldest or v.seen - M.sessions[oldest].seen < 0 then oldest = k end end
    if count >= 12 then M.sessions[oldest] = nil end
    s = { id = id, state = "idle", since = t, seen = t, team = 0, name = "" }
    M.sessions[id] = s
  end
  s.n, s.seen = n or s.n, t
  if e.p then s.name = clean(e.p, 96, "…") end
  return s
end
-- The turn is over: how long it took decides how he celebrates. aside: another one is at work, so it is only a nod.
local function over(s, state, secs)
  if s.state ~= state then s.aside = nil; for _, o in pairs(M.sessions) do if o ~= s and BUSY[o.state] then s.aside = true end end end
  s.took = secs and secs * 1000 or s.turn and now() - s.turn or nil; s.turn, s.team, s.label = nil, 0, nil; set(s, state)
end
local function number(v, most) return type(v) == "number" and v >= 0 and math.floor(math.min(v, most)) or nil end
function M.plan(p)                                          -- { done, total }, or nil
  local d, n = type(p) == "table" and number(p[1], 999), type(p) == "table" and number(p[2], 999)
  return d and n and n > 0 and { math.min(d, n), n } or nil
end

-- { s = session, p = project, doing = one of DOING, or nothing between turns, secs = how long the turn has run, plan = { done, total }, team = sub-agents,
--   ended = "done" | "cancelled" | "error", sent once as a turn ends, with secs = how long it took, gone = true: the session is closed, n = counter }
function M.status(b)
  if type(b) ~= "table" then return false, "bad status" end
  if type(b.ended) == "string" and b.ended ~= "done" and b.ended ~= "cancelled" and b.ended ~= "error" then return false, "unknown end" end
  local s, ok, note = find(b, b.gone == true)
  if not s then return ok, note end
  local t, secs = now(), number(b.secs, 604800)
  s.plan, s.team = M.plan(b.plan), number(b.team, 99) or 0
  if type(b.ended) == "string" then
    if b.ended == "done" and s.state ~= "done" then M.today.done = M.today.done + 1 end
    over(s, b.ended, secs)
  elseif type(b.doing) == "string" then
    local d = DOING[b.doing] or DOING.working
    if not s.turn then M.today.prompts = M.today.prompts + 1; s.round = M.today.prompts end
    s.turn = secs and t - secs * 1000 or s.turn or t
    if d[1] == "working" and (s.state ~= "working" or s.tool ~= b.doing) then M.today.tools = M.today.tools + 1 end
    if d[2] then s.tool, s.icon, s.used = clean(b.doing, 48), d[2], t end
    s.label, s.ask = d.label, d.ask
    set(s, d[1])
  elseif s.state ~= "done" and s.state ~= "cancelled" and s.state ~= "error" then s.turn = nil; set(s, "idle") end
  return true
end

function M.event(e)
  if type(e) ~= "table" or type(e.e) ~= "string" then return false, "bad event" end
  local ev, t = e.e, now()
  local s, ok, note = find(e, ev == "SessionEnd")
  if not s then return ok, note end
  s.label = nil
  local tool = clean(e.t, 48)
  if ev == "SessionStart" then set(s, "idle")
  elseif ev == "UserPromptSubmit" then set(s, "thinking"); s.turn, s.plan = t, nil; M.today.prompts = M.today.prompts + 1; s.round = M.today.prompts
  elseif ev == "PreToolUse" then
    s.tool, s.ask = tool, tool == "AskUserQuestion"; s.icon = TOOL_ICON[tool] or (tool:find("^mcp__") and "web") or "term"
    M.today.tools = M.today.tools + 1
    set(s, (tool == "AskUserQuestion" or tool == "ExitPlanMode") and "waiting" or "working")
    s.used = s.state == "working" and t or nil
  elseif ev == "PostToolUse" or ev == "PostToolUseFailure" then set(s, "thinking")
  elseif ev == "PermissionRequest" then set(s, "waiting")
  elseif ev == "Notification" then if e.k == "permission_prompt" or e.k == "elicitation_dialog" then set(s, "waiting") end
  elseif ev == "PreCompact" then set(s, "compact")
  elseif ev == "PostCompact" then set(s, "thinking")
  elseif ev == "SubagentStart" then s.team = s.team + 1
  elseif ev == "SubagentStop" then s.team = math.max(0, s.team - 1)
  elseif ev == "Stop" then over(s, "done"); M.today.done = M.today.done + 1
  elseif ev == "StopFailure" then over(s, "error")
  end
  return true
end

function M.tick(day)
  local t = now()
  if day ~= M.today.day then M.today = { day = day, prompts = 0, tools = 0, done = 0 } end
  for id, s in pairs(M.sessions) do
    local held, quiet = t - s.since, t - s.seen
    if (s.state == "done" or s.state == "cancelled") and held > 90000 then set(s, "idle")
    elseif BUSY[s.state] and quiet > 1200000 then set(s, "idle"); s.team, s.turn = 0, nil end
    if quiet > 14400000 then M.sessions[id] = nil end       -- 4 h without a word
  end
end

function M.list()
  local l = {}
  for _, s in pairs(M.sessions) do l[#l + 1] = s end
  table.sort(l, function(a, b)
    local ra, rb = RANK[a.state] or 0, RANK[b.state] or 0
    if ra ~= rb then return ra > rb end
    if a.seen ~= b.seen then return a.seen - b.seen > 0 end
    return a.id < b.id
  end)
  return l
end
-- The one he shows. Two that are both busy take turns, and not faster than every 20 seconds. An error has its moment, then it is only a mark, see failed.
local shown, shown_at
function M.top()
  local a
  for _, s in ipairs(M.list()) do
    if not a and (s.state ~= "error" or M.fresh(s)) then a = s
    elseif a and BUSY[a.state] and s.state == "done" and s.aside and M.fresh(s) then a = s end
  end
  if a ~= shown then
    if a and shown and M.sessions[shown.id] == shown and BUSY[a.state] and BUSY[shown.state] and now() - shown_at < 20000 then return shown end
    shown, shown_at = a, now()
  end
  return a
end
-- How big a finished turn was, by the seconds it took: "nod", "done" or "beat", see progress.lua. And how long he shows how it ended.
function M.grade(took) return took and (took < 60 and "nod" or took >= 1200 and "beat") or "done" end
local HOLD = { nod = 4500, done = 9000, beat = 14000 }
function M.fresh(s)
  local held = now() - s.since
  return s.state == "cancelled" and held < 5000 or s.state == "error" and held < 10000 or s.state == "done" and held < HOLD[s.aside and "nod" or M.grade(s.took and s.took / 1000)]
end
-- Has a session failed, and nothing happened in it since? It stays so until the session goes on, is closed, or is forgotten in tick.
function M.failed()
  for _, s in pairs(M.sessions) do if s.state == "error" and not M.fresh(s) then return true end end
  return false
end
-- What progress.lua draws.
function M.facts(s)
  if not s then return {} end
  local t = now()
  return { id = s.id, round = s.round, aside = s.state == "done" and s.aside, plan = s.plan, team = s.team, turn = s.turn and (t - s.turn) / 1000, waited = s.state == "waiting" and (t - s.since) / 1000 or nil, took = s.took and s.took / 1000 }
end

function M.describe(s, code)
  local L = lang and lang.of(code)
  local labels, tools = L and L.claude or EN_LABEL, L and L.tool or EN_TOOL
  if s.label then return labels[s.label] or s.label end
  if s.state == "working" then return tools[s.icon] or labels.working end
  if s.state == "waiting" and s.ask then return labels.ask end
  return labels[s.state] or s.state
end
return M
end
