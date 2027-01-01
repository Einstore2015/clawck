-- Panel output, palette and fonts. The drawing itself happens on the canvas in hires.lua.
return function(u8)
local G = {}

local out = viper.buf(320 * 240 * 2)
local pal = viper.buf(512)
local floor = math.floor

---------------------------------------------------------------- palette
local shown = {}
function G.color(i, r, g, b)
  if r < 0 then r = 0 elseif r > 255 then r = 255 end
  if g < 0 then g = 0 elseif g > 255 then g = 255 end
  if b < 0 then b = 0 elseif b > 255 then b = 255 end
  local v = (floor(r) >> 3) << 11 | (floor(g) >> 2) << 5 | (floor(b) >> 3)
  if shown[i] ~= v then shown[i] = v; pal:set16(i, v) end
end

---------------------------------------------------------------- text
local function load_font(path)
  local raw = assert(file.getcontents(path), "missing " .. path)
  local px, _, n = string.unpack("<BBI2", raw, 5)
  local cps, adv, rows = 9, 9 + n * 2, 9 + n * 3
  local buf = viper.buf(#raw - rows + 1)
  buf:from_string(raw:sub(rows), 0)
  local f = { px = px, buf = buf, idx = {}, adv = {}, n = n, cps = raw:sub(cps, adv - 1), advs = raw:sub(adv, rows - 1) }
  return f
end
local function lookup(f, cp)
  local i = f.idx[cp]
  if i then return i end
  local lo, hi = 0, f.n - 1
  while lo <= hi do
    local mid = (lo + hi) // 2
    local v = string.unpack("<I2", f.cps, mid * 2 + 1)
    if v == cp then i = mid; break elseif v < cp then lo = mid + 1 else hi = mid - 1 end
  end
  i = i or (cp ~= 63 and lookup(f, 63)) or 0
  f.idx[cp] = i; f.adv[i] = f.advs:byte(i + 1)
  return i
end
function G.load_fonts(dir)
  G.f12 = load_font(dir .. "/font/f12.bin")
end

-- Heavy digits for the date and the temperature, cut like the big ones of the clock, with strokes of two cells. They are 11 rows tall and begin
-- in the first one: f12 has its digits in rows 2 to 10, so draw these 2 pixels higher than f12 and both stand on the same line.
-- Keep them in the order of their code points, lookup() relies on it.
local HEAVY = {
  { "-", "00000 00000 00000 00000 11111 11111" },
  { "/", "00011 00011 00011 00110 00110 00110 00110 01100 01100 11000 11000" },
  { "0", "0111110 1111111 1100011 1100011 1100011 1100011 1100011 1100011 1100011 1111111 0111110" },
  { "1", "001100 011100 111100 001100 001100 001100 001100 001100 001100 111111 111111" },
  { "2", "1111110 1111111 0000011 0000011 0111111 1111110 1100000 1100000 1100000 1111111 1111111" },
  { "3", "1111110 1111111 0000011 0000011 0011110 0011110 0000011 0000011 0000011 1111111 1111110" },
  { "4", "1100011 1100011 1100011 1100011 1111111 0111111 0000011 0000011 0000011 0000011 0000011" },
  { "5", "1111111 1111111 1100000 1100000 1111110 1111111 0000011 0000011 0000011 1111111 1111110" },
  { "6", "0111111 1111111 1100000 1100000 1111110 1111111 1100011 1100011 1100011 1111111 0111110" },
  { "7", "1111111 1111111 0000011 0000011 0000111 0001110 0001100 0001100 0001100 0001100 0001100" },
  { "8", "0111110 1111111 1100011 1100011 0111110 0111110 1100011 1100011 1100011 1111111 0111110" },
  { "9", "0111110 1111111 1100011 1100011 1111111 0111111 0000011 0000011 0000011 1111111 1111110" },
  { "°", "01110 11011 11011 01110" },
}
do
  local GAP, ROWS = 2, 12                                  -- cells between two characters; rows of a glyph, the same as in f12
  local buf, cps, advs = viper.buf(#HEAVY * ROWS * 2), {}, {}
  for i, glyph in ipairs(HEAVY) do
    local cp, row, width = u8.at(glyph[1], 1), 0, 0
    for bits in glyph[2]:gmatch("%d+") do
      width = #bits
      buf:set16((i - 1) * ROWS + row, tonumber(bits, 2) << 16 - width)      -- the first cell is the highest bit
      row = row + 1
    end
    for blank = row, ROWS - 1 do buf:set16((i - 1) * ROWS + blank, 0) end
    cps[i], advs[i] = string.char(cp & 255, cp >> 8), string.char(width + GAP)
  end
  G.heavy = { buf = buf, idx = {}, adv = {}, n = #HEAVY, cps = table.concat(cps), advs = table.concat(advs), gap = GAP }
end

-- Text is redrawn every frame, so keep decoded codepoints; bad bytes become '?'.
local decoded, held = {}, 0
local function codes(s)
  local d = decoded[s]
  if d then return d end
  d = {}
  local i = 1
  while i <= #s do
    local cp, nxt = u8.at(s, i)
    d[#d + 1] = cp or 63; i = nxt or i + 1
  end
  held = held + 1
  if held > 160 then decoded, held = {}, 1 end
  decoded[s] = d
  return d
end
-- In pixels of the font, which are two of the screen. f: f12 unless you say G.heavy.
function G.width(s, f)
  f = f or G.f12
  local w = -(f.gap or 0)                                  -- none after the last character
  for _, cp in ipairs(codes(s)) do w = w + f.adv[lookup(f, cp)] end
  return w
end
-- Cut to whole characters, with an ellipsis when something was dropped.
function G.fit(s, w)
  local f = G.f12
  if G.width(s) <= w then return s end
  local used, n = f.adv[lookup(f, 0x2026)], 0
  for _, cp in ipairs(codes(s)) do
    used = used + f.adv[lookup(f, cp)]
    if used > w then break end
    n = n + 1
  end
  return u8.head(s, n) .. "…"
end

---------------------------------------------------------------- output
local canvas
local blit_opts = { full_rewrite = true, byte_order = "little" }
function G.open()
  local root = lv_scr_act()
  lv_obj_clean(root)
  canvas = lv_canvas_create(root, 320, 240, LV_IMG_CF_TRUE_COLOR)
end
-- Glyph index and advance per character, for hires.lua to draw.
function G.glyphs(s, f)
  local d = {}
  for i, cp in ipairs(codes(s)) do local g = lookup(f, cp); d[i] = { g, f.adv[g] } end
  return d
end
function G.present_with(fill)
  fill(out, pal)
  lv_canvas_frame_begin(canvas)
  lv_canvas_blit_rgb565(canvas, 0, 0, 320, 240, out:to_string(0, 153600), blit_opts)
  lv_canvas_frame_end(canvas)
end
-- 256 RGB565 entries, the head of a raw screenshot.
function G.palette() return pal:to_string(0, 512) end
return G
end
