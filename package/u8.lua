-- The firmware ships Lua 5.5 without the utf8 library; this covers what we use.
local M = {}
-- Decode one character: codepoint and next index, or nil when malformed.
local function at(s, i)
  local a = s:byte(i)
  if not a then return nil end
  if a < 0x80 then return a, i + 1 end
  local n, c, min
  if a >= 0xC2 and a < 0xE0 then n, c, min = 1, a & 0x1F, 0x80
  elseif a >= 0xE0 and a < 0xF0 then n, c, min = 2, a & 0x0F, 0x800
  elseif a >= 0xF0 and a < 0xF5 then n, c, min = 3, a & 0x07, 0x10000
  else return nil end
  for k = 1, n do
    local b = s:byte(i + k)
    if not b or b & 0xC0 ~= 0x80 then return nil end
    c = c << 6 | b & 0x3F
  end
  if c < min or c > 0x10FFFF or (c >= 0xD800 and c < 0xE000) then return nil end
  return c, i + n + 1
end
M.at = at
-- Character count, or nil when the string is not valid UTF-8.
function M.len(s)
  local n, i = 0, 1
  while i <= #s do
    local c, nxt = at(s, i)
    if not c then return nil end
    n, i = n + 1, nxt
  end
  return n
end
-- First n characters of a valid string.
function M.head(s, n)
  local i = 1
  while n > 0 and i <= #s do local _, nxt = at(s, i); if not nxt then break end; i, n = nxt, n - 1 end
  return s:sub(1, i - 1)
end
return M
