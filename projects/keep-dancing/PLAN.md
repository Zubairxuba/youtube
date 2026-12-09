# Build plan: Keep Dancing 🩰  (projects/keep-dancing, WORKFLOW.md §4 step 1)

Script `script.txt` (approved 2026-12-09): 18 lines, 217 words. Voice done (VoiceStudio LF Young Narrator, tempo 1.06): 59.7 s with the 1.8 s tail, 220 wpm. `beats.json`: 60 beats, avg 0.99 s (from `force.json`). `timeline.py` events: 34.
Look approved by the user 2026-12-09 ("go ahead"): `reference/visual_gap_2026-12-08/dancing_looktest.jpg`.

## 1. Block and arm (gate.py)
- **B3 (ride/challenge stories), arm B, slot 2**, one arm vs the 58.3% baseline: 45-60 s, one moving outdoor set, a crowd, one big threat, a reveal that flips the story.
- Held: voice, classic blocky cast, Sam's hero look and faces, no captions, camera v4 (push-in on every shot).
- Cameras (user 2026-12-09, [[wide-readable-cameras]]): medium/wide, the giant and the box with sky visible, people faces at 10+ studs, never cameras inside the crowd (high angles or behind a hero); rank mid-frames by flat-colour share before a take.

## 2. Set and light
- One set `roblox/src/B3D.lua` (built, saved): cobbled plaza r150, ring of houses, bunting, 12 lamps, mountains. Box 76x32x60 at the centre (KEEP DANCING sign on its front, propped open mirror lid, turntable, hatch top front-right = "her box"). Ballerina ~100 studs tall on the turntable, faces +z (the crowd and the first camera side).
- New for this build (`B3D.play()`): ~200 dancers (55 real avatars near the heroes, rest stand-ins; each tagged with an exit time); a dancer counter plaque on the box, big and gold (SurfaceGui text, 200, 90, 60, then climbing back to 200), at least 8% of frame height in 6.2, 6.3, 10.4, 17.x; the mirror lid is a rigid group that swings shut at line 12 and springs open at 16.4; the hatch flap pulses; Sam's shoe prop; a dust ring for the stamp; no cap prop.
- Looks: `morning` lines 1-5, bright noon (morning with more sun) lines 6-12, `dusk` lines 13-18 (warm windows, lamps on, faces filled). The dusk change happens on the cut into line 13.

## 3. Cast
| Actor | Look | Role |
|---|---|---|
| Sam | hero look | narrator, dances beside Mom, leaps into the hand |
| Mom | red beanie, lavender cardigan | spins Sam away, ankle wobbles, caught |
| Dad | cast `Dad` | comes out of the box last, still dancing; at home in the last line |
| Ballerina | porcelain, pink bodice, striped tutu, bun and gold tiara, golden key (head 8.5 x 1.3 scale); faces `neutral` and `joy` | threat, then delighted |
| Crowd | ~55 avatars + ~150 stand-ins | the two hundred |

## 4. Motion (new `roblox/src/B3DM.lua`, client only, pure function of story time, rigs and clock from B3A; Part = `projects/keep-dancing/Part.lua`)
- **Ballerina**: built on the client from parts and solved each frame from key lists: yaw (twirl), bend, crouch, key angle, raised leg, two arm targets (world points) and hand curls, face. Her twirl speed is the music: it doubles at line 10 and runs down at line 16. The key turns a step at each twirl ("click").
- **Dancers**: whole-figure bob and sway at the music tempo (doubles line 10), stamp bob at lines 8-9, exit: stop, freeze 0.4 s, arc into the hatch (flap pulses open); counter plaque follows the number alive. Reverse at the end: the hatch opens and Mom, the others and Dad arc out.
- Heroes: arms and legs by joint angles (copy of the B3A drive) with a dance cycle amount.
- Faces: every mood drawn once on its own plate and only MOVED (`P.face`, mood= keys); the new mood shows 0.1 s before a cut; lead-in warm-up looks at the opening shot with all plates in front of the lens (B3BM pattern). Sign font preloaded. Frame 0 black: repairs.json hold.

