# Build plan: Keep Climbing 🪜  (projects/keep-climbing, WORKFLOW.md §4 step 1)

Script `script.txt` (approved): 16 lines, 181 words. Voice done: 51.5 s, about 220 words/min. Beats: `beats.json` (53, from `force.json`).

## 1. Block and arm (gate.py)
- **B3 (ride stories), slot 2**, one arm vs the 58.3% baseline: 45-60 s, one moving outdoor ride set, crowd, one big threat.
- Held: voice, classic blocky cast, Sam's hero look, bold faces, no captions.

## 2. Set and light
- One set: `roblox/src/B3C.lua` (look approved 2026-12-09, picture `reference/visual_gap_2026-12-08/climbing_looktest.jpg`).
- A 40-stud stair rising 1.6 per 3.2 run. Foot: toothed roller over a red barred furnace; above it two iron wheels with ember hubs; smoke off the wheels and along both sides. Meadow, mountains and sky exist beside the stair and are hidden until the smoke clears.
- Looks: `furnace` lines 1-13; line 14 blends to `meadow` (smoke fades with it); lines 15-16 `meadow`.

## 3. Cast, props, new things
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO | narrator |
| Mom | red beanie, lavender cardigan | says "one year away", yanks, falls, sits |
| Grandpa | existing Grandpa | sits to tie his shoe |
| Crowd | ~230 avatars + stand-ins | all five hundred |
| Grinder | two wheels, roller teeth, furnace | villain |
- Shoe: both of Grandpa's feet get big brown shoes; one has a thick bright white lace, long enough to trail to the roller. The bite is the lace stretching and snapping, seen big, never a tiny insert.
- Rule text: gold KEEP CLIMBING sign, frame 1 to the first cut.
- **Motion** (new `roblox/src/B3S.lua`, client only, pure function of story time; reuses B3A's key lists, rigs and clock):
  steps scroll down (speed in steps/s: 1.2 normal, 0.35 when Grandpa sits, 3.4 when everyone runs, dips when Sam sits alone, falls to 0 row by row); wheels and roller turn with the same number; climbers ride a step down and hop up one; anyone sitting (facing downhill) rides the stair toward the teeth; heroes acted joint by joint; smoke rate follows speed, then fades; camera shake on hits.

## 4. Shot list (HEAD = head height share of frame; W = wide)
| Line | Time | Who does what | Shots | HEAD |
|---|---|---|---|---|
| 1 | 0.0-3.8 | Sam climbs at the camera; a big crate behind him rides into the teeth and bursts | 1.1 opening, pushing in, sign, steps streaming, wheels turning, crate behind; 1.2 the crate carried into the roller, bursting into planks and sparks; 1.3 W high down the stair: crowd climbing toward camera, wheels below; 1.4 Sam face, climbing | 32 / - / - / 40 |
| 2 | 3.8-6.5 | Mom climbs beside Sam, points up | 2.1 Mom close, hopeful, pointing up; 2.2 over their backs up the stair into smoke; 2.3 two-shot Mom and Sam looking up | 40 / - / 28 |
| 3 | 6.5-8.3 | Mom's smile drops | 3.1 Sam side-eyes camera; 3.2 Mom's tired face still climbing | 45 / 45 |
| 4 | 8.3-11.7 | Grandpa sits facing downhill to tie his shoe; stair slows, smoke thins | 4.1 Grandpa stops and sits; 4.2 his hands, big shoe, thick white lace; 4.3 Grandpa in front, wheels crawling behind, smoke thinned, a sliver of green at the side; 4.4 Grandpa riding toward the teeth | 25 / - / 20 / 25 |
| 5 | 11.7-16.9 | Mom screams; she hauls him up | 5.1 Mom face, mouth open; 5.2 low up at the wheels, smoke rolling; 5.3 W Grandpa near the roller, Mom running down; 5.4-5.5 medium side: whole bodies and teeth, Mom grabs his arm and hauls him upright | 55 / - / 15 / 22 / 25 |
| 6 | 16.9-18.8 | The lace is caught and snaps | 6.1 medium side: Grandpa, Mom and roller in frame, arm-thick lace pulled tight into the teeth; 6.2 it snaps with sparks, white end whips up; Grandpa's face | 15 / 30 |
| 7 | 18.8-21.4 | Sam yells; the crowd breaks into a run | 7.1 Sam close shouting, arm up; 7.2 crowd faces snapping to him; 7.3 Sam running, waving them on | 45 / 25 / 30 |
| 8 | 21.4-25.4 | Everyone runs; wheels spin 3x | 8.1 W whole stair running at camera; 8.2 wheels filling the frame, fast (snap zoom); 8.3 Grandpa running, face; 8.4 roller a blur, sparks | - / - / 35 / - |
| 9 | 25.4-28.9 | Steps pour down; Mom loses ground and falls | 9.1 low: steps streaming; 9.2 camera locked to the set: Sam and Mom run hard but slide down the frame; 9.3 Mom's face; 9.4 side: Mom falls toward the teeth | - / 18 / 40 / 18 |
| 10 | 28.9-32.3 | Sam flat on a step holds her; remembers the shoe | 10.1 side two-shot: Sam flat, arm down, Mom's arm up, teeth under her; 10.2 Mom's face looking up; 10.3 Sam's face, eyes widen; 10.4 memory: shot 4.3 replayed, greyed | 18 / 40 / 55 / 20 |
| 11 | 32.3-34.1 | Sam looks from the crowd's feet to the wheels | 11.1 stamping feet with the wheels turning behind in one frame; 11.2 Sam's face lit by the wheels | - / 45 |
| 12 | 34.1-38.0 | "Sit down!"; nobody does; Sam sits and rides at the teeth | 12.1 Sam shouting; 12.2 crowd faces, still running; 12.3 Sam turns and sits; 12.4 Sam riding, teeth ahead, wheels behind visibly dipping | 40 / 20 / 28 / 20 |
| 13 | 38.0-40.6 | Mom, Grandpa, then row after row sit; wheels slow with each row | 13.1 Mom sits; 13.2 Grandpa sits; 13.3 W from the foot, wheel in front, rows sitting in a wave | 30 / 25 / - |
| 14 | 40.6-43.8 | Wheels jerk, stop; smoke clears | 14.1 wheels jerking to a halt; 14.2 roller stops one tooth from Sam's shoes; 14.3 smoke thinning, blue sky over the seated crowd | - / - / - |
| 15 | 43.8-46.0 | Sam turns his head: meadow beside his step | 15.1 Sam turns to look; 15.2 approved meadow still | 55 / 25 |
| 16 | 46.0-51.5 | Everyone looks at the meadow | 16.1 up the stair to its end in bare rock and sky, no green; 16.2 Mom's face; 16.3 Sam steps into the grass; 16.4 W rising: stopped wheels, seated town, green along both sides | - / 45 / 20 / - |

- Close-ups (HEAD >= 30): 18 of 53 (34%). Crowd wides: 1.3, 8.1, 13.3, 16.4. Object inserts: 4.2 only.
- First 10 s: cuts every 0.65-1.3 s. Threat in frame 1. No prop or sign over a face.
- Changes to the approved look: opening Sam one flight lower so the roller teeth show under him, wider "shocked" eyes; crowd wide nearer so the wheels are bigger; Mom's face kept clear at the teeth. Sitting people face downhill (the look test had them facing uphill).

## 5. Risk check
- Frame rate (moving crowd, scrolling steps, smoke particles): measured in the first rehearsal, Studio in front. Fallback: fewer real avatars, fewer side emitters.
- Feet through steps while scrolling: climbers move with the step they stand on and hop to the next.
- Stray frames at cuts: pushed `B3A.lua` + `DirectorCam.client.lua` fix; `cutsheet.py` after the take.
- Camera inside the stair or wheels: set parts `CanQuery=false` in Play; every beat checked on a still.
- Frozen picture: steps always scroll until line 14; after that every shot pushes and smoke/light move.
- At most 3 rehearsal passes. Face stills shown to the user before the first take. Fresh "ready" before every take.

## 6. Length and take
- 51.5 s. One take about 58 s plus 2 min idle.
- Sound: owned Sonniss GDC + Kenney files only (nothing downloaded); original score (`score.py` pattern), silence before line 15.

## Review log
- Round 1 (Opus, plan): NOT APPROVED, 8 fixes, all applied: crate burst shows the rule; 4.3 shows sitting = slower wheels = less smoke = green; 10.4 replays it greyed; 9.2 camera locked; no hand close-ups (5.4, 10.1); lace seen medium and thick; stair speed visibly follows who is climbing; face sizes (3 at 55, close-ups 34%).

## Open issues
-

## Rehearsal and frame review (2026-12-09)
- 3 full passes (cap reached). 48-50 fps with the crowd moving, 60 once it stops (measured pass 1).
- Opus frame review, one round, 8 fixes, all applied: opening camera raised (teeth behind both shoulders, pumping arms); 4.4 looks down-stair (meadow only a sliver); 6.1 lace into visible teeth; 9.4 / 10.1 faces; 11.1 closer; 12.4 Sam's face (camera now in front; the wheels dipping is no longer in that shot); 14.2 teeth, gap, shoes, face; 16.1 Sam from behind looking up the bare stair.
- Fixes checked on frozen frames only (`scrub.py`: client holds `Go` / `Hold` on a list of times, one loop at a time with its own token): first the changed shots, then the last frame of all 53. Not seen in motion.
- Sound: effects and score drop out from about 43.2 s to line 15 (43.8 s). Opening pose keys blend (B3A lerps joints), so the arms swing.
- Changed from the reviewed shot list: 12.4 shows Sam's face, not the wheels dipping; 13.3 looks up the rows with no wheel in front. Sitting and the wheels slowing are never in one frame after 4.3, so the cause beat leans on the narration.
