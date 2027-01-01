# Action design

English | [简体中文](animation.zh-CN.md)

How Clawd's actions are organised, which one wins when several want the stage, and how to add your own.
The [action catalog](actions.md) lists every action by name, and the [gallery](gallery.html) shows them moving. Times and frequencies here are only a guide; the code has the exact numbers.

## At a glance

**The weather sets the stage, a trigger decides when to act, and a form decides how.**

```mermaid
flowchart LR
  W[Weather and time] --> S["Scene<br>sky, digit colour, outfit"]
  subgraph T[Trigger]
    T1[Idle]
    T2[Event]
    T3[Random]
    T4[Clock]
    T5[Touch]
  end
  subgraph F[Form]
    F1[Hold]
    F2[Gesture]
    F3[Story]
  end
  T1 --> F1
  T2 --> F1
  T3 --> F3
  T3 --> F2
  T4 --> F2
  T5 --> F2
  S --> P[Picture]
  F --> P
```

Four questions define any action:

1. **Scene**: under which skies can it play?
2. **Trigger**: when does it play?
3. **Form**: how much of the body does it take, and for how long?
4. **Branches**: should the same trigger play out in more than one way?

## 1. Scene: what the weather decides

The scene is always there, and actions play on top of it. It sets three things: the sky, the colour of the digits, and Clawd's outfit.

| Scene | When | Digits | Outfit | The weather's own idle action | Other poses |
| --- | --- | --- | --- | --- | --- |
| `clear` | Clear | White | Sunglasses, drink | Sips; now and then a stroll | Sit, belly down |
| `partly` | Partly cloudy | White | None | Looks around | Sit, belly down, on its back, back to you |
| `cloudy` | Overcast | Pale grey | None | Looks around, waves | Same |
| `fog` | Fog | Pale grey | None | Looks around | Same |
| `drizzle` `rain` | Drizzle, rain | Sky blue | Umbrella | Reaches out to feel the rain | Sit, crouch under the umbrella |
| `snow` | Snow | Blue, snow on top | Scarf, snow on its head | Shivers, shakes the snow off | Sit, curl up |
| `storm` | Thunderstorm | Pale violet | None | Startled by lightning, curls up, then keeps an eye on the sky | Under a blanket, scoring the lightning |
| `wind` | Clear or partly cloudy with strong wind | Sand | None | Leans into the wind, gets a leaf in the face, catches its breath when the wind lets up | Clinging to the clock, in a cape |
| `hot` | Clear or partly cloudy, daytime, very hot | Orange | None | Pants, melts, then springs back | In a paddling pool, in front of a fan |
| `night` | Clear or partly cloudy at night | Indigo | None | Watches the moon | Sit, belly down, on its back, back to you |
| `lost` | No forecast | Purple | None | Bumps a question-mark block | None |