## 5. Shot list (beats = `beats.json`; HEAD target only where a person fills the shot)
| Line | Beats |
|---|---|
| 1 | 1.1 opening (HEAD ~20): Sam face-on mid-dance, the WHOLE KEEP DANCING sign and the twirling ballerina all inside 9:16 at frame 0, pushing in; 1.2 wide, ballerina twirling on the open box, key turning in her back; 1.3 high over the plaza: all dancing; 1.4 medium-wide near the box: one dancer in a bold orange shirt stops and freezes, her hand scoops them; 1.5 the hand drops them in the hatch and the flap snaps shut, sign in shot |
| 2 | 2.1 the hatch flap lifts a crack and Dad (still dancing, arms up, lower body inside the lid) shows above it, then the flap shuts; 2.2 Sam and Mom hold hands dancing, three-quarter; 2.3 wide pair dancing side by side in the crowd |
| 3 | 3.1 Sam's shoe flies off in an arc and Sam hops after it, stopped; 3.2 ballerina twirls (whip, wide); 3.3 her arm swings round; 3.4 pointing arm and Sam small in the crowd beneath; Sam stops, shocked |
| 4 | 4.1 Mom: "Don't stop!" (angry, face-on); 4.2 Mom grabs Sam's hand; 4.3 she spins him away across the plaza |
| 5 | 5.1 ballerina twirl from the side, wide; 5.2 the golden key close-ish from behind her, sky behind; 5.3 key clicks one step, music-box teeth tick |
| 6 | 6.1 noon sun, shadows short, crowd wide; 6.2 plaque on the box reads 200, dancers whisked up behind it; 6.3 plaque reads 90, a thin crowd |
| 7 | 7.1 Mom's ankle buckles, Sam holds her up; 7.2 ballerina bends toward them, face looming (wide over the crowd); 7.3 open hand floating over Mom and Sam (high side view); 7.4 Mom's wobbling feet and the hand's shadow |
| 8 | 8.1 Sam: "Stamp!"; 8.2 his boots hit the cobbles, dust ring; 8.3 the crowd stamps together, high wide |
| 9 | 9.1 stamping feet and a dust ring rolling out; 9.2 the ballerina wobbles almost to tipping, then steadies (the plan nearly worked), wide; 9.3 the whole square booms (camera shake) |
| 10 | 10.1 ballerina's face: thinks it is clapping (neutral, head tilt); 10.2 she curtsies (crouch); 10.3 key spins as a blur on her back; 10.4 three dancers pulled into the hatch one after another, plaque falls 90 to 60 |
| 11 | 11.1 Mom: "Sam, I can't"; 11.2 she stops dancing, stands, swaying |
| 12 | 12.1 the hand closes around Mom, the mirror lid starts to swing shut; 12.2 the fist drops Mom into the hatch, the flap snaps shut, Sam below |
| 13 | 13.1 Sam running and leaping; 13.2 he lands in the other open palm; 13.3 "Dance with me!" Sam on the palm bows and holds out his hand like a partner, her face lowering |
| 14 | 14.1 her face lights up (joy); 14.2 tutu glows, sparkles; 14.3 wide, she twirls him as a partner |
| 15 | 15.1 round we went: she twirls with Sam lifted high in her hand, wide; 15.2 from behind: the big key high between her shoulder blades, Sam's hands on it; 15.3 he yanks it the other way |
| 16 | 16.1 key rattles backwards, wide from behind; 16.2 music slowing, twirl runs down; 16.3 the mirror lid and the box tremble; 16.4 the mirror lid sprang open (it was shut from line 12) with the hatch, golden light |
| 17 | 17.1 Mom arcs out, wide, plaque climbing; 17.2 the others pour out; 17.3 more arcs, plaque back at 200, crowd cheering; 17.4 last Dad, still dancing, on the box top |
| 18 | 18.1 Dad dancing on the doorstep of a ring house (door visible), dusk, wide; 18.2 Sam and Mom tugging at him; 18.3 Dad dances on; 18.4 the plaza far behind, the box and ballerina still, sun low |
- Close people shots: only where a face is the point (4.1, 11.1, 14.1, 17.4); faces at 10-14 studs; every other shot wide with sky. Crowd wide at most once per act; no insert repeated.
- Shot 1 shows the rule as text (sign on the box); no tag or prop over a face.

## 6. Risk check
- Camera inside crowd members: stage clears members within 16-24 studs of the camera in stills; in Play, cameras sit high or behind heroes; check with `scrub.py` first/last/mid frames before the first rehearsal.
- Frame rate with the crowd moving (about 3,500 parts per frame): measure in the first rehearsal with Studio in front and the screen unlocked.
- Ballerina arms stretched for reach: elastic arms (long toy arms) is the stylisation; check 7.x, 12.x, 13.x, 15.2 in stills.
- Blank first frames (faces, sign font): plates drawn once, warm-up lead-in, cutsheet check after the take.
- Known repairs from Pedaling: frame 0 black (hold), frame sync flash (cut_sync).

## 7. Length and take
- 18 lines, 217 words, 59.7 s, 60 beats. Take length about 66 s (+2 min per take for the batch "ready").

## Review log
- Round 1 (Opus): NOT APPROVED, 10 fixes. Applied: all beat changes above (1.1 sign inside 9:16, 1.4-1.5 hand scoops a bold dancer into the hatch, 2.1 Dad seen through the hatch crack, 12.2 Mom dropped into the hatch, lid shut at line 12 and open at 16.4, plaque 90 to 60 and back to 200, line 10 backfire shown by key blur and pulled dancers, loophole as a bow and a fingertip, shot 7.3 shadow dropped, 1.3 clock cut, 18.x on a ring-house doorstep, 3.1 Sam hops before she points). Not applied as a separate round (nits go to Open issues).

## Open issues
- Plan approved after the one round (WORKFLOW §1); the reviewer did not re-read the edited plan.
- Arm rig: Sam carried behind her back (15.2) may pass through the tutu; judged on stills first.
- Exit times: 110 gone by 6.3 without pulling a dancer out of a hero's shot (choose exits away from heroes); 3 more at line 10.
- Frame rate with the per-frame ballerina solve and 200 dancers: measure in the first rehearsal.

