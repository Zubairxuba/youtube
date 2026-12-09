# Visual gap: ours vs two ride videos (2026-12-08, block B3)
Picture: ours_top_reference_bottom.jpg (ours: Heavy Secret, Ignored All Day; reference: ItsBaseplate "Keep Sliding", "Keep Skiing").
Evidence is two reference videos and no retention data. Test stays: B3 stayed % vs the 58.3 baseline.
User 2026-12-08: short scripts approved; DO NOT BUILD videos until visuals, backgrounds and environments are better.

Keep: our faces (bigger and clearer than theirs).
Gaps:
1. Depth: theirs run to a horizon; ours stop at a wall.
2. Crowd: dozens receding vs one or two people.
3. Threat size: fills half the frame in theirs.
4. One colour palette per world; ours are mixed beige walls and props.
5. Sky and haze; ours are mostly interiors or flat grey outdoors.

## Look test (next step, needs Studio; stills only, no video)
One world per story, built once, approved from stills:
- Pushing: mountain road, bright morning, then night at the summit ("Tonight"), town lights beyond.
- Climbing: grey smoke and furnace glow, clearing to green meadow and blue sky.
- Pedaling: road high above clouds, blue sky, one big red mouth.
Each: sky + haze, near/middle/far layers, crowd (check frame rate), the threat large, the approved store assets
(strip scripts and sounds, back up Stage_v1.rbxl first). Pushing first.

## Rules still to change for B3
The B3 bullet already allows one outdoor ride set. Left: camera "Level" (WORKFLOW 5.2) and one crowd wide per act (4);
approving the look-test stills approves high crowd shots. Brightness ANSWERED (user 2026-12-08): follow the script. Day moments may be as bright as the reference,
night and smoke moments dark; faces stay readable.
qa_take.py only prints the camera-angle share; it does not fail on it.
Note: B3 changes length, story type and look together, so its result cannot say which one mattered.

## Pushing look test (2026-12-08, stills only; AWAITING the user's OK)
Pictures: pushing_looktest.jpg, pushing_vs_reference.jpg. Rebuild: roblox/src/b3_assets_insert.lua (if
ServerStorage.B3Assets is missing), then require(ReplicatedStorage.B3P).build(); cameras and lights = B3P.shot(1-4).
Open: no KEEP PUSHING sign yet (text did not render in Edit captures); summit still is the weakest (dark, stone blends);
crowd beyond the front row is plain block stand-ins; nothing moves yet; frame rate NOT measured (Play removed the set
because it is not in SET_KEEP, and the window read a flat 15 fps); the place was not saved. SAVED 2026-12-08 15:49 (a stale Stage_v1.rbxl.lock had
blocked saving; moved aside, user: save it yourself).
Also open: in the 9:16 crop the opening still cuts the eyes' outer edges; at the summit a green mountain fills the top. Climbing and Pedaling worlds wait for the OK.

