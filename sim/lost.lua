-- Films the "no weather" world with the network really down -> <data>/film.rgb565, 20 frames a second.
SIM.wx = { temp = 20, code = 0, offline = true }
SIM.date = { hour = tonumber(os.getenv("HOUR") or 14), min = 28, mon = 5, day = 9 }
dofile("/sd/apps/clawd-cubic/main.lua")
SIM.run(12000 - 50)
local f = assert(io.open(arg[3] .. "/film.rgb565", "wb"))
for _ = 1, 48 * 20 do SIM.run(50); f:write(SIM.frame) end
f:close(); SIM.ok()
