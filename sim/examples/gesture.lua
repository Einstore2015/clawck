  -- A gesture lies on top of whatever he wears and however he rests, so it changes the pose P it is given and ends the way it began. 2 to 5 seconds.
  -- In every file: C.RED and the other colours, see docs/stage.svg; kit.sm and the like for timing, props.burst and the like, both from package/kit.lua. Shortcuts such as SOFT for C.SOFT are at the top of a file, if it has them.
  --- @action NAME
  --- @en TODO: what happens, in a sentence. | All that take gestures; not lying down
  --- @zh TODO：用一句话写演什么。 | 能演小动作的都行，躺着时除外
  --- @film cloudy
  new("NAME", 3, QUIET, { "front", "body" }, {             -- a sigh. 3 seconds; QUIET, SOME or LOUD: the bigger, the rarer; the parts of him it needs, see the top of this file
    -- a: seconds since it started. v is settled once at the start: v.side is -1 or 1, so that it does not always go the same way
    pose = function(P, a, v)
      add(P, "sq", 12 * kit.span(a, 1.2, 1.6, 2.2, 2.8) - 10 * kit.span(a, 0.1, 0.9, 1.1, 1.4))  -- fills his lungs, then sinks into himself. add: on top of what the pose does already
      if a > 0.4 and a < 2.5 then P.eye = a < 1.2 and "shut" or "half" end
      if a > 1.2 and a < 2.5 then P.lx, P.ly = v.side * 5, 3 end                             -- looks after it
    end,
    -- The breath he lets out: three puffs, one after another, to the side he looks at
    front = function(a, B, _, v)
      for i = 0, 2 do
        local q = (a - 1.2 - i * 0.15) / 0.9               -- 0 to 1 on its way
        if q > 0 and q < 1 then
          local z = q < 0.5 and 8 or 4
          R(B.cx + v.side * (52 + q * 26) - z / 2, B.ey + 14 - q * 10, z, z, C.SOFT)
        end
      end
    end })

