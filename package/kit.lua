-- What the actions are made of: timing, and the props that more than one file of stories needs.
-- Take them from here, do not write them again: local sm, arc = K.kit.sm, K.kit.arc
-- A prop that only one file uses stays in that file.
local M = {}
local floor, sin, cos, exp, abs, max, min = math.floor, math.sin, math.cos, math.exp, math.abs, math.max, math.min

------------------------------------------------------------ timing. a: seconds since the action started, s and e: when a part of it starts and ends
local function clamp(v, a, b) return v < a and a or v > b and b or v end
local function lerp(a, b, q) return a + (b - a) * clamp(q, 0, 1) end                                         -- never past either end
local function sm(a, s, e) local q = clamp((a - s) / (e - s), 0, 1); return q * q * (3 - 2 * q) end          -- 0..1, soft ends
M.clamp, M.lerp, M.sm = clamp, lerp, sm
function M.span(a, s, i, o, e) return sm(a, s, i) * (1 - sm(a, o, e)) end                                    -- up, hold, down
function M.arc(a, s, e) return a > s and a < e and sin((a - s) / (e - s) * 3.14159) or 0 end                 -- one hop
function M.spring(q, n) return q > 0 and n * exp(-q * 5) * cos(q * 16) or 0 end                              -- something that has been hit, q: seconds since then
function M.track(a, k)                                                                                       -- { time, x, time, x, ... } -> x, moving
  if a <= k[1] then return k[2], false end
  for i = 1, #k - 3, 2 do if a < k[i + 2] then return lerp(k[i + 1], k[i + 3], sm(a, k[i], k[i + 2])), k[i + 1] ~= k[i + 3] end end
  return k[#k], false
end
-- A smooth curve through points { x, y } or { x, y, z }, q: 0..1 along it, the same time from each point to the next
function M.path(q, p)
  local n = #p - 1
  local i = min(n - 1, floor(q * n)); local u = q * n - i
  local a, b, c, d = p[max(1, i)], p[i + 1], p[i + 2], p[min(n + 1, i + 3)]
  local function at(k) return 0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u * u * u) end
  return at(1), at(2), b[3] and at(3)
end
-- How big something looks at depth z, for `deep` in skits.lua: 1 beside Clawd (4), 0.4 behind the clouds (-12), 3 right at the glass (11.4 and up)
function M.near(z) return 11 / (15 - min(z, 11.4)) end
function M.blink(t) return t % 3.4 > 3.24 and "blink" or "open" end
function M.blink_story(a) return a % 2.7 > 2.55 and "blink" or "open" end                                    -- in a story he blinks more often
function M.yawning(P, a, s)                                                                                  -- a yawn that starts at s, for a pose; the mouth: props.gape
  local q = M.span(a, s, s + 0.7, s + 1.8, s + 2.3); P.sq, P.lean, P.al, P.ar = lerp(P.sq or 0, -10, q), lerp(P.lean or 0, -8, q), lerp(P.al or 0, -4, q), lerp(P.ar or 0, -4, q)
  if a > s and a < s + 2.2 then P.eye = "shut" end
end
-- How far his hands hang while he sits or sleeps, for al and ar. Any lower and they are level with the bottom of his body: from afar he looks like a hat.
M.LAP = 8
-- Where his eyes are while he lies on his belly, for ly. Any lower and they touch the ground, or his sunglasses hide his chin.
M.CHIN_UP = -8
function M.dozy(t, x)                                                                                        -- sits there half asleep, legs dangling, by the common time t
  return { x = x, duck = 16, sit = t * 0.3, sq = sin(t * 1.4) > 0 and 4 or 0, al = M.LAP, ar = M.LAP, eye = t % 4.3 > 4 and "blink" or "half", ly = 3, lean = sin(t * 0.8) * 5 }
end
function M.breathe(a) return sin(a * 2.6) > 0.2 and 2 or 0 end

