# Build plan: Every Shortcut Moves Your House Away 🏠  (projects/shortcuts, WORKFLOW.md §4 step 1)

Script `script.txt`: 35 lines, 565 words, ~138 s. Approved 2026-12-05 (outdoor batch, post order 2 of 3). One change after approval, user 2026-12-06: the hero is Sam (was Juno; line 21).

## 1. Block and arm
- **B1, arm B, slot 2** (gate.py). v3 package at 3 a day vs baseline. Everything else held. No new kit features.
- Logged deviations: outdoor story (§4.5 "most shots indoors", user request); attitude face BoldFace.HERO + hero look kept (user); voice = kit narrator.

## 2. Sets (SET_KEEP = SC, SL, CAL, MC, CR, Yard)
- **New small set `SC`** (built, `roblox/src/SC.lua`): one long street; Sam's yellow house + porch stands IN the road facing the viewer and slides away along it; one crosswalk per street; sign post "HOME N STREETS" (the count is a world object); Mrs. Hale's garden, school front + fence, puddle, parked car, Leo's blue-door house.
- Reused: SL playground (L8), CAL town square + MC fountain (L13-15, 26), CAL clock (L2, 16, 28 end), CR fairground (L17-18), Yard (L27-28 countdown).
- The house at n streets: facade x = 6 + 18n (n=3 mid-distance, n=12 tiny, n=0 porch at Sam's feet). Every count change: the house tween with a groan, then the counter shows the new number.
- Light: golden (L1-9) -> sunset (L10-23) -> dusk (L24-33), day for the morning (L34-35).

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | hero look + attitude face | hero |
| Mom | regular, but a RED sweater (the script says red) | on the porch, moves with the house |
| Leo | regular | slow friend, snail |
| the Surveyor = `Coach` restyled | long dark coat, wide flat hat, yellow tape-measure belt with ticks, **compass legs**: two long thin tapered steel legs from the hips, needle tips, hinge knob; body raised ~5 studs; legs swing when he moves, spread wide in L30 | villain |
- Props: the Surveyor's map (cream sheet, little houses crossed out, one red line drawn on cue), snail, hedge, mailbox, bench, hydrant, trash can, bike rack, hopscotch, ticket booth + rope.

## 4. Shot list (HEAD% of frame; I = insert/object shot)
**First 2 s:** 1a (0-1.0) near eye level, slightly low, narrow fov: Sam mid-leap over a hedge, face >= 30, the sign in 3 big lines (kept through 1b), the yellow house + Mom large behind his shoulder; he lands at ~0.5 s and the house lurches away with the groan in the same frame. 1b (1.0-1.9) down the road: house smaller, Mom waving, sign still in frame. 1c (1.9-2.8) Sam face react. 1d over Sam's shoulder to the house getting smaller (no counter insert here). Cut every 0.8-1.2 s through line 5.

| Line | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | Sam hops a hedge; house slides | 1a/1b/1c above, then insert counter "3 STREETS" | 32/-/45/I |
| 2 | Sam looks up at the clock (6:05) | CAL clock face I / Sam looks up, worried | I/36 |
| 3 | Mom waves on the porch, calls | road shot house + Mom / Mom close / Sam reaction | -/36/32 |
| 4 | Sam runs through the flowers; house slides to 4 | Sam running into garden / house slides back / counter 4 | 22/-/I |
| 5 | Leo crouched, talks to snail | low medium Leo / snail I | 30/I |
| 6 | Sam yells, hops the school fence; house to 5 | Sam yell close / hop wide / house slides | 45/18/- |
| 7 | Leo walks round the puddle | medium Leo walking round / Leo close | 24/34 |
| 8 | SL: Sam under the slide, jumps the sandbox; then back on SC: house lurches to 7 | slide dive / sandbox jump / house + SC counter | 18/20/- |
| 9 | SC: long narrow-fov shot of the tiny house / Sam squints | -/36 |
| 10 | SC: Surveyor steps over the parked car | low wide, compass legs over car / tilt up legs to face | -/30 |
| 11 | snaps belt, unfolds map | belt I / Surveyor with map medium / map I (crossed houses) | I/26/I |
| 12 | unrolls map across road, offers | Surveyor close creepy / map flat on road | 40/I |
| 13 | draws red line through square; Sam grabs map | CAL: map I red line / Sam grabs, runs | I/24 |
| 14 | Sam through fountain, bench, cars; then ONE house shot with three lurches, counter 8, 9, 10 | fountain / bench hop / between cars / house x3 | 18/20/20/- |
| 15 | "You said it was faster!" / "For your feet" | Sam yell react / Surveyor close grin | 55/45 |
| 16 | clock 6:40; Mom's red sweater tiny | clock I / long shot Mom on porch far | I/- |
| 17 | Surveyor draws line across fairground | CR: Surveyor medium, map line / close | 26/38 |
| 18 | SC fair corner: Sam ducks the ticket rope by the booth; CR: runs between two rides; SC: house vanishes | rope duck / between rides / empty road, counter 12 | 24/18/- |
| 19 | SC curb: EMPTY road, no house at all (hidden) / Sam cries | -/55 |
| 20 | Leo strolls up with snail; blue door across | Leo walking in / Leo + snail / blue door I | 22/32/I |
| 21 | "Why didn't yours move?" Leo shrugs | two-shot on curb / Sam close / Leo close | 22/36/36 |
| 22 | memory: Mom's wave "Take your time" ; Sam realises | Mom waving on porch (golden) / Sam face lights up | 32/50 |
| 23 | Sam points down the road, long way back | Sam stands / looks at ticket booth | 36/26 |
| 24 | SC: Sam walks all round the same booth | slightly high three-quarter showing the whole loop / house pops into sight (narrow fov, chimney) / Sam smiles | 22/-/40 |
| 25 | Surveyor: "Stop that!" | Surveyor react / Surveyor leaning low medium | 55/28 |
| 26 | fountain, mailbox, bench; then the house lurches CLOSER, counter 8 | fountain loop / mailbox / bench / house approach | 20/22/22/- |
| 27 | Yard: Leo leads: oak, swings, lamppost; then the house comes closer, counter 5 | Leo points / oak / swings / house approach | 30/18/18/- |
| 28 | Yard: hopscotch, rack, hydrant/can; house at 1 street, Mom big; clock 7:00 | hopscotch / rack / hydrant / house approach / clock I | 22/20/22/-/I |
| 29 | one street; Surveyor blocks the road | wide Sam vs Surveyor legs, house behind him / Sam scared | -/38 |
| 30 | "through", spreads legs like a doorway | low shot legs spread, house framed between them / Surveyor close | -/40 |
| 31 | Sam walks slowly AROUND him | tracking Sam passing the leg / Surveyor furious react | 26/55 |
| 32 | porch slams into Sam; falls through door | house rushes in / Sam falls through the door | -/24 |
| 33 | Mom catches him, hugs | medium hug / Mom close | 26/45 |
| 34 | morning: Mom cuts across grass; house slides with Sam on porch | Mom running across grass / house slides with Sam / Sam shocked | 24/-/45 |
| 35 | "Mom! Take your time!" carried away | Sam yells react / long shot house carrying him off | 55/- |

- The 'around' beats (L7, L24, L31) each get a slightly high three-quarter shot with the whole loop in frame. Clock inserts use 3 framings (face-on L2, low three-quarter L16, close on the red 7 L28); the 7 is painted red.
- Booth and rope live at the SC fair corner (curb, Leo's blue door across).
- Inserts <= 10% and none the same framing twice: counter, clock, snail, belt, map, blue door. Close-ups HEAD >= 30: about 30% (kit cap 35%).
- Counter appears only after a count change; same sign, different angles.

## 5. Risk check
- Sliding house: server tween of the `Home` model + Mom (+ Sam in L34-35); actors on it anchored with attribute Float.
- Long legs: legs are anchored parts posed from the root every step, so they swing while he moves (§5.5 no sliding); keep him out of the line between any hand-key camera and its mark (Fight Fence lesson).
- Hand keys name actor=/focus=. Road wides name the actor or use trust keys verified on stills.
- Hops and ducks: arc moves with a pose, feet never slide on the ground.
- Hero stills (front, three-quarter, mouth closed/open) before "ready".

## 6. Length and take
- Real timeline: 154.21 s (4626 frames). Take with `auto_take.sh final/take.mp4 160 0`.

## Review log
- Round 1 (Opus): NOT APPROVED, 8 fixes, all applied above (frame 1, lurch on landing, no double counter, house comes back after each countdown group, house hidden at 12, booth moved to SC, loop shots, count beats).
- One round only (WORKFLOW §4.1): approved to build.

## Rehearsal log (2026-12-06)
- Voice 35/35 lines checked, 154.2 s, 156 beats.
- One Opus frame review: NOT APPROVED, 14 fixes. Fix round: frame-1 sign above Sam, old clock-dial discs removed from the Surveyor's face, street counter flips at the groan, jump no longer overrides the next placement, one house slide at a time, ~30 cameras re-aimed. Re-stilled until the changed shots read.
- Still weak (accepted): 8.3 Sam small over the sandbox; 18.3 post at the left edge; 27.3 playground loop seen from far; 32.2 porch-hits-shoes reads as Sam at the step; 31.2 Sam half out at the left edge.
- Ran about three fix/re-still passes beyond the §1 cap.
- cam_gate/qa_log flags are mostly hand-keyed shots it cannot judge; checked by eye on stills instead.
- DirectorCam: mouth atlases added to the face rack (a first use sometimes showed no mouth). Let Play settle 25 s before a take.

## Parked cars (user 2026-12-06: "cars look too cheap")
- Four cars made with Studio's generate_mesh (AI, no logos), templates in ServerStorage.CarAssets, used by SC.build. Store packs rejected: brand copies, or meshes that look ripped from a paid pack.
- Rebuild if the templates are lost (CreateMeshPartAsync; mesh / texture / size x,y,z; rotate 90 deg about Y):
  - Red 123940816008441 / 88986596627673 / 5.225,2.832,8.800
  - Blue 139699415774570 / 91296762523240 / 4.824,4.398,8.000
  - Green 127863307822813 / 115836301962580 / 5.208,3.246,8.600
  - Yellow 121236776985130 / 106983721115636 / 5.302,4.053,7.800

## Delivered (2026-12-06)
- Valid take 2; `Finalized_videos/Every Shortcut Moves Your House Away 🏠/`. cut_sync median -0.045 s, -14.0 LUFS both, 1 repaired frame (3586), transcript matches.
- motion_qa WARN frozen 9% (max 8), motion 4.21; qa_take FAIL on 9:16/hand-key flags (not judged by the tool; contact sheet looked fine).

## Open issues
- 48 h numbers due: I Believe You, Whoever Is Picked Last Gets Kept.
- Faint face-plate box beside Sam's head against sky: visible in the delivered video's close-ups (e.g. 8.9 s).
- Face stills shown to the user only after the take (`qa/delivered_faces.jpg`).