## Open issues / deviations (2026-12-09, after first scrub of all 60 beats)
- Kept the approved propped-open mirror lid. "Lid sprang open" = hatch flap + golden PointLight + a 6 degree spring of the mirror lid (not a new lid).
- Key shots use WORLD-space cameras at x=+-92..120 (a camera in her local frame sweeps through the back lid whenever she spins).
- Plaque SurfaceGui is forced to Face=Front in B3DM (B3D.lua built it on Back). Counter verified 200 -> 173 -> 196 (6.3), 200 at 17.3.
- Dancers' Back times are compressed in B3DM to 51.45-52.07 s so the count is 200 by 17.3.
- Line 18 doorstep: plain cream house wall (no door prop); trio only.
- Not yet done: score.py / sound plan, assemble.py events for Dancing, frame-rate measurement with all motion, face stills for the user, Opus/advisor review of the built scene, the take.

## Advisor round 1 on the built scene: NOT APPROVED, fixes applied (2026-12-09)
Applied: spin integrates the row's held `w` (no lerp); Mom rides the left palm from 12.2 and is dropped into the hatch at 13.1; flap windows derived from Exit+1.3 s arrivals (stopper 4.1-4.85, A 19.95-21.6, B 32.0-34.1, Mom, final) with 0.12 s ramps; arm mode switches blend between the two rows' targets; hero face mood read at t+0.1; Sam leaves the key on the 16.4 cut; light in the hatch for Dad at 2.1.
Re-scrubbed all beats of lines 1-14 after the fixes: readable. NOT yet re-scrubbed: lines 15-18 (screen locked).
Still to do before "ready": re-scrub 15-18, short live auto_take test (frames 0-6, fps with Studio in front, cutsheet first frames of all 60 cuts, 5+ samples through moving-hand shots), repairs.json hold, save place, face sheet for the user, a second advisor round on those results.

## Round 2 evidence (2026-12-09, screen unlocked, Studio in front)
- All 60 beats re-scrubbed (first/mid/last) after round-1 fixes: sheets qa/r0..r3.jpg, all readable, no camera inside geometry.
- Live fps (RenderStepped, no recording): 59.8 at 18.5 s (140 dancers in flight), 60.0 at 50.5 s (final eruption), 60.0 at 10 s.
- Face sheet qa/faces.jpg: faces inside heads, front and three-quarter, Sam/Mom/Dad/ballerina.
- NOT done (needs the user's "ready", records the real screen): 8 s auto_take test for frames 0-6 and cutsheet first frames; repairs.json hold.

## Round 3 fixes (2026-12-09)
- 1.1: camera raised to y 9, fov 84: sign fully readable, Sam below it, ballerina in frame (qa/fix4.jpg).
- 12.2/13.1: Mom's drop moved to L(13)-0.12..-0.01 (inside 12.2); camera wf(55,50,52); Mom seen in the hand and at the hatch rim at 5 samples.
- 15.2/15.3/16.1: key faces +z at yaw 180, so cameras sit on the +z side; 15.2/15.3 are above her raised leg (y 118-125) because the leg blocked the lens from the front. Sam on the key in all 15 samples (qa/fix5.jpg, fix6.jpg).
- Sam's ride=key now starts exactly on the 15.2 cut. repairs.json hold [[0,1]]. Place saved (backup roblox/Stage_v1_before_keep-dancing_20261209.rbxl).

## Round 4 (2026-12-09): medium framing
- 15.2/15.3/16.1 at ~80 studs from the key on the +z side, y 122-128 (above the raised leg), aimed 10 studs above the key, Sam ~8% of frame; 5.3 side view at x=105; 2.1/16.4/17.4 frame the whole box top from y 45-47 with Dad ~8% in the hatch; glow light 2.5, glow cube almost clear, glowing tutu tinted gold (226,160,110) not white. Sheets qa/fix7.jpg, fix8.jpg.

## Round 5 (2026-12-10): hand pass and 2.1
- 2.1: glow window 1.0, Dad h 34.6 and visible only while the flap is >=40% open; hatch/pedestal framing, Dad ~16% (qa/kk.jpg). Hand pass 5 samples each of 1.4, 1.5, 7.4, 9.1, 12.1, 13.1, 13.2, 13.3, 17.1, 17.2 (qa/hA.jpg, hB.jpg, kk.jpg): hands <= a third of the frame after moving 13.1 back to wf(34,12,150); 13.2 wf(60,50,112) (Sam small on the palm, ~3%); 13.3 closer so Sam reads (~12%).

## Round 6 (2026-12-10): 13.2 / 13.3
- Both use a side-on camera tracking the palm (+x side, 58-62 studs, 14 above / 6 below palm height); right hand curl 0.1 from BT(13,2)+0.6 so the fingers do not cup Sam. Sam stands on the palm in all 10 samples (qa/k2.jpg), hand <= a third of the frame, nothing cut off. Sam is ~4-5% of the frame (the hand is ~7x his height); moving in to reach 8% re-creates the half-frame hand crop. Place saved after the last source change.
