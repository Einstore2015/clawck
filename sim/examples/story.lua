  ------------------------------------------------------------ NAME: a coin falls on his head, and he keeps it
  -- A story has four beats: a calm start, something happens, he reacts in a way one does not expect, back to normal. 7 to 10 seconds.
  -- In every file: C.RED and the other colours, see docs/stage.svg; kit.sm and the like for timing, props.burst and the like, both from package/kit.lua; K.art for a picture.
  -- Many files have shortcuts at their top, such as `local GOLD = C.GOLD`. The long form always works.
  -- a is the time in seconds since it started. pose, back, front and the like are asked anew for every frame, so everything follows from a: no random(), nothing to remember.
  do
    local HIT, LAND, SEES, TAKES, SHOWS, AWAY = 1.2, 1.9, 3, 4, 4.6, 6.4             -- when each beat begins: name those that pose and front share
    local LIES = 132                                       -- where the coin comes to rest: on the second digit
    local function coin(x, y, a)                           -- x: its middle, y: its lower edge. It turns by getting narrower
      local w = max(2, 12 * math.abs(cos(a * 9)))
      R(x - w / 2, y - 12, w, 12, C.GOLD); R(x - w / 2, y - 12, w, 2, C.WHITE)
    end
    --- @action NAME
    --- @en TODO: what happens, in a sentence. | All
    --- @zh TODO：用一句话写演什么。 | 任何场景
    --- @film partly
    any[#any + 1] = { name = "NAME", dur = 7.6,
      -- How he holds himself. All fields: the top of package/body.lua
      pose = function(a)
        local P = { x = HOME, eye = kit.blink(a), sq = kit.breathe(a) }              -- calm: he stands there, breathes and blinks
        if a > HIT and a < SEES then                                                 -- ouch! And what was that?
          P.sq = 16 * kit.arc(a, HIT, HIT + 0.35)
          P.eye = a < HIT + 0.5 and "x" or "wide"
          P.ly = a < HIT + 0.5 and 0 or -8
        elseif a > SEES and a < AWAY then                                            -- oh, there it is. A step over, bends down, and holds it up
          P.x = HOME - 18 * kit.sm(a, SEES + 0.4, TAKES)
          P.lx, P.ly = -8, a < SHOWS and 6 or -4
          P.duck = 10 * kit.arc(a, TAKES - 0.2, SHOWS)
          P.al = a > SHOWS and -20 or 8
          P.eye = a > SHOWS and "happy" or "open"
        elseif a > AWAY then P.x = HOME - 18 * (1 - kit.sm(a, AWAY, AWAY + 0.6)); P.walk = a < AWAY + 0.6 and a or nil end  -- back where he was, for whatever comes next
        return P
      end,
      -- What is drawn over him. B tells where his parts ended up: hang props on B, not on fixed numbers, and they go along when he moves
      front = function(a, B)
        if a < HIT then coin(HOME, kit.lerp(-12, B.top, (a / HIT) ^ 2), a)           -- falls faster and faster
        elseif a < LAND then
          local q = (a - HIT) / (LAND - HIT)                                         -- 0 to 1 on its way, in an arc
          coin(kit.lerp(HOME, LIES, q), kit.lerp(60, TOP, q) - 90 * q * (1 - q), a)
        elseif a < TAKES + 0.2 then coin(LIES, TOP, 0)
        elseif a < AWAY then coin(B.x + 8, B.al - 2, a > SHOWS and a / 3 or 0) end   -- in his left hand
        props.burst(HOME, 60, a, HIT, C.WHITE, 5)
        props.burst(B.x + 8, B.al - 10, a, SHOWS + 0.2, C.GOLD)
        if a > HIT + 0.7 and a < SEES then K.art(props.HUH, B.R + 6, B.top - 20, 4, C.GOLD) end
      end }
  end

