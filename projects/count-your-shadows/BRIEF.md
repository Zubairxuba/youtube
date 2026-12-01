# BRIEF: "Count Your Shadows" (Roblox, 87.8 s vertical Short)

Write ONE Luau ModuleScript for your part: `projects/count-your-shadows/partN/Part.lua`.
Do NOT touch Roblox Studio (one shared Studio). The main session pastes, tests and records your file.
Read this brief once; also read `Timeline.lua` (shot times + events) and `script.txt`.

## Story
In our town at sunset everyone checks their shadow: two shadows means something is waiting to take your place.
- **Sam:** narrator, teal hoodie.
- **Milo:** Sam's best friend, grey hooded jacket. Milo HAS NO SHADOW: the Director already turns his sun-shadow off.
- **Ava:** pink hair, pink sweater. A classmate who gets taken by her shadow.
- **The twist:** Milo is himself a "second shadow" that once took a boy. Every sunset he stood on Sam's second shadow to protect him. On the longest day, he takes Sam's second shadow away into the trees, leaving forever.
- **Ending:** the whole street looks down. Behind Sam, a black Milo-shaped figure whispers "Just one?" (cut mid-word).

## Module format
```lua
return {
  [5] = {                    -- script line number = shot number
    clock = 17.4,            -- optional: Lighting.ClockTime at the cut (sun height). Keep 17.0..17.95; 18.05 = dusk after sunset
    setup = function(K, S)   -- runs exactly at the cut: K.clearFX(), K.only(...), K.place(...), make shadows...
    end,
    run = function(K, S)     -- runs right after setup in its own thread: timed actions
      S.waitUntil(S.say0); K.talk("Milo", S.say1 - S.say0)
      S.at(S.ev("ritual_q"), function() K.face("Milo", "smile", 0.3) end)
    end,
    cam = {                  -- camera keys, u = 0..1 of the shot, eased between keys
      {0, Vector3.new(-40, 5, 4), Vector3.new(-50, 4.5, 4), 40},   -- {u, position, lookAt, verticalFOV}
      {1, Vector3.new(-42, 5, 4), {actor = "Milo", off = Vector3.new(0, 1.5, 0)}, 34},  -- lookAt/position may follow an actor
    },
    shake = 0.004,           -- optional handheld wobble (radians)
  },
}
```
- **S fields:**
  - `S.dur` (shot length);
  - `S.say0`, `S.say1` (when the voice line starts/ends, relative to the cut);
  - `S.ev(id)` (event time relative to the cut; ids in Timeline.lua T.ev);
  - `S.waitUntil(rel)`, `S.at(rel, fn)`, `S.now()`.
- **Every shot must fully stage itself in `setup`:**
  - `K.clearFX()` if old shadows could show;
  - `K.only("Sam","Milo")` to park everyone else offstage;
  - `K.place(...)` for each actor in frame.
  - Never rely on the previous shot.

## K (Kit) API (server)
- **Actors:** `K.place(name, pos, lookAtPoint)` (snaps feet to the ground), `K.only(...)`, `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, toPoint, speed)` (walk anim, studs/s, ~5 = stroll, 8 = brisk; idles on arrival).
  - Cast names: "Sam", "Milo", "Ava", "Mom", "NeighborMan", "NeighborKid".
  - Heights about 6 studs; eyes at about +2.2 above the root (pivot), and the pivot is about 3 above the ground.
- **Animations:** `K.anim(name, which, fade)` with which = idle | walk | run | wave | point | cheer | laugh. Wave, point, cheer and laugh play once.
- **Faces:** `K.face(name, preset, blendSeconds)` with preset = neutral | smile | laugh | scared | sad | cry | worried | stare | suspicious.
  - `K.talk(name, seconds)` flaps the mouth. Use it on every line a character speaks:
    - Milo speaks lines 5, 18, 21, 22, 23;
    - Sam speaks line 6;
    - the shadow whispers line 29.
- **Shadows (the visual hook):**
  - `K.castShadow(name, on)` toggles the real sun shadow.
  - `local sh = K.shadow(name, opacity)` makes a black silhouette copy of the actor, lying flat as a long ground shadow from the actor's CURRENT feet position. Place the actor first! Its methods:
    - `sh:lie(dirVector3, stretch)`: points the shadow along dir. Default = real sun direction `K.shadowDir()` (≈ +X), length ×`K.shadowRatio()` (≈ 8 at clock 17.5).
    - `sh:rise(seconds)`: peels up into a standing 3D black figure.
    - `sh:glide(toFeetPos, seconds)`, `sh:moveTo(feetPos)`, `sh:opacity(a)`, `sh:destroy()`.
    - A risen figure can be glided next to an actor walking (hand-in-hand look).
  - `local ls = K.lateShadow(name, lagSeconds)`: a fake ground shadow that follows the actor `lag` seconds late (line 8). Call `ls:stop()` when done.
- **Light and time:** `K.lights(on, filterString)` toggles all Set lights (porch bulb, street lamps "Lamp", window "RoomLight"). `K.setTime(clock)`, `K.tweenTime(from, to, seconds)`.

## The world (studs; +Y up)
- **Sun:** sets in the WEST (−X), low, behind a misty pine treeline at x ≈ −230. Sun shadows point EAST (+X). Shooting toward −X = backlit sunset sky + shadows stretching toward camera (best look).
- **Road:** runs north–south along Z at x = −70 (24 wide).
- **Sidewalks:** near sidewalk x = −52 (8 wide, top y ≈ 1.0). The far sidewalk is at x = −88.
- **Sam's house:** east side, brick, front door (−29.4, 4, 8.6), porch bulb (−30.6, 8.6, 11.2). A front path from the sidewalk to the door runs at z = 8.6, x −48..−31. Lawn between the sidewalk and the house is x −48..−30. Tree trunk at (−44, −26) and (−46, 40). Carport + white car at its north side.
- **Neighbours:** a house across the road at (−118, z 65); a modern house at (−125, −70); a house at (−5, 95).
- **Street lamps (Milo avoids their light):** at x = −55, z = −45, −14, 45, 95.
- **Park (end of street, south):** swings centre (−25, −75), bench (−42, −55), bike (−38, −95) (one solid mesh). Forest edge ("the trees") begins z ≈ −120, pines all along z −120..−230.
- **Safe acting zones:** the sidewalk strip x −56..−48 from z −40..+40, the path z 8.6, the lawn, the park lawn x −60..−10, z −50..−110.

## Camera rules
- **Vertical 9:16 crop of the centre.** The visible width is only about 0.56 × the height, so keep subjects near the horizontal centre of the frame. FOV is vertical: 30–55 typical, 25 for close-ups.
- **One eased move per shot** (2–3 keys). Slow: < 4 studs/s, < 15°/s turn. No jump inside a shot.
- **No camera inside geometry:** keep it ≥ 2 studs from actors and walls, and above ground (y ≥ 1.5).
- **Close-up of a face:** camera ~4–6 studs away at eye height (pivot.Y + 1.5), FOV 25–35. Faces must be readable on a phone.
- Show shadows clearly: a low or high angle that sees the ground with long shadows. Backlit shots toward −X are the signature look.

## Shot list (your part only)
See the part assignment in your prompt. Durations and say-times: Timeline.lua.
