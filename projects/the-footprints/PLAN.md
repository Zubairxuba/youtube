# Build plan: The Footprints  (projects/the-footprints, WORKFLOW.md §4 Step P)

## 1. Step 0 (improvement items)
- **ONE named change (MEASURE): ANIM** = real body animations from `generate_animation` on the classic R15 cast, for actions the words cause.
- Small items built with it: **CHAR (2)** reaction close-ups (per-beat `react = true` override of the head-size guard, about 0.5 of frame height) and **RETAKE** (run the `qa_take.py` checks on the rehearsal camlog before asking "ready"). CHAR (1): one matched bold face per line; no smile on a scary line.
- Kit changes and Play test:
  1. Generate in Edit: `help` (Pip waves both arms, lines 9-10), `flinch` (Mom line 4, Sam line 18), `dive` (Sam's DROP onto the sled only, line 20), `pull` (Leo + Mom haul hand over hand, line 22), `hug` (Mom kneels and hugs, line 26). Store ids in `K.ANIM`.
  2. Test on a still stage in Play before writing the part: each clip plays on the word, blends back, does not fight `K.walk` or the client ACT layer, no arm through body, root stays where placed. Test `help` on the **scaled Pip rig** and `hug` with **all three actors placed**. A clip that fails is replaced by an existing/new pose (logged here).
  3. **Prone ride** (the clip must not stand Sam up): `dive` plays for the drop only; then the root is anchored, `PivotTo` a face-down CFrame on the sled with a held `prone` pose through line 22; `Float` set so it is not logged as sliding. Pip is likewise anchored sitting aboard. Test this move with the rope Beam in Step 0.
  4. `DirectorCam` `MAX_HEAD`: `react` beats allowed to about 0.5; test one beat, whole head and hat inside 9:16.
  5. **Measure the walk step length** at the push speed (foot plant to foot plant) for Sam **and for the scaled Pip rig** before building the footprints; also the left/right foot spacing (prints alternate).
  6. **Sled push:** the sled is anchored and moved by code each frame at a fixed offset ahead of Sam's root at ice height while he walks, with a push pose (`pad` on those beats). Test with the rope.
  7. **Prone tests:** the line 21 hood-grab arm from the prone pose; `full` and `medium` framing on a prone (rotated) rig. Framer assumes a standing actor: if it fails, prone beats get hand keyframes `{u, pos, look, fov}`.

## 2. Sets
- New module `roblox/src/FP.lua` -> `workspace.Set.FP`, own ground far from other sets (origin x 0, z -900). Reuses `MN.house` / `MN.fence` / `MN.lamp` (Birch Street builders, snow-white roofs) and the pines in `ServerStorage.Scenery`. `SET_KEEP = {"FP"}`.
- Contents: Sam's house with porch, door and gate; Pip's house; snow ground (textured Snow material, top y 0.9) built **around** the pond (no snow part under or over the ice); frozen pond (pale blue ice with a dusting, collidable, flat, **top y 0.8**, so no shared height with the snow) with a snow bank rim; snowy pines, fence, lamps, gentle falling snow; entry room with door + lock, window onto the pond side, mat, wall calendar and clock; a blocky dog, a bike and the sled as props.
- **Pond geometry** (s = measured step, expected about 2.2 studs): walk runs along x, screen left to right (camera on -z). Print 1 at the near ice edge; prints 1-30 spaced by s, so print 30 is 29 s from the edge; **pond width about 60 s** (print 30 = halfway, about 130 studs); **Pip 10 studs past print 30**. Sled lines start on whole ice at print 30. The split / open-water zone of line 22 begins 6 studs beyond print 30 on Pip's side, so print 30 and the start of the lines stay on whole ice. Sam's porch is about 20 studs before the near edge; the crowd stands on the near shore, both sides of the print line.
- Footprint sets (toggles): Sam's 30 with number tags 10 / 20 / 30; Pip's tiny ones from his side to where he stands; shoe-only trails beside the dog, the bike and the sled (**no paw, wheel or runner marks anywhere**); crowd prints ending at their toes; two sled lines; next-morning pair (the two lines 3.8+ studs apart, Pip's spaced by Pip's measured step). Prints alternate left/right at the measured foot spacing.
- Sled: 10 long x 3.6 wide (prone Sam about 5.5 plus Pip sitting at the front end, ahead of Sam's head, without overlap). One sled only: it is Leo's, shown by the fence in Leo's yard in lines 6/15, carried by Leo (welded, `K.hold`) when he enters in 16, then pushed by Sam.
- Haul spot: 10 studs from the print line on the far side from the camera (+z), on the near shore, gap in the crowd there. Rope: tied to the sled's rear corner on that side **before** Leo enters; `Beam` sled -> Mom's hand and a second `Beam` Mom's hand -> Leo's hand (line 16-21: sled -> Leo's hand). Return path (22-23) runs diagonally from Pip's spot to the haul spot and stops the sled 3.8+ studs short of Leo and Mom, so it crosses no one and the two long lines do not cover prints 1-29. Every sled shot checked at 4 fps for the Beam crossing a body.
- Line 27 reset: all old prints, crack, open water, floating boot, sled, rope, sled lines and crowd prints removed; Sam in both boots; only the two new-morning print sets appear.
- Room sizes / camera space: outdoors open (two-shots at 4+ studs have room). Entry room 30 x 28 studs, walls 34 high with ceiling (`CanQuery=false`), one actor only; a visible wall lamp by the door, in frame in line 7's full shot (the source of the warm light).
- Light looks (new in `K.LOOKS`, one per story time): `fp_morning` (lines 1-6 and the line 15 memory replay, crisp pale-blue morning), `fp_inside` (7-8, warm lamp + cool window), `fp_noon` (9-14 and 16-26, bright snowy noon, blue sky), `fp_dawn` (27-29, pink-gold dawn). Exposure kept low so snow does not blow out; face fill in all. Target brightness on the finished video 105-118. Shadows on.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | yellow smiley shirt, orange aviator beanie, navy jeans, red snow boots (welded parts) | hero |
| Mom | red beanie, lavender cardigan | stops, then pulls |
| Leo | regular look | brings sled + rope |
| Juno | regular look | plants the loophole |
| Pip (new) | kid clone scaled about 0.7, green puffer shirt, blue hood piece | 4-year-old on the ice |
| 42+ extras | existing kid/adult cast clones, static `K.clientCrowd` | "the whole street" on the shore |

- **Boot continuity:** both boots on in lines 1-6; both off in line 7 (props on the mat) and for line 8 (room, framed with socks); both on again from line 9; the right boot drops into the water as the ice splits in line 22 (framed away from Sam's feet); right foot is a white sock in lines 22-26; both boots on from line 27.
- Text props (each with an `FM_FP_*` focus mark): gate sign "THE SNOW SHOWS TOMORROW" (line 1); notice board "TRIED ANOTHER WAY: 212 / WALKED IT ANYWAY: 212" (5); calendar "TUESDAY" (7, readable in the full shot); clock "12:00" (8); number tags "10" "20" "30" (17, 19); "SCHOOL" arrow sign (28).
- Hand props welded with every part to the root (`K.hold`): mug, rope end.

## 4. Shot list (one row per script line; beats about 1.2-1.5 s)
React = reaction close-up (CHAR). Angle of each beat in brackets. `[ins]` = insert.
| Line | Who does what (to whom / which prop) | Shot size + angle, beat by beat | Inserts | One shot (force)? |
|------|--------------------------------------|---------------------------------|---------|-------------------|
| 1 | Prints appear one by one in fresh snow past the sign; Sam on the porch sees them, jaw drops | [ins] sign + new prints (high) / medium Sam (3q) | 1/2 | no |
| 2 | Sam steps off the porch toward the ice, pointing along the prints | full Sam walking (profile, track) / wide Sam at the ice edge, print line running out onto the pond (high 3q) | 0/2 | no |
| 3 | Sam stops, leans forward, face drops | [ins] print 30 + smooth ice (high, slow push) / medium Sam (low) | 1/2 | no |
| 4 | Mom on the porch sees, `flinch`, mug falls | medium Mom (3q) / full Mom, mug landing in the snow (low) | 0/2 | no |
| 5 | Leo walks up, counts, shakes head | full Leo walk-in (profile) / [ins] notice board (front) / medium Leo (3q) | 1/3 | no |
| 6 | Juno points down at the dog, then at the bike and sled | medium Juno (low) / [ins] dog beside shoe prints only (high) / [ins] bike + sled beside shoe prints only (3q) | 2/3 | no |
| 7 | Sam shuts and locks the door; on "off" both boots slide from his feet onto the mat (tween, no jump) and he steps back in socks | full Sam, calendar TUESDAY + wall lamp (3q) / medium-low Sam, boots coming off onto the mat (low) | 0/2 | no |
| 8 | Sam whips round to the window | [ins] clock 12:00 (front) / close Sam at the window (high) | 1/2 | no |
| 9 | Pip waves both arms on the cracking ice (`help`) | wide pond, Pip centre (front) / full Pip (high) | 0/2 | no |
| 10 | Pip looks back at his tiny prints, then waves | [ins] tiny prints ending at him (high) / medium Pip looking back (3q) | 1/2 | no |
| 11 | Crowd stands at the line; Sam runs out (boots on) and stops beside them | wide crowd (front) / full Sam run-in (profile, track) / [ins] toes and prints ending there (low) | 1/3 | no |
| 12 | Sam looks down at his prints, then up at Pip | [ins] Sam's prints leading to Pip (high) / medium Sam (3q) | 1/2 | no |
| 13 | Mom grabs Sam's sleeve, pulls him back | two-shot grab, `K.together` (profile) / medium Mom (3q) | 0/2 | no |
| 14 | Sam turns to Juno; Juno looks down at the feet and prints (no sled yet) | over-shoulder Sam toward Juno (ots) / two-shot Juno + Sam looking down (profile) | 0/2 | no |
| 15 | **Memory replay** of line 6 (line 6 state, `fp_morning`), same two framings | [ins] dog + shoe prints (high) / [ins] bike + Leo's sled by his fence + shoe prints (3q) | 2/2 | no |
| 16 | Sam points; Leo runs in carrying the sled, rope already tied, stops 3.8+ studs from Sam | two-shot `{Sam, Leo}`, `full`, framed on both end marks (low) | 0/1 | yes |
| 17 | Sam pushes the sled along his prints: **17a walks print 5 -> 11** (passes tag 10); **17b re-placed behind the cut, boot hand-placed on print 20**, one step | full Sam pushing (profile, track) / [ins] boot into print "20" (high) | 1/2 | no |
| 18 | **Sam re-placed at print 25** behind the cut; crack runs under his boot; he freezes, `flinch` arms out | [ins] crack spreading (high) / **React close Sam** (3q) | 1/2 | no |
| 19 | **19a re-placed at print 29, boot hand-placed into "30"**; 19b stands at 30 | [ins] boot filling print "30" (low) / medium Sam (3q) | 1/2 | no |
| 20 | Sam `dive`s flat onto the sled and slides to Pip, rope trailing | full dive + slide (profile, track) | 0/1 | yes |
| 21 | Sam grabs Pip's hood, shouts | two-shot on the sled, hood grab, Pip standing at the sled (profile) / medium Sam alone shouting "Pull!" (low); Pip placed aboard off-frame 0.2 s+ after the cut | 0/2 | no |
| 22 | Leo + Mom `pull` the rope; ice splits behind the sled, boot drops | medium Leo + Mom hauling (3q) / **React close Mom** (3q, second angle side of the pair) / wide: sled, rope, ice opening, boot in the water (high) | 0/3 | no |
| 23 | Sled reaches shore (prone Sam, Pip aboard); two long lines behind | full sled arriving (profile, track) / [ins] two long lines (high) | 1/2 | no |
| 24 | Sam, now sitting (prone -> sitting changed behind insert 24a), lifts the sock foot; Pip hugs his arm | [ins] boot floating in dark water (high) / two-shot Pip + Sam sitting on the sled, sock foot visible (3q) | 1/2 | no |
| 25 | Sam looks back at where the prints end and the lines begin | [ins] print 30 turning into two lines (high, slow push) / **React close Sam** (3q) | 1/2 | no |
| 26 | Mom kneels and hugs both (`hug`) | medium group (front) / close Mom + boys (high) | 0/2 | no |
| 27 | Door opens, Sam steps out to new snow | wide dawn street (front) | 0/1 | yes |
| 28 | Sam looks from his door along the new prints | full Sam in the doorway, prints leading out (3q) / [ins] SCHOOL arrow + prints (high) | 1/2 | no |
| 29 | Tiny prints appear beside them; Sam and Pip walk off together | [ins] tiny prints appearing (high) / full Sam + Pip walking away, side by side (profile, track) | 1/2 | no |

### Face per line (every actor shot; no blank `smile`/`sleepy`, no smile on a scary line)
| Line | Face | Line | Face | Line | Face |
|---|---|---|---|---|---|
| 1 | Sam shocked | 11 | crowd worried; Sam shocked | 21 | Sam angry (shout); Pip cry |
| 2 | Sam worried | 12 | Sam worried -> stare | 22 | **Mom shocked (biggest)**; Leo grimace |
| 3 | Sam uhoh | 13 | Mom scared; Sam shocked | 23 | Sam grimace; Pip scared |
| 4 | Mom shocked | 14 | Sam stare; Juno worried | 24 | Sam smirk; Pip glee |
| 5 | Leo stare | 15 | (inserts) | 25 | **Sam glee (biggest, relief)** |
| 6 | Juno smirk | 16 | Sam angry; Leo shocked | 26 | Mom cry; Sam, Pip glee |
| 7 | Sam suspicious | 17 | Sam grimace | 27 | Sam worried |
| 8 | Sam scared | 18 | **Sam scared/shocked (biggest)** | 28 | Sam glee |
| 9 | Pip cry | 19 | Sam grimace | 29 | Sam, Pip glee |
| 10 | Pip scared | 20 | Sam grimace -> scared | | |

- Inserts: **19 of 59 beats = 32%**. If the timeline gives more beats, add actor shots, never inserts; if fewer, drop an insert before an actor shot (never lines 1, 6 sled, 15, 25).
- No more than two cuts in a row from one angle (checked against the brackets above).
- Moving beats: 2, 3, 11, 17, 20, 23, 25, 29 = 8 of 59 (under 1 in 5). Everything else still, level.
- React close-ups: 18, 22, 25 = 3 of 59.
- Shot 1 shows the rule as text: sign "THE SNOW SHOWS TOMORROW" with prints appearing beside it.

## 5. Risk check
- KIT2 small rooms / text inserts cropped: entry room holds one actor; every text insert has a mark sized to the board, `dist` 1.6+, checked at 4 fps; crowd 42+.
- JUMP near-identical framings: consecutive beats change size by at least one step or change subject; no walker follow ends in a push; walks (2, 5, 11, 17, 29) checked on 4 fps strips.
- Feet / sliding: walkers only with `K.walk`; print spacing from the measured step; sled riders are code-moved with anchored root and `Float`; Pip is moved aboard only off-frame.
- Overlap / camera inside furniture: open snow outdoors; room has only a mat and wall fittings; actors 3.8+ apart (grabs and hugs placed by hand and checked); camlog `[OVERLAP]`/`[SLIDE]` empty or explained.
- Face room (head <= 28%), whole character in frame: only the 3 react beats exceed it; arm-out poses (9, 18, 22) get `pad`.
- Frozen / still characters (ACT, INTERACT): every line above has a body action; 5 generated clips; light snowfall; crowd breathing. `K.noFidget` in every stage.
- Q1 stale frames: state changes (prints, crack, door, sled, boot) at least 0.2 s away from a cut.
- Snow brightness / flat white inserts: prints are dark blue-grey with a raised rim; test stills of prints, ice, dog/bike and the noon look before writing lines.
- Ice floor: flat collidable top at 0.8; no ground part at y 0.5; no two ground parts sharing a height where they overlap.
- D (qa_take safe-region fails on wide flat inserts): print inserts framed on marks smaller than the frame width.
- RETAKE: `qa_take.py` checks on the rehearsal camlog, no "camera inside" or blocked beats, before asking "ready".

## 6. Length and take
- Lines / words / estimated length: 29 / 321 / about 81-90 s (LIMIT 100).
- Take length: about 95 s; user steps away about 4 minutes.

## Review log
- Round 1 (Opus): 11 fixes, all applied: (1) pond/print/Pip geometry from the measured step, ice at its own height, split zone beyond print 30; (2) rope as a Beam, visible 16-23; (3) prone ride after the dive clip; (4) Pip placed aboard off-frame; (5) no sled in line 14; (6) lines 6/15 show shoe prints only beside dog, bike, sled, same framings repeated; (7) boot continuity and line 27 reset; (8) inserts 19/59; (9) crowd 42+; (10) line 13 close-up moved to line 22; (11) Step 0 tests the scaled Pip rig and the three-actor hug. Angles now given per beat.
- Round 2 (Opus): 8 fixes, all applied: (1) Sam re-placed behind insert cuts on prints 5-11 / 20 / 25 / 30, feet hand-placed, prints alternate; (2) sled carried then code-pushed; (3) haul spot off the print line, two rope Beams, diagonal return stopping short; (4) line 16 two-shot; (5) sled size, prone tests, sit-up behind an insert; (6) face per line; (7) line 15 as a morning memory replay, one sled only; (8) boots tween off, visible room lamp, Pip's step measured.
- Approved: **automatically after round 2** (2026-11-29).

## Build changes (2026-11-30, WORKFLOW §4 Step P.5)
- ANIM: 5 generated clips work (help, startle, pull, hug, dive). Added `K.clip` (offset, speed, hold; the client acting layer skips the actor). `fp_dive` is used for the drop only; the ride is `K.prone` + a held `prone` / `proneGrab` pose.
- Walk legs were 2.5x too slow (feet slid): `K.STRIDE.walk` 14 -> 6.5, per-actor `Stride` factor for Pip. Measured step 2.2.
- Geometry: Pip 22 studs past print 30 (the 10-long sled slides up to him); haul spot Mom (34, 12.4), Leo (39.4, 9.0); return path runs at z 7, off the prints; Pip sits behind prone Sam.
- Next-morning prints and the walk head toward the street, not the pond; SCHOOL sign without arrow beside Pip's path.
- Ground and two-shot beats use hand-placed cameras (flat focus marks framed them 25-80 studs away). Angles changed after the frame review (lines 11, 13, 14, 16, 21, 22, 23, 26, 29); line 8 is a medium.
- Rehearsal QA: 60/60 beats logged, 0 FAIL, no OVERLAP / SLIDE / BLOCKER. Opus frame review: 15 faults, fixes applied.

## Post-take changes (2026-11-30)
- 11 beats re-centred from the full-width take (`reframe.py` -> `reframe.json`): 2.2, 3.1, 10.1, 11.1, 16.1, 17.2, 19.1, 20.1, 23.1, 27.1, 28.2.
- **Camera move added in post (§5.1):** on 28.2 the crop pans from -45 to +48 (640ths of the take width) over about 0.8 s, from Sam and the prints to the SCHOOL sign (motivated reveal). 20.1 eases -35 to 0 over 24 frames to keep Sam in frame at the start of the dive.
- One hold: frames 1510-1511 show 1512 (Sam was re-placed just after the cut into 17.2).
- Assembly gamma 1.22 -> 1.01 for the snow (benchmark brightness 119.5, day target 100-118).
- Final: take 1 valid, sync median -0.008 s, -14.0 LUFS on both versions, insert beats 20 of 60 (33%).

## Open issues (fixes not applied, carried to the end report)
- The reviewer saw stills only: walk motion, clip blending and timing are checked on the take.
- Line 11 toe insert reads weakly (legs and prints, not a clear line of toes).
- Line 7 second beat: Sam's head covers part of the TUESDAY calendar (the first beat shows it).
