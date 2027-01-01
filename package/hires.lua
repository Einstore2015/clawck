-- The 320x240 indexed canvas flat.lua draws on (black = index 0 = transparent).
return function(G)
  local floor = math.floor
  local fb = viper.buf(320 * 240)
  local c_clear = viper.compile_c([=[
int32_t f(uint32_t *d, int32_t n) {
  int32_t i=0;
  for (i=0;i<n;i++) { d[i]=0; }
  return i;
}]=])
  local c_map = viper.compile_c([=[
int32_t f(uint16_t *d, uint8_t *s, uint16_t *p, int32_t n) {
  int32_t i=0;
  for (i=0;i<n;i++) { d[i]=p[s[i]]; }
  return i;
}]=])
  local c_rect = viper.compile_c([=[
int32_t f(uint8_t *d, int32_t x, int32_t y, int32_t w, int32_t h, int32_t c) {
  int32_t x1=x+w; int32_t y1=y+h; int32_t i=0; int32_t j=0; int32_t o=0;
  if (x<0) { x=0; }
  if (y<0) { y=0; }
  if (x1>320) { x1=320; }
  if (y1>240) { y1=240; }
  for (j=y;j<y1;j++) { o=j*320; for (i=x;i<x1;i++) { d[o+i]=c; } }
  return 0;
}]=])
  local c_glyph2 = viper.compile_c([=[
int32_t f(uint8_t *d, uint16_t *g, int32_t gi, int32_t x, int32_t y, int32_t clip, int32_t c) {
  int32_t i=0; int32_t j=0; int32_t r=0; int32_t o=0; int32_t p=0;
  int32_t x0=clip&1023; int32_t x1=clip>>10;
  if (x0<0) { x0=0; }
  if (x1>320) { x1=320; }
  for (i=0;i<12;i++) {
    r=g[gi*12+i];
    if (r!=0 && y+i*2>=0 && y+i*2<239) {
      o=(y+i*2)*320;
      for (j=0;j<12;j++) {
        if ((r&(32768>>j))!=0) {
          p=x+j*2;
          if (p>=x0 && p<x1) { d[o+p]=c; d[o+p+320]=c; }
          if (p+1>=x0 && p+1<x1) { d[o+p+1]=c; d[o+p+321]=c; }
        }
      }
    }
  }
  return 0;
}]=])
  -- Glitch: slide a band of rows sideways.
  local c_slip = viper.compile_c([=[
int32_t f(uint8_t *d, int32_t y0, int32_t y1, int32_t s) {
  int32_t x=0; int32_t y=0; int32_t o=0;
  for (y=y0;y<y1;y++) {
    o=y*320;
    if (s>0) { for (x=319;x>=s;x--) { d[o+x]=d[o+x-s]; } }
    if (s<0) { for (x=0;x<320+s;x++) { d[o+x]=d[o+x-s]; } }
  }
  return 0;
}]=])
  -- Frosted glass: what is there already goes blocky, each block the colour in its middle, and takes the misty copy of that colour (see palette.lua).
  local c_fog = viper.compile_c([=[
int32_t f(uint8_t *d, int32_t x, int32_t y, int32_t w, int32_t h, int32_t cell, int32_t mist) {
  int32_t i=0; int32_t j=0; int32_t a=0; int32_t b=0; int32_t c=0; int32_t o=0;
  int32_t x1=x+w; int32_t y1=y+h;
  for (j=y;j<y1;j=j+cell) {
    for (i=x;i<x1;i=i+cell) {
      a=i+cell/2; b=j+cell/2;
      if (a<0) { a=0; }
      if (a>319) { a=319; }
      if (b<0) { b=0; }
      if (b>239) { b=239; }
      c=(d[b*320+a]&31)+mist;
      for (b=j;b<j+cell;b++) {
        if (b>=0 && b<240 && b<y1) {
          o=b*320;
          for (a=i;a<i+cell;a++) { if (a>=0 && a<320 && a<x1) { d[o+a]=c; } }
        }
      }
    }
  }
  return 0;
}]=])
  local function rect(x, y, w, h, c) c_rect(fb, floor(x), floor(y), floor(w), floor(h), c) end
  local function text_clip(s, x, y, x0, x1, c, font)       -- font: f12 unless you say G.heavy
    font = font or G.f12
    x, y, x0, x1 = floor(x), floor(y), floor(x0), floor(x1)
    if x0 < 0 then x0 = 0 elseif x0 > 320 then x0 = 320 end
    if x1 < 0 then x1 = 0 elseif x1 > 320 then x1 = 320 end
    if x0 >= x1 then return end
    local clip = x0 | (x1 << 10)
    for _, g in ipairs(G.glyphs(s, font)) do
      if x + 24 > x0 and x < x1 then c_glyph2(fb, font.buf, g[1], x, y, clip, c) end
      x = x + g[2] * 2
    end
  end
  local function text(s, cx, y, c) text_clip(s, floor(cx) - G.width(s), y, 0, 320, c) end
  return { rect = rect, fog = function(x, y, w, h, cell, mist) c_fog(fb, x, y, w, h, cell, mist) end, text = text, text_clip = text_clip,
    clear = function() c_clear(fb, 19200) end,
    slip = function(y0, y1, s) c_slip(fb, y0, y1, s) end,
    present = function() G.present_with(function(out, pal) c_map(out, fb, pal, 76800) end) end,
    shot = function() return fb:to_string(0, 76800) end }
end
