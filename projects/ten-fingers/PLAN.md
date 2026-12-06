# Build plan: Never Let Ten Fingers Point At You ☝️  (projects/ten-fingers, WORKFLOW.md §4 step 1)

Script `script.txt`: 34 lines, 534 words, ~146 s. Approved 2026-12-05 (outdoor batch, post order 3 of 3). Stills approved by the user 2026-12-06 (`reference/ten_fingers/`): Sam attitude faces, the Counter, Mrs. Hale's greenhouse.

## 1. Block and arm (gate.py)
- **B1, arm B, slot 3** (v3 package at 3 a day vs baseline). Everything else held. No new kit features.
- Logged deviations: outdoor story (§4.5 "most shots indoors", user request); attitude face `BoldFace.HERO` + hero look (user); voice = kit narrator, 220 wpm.

## 2. Sets (SET_KEEP = MN, LM, YD, SL, CAL + new `TFProps`)
- Reused: **MN+LM Birch Street** (L1-10 and L34 first half), **YD school yard fence** (L11), **SL playground tube slide** (L12-17), **CAL town square** (L18-33 and L34 second half).
- New, small, built (`roblox/src/TFProps.lua`): **Mrs. Hale's greenhouse** (on Birch Street beside Sam's steps, ball in the glass, glass tinted green to match the shards in Leo's shoes), **the Counter** (plain-parts rig, see section 3).
- World text: the rule sign "NEVER LET TEN FINGERS POINT AT YOU" is a wooden board on Hale's fence post, 3 lines. The count lives on a **chalk tally board** by the steps and on a **square board listing names** (SAM / LEO) in CAL: 6 -> 7 -> 9 -> "LEO 10" -> 1/9 -> 4, so the numbers read sound-off. No floating counters.
- Mailbox: steel with a flag; when fingers hit it, it rocks and the flag jumps (visible plant).
- Light: morning gold (L1-10, incl. L6 sun over the roofs), bright overcast school (L11 only), low orange afternoon (L12-17), sunset red (L18-32), dusk (L33-34). Targets: day 60-80, dusk 35-60, faces readable.
- Tube (SL, L13-17): the near half hidden (Transparency 1, CanQuery false) or shot through the open mouth; L17 is the snap_zoom scare. L18 bridge: Sam exits the tube with CAL's clock visible, Leo climbs out behind him. Check the tube holds Sam and Leo together.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | hero look + attitude face (BoldFace.HERO) | hero |
| Leo | regular | best friend, glass in shoes |
| Mom | regular (red beanie, lavender cardigan) | yanks Sam behind the mailbox, steps in |
| Hale | regular | Mrs. Hale, first pointer, takes two |
| Counter | `TFProps.counter`: anchored parts; long arm is its own part rotating about the shoulder; legs hinge for a step bob | villain |
| Pointers | `OK1-OK9` extras (reused) | neighbours, school girl, two dads |
- Props: soccer ball (greenhouse glass), mailbox (planted), tube slide (SL), tally and names boards, glass shards in Leo's shoes.
- **Pointing pose**: a held clip (`K.clip "fp_point"`, `hold = true`, so the ACT layer skips that actor and close shots keep the arm), or a server-side Motor6D with the actor excluded from ACT. A 0.25x0.25x0.7 finger part welded to RightHand (classic hands have no fingers). Pointers turn the WHOLE body (anchored root yaw tween) so the locked arm tracks Sam; keep 3.2+ studs between pointers who turn (arm + finger ~3 studs).
- Counter: never slides (§5.5): step bob on every move; fingertip stays 2+ studs from anyone and he never touches anyone on screen; keep him off the line between a hand-key camera and its mark. **Take a front-face still before L7, L10, L17.**

## 4. Shot list (HEAD% of frame; I = insert)
**First 2 s:** 1a (0-1.0): slightly low, push-in on Sam on the steps, face ~30%, the board in the top third behind his head in 3 lines ("NEVER LET TEN / FINGERS / POINT AT YOU", letters >= 6% of frame height), Hale's finger entering from lower left aimed at him; Sam flinches back up a step on frame 1; sound hit on the first word. 1b (1.0-1.9): act 1's ONE crowd wide over Sam's shoulder, six arms pointing, Hale named as the nearest face. 1c: Sam's face (react 55). 1d: tally board "6" (insert). Cut every 0.8-1.2 s through line 5.