FIXES RUN AND CHECKED 2026-12-08 (stills): both eyes inside 9:16; sign readable (one post behind Sam's head);
236 real avatars, 16 looks (P.REAL_ROWS; lighten() strips rig objects); summit shows night sky and the lit town; eyes
seated in three-quarter view. Play test: 60 fps (the cap) in crowd wide, opening close and the old street, still scene,
no recording running. Place saved 17:05 (backup Stage_v1_before_b3-fixes_20261208.rbxl); the set is rebuilt from B3P.
STILL WEAK: summit is dim and the stone's face is not seen from above; nothing moves yet.
Speed-test recipe: move ReplicatedStorage.Parts children aside BEFORE Play (reparenting the set during Play froze the
client), then put them back.

## Sound (user 2026-12-08: "i think this is the weak point in our videos")
Heavy Secret: 45 cues over 154 s from only 10 sounds (icecrack 11, bolt 8). sfx_library/sonniss and freesound_cc0 are empty.
2026-12-08 (user: "download it"): GDC 2026 bundle unpacked (see roblox/KIT.md K9); zips verified and moved to the Trash (user 2026-12-08);
licence v2.0 read: commercial, no credit, never resell the sounds, never use for AI training.
Before the Keep Pushing build: unpack audio only into sfx_library/sonniss/ and index it,
write a sound list for the script (bed per time of day, crowd and feet, the stone's rumble and voice, action hits,
silence before the twist), then show the user a short sound sample to approve.

Sound sample: python3 projects/keep-pushing/sound_sample.py -> sfx_library/samples/keep_pushing_sound_sample.m4a (not heard yet).
MISSING in this bundle: stone grinding/rolling (stand-in: a metal box drag, pitched down), feet on gravel or dirt,
a group effort/grunting (only one male panting file), logs rolling. Crowd walla is Spanish speech.

Sign (user 2026-12-09: old plank "did'nt seems premium"; then "use the recommeded one"): P.SIGN = "gold" (default).
Run 2026-12-09 at 3.2 x 1.3 studs: readable, clear of eyes and Sam, margin in 9:16; place saved (backup
Stage_v1_before_sign_20261209.rbxl); pictures rebuilt.

LOOK APPROVED by the user 2026-12-09 ("yes it looks good"), including the high crowd shots.

## Climbing look test (2026-12-09, stills only; AWAITING the user's OK)
Picture: climbing_looktest.jpg. Module: roblox/src/B3C.lua (build(), stage(1-4) = scene, camera, light; restore() before a
save). It shares B3P.kit (people, crowd stand-ins, sign board); Pushing rebuilds with the same instance count (60756).
The stair is separate step models (attribute I) so Step 2 can scroll them. Wheels and stair are built from parts; the
shortlisted saw-blade, stair and cliff models (G8 G9 G14 G25 R23) were not used. Place saved; backup
roblox/Stage_v1_before_keep-climbing_20261209.rbxl.
Open: nothing moves; frame rate NOT measured; SET_KEEP, B3A and DirectorCam not pushed yet (Step 2). The roller teeth are
not visible in the opening, only the wheels. Smoke is ParticleEmitters (shows in Edit; check cost in Play). Sam's
"scared" face reads mild. PLAN: "bit his shoelace off" is a tiny prop: show it big (the whole shoe).

## Rocking look test (2026-12-09, stills only; user said "approved"; video built and delivered 2026-12-09)
Picture: rocking_looktest.jpg. Module: roblox/src/B3R.lua (build(), stage(1-4) = scene, returns camera; restore() before a
save). Re-grab: stage(n) + set the camera in Edit, then projects/keep-rocking/looktest.py n (and `sheet`). Built from parts:
square, houses, church, cradle, 9 ropes, giant baby (classic Head mesh + BoldFace, so its face can change), 3-wide fists.
Shared B3P kit, B3Assets mountains, trees, lamps, clouds. Place saved; backup roblox/Stage_v1_before_keep-rocking_20261209.rbxl.
Open: nothing moves; frame rate NOT measured (about 300 haulers, 39k instances); SET_KEEP, B3A/B3S and the Part not done
(Step 2). Far rows are block stand-ins with dot eyes. Only the opening has Sam's hand on the rope; other haulers' hands are
not checked close. The ending (town inside the cradle, baby on the ropes, Juno) is not built yet.
Traps for Step 2: (1) BoldFace.apply clears the gui, so a face change in Play wipes the baby's cheeks and soft brows: move
that styling into a function and call it after every apply. (2) The "joy" preset lives only in B3R's private clone of
BoldFace: K.face(..., "joy") would fall back to neutral; move it into BoldFace.lua or pass it. (3) No house is within the
fist's reach (houses at x +-63, fist about +-30): lines 2 and 4 ("as big as a house", "bigger than our doors") need one
near the cradle. (4) The open-mouth joy face is not yet checked from three-quarter view.

## Pedaling look test (2026-12-09, stills only; AWAITING the user's OK)
Pictures: pedaling_looktest.jpg (4 stills, 9:16), pedaling_looktest_wide.jpg (stills 2-4 wide). Module: roblox/src/B3B.lua
(build(), stage(1-4) = scene + light, returns camera; restore() before a save). Re-grab: stage(n), set the camera in Edit, front Studio
(show_studio.sh, Mac idle), projects/keep-pedaling/looktest.py n | sheet | wides. Backup roblox/Stage_v1_before_keep-pedaling_20261209.rbxl; place saved.
Built from parts: road (arm A, hairpin R 70, arm B at x 140, stone piers into the clouds), cloud sea + mountains + sky clouds,
the Mouth (no eyes; lips, teeth, tongue; size s doubles about the lower lip), its long fat tail (spline of balls, tip beside arm B),
one bike from parts cloned 200 times (real avatars from the kit, guessed seated pose). Opening: Sam face-on, sign above him, Mouth behind.
Open: nothing moves; frame rate NOT measured (52k instances); seated pose, hands on bars and feet on pedals are guessed (Step 2: solve
joints from the rig); Juno shows no hair in the front view; SET_KEEP, B3A/B3BM motion and the Part not done; stills 2-3 show the Mouth
grown about its lower lip, tail only in still 4; Studio's view gizmo shows in the wide grabs, not in the 9:16 crops.
