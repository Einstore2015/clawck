-- The moon: how far through its month it is, and what it looks like then.
-- A phase runs from 0 to 1: 0 new, 0.25 first quarter, 0.5 full, 0.75 last quarter.
local M = {}
local floor, sin, rad = math.floor, math.sin, math.rad

-- Worked out from the clock alone (UTC seconds), for when there is no forecast. The mean moon plus its four largest
-- wobbles: within about an hour of the real one. The firmware's floats are 32 bits, so whole turns come off before the sines.
function M.at(sec)
  local d = (sec - 946728000) / 86400                      -- days since noon on 1 January 2000
  local D = (297.850 + 12.19074912 * d) % 360              -- moon from sun
  local S, L = rad((357.529 + 0.98560028 * d) % 360), rad((134.963 + 13.06499295 * d) % 360)      -- each along its own orbit
  local e = rad(2 * D)
  return (D + 6.289 * sin(L) + 1.274 * sin(e - L) + 0.658 * sin(e) - 2.100 * sin(S)) % 360 / 360
end

-- known: weather.moon, the forecast's own figure as { p = phase, rate = change in a day, at = when }.
function M.phase(sec, known)
  if known then return (known.p + known.rate * (sec - known.at) / 86400) % 1, "forecast" end
  return M.at(sec), "formula"
end

-- The eight phases there are pictures for: 0 new, 2 first quarter, 4 full, 6 last quarter.
function M.step(p) return floor(p * 8 + 0.5) % 8 end

-- Rows of cells for shape() in shapes.lua, as seen from the northern hemisphere: 1 lit, 2 a crater, 3 the dark side.
local N = 12
local CRATER = { [3 * N + 4] = true, [3 * N + 5] = true, [4 * N + 4] = true, [4 * N + 5] = true, [5 * N + 8] = true, [7 * N + 3] = true, [7 * N + 8] = true, [7 * N + 9] = true, [8 * N + 8] = true, [9 * N + 5] = true }
function M.rows(k)
  local rows, edge = {}, math.cos(k * math.pi / 4)
  for j = 0, N - 1 do
    local y, r = (2 * j + 1) / N - 1, ""
    local w = math.sqrt(1 - y * y)
    for i = 0, N - 1 do
      local x = (2 * i + 1) / N - 1
      if x * x + y * y > 1.03 then r = r .. "0"
      elseif k == 0 or k < 4 and x < edge * w or k > 4 and x > -edge * w then r = r .. "3"
      else r = r .. (CRATER[j * N + i] and "2" or "1") end
    end
    rows[#rows + 1] = r
  end
  return table.concat(rows, " ")
end
return M
