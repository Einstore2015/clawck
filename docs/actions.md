# Action catalog

English | [简体中文](actions.zh-CN.md)

Every action, grouped by trigger. See [Action design](animation.md) for how they are organised and how to add one.
To see them move, open the [interactive gallery](https://einstore2015.github.io/clawck/) (or run `sim/gallery.sh` to view [gallery.html](gallery.html) locally).
The tables here and the gallery are made from the comments above the actions in `package/`, by `tools/build_gallery.py`. Change the text there, not here. The order of the rows is the one thing that is kept here.

Use a name to film an action: `sim/films.sh name:scene`, for example `sit:snow` or `tool.term:clear`.
The [HTTP API reference](api.md#previewing-scenes-post-show) explains how to preview one on the device.

## Scenes

The sky, digit colour, outfit and idle action that come with the weather. The [design document](animation.md#1-scene-what-the-weather-decides) says when each appears. The name is `stand:<scene>`.

<!-- actions: scenes -->

| Name | What happens | Scene |
| --- | --- | --- |
| `clear` | Strolls and sips a drink. | Clear |
| `partly` | Looks around. | Partly cloudy |
| `cloudy` | Looks around and waves now and then. | Overcast |
| `fog` | Looks around while fog drifts past. | Fog |
| `drizzle` | Holds an umbrella and feels for rain. | Drizzle |
| `rain` | Same as drizzle. | Rain |
| `storm` | Jumps at the lightning, curls up, peeks with one eye, then watches the clouds: was that another one? | Thunderstorm |
| `snow` | Snow piles up on its head until it shakes it off. | Snow |
| `wind` | Leans into the wind and gets a leaf in the face, until the wind lets up for a while. | Strong wind |
| `hot` | Pants with its tongue out, slowly melts, then springs back. | Heat |
| `night` | Watches the moon in its real phase, with a shooting star now and then. | Night |
| `lost` | Bumps a question-mark block; what drops is never the weather. | No forecast |

## Festival weeks

Each festival lasts a week and goes on top of any scene. The [design document](animation.md#festival-weeks) has the dates and rules.
These names are not for `sim/films.sh`; give it a date instead: `ON=10-31 sim/films.sh stand:partly`.

<!-- actions: festivals -->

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

<!-- actions: poses -->

| Name | What happens | Scenes |
| --- | --- | --- |
| `stand` | Stands and does the weather's own idle action. | All |
| `sit` | Sits on the edge of the clock, swings its legs and looks at its feet. | clear, partly, cloudy, fog, drizzle, rain, snow, night |
| `flop` | Lies on its belly, drums along with the colon and sighs now and then. | clear, partly, cloudy, fog, night |
| `belly` | Lies on its back and kicks its legs when happy. | partly, cloudy, fog, night |
| `back` | Watches the sky with its back to you and glances over its shoulder; at night it points at shooting stars. | partly, cloudy, fog, night (most often at night) |
| `huddle` | Crouches with the umbrella pulled over its head, and lifts it now and then to see if it is still raining. | drizzle, rain |
| `bundle` | Curls up with the scarf round it, arms tucked in, and follows a snowflake with its eyes. | snow |
| `blanket` | Hides under a blanket and peeks out. Whenever lightning strikes, the blanket goes over its eyes as well. | storm |
| `judge` | Sits on the clock with the best view of the storm and holds up a score for every bolt. | storm |
| `cling` | Lies flat and holds on to the clock with both hands while the gusts lift the rest of it into the air. | wind |
| `hero` | Leans on the wind in a cape, until the wind lets go for a moment and it nearly falls over. | wind |
| `pool` | Dozes in a paddling pool, looks after the rubber duck and splashes about. | hot |
| `fan` | Sits in front of a fan and goes "aaah". The fan turns away, and Clawd leans after it. | hot |
| `mood.sleeping` | Sleeps in a nightcap. | At night, when nothing is going on |

## Events: messages from your agent

These hold until the state changes. Tool scenes stay for at least a few seconds.

<!-- actions: messages -->

| Name | What happens | When |
| --- | --- | --- |
| `mood.thinking` | A thought bubble appears. | The agent is thinking, or waiting for the model. Each prompt gets the next of the three: bubble, bulb, spark |
| `mood.bulb` | A bulb flickers over its head and lights up. Clawd is delighted, until it goes out again. | The same |
| `mood.spark` | Paces up and down under the word THINK, with a twinkling star and dots that come and go. | The same; not on a festival's big day, when it wears a hat |
| `mood.compact` | Pages fly out of its head into a case. Clawd stamps it flat, zips it up, and puts the small cube that is left back into its head. | The agent is compacting its memory |
| `mood.hourglass` | Dozes off over an hourglass, wakes when it has run out, tosses it up and balances it on its head until it is empty again. | The agent is waiting for a background task; takes turns with the coffee |
| `mood.coffee` | Sips its coffee, downs the rest and gets the jitters. Only a drop is left, until a pot comes down from above and fills the mug again. | The agent is waiting for a background task; takes turns with the hourglass |
| `tool.read` | Reads a book line by line and turns the page. | Reading and searching files |
| `tool.term` | Runs on a treadmill in front of a terminal. | Running commands, and any tool not sorted elsewhere |
| `tool.web` | Surfs. | Looking things up on the web, MCP tools |
| `tool.pen` | Types on a laptop while code floats up. | Editing code, and starting sub-agents |
| `mood.waiting` | The clock sinks and Clawd comes to the front and waves. When the agent asks a question, the exclamation mark becomes a question mark. | The agent needs your approval or an answer |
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

<!-- actions: progress -->

| Name | What happens | When |
| --- | --- | --- |
| `work.wall` | A wall grows left of the clock, one brick for each step of the plan. The next one blinks, and a flag goes up at the end. | The agent has a plan |
| `work.cups` | Coffee mugs pile up right of the clock. | After 2, 5, 10, 15, 20 and 30 minutes |
| `work.tired` | Can hardly keep its eyes open, nods off and starts up again. | From 10 to 20 minutes |
| `work.band` | Has tied on a headband and is wide awake. | After 20 minutes |
| `work.crew` | Small Clawds drop in, up to three, and carry bricks if there is a wall. They float along when Clawd surfs. | One for each sub-agent |

## Events: work at night

Work gets Clawd out of bed, and it takes a while to wake up. [How it goes round](animation.md#sleepy-work-at-night). To film one over another tool: `TOOL=web sim/films.sh sleepy.work:night`.

<!-- actions: night -->

| Name | What happens | When |
| --- | --- | --- |
| `sleepy.wake` | Opens one eye, shuts it, then jumps up. The nightcap comes down over its eyes, and it pushes it up again. | Work comes after it has slept for 5 minutes or more |
| `sleepy.start` | Gives a start and looks round. | Work comes while it dozes, on its feet or sitting, or has only just gone to sleep; you answer after it fell asleep over the sign, then without a cap |
| `sleepy.back` | Opens one eye, sees a tick, and sleeps on. | The work is over before it has got up |
| `sleepy.work` | Works in its nightcap and nods off over it, then only yawns now and then, then is awake. The cap stays, until a headband takes its place after 20 minutes. | At work after any of these, or if work comes during bedtime |
| `sleepy.hush` | Is about to cheer, remembers what time it is, puts a finger to its lips and yawns. | Done at night, however long it took |
| `sleepy.doze` | Sleeps on its feet and leans further and further. Nearly falls over, looks round and whistles as if nothing had happened. | Night, for three minutes after the last work |
| `sleepy.sit` | Has sat down and sleeps on. Now a bubble grows at its nose and pops, now it checks with one eye. | For seven minutes after that |
| `sleepy.down` | Puts on the nightcap if it has lost it, yawns and lies down. | Ten minutes without work |

## Random: gestures

Every minute or two while idle. A gesture goes on top of the current pose and outfit, and comes up only if it gets along with both; [how that works](animation.md#gestures-share-the-body).
`lost` takes none; in `storm`, `wind` and `hot` they wait until the weather lets up. To film one in a certain pose: `sim/films.sh sit+yawn:rain`.

<!-- actions: gestures -->

| Name | What happens | Scenes |
| --- | --- | --- |
| `glance` | Tilts its head, looks at you and blinks. | partly, cloudy, fog, drizzle, rain, snow, storm, wind, hot, night |
| `yawn` | Yawns with a tear in its eye. | All that take gestures, except storm and wind; more often at night |
| `scratch` | Scratches its head with either hand. | clear (left hand only), partly, cloudy, fog, storm, wind, hot, night |
| `fly` | Follows a bug that circles it, lands on its head and flies off. When Clawd is on its back, the bug lands on a foot. | partly, cloudy, fog, hot, night |
| `glasses` | Lowers its sunglasses for a look at you. | clear |
| `glint` | Its sunglasses slide down, one finger pushes them back up, and a lens flashes. | clear |
| `polish` | Takes off its sunglasses, breathes on them, rubs them clean and holds them up to the sun. | clear; less often, not lying down |
| `toss` | Flips its sunglasses into the air and catches them with its face. They land crooked, so it shakes them straight. | clear; less often, not lying down |
| `flock` | Birds fly past on your side of the screen. You only see them in its lenses. | clear, in any pose |
| `stretch` | Raises both arms, stretches up and slumps back. | partly, cloudy, fog, snow, storm, wind, hot, night |
| `sneeze` | Holds it back, then sneezes. Its sunglasses slip down if it wears any. | All that take gestures; less often |
| `stomp` | Jumps on the two digits under its feet; they sink and spring back. | All that take gestures; less often, and only while standing |
| `hum` | Hums a tune with its eyes shut, and notes float up. | All that take gestures, in any pose |
| `wave` | Raises a hand and waves; with its back to you, over the shoulder. | All that take gestures, except when it lies on its back; clear and rain (left hand only) |
| `time` | Looks down at the clock, first the hours, then the minutes. Its sunglasses go up on its forehead for that. | All that take gestures, in any pose |
| `wink` | Winks, and a little star flies off. | partly, cloudy, fog, drizzle, rain, snow, storm, wind, hot, night |
| `nap` | Nods off with a bubble at its nose, until the bubble pops. | All that take gestures, except storm and wind; not with its back to you |
| `clap` | Claps its hands. | partly, cloudy, fog, snow, storm, wind, hot, night |
| `drip` | The umbrella leaks: one drop runs down its forehead, and as it looks up, the next one hits it in the eye. | drizzle, rain |
| `twirl` | Spins the umbrella, and drops fly off all round. | drizzle, rain |
| `blowout` | A gust turns the umbrella inside out. Clawd shakes it until it snaps back, and all the water in it comes down. | drizzle, rain; less often |
| `peekaboo` | Hides behind the umbrella and peeks out on one side, then on the other. | drizzle, rain; less often |
| `frog` | A frog lands on the umbrella and croaks, until Clawd tips it off. | Sitting: drizzle, rain; less often |
| `nod` | Nods twice and smiles. | All that take gestures; not lying down |
| `no` | Shakes its head with its eyes shut. | All that take gestures; not lying down |
| `shrug` | Lifts both hands: no idea. | partly, cloudy, fog, snow, storm, wind, hot, night; less often |
| `jelly` | Pokes its belly and wobbles all over like jelly, then pokes it harder. | All that take gestures; less often, not lying down |
| `flake` | Catches a big snowflake, and it melts before Clawd has had a good look. | snow |
| `rub` | Rubs its cold hands, breathes on them and rubs again. | snow |
| `shock` | Reaches down to the clock, gets an electric shock, and shakes its hand. | storm; less often |
| `shake` | Shakes itself dry like a dog and is pleased, until a fat drop lands on its head. | storm; less often |
| `shadow` | Lights a torch under the blanket and plays with shadows: a rabbit, then a bird. | Under the blanket: storm; less often |
| `boo` | Rises up as a ghost under the blanket. It is only Clawd. | Under the blanket: storm; less often |
| `scoot` | The blanket tiptoes off, stops for a look, and runs back. | Under the blanket: storm; less often |
| `weed` | A tumbleweed comes rolling along the clock, and Clawd jumps over it. | wind; less often, and only while standing |
| `leaf` | A leaf lands on its head. Clawd looks up and blows, then blows harder, and off it goes. | wind, in any pose |
| `grit` | Gets something in its eye, rubs it, and blinks until it is out. | wind |
| `slip` | One hand comes off the clock. Clawd swings about by the other and just gets hold again. | Holding on: wind; less often |
| `whee` | Finds out that being blown about is fun. | Holding on: wind; less often |
| `bird` | A small bird struggles against the wind and rests on its head, until the next gust takes it away. | Holding on: wind |
| `victory` | Raises a fist to the sky, with a star on top of it. | In the cape: wind |
| `soar` | Really flies, as far as the next digit. Then the wind blows it back. | In the cape: wind; less often |
| `tangled` | The wind turns and blows the cape over its face. | In the cape: wind; less often |
| `wipe` | Wipes its brow and flicks the sweat away. | hot |
| `tiptoe` | The clock burns its feet, so it hops from one to the other, faster and faster. | hot; less often, and only while standing |
| `spout` | Goes under, blows bubbles, and comes up with a fountain on its head. | In the pool: hot; less often |
| `poke` | Pushes the upper dot of the colon down onto the lower one. It jumps back up, and Clawd is startled, then amused. | On its belly: clear, partly, cloudy, fog, night |
| `inch` | Crawls to the edge like a caterpillar, looks down into the gap, and backs off in a hurry. | On its belly: clear, partly, cloudy, fog, night |
| `drum` | Plays a drum roll on the digits, pauses, and hits the last one with both hands. | On its belly: partly, cloudy, fog, night; less often |
| `cycle` | Rides a bicycle in the air, faster and faster, until it is out of breath. | On its back: partly, cloudy, fog, night |
| `turtle` | Wants to turn over, gets as far as its side and falls back, on one side and then the other. | On its back: partly, cloudy, fog, night; less often |
| `caught` | Looks round on the sly, finds you watching, and turns back at once, whistling. | With its back to you: partly, cloudy, fog, night |
| `wiggle` | Wiggles its bottom and thinks nobody can see. | With its back to you: partly, cloudy, fog, night; less often |

## Random: stories for one sky

Drawn only in the matching scene.

<!-- actions: sky -->

| Name | What happens | Scene |
| --- | --- | --- |
| `sunspot` | Naps in a patch of sun; it moves away, so Clawd gets up and follows. | clear |
| `lens` | Takes off its sunglasses to use them as a burning glass and turns the digits golden, until the spot reaches its own foot. | clear |
| `bubble` | Blows a soap bubble and waves at the upside-down reflection in it. When Clawd stops, the reflection goes on waving. | clear |
| `plane` | Throws a paper plane. It sweeps past the glass, goes round behind the digits and the cloud, and hits Clawd from behind. | partly, cloudy |
| `doze` | Nods off standing up, nearly falls off the clock, then acts as if nothing happened. | cloudy |
| `torch` | Finds a bug with its flashlight, and the bug shines one back. | fog |
| `catch` | Catches a raindrop in its mouth, and the next one in the eye. | drizzle |
| `boat` | Boards a paper boat that goes soggy and sinks. | rain |
| `tap` | Finds a tap under the cloud, turns the rain off and is proud of its rainbow, until the tap blows off and soaks it. | drizzle, rain |
| `zap` | Lightning blackens a digit and Clawd wipes it clean. | storm |
| `static` | Is struck by lightning and lights up every digit it steps on, until it touches the colon and is left black with soot. | storm |
| `snowman` | Gives a snowman a hat, and the wind blows it onto Clawd's own head. | snow |
| `snowball` | Has a snowball fight with somebody behind the digits. Each ball that comes back is larger, and the last one buries it up to the eyes. | snow |
| `kite` | Flies a kite, gets lifted by it, and drops when the string snaps; the kite is blown far away. | wind |
| `flag` | A gust sweeps it off its feet and it flies from a digit like a flag. The wind drops, and so does Clawd; then it blows from the other side. | wind |
| `lolly` | One bite and the ice lolly drops and melts. Clawd wilts too. | hot |
| `egg` | Fries two eggs on the clock, tosses them, and they land on its eyes. After some thought, it has a lick. | hot |
| `firefly` | Can't catch a firefly, which hides behind the digits and comes right up to the glass; once Clawd gives up, the firefly lands on its head. | night |
| `breath` | Clings to the glass and breathes on it until its face is a blur, wipes one eye free, finds you looking, and slides down in embarrassment. The mist takes a moment to clear. | partly, cloudy, fog, drizzle, rain, night; more often in snow |

## Random: general stories

Can be drawn in any scene. The weather outfit comes off.

<!-- actions: any -->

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

<!-- actions: minute -->

| Name | What happens | How often |
| --- | --- | --- |
| `hop` | Hops while the digits flip. | Usually |
| `spin` | Spins in the air and lands with a smile. | A few times an hour; clear, partly, cloudy, fog, night, lost |
| `late` | Is busy humming and forgets, gets knocked into the air, is dizzy, then cross. | A few times a day; clear, partly, cloudy, fog, night |
| `flip` | Turns a somersault over the digits, lands on its feet and takes a bow. | About once an hour; clear, partly, cloudy, fog, night |
| `stumble` | Comes down too close to the edge, flails its arms, and just makes it back. | A few times a day; clear, partly, cloudy, fog, night |
| `lazy` | Can't be bothered to hop, or even to get up. Sinks along with the old digits, gets a push from the new ones, and opens one eye. | A few times a day; clear, partly, cloudy, fog, drizzle, rain, snow, night |
| `float` | Weighs next to nothing by moonlight: rises slowly, hangs in the air and drifts down again. | Now and then; night |
| `splash` | Lands right in a puddle, and jumps in once more because it was fun. | About twice an hour; drizzle, rain |
| `skid` | Lands on ice, runs on the spot, and ends up sitting down. | About twice an hour; snow |

## Clock: certain times of day

Clawd acts these out by the clock, under any sky and without the outfit. Each plays once, or not at all if the agent is busy until the time has passed. The end of the workday waits up to ten minutes. Lunch and bedtime go on for a while, see [below](#clock-settling-in).

<!-- actions: timed -->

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

What goes on during lunch and bedtime. One of these comes up every 10 to 25 seconds, by chance. If the agent or you interrupt, Clawd returns to it afterwards.

<!-- actions: stays -->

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

<!-- actions: touch -->

| Name | What happens | How |
| --- | --- | --- |
| `pet` | Bounces happily, with hearts. | Press Up or Down |
| `tilt` | Leans and slides downhill, then walks back once level. | Tilt the device |
