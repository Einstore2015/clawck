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
function G.width(s)
  local f, w = G.f12, 0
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
function G.glyphs(s)
  local d = {}
  for i, cp in ipairs(codes(s)) do local g = lookup(G.f12, cp); d[i] = { g, G.f12.adv[g] } end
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
