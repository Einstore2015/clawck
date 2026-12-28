# Action catalog

English | [简体中文](actions.zh-CN.md)

Every action, grouped by trigger. See [Action design](animation.md) for how they are organised and how to add one.
To see them move, open the [gallery](gallery.html) in a browser. It is made from this list.

Use a name to film an action: `sim/films.sh name:scene`, for example `sit:snow` or `tool.term:clear`.
The [README](../README.md#http-api) explains how to preview one on the device.

## Scenes

The sky, digit colour, outfit and idle action that come with the weather. The [design document](animation.md#1-scene-what-the-weather-decides) says when each appears. The name is `stand:<scene>`.

| Name | What happens | Scene |
| --- | --- | --- |
| `clear` | Strolls and sips a drink. | Clear |
| `partly` | Looks around. | Partly cloudy |
| `cloudy` | Looks around and waves now and then. | Overcast |
| `fog` | Looks around while fog drifts past. | Fog |
| `drizzle` | Holds an umbrella and feels for rain. | Drizzle |
| `rain` | Same as drizzle. | Rain |
| `storm` | Jumps at the lightning, curls up, then peeks with one eye. | Thunderstorm |
| `snow` | Snow piles up on its head until it shakes it off. | Snow |
| `wind` | Leans into the wind and gets a leaf in the face. | Strong wind |
| `hot` | Slowly melts, then springs back. | Heat |
| `night` | Watches the moon in its real phase, with a shooting star now and then. | Night |
| `lost` | Bumps a question-mark block; what drops is never the weather. | No forecast |

## Festival weeks

Each festival lasts a week and goes on top of any scene. The [design document](animation.md#festival-weeks) has the dates and rules.
These names are not for `sim/films.sh`; give it a date instead: `ON=10-31 sim/films.sh stand:partly`.

| Name | What happens | When |
| --- | --- | --- |
| `spring` | Lanterns hang on both sides of the clock, and fireworks go off in the sky. | Lunar New Year, from the eve to the 6th day of the new year |
| `valentine` | A rose, a box of chocolates and hearts floating up. On the day, a headband with hearts on springs. | Valentine's Day, February 8–14 |
| `easter` | An egg wobbles until a chick looks out, and a rabbit peeks over the clock. On the day, rabbit ears. | Easter, the six days before and Easter Sunday |
| `koinobori` | Carp streamers flutter in the wind, and one that got away swims across the sky. On the day, a paper helmet. | Children's Day, April 29 – May 5, as in Japan |
| `midautumn` | The jade rabbit pounds its mortar next to a mooncake while a big full moon rises. On the day, rabbit ears. | Mid-Autumn, the six days before and the day itself |
| `coder` | An old computer types away, the coffee steams, and noughts and ones rain down. On the day, headphones. | Programmers' Day, October 18–24, because of 1024 |
| `halloween` | A jack-o'-lantern glows, and a little ghost comes up from behind the clock. On the day, a witch's hat. | Halloween, October 25–31 |
| `christmas` | A tree and presents, and Santa's sleigh flies past. A Santa hat on the 24th and 25th. | Christmas, December 20–26 |
| `birthday` | A cake with candles, and balloons floating up. On the day, a party hat. | Your birthday, the six days before and the day itself |

## Idle: poses and sleep

What Clawd looks like when nothing is going on. Poses change every few minutes and go on top of the scene, so the outfit stays.

| Name | What happens | Scenes |
| --- | --- | --- |
| `stand` | Stands and does the weather's own idle action. | All |
| `sit` | Sits on the edge of the clock, swings its legs and looks at its feet. | clear, partly, cloudy, fog, drizzle, rain, snow, night |
| `flop` | Lies on its belly, drums along with the colon and sighs now and then. | clear, partly, cloudy, fog, night |
| `belly` | Lies on its back and kicks its legs when happy. | partly, cloudy, fog, night |
| `back` | Watches the sky with its back to you and glances over its shoulder; at night it points at shooting stars. | partly, cloudy, fog, night (most often at night) |
| `mood.sleeping` | Sleeps in a nightcap. | At night, when nothing is going on |

## Events: messages from Claude Code

These hold until the state changes. Tool scenes stay for at least a few seconds.

| Name | What happens | When |
| --- | --- | --- |
| `mood.thinking` | A thought bubble appears. | Claude is thinking, or waiting for the model. Each prompt gets the next of the three: bubble, bulb, spark |
| `mood.bulb` | A bulb flickers over its head and lights up. Clawd is delighted, until it goes out again. | The same |
| `mood.spark` | Paces up and down under the word THINK, with a twinkling star and dots that come and go. | The same; not on a festival's big day, when it wears a hat |
| `mood.compact` | Pages fly out of its head into a case. Clawd stamps it flat, zips it up, and puts the small cube that is left back into its head. | Claude is compacting its memory |
| `mood.hourglass` | Dozes off over an hourglass, wakes when it has run out, tosses it up and balances it on its head until it is empty again. | Claude is waiting for a background task; takes turns with the coffee |
| `mood.coffee` | Sips its coffee, downs the rest and gets the jitters. Only a drop is left, until a pot comes down from above and fills the mug again. | Claude is waiting for a background task; takes turns with the hourglass |
| `tool.read` | Reads a book line by line and turns the page. | Reading and searching files |
| `tool.term` | Runs on a treadmill in front of a terminal. | Running commands, and any tool not sorted elsewhere |
| `tool.web` | Surfs. | Looking things up on the web, MCP tools |
| `tool.pen` | Types on a laptop while code floats up. | Editing code, and starting sub-agents |
| `mood.waiting` | The clock sinks and Clawd comes to the front and waves. When Claude asks a question, the exclamation mark becomes a question mark. | Claude needs your approval or an answer |
| `mood.knock` | Comes right up to the glass, knocks on it twice, looks whether you heard, and knocks again. | The same; takes turns with waving |
| `mood.watch` | Sits down and keeps an eye on its pocket watch, waving now and then. | Still waiting after 1 minute |
| `mood.asleep` | Has nodded off, but holds up the sign. It droops, and Clawd pulls it up again. | Still waiting after 5 minutes |
| `mood.nod` | Nods twice and smiles. The clock stays where it is. | Done in under a minute |
| `mood.done` | Jumps with its arms up under falling confetti. | Done in 1 to 20 minutes, or nobody knows how long it took |
| `mood.beat` | Jumps for joy until its legs give way, next to all the cups. | Done after 20 minutes or more |
| `mood.cancelled` | Shrugs, shuts the laptop and walks off with it. | You stopped the turn |
| `mood.error` | Lies flat with crossed-out eyes. | Error |

## Events: how the work is going

These come on top of the thinking and tool scenes, all of them at once if need be.

| Name | What happens | When |
| --- | --- | --- |
| `work.wall` | A wall grows left of the clock, one brick for each step of the plan. The next one blinks, and a flag goes up at the end. | Claude has a plan |
| `work.cups` | Coffee mugs pile up right of the clock. | After 2, 5, 10, 15, 20 and 30 minutes |
| `work.tired` | Can hardly keep its eyes open, nods off and starts up again. | From 10 to 20 minutes |
| `work.band` | Has tied on a headband and is wide awake. | After 20 minutes |
| `work.crew` | Small Clawds drop in, up to three, and carry bricks if there is a wall. They float along when Clawd surfs. | One for each sub-agent |

## Random: gestures

Every minute or two while idle. A gesture goes on top of the current pose and outfit, and comes up only if it gets along with both; [how that works](animation.md#gestures-share-the-body).
`storm`, `wind`, `hot` and `lost` take none. To film one in a certain pose: `sim/films.sh sit+yawn:rain`.

| Name | What happens | Scenes |
| --- | --- | --- |
| `glance` | Tilts its head, looks at you and blinks. | partly, cloudy, fog, drizzle, rain, snow, night |
| `yawn` | Yawns with a tear in its eye. | All that take gestures; more often at night |
| `scratch` | Scratches its head with either hand. | clear (left hand only), partly, cloudy, fog, night |
| `fly` | Follows a bug that circles it, lands on its head and flies off. When Clawd is on its back, the bug lands on a foot. | partly, cloudy, fog, night |
| `glasses` | Lowers its sunglasses for a look at you. | clear |
| `stretch` | Raises both arms, stretches up and slumps back. | partly, cloudy, fog, snow, night |
| `sneeze` | Holds it back, then sneezes. Its sunglasses slip down if it wears any. | All that take gestures; less often |
| `stomp` | Jumps on the two digits under its feet; they sink and spring back. | All that take gestures; less often, and only while standing |

## Random: stories for one sky

Drawn only in the matching scene.

| Name | What happens | Scene |
| --- | --- | --- |
| `sunspot` | Naps in a patch of sun; it moves away, so Clawd gets up and follows. | clear |
| `plane` | Throws a paper plane. It sweeps past the glass, goes round behind the digits and the cloud, and hits Clawd from behind. | partly, cloudy |
| `doze` | Nods off standing up, nearly falls off the clock, then acts as if nothing happened. | cloudy |
| `torch` | Finds a bug with its flashlight, and the bug shines one back. | fog |
| `catch` | Catches a raindrop in its mouth, and the next one in the eye. | drizzle |
| `boat` | Boards a paper boat that goes soggy and sinks. | rain |
| `zap` | Lightning blackens a digit and Clawd wipes it clean. | storm |
| `snowman` | Gives a snowman a hat, and the wind blows it onto Clawd's own head. | snow |
| `kite` | Flies a kite, gets lifted by it, and drops when the string snaps; the kite is blown far away. | wind |
| `lolly` | One bite and the ice lolly drops and melts. Clawd wilts too. | hot |
| `firefly` | Can't catch a firefly, which hides behind the digits and comes right up to the glass; once Clawd gives up, the firefly lands on its head. | night |
| `breath` | Clings to the glass and breathes on it until its face is a blur, wipes one eye free, finds you looking, and slides down in embarrassment. The mist takes a moment to clear. | partly, cloudy, fog, drizzle, rain, night; more often in snow |

## Random: general stories

Can be drawn in any scene. The weather outfit comes off.

| Name | What happens | Scene |
| --- | --- | --- |
| `vacuum` | Takes a ride on a robot vacuum, bumps into something, hops off and waves goodbye. | All |
| `cookie` | Fights a bug over a cookie until it snaps, and each gets half. | All |
| `flower` | Waters a flower until it blooms, sniffs it, and sneezes off all the petals. | All |
| `gum` | Blows a gum bubble big enough to lift it, until it pops all over its face. | All |
| `peek` | Hides behind the clock, peeks out on both sides, then jumps out. | All |
| `box` | Gets covered by a cardboard box and sneaks around under it. | All |
| `dance` | Puts on headphones, dances, and strikes a pose. | All |
| `ball` | Borrows half of the colon as a ball, heads it a few times and kicks it out of sight until it drops back into place. | All |
| `peephole` | Hides behind the clock and looks at you through the holes in the digits. | All, if the time has a 0, 6, 8 or 9 |
| `magic` | Makes itself vanish under a black cloth, but its feet stick out. It pulls them up, the cloth drops, and nobody is there, until it looks in from outside the picture. | All; seldom |
| `mime` | Walks into a wall that nobody can see, feels its way along the glass like a mime, leans on it, and falls over where it ends. Look closely at what lights up when it hits the wall. | All |

## Clock: the hop at the minute

Clawd is standing on the digits when they flip. One kind is drawn each time.

| Name | What happens | How often |
| --- | --- | --- |
| `hop` | Hops while the digits flip. | Usually |
| `spin` | Spins in the air and lands with a smile. | A few times an hour; clear, partly, cloudy, fog, night, lost |
| `late` | Is busy humming and forgets, gets knocked into the air, is dizzy, then cross. | A few times a day; clear, partly, cloudy, fog, night |

## Clock: certain times of day

Clawd acts these out by the clock, under any sky and without the outfit. Each plays once, or not at all if Claude is busy until the time has passed. The end of the workday waits up to ten minutes. Lunch and bedtime go on for a while, see [below](#clock-settling-in).

| Name | What happens | When |
| --- | --- | --- |
| `wakeup` | Opens one eye, shuts it again, then gets up after all: off with the nightcap, a long stretch and two hops. | 7:00, if it was asleep |
| `chime` | Taps the hour with a mallet. The digits give a little and notes float up. | On the hour, 8:00 to 22:00, except for lunch and the end of the workday |
| `twin` | Counts the digits with a nod for each, finds all four the same, and hops back over them in delight. | 11:11 and 22:22 |
| `platform` | A sign comes down: 9¾. Clawd shuts its eyes, runs at the invisible wall with a luggage trolley, goes straight through, and comes back in on the other side. | 9:45 and 21:45, a quarter to ten: 9¾ o'clock |
| `lunch` | Sits down with three rice balls and has a leisurely lunch. | 12:00 to 12:20 |
| `offwork` | Hits Enter, slams the laptop shut and throws it over its shoulder, then hops and whistles. | 18:00 to 18:10, Monday to Friday |
| `bedtime` | Yawns, tosses its nightcap up and catches it on its head, then sits there getting sleepier. | 22:50 to 23:00 |

## Clock: settling in

What goes on during lunch and bedtime. One of these comes up every 10 to 25 seconds, by chance. If Claude or you interrupt, Clawd returns to it afterwards.

| Name | What happens | How often |
| --- | --- | --- |
| `lunch.bite` | Takes a bite and chews. | 6 times, spread over the lunch |
| `lunch.gulp` | Stuffs the rest into its cheeks and takes the next rice ball from the plate. | Twice |
| `lunch.tea` | Takes a sip of hot tea and sighs. | Now and then |
| `lunch.offer` | Holds the rice ball out to you, thinks again, and hugs it. | Less often |
| `lunch.daze` | Stares into space until a grain of rice drops. | Now and then |
| `lunch.last` | Finishes everything, then finds one last grain on its cheek. | 12:19:46 |
| `bedtime.yawn` | Yawns. | Now and then |
| `bedtime.nod` | Nods off, nearly tips over, and wakes with a start. | More often |
| `bedtime.slip` | The nightcap slides over its eyes, and it pushes it back up. | Less often |
| `bedtime.sheep` | Counts sheep. The third one does it. | Less often |
| `bedtime.last` | Yawns once more and falls asleep, just in time for 23:00. | 22:59:48 |

## Touch

These go on top of whatever Clawd is doing and interrupt a story.

| Name | What happens | How |
| --- | --- | --- |
| `pet` | Bounces happily, with hearts. | Press Up or Down on the home page |
| `tilt` | Leans and slides downhill, then walks back once level. | Tilt the device |
