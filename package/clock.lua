-- The digits of the clock. They are the stage as well: he stands on their upper edge.
-- Takes R (draws one rectangle), ev (rounds to the grid of 2 pixels), kit, the palette, and DIGITS, their pictures. Returns
--   TOP, BOT: their upper and lower edge. DX: where each of the four begins
--   draw(now, t, sink, snow, dip, dots, gold): draws them, once a frame
--     now: hour and min; t: seconds since the app started
--     sink: 0..1, how far the clock has gone down to make way for an alert; snow: there is snow on them
--     dip: { [i] = pixels }, how far a digit gives way under his feet; gold: { [i] = true }, the digits that light up
--     dots: { { x, y, dark }, ... } in place of the colon, while he borrows one
--   cells(i, x, w, y, h, c): paints over part of digit i, in pixels from its upper left corner, to dirty it for example
--   over_digit(x): is there a digit or the colon below?
--   shown(i): what digit i shows, 0 to 9. colon_on(t): is the colon lit?
return function(R, ev, kit, palette, DIGITS)
  local min, max, clamp, C = math.min, math.max, kit.clamp, palette.C
  local M = { TOP = 132, BOT = 200, DX = { 54, 104, 174, 224 } }
  local TOP, BOT, DX = M.TOP, M.BOT, M.DX
  local CELL = 4                                           -- pixels
  local WIDTH = 40                                         -- of a digit: 10 cells
  local COLON_X, DOT = 152, 12
  local COLON = { { COLON_X, TOP + 16 }, { COLON_X, TOP + 44, true } }      -- the lower dot is a darker tone, like the lower part of the digits

  -- A new digit: the old one drops out of sight, the new one comes up, a little too far, and settles
  local DROP = 90                                          -- pixels down. More than their height, 68: nobody sees them any more
  local HIDDEN = 70                                        -- from here on there is nothing to draw
  local GONE, THERE = 0.16, 0.6                            -- seconds: the old one is gone, the new one is there
  local function rise(q)                                   -- 0..1 to 0..1 and past it: the curve known as "ease out back"
    return 1 + 2.4 * (q - 1) ^ 3 + 1.4 * (q - 1) ^ 2
  end

  local digits = {}                                        -- value: what it shows, old: what it showed before, since: when it changed
  for i = 1, 4 do digits[i] = { since = -9 } end           -- long ago

  function M.colon_on(t) return t % 1 < 0.55 end

  function M.draw(now, t, sink, snow, dip, dots, gold)
    local values = { now.hour // 10, now.hour % 10, now.min // 10, now.min % 10 }
    local lit_upper, lit_lower = C.GOLD, C.AMBER
    if gold and palette.hot() then lit_upper, lit_lower = C.CYAN, C.BLUE end      -- gold would not show there
    local function cut(x, y, w, h, c) if y < BOT then R(x, y, w, min(h, BOT - y), c) end end      -- they go down behind an edge at BOT

    for i, digit in ipairs(digits) do
      if digit.value ~= values[i] then
        digit.old, digit.value = digit.value, values[i]
        digit.since = digit.old and t or -9                -- the first ones are just there
      end
      local a, value, down = t - digit.since, digit.value, 0
      if a < GONE then
        value = digit.old
        down = DROP * a / GONE
      elseif a < THERE then
        down = DROP * (1 - rise((a - GONE) / 0.44))        -- 0.44: the time in between
      end
      -- For an alert they go one after another, each 0.15 behind the one before. 1.45: so that the fourth arrives as well
      local sunk = clamp(sink * 1.45 - (i - 1) * 0.15, 0, 1) * DROP
      down = ev(down + (dip and dip[i] or 0) + sunk)

      if down < HIDDEN then
        local x, y, lit = DX[i], TOP + down, gold and gold[i]
        local upper, lower, edge = lit and lit_upper or C.DIG, lit and lit_lower or C.LOW, lit and C.WHITE or C.EDGE
        for _, block in ipairs(DIGITS[value].f) do
          cut(x + block[1] * CELL, y + block[2] * CELL, block[3] * CELL, block[4] * CELL, block[5] == 1 and upper or lower)
        end
        for _, top in ipairs(DIGITS[value].t) do           -- light on the edges that face up, or snow
          local X, Y, w = x + top[1] * CELL, y + top[2] * CELL, top[3] * CELL
          if not snow then cut(X, Y, w, 4, edge)
          elseif top[3] > 2 then
            cut(X - 2, Y - 4, w + 4, 8, C.WHITE)
            for k = 0, w // 12 - 1 do cut(X + k * 12, Y + 4, 6, k % 2 == 0 and 4 or 2, C.WHITE) end      -- icicles
          end
        end
      end
    end

    local down = sink * DROP
    for _, dot in ipairs(dots or M.colon_on(t) and COLON or {}) do
      local x, y, dark = dot[1], dot[2] + down, dot[3]
      cut(x, y, DOT, DOT, dark and C.LOW or C.DIG)
      cut(x, y, DOT, 4, dark and C.DIG or C.EDGE)
    end
  end

  function M.cells(i, x, w, y, h, c)
    local value = digits[i].value
    if not value then return end
    for _, block in ipairs(DIGITS[value].f) do             -- only where the digit is, not in its holes
      local x0, y0 = max(block[1] * CELL, x), max(block[2] * CELL, y)
      R(DX[i] + x0, TOP + y0, min((block[1] + block[3]) * CELL, x + w) - x0, min((block[2] + block[4]) * CELL, y + h) - y0, c)
    end
  end

  function M.over_digit(x)
    for _, left in ipairs(DX) do if x >= left and x < left + WIDTH then return true end end
    return x >= COLON_X and x < COLON_X + DOT
  end

  function M.shown(i) return digits[i].value end
  return M
end
