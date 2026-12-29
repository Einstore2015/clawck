-- Virtual hours of mixed use; live memory after a full GC must level off.
local gen = os.getenv("SOAK") == "idle"
dofile("/sd/apps/clawd-cubic/main.lua")
local first, last
for m = 1, 60 do
  if not gen then
    for i = 1, 6 do
      local s = "s" .. (m * 6 + i) % 40
      SIM.ev(s, "proj" .. s, "UserPromptSubmit"); SIM.run(3000); SIM.ev(s, nil, "PreToolUse", "Tool" .. m .. i); SIM.run(3000); SIM.ev(s, nil, "Stop"); SIM.run(4000)
      SIM.req("POST", "/api/show", { pet = i % 4 == 0 })
    end
  else SIM.run(60000) end
  if m % 10 == 0 then
    collectgarbage(); collectgarbage(); last = collectgarbage("count"); first = first or last
    io.write(("%s %d min %.0f KB\n"):format(gen and "idle" or "busy", m, last))
  end
end
SIM.ok(); assert(last - first < 40, "memory keeps growing")
