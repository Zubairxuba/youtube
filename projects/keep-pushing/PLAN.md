# Build plan: Keep Pushing 🪨  (projects/keep-pushing, WORKFLOW.md §4 step 1)

Script `script.txt` (approved): 17 lines, 216 words. Voice done: 58.9 s, 230 words/min (220 would pass 60 s). Beats: `beats.json` (53).

## 1. Block and arm (gate.py)
- **B3 (ride stories), slot 1**, one arm vs the 58.3% baseline: 45-60 s, one moving outdoor ride set, crowd, one big threat.
- Held: voice, classic blocky cast, Sam's hero look, bold faces, no captions.

## 2. Set and light
- One set: `roblox/src/B3P.lua` (approved look). Built in Edit with `build()`, `SET_KEEP = {"B3P"}`, never reparented in Play.
- Road coords: s = studs uphill, x = across (+x is screen left looking uphill), h = height. Stone radius 18; its face points downhill. Sam stands 23 below the stone centre, Dad 15, Juno 22 (x 8.5).
- Looks: `morning` lines 1-5; `dusk` 6-10; `night` 11-17, brightened from the approved still (exposure up) so faces read.

## 3. Cast, props, new things
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO | narrator |
| Dad | existing Dad, angry/worried | roars, tires |
| Juno | existing Juno | sister with the block |
| Crowd | 5 front pushers + ~230 avatars + stand-ins | the town |
| Stone | R27 mesh + eyes, brows, mouth, new stone lids | villain |
- Block: bigger than in the still, pale wood, red swaddle band, two dot eyes, so it reads at phone size.
- Rule text: the gold KEEP PUSHING sign (approved), frame 1.
- Logs: asset G16, under and ahead of the stone, lines 9-10.
- **Motion** (new module `roblox/src/B3A.lua`, client only, a pure function of story time so stills and retakes match):
  stone travel uphill; people step and heave (legs and lean); Sam/Dad/Juno acted joint by joint; stone lids open/shut; mouth scales while it whispers; mouth flap on quoted speech; dust at the stone's base and feet; camera shake on hits; logs roll; rock spins only while its face is out of shot (line 10), face hidden then; teeter, block wedge, everyone lying down.
- Camera: hand keys as functions of the live actor positions (one-line change in DirectorCam `point()`), every shot pushes 5-10%.

## 4. Shot list (HEAD = head height share of frame; W = wide crowd shot)
| Line | Time | Who does what | Shots | HEAD |
|---|---|---|---|---|
| 1 | 0.0-4.8 | Sam, back to the stone, heels sliding; crowd heaving; eyes open and glowing | 1.1 **the approved opening still**, pushing in, dust and straining crowd moving from frame 1; 1.2 low up at the eyes, brows lowering; 1.3 W high behind the crowd climbing (the one wide of act 1); 1.4 Sam face, looks up and back; 1.5 front pushers' arms and strained backs, stone grinding forward over camera | 30 / - / - / 40 / 20 |
| 2 | 4.8-8.9 | Sam facing the stone, hands slip, he falls on his back; eyes shut then snap open | 2.1 Sam's hands on the rock sliding down; 2.2 side: Sam lands on his back; 2.3 shut stone eyes snap open (zoom hit); 2.4 Sam on the ground, scared face from above, eyes' glow on him | - / 18 / - / 50 |
| 3 | 8.9-12.1 | Dad yells, Sam scrambles up and pushes, lids slide shut | 3.1 Dad close, mouth open, shoulder on rock; 3.2 Sam shoves back onto the rock; 3.3 eyes, lids coming down; 3.4 eyes shut, Dad and Sam below, still heaving | 45 / 30 / - / 20 |
| 4 | 12.1-16.2 | Juno walks beside the pushers holding her block | 4.1 two-shot Juno walking, pushers behind; 4.2 low: her short arms next to a big pusher's; 4.3 block close in her arms, her face above; 4.4 Juno looks down, pats the block | 24 / 20 / 35 / 45 |
| 5 | 16.2-17.8 | Sam, pushing, turns his head and snaps at Juno | 5.1 over Sam to Juno: Sam talks, Juno's face falls | 30 |
| 6 | 17.8-22.2 | dusk; summit flags close; Dad's arms shake | 6.1 W up the road: summit flags and lamps near; 6.2 stone and crew climbing toward the flags (side-high); 6.3 Dad close, sweating strain; 6.4 Dad's shaking arms and bending elbows | - / - / 40 / 20 |
| 7 | 22.2-25.3 | crowd looks up at the top; Sam hopes | 7.1 front pushers' faces from the side, heads lifted; 7.2 Sam close, tired smile; 7.3 Juno and Sam looking up at the flags | 30 / 45 / 25 |
| 8 | 25.3-27.8 | eyes open, mouth moves | 8.1 stone face fills frame, mouth moving, lids half open; 8.2 push hard into eyes and mouth on "Faster" | - |
| 9 | 27.8-30.7 | Sam drags logs and throws them under; shouts | 9.1 Sam running with a log in his arms, logs landing on the road; 9.2 Sam close shouting, logs behind | 24 / 40 |
| 10 | 30.7-33.7 | everyone shoves; stone shoots up on rolling logs | 10.1 W crowd shoving forward; 10.2 low: logs spinning under the rock; 10.3 from above the top looking down: the back of the stone rolling up toward us, crowd behind | - |
| 11 | 33.7-39.1 | stone stops at the lip; no flat place; town below | 11.1 night: flags, stone arriving; 11.2 the sharp rock edge, stone's side over it; 11.3 Sam at the edge looking over; 11.4 over Sam's shoulder to the drop; 11.5 the lit town below, slow push | - / - / 35 / 15 / - |
| 12 | 39.1-41.9 | the stone speaks, smiling | 12.1 stone face (lower camera, face and Sam both in frame), mouth moving; 12.2 closer, eyes narrow, glow brighter | 18 / - |
| 13 | 41.9-44.3 | stone rocks over the edge; hands let slip | 13.1 side: stone teetering, people pulling back hard; 13.2 Dad and Sam straining backwards | - / 30 |
| 14 | 44.3-47.3 | Juno kisses the block, crouches, slides it under | 14.1 Juno close kissing the block; 14.2 her hands sliding it along the ground toward the rock; 14.3 insert: block wedged under the huge rock | 45 / - / - |
| 15 | 47.3-50.3 | wood creaks, stone stops; eyes go wide | 15.1 insert closer on the block, splinters and dust; 15.2 stone eyes wide, trying to rock, not moving; 15.3 Juno looks up at it, calm | - / - / 45 |
| 16 | 50.3-53.5 | everyone lets go and lies down | 16.1 hands come off the rock; 16.2 W from above: people tipping back flat, row after row; 16.3 Sam lying on his back beside Dad, eyes closing, smile | - / - / 40 |
| 17 | 53.5-58.9 | Sam looks at Juno; the block holds; two towns | 17.1 Sam on his back turns his head to Juno; 17.2 Juno lying, the block under the stone behind her; 17.3 rise: block, stone on the edge, both towns' lights, stone eyes dim shut | 40 / 35 / - |