- **Colours follow the time.** Clear and partly cloudy skies turn warm gold around sunrise and sunset. At night every scene except `lost` turns indigo and dims.
- **The light has the colour of the sky.** The yellow of the sun, or the cream of the moon, is also on the upper edges of the digits and in the date and the temperature, so the picture holds together. In snow it is the white that does this. Clawd keeps his own colours under every sky, a light top and a dark bottom and nothing down the sides: with an edge all round he looks like a box, and his hands come off.
- **The line under the clock is as wide as the clock**, with one thing in each corner: the date and the temperature, or what the agent does and in which session. What matters is in heavy digits in the colour of the light, the rest is thin and quieter. Every half minute the lowest and highest temperature of the day take the right corner for six seconds. Only a to-do, or weather that got lost, has the line for itself for a while.
- **The moon is the real one**, in eight pictures. The phase comes with the forecast; `moon.lua` works it out from the clock when the forecast has none. At new moon a dark disc stays, so that Clawd has something to watch.
- **An outfit takes up part of the body**, which limits what Clawd can do: no lying on its back in sunglasses, no lying down under an umbrella.
- **Festival weeks** go on top of any scene, see [below](#festival-weeks).
- **`lost` has no other poses**: it is moving all the time already, and a pose on top would be a mess.
- **`storm`, `wind` and `hot` come and go.** The weather has its say, then it leaves Clawd alone for 6 to 9 seconds. That is when gestures fit in. Their poses start from scratch with `fresh(P)` instead of changing the weather's own.

### Festival weeks

Each festival lasts seven days. All week there are decorations beside the clock and now and then a visitor in the sky. The big days are special: Clawd dresses up, and the visitor comes every 25 seconds instead of once a minute.

| Festival | Week | Beside the clock | In the sky | On the big day |
| --- | --- | --- | --- | --- |
| `spring` Lunar New Year | From the eve to the 6th day of the new year | Two lanterns | Fireworks | No hat; the eve and New Year's Day |
| `valentine` Valentine's Day | February 8–14 | A rose and chocolates | Hearts | Hearts on springs |
| `easter` Easter | The six days before, and Easter Sunday | Painted eggs, and one that hatches | A rabbit behind the clock | Rabbit ears |
| `koinobori` Children's Day in Japan | April 29 – May 5 | Carp streamers and irises | A carp that got away | A paper helmet |
| `midautumn` Mid-Autumn | The six days before, and the day itself | A mooncake, and the rabbit with its mortar | The full moon; sky lanterns when the moon is up already | Rabbit ears |
| `coder` Programmers' Day in China (1024) | October 18–24 | An old computer and a mug | Noughts and ones | Headphones |
| `halloween` Halloween | October 25–31 | Pumpkins, one of them lit | A little ghost | A witch's hat |
| `christmas` Christmas | December 20–26 | A tree and presents | Santa's sleigh | A Santa hat, on December 24 and 25 |
| `birthday` Your birthday | The six days before, and the day itself | A cake and balloons | Balloons | A party hat |

| Lunar New Year | Valentine's Day | Easter |
| --- | --- | --- |
| ![Lunar New Year](media/spring_stand.gif) | ![Valentine's Day](media/valentine_stand.gif) | ![Easter](media/easter_stand.gif) |

| Children's Day | Mid-Autumn | Programmers' Day |
| --- | --- | --- |
| ![Children's Day](media/koinobori_stand.gif) | ![Mid-Autumn](media/midautumn_stand.gif) | ![Programmers' Day](media/coder_stand.gif) |

| Halloween | Christmas | Your birthday |
| --- | --- | --- |
| ![Halloween](media/halloween_stand.gif) | ![Christmas](media/christmas_stand.gif) | ![Your birthday](media/birthday_stand.gif) |

- **The birthday is a setting.** It is entered on the web page as month and day, and stays on the device. Without one there is no birthday week.
- **When two weeks overlap**, a big day comes first, then the festival that is nearer, then the one still to come. If two big days meet, the one that is first in `LIST` wins.
- **The decorations make way for information**: the left one sinks when the wall goes up, the right one when the cups do, and both go down with the clock.
- **The visitor only comes while Clawd is idle**, and leaves when a story or work begins.
- **A hat keeps `head` busy**, so there is no `scratch`, `fly`, `leaf` or `bird` on those days. It is worn in any weather, also while the agent works, and the nightcap changes colour with it. It comes off for stories (except lunch), while the agent compacts its memory and under the umbrella, and stands on the clock while Clawd lies on its back. A way to think that needs the room above its head (`mood.spark`) is left out on those days, and the bubble comes instead.
- **The date is a rule**: `on(year)` returns that year's month and day, and the week is counted from there. So fixed and movable festivals work the same way. Lunar New Year and Mid-Autumn are tables up to 2050, because a formula that is a few minutes off gets the New Year wrong in 2027 and 2030. After 2050 they need more entries.

To add a festival, put its date in `LIST` in `festivals.lua` and its looks in `scenes()`. The pictures are only made when the week begins, so more festivals do not take more memory.
Then put its comment above its function, with a date to film it on as `@film`, add its name to `sim/calendar.lua`, and run `sim/gallery.sh`. The gallery takes the dates and the icon from the app.

## 2. Trigger: when an action plays

| Kind | When | Today | Planned |
| --- | --- | --- | --- |
| **Idle** | Nothing else is going on | The weather's own idle actions, 13 poses, sleeping at night | |
| **Event** | The computer reports what the agent is doing | Thinking (3 scenes that take turns), compacting its memory, waiting for the background (2 scenes that take turns), working (4 scenes by tool), waiting for you (3 stages, the first with 2 scenes that take turns), done (3 sizes), called off, error. On top of the work: the wall, the cups, the crew | |
| **Random** | Drawn by the director while idle | 53 gestures, and 30 stories: 19 for certain skies, 11 general | Rare Easter eggs |
| **Clock** | The clock reaches a moment | The hop at the minute, 9 kinds; 5 timed stories: waking up, on the hour, 9:45 and 21:45, 11:11 and 22:22, the end of the workday; 2 stays: lunch and bedtime | Waking up and the end of the workday as stays |
| **Touch** | You touch the device | Petting, tilting | |

The next pose is drawn at random too, but a pose answers "how do I pass the time", so it counts as idle.

## 3. Form: how an action plays

| Form | Takes | Lasts | Weather outfit | Ends |
| --- | --- | --- | --- | --- |
| **Hold** | The whole body | Loops | Stays on while idle, off during events | When things change, or it is time for another pose |
| **Gesture** | Part of the current pose | A few seconds | Stays on | By itself, back to the same pose |
| **Story** | The whole body, plus props | 7–10 seconds | Off; a story draws its own props | By itself, or when interrupted |

| Hold: sitting | Gesture: scratching its head | Story: tug of war over a cookie |
| --- | --- | --- |
| ![Sitting on the clock](media/sit_clear.gif) | ![Scratching its head](media/scratch.gif) | ![Tug of war over a cookie](media/cookie.gif) |

### Gestures share the body

A gesture plays on top of an outfit and a pose, and both may need the same part of the body. So each gesture lists the parts it uses, outfits and poses list the parts they keep busy, and a gesture is drawn only when nothing overlaps.

| Part | What it means | Kept busy by |
| --- | --- | --- |
| `face` | Eyes in plain sight | Sunglasses; back to you |
| `mouth` | Room for a mouth | Crouching, curled up, under the blanket, in the pool; Belly down, on its back, back to you |
| `head` | The space on top of its head | Umbrella, snow; back to you |
| `left` `right` | That arm; `arm` means either one | Right: drink, umbrella. Both: on its back |
| `body` | Its height and lean | Belly down, on its back |
| `feet` | Standing on them | Every pose except standing |
| `front` | Its front, turned to you; sunglasses are fine | Back to you |

For example, scratching needs `head`, `arm` and `body`. In sunglasses only the left hand is free, so it uses that one; under an umbrella it doesn't come up at all.
A light gesture needs few parts or none, like humming or a look at the clock, so there is something for every outfit and pose. With `uses = {}` it has to look at the pose itself: `P.rot` is on its back, `P.turn` back to you, `P.squat` crouching, `P.duck` without `P.sit` or `P.squat` on its belly.
A gesture made for one pose says `poses = { flop = true }`. It knows how Clawd lies, so `uses` only has to keep it clear of the outfit. `films.sh` picks that pose by itself: `poke:partly`.
`lost` takes no gestures: a scene that says nothing about `busy` in `weather_scenes.lua` keeps all of Clawd busy.

### Branches: one trigger, several outcomes

A branch is not a fourth form; any form can have them. **The choice is made at the start and never changes midway.** The one exception is waiting for you, which looks different the longer it takes.

```mermaid
flowchart LR
  A[The minute turns] --> B{Draw}
  B -->|usually| C[Plain hop]
  B -->|a few times an hour| D[Hop with a spin]
  B -->|a few times a day| E[Forgets, and the digits knock it into the air]
  B -->|now and then| L[Somersault, stumble, too lazy, by moonlight, into a puddle, on ice]
  F[The agent uses a tool] --> G{Which kind}
  G -->|read, search| H[Book]
  G -->|edit, sub-agents| K[Typing]
  G -->|web, MCP| J[Surfing]
  G -->|commands, others| I[Treadmill]
```

- **Chosen by the situation**: one glance tells you what is going on, as with the tool scenes. Prefer this whenever there is information to show.
- **Chosen by the time it took**: a nod, confetti or a collapse when a turn is done; waving, checking the watch or falling asleep while waiting for you.
- **Taking turns**: a new way to think for each prompt, the hourglass and the coffee while the agent waits for the background, and waving or knocking when it needs you. With only two or three to choose from, a draw would often bring the same one twice.
- **Drawn at random**: a small surprise in something common, like the hop at the minute.
- **Alternative endings** (planned): a shared beginning and a different end. Fishing could bring up a fish, a sock or a tiny Clawd.

### Beside the clock: progress at a glance

While Clawd works or thinks, a few more things appear. They take up no part of the body, so they stay when the tool changes:

| Where | What | What it tells you |
| --- | --- | --- |
| Left of the clock | The wall | How far the plan has got |
| Right of the clock | The coffee mugs | How long the turn has taken |
| On top of the clock | Small Clawds, three at most | How many sub-agents are at work |

A long turn shows on Clawd too: drowsy after 10 minutes, a headband after 20. That changes its eyes, but its hands keep working.

Before adding something here, ask what it tells you. If it is only nice to look at, it belongs in a story.

### Sleepy: work at night

What Clawd was doing before shows in what it does next. So far there is one such state, being sleepy, in `sleepy.lua`:

```mermaid
flowchart LR
  S[Asleep] -->|work| W[Woken] --> K[At work in its nightcap] -->|done| H[Hush] --> D[Dozes on its feet] -->|3 minutes| T[Dozes sitting]
  D & T -->|more work| K
  T -->|7 minutes| L[Lies down] --> S
  W -->|over already| S
```

| Woken by work | On its feet, in case there is more | Still nothing |
| --- | --- | --- |
| ![Woken by work](media/sleepy.wake.gif) | ![Dozing on its feet](media/sleepy.doze.gif) | ![Dozing while it sits](media/sleepy.sit.gif) |

- **What you have to see is never held up.** When the agent needs you or something failed, Clawd comes to the front at once, in its cap. The text at the bottom is right from the first moment as well.
- **It wears off.** Clawd nods off for the first minute, yawns for three more, and then is awake, so you can see what it is doing.
- **The cap says why.** In a cap, it was got out of bed; without one and drowsy, the turn has been long. After 20 minutes the headband takes the place of the cap.
- **The long way of waking up is rare.** It takes 5 minutes of sleep.
- **It waits for you for ten minutes.** You may be reading the answer or thinking about what to ask next, so Clawd does not go to bed after every prompt. The longer it waits, the calmer it gets: on its feet it nearly falls over now and then, sitting down it hardly moves.
- **One state, several ways in.** Work during bedtime skips the waking up. By day, an answer after it fell asleep over the sign makes it sleepy for a short while, without a cap.

Before you add another state like this, ask three things. Did it go on long enough for you to know what Clawd was doing? Is it very different from what comes next? Does it change how Clawd looks for the next few minutes? Three times yes makes a state. If only the first two are true, a second or two of transition is enough. Otherwise just cut.

### Triggers and forms together

| | Hold | Gesture | Story |
| --- | --- | --- | --- |
| **Idle** | Weather idle actions, poses, sleep | | |
| **Event** | Thinking, compacting, waiting for the background, working, waiting for you, done, called off, error | | |
| **Random** | | 53 gestures | 30 stories |
| **Clock** | 2 stays | The hop at the minute | 5 timed stories |
| **Touch** | | Petting, tilting | |

The empty cells are room to grow. Wiping its brow now and then while working, for example, would be event × gesture.

## 4. Who wins

From the top, the first one that applies gets the body:

| Order | Situation | What Clawd does |
| --- | --- | --- |
| 1 | Waiting for you, done, error | The clock sinks and Clawd comes to the front |
| 2 | Working, compacting, thinking, waiting for the background; done in under a minute; called off | The matching scene |
| 3 | Night, nothing going on | Sleeps; after work it first dozes for ten minutes |
| 4 | The director has a story | Plays it |
| 5 | Any other time | Idles |

- **Anything higher interrupts anything lower at once**, and what was interrupted is not made up for. An interrupted story still counts as played.
- **Gestures go on top of these.** Random ones only start while Clawd idles, and a story waits until they are over. The hop at the minute is skipped during alerts, stories, sleep and surfing, while the agent compacts its memory, with the hourglass and under the word THINK, when a turn is called off, and while Clawd is melting in the heat or curled up in a storm. Petting and tilting interrupt a story and get Clawd on its feet; a few seconds later it goes back to its pose.
- **Any interruption ends a random gesture**, even a change of weather, and it is not made up for.
- **Of several sessions, only one is shown**: waiting for you > error > working or compacting > thinking or waiting for the background > done. Two that are both busy take turns, at least 20 seconds each, so the wall does not jump about. One that finishes while another is at work only gets a nod, about 4.5 seconds, whatever it took. An error is on for 10 seconds, then gives way and leaves a small red cross in the top right corner until something new happens in that session, or for 4 hours.
- **The text at the bottom always shows the real state.** Many tools finish within a second. The tool scene lingers for a few seconds, the text does not. Compacting and waiting for the background don't wait for it: their scenes come on at once.

## 5. What the body can do

Every action is drawn by `clawd()` in `body.lua`. Teach it something new, and every action can use it. The top of that file describes each parameter, and what an action gets back to place its props.

| Ability | Parameters | For |
| --- | --- | --- |
| Moving | `x` `up` `dx` `walk` | Walking, jumping, trembling |
| Shape | `duck` `sq` `lean` | Crouching, squashing or stretching, leaning |
| Arms | `al` `ar` `lx2` `rx2` | Raising, waving, reaching |
| Eyes | `eye` `lx` `ly` | Open, wide, blink, shut, half, happy, crossed out, dizzy, and where it looks |
| Face | `mouth` `brow` | Surprise, a flat mouth, a smile, sadness, anger |
| Sitting | `sit`, with `duck = 16` | Legs dangling in front of the clock |
| Turning | `turn` | Sideways, back to you, spinning. The darker side of the box shows by itself |
| Coming closer | `u`, its size, 8 is normal; `z`, its layer, 4 is normal | Right up to the glass: `u` 12 to 14, `z` 9. Arms and hands: see [On the glass](#on-the-glass) |
| Tumbling | `rot`, in steps of 90 degrees | On its back, somersaults; not together with leaning or turning |

Clawd is a box with stubby arms and four short legs, so some things can't be read. Avoid these:

- Hands in pockets, hands behind the back, chin on a hand, tapping a foot.
- Simply raising an arm above the head. Arm and body share a colour and blur into one, so it has to be drawn separately.
- Black props that reach beyond the body. Black is transparent on this display, so they vanish.

### Near and far

The picture is flat, but it has layers, and a prop can travel between them. A prop with depth comes right up to the glass, slips behind the digits and disappears behind a cloud. `z` says how deep it is, on the same scale as `layer()`:

| `z` | Where it is | Size, `kit.near(z)` |
| --- | --- | --- |
| 9 to 11 | Right at the glass, in front of everything | 1.8 to 2.8 |
| 4 to 9 | Beside Clawd or in front of it | 1 to 1.8 |
| 0 to 4 | Behind Clawd, in front of the digits | 0.7 to 1 |
| -9 to 0 | Behind the digits, seen through the gaps | 0.5 to 0.7 |
| below -9 | Behind the sun, the moon and the clouds | under 0.5 |

| Flies all round the clock | Hides behind the digits, then comes close | Is carried off into the distance |
| --- | --- | --- |
| ![Paper plane](media/plane.gif) | ![Firefly](media/firefly.gif) | ![Kite](media/kite.gif) |

An action gets it with one field. `deep` returns `z` and a function that draws the prop, and the renderer puts it in the right place and shifts it as the device tilts:

```lua
deep = function(a)
  local x, y, z = path(a / 6, TOUR)        -- points { x, y, z }, from kit.path
  return z, function() ball(x, y, near(z)) end
end
```

**Consider depth for every prop that travels**: thrown, flying, rolling, or carried off by the wind. Leave it out for what Clawd holds, wears or stands on. When you use it:

- **Go big, but be quick.** A close pass may fill a third of the screen; that is where the feeling of space comes from. Do it once per story, in about a second, so that each digit is covered for only half of that.
- **Stand out from the digits.** In front of them, use another colour than theirs and a black edge. Far away, use paler or darker colours and drop the edge.
- **Change size smoothly.** Take it from `kit.near`, not from a few fixed sizes. Draw with `props.sized`, or small sizes show cracks.
- **Change layers in the open.** Let `z` pass 0, 4 or -9 where the prop overlaps nothing, or it jumps through what it should go around.
- **Let Clawd notice.** It leans away from what comes close, and turns round to look for what went behind.

### On the glass

The display sits behind a real prism, so there is a real pane between Clawd and you. An action may use it: Clawd can lean on it, breathe on it, knock on it.

| Fogs its own face over | Knocks when it needs you | Black hides whatever it covers |
| --- | --- | --- |
| ![Breath](media/breath.gif) | ![Knocking](media/mood.knock.gif) | ![Black cloth](media/magic.gif) |

- **Do not draw the glass, only what touches it**: palms, mist, drops. The prism has reflections of its own.
- **Stay off the digits.** Above them there is room for a Clawd of `u = 12`. Only a waiting Clawd, whose clock has sunk, may be larger for long.
- **Hands**: tuck the arms away with `lx2 = -16` and `rx2 = -16`, then draw `props.palm(x, y, u)` where the hands are.
- **Mist**: `K.fog(x, y, w, h, cell, thin)` turns what has been drawn so far into blocks of `cell` pixels and pales it, so call it after what lies behind it and before what is in front. Leave a gap where it has been wiped.
- **Black is see-through.** A black shape erases what is behind it; give it a thin edge, or nobody can tell that something is there.
- **Seldom.** Looking at you is only special if Clawd has a life of its own the rest of the time. Knocking is the exception, because it has something to say.

## 6. What makes a good action

- **A small creature that finds things to do on its own.** There is something new to notice when you glance over.
- **It doesn't distract from work.** Too little movement is better than too much. The bigger the movement, the rarer it should be. That goes for the weather's own idle action as well: it is what you see most of the time, so leave some twenty quiet seconds between two movements.
- **The time comes first.** The digits stay readable. Stories and random gestures never run across a minute change, because Clawd is standing on the digits that are about to flip. The one exception is bedtime, which is over when 23:00 arrives: by then Clawd is asleep.
- **Surprise comes from rarity, not quantity.** With 30 gestures and one every 30 seconds, you would see them all within an hour.
- **Change the body before the props.** In the first 18 stories Clawd faces you and almost always stands, so they look alike whatever it is holding.
- **Use the clock.** Standing on the digits, or being knocked over by them, is something only this Clawd can do. What it can play with depends on the time: it can only look through a 0, 6, 8 or 9.
- **Use the depth of the stage.** What flies or drifts can come close and go far, see [Near and far](#near-and-far).
- **Stories have four beats**: a calm start, an action, an unexpected reaction, back to normal.

## 7. Adding an action

### Where it goes

| To add | Kind | Where | Main fields |
| --- | --- | --- | --- |
| A pose | Idle, hold | `rest` in `moves.lua` | `skies` `pose` `front` |
| A kind of hop | Clock, gesture | `hops` in `moves.lua` | `skies` `weight` `rest` `dur` `up`; `calm` if it is long, `front` for props |
| A tool scene | Event, hold | `work` in `moves.lua`; `claude.lua` sorts the tools | `pose` `front` `still` |
| A scene for how long something took, for thinking, compacting or waiting for the background, or something beside the clock | Event, hold | `progress.lua` | `own` `pose` `front`; `still` for no hop at the minute; `bare` for no hat; `alert` and `c` if the clock should make way for it. Another way to think or to wait also goes into `THINKS` or `WAITS` |
| A random gesture | Random, gesture | `gestures.lua`; for one kind of weather `gestures_weather.lua` (clear, rain, snow) or `gestures_rough.lua` (storm, wind, heat) | `uses` `dur` `pose` `front`; `skies` `poses` if it only goes with some |
| A story for one sky | Random, story | `weather.<kind>` in `skits_weather.lua` for calm skies, `skits_wet.lua` for rain and snow, `skits_rough.lua` for storm, wind and heat | `dur` `pose` `back` `front` `deep`; `skies` if it suits more than one, `rain` if it changes how much falls |
| A general story | Random, story | `skits_any.lua` | Same, plus `when` if it needs certain digits |
| A weather scene | Scene | `WX` in `weather_scenes.lua`; the colours of the digits and the light: `family` in `palette.lua` | `back` `pose` `front` `fall` |
| A timed story | Clock, story | `skits_timed.lua` | As above, plus `at`, which says when |
| Something about being sleepy | Event, hold | `sleepy.lua` | `own` `pose` `front` `dur`; `on` to carry on from the pose before, `P.cap` to move the cap |
| A stay | Clock, hold | `stays.lua` | `at` `first` `stay` `parts` `last` `again`, see `director.lua` |

Each file explains its fields at the top; for all stories and stays that is `skits.lua`. What `K` has to offer, from `R` for a rectangle to the colours, is listed where `flat.lua` builds it.

Take timing functions and shared props from `kit.lua`, as `kit.sm` and `props.burst`, and colours as `C.GOLD`: that works in every file, while the shortcuts at the top differ. Do not write `sm`, `arc`, `blink` and the like again in another file. A prop that only one file uses stays in that file. When a file grows past 400 lines or so without the comments for the catalog, or a single action past 200, split it; one file per story is too fine.

### How to write it

The quickest way is to start from an example that works: `sim/new.sh story|gesture|pose NAME --write`, see [Contributing](CONTRIBUTING.md). A drawing of the stage is there as well.

`pose` returns the body for this moment, `front` draws props in front of it, and `a` is the number of seconds since the start. Here is a complete story, a wave that ends in a ring of sparks:

```lua
--- @action hello
--- @en Waves, and the wave ends in a ring of sparks. | All
--- @zh 挥手，最后甩出一圈火花。 | 任何场景
--- @film clear
any[#any + 1] = { name = "hello", dur = 7,
  pose = function(a)
    local waving = a > 2 and a < 4
    return { x = HOME, eye = waving and "happy" or kit.blink(a), sq = kit.breathe(a), ar = waving and -20 + sin(a * 12) * 6 or 0 }
  end,
  front = function(a, B) props.burst(B.R + 12, B.ar, a, 4, C.GOLD) end }
```

The four lines above it are all it takes to get into both catalogs and the gallery:

| Line | What it says |
| --- | --- |
| `@action` | The name, the same as in the code. A part of a stay is `lunch.tea` |
| `@en` `@zh` | What happens, then ` \| `, then when, or under which skies. Write both; if you don't know the other language, a machine translation is fine for a start |
| `@film` | The sky to film it under, with the seconds if 8 or the length of the story don't do: `clear:18`. With several, the gallery shows the first |

Which table it goes into follows from the last `--- @section` above it in the file, so a new action in the right place needs none.

A pose is different. It changes the weather's own pose `P`, so the outfit stays on:

```lua
{ name = "lean", skies = { partly = 1, cloudy = 1 },
  pose = function(P, a) P.lean = 10; P.lx = 4 end },
```

A gesture works the same way, on top of the outfit and the pose. It also gets `v`, which is settled once at the start; `v.side` is -1 or 1, so it doesn't always go the same way. Return everything to normal by the end:

```lua
new("peer", 2, QUIET, { "face" }, {
  pose = function(P, a, v) if a < 1.6 then P.lx = v.side * 6; P.ly = sin(a * 8) * 4; P.eye = "half" end end })
```

### Before you commit

- [ ] A single still frame shows what is going on.
- [ ] You have looked at it under every sky in `skies`, and the outfit sits right. For a gesture, look at the poses too: `sit+peer:rain`.
- [ ] Nothing is cut off at the top of the screen, also with a festival hat on and when the minute turns and Clawd hops.
- [ ] A prop that travels has depth, or there is a reason why not. The digits are covered for no more than about a second.
- [ ] There are no random numbers in `pose`, `front` or `deep`. They run 20 times a second, and the picture would jitter.
- [ ] A story lasts 7–10 seconds, and starts and ends looking normal.
- [ ] It has its comment, with all four lines.
- [ ] `sim/test.sh` passes. It may say that the catalogs and the gallery are behind the code, or that a new gesture or pose is not in the lists of `sim/gestures.lua` yet. That is fine in a pull request.

Whoever merges it then runs `sim/gallery.sh`, which films everything and refreshes the catalogs and the gallery, and adds a new gesture or pose to those lists, which say by hand what goes with what. If only the text changed, `tools/build_gallery.py` is enough.

Useful commands:

```bash
sim/films.sh hello:clear lean:cloudy sit+peer:partly   # film to sim/shots/
sim/gallery.sh                         # film every GIF in the docs again and refresh the catalogs and gallery.html
tools/build_catalog.py --lint          # are the comments complete?
sim/test.sh
```

To preview on the device: `POST show {"preview":{"kind":"clear","mood":"idle","skit":"hello"}}`. A preview counts as a play.

## 8. How the director chooses

**Chance = weight × freshness.** Freshness drops to 0 when something plays, stays there for a while, then climbs back to 1. Stories, gestures, poses and hops all use this one rule.

Gestures have a director of their own, running the same code with a shorter interval, so the two never compete for a turn. The bigger a gesture, the lower its weight and the longer its `rest`.

Stories for one sky have a higher default weight, so the weather still shows. Rare ones get a very small weight and a `rest` measured in days.

It is the only rule, because each of the earlier ideas had a problem:

- **Alternating weather and general stories.** Clear skies have a single story of their own, so Clawd spent half of its story slots chasing a sunspot. Adding general stories could never change that.
- **Avoiding the last 8–12 stories.** Only 8 stories were available under clear skies then, so this would have ruled out all of them.
- **Preferring stories not yet seen today.** Rare ones would turn up every day and soon stop being special.
- **Giving each category a fixed share.** The shares need retuning whenever stories are added. With about 130 stories a day, a 5% share for Easter eggs means about 6 a day, which is not rare.

Stories and gestures also wait for the right moment:

- On every frame, the renderer tells the director whether Clawd is free. After an interruption, the next story waits for a short breather.
- A gesture first looks ahead at the weather's own idle action, and doesn't start if Clawd is about to stroll off, shake off the snow or be startled by lightning. The weather's pose says so: `busy` counts while Clawd is on its feet, `jolt` in any pose.
- A gesture may use the outfit itself: it sets a field on the pose, and the weather draws the sunglasses, the umbrella or the cape accordingly. The top of `gestures_weather.lua` and of `gestures_rough.lua` lists these fields.
- Timed stories stay out of the draw. `at` tells the director whether their moment has come. They start as soon as Clawd is free, even halfway through a round of "lost weather", and only once; if the moment passes first, they are dropped. When `at` answers `"soon"`, no other story or gesture starts, so the way is clear.
- A moment is as long as the clock shows that time. The end of the workday gets ten minutes, because the agent is often busy right then; near the end of a minute it answers `"soon"` and waits for the next one.
- A **stay** goes on for minutes, because a story of nine seconds once a day is easily missed. It has a beginning and an end, and in between Clawd keeps still, with a small part every now and then, drawn by the same rule as everything else. Its `at` gives the seconds left, so the end comes on time. After an interruption Clawd returns to it, without the beginning. It hops as the minute turns, and petting doesn't end it. No random stories or gestures play meanwhile.
- If there is not enough of the minute left, the story waits for the next one. If the weather changes in the meantime, the director draws again.
- The `lost` scene runs a loop of its own. Stories start only between two rounds of it, and only general ones play.
- Play history is kept in memory only and is lost on restart, so frequent restarts make rare stories more common.

## 9. Who does what in the code

| File | Responsible for | Not responsible for |
| --- | --- | --- |
| `director.lua`, the director | When to play and which story | How anything is drawn, or the timing inside a story |
| `kit.lua`, the kit | Timing functions, and props that more than one file of stories needs | Any action |
| `skits.lua` `skits_*.lua` `stays.lua`, the stories | Their own poses, props and timing | When their turn comes |
| `gestures.lua` `gestures_*.lua`, the random gestures | Their own changes to the pose, small props, and which parts they use | When their turn comes, what the outfit needs |
| `moves.lua`, everything else between stories | Poses, the hop at the minute, tool scenes | When they come up |
| `palette.lua`, the colours | Every colour by name, the digits' colours and the light for each sky, the dimming at night, the colours behind mist | Where a colour is used |
| `shapes.lua`, the pictures | Turning text into a picture and drawing it, the shapes of the digits, the signs for waiting, done and failed | Pictures that only one file uses, and how the digits move |
| `body.lua`, the body | What Clawd looks like in a pose, and where the parts ended up | Which pose, and what Clawd wears |
| `clock.lua`, the digits | Where they stand, how they turn over, sink, light up and carry snow | When they do |
| `weather_scenes.lua`, the weather | The sky, the outfit, what Clawd does by himself under it, and which parts the outfit needs | When something else goes first |
| `flat.lua`, the renderer | The order of a frame, who wins, whether something may play right now, and which parts are free | Choosing what plays, and how it is drawn |
| `progress.lua`, the progress | The wall, the cups, the crew, how tired it is, the scenes that depend on how long something took, and those for thinking, compacting and waiting for the background, with whose turn it is | What the agent is doing |
| `sleepy.lua`, being sleepy | Whether work got Clawd out of bed, its scenes, how sleepy it still is, and the nightcap while it is up | What the agent is doing, the sleep itself, bedtime |
| `claude.lua`, the events | Turning what the computer reports into a state and a kind of tool | How anything is drawn |

The director never draws, so it can be tested without rendering. Weeks of scheduling run in about a second.
The clock is only read four times a second, so the hop in which the digits knock Clawd over waits for them to really flip instead of counting seconds.

## 10. What comes next

Agreed but not built yet:

1. **Variation and alternative endings.** Gestures already settle their side and pace at the start. Stories should get the same, and an ending too.
2. **More gestures and clock toys**, once the latest 45 and the six new hops have been on the desk for a while: hiccups, a spin until it's dizzy, a handstand, a foot stuck in the notch of a 4, balancing on a 1.
3. **More stays**: waking up slowly until 7:10, sitting around after work until 18:15, and golden digits for all of 11:11. Once lunch and bedtime have been on the desk for a few days.
4. **Rare Easter eggs.** The hop at the minute has some; there are none among the stories yet.
5. **Traces.** Something from a story stays for a while, such as a caught sock hung on the clock, or a seed that sprouts in the morning and flowers by evening.
6. **More event actions.** There are no small gestures at work yet.

Decided against:

- **A general choreography engine.** The stories are funny because their timing is tuned by hand. Plain functions with parameters are enough.
- **A prop library up front.** Most props are used once. Extract one when a second story needs it.
- **A target number of stories.** Add small batches, live with them on the desk for a few days, then decide on the next batch.

## 11. Checking a change

- `sim/test.sh` runs these at the same time:
  - `director.lua`: selection, timing, and whether every action has its comment
  - `stories.lua`: playback and interruptions
  - `moves.lua`: poses, hops and tool scenes
  - `timed.lua`: timed stories and stays through a whole day, interruptions, and no jump when it falls asleep at 23:00 or wakes at 7:00
  - `gestures.lua`: which gestures go with which outfit and pose, and interruptions
  - `hat.lua`: on which days the Christmas hat is worn, and when it comes off
  - `festivals.lua`: the dates of the festivals up to 2051, the decorations making way, and the visitor in the sky
  - `status.lua`: session status, the wall, the cups and the crew, the scenes that take turns, how a turn ends, and that nothing touches the top edge
  - `sleepy.lua`: work at night, from waking up to lying down again, that nothing holds up an alert, and no jump on the way
  - `hours.lua`: four hours left alone, under seven skies
  - `test.lua`: everything else
  - `tools/check_names.py`: whether every name is known where it is used
  - `examples/check.sh`: whether the examples of `sim/new.sh` still work
- For a refactor that should not change the picture, film the actions with `sim/skits.lua` before and after, then compare the hashes of `film.rgb565`. The simulator gives the same output every time, so even a one-pixel difference shows up.
- On the device, check `GET state`. `doing` shows the current pose, gesture, hop and tool, `recent` lists the last 10 stories, and `stats` includes frame rate and memory use, and how far the device is tilted. Anything beyond 1 or so interrupts stories and gestures.
