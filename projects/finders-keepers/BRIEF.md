# BRIEF: "Finders Keepers" (Roblox, 2:44 vertical Short, GreenBroRants style)

Write ONE Luau ModuleScript for your part: `projects/finders-keepers/partN/Part.lua`. Do NOT use Roblox Studio.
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
      {frame = "close", actor = "Milo", angle = 15},
      {frame = "insert", at = Vector3.new(-56, 5, -30), from = Vector3.new(1, 0, 0), dist = 1.2},
      {frame = "medium", actors = {"Sam", "Milo"}, side = Vector3.new(1, 0, 0)},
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
- **Who:** `actor = "June"`, or `actors = {"A","B"}` (two-shot, fitted to the narrow 9:16 width; keep them ~4 studs apart).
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
- **DEFAULT TO "day" or "golden".** Use "sunset" for the evening ritual; "dusk"/"night" ONLY for the few climax lines. QA fails a take with an average under 92 or over 10% dark frames.


## Story (read script.txt for every word)
- **The rule:** anything you find goes in the Lost and Found: an old GREEN TRUNK chained to the school gate. Keep a found thing (or take one OUT of the trunk) and something comes looking for YOU. 31 kids who took things are painted on the lid in white; at night the trunk KNOCKS.
- **Sam** (narrator, orange beanie, teal hoodie, 9) found a tiny red mitten by the swings on day one and put it in his hoodie pocket "meaning to" hand it in. His mom works nights, nobody checks his pockets.
- **Wren** ("the new girl"): pale, dark hair, mustard cardigan, wears ONE red mitten (left hand); her right hand is bare and cold. Ritual with Sam every morning at the gate: "Finders keepers?" / "Losers weepers."
  - She knows what's in the trunk without looking; she lures **Brody** (red hair, black hoodie, the bully) with "a gold watch at the bottom". He picks the lock with a paperclip, takes the watch ("Finders keepers"), and that night is gone: a new wet name BRODY K. on the lid and ONE sneaker on top, laces tied.
  - Clues: 1987 lunchbox, old shoes, she "gets picked up" and never walks home, no grown-up ever greets her (adults look straight THROUGH her: never have an adult face her), she hums Mr. Dunn's song.
- **Mr. Dunn**: the old janitor (white hair, navy coveralls, keys). He locks the trunk at dusk and hums. He warns Sam: "Things don't get lost by themselves. Something always comes looking." then looks at Sam's hoodie: "Empty your pockets."
- **Friday (lines 37-52):** Wren cries at the gate: she lost her other mitten. Sam opens the trunk with a paperclip; they dig; no mitten. Wren stops crying instantly ("like turning off a tap"): "I know. It was never in there." Sam's hand goes into his hoodie pocket: the red mitten, still WARM. Wren never lost it, she LEFT it for him. She holds out her bare hand; behind her the trunk lid creaks open. "Finders keepers?" / "Losers wee—" (hard cut).
- **Twist rule:** Wren must look like a normal (if pale, quiet) kid until line 43. From 43 on she is STILL: no blinking acting, `stare` face, a slow head turn at most.

## THE HOOK (the first 2 seconds decide everything)
- **Beat 1.1 = the scariest image:** NIGHT (look "night"), the green trunk close: the lid lifts a crack (`K.lid(10, 0.6)`), and PALE FINGERS slide out from under the lid's front edge (`K.prop("PaleHand", ...)`, slide it +X out of the gap over ~0.8 s), then a single SNEAKER drops on the lid (event `sneaker_drop` at 1.0 s). Camera: `insert` on the trunk front, low, push_in. Then the rest of line 1 cuts to day: the trunk at the gate, kids, the lid's names.

