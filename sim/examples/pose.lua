    -- A resting pose: he keeps it for minutes, so it goes round quietly, and nothing in it should catch the eye.
    -- In every file: C.RED and the other colours, see docs/stage.svg; kit.sm and the like for timing, props.burst and the like, both from package/kit.lua. Shortcuts such as RED for C.RED are at the top of a file, if it has them.
    --- @action NAME
    --- @en TODO: what happens, in a sentence. | partly, cloudy, fog
    --- @zh TODO：用一句话写演什么。 | 多云、阴、雾
    --- @film cloudy:14
    { name = "NAME", skies = { partly = 1, cloudy = 1, fog = 1 },                    -- a ladybird walks over his head. The skies it is for, 1: as likely as the others
      busy = { feet = true, mouth = true, head = true },                             -- what gestures cannot have meanwhile, see the top of gestures.lua
      -- P is the weather's own pose: change what this one is about, leave the rest
      pose = function(P, a)
        P.duck, P.squat, P.al, P.ar = 16, true, 10, 10                               -- crouches and keeps still
        P.lx, P.ly = kit.lerp(-7, 7, kit.span(a % 12, 0, 5, 6, 11)), -8              -- and follows it with his eyes
      end,
      front = function(a, B)
        if B.hat then return end                                                     -- a festival hat is in the way
        local c = a % 12                                                             -- one round: to the right for 5 seconds, a rest, and back
        local x, dir = kit.lerp(B.L + 10, B.R - 10, kit.span(c, 0, 5, 6, 11)), c < 5.5 and 1 or -1
        R(x - 6, B.top - 8, 12, 8, C.RED); R(x - 2, B.top - 6, 4, 4, C.WINE)
        R(x + dir * 7 - 2, B.top - 6, 4, 6, C.WINE)                                  -- its head goes first
      end },
