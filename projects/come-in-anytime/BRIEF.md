# BRIEF: "Come In Anytime" (Roblox, ~2:40 vertical Short, GreenBroRants style)
Write ONE Luau ModuleScript per part: `projects/come-in-anytime/partN/Part.lua`. Do NOT use Roblox Studio.
Read this brief, `Timeline.lua` (lines, ~1.2 s BEATS with the words spoken in each, events) and `script.txt`.

## The style we copy (measured on GreenBroRants)
- **A NEW SHOT ON EVERY BEAT.** Beats are already cut for you in `T.beats` (about 1.2 s each, split on phrases). Give every beat its own camera, and never repeat the same framing twice in a row.
- **Framing:**
  - The subject is dead centre and FACING THE LENS: front or 3/4 (angle −35..35). Use a back or profile only when the story needs it, e.g. walking away into the trees.
  - Mostly medium (knees/waist up) and close.
  - Eye level or slightly low. A slow push (default) or static.
- **Show what the words say.** When a beat mentions a thing or a number, show that thing in an `insert` shot: the sign, the clock 7:42, the water tower names, the flashlights, the bike wheel, the footprints, the dog, the photo.
- **Wide shots:** use them to establish a place (`wide`/`full`), often with a crowd of extras.
- **Big acting:** use the `K.anim(...)` gestures (wave, point, cheer, laugh) and strong `K.face(...)` expressions on most character beats.

## Module format
```lua
return {
  [12] = {                      -- script line number
    clock = 17.4,               -- optional ClockTime at this line's first beat (sun height). 16.8 (golden) .. 17.95; 18.05 = dusk
    setup = function(K, S) ... end,   -- at the line's start: K.clearFX(), K.only(...), K.place(...), props
    run = function(K, S) ... end,     -- timed actions: S.at(rel, fn), S.waitUntil(rel), S.ev(id), S.say0/S.say1
    beats = {                   -- one camera per beat of this line, in order (k = 1, 2, 3...). Extra beats repeat the last list cyclically.
      {frame = "close", actor = "Juno", angle = 15},
      {frame = "insert", at = Vector3.new(-56, 5, -30), from = Vector3.new(1, 0, 0), dist = 1.2},
      {frame = "medium", actors = {"Sam", "Juno"}, side = Vector3.new(1, 0, 0)},
    },
  },
}
```
- **Each line's own beats:** look in Timeline.lua (`T.beats`, entries with that `line`) to see how many beats it has, their times and their words. Then write that many cameras.
- **S fields** are relative to the LINE start: `S.dur`, `S.say0`, `S.say1`, `S.ev(id)`, `S.at`, `S.waitUntil`, `S.now`. For an action on a specific beat, use the beat's `start` minus the line's `start` (both in Timeline.lua).

## Camera (Framer v2: automatic, vertical-first). ALWAYS use these presets for people
Every beat gets ONE camera entry. Most of the time you only write `frame` + `actor`, and the camera chooses the angle,
the move and the exact position from the story beat. Add the optional fields **sparingly and with a reason**.

- **`frame` = shot size**, set by distance from the vertical FOV: `distance = (subjectHeight / frac) / (2 * tan(FOV / 2))`.

  | size | subject fills | FOV | default move |
  |---|---|---|---|
  | `close` | head to knees (72% of frame height) | 55 | push_in |
  | `medium` | full body, a little room (57%) | 58 | static |
  | `full` | full body + surroundings (44%) | 60 | static |
  | `wide` | the place, actor small (23%) | 65 | pull_out |
  | `insert` | an object / sign / clue (55%, text readable) | 50 | push_in |

  - `extreme` is an alias of `close`: a face never exceeds ~16% of the frame.
  - Walkers and groups of 3+ are auto-widened to `full`.