------------------------------------------------------------ props. B: where Clawd's parts ended up
function M.props(K)
  if K.props then return K.props end                                     -- one set for all files
  local R, art, C, TOP = K.R, K.art, K.C, K.TOP
  local WHITE, SOFT, CYAN, PINK, VIOLET = C.WHITE, C.SOFT, C.CYAN, C.PINK, C.VIOLET
  local P = {}
  function P.line(x1, y1, x2, y2, c, w)
    local n = max(1, floor(max(abs(x2 - x1), abs(y2 - y1)) / 4))
    for i = 0, n do R(lerp(x1, x2, i / n), lerp(y1, y2, i / n), w or 2, w or 2, c) end
  end
  function P.disc(x, y, r, c) for k = -r, r - 4, 4 do local w = (r * r - (k + 2) * (k + 2)) ^ 0.5; R(x - w, y + k, w * 2, 4, c) end end
  function P.burst(x, y, a, s, c, n)                                     -- short ring of sparks
    local q = (a - s) / 0.45
    if q > 0 and q < 1 then for i = 1, n or 6 do local g = i * 6.283 / (n or 6); R(x + cos(g) * (8 + q * 22), y + sin(g) * (8 + q * 18), q < 0.6 and 6 or 4, q < 0.6 and 6 or 4, c) end end
  end
  function P.star(x, y, z, c) R(x - z * 2, y - z / 2, z * 4, z, c); R(x - z / 2, y - z * 2, z, z * 4, c); R(x - z, y - z, z * 2, z * 2, c); R(x - z / 2, y - z / 2, z, z, WHITE) end      -- a twinkle, 4 z wide
  function P.above(x, y, w, h, c) if y < TOP then R(x, y, w, min(h, TOP - y), c) end end      -- cut off by the digits
  function P.note(x, y, c, two) R(x, y + 14, 8, 6, c); R(x + 6, y, 4, 16, c); R(x + 6, y, 10, 4, c); if two then R(x + 14, y, 4, 12, c); R(x + 8, y + 12, 8, 6, c) end end
  function P.sized(x, y, s)                                              -- R for a prop that grows and shrinks: from its middle, s times as large. Edges are rounded, not widths, so no cracks open up
    local function e(v) return floor(v * s / 2 + 0.5) * 2 end
    return function(l, t, w, h, c) R(x + e(l), y + e(t), e(l + w) - e(l), e(t + h) - e(t), c) end
  end
  P.HUH = K.shape("0110 1001 0010 0100 0000 0100")
  local ZED = K.shape("1111 0010 0100 1111")
  function P.zzz(a, B) for k = 0, 2 do local p = (a * 0.4 + k / 3) % 1; if p < 0.93 then art(ZED, B.L - 6 - p * 50, B.top - 6 - p * 40, p < 0.4 and 2 or 4, SOFT) end end end
  function P.sweat(B, a) local p = a * 1.6 % 1; R(B.R - 8, B.top + 4 + p * 16, 4, 8, CYAN) end
  function P.mouth(B, w, h) R(B.cx - w / 2, B.ey + 22, w, h, 0); if h > 6 then R(B.cx - w / 2 + 2, B.ey + 18 + h, w - 4, 4, PINK) end end
  function P.gape(a, B, s)                                               -- a yawn that starts at s, see kit.yawning
    local q = M.span(a, s, s + 0.7, s + 1.7, s + 2.2); if q > 0.05 then P.mouth(B, 8 + 18 * q, 4 + 16 * q) end
    if a > s + 1.7 and a < s + 2.6 then R(B.R - 14, B.ey + 12 + (a - s - 1.7) * 16, 4, 6, CYAN) end
  end
  -- Out comes the nightcap, from behind him (cap_out, for back) and up onto his head (cap_up, for front), where it lands at CAP. cap_on: the pose.
  P.CAP = 1.7
  function P.cap_out(a) if a > 0 and a < 0.75 then K.nightcap(lerp(K.HOME - 44, K.HOME - 124, sm(a, 0, 0.45)), 106 - 14 * sm(a, 0.1, 0.5) + 16 * M.arc(a, 0.55, 0.9), 0) end end
  function P.cap_up(a, B) if a >= 0.75 and a < P.CAP then local q = (a - 0.75) / (P.CAP - 0.75); K.nightcap(lerp(B.L - 80, B.L, q), lerp(100, B.top, q) - 170 * q * (1 - q), -4) end end
  function P.cap_on(p, a)
    if a < 0.9 then p.al = 8 - 14 * sm(a, 0.1, 0.5) + 16 * M.arc(a, 0.55, 0.9); p.lx, p.ly = -7, 2
    elseif a < P.CAP then p.al, p.ar, p.lx, p.ly, p.eye = -20, -6, -4, -8, "open"
    else p.sq = 12 * M.arc(a, P.CAP, P.CAP + 0.35) end
  end
  function P.bang(x, y, c) R(x - 2, y - 18, 6, 12, c); R(x - 2, y - 4, 6, 4, c) end
  function P.bug(x, y, dir, a, run)
    x = floor(x)
    for i = 0, 2 do R(x - 12 + i * 10, y - 4 - (run and (floor(a * 14) + i) % 2 * 2 or 0), 4, 4, SOFT) end
    R(x - 16, y - 18, 32, 14, VIOLET); R(x - 10, y - 24, 20, 6, VIOLET); R(x - 10, y - 24, 20, 2, SOFT)
    R(x + dir * 9 - 4, y - 18, 8, 8, WHITE); R(x + dir * 11 - 2, y - 16, 4, 4, 0)
    R(x + dir * 12 - 1, y - 30, 2, 10, SOFT); R(x + dir * 14 - 2, y - 32, 4, 4, SOFT)
  end
  -- The palm of a hand against the glass, from its middle, for a Clawd of size u. The arm itself is tucked away with lx2 or rx2 = -16
  function P.palm(x, y, u)
    local w = u * 2
    R(x - w / 2 - 2, y - u + 2, w + 4, w, C.DEEP); R(x - w / 2, y - u + 2, w, w - 2, C.LITE)
    for i = 0, 2 do R(x - w / 2 + i * w * 0.375, y - u - 4, w / 4, 8, C.LITE) end
  end
  local NINE, QUARTERS = K.shape("01110 10001 10001 01111 00001 00010 01100"), K.shape("1110000100 0010001000 1110001000 0010010000 1110010101 0000100101 0000100111 0001000001 0001000001")
  function P.platform(x, y, u, c) art(NINE, x, y, u, c); art(QUARTERS, x + 6 * u, y - u, u, c) end      -- 9 3/4, 16 u wide
  K.props = P
  return P
end
return M
