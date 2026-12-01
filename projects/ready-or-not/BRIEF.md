# BRIEF: "Ready or Not" (Roblox, 1:43 vertical Short, GreenBroRants style)
Write ONE Luau ModuleScript per part: `projects/ready-or-not/partN/Part.lua`. Do NOT use Roblox Studio.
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


## Lighting (bright GreenBroRants look: brightness 92-118, <= 10% dark frames)
`look = "day" | "golden" | "sunset" | "dusk" | "night"` per line (K.look), `clock` fine-tunes. `K.lights(true)` turns the lamps on (OakLamp1/2 in Set.OakPark).
- line 1 beat 1.1 (cold open): **dusk**. Lines 2, 4-11: **golden** (afternoon games). Line 3: **sunset** (Okafor counts on her porch).
- 12-17 (Ava's turn): **dusk**, lamps on. 18-19 (gate posters): **dusk** (not full night; lamps on). 20-28: **dusk**.
- 29-33 (inside the shade): **night** + `K.lights(true)` (ONLY these may be night; keep faces lit with the OakLamp glow and a fill).
- 34-37 (sunrise, the sun coming up): **golden**, then 38-40 epilogue **sunset**, warm and soft.
Night/dusk total <= ~35% of the video. Never regress to dark navy.

## Story (read script.txt for every word)
Narrator = **Sam**. The rule: in hide and seek, count the hiders; one extra = stop; whoever FINDS the extra is "found never again".
- **Cast (workspace.Cast names):** `Sam` (orange beanie, teal hoodie), `Juno` (braids, denim jacket, pink button on a string round her neck: just a tiny pink Part welded to her chest, create it in the line's setup; optional), `Ava` (pink hair, yellow raincoat), `Leo`, `Kid1`, `Kid2` (the other hiders), `Okafor` (Mrs. Okafor, orange sweater), `Mia` (NEW: 6 years old, small, pink raincoat, braids), `Extra` (NEW: pale kid, grey hoodie, blank `stare` face, NEVER speaks, NEVER moves except to turn its head).
  - Crowd for line 33 "twenty kids stood up" (silent, `stare`/`neutral`, then `smile`): `Kid3 Kid4 Kid5 Kid6 June Pell Wren Brody Milo NeighborKid` (+ Hale/Dad as tall kid-size silhouettes are NOT allowed: kids only). Stand them in two rows behind the oak / inside the shade, x 200..230, z -122..-112.
  - Everyone else stays offstage (`K.only(...)` at the start of each line's setup).
- **Rule of the game:** six kids play: Sam, Juno, Ava, Leo, Kid1, Kid2. Standing the Extra: at the trunk of the oak, facing the lawn, `stare`, no breathing animation (`K.anim("Extra","idle")` is fine).
- **Sets:** `workspace.Set.OakPark` at (215, 0.5, -100): see "OAK world" below. Okafor's porch (line 3 and 35) is in Birch Street: `K.place("Okafor", V3(-43.5, 0.5, 109.5), V3(-43.5, 3, 60))` (she counts with her finger, `K.anim("Okafor","point")` / hand count). Line 35 she is at the park gate (`Spots.OAK.gate_in`) hands to her mouth (`cry`).
- **Props:** `K.prop("ShoeRow6", cf)` and `K.prop("ShoeRow7", cf)` (rows of kid sneakers along local X, base at the ground, 1.7 studs per pair; the 7th pair is the grey Extra pair): put the row at the oak base (z about -122.5, shoes poking out beside the trunk) for lines 13-14. Replace the 6-row by the 7-row exactly on "Seven pairs" (line 13 last beat) with `S.at`. `K.clearFX()` removes both.
- **The "shade door" effect** (lines 17, 28, and the reverse on 30-32): `Set.OakPark.ShadeDoor` (a dark ellipse on the trunk's lawn side, Transparency 1 = invisible) and `Set.OakPark.ShadePool` (dark pool on the ground, Transparency 0.82). To "fold in": tween `ShadeDoor.Transparency` 1 -> 0.05 and `ShadePool.Transparency` 0.82 -> 0.35 with TweenService over 0.5 s (server side), have the actor `K.walk` into the door, then `K.offstage(actor)` when the door is darkest; then tween both back to the rest values over 0.8 s. At line start ALWAYS reset them to rest (door 1, pool 0.82) unless the line animates them. Line 30-32 (inside the shade): the door is OPEN: keep ShadeDoor.Transparency about 0.15 and use `look = "night"`; the "inside" is the same lawn at night with Sam, Juno, Mia and the crowd standing in the dark under the oak (warm fill light = a PointLight Part you create in FX near them so faces read).
- **Beat map (what to show):**
  - 1: HOOK, beat 1.1 = scariest image: dusk, Sam at the oak (`Spots.OAK.oak_front` or beside it) arms on the trunk, eyes closed, counting; the Extra stands on the lawn behind her, in the shade, staring at the lens (the camera sees both: Sam foreground-profile, Extra centred behind). `beat="hook"`. Then the rule: six kids hide around the park.
  - 2: the kids line up at the lawn, counting heads (inserts of hands/fingers: `K.anim point`), 3: Okafor on her porch (Birch St, sunset), counts with fingers. 4: wide of the park, **drop the posters in at line 5**: insert on `Set.OakPark.PosterBoard` (19 old posters): `focus="PosterBoard"`. 6: the Extra at the oak (hook-style, `stare`).
  - 7-10 Juno clues: Juno sitting on the bench / at the tunnel (`Spots.OAK.tunnel`), walking into the tunnel (`tunnel_in`), counting slowly with eyes closed against the oak (seek), insert on the button (`focus="JunoButton"` if you create a part named that, else a close on her chest).
  - 11: Sam and Juno hook pinkies (medium two-shot, pinkies insert).
  - 12-17 Ava's turn (dusk): Ava counts at the oak, eyes closed, 6 kids hide (Sam+Juno in the tunnel mouth peeking). 13: Sam inside the tunnel mouth, `K.prop("ShoeRow6")`, insert on shoes, then ShoeRow7. 14: close on the 7th grey pair + a wide with the Extra standing among the kids. 15: Sam, Juno, Leo scream (`scared`, `cower`/`jumpcheer` no: use `getout`, `K.anim point`). 16: Ava opens her eyes, walks to the oak (`K.walk`), whispers; `K.talk`. 17: shade door folds around Ava ("like a door"), Ava offstage at "gone"; the Extra still standing.
  - 18-19: night-ish dusk at the gate, Sam alone reads the posters (`focus="PosterBoard"`, then `focus="PosterMia"` insert; PosterMia shows a pink raincoat girl with a dark hole where the top button is: say it in the beat).
  - 20-26: dusk, Juno at the oak, alone; Sam arrives (`gate_in` -> `lawn`); dialogue two-shots (three_quarter/ots), Juno `sad`/`cry` on 21-24, Sam `worried`; 25 Sam looks at the sleeping town: insert on Okafor's porch light? (skip: a close on Sam `stare`/`worried`); 26 the pinky promise (insert pinkies, medium).
  - 27: **TWIST beat**: Juno walks to the oak and whispers "Found you" to the Extra (`beat="twist"`, dutch allowed); 28: the shade folds around Juno, Juno offstage at the end. The Extra is gone too after 28 (offstage it with her at the same moment).
  - 29: Sam counts: eyes shut against the trunk, close; Sam alone in the empty park, wide (`pull_out`). 30: Sam walks into the shade (K.walk), the world goes `night`, breathing (swell). 31: inside: Juno kneeling with Mia (Mia `smile`, tiny), the crowd in the dark behind them. 32: Sam: "Found you" (`beat="twist"`, dutch ok, close on Mia/Juno reunion). 33: the twenty kids stand up (the crowd pops in with a rise: place kids kneeling? Use `K.anim cower` held pose then `K.anim("X","idle")` to stand on the word "up"; or just place them on the beat).
  - 34: **dawn** `golden`: the whole group walks out of the shade onto the lawn together, towards the camera (full/wide, `track`/`pull_out`), sun flare. 35: Okafor at the gate counts them, hand to mouth, `cry` (close). 36-37: the new rule: all the kids in a ring finding the Extra together (the Extra is NOT back: just show the kids holding hands in a circle on the lawn, wide); 38: dusk (sunset): the street counts (wide of the lawn with the kids lined up + Okafor on the gate); 39: Sam and Juno hook pinkies (medium, soft); 40: last line, close on Sam, `smile`, `pull_out`, hold.
- **Hook rule:** beat 1.1 is the cold open. Camera = `{frame="close"/"medium", actor="Sam", angle="three_quarter"}` + a second beat on the Extra; use whatever shows both. The Extra stares at the lens.
- **Twist rule:** the Extra and the posters look real; the horror is quiet, not gory. The shade fold is a calm dark swallow (no screams, a held breath).

## K (Kit) API (server) - names you may use
- **Functions:** `K.place(name, pos, lookAtPoint)` (K.place snaps feet to ground; characters keep >= 3.8 studs apart automatically), `K.only(...)`, `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, to, speed)` (call via `task.spawn`; run ~ 14), `K.anim(name, action)`, `K.sit(name, seatPos, lookAt)`, `K.hold(name, propName)`, `K.drop(name)`, `K.clearFX()`, `K.lights(on)`, `K.look(name)`, `K.prop(name, cf)`, `K.sign(text, cf, size, opts)`.
- **Faces:** `K.face(name, preset, blendSec)`: neutral smile laugh glee scared shocked worried uhoh sad cry stare suspicious smirk awkward grimace angry sleepy creepy hypno. `K.talk(name, seconds)` on every quoted line (mouth flap): Sam 11, 26, 30 (the "Ready or not"), 32, 39, 40; Juno 11, 16 (Ava "Found you" is Ava), 21-24, 26, 27, 39; Ava 15 (scream is the group), 16.
- **Actions (`K.anim`):** idle walk run wave point cheer laugh sit + agree disagree applaud beckon bored celebrate confused cower curtsy dizzy getout haha happy hello herolanding highwave jumpcheer louder point2 sad salute shrug shy sleep sneaky tantrum tilt zombie. Held (loop): cower sad sleep zombie shy bored confused sneaky dizzy; one-shots return to idle. **RULE: every close/medium/full shot of a person plays an action or gesture that matches the words (not just idle) and a face that matches the line (scare/twist = the biggest face).**
- **Registry spots (use them; never raw coordinates for standing actors):** `local Spots = require(game.ReplicatedStorage.Spots)`; `local s = Spots.OAK.lawn; K.place("Sam", s.pos, s.look)` (a second actor ~4 studs to one side of a spot). `Spots.STREET`, `Spots.PARK` etc. also exist.

## OAK world (studs; ground top y = 0.5; `workspace.Set.OakPark`)
- **Old oak** `Oak`: trunk at (215, -128), a wide low crown (canopy from ~6 up to 26 high, radius ~30). Camera trouble spot: branches are not blockers (leaf meshes), but keep actors in the open lawn.
- **Lawn:** z -126..-75, x 184..250 (fenced). Cobblestone `Path` from the gate (217, -72) north to the oak. **Tube slide** `TunnelArch` (blue arch, 12 long x 13 wide, 6.5 high) at (192, -108); its mouths face east/west; Juno hides inside / at its east mouth (203, -108).
- **Gate:** posts at x 211 and 223, z -70; arch sign "BIRCH STREET PARK" at height 7. `PosterBoard` (232, -68) with 19 `OldPoster1..19` on both faces and `PosterMia` (3.6 x 4.4, the newest, below them). Bench `OakBench` (243, -95). Lamps `OakLamp1/2` (200,-78) (234,-78).
- **Spots.OAK:** lawn, lawn_oak, oak_front, tunnel, tunnel_in, gate_in, gate_out, board_in, bench (see roblox/src/Spots.lua; UNTESTED: QA flags beats that were blocked; keep staging simple).
- Behind the lawn: trees all round, pines west. East of x 285 is the baseplate edge (sky + sea): avoid wide shots facing due east at low angles.

## Output
- Write TWO files: `part1/Part.lua` (lines 1-20) and `part2/Part.lua` (lines 21-40). Same format as `../come-in-anytime/part2/Part.lua` (read its first 80 lines for the helper style). Each line has `setup` (K.only, place actors, faces, anims, look/lights, prop dressing; ALWAYS reset the shade door/pool and K.clearFX) and `run` (timed actions via S.at / S.ev with ids from events.json), and `beats` = ONE camera entry per beat listed in `Timeline.lua` for that line (same count and order). Use the Kit names above only.
- Keep it lean: stage every person on a registry spot; use `S.ev("found_ava")`-style event ids from `events.json` for actions that must hit a sound; no raw magic coordinates except where this brief gives them. Do NOT touch Roblox Studio.
- Finish with a 10-line summary: which lines are riskiest for the camera and why.