- **Who:** `actor = "Juno"`, or `actors = {"A","B"}` (two-shot, fitted to the narrow 9:16 width; keep them ~4 studs apart).
  - Inserts: `focus = "SignName"` (preferred: frames the object's real size and faces its text), or the legacy `at = Vector3` + `from` + `span`.
- **Composition is automatic:**
  - The subject is centred in the 9:16 strip with 13% headroom, so it is also clean in the 16:9 crop.
  - The camera never goes underground, and never comes closer than ~2 studs to a face.
- **Occlusion is automatic:**
  - Visibility is checked at the start, middle and end of the move.
  - If blocked, the camera rotates in 15-degree steps, then shortens the move, then goes one size wider. The angle is locked for the whole shot.

### Optional fields (leave them out unless the beat needs it)
- **`angle`** = `"eye_level"` | `"three_quarter"` | `"low"` | `"high"` | `"ots"` | `"dutch"`.
  - **When blank,** it is chosen from the beat:
    - hook = eye_level or low;
    - dialogue = three_quarter or ots;
    - clue = high;
    - scare = high on Sam, low on a threat;
    - twist = dutch;
    - ending = eye_level;
    - otherwise three_quarter and eye_level alternate.
  - `low`: threats, the grumpy adult, hero moments.
  - `high`: Sam scared or small.
  - `ots`: only when two characters FACE each other 3-8 studs apart. The listener's shoulder frames the edge (soft focus).
  - `dutch`: twist/panic only, max 3 per video (extra ones become `low`).
  - The 180-degree rule is automatic per character pair. Never 4 identical angle+size shots in a row (auto-varied).
  - A number (legacy) = a yaw offset in degrees; its sign picks the side.
- **`move`** = `"static"` (1.5% drift) | `"push_in"` (4-8%, reveals) | `"pull_out"` (endings, establishing) | `"track"` (walkers) | `"orbit"` (≤15 degrees, tension) | `"snap_zoom"` (a fast punch-in on the boom/stinger word) | `"hold"` (dead still: the stillness before a scare).
  - **When blank:**
    - a scare beat holds still, then snap-zooms exactly on its boom/stinger;
    - the hook and clues push in;
    - the ending pulls out;
    - dialogue is static;
    - walkers are tracked.
  - Speed is capped (6 studs/s), so nothing whips.
- **`move_strength`**: override the amount (push 0.04-0.08, orbit degrees ≤ 15, snap 0.06-0.18).
- **`focus`**: the character or object name the shot is about.
- **Line-level `beat = "twist"`** (or hook, dialogue, clue, plan, scare, ending): tell the camera what the line IS when it can't guess. Use it for the twist line(s).
- **Also:**
  - `handheld = true` (subtle sway, tense scenes only);
  - `fov` (35-45 only for a dramatic compression shot);
  - `dist` (multiplier);
  - `polaroid = true`.
- **Hand-made keyframes `{ {u, pos, look, fov}, ... }`:** ONLY for establishing crane shots over the town or a moving vehicle. Never for people.


## Lighting (the lighter GreenBroRants look: measured 92-118 average brightness, 0-8% dark frames)
- **Per line, `look = "day" | "golden" | "sunset" | "dusk" | "night"`** sets the whole lighting preset; `clock` then fine-tunes the sun.
- This story lives at the moment the streetlights come on, so it has more dusk than usual. Keep it BRIGHT anyway:
  - **day/golden:** lines 6-18 (summer days with Juno), 24-27, 29, 46 (morning).
  - **sunset:** 2, 3, 5, 19, 30, 31, 47-50 (the bell rings at sunset; the epilogue is warm, not scary).
  - **dusk:** 4, 20-22, 32-33, 38-45.
  - **night:** ONLY line 1 (beat 1.1, the hook) and lines 23 (first beat), 34-37 (the reveal in the kitchen; the kitchen is lamp-lit so faces stay bright).
  - The kitchen is an interior with its own warm lamp: any look works there. Set its window colour per line: `workspace.Set.Kitchen.WindowPane.Color` = day `Color3.fromRGB(150,200,240)`, sunset `(240,150,90)`, dusk/night `(25,35,80)`.
- `K.lights(true)` from sunset on (lamps + porch bulbs). Juno's yellow house has NO lights (already disabled; never turn them on).

## Story (read script.txt for every word)
- **The rule:** when the streetlights come on, every house rings the BELL by its door (time to come in), the doors lock, and voices start calling from the PARK at the end of Birch Street: perfect copies of moms. Never answer.
- **Sam** (narrator, 9, orange beanie, teal hoodie). His mom works nights, so HE rings their bell (line 5).
- **Juno** ("the girl in the yellow house across the street"): pale, black hair, denim jacket, white tee; always holds a RED APPLE she never bites (`K.hold("Juno", "Apple")` on her lines 7-29, 44; NOT in 34-37 — there she has the bitten apple, see below). She sits on Sam's fence the first day (line 7). Their ritual: "Race you home?" / "Last one's it." — they race from the bus stop to Sam's door; she lets him win.
  - Clues: she can copy any voice (13; she yells "Sam, bedtime!" from behind a hedge — show her cupping her mouth), never bites the apple (25), her porch light never comes on and nobody ever calls her in (26).
  - Line 14-16: Sam on his steps tells her "Come in anytime." She goes quiet (face neutral→stare for one beat) then smiles.
  - **Twist rule:** Juno must look like a normal, sweet kid until line 34. From line 34 on she is STILL: `stare` face, no gestures, at most a slow head turn. Lines 39-40 she is `sad` (the lonely kid), 43 `cry`, 44 `smile` (a soft goodbye).
- **Leo Okafor** (green tee, black curly hair) lives two doors down (House3). Line 17-18: he warns Sam, points at the For Sale sign across the street.
- **Leo taken (19-23):** dusk, the bells ring, a voice from the park: "Leo, honey, I fell." His real mom (**Okafor**: orange sweater, red hair) is right there in their KITCHEN (use the kitchen set, line 21: she grabs for him, he pulls free). Line 22: Leo RUNS south down Birch Street toward the dark park. Line 23: morning (first beat night is fine), Leo's BIKE upside down on top of the SLIDE, the wheel spinning.
- **Mom** (ponytail, cream sweater): line 27-28 stirring soup at the stove (kitchen, day), 30 leaving for work at the door (sunset, waves/points at the bell).
- **Friday night (31-45):** Sam rings the bell (porch, sunset), goes in, locks the door (kitchen set, insert on `Thumb`). Mom's voice calls from the park (32-33): Sam pressed against the door, `scared`, hands... (no ear pose: just scared face, high angle). 34: silence, then the BITE: cut to Juno at the kitchen table in ChairE, holding the bitten apple. 35 insert on the door Lock (still locked). 36-37 Juno speaks in Mom's voice (K.talk on Juno), twist (`beat = "twist"`, dutch allowed here, max 3 in the video).
- **The ending (38-50):** 38 Juno looks at the window (park); 39-40 sad; 41 Sam opens the FRONT DOOR (kitchen door: rotate `workspace.Set.Kitchen.FrontDoor` open ~80° about its hinge edge at z = -302 over 0.8 s; the porch outside is a dark navy pane); 42 on Sam's REAL porch (Birch Street, dusk): Sam rings SamBell and yells (cheer/point toward the park); 43 Juno drops the apple (`K.drop`, then `K.prop("AppleBitten", ...)` on the floor) and cries; 44 she whispers "Race you home?" (smile); 45 she is gone (`K.offstage("Juno")` mid-line, at the word "gone"); insert on the bitten apple on the floor. 46 morning: Leo walks out of the park toward his mom, who hugs/cheers. 47-50 epilogue at sunset: bells ringing on porches, Sam ringing his bell one extra time, then the YELLOW HOUSE across the street (wide, For Sale sign), and on the last line a small figure (Juno) in its dark doorway, waving once. Final shot: Sam smiling softly on his porch, pull_out.

## THE HOOK (the first 2 seconds decide everything)
- **Beat 1.1 = the scariest image:** NIGHT, the park: Leo's red bike upside down on TOP of the yellow slide, a wheel spinning (see "Bike + wheel" below). Camera: `insert` on the bike, low, push_in. A pale hand on a swing chain (`K.prop("PaleHand", ...)` against a swing chain, sliding down/out of frame at ~1.0 s, event `hand_slip`).
- Then the rest of line 1 cuts to Birch Street at dusk: Sam at his door looking toward the park, the streetlights on.

## K (Kit) API (server)
- **Cast for THIS video:** `Sam`, `Juno`, `Leo`, `Okafor` (Mrs. Okafor), `Mom`, extras `Kid1`..`Kid6`, `Hale`, `Dad`, `Ava` (neighbours ringing bells on porches / kids at the bus stop). Everyone else (Milo, NeighborKid, June, Pell, Tall, Wren, Brody, Dunn) stays offstage (K.only does that).
  - Functions: `K.place(name, pos, lookAtPoint)`, `K.only(...)` (everyone else offstage, under the map), `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, to, speed)` (call via task.spawn; run speed ≈ 14), `K.anim(name, idle|walk|run|wave|point|cheer|laugh|sit)`.
  - `K.sit(name, seatPos, lookAt)`: seated pose, anchored. A later `K.place` frees the actor.
  - **NEW:** `K.ring(bellName, seconds)` swings a porch bell (`"SamBell"`, `"OkaforBell"`, `"NeighborBell"`). `K.hold(actor, propName)` welds a prop into the actor's right hand (`"Apple"`, `"AppleBitten"`); `K.drop(actor)` removes it. `K.clearFX()` also removes held props, so call K.hold AFTER K.clearFX in setup.
- **Faces and talking:** `K.face(name, neutral|smile|laugh|scared|sad|cry|worried|stare|suspicious, blendSec)`, `K.talk(name, seconds)` (mouth flap). Call K.talk on every quoted line, for the seconds of the quote:
  - Juno: 8, 11, 15, 36 (in Mom's voice), 39, 40, 44, 49 (offscreen voice: no talk), 13/16 cupping mouth (point anim);
  - Sam: 9, 12, 14, 16, 38, 42, 45 ("Last one's it"), 50;
  - Leo: 18, 22; Mom: 28, 30; the park voices (20, 32) are offscreen: nobody talks.
- **Props** `K.prop(name, cframe)` (clones into FX, anchored): `"Apple"`, `"AppleBitten"` (the bite faces the prop's −Z: orient with CFrame.lookAt(pos, cameraSide)), `"SoupPot"` (put it on the stove hob at (170.5, 4.15, -305)), `"PaleHand"` (fingers point to its −Z), `"Chair"`, `"Flashlight"`, `"Sneaker"`. `K.sign(text, cf, size, opts)` for readable boards if needed.
- **Bike + wheel (hook, line 23):** the bike's wheels are baked into its mesh and cannot spin. `workspace.Set.Bike` sits on the grass at its original pivot (−38, 2.48, −95): store `local BIKE0 = workspace.Set.Bike:GetPivot()` at module load and restore it in every park line except 1 and 23. In 1 and 23 put it upside down on the slide top: `workspace.Set.Bike:PivotTo(CFrame.new(-14, 13.2, -73.5) * CFrame.Angles(0, 0, math.rad(180)))`, and add the spinning prop `K.prop("Wheel", cf)` (a 3.6-stud red bike wheel, axle along its local X) right beside the bike at (−12.2, 13.6, −73.5) and spin it every frame in run: `local w = K.prop("Wheel", base); local c; c = game:GetService("RunService").Heartbeat:Connect(function(dt) if not w.Parent then c:Disconnect() return end; w:PivotTo(w:GetPivot() * CFrame.Angles(dt * 9, 0, 0)) end)`. The INSERT on the spinning wheel is the hook image: `{frame="insert", at=Vector3.new(-12.2, 13.6, -73.5), from=Vector3.new(1, 0.15, 0.3), span=4}`.
- **The slide:** yellow, its top platform ≈ (−14, 11.7, −72), the chute runs south down to ≈ (−14, 1, −92); blue steps at the north end.

## The world (studs; +Y up; ground top y = 0.5)
- **Birch Street:** road N–S at x = −70, near sidewalk x = −52 (Sam's side, EAST), far sidewalk x = −88 (WEST, "across the street"). Lamp posts at x −55, z −45/−14/45/95 (avoid them between lens and subject).
- **Sam's house** (east side, brick): front door (−29.4, 8.6) facing −X (the street); front path z 8.6 from x −48 to −31; white picket fence at x −47.2 (z −20..34, gap at z 8.6). Front steps/porch around (−32, 8.6). **SamBell** hangs on the wall at (−30.4, 7.4, 5.6), facing −X. Porch bulb (−30.6, 8.6, 11.2). Juno sits on the fence top first day: use `K.sit("Juno", Vector3.new(-47.2, 3.4, 16), Vector3.new(-60, 3, 16))` (faces the street).
- **Okafors' house** = House3, north on Sam's side (front wall x = −39.4, z 105..125). **OkaforBell** at (−40, 7.4, 113), facing −X. Their porch strip x −46..−41, z 108..118.
- **Juno's yellow house** = House4, ACROSS the street (west), front faces +X (toward the road), front wall ~x −102.6, door (−104.6, 37.6). Faded **FOR SALE** sign at (−94, 3.6, 47.5), text facing +X (for an insert: `{frame="insert", focus=...}` won't find it by name; use `at = Vector3.new(-94, 3.6, 47.5), from = Vector3.new(1, 0.1, 0)`). Her dark doorway = stand her at (−101, y, 37.6) facing +X.
- **Bus stop:** far sidewalk (−88, −22) (blue shelter). The race (lines 8-12): from the bus stop, across the crosswalk at z = −48 … simpler: the bus drops them at the stop; they run along the NEAR sidewalk x = −52 from z −30 north to Sam's path z 8.6. NeighborBell hangs on the house across at (−95, 7.4, −58) facing +X.
- **The park** = the south end of Sam's side: the playground at x −40..−8, z −95..−55 (yellow slide x −14 z −72..−92, a yellow seesaw at (−37, −66), swings, picnic table, bench (−42, −55)), the bike at (−38, −95), and a dark pine forest behind it at z < −120 (PinePack). "Down Birch Street into the dark" = running SOUTH (−Z) along x −52 toward z −90.
- **The kitchen** (interior, its own set at (160, −300); used for Sam's kitchen AND the Okafors' kitchen in line 21): floor top y 0.7, room x 148..172, z −311..−289, ceiling y 11. Walls everywhere: put cameras INSIDE.
  - FRONT DOOR in the WEST wall at (148.1, −300) (inside faces +X); deadbolt `Lock`/`Thumb` at (148.5, 5.3, −298.6). Outside the door: a dark porch pane (night).
  - WINDOW in the NORTH wall centre (160, 5.6, −311): "looking at the park" = face −Z toward it.
  - Table centre (162, 3.9, −300); **ChairE** seat (165.6, 2.7, −300) faces −X (toward the door): Juno's seat: `K.sit("Juno", Vector3.new(165.6, 2.7, -300), Vector3.new(150, 2.7, -300))`. ChairW (158.4, −300) faces +X.
  - Stove along the east wall at (170.5, −305) (hob top y 4.15); fridge (170.5, −309); counter (170.5, −303..+3). Mom stirs at (168.4, y, −305) facing +X.
  - Sam stands by the door at (150.5, y, −300.5) facing +X (toward Juno) for 34-41.

## Rules
- **Every line fully stages itself in setup:** `K.clearFX()`, `K.only(...)`, `K.place(...)`, props, bike pivot, kitchen door closed (`FrontDoor` back to its original CFrame: store it at module load), window colour. Never rely on the previous line.
- **Readability:** nothing between the lens and the subject (fence pickets, lamp posts, porch posts, slide/swing frames, kitchen table edge); keep actors ≥ 3 studs from walls inside the kitchen and ≥ 3 studs from posts.
- **Valid Luau only.** Only the API above plus plain Roblox API (Vector3, CFrame, Instance.new, task.*, game:GetService("RunService")). No `require`s.
- **Sounds are already mixed** from events.json (bells, locks, bite, booms): just make the picture land on the event times (`S.ev(id)`): `bells1`, `locks`, `our_bell`, `bells2`, `dark`, `wheel2`, `ring3`, `lock3`, `bite`, `locked`, `door_open`, `ring_end`, `drop_apple`, `gone`, `bells_end`, `extra_name`.
