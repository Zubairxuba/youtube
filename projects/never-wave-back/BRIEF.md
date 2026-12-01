# BRIEF: "Never Wave Back" (Roblox, ~2:48 vertical Short, GreenBroRants style, BRIGHT DAYTIME)

Write ONE Luau ModuleScript for your part: `projects/never-wave-back/partN/Part.lua`. Do NOT use Roblox Studio.
Read this brief, `Timeline.lua` (lines, ~1.2 s BEATS with their words, events) and `script.txt`.

## Story
- **The rule:** if a stranger waves at you from across the street, never wave back. If you do, you become a "waver" standing across the street, waving forever.
- **The wavers:** 44 kids since 1958, pale, smiling, waving in broad daylight on corners and porches across the street.
  - They wave FAST, like shooing a bird, and look just OVER your shoulder.
  - **The twist:** they are WARNING you about the Tall One standing behind kids who walk alone. Waving back = not running.
- **Characters:**
  - Sam (narrator, orange beanie). His big brother Leo is waver #44.
  - June: new girl next door, yellow raincoat, waves at everyone. Her ritual with Sam is "Pockets?" / "Pockets."
  - Mrs. Pell: the crossing guard with a ruler, hated, really the protector.
  - June's dad: a bus-driver waver at the bus stop.
- **Climax:** June walks alone, Sam 20 steps behind as promised. The wavers wave frantically. The Tall One bends behind June. She waves back, a cloud covers the sun, and she is gone.
- **Ending:** the next day June waves beside her dad. Today Mrs. Pell isn't at the crossing, Sam walks alone, Leo waves frantically, warm breath on Sam's neck, and June's voice whispers "Pockets?".

## THE HOOK (first 2 seconds decide everything: last video kept only 56% of viewers)
- **Line 1, beat 1:** the scariest image, NOT a calm establishing shot. Leo, pale, smiling, waving SLOWLY straight at the lens in bright sunlight across the street: `close`, angle 0.
- **Next beats of line 1:** the rule's danger, e.g. a row of wavers.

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

## Camera presets (Framer, computed on the client; ALWAYS use presets for people)
- **`frame` = how much of the actor you see** (any actor height gets the same composition):
  - `extreme`: head + shoulders. Use rarely, for a single shock beat.
  - `close`: head to waist. The GreenBroRants default for talking/reacting.
  - `medium`: head to knees.
  - `full`: whole body.
  - `wide`: the actor small in the place.
  - `insert`: an object (`at` + `from` + optional `span` = object height in studs, default 2.4).
- **Composition is automatic:** the head sits on the upper third with headroom (hats included), dead centre of the 9:16 strip.
  - The camera direction is chosen ONCE at the cut, in front of the actor's facing + `angle`. If a wall, tree, car or another actor blocks the view, it swings around automatically.
  - After the cut it only FOLLOWS the actor's position (smoothed), so walking or `K.turn` never swings the shot.
  - Nothing can get closer than 2.2 studs to any face.
- **`actor`, or `actors = {"A","B"}`:** for a two-shot, the camera pulls back until both fit the narrow 9:16 width. Keep two-shot partners about 4 studs apart (Kit enforces a 3.8-stud minimum so avatars never pass through each other), side by side facing the camera side. Otherwise use a single-actor close on the speaker with `angle = ±25` toward the other.
- **Options:**
  - `angle` (degrees around the subject; ±15..35 = a natural three-quarter);
  - `height` = "eye" | "low" | "high" | "top" | number;
  - `push` (default 0.06; 0 = static);
  - `dist` (multiplier, >1 = wider);
  - `fov`;
  - `shake`;
  - `polaroid = true`.
- **Hand-made keyframes `{ {u, pos, look, fov}, ... }`:** ONLY for establishing crane shots over the town or a moving vehicle. Never for people.

