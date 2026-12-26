-- One scene per process so they can run in parallel; SCENE picks it.
local which = os.getenv("SCENE")
local T = { { text = "给 Cubic 写个小应用", done = true }, { text = "回复设计稿的评论" }, { text = "买圣诞节的苹果和热红酒，顺便取快递" }, { text = "整理本周周报" } }
local scenes = {
  day = { date = { hour = 14, min = 28 }, todos = T },
  night = { date = { hour = 21, min = 7 }, ev = function() SIM.ev("a", "clawd-cubic", "UserPromptSubmit") end },
  dawn = { date = { hour = 7, min = 30 }, wx = { temp = 12, code = 2 }, ev = function() SIM.ev("a", "clawd-cubic", "UserPromptSubmit"); SIM.ev("a", nil, "PreToolUse", "Edit") end, day = { mon = 4, day = 9 } },
  sunset = { date = { hour = 16, min = 45 }, wx = { temp = 18, code = 0 }, day = { mon = 10, day = 9 }, ev = function() SIM.ev("a", "weather-app", "PermissionRequest", "Bash") end },
  rain = { date = { hour = 11, min = 3 }, wx = { temp = 21, code = 63 }, day = { mon = 6, day = 9 }, todos = T },
  snow = { date = { hour = 15, min = 9 }, wx = { temp = -4, code = 73 }, ev = function() SIM.ev("a", "clawd-cubic", "UserPromptSubmit"); SIM.ev("a", nil, "PreToolUse", "Bash"); SIM.ev("a", nil, "SubagentStart"); SIM.ev("a", nil, "SubagentStart") end },
  done = { date = { hour = 10, min = 56 }, wx = { temp = 24, code = 0 }, day = { mon = 5, day = 9 }, late = function() SIM.ev("a", "clawd-cubic", "Stop") end, wait = 900 },
  sleep = { date = { hour = 23, min = 42 }, wx = { temp = 15, code = 0 }, day = { mon = 5, day = 9 } },
  error = { date = { hour = 18, min = 0 }, wx = { temp = 25, code = 95 }, day = { mon = 7, day = 9 }, ev = function() SIM.ev("a", "holocubic-apps", "StopFailure") end },
  p2 = { page = 2, date = { hour = 14, min = 28 }, ev = function()
    SIM.ev("a", "clawd-cubic", "UserPromptSubmit"); SIM.ev("a", nil, "PreToolUse", "Bash"); SIM.ev("a", nil, "SubagentStart")
    SIM.ev("b", "claude-statusline-很长的项目名字", "PermissionRequest", "Bash"); SIM.ev("c", "weather-app", "Stop"); SIM.ev("d", "notes", "SessionStart") end },
  p3 = { page = 3, date = { hour = 14, min = 28 } },
  p4 = { page = 4, date = { hour = 14, min = 28 }, todos = T },
}
scenes.dusk = { date = { hour = 16, min = 45 }, wx = { temp = 18, code = 2 } }
scenes.calm = { date = { hour = 21, min = 7 }, wx = { temp = 9, code = 0 } }
scenes.storm = { date = { hour = 17, min = 36 }, wx = { temp = 19, code = 95 }, ev = scenes.night.ev }
scenes.hot = { date = { hour = 13, min = 37 }, wx = { temp = 38, code = 0 } }
scenes.wind = { date = { hour = 13, min = 37 }, wx = { temp = 14, code = 0, wind = 45 } }
scenes.think = { date = { hour = 14, min = 28 }, ev = scenes.night.ev }
scenes.work = { date = { hour = 10, min = 56 }, wx = { temp = 20, code = 0 }, ev = scenes.dawn.ev }
scenes.wait = { date = { hour = 10, min = 56 }, ev = scenes.sunset.ev }
local s = scenes[which]
SIM.wx = s.wx or SIM.wx
SIM.date = s.date; for k, v in pairs(s.day or {}) do SIM.date[k] = v end
dofile("/sd/apps/clawd-cubic/main.lua")
if s.todos then SIM.req("POST", "/api/todos", { todos = s.todos }) end
SIM.run(1500)
if s.ev then s.ev() end
if s.page then SIM.req("POST", "/api/show", { page = s.page }) end
SIM.run(3000)
if s.late then s.late() end
SIM.run(s.wait or 1700)
SIM.ok(); SIM.save(which)