- Close-ups (HEAD >= 30): about 18 of 53 (34%). Inserts of the block: 2 of 53, different framings. Crowd wides: 1.3, 6.1, 10.1, 16.2.
- First 10 s: cuts every 0.7-1.15 s, each a new framing. Threat in frame 1. No prop or sign over a face.

## 5. Risk check
- **Frame rate with a moving crowd** (only a still crowd was tested): all moves in one `BulkMoveTo` a frame; measured in the first rehearsal. Fallback: only the rows near the camera move.
- Face against rolling: the rock turns only in 10.2-10.3 shots that do not show the face.
- Camera inside the stone mesh: B3P parts `CanQuery=false` in Play so the camera guard ignores them; every beat checked on a still.
- Face plates sticking out on side views: B3A hides a plate past ~44 degrees, as DirectorCam does for the cast.
- Blind camera passes: keys are computed from live head positions; at most 3 rehearsal passes.
- Frozen picture: every shot has a push plus crowd motion.
- Face stills (stone eyes open/shut, mouth open, Dad, Juno with block, Sam moods) shown to the user before the first take.
- `cam_gate.py` will report these keys as unchecked: stills are the check.

## 6. Length and take
- 17 lines, 216 words, 58.9 s. One take about 65 s plus 2 min idle. Fresh "ready" before every take.
- Sound: exact Sonniss files + 4 missing kinds (waiting on the user's OK to download); original score.

## Review log
- Round 1 (Opus, plan): NOT APPROVED, 8 fixes, all applied: 1.2 crowd wide and 1.5 lurch; Sam in the push row from line 2; low camera for pushers' faces; stone slides on logs without spinning; block wedged between stone and cliff edge; Sam walks round the stone to the lip; 17.3 uses the approved night view; line 12 pupils and smile.
- Rehearsals: 3 passes used.
- Frame review (Opus, one round): 8 fixes applied (5.1, 14.2, 2.2, 13.1+11.2, 6.2, 17.1+17.2, 15.1+3.4, 3.1+6.4). 17.2 is now the block under the whole stone, without Juno.

## Open issues
- Frame rate with the moving crowd, Studio in front: 48-51 fps.
- Delivered 2026-12-09 (take 1). Next B3 video: stop B3A moving things a frame before the camera cuts.
- Dusk look brightened (exposure 0.08 to 0.34) from the approved one; tell the user.
- Weak shots left after the one fix round: 11.2 (cliff edge reads poorly), 14.2 (Juno's face hidden while sliding the block).
- User 2026-12-09: faces, sound mix and score look good. Sounds stay as they are (owned Sonniss + Kenney files); nothing downloaded.
