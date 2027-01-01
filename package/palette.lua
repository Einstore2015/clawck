-- The colours. The canvas holds a number for every pixel; this file says which numbers there are and what they look like right now.
-- Takes G (gfx.lua) and kit (kit.lua). Returns
--   C: the numbers by name, C.GOLD and so on, for everything that draws. 0 is black, which the prism lets through.
--   light(sky, night): call it on every frame. It gives the digits the colours of that sky, and dims everything at night.
--   quiet(): the number for words that matter less, such as the day of the week: the lower part of the digits, or their upper part where that is too dark to read.
--   hot(): are the digits in the colours of a hot day? Gold does not show on them.
--   MIST, THIN_MIST: add one of them to a number for the same colour behind misty glass, see fog() in flat.lua.
return function(G, kit)
  local floor, lerp = math.floor, kit.lerp
  local M = { C = {}, MIST = 32, THIN_MIST = 64 }
  local C = M.C

  -- In order of their numbers, from 1. There is room for 31, because the misty ones begin at 32.
  local COLOURS = {
    { "SKIN", 0xF28260 },                                  -- Clawd: his body, the light on its upper edges, and the side in the shade
    { "LITE", 0xFFB294 },
    { "DEEP", 0xC95B40 },
    { "WHITE", 0xFFFFFF },
    { "SOFT", 0xA8BCE0 },
    { "GOLD", 0xFFD23F },
    { "AMBER", 0xFF9A2E },
    { "CYAN", 0x4FDCFF },
    { "MINT", 0x5BF0A4 },
    { "RED", 0xFF5548 },
    { "WINE", 0xB8283C },
    { "VIOLET", 0xB08CFF },
    { "STEEL", 0xD3DEEC },
    { "SLATE", 0x8498BA },
    { "BLUE", 0x5F8EE8 },
    { "DIG", 0 },                                          -- the digits: their upper part, the light on their upper edges, and their lower part. light() fills them in
    { "EDGE", 0 },
    { "LOW", 0 },
    { "PINK", 0xFF7E9C },
    { "BLUSH", 0xB9543C },
    { "LEAF", 0x5CC86E },
    { "WOOD", 0xA8693F },
    { "BEAM", 0x5A4A1C },
    { "SOOT", 0x343B52 },
    { "PINE", 0x2F8F5B },
    { "CREAM", 0xFFF3CC },
    { "TAN", 0xDCC58E },
    { "RUST", 0xD0641C },
    { "GRAPE", 0x8A5CE6 },
    { "PLUM", 0x5B36A8 },
  }
  local rgb = {}
  for number, colour in ipairs(COLOURS) do
    C[colour[1]] = number
    rgb[number] = colour[2]
  end

  -- What the digits look like. One family per kind of weather, so a glance at the clock already tells it.
  -- { upper part, light on the edges, shade }; the lower part is a mix of the first and the last.
  -- The light has the colour of the sun or the moon: that ties the clock to the sky. Clawd keeps his own colours, and has no light down his sides:
  -- it makes a box of him and cuts his hands off.
  local family = {
    clear = { 0xE4EEF8, 0xFFE9A8, 0x3E8FC8 },              -- not quite white, or the digits outshine him
    dusk = { 0xFFD9A0, 0xFFECB4, 0xC8623C },
    moon = { 0x7480EE, 0xFFF0D0, 0x363C98 },               -- a clear night
    night = { 0x7480EE, 0xAEB8FF, 0x363C98 },              -- any other
    cloudy = { 0xD6E0EE, 0xFFFFFF, 0x66789A },
    rain = { 0x9CCBF5, 0xE0F2FF, 0x3A6C9C },
    snow = { 0x5E8CF0, 0x8FB2FF, 0x2C4CA0 },               -- here it is the white that ties the picture together
    storm = { 0x9C9CF0, 0xD2D2FF, 0x4A4A9C },
    hot = { 0xFFC24A, 0xFFEAA8, 0xD0601E },
    wind = { 0xF0C98A, 0xFFEBC8, 0x9A6430 },
    lost = { 0xD48CFF, 0xF6DCFF, 0x5A2E92 },
  }
  family.partly, family.drizzle, family.fog = family.clear, family.rain, family.cloudy

  local function split(v) return v >> 16 & 255, v >> 8 & 255, v & 255 end

  -- The lower part of the digits is a darker tone of the upper part.
  local function lower(upper, shade)
    local mixed = 0
    for shift = 0, 16, 8 do                                -- blue, green, red
      mixed = mixed | floor((upper >> shift & 255) * 0.55 + (shade >> shift & 255) * 0.45) << shift
    end
    return mixed
  end

  local NIGHT = 0.82                                       -- how bright everything is at night, 1 by day
  local FOGGED_R, FOGGED_G, FOGGED_B = 206, 222, 244       -- the pale blue that mist is made of
  local THICK, THIN = 0.76, 0.3                            -- how much of it covers a colour
  local THICK_ON_BLACK = 0.55                              -- and less of it where nothing is drawn

  local function mist(number, first, amount, bright)
    local r, g, b = split(rgb[number] or 0)
    G.color(first + number, lerp(r, FOGGED_R, amount) * bright, lerp(g, FOGGED_G, amount) * bright, lerp(b, FOGGED_B, amount) * bright)
  end

  local lit_sky, lit_night                                 -- what the palette is set to; nothing to do while it stays the same
  function M.light(sky, night)
    if sky == lit_sky and night == lit_night then return end
    lit_sky, lit_night = sky, night
    local digits = family[sky]
    rgb[C.DIG], rgb[C.EDGE], rgb[C.LOW] = digits[1], digits[2], lower(digits[1], digits[3])
    local bright = night and NIGHT or 1
    for number, v in ipairs(rgb) do
      local r, g, b = split(v)
      G.color(number, r * bright, g * bright, b * bright)
    end
    for number = 0, #rgb do
      mist(number, M.MIST, number == 0 and THICK_ON_BLACK or THICK, bright)
      mist(number, M.THIN_MIST, THIN, bright)
    end
  end
  local READABLE = 140                                     -- of 255. Rain is just above it, a storm just below
  function M.quiet()
    local r, g, b = split(rgb[C.LOW])
    return r * 0.3 + g * 0.59 + b * 0.11 >= READABLE and C.LOW or C.DIG      -- how bright each of them looks
  end
  function M.hot() return lit_sky == "hot" end
  return M
end