## K (Kit) API (server)
- **Cast for THIS video:** `Sam`, `Wren`, `Brody`, `Dunn` (Mr. Dunn), `Mom` (Sam's mom, teal sweater, ponytail), extras `Kid1`..`Kid6` (kids at school), `Okafor`, `Hale` (adults: parents for line 7). Other names in workspace.Cast (Milo, Ava, NeighborKid, June, Leo, Dad, Pell, Tall) are NOT in this story: keep them offstage (K.only does that).
  - Wren has a red mitten welded to her LEFT hand (always on). Brody has a gold `Watch` part on his left forearm, invisible by default: `K.actor("Brody").Watch.Transparency = 0` from line 22 (after he takes it) to 25; it is NOT on him anywhere else.
  - Functions: `K.place(name, pos, lookAtPoint)`, `K.only(...)` (everyone else offstage, under the map), `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, to, speed)` (call via task.spawn), `K.anim(name, idle|walk|run|wave|point|cheer|laugh|sit)`.
  - `K.sit(name, seatPos, lookAt)`: seated pose, anchored (swings, lunch benches, classroom chairs). `K.swing(name, amp, period)` rocks a seated actor on a swing (amp ≈ 0.6, period 2.4); `K.stopSwing(name)`. A later `K.place` frees the actor.
- **Faces and talking:** `K.face(name, neutral|smile|laugh|scared|sad|cry|worried|stare|suspicious, blendSec)`, `K.talk(name, seconds)` (mouth flap). Call K.talk on every quoted line, for the seconds of the quote:
  - Wren: quotes in 13, 16, 19 (both), 38, 44, 51;
  - Sam: quotes in 14, 17, 39, 42, 52;
  - Brody: quote in 23;
  - Dunn: quotes in 34, 35.
- **The trunk** (workspace.Set.SchoolYard.Trunk):
  - `K.lid(deg, dur)`: 0 = shut, 10 = a crack, 70 = wide open, about its back hinge (eased over dur s; dur nil = instant). ALWAYS reset with `K.lid(0)` in setup of lines that show it shut.
  - `K.trunkNames({"BRODY K."})` adds the fresh name (from line 26 on); `K.trunkNames({})` = the 31 old names only (lines 1-25).
  - `K.lidTop()` returns (lidCentre, a point above it) for an insert on the names: `{frame = "insert", at = (K's lid centre), from = Vector3.new(0.5, 1, 0), span = 3}`. The lid centre is (181.2, 2.85, 15).
  - The padlock is `workspace.Set.SchoolYard.Trunk.Padlock` (hide with Transparency = 1 when picked/open, show again otherwise).
  - Lost things already lie inside (teddy, gloves, yo-yo, lunchbox): visible when the lid is open.
- **Props** `K.prop(name, cframe)` (clones into FX, anchored): `"Mitten"` (red, ~1 stud, the one in Sam's pocket), `"Watch"` (gold), `"Paperclip"`, `"Sneaker"` (one shoe, ~1 stud), `"Teddy"` (one eye), `"Lunchbox"` (has "1987" on it), `"Glove"`, `"Yoyo"`, `"PaleHand"` (pale fingers, palm flat, fingers point to its −Z: orient with CFrame.lookAt so the fingers point where they reach), `"Flashlight"`, `"Chair"`. Hold a prop "in a hand": place it at the actor's hand position each frame is overkill — just place it in front of the actor's chest for the insert shot.
- `K.sign(text, cframeFacingCamera, size, {bg, fg, font, glow})`: readable boards. `K.look(...)`, `K.lights(on, filter)`, `K.setTime(clock)`, `K.tweenTime(a, b, sec)`, `K.clearFX()`.

## The world (studs; +Y up; ground top y = 0.5)
- **HOLLOWAY ELEMENTARY school yard** (x 176..248, z −45..115), grass, east of town. Sun is high in the WEST.
  - **Gate:** the yard's WEST edge, two brick pillars at (176.5, 23.5) and (176.5, 46.5), green iron gate leaves swung open inside, a green arch sign "HOLLOWAY ELEMENTARY" over it (y ≈ 9). A low green iron fence runs along x = 176.5 (z −45..115). Outside the gate (x < 176) is open grass + the concrete path.
  - **Concrete path** z = 35 (10 wide), from x 152 (outside the gate) to the school entrance at x 248.
  - **THE TRUNK:** at (181.2, 15), just inside the gate, south of the left pillar, back against the fence. Its FRONT ("LOST & FOUND" + padlock) faces +X (into the yard). Box top y ≈ 2.7, lid centre (181.2, 2.85, 15), 6 long (z 12..18) × 3 deep (x 179.7..182.7). A chain runs from the box to the pillar. Kids stand in FRONT of it at x ≈ 185–187 facing −X; never stand at x < 182.7 (inside the trunk/fence).
  - **Brick school** front wall at x ≈ 248 (3 storeys, entrance doors at (248, 35)). Kids "go to class" = walk east along the path.
  - **Swings:** two seats at (203.9, 2.98, 78) and (212.1, 2.98, 78); a seated kid faces −Z (south): `K.sit("Sam", Vector3.new(203.9, 2.98, 78), Vector3.new(203.9, 3, 60))`. Wood chips under them. The red mitten "by the swings" (line 9) lies on the chips at about (208, 0.8, 72).
  - **Lunch tables** (outdoor picnic tables, tops along Z): table 1 top x 216..220, z −17..−7 (top y 4.3), table 2 the same at z −5..5. Bench seats: west side x 214.5, east side x 221.5, at z −14, −10 (table 1) and −2, 2 (table 2); seat y 2.5. West-side sitters face +X, east-side sitters face −X.
- **Classroom** (interior) at (160, −220), 26×30, lit. Student chairs (seat y 2.35) at x 150.5 / 155 / 165 / 169.4 and z −232.6 / −220.2, all FACING +Z (the board/teacher end is z ≈ −207; teacher chair (167.7, −209.2) faces −Z). Line 23: Brody in chair (165, −220.2) showing off the watch; line 25: that chair EMPTY with kids around it. Put cameras INSIDE the room (it has walls + ceiling).
- **Birch Street / Sam's house** (west part of town): road N–S at x = −70, near sidewalk x = −52. Sam's house front door (−29.4, 8.6), porch bulb (−30.6, 8.6, 11.2), front path z 8.6 from x −48 to −31, white picket fence at x −47.2. Use it for line 7 (a parent checking a kid's pockets at a door: Okafor + Kid2 at Sam's door, or K.sign-free) and line 8 (Mom in her teal sweater leaving at dusk, Sam alone on the porch) and line 24 (night: Sam at the porch/window, can't sleep).
- **Night/dusk:** lines 1 (beat 1 only, then day), 6 (dusk: Dunn locks the trunk, `K.lights(true)`), 24 (night). Everything else day/golden; Friday (37+) golden → the last lines "sunset".

## Rules
- **Every line fully stages itself in setup:** `K.clearFX()`, `K.only(...)`, `K.place(...)`, lid/names state, props. Never rely on the previous line.
- **Readability:** nothing between the lens and the subject (fence bars, gate pillars, swing poles, table tops, school walls); keep actors ≥ 3 studs from the fence, pillars and swing poles; inside the classroom keep actors ≥ 3 studs from walls.
- **Valid Luau only.** Only the API above plus plain Roblox API (Vector3, CFrame, Instance.new, task.*). No `require`s.
- **Sounds are already mixed** from events.json (creak, knocks, chain click, booms): just make the picture land on the event times (`S.ev(id)`).
