# Build plan: Every Secret Gets Heavier By The Hour ⚖️  (projects/heavy-secret)

Script `script.txt`: 39 lines, 565 words, ~154 s. Approved 2026-12-07. Notes: `notes.txt`.

## 1. Block and arm (gate.py)
- **B2, arm A, slot 3**: the v3 opening (arm B "bold opening" is NOT used). Everything else held. No new kit features.

## 2. Sets (8 places; reused first)
| Place | Set | Lines | Light |
|---|---|---|---|
| Kitchen | RC kitchen (reused; chair, bowl, floor cracks, wall sign at runtime) | 1, 2, 5-8, 13, 23-36 | warm dim `if_dinner`; 23-36 `tf_sunset` |
| Back gate | MN Birch Street lawn behind the houses, runtime gate + fence | 3, 4 | night `od_night` |
| School hall | LK Hall (cracked tiles at runtime) | 9-11, 14 | indoor day `ss_day` |
| Room Nine | RC (Sam's desk and chair sink) | 12 | `ss_day` |
| Coat closet | new: runtime alcove with coats, off the hall; camera outside looking in | 15-20 | dim `if_dinner` |
| Lunch table | YD tables | 21 | `nc_grey` |
| Front steps | MN Birch Street, Sam's porch (x 22) | 22, 38, 39 | `tf_sunset`; 38-39 `tf_dusk` |
| Neighbour's porch | MN HouseD porch (runtime deck) | 37 | `od_night`, two flashlights |
Brightness: indoor 60-80, night 35-60; first 2 s luma >= 70; face luma >= 90 on the 9:16 crop.

## 3. Cast and props (new module `roblox/src/HSProps.lua`, runtime only)
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO | hero |
| Mom | regular | stays in her chair |
| Leo | regular | the friend |
| Dad | existing Dad | end |
| Weigher | new parts rig: round white bathroom-scale head with tick marks and a big number, red needle across the mouth, long grey arm with a hand. Lives under the floor: rises through a dark crack. `rig.grip()` and `rig.needleTip()` give world positions for the leg grab, the chair wrap and the camera keys | villain |
| Pepper | small boxy brown dog with mud patches | end |
| OK1-OK6 | extras | class, hall |
- World text: wall sign in three separate plates **EVERY SECRET / GETS HEAVIER / BY THE HOUR** behind Sam in the kitchen. The weight number is the number on the Weigher's face (20, 30, 50, 80, 95, 99, 0) and, before he is seen (L1, L7), on a bathroom scale on the kitchen floor. No floating counters.
- Other props: cracked floor lines, broken chair legs, Pepper's bowl (name PEPPER), cracked tiles, spoon, two flashlights, back gate swinging, front step that splits in two halves. FM_ marks: FM_Needle, FM_Face, FM_Bowl, FM_Gate, FM_Tiles, FM_Step, FM_Arm.

## 4. Shot list (HEAD% of frame height; I = insert)
**First 2 s (L1):** 1a (0-~1.1): kitchen, Sam seated at the table, chest-up push-in, face 30% at the start (<= 40% at the end), the three-plate sign just above his head, readable inside the 9:16 strip at both ends of the push; his chair legs crack and he drops about 1.5 studs while the table stays; sound hit on the first word. 1b (~1.1-2.0, visible by 1.5 s): low shot beside the chair leg, the Weigher's red needle stabbing up through a floor crack, Sam's shoes next to it. 1c: Sam's scared face (react 55), gripping the table. 1d: the bathroom scale reading 20 (I). Cut every 0.8-1.2 s in the first 10 s, each a new framing.

| L | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | chair cracks under Sam | 1a-1d above | 30/-/55/I |
| 2 | needle rises out of the floor; the Weigher's face and arm come up behind Sam's chair | needle and face low / arm reaching past Sam's leg / Sam looks down | -/-/40 |
| 3 | night: Sam lets go of the back gate; Pepper runs out into the dark | Sam at the open gate / Pepper running away / Sam turns back | 30/-/34 |
| 4 | Mom at the gate with a flashlight touches the swinging gate; Sam nods, looks down | Mom talking (shrug) / two-shot / Sam looks down | 36/24/40 |
| 5 | breakfast: chair cracks, Sam grabs the table | full crack from side / Sam's hands and face on the table / react | 26/34/55 |
| 6 | Mom stays seated, hand on her back | Mom talks / her chair legs bent (low) / Sam looks at her | 36/I/34 |
| 7 | Mom leans in; "No"; the scale ticks 20 to 30 | Mom close / Sam close "No" / scale 30 (I) | 40/45/I |
| 8 | knock: floorboards jump under Sam's feet | Sam's feet and the boards jumping / Sam scared looking down | -/50 |
| 9 | hall: Sam walks, a tile cracks under every step | walking Sam with new cracks behind / low on feet | 24/- |
| 10 | Sam looks down a crack: the scale face, red needle mouth | Sam kneels looking / face in the crack (snap zoom) / face closer | 30/-/- |
| 11 | needle swings to 50; "Keep it" | dial 50 and needle swinging / Weigher face talking (needle bounces) / Sam react | -/-/50 |
| 12 | Room Nine: Sam's desk sinks; classmates turn to look | desk sinking with Sam / classmates turn their heads / Sam shrinking | 26/30/40 |
| 13 | kitchen: Mom's feet beside Pepper's bowl; Sam looks from bowl to Mom | bowl by her feet (I) / Mom sad / Sam | I/36/40 |
| 14 | hall: Sam looks at Leo, holds up two fingers' worth (hand up) | Sam determined / Leo at lockers / two-shot | 40/34/24 |
| 15 | Sam drags Leo into the closet; Leo crosses his heart | drag (from outside) / Sam pulls / Leo hand on chest | 24/30/36 |
| 16 | Sam whispers close to Leo | two-shot heads close / Sam close | 30/45 |
| 17 | Leo promises; Sam stands tall, bounces light | Leo close talking / Sam rises on his toes, grin | 40/40 |
| 18 | Leo's knees buckle, then Sam's | Leo drops (full) / Sam drops / both faces low | 24/24/34 |
| 19 | needle pokes up between them, points at Sam, then Leo | needle rising (low) / points at Sam / points at Leo | -/34/34 |
| 20 | the Weigher's face in the floor: "Now I get two" | face talking / both boys scared / face grinning | -/30/- |
| 21 | lunch: Leo cannot lift the spoon | Leo straining with spoon / spoon stuck on table / Leo talks / Sam | 36/I/40/34 |
| 22 | the two crawl up Sam's front steps | wide low of both crawling (the one wide) / Sam's face / Leo's face | 20/36/36 |
| 23 | kitchen: Mom's chair legs sunk into the cracked floor | low on the sunk legs / Mom gripping the table / boys at the door | -/36/26 |
| 24 | "Mom?" / "Go to your room"; she points | Sam asks / Mom answers, handup | 40/45 |
| 25 | grey arm bursts up and catches Leo's leg; Leo is dragged | arm bursting (low) / hand on the ankle / Leo yells | -/-/50 |
| 26 | needle at 95; Sam looks from Leo to the floor | dial 95 / Sam react | -/50 |
| 27 | Sam turns and looks right at Mom | Sam close, turns head / Mom looks back | 45/40 |
| 28 | Sam shouts the confession, chest up | Sam shouting (react) / Mom's face / Sam again lower angle | 55/40/45 |
| 29 | Sam springs up; Leo kicks free and scrambles | Sam leaps up / Leo kicks the hand / Leo on his feet | 30/-/34 |
| 30 | Mom's chair drops; the arm wraps round it | Mom drops with chair / arm wrapping the chair leg / Mom scared | 28/-/50 |
| 31 | "She hasn't told hers"; needle grins | Weigher face talking / needle grin up close / Sam turns to Mom | -/-/45 |
| 32 | Sam grabs her wrists and pulls; she shakes her head | two-shot pulling over the table / Sam yells / Mom shakes head | 30/40/45 |
| 33 | Mom whispers | Mom close (two beats, slightly high) / Sam listening | 40/45/36 |
| 34 | "Say it!"; the needle shakes at 99 | Sam shouting / dial 99 shaking | 55/- |
| 35 | "I saw you. From the window." Mom glances at the window | Mom close / the kitchen window behind her / Mom soft / Sam | 45/-/45/40 |
| 36 | the arm lets go; needle to 0; the Weigher drops into the dark | hand opens / dial falls to 0 / head sinks / Sam and Mom hug-lean | -/-/-/30 |
| 37 | night: two flashlights find Pepper under the neighbour's porch | Sam and Mom with flashlights / Pepper muddy, tail wagging / Sam grins | 30/-/45 |
| 38 | Dad walks up the path, swinging a lunch box, whistling | Dad walking toward camera / Dad close / Sam and Mom look up | 30/40/30 |
| 39 | the front step cracks in half under Dad's shoe | step splitting (low, sound hit) / Dad looks down / Sam's face | I/45/55 |

- Close-ups (HEAD >= 30): about 55% of person shots. Inserts: 1d, 6, 7, 13, 21, 39 (<= 6 of ~120 beats), each <= 1.0 s. One crowd wide (L12 classmates, front face OK2).
- Close-ups use the face-on helper `fk` computed from actor positions (not planner `close()`).
- Every hand key pushes 22% and arcs +-14 deg (`key()`); no `still()`/`hold` match cuts.
- Weigher hand keys are computed from the rig's own positions; keep the rig out of the line between a camera and its subject.
- Weigher lines (11, 20, 31): no lip-sync; the needle bounces. Lip-sync: Mom 6, 7, 24, 33, 35; Sam 7, 16, 24, 28, 32, 34; Leo 17, 21.

## 5. Risk check
- Kitchen is 20 x 18 with 34-high walls: cameras stay inside +-9 x +-8; the ±14° arc is checked for walls on `cam_gate` "inside".
- Table in front of seated actors: cameras at head height or above the table top, not through it.
- Closet: open front, camera outside.
- Faces: no camera more than ~40 deg off a speaker's front (plates hide). 
- Frozen < 8%: pushes and arcs everywhere, needle and arm always moving, actors have a caused action each line.
- Clothes can fail to load: check 3 frames of the take before assembling.
- Frame 1 sign checked at push start and end.
- Rehearsal passes capped at 3.

## 6. Length and take
- 39 lines / 565 words / ~154 s. Take ~160 s; about 5 minutes idle Mac.

## Review log
- Round 1 (Opus): NOT APPROVED, 9 fixes, all applied in the build (they override the table above): 1a crack starts on frame 1, drop only 0.6 stud (L5 is the big break); 1a held ~1.3 s, 1b opens with the needle already up; sign letters >= 5% of frame height, sign <= 80% of the strip at the push end; warm-red light in the floor crack; scale under Sam's shoes, number sweeps to 20 on "twenty"; L2 Sam glances at Mom, red zone on the dial; L3 lit window with Mom's silhouette (twist plant); L14 hand to chest then point at Leo; L31 needle points at Mom; L39 red needle between the step halves before Sam's face.

## Open issues
- L25: the grey arm reaches Leo's leg only as the shot cuts away.
- L39: the split step is the same colour as the ground and does not read (the red needle under Dad does).
- 22.1 / 22.4: Sam is half off the left edge.
- Frame 1: head 0.35 of frame height, face 0.28 (rule asks face >= 30%).
- Narration 236 wpm (target 210-230), 69 words in the first 15 s (target 50-60).
- "Weigher" transcribes as "waiter"/"wearer" (L2, L20, L25, L31, L36): not checked by ear.
- qa_take still flags 73 of 140 shots.
- Mood face stills were not shown to the user before the take.
