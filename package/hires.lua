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
int32_t f(uint8_t *d, uint16_t *g, int32_t gi, int32_t x, int32_t y, int32_t px, int32_t c) {
  int32_t i=0; int32_t j=0; int32_t r=0; int32_t o=0;
  for (i=0;i<px;i++) {
    r=g[gi*px+i];
    if (r!=0 && y+i*2>=0 && y+i*2<239) {
      o=(y+i*2)*320+x;
      for (j=0;j<px;j++) {
        if ((r&(32768>>j))!=0 && x+j*2>=0 && x+j*2<319) { d[o+j*2]=c; d[o+j*2+1]=c; d[o+j*2+320]=c; d[o+j*2+321]=c; }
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
  local function rect(x, y, w, h, c) c_rect(fb, floor(x), floor(y), floor(w), floor(h), c) end
  local function text(s, cx, y, c)
    local x = floor(cx) - G.width(s)
    for _, g in ipairs(G.glyphs(s)) do c_glyph2(fb, G.f12.buf, g[1], x, floor(y), 12, c); x = x + g[2] * 2 end
  end
  return { rect = rect, text = text,
    clear = function() c_clear(fb, 19200) end,
    slip = function(y0, y1, s) c_slip(fb, y0, y1, s) end,
    present = function() G.present_with(function(out, pal) c_map(out, fb, pal, 76800) end) end,
    shot = function() return fb:to_string(0, 76800) end }
end