| Line | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | Sam on steps, six arms point; tally 6 | 1a/1b/1c/1d above | 30/-/55/I |
| 2 | Sam stares at the smashed greenhouse, ball in the green glass | greenhouse medium / ball in glass (insert) | -/I |
| 3 | Hale points, arm goes stiff | Hale close, arm locks / Sam reaction | 38/36 |
| 4 | five neighbours point, arms lock | neighbour single, arm locks / second neighbour single | 34/34 |
| 5 | Sam shouts; walks down steps, fingers follow (pointers turn whole body) | Sam yell react / low track down steps | 55/24 |
| 6 | morning gold: Sam squints at the sun over the roofs | Sam squint medium / roofs and sun behind him | 30/24 |
| 7 | the Counter at the end of the street, thin pole | long shot, then low up the Counter, no eyes, hat | -/30 |
| 8 | raises the long arm, taps the air | low medium Counter / counting finger (insert) | 26/I |
| 9 | Mom yanks Sam behind the mailbox; fingers clang, mailbox rocks, flag jumps | Mom grabs Sam / mailbox hit (insert) | 30/I |
| 10 | Counter speaks | Counter close, mouth seam, hat | 40 |
| 11 | YD: school girl at the fence points; seven arms | girl close pointing / over-shoulder of Sam, seven arms outside the fence | 30/24 |
| 12 | SL: two dads on benches point; nine arms (board in background) | dads medium pointing / Sam's face | 24/34 |
| 13 | Sam hides in the tube slide | Sam climbs into the tube / inside face, knees up (react) | 20/55 |
| 14 | Leo crawls in, "I believe you" | Leo enters tube / two-shot in tube / Leo close | 24/30/36 |
| 15 | Sam sees Leo's shoes: green glass | shoe insert (the one shoe insert) / Sam realises (react) | I/55 |
| 16 | "You did it" / "I never said I didn't" | Sam accuse close / Leo pale close | 40/40 |
| 17 | Counter's face fills the tube end (snap_zoom) | Counter face in the tube mouth / Sam | 55/40 |
| 18 | Sam exits the tube (CAL clock in view, Leo climbs out behind), scrambles into the square, yells "It was Leo!" | Sam and Leo out of the tube / Sam yell react | 22/55 |
| 19 | Sam points; his arm locks | Sam pointing close / medium of the locked arm, finger at Leo | 40/26 |
| 20 | neighbours' fingers swing to Leo (whole-body turns) | crowd wide, named front face Hale (act 2's one wide) / Leo close | 18/38 |
| 21 | nine fingers; mine made ten | square board "LEO 10" insert / Sam horror (react) | I/55 |
| 22 | sun almost down; Counter walks to Leo (step bob, waist-up) | waist-up Counter walking / two-shot Counter reaching for Leo | 30/26 |
| 23 | Sam pulls at his own elbow, it won't move | arm tug close / Sam strain | 26/40 |
| 24 | Leo cries, "Sam?" glass crunches | Leo close, tears, shoes in frame / Leo react | 40/40 |
| 25 | "feet still worked" | Sam looks down / low medium of Sam stepping | 30/24 |
| 26 | Sam walks in front of Leo, arm behind | tracking Sam steps in / over-shoulder Leo behind | 24/30 |
| 27 | nine fingers hit Sam's chest; same angle as L9, Sam jolts (fp_startle), board 1/9 | over-shoulder from behind Leo past Sam's back, 3 arms in frame / Sam determined | 24/40 |
| 28 | Counter: "Move" / "I'm not moving" | Counter close hiss / Sam determined close | 40/40 |
| 29 | Mom runs in, steps in front of four; four land on her | Mom runs / fingers hit Mom | 22/36 |
| 30 | Hale walks over slow, takes two | Hale walks / Hale takes two close | 22/38 |
| 31 | girl takes one, dad two; nobody above four (board 4 in the background) | girl takes one / dad takes two | 28/28 |
| 32 | Counter counts twice, finger shakes | Counter close, finger trembles / Sam and Leo two-shot | 40/30 |
| 33 | sun down; arms fall; Leo: sorry about the greenhouse | arms fall wide (act 3's ONE wide, Mom named) / Leo close | -/40 |
| 34 | Birch Street greenhouse at dusk, cat walks out past a broken pane with a flowerpot; then CAL group, arms at sides, one person half-raises an arm and lowers it | greenhouse wide / CAL group | -/- |
- Close-ups (HEAD >= 30): keep <= 35% of ~62 shots (kit caps normal shots at 40, react 52-60); recount after the camera pass.
- **Inserts, final list (6, none repeated):** L1d tally "6", L2 ball in green glass, L8 counting finger, L9 mailbox clang, L15 glass in shoes, L21 board "LEO 10". Crowd wides: act 1 = 1b (Hale), act 2 = L20 (Hale), act 3 = L33 (Mom).
- Shot 1 shows the rule as text on the board; no tag or prop over a face.

## 5. Risk check
- KIT2 small rooms / text inserts cropped: outdoor sets; boards are large world props with FM_ marks.
- JUMP near-identical framings: pointer rows shot from three angles (front, over-shoulder, high).
- Overlap: Counter's 12-stud arm must not clip walls or actors; his marks 14+ studs from any wall; L17 shows the face only.
- Camera behind the Counter's arm (Fight Fence lesson): keep the villain out of the line between a hand-key camera and its mark.
- Push-in on every shot; head <= 40%, reactions 50-65%; head inside frame.
- Frozen characters: pointers are a locked pose by design, but they turn their whole body to follow Sam; Sam, Leo, Mom always do a caused action.
- Open IMPROVEMENTS rows: CAM close-ups ~10% (target 20%); frozen 8-14%; face-plate box beside heads against sky (keep faces off bright sky).
- New things: the pointing pose and the Counter; stills approved, pose not yet seen.

## 6. Length and take
- 34 lines / 534 words / ~146 s. Take ~150 s + lead.

## Review log
- Round 1 (Opus): NOT APPROVED, 13 fixes (frame-1 layout, one wide per act, held pointing clip + finger part, whole-body turns, Counter walk and arm hinge, 6 inserts, HEAD caps, wides, light map, visible mailbox plant, tube camera, L18 bridge, L34 one place). All applied above. No second round (WORKFLOW §4: one round).

## Open issues (carried to the end report)
- Greenhouse ball patches in `TFProps.lua` differ from the approved still (fix of the lab's floating blobs); the Counter's front face was never captured.
- The pointing pose is not yet built or seen.