## Lighting (the lighter GreenBroRants look: measured 92-118 average brightness, 0-8% dark frames)
- **Per line, `look = "day" | "golden" | "sunset" | "dusk" | "night"`** sets the whole lighting preset; `clock` then fine-tunes the sun.
- **DEFAULT TO "day" or "golden".** Use "sunset" for the evening ritual; "dusk"/"night" ONLY for the few climax lines. QA fails a take with an average under 92 or over 10% dark frames.

## K (Kit) API (server)
- **Actors:**
  - Cast for THIS video: Sam (narrator, ORANGE BEANIE, teal hoodie), June (yellow raincoat, dark pigtails), Leo (Sam's brother, PALE, striped shirt, waver #44), Dad (June's dad, navy bus-driver coat, waver), Pell (Mrs. Pell, grey bun, orange vest), Tall (the monster: a 10-stud tall pitch-black thin figure. Never show it clearly until line 40; it bends over June), plus extras Kid1..Kid6, NeighborKid, Okafor, Hale, Ava, Milo usable as WAVERS (pale kids) or normal townsfolk.
  - Old cast list (ignore names not above): Sam (narrator, ORANGE BEANIE, teal hoodie), Milo (best friend, grey hooded jacket, NO shadow ever), Ava (pink hair, pink sweater), Okafor (Mrs. Okafor, cream sweater, ginger bun), Hale (old Mr. Hale, grey hair, brown jacket), NeighborKid, and extras Kid1..Kid6 (varied kids).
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

- **New for this video:**
  - `K.wave(name, speed)`: keep waving in a loop (1 = friendly, 2.5-3 = frantic); `K.wave(name, 0)` stops.
  - `K.cloud(downSec, holdSec, upSec)`: the sun goes dark (line 44) and comes back.
  - `K.look("day")` etc.
  - Props: `K.prop("Ruler"|"IceCream"|"StopSign"|"Flashlight"|"Chair", cframe)`.

## The world (studs; +Y up). LOOK: "day" for almost everything (bright blue sky)
- **Birch Street:** runs N-S along Z.
  - Road x = -70. NEAR sidewalk x = -52 (Sam's side, kids walk home here). FAR sidewalk x = -88 ("across the street": the wavers stand there).
  - Lamp posts at x -55, z -45/-14/45/95 (ignore them, it's day).
- **White picket fence** along Sam's front lawn at x = -47.2 (z -20..34, gap at z 8.6 for the front path). Mrs. Pell smacks her ruler on this fence (line 24).
- **Sam's house:** brick, east side, front door (-29.4, 8.6), lawn x -47..-30. Carport + white car north side.
- **June's house** ("next door"): the house at (-5, 95) on the same side (north up the street).
- **Bus stop:** on the FAR sidewalk at (-88, -22): blue roof shelter, bench, a blue "BUS STOP 12" sign at (-85, 9, -27). June's dad waits/waves here (lines 21-23, 37, 50).
- **Crosswalk:** zebra stripes across the road at z = -48. Mrs. Pell's post: (-56, -48), holding `K.prop("StopSign")` and a ruler.
- **School classroom** far away at (160, -220) (lines 9: kids standing hands in pockets, eyes on shoes; inside lighting).
- **Hale Hardware** (west, x -104, z -15), **water tower** behind it, and the **park** with swings at the south end (z -75): background only.
- **Climax walk (lines 35-45):** June walks SOUTH along the near sidewalk from z 30 to the bus stop's opposite side (z -22). Sam is 20 steps (~12 studs) behind her. The wavers line the far sidewalk (x -88) facing the near side, waving faster and faster. The Tall One stands right behind June and bends down (line 40).
- **For HANDS IN POCKETS** there is no pose: just keep kids' arms idle and never wave (only wavers wave).

## Rules
- **Every line fully stages itself in setup:** clearFX, only, place, props. Never rely on the previous line.
- **Readability:** cameras ≥ 2 studs from actors (except `extreme`), nothing between the lens and the subject (watch trees at (−44,−26), (−46,40), lamp posts, the porch posts), above ground.
- **Valid Luau only.** Only the API above plus plain Roblox API (Vector3, CFrame, Instance.new, task.*). No `require`s.
