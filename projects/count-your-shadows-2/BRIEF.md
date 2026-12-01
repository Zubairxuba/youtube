# BRIEF v2: "Count Your Shadows" remake (Roblox, ~2:45 vertical Short, GreenBroRants style)

Write ONE Luau ModuleScript for your part: `projects/count-your-shadows-2/partN/Part.lua`. Do NOT use Roblox Studio.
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

## Camera presets (client computes them; the subject is always centred)
- **`frame`:**
  - `extreme`: face fills the frame;
  - `close`: head + shoulders;
  - `medium`: waist up;
  - `full`: whole body;
  - `wide`: place + people;
  - `insert`: an object close up.
- **`actor = "Name"`, or `actors = {"A","B"}`:**
  - The camera sits IN FRONT of the actor's facing direction. Place actors facing where the camera should be!
  - For a pair, the camera sits on the side given by `side` (Vector3 hint).
- **`at = Vector3` + `from = Vector3 dir`:** frame a point instead of an actor (inserts, places). The camera sits along `from` from the point.
- **Options:**
  - `angle` (degrees around the subject);
  - `height` = "eye" | "low" | "high" | "top" | number;
  - `push` = 0.08 (fraction closer over the beat; 0 = static);
  - `dist` (multiplier);
  - `fov`;
  - `aim` (look height above the subject pivot);
  - `shake` (radians, e.g. 0.004);
  - `polaroid = true` (white photo border: use it for the "every photo of us" beats).
- **Hand-made moves are still allowed:** `{ {0, pos, look, fov}, {1, pos, look, fov} }` (positions may be `{actor=..., off=...}`).

## K (Kit) API (server)
- **Actors:**
  - Cast: Sam (narrator, ORANGE BEANIE, teal hoodie), Milo (best friend, grey hooded jacket, NO shadow ever), Ava (pink hair, pink sweater), Okafor (Mrs. Okafor, cream sweater, ginger bun), Hale (old Mr. Hale, grey hair, brown jacket), NeighborKid, and extras Kid1..Kid6 (varied kids).
  - Functions: `K.place(name, pos, lookAtPoint)`, `K.only(...)` (everyone else offstage), `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, to, speed)` (call via task.spawn), `K.anim(name, idle|walk|run|wave|point|cheer|laugh)`.
- **Faces and talking:** `K.face(name, neutral|smile|laugh|scared|sad|cry|worried|stare|suspicious, blendSec)`, `K.talk(name, seconds)` (mouth flap). Call it on every line a character speaks:
  - Milo: 11, 45, 46, 47, plus the quoted parts of 14, 19, 41, 44;
  - Sam: 12;
  - Ava: the quote in 25;
  - Hale: the quotes in 23 and 52.
- **Shadows:**
  - `K.castShadow(name, on)`.
  - `local sh = K.shadow(name, opacity)`: a black silhouette lying flat from the actor's CURRENT feet, so place the actor first. Methods: `sh:lie(dir, stretch)` (default sun direction ≈ +X and length ≈ 8× height; use stretch 2.5–3.5 to keep it in frame), `sh:rise(sec)` (stands up into a black 3D figure), `sh:glide(feetPos, sec)`, `sh:moveTo(pos)`, `sh:opacity(a)`, `sh:destroy()`.
  - `K.lateShadow(name, lag)` → `:stop()`.
- **Props:**
  - `K.sign(text, cframeFacingCamera, size, {bg, fg, font, glow})`: readable boards (clock "7:42", notes, price tags "3 FOR $1").
  - `K.prop("Flashlight"|"Chair"|"Puddle", cframe)`: clones from ServerStorage.Props into FX.
  - `K.towerNames({"A. REED"})`: adds wet red names on the water tower; `{}` resets. Ava's name is added at line 29 ("A. REED"); Milo's at 51 ("A. REED", "M. CRUZ").
  - `K.darken(name, true/false)`: turns an actor pitch black (the photo beats).
  - `K.lights(on, filter)`, `K.setTime(clock)`, `K.tweenTime(a, b, sec)`.
- **Bike** (one mesh, workspace.Set.Bike) for line 28: tip it over with `:PivotTo(...)`. Show the "spinning" with a quick camera push and the tick sound; don't build wheels.

## The world (studs; +Y up; sun sets WEST (−X); sun shadows point EAST (+X))
- **Street:** runs N–S along Z.
  - Road at x = −70.
  - Near sidewalk x = −52 (top y≈1), far sidewalk x = −88.
  - Street lamps at x −55, z = −45, −14, 45, 95.
- **Sam's house:** east side, brick.
  - Front door (−29.4, 8.6); porch bulb (−30.6, 8.6, 11.2).
  - Front path z 8.6 from x −48 to −31; lawn x −48..−30.
  - Carport with a white car on the north side (≈ x −20, z 25), which works as "the garage".
  - Mailbox (−47.5, 12.5). Biscuit the dog (static model, workspace.Set.Biscuit) at (−40, 14); you may `:PivotTo` him.
- **Hale Hardware:** WEST side across the road, front faces the street (+X). Front wall x = −104, centre z = −15, 57 wide; the door is at the centre.
  - Red sign "HALE HARDWARE". Mr. Hale's "porch" = the strip in front (x −102..−92, z −30..0).
  - Put a `K.prop("Chair", ...)` there for him to sit by (no sitting animation: stand him beside it, facing the street).
- **Water tower:** across the road behind Hale's at (−175, 15). Its tank (≈ y 85–97) carries the painted names on the side facing +X (the names panel centre is (−165, 91, 15)).
  - Shoot it from the street looking west/up: `insert`/`wide` with `at = Vector3.new(-165, 91, 15)`, `from = Vector3.new(1, -0.15, 0)`, `dist` ≈ 6–10 (multiplier of 3.5 studs). The sunset glows behind it.
- **"Count to one" sign:** doesn't exist yet. Make it with `K.sign` at the end of Birch Street = the SOUTH end of the street (z ≈ −40, x ≈ −58, facing +X/north), yellow, with "COUNT TO ONE.\nTHEN GO INSIDE."
- **Park:** at the south end, swings (−25, −75), bench (−42, −55), bike (−38, −95). The forest edge ("the trees") is at z ≈ −120 and beyond; misty pines.
- **School classroom:** far away at (160, −220), 26×30, big windows on both long sides (x ≈ 147 and 173). For the Friday shadow drill, line Kid1..Kid6 + Sam up inside facing the WEST windows (x 147), all looking down.
- **Lighting:** sunset golden pink. Night/dusk = clock 18.05+ with `K.lights(true)`.

## Rules
- **Every line fully stages itself in setup:** clearFX, only, place, props. Never rely on the previous line.
- **Readability:** cameras ≥ 2 studs from actors (except `extreme`), nothing between the lens and the subject (watch trees at (−44,−26), (−46,40), lamp posts, the porch posts), above ground.
- **Valid Luau only.** Only the API above plus plain Roblox API (Vector3, CFrame, Instance.new, task.*). No `require`s.
