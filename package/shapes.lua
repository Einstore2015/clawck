-- Pictures made of cells: how they are written down and drawn, and the ones that more than one file needs.
-- Takes R, which draws one rectangle. Returns
--   shape(text): makes a picture from text, once, when the app starts
--   art(picture, x, y, u, c1, c2, c3): draws it
--   DIGITS: the pictures of the digits, [0] to [9]
--   MARK: the signs for how the work is going: ask, waiting, done, error
-- A picture that only one file uses stays in that file.
return function(R)
  local M = {}

  -- text: the rows from top to bottom, with anything but digits in between. 0 is empty, the other digits stand for colours.
  -- Equal cells side by side, in equal rows, become one block: a block is one rectangle, and there are fewer of them to draw 20 times a second.
  -- Returns, with everything counted in cells from the top left corner:
  --   w, h: its size
  --   f: the blocks, { x, y, w, h, digit }
  --   t: the edges with nothing above them, { x, y, w }, for light or snow
  function M.shape(text)
    local rows = {}
    for row in text:gmatch("%d+") do rows[#rows + 1] = row end
    local picture = { w = #rows[1], h = #rows, f = {}, t = {} }
    local blocks, edges = picture.f, picture.t

    local function add_edge(column, row)
      local last = edges[#edges]
      if last and last[2] == row - 1 and last[1] + last[3] == column - 1 then
        last[3] = last[3] + 1                              -- goes on where the last one ended
      else
        edges[#edges + 1] = { column - 1, row - 1, 1 }
      end
    end

    local top = 1
    while top <= #rows do
      local row, above = rows[top], rows[top - 1]
      local bottom = top                                   -- the rows from top to bottom are equal
      while rows[bottom + 1] == row do bottom = bottom + 1 end
      local left = 1
      while left <= picture.w do
        local cell = row:sub(left, left)
        local right = left                                 -- and so are the cells from left to right
        while right < picture.w and row:sub(right + 1, right + 1) == cell do right = right + 1 end
        if cell ~= "0" then
          blocks[#blocks + 1] = { left - 1, top - 1, right - left + 1, bottom - top + 1, tonumber(cell) }
          for column = left, right do
            if not above or above:sub(column, column) == "0" then add_edge(column, top) end
          end
        end
        left = right + 1
      end
      top = bottom + 1
    end
    return picture
  end

  -- x, y: its top left corner; u: how many pixels a cell is wide; c1, c2, c3: the colours for 1, 2 and every other digit
  function M.art(picture, x, y, u, c1, c2, c3)
    for _, block in ipairs(picture.f) do
      local digit = block[5]
      R(x + block[1] * u, y + block[2] * u, block[3] * u, block[4] * u, digit == 1 and c1 or digit == 2 and c2 or c3)
    end
  end

  ------------------------------------------------------------ digits
  -- As on an arcade machine, 10 cells wide and 17 high: heavy strokes with clipped corners. 2 is the lower part, in a darker tone.
  local BAR = "1111111111"                                 -- all the way across
  local ROUND = "0111111110"                               -- the same with both corners clipped, or only one of them
  local ROUND_L = "0111111111"
  local ROUND_R = "1111111110"
  local BOTH = "1110000111"                                -- upright strokes
  local LEFT = "1110000000"
  local RIGHT = "0000000111"
  local MIDDLE = "0000111000"
  local DIGIT_ROWS = {
    [0] = { ROUND, BAR, BAR, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BAR, BAR, ROUND },
    { "0001111000", "0011111000", "0111111000", "0111111000", MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, BAR, BAR, BAR },
    { ROUND_R, BAR, BAR, RIGHT, RIGHT, RIGHT, RIGHT, ROUND_L, BAR, ROUND_R, LEFT, LEFT, LEFT, LEFT, BAR, BAR, BAR },
    { ROUND_R, BAR, BAR, RIGHT, RIGHT, RIGHT, RIGHT, "0011111110", "0011111110", "0011111110", RIGHT, RIGHT, RIGHT, RIGHT, BAR, BAR, ROUND_R },
    { BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BOTH, BAR, BAR, ROUND_L, RIGHT, RIGHT, RIGHT, RIGHT, RIGHT, RIGHT, RIGHT },
    { BAR, BAR, BAR, LEFT, LEFT, LEFT, LEFT, ROUND_R, BAR, BAR, RIGHT, RIGHT, RIGHT, RIGHT, BAR, BAR, ROUND_R },
    { ROUND_L, BAR, BAR, LEFT, LEFT, LEFT, LEFT, ROUND_R, BAR, BAR, BOTH, BOTH, BOTH, BOTH, BAR, BAR, ROUND },
    { BAR, BAR, BAR, RIGHT, RIGHT, RIGHT, RIGHT, "0000001111", "0000011110", "0000011100", "0000111100", MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE, MIDDLE },
    { ROUND, BAR, BAR, BOTH, BOTH, BOTH, BOTH, ROUND, ROUND, ROUND, BOTH, BOTH, BOTH, BOTH, BAR, BAR, ROUND },
    { ROUND, BAR, BAR, BOTH, BOTH, BOTH, BOTH, BAR, BAR, ROUND_L, RIGHT, RIGHT, RIGHT, RIGHT, BAR, BAR, ROUND_R },
  }
  local DARKER_FROM = 11                                   -- the first row of the lower part
  M.DIGITS = {}
  for digit = 0, 9 do
    local rows = DIGIT_ROWS[digit]
    for y = DARKER_FROM, #rows do rows[y] = rows[y]:gsub("1", "2") end
    local picture = M.shape(table.concat(rows, " "))
    local lit = {}
    for _, edge in ipairs(picture.t) do
      local y, w = edge[2], edge[3]
      if y <= 2 or w > 2 then lit[#lit + 1] = edge end     -- further down, no light on the small notches
    end
    picture.t = lit
    M.DIGITS[digit] = picture
  end

  ------------------------------------------------------------ signs
  M.MARK = {
    ask = M.shape("01110 11011 00011 00110 00100 00000 00100"),
    waiting = M.shape("011 011 011 011 011 000 011"),
    done = M.shape("000000011 000000110 110001100 011011000 001110000 000100000"),
    error = M.shape("1100011 0110110 0011100 0011100 0110110 1100011"),
  }
  return M
end
