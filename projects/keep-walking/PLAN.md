# Build plan: Keep Walking 🚶  (projects/keep-walking, WORKFLOW.md §4 Step P)

## 1. Step 0 (improvement items)
- **ONE named change (MEASURE): MOTION FROM FRAME 1** = a moving-street kit piece (`K.belt`) so most frames show real travel: scrolling street texture, walkers looping the walk clip in place, extras too. Targets the frozen-% gap (ANIM, 73% on the last video; this story is built to be 'always moving' until line 16).
- Small items built with it: **CHAR (1)** 5 bold face decals (scream, shocked, determined, pleading, relieved laugh), one matched face per person line, no smile on a scary line; **CHAR (2)** `react = true` close-ups on lines 4 (Mayor scream), 7, 11, 18 only: 4 of about 52 beats = 8%, each on a scare or the twist; **ANIM** one new clip `drag` (flailing slide, lines 7 and 12) if `generate_animation` works in Edit, else the existing `fp_startle` pose is held; **RETAKE** run `qa_take.py` checks on the rehearsal camlog before asking "ready".
- Kit changes and Play test:
  1. `K.belt(setName, mph)` in Kit.lua: street slab with a `Texture` on top whose `OffsetStudsV` is set on the CLIENT every RenderStepped from a replicated `BeltMph` attribute and a story-time integral (not a frame sum), so recording and rehearsal stills (`From`/`Hold`) line up (1 mph ~ 1.47 studs/s); `K.belt.set(mph)` changes speed (tweened over 0.4 s). Actors on the belt are NOT moved by physics; they play `K.ANIM.walk` / `run` looped in place with clip speed = (road speed minus the actor's world drift) / stride, so a planted foot moves with the road (Sam's run: road plus his world speed). MEASURE the real stride in Play first (WORKFLOW says about 2.2 studs; IMPROVEMENTS lists `K.STRIDE.walk` 14): foot plant to foot plant at clip speed 1 (4 mph = 5.9 studs/s, 12 mph = 17.6); switch to the run clip above 8 mph. Test: speed 4 -> 12 -> 0 in Play, feet planted on the road at 4 fps stills (no skating), no sliding logged, no drift of the actors.
  2. `K.slide(name, from, to, secs)`: anchors the root and tweens `PivotTo` backward along the street with the `drag` clip (or `fp_startle` hold) and `Float` set, so it is not logged [SLIDE]. Test on Sam and a Mom pair; hand-held pair stays 1.2 studs apart (hands: Sam welded `K.hold`-style to Mom's wrist for lines 13-16; test no arm through body).
  3. Speed readout prop: a street pole sign with `SurfaceGui` text ("4 MPH") updated by `K.belt.set`; readable at insert distance (text 1.2 studs high), focus mark `FM_KW_SPEED`.
  4. Crowd of 44 on the belt: extras are anchored clones looping the walk clip (`K.clientCrowd` with a `walk` mode); per-extra stop times in the `walk` mode; belt speed = function of how many have stopped (44 walkers = 12 mph, 34 = 9, 10 = 3, 0 = 0); test the wave of lines 15-16 and cost at 44 and that they stay inside the 9:16 strip in the wides. Collision group ignores Default.
  5. Edge: the Edge is FIXED at the street's left end (dead-end sign, daisy and bank sit just behind its fog); the crowd and belt DRIFT toward it instead (the actors on the belt are tweened backward along the street as the slides need), so distances to it shrink: house length -> 10 ft -> 5 ft -> 4 ft. Fog wall = dark gradient `Part` + dust particle, `CanQuery=false`; thins out on line 18; after line 17 it is replaced by the dead-end sign, daisy and a plain grass bank (no black fog).
  6. `DirectorCam`: test one `react = true` beat (face about 0.5 of frame height, whole head + beanie inside 9:16).
  7. Face decals: build in Edit, preload list updated; look at each on a close shot before writing the part.

## 2. Sets
- New module `roblox/src/KW.lua` -> `workspace.Set.KW`, own ground far from other sets (origin x 0, z -1300). Reuses `MN.house` / `MN.fence` / `MN.lamp` (Birch Street builders) and `ServerStorage.Scenery` trees. `SET_KEEP = {"KW"}`.
- Layout: one straight street along x, 260 studs long x 24 wide, sidewalks 6 each side with houses (walk runs screen left to right, camera on -z). The Edge sits at the left (back) end; the crowd walks right. **Mid-street camera lane** 14 studs from the walkers on -z is kept clear (no lamps or hydrants in the camera line; houses and lamps only beyond +z and at the -z sidewalk edge, 3 studs from the road).
- Belt slab: 24 x 260, top y 0.9, `Texture` asphalt with painted dashed centre line and house-number painted crosswalks (so scrolling reads); sidewalks are static (they do not scroll, that is the point: the houses stay still while the road and walkers move relative to them... walkers walk on the **sidewalk-less road**; houses stay still, so the belt reads as 'the town walks in place').
- Light looks (new in `K.LOOKS`, one per story time): `kw_night` (lines 1-20, the daisy and sign on 18 lit by the nearest lamp: midnight-blue night, soft street lamps with visible lamp heads, warm window glow; floor brightness 75-85 on the video, face fill on), `kw_noon` (lines 21-22 only: overcast grey noon, soft shadows, NO added light objects, brightness 100-115). Shadows on, `sunOff()`.
  Line 1 is told in the same night look as the event (story time = tonight); line 2 (everyday habit) uses night too to avoid a look jump.
- Room sizes / camera space: outdoors open; two-shots at 4+ studs have room; Mom and Sam two-shot lines 12-15 on open road, 14 studs of camera lane.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | yellow smiley shirt, orange aviator beanie, navy jeans, both sneakers (left sneaker weld removable) | hero |
| Mom | red beanie, lavender cardigan | falls behind, then holds Sam's hand |
| Juno | regular look | first neighbour to stop |
| Leo | regular look | second to stop |
| Grandpa | Mr. Grey clone, flat cap, cardigan, cane | plants the saying, laughs at the end |
| Mayor | sash + top hat on an adult clone (Hale-style), megaphone | "Faster!" |
| 38 extras (44 total) | existing cast clones, walking in place | the town |

- Text props (each with an `FM_KW_*` focus mark): banner across the street "THE STREET MOVES AS FAST AS YOU. DON'T FALL BEHIND." (line 1, shot 1; the rule as text); speed pole "4 MPH" (3-5, 7, 14-16); "DEAD END" sign with a daisy (18).
- Hand props welded with every part: megaphone (Mayor), cane (Grandpa), Sam's left sneaker (a separate welded part that detaches on line 16 and is carried into the fog).

## 4. Shot list (one row per script line 1-22, `script.txt` numbering; beats about 1.2-1.5 s; faces in brackets)
**World state (fixes the numbers on screen).** Belt speed = mph x 1.47 studs/s. The Edge is FIXED at the left end of the street. A person's world drift = belt speed minus their own walking speed; people running at the belt's speed hold their place. Distance to the Edge (studs ~ feet): line 7 tail of crowd 30; Mom is carried 20 (30 -> 10), scrambles up and limp-runs holding about 10; lines 8-12 Mom stays at about 10 -> 6 while Sam is blocked by the crowd (8) and then carried past it (12); line 13 Sam catches her at 5, both run in place hand in hand and hold 5 -> 4 through line 16, losing 0.3 studs/s; lines 15-16 the belt slows with the stoppers (44 walkers = 12 mph, 34 = 9, 10 = 3, 0 = 0) so they come to rest 4 ft from the Edge; Sam's loosened left sneaker comes off on 16 and is carried the last 4 studs into the fog.
| Line | Who does what (to whom / which prop) | Shots (face) | Insert? | Beats |
|------|--------------------------------------|--------------|---------|-------|
| 1 | Camera high AHEAD of the crowd (+x) looking back: 44 walk toward the lens on the belt; rule banner overhead; pole "4 MPH" foreground; fog far end | high wide with banner + pole; insert banner text; insert fog wall; medium Sam (neutral) turns his head to the fog on "Edge" | banner, fog | 4 |
| 2 | Mom pats Sam's shoulder and says "Keep walking" as she strides ahead (the goodbye habit); pole "4 MPH" in frame | medium profile Mom+Sam walking (neutral); medium Mom (calm) | no | 2 |
| 3 | Grandpa taps his cane at the road and points on "never beaten us" | medium three-quarter Grandpa (calm); medium Sam listening (neutral) | no | 2 |
| 4 | Mayor checks his watch (insert: 12:00), panics, jogs FIRST; neighbours copy one by one; THEN the pole flips 4 -> 6 | insert watch; medium Mayor jogging (shocked); medium neighbours copying, pole behind | watch | 3 |
| 5 | Mayor raises the megaphone and shouts; the crowd breaks into a run (belt 8) | `react` close Mayor (scream); medium Sam+Mom running (scared) | no | 2 |
| 6 | belt 8 -> 10 (pole behind); fog 30 studs behind the tail; Sam glances back | medium high Sam running, fog behind (scared); insert fog wall; medium three-quarter Mom at the tail (scared) | fog | 3 |
| 7 | Mom's heel snags a crack, she slides back 20 ft (`K.slide`), arms out, then scrambles up | insert heel in crack; `react` close Mom (shocked); profile follow of the slide, one shot | heel | 3 |
| 8 | Sam turns and tries to run back but the running crowd blocks him, he bumps shoulders; pole 12 | medium three-quarter Sam blocked (scared); insert pole 12 | pole | 2 |
| 9 | A neighbour sprints and the pole behind him jumps 10 -> 12 in the SAME frame; Sam watches | medium sprinter in front, pole behind (hero shot); medium Sam realising (shocked) | no | 2 |
| 10 | Sam cups his hands and shouts "Stop!"; nobody does; Grandpa shakes his head | medium low Sam (scream); wide running crowd; medium Mayor ignoring (scream) | wide | 3 |
| 11 | Sam plants both feet and stands still; the road starts to take him | insert feet planting; `react` close Sam (determined) | feet | 2 |
| 12 | The road carries Sam backward past the neighbours; Juno screams his name, reaches out and misses | following profile, one shot at the belt's 17.6 studs/s so he stays in step with the road; medium Juno reaching (pleading) | no | 2 |
| 13 | Sam catches Mom's hand; Edge fog 5 ft behind; both run in place hand in hand | two-shot three-quarter low, fog large behind (scared); insert clasped hands | hands | 2 |
| 14 | Sam points at Juno and shouts; Juno stares, plants her feet and stops | medium Juno (shocked then determined); medium Sam+Mom (pleading) | no | 2 |
| 15 | Pole 12 -> 9 -> 3; ten stop, then Leo, then the Mayor with open mouth; crowd stops in a wave | pole insert; medium Leo (relieved); medium Mayor (shocked); wide of the wave | pole, wide | 4 |
| 16 | Last neighbours stop; Sam's sneaker slips off and is carried into the fog | wide of all stopping; insert sneaker into fog | wide, sneaker | 2 |
| 17 | Pole 0; silence (wind only); heads turn | pole insert 0; slow push on the standing crowd (neutral) | pole | 2 |
| 18 | Sam stamps the road with his bare foot to show it is not moving; the crowd looks down | insert bare foot; `react` close Mom (relieved laugh) | foot | 2 |
| 19 | The dust settles: the black wall thins and drops away, revealing the "DEAD END" sign, one daisy and Sam's sneaker | insert sign + daisy + sneaker (lamp-lit); medium reveal of the street end | sign | 2 |
| 20 | Grandpa laughs, bends and sits in the road; neighbours sit around him one by one (still night) | medium Grandpa (laugh); wide of the sitting crowd | wide | 2 |
| 21 | Noon, Sunday (overcast): the town sits in a ring, quiet; pole 0 with a flower pot behind | wide high overview; medium neighbours sitting (content) | wide | 2 |
| 22 | Mom kneels, holds Sam's hand and says "Stay" | medium two-shot three-quarter (tender: `glee` softened); insert hands + his one sneaker (echo of 1/16) | hands | 2 |
- **Counts (about 52 beats):** inserts on 1 (2), 4, 6, 7, 8, 11, 13, 15, 16, 17, 18, 19, 22 = 15, plus the extra insert beats = about 17 of 52 = 33% (target 25-35). Wides: lines 1, 10, 15, 16, 20, 21 = 6 of 52 = 12% (under 1 in 6). The speed pole is a stand-alone insert only on lines 8, 15, 17 and in shot 1; elsewhere it sits in the background.
- Forces (`force.json`): the slides on 7 and 12 are one shot each; no force on line 11 (insert then close are two real changes).
- Shot 1 shows the rule as text: banner + pole "4 MPH" in one frame, fog at the far end, framed from +x so the 9:16 strip holds all of it.
- **Faces:** the bracketed names above; new decals marked in the text: scream, shocked, determined, pleading, relieved laugh (5 built; CHAR asks 10-12, rest existing presets: open issue). Never `smile` (blank).
- **Head scale (CHAR 3):** deferred; logged under Open issues.

## 5. Risk check (each known fault, how this plan avoids it)
- KIT2 small rooms / text inserts cropped: outdoors only; speed pole text 1.2 studs high, `dist` checked at 4 fps before filming; no interior.
- JUMP near-identical framings in a row: each actor's consecutive beats differ in size or angle; the slide lines (7, 12) are single shots; no walker-follow ending in a push.
- Overlap with furniture, camera inside furniture: open road, camera lane clear; walkers 3.8+ studs apart (the crowd is placed in rows 4 studs apart, staggered); Sam/Mom hand-hold placed by hand (1.2 apart, flagged as intentional contact); no furniture in the scene.
- Face room (head <= 28%), whole character in frame: auto framing; `react` beats only on lines 5, 7, 11, 18 (4 of 52 = 8%, within one in five), whole head + beanie inside 9:16; sliding shots framed `full` with 8% margin; follow-camera speed under the cap for the slides (slides are filmed by a following camera moving at the slider's speed, a motivated follow of a walker; the slide speed is set equal to the belt's studs/s at that moment, 17.6 studs/s at 12 mph, so Sam stays in step with the road; the cap is raised for these two shots only).
- Frozen / still characters (ACT, INTERACT): the crowd walks the belt from frame 1 and the road scrolls, so frozen% falls; every person line has an action caused by the words (see §4; `actions.txt` written with the shots); `K.noFidget` in every `stage()`; standing-still beats only on lines 16-21 by design (the story's silence).
- The belt illusion: houses are static while the road scrolls and actors walk in place; if the road looks fake at 4 fps stills, speed up the texture scroll or add dashes/crosswalk paint; check in a Play still strip before writing parts.
- Hero uses the rule: the stop works because line 1 says the street moves exactly as fast as the town walks (lines 8, 10 show the cause-effect). Planted: Grandpa "never beaten us" (2) and Mom's "keep walking" farewell (2 and 21).
- LEN: event by line 4 (~12 s: lines 2-3 are short and carry the walking habit and the planted saying; the jog starts line 4), every line in the first 30 s adds a new number or event; no calm explaining.
- Other open rows: Q3 gamma 1.22, night floor 70-85 brightness; MEASURE: named change as above, log opening style in `channel/retention.csv`.

## 6. Length and take
- Lines / words / estimated length: 21 lines, 301 words, ~76 s (lint PASS).
- Take length: about 80 s plus 6 = 86 s; the user steps away about 4 minutes.

## Review log
- Round 1 (Opus): NOT approved, 17 fixes. Applied: Mayor jogs first (1), Mom's 'Keep walking' planted in script line 2 (2), road/fog dust cause + sneaker beside sign (3), line 14 numbers 'Ten stopped. Nine miles an hour.' in script (4), rule banner + shot 1 from +x (5), stride-based clip speed (6), Sam runs forward (7), cause and effect in one frame (8), per-extra stop times (9), camera/speed consistency (10), react count 4 (11), face list (12), head scale deferred (13), night through line 19 (14), pole and wide counts (15), Edge fixed and crowd drifts (16), separate Juno medium (17).
- Round 2 (Opus): NOT approved, 10 fixes (plan then approved automatically per §4 Step P). Applied: shot list renumbered to the script's 22 lines (1), Mom/Sam/Edge distances and speeds written down per line (2), Sam blocked on line 8 and stopping on 11 (3), clip speed = road minus drift, measure stride (4), client-side story-time belt scroll (5), Edge fixed and crowd drifts (6), inserts added: watch, heel, feet, bare foot (7), wide/insert counts recounted (8), line 11 two real shots, no force (9), line 1 has 4 beats and beat counts per row (10).\n- Approved: automatically after round 2.

## Open issues (fixes not applied, carried to the end report)
- Head scale 1.2-1.3x (CHAR 3) deferred; only 5 of 10-12 bold decals built.
- Script changed after approval in two small places (line 2 plant, line 14 numbers); user to be told.

## Build log (2026-11-30)
- Done: Step 0 kit (`K.belt`, `K.beltWalk`, `K.slide`, `K.clientBelt`, looks `kw_night`/`kw_noon`); `KW.lua` set (street, houses, banner with the rule, speed pole, Edge fog, dead-end sign); Mayor + 38 walkers; voice (22 lines, 81.9 s, line 18 re-voiced, 300/310 words heard = number words only); timeline (62 beats), lip clips, `part1/Part.lua`; one full rehearsal pass in Play: no errors, 62/62 beats had a camera.
- Belt test: road scrolls at exactly the belt speed (-5.87 studs/s at 4 mph); leg speed uses stride 6.5 studs/s per clip speed 1. Foot-skate NOT checked on frames (video capture came back black twice, except 20 s mid-pass).
- Changed during build: Mom's goodbye planted in script line 2, line 14 numbers (see Review log); face decals not built (existing presets: scream = shocked, determined = grimace, pleading = worried); body inserts (heel, feet, watch, bare foot, hands) became low medium shots; Sam's left shoe = foot recoloured to skin (no loose sneaker prop).
- Fixed after the pass: blockers on 2.2 (Sam's arm) and 12.3 (road base); night look brightened (not re-measured).
- Not done yet: stills review of every line + Opus frame review, brightness check (night 55-85), `K.slide` and crowd-stop wave on frames, take, assembly, music, upload files, benchmark.
- Place file could not be saved by the tool (needs Save As once); all code is in `roblox/src/` and `projects/keep-walking/`.

### Review pass 1 (2026-11-30)
- Edit-mode stills of the set: banner text reads from the walking side. The speed pole text was on the thin faces (invisible); moved to the wide faces, centred, board lightened (46,52,74) so it separates from the black Edge wall. Fixed in `KW.lua` and the live Set.
- Play-mode `video_capture` and `screen_capture` came back black again (screen locked/asleep). Still unverified on frames: foot-skate on the belt, K.slide, crowd stop wave, night brightness, camera blockers 2.2 and 12.3, and the Opus frame review.
