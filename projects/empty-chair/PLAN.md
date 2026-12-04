# Build plan: An Empty Chair Gets Filled At Six 🪑  (projects/empty-chair, WORKFLOW.md §4 step 1)

Script `script.txt` (32 lines, 499 words, ~122 s, user approved 2026-12-02).

## 1. Block and arm
- **B1, arm B** = the v3 package at 3 a day, one arm vs baseline 57.0%. Everything else held; no new kit features (K.*, Framer, DirectorCam unchanged).

## 2. Sets (SET_KEEP = EC, IF, Street)
- **New small module `roblox/src/EC.lua` -> `workspace.Set.EC`** (the only kitchen, RC's, is 20x18 with one chair, no back door and no room for four seats). One continuous space:
  - dining room 36 x 32, walls 34 high with ceiling: a dining table, **five chairs** (Mom left end, Dad right end, Juno back-left, **Sam's chair back-right**, facing the camera side; a spare chair against the wall, used by the sting), **cross-stitch "AN EMPTY CHAIR GETS FILLED AT SIX"** on the back wall above Sam's chair, **wall clock** with settable text (5:57 / 5:58 / 5:59 / 6:00 / 6:01), kitchen counter + fridge + window in one corner, hanging lamp (visible source), rug, shelf with plates, plant.
  - **back door** in the side wall (hinged, tweened open); beyond it a small **night yard** (grass, fence, tree, moon, porch lamp) so the walk out and run back is one space.
  - props: plates, soup bowls, peas on Juno's plate, a pudding cup, spoons.
- **IF bedroom** (line 2). **MN Birch Street** at night (line 4: neighbours' kids standing beside little lit tables, waving).
- Six backgrounds: (1) table + cross-stitch, (2) kitchen corner / dark kitchen, (3) back door, (4) night yard, (5) Sam's bedroom, (6) Birch Street.
- Looks: dinner `if_dinner` (warm, night-indoor, target 45-70), dark kitchen `cal_inside` (35-55), yard `if_street` / `if_midnight`, bedroom `if_bed`, ending dinner `if_dinner`. Frame 1 luma >= 70, faces >= 90.

## 3. Cast and props
| Actor | Outfit / face | Role |
|-------|---------------|------|
| Sam | regular (yellow smiley shirt, orange aviator beanie), faces scared/sad/worried; **never grins** until line 28 | hero |
| Guest | **clone of Sam** (Cast model "Guest", saved in the place), identical clothes | villain |
| Mom, Dad, Juno | regulars | family |
| Kid1..Kid6 | extras on Birch Street, blank faces | the 41 |

**Which Sam is which (sound off):** (a) the Guest wears the `creepy` bold face (huge toothy grin, pin pupils) in every shot until it slips; Sam never smiles; (b) the Guest's skin is one shade greyer/paler; (c) position: the Guest is in the chair under the cross-stitch, Sam stands; (d) Juno stares at the Guest, then at Sam. The Guest's face is set by one helper after every stage, so no line can lose it.

**Half-a-second copy (no kit change):** one helper `copy(t, fn)` runs `fn("Sam")` at t and `fn("Guest")` at t + 0.5 (K.anim / K.pose / K.turn / K.walk already take a name). Camera holds both in a two-shot for lines 16, 19, 21, 22, 23 so the lag is visible.

## 4. Shot list (HEAD = head height % of frame; C = close-up >= 30; react = 52+)
**Frame 1 / first 2 s (§5.0):** hand keys, `linear = true`, subject named. (1a) low three-quarter on the Guest in Sam's chair, grinning at the camera, cross-stitch readable above its head, Mom's shoulder edge in frame, push-in; head 30-38. (1b, by ~1.0 s) Sam beside the table waving frantically, scared C, nobody looking. (1c) wall clock 5:59. First 10 s: a cut every 0.8-1.2 s, each a new framing. Sound hit on frame 1.

| Line | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | Guest eats in Sam's chair; Sam waves beside the table; clock 5:59 | Guest C low (rule above); Sam C waving; insert clock; two-shot Guest + Sam | 34/34/I/18 |
| 2 | (bedroom) Sam shouts, slams the door | C Sam angry; medium Sam shoving the door | 40/22 |
| 3 | Sam stops in the doorway; the Guest in his chair turns | medium Sam entering, shocked; react Guest creepy; two-shot | 25/52/20 |
| 4 | Birch Street at night: kids beside lit tables, waving | street wide with a named front face Kid1 (1 wide of act 1); medium 2 kids; C one kid blank waving; sign "41 CHAIRS" on a lawn board insert | 16/22/38/I |
| 5 | Clock; the family eats; Sam's hand reaches, passes unnoticed | insert clock 6:00; medium table; C Sam worried | I/18/36 |
| 6 | Mom leans to the Guest, smiling, serves | C Mom glee; over-Guest two-shot; react Sam hurt | 36/22/52 |
| 7 | Sam stands at table waving; Dad chews | medium Sam waving; C Dad chewing; medium wide of table | 24/36/18 |
| 8 | Juno stares at the Guest, pushes peas | C Juno suspicious; insert peas; two-shot Juno + Guest | 36/I/22 |
| 9 | Guest looks up, tilts head, grins (punch-in, scare sound) | medium Guest; react Guest | 26/58 |
| 10 | Sam, plan: eyes the Guest's chair | C Sam determined; medium behind the Guest's chair | 36/22 |
| 11 | Clock 5:58; Sam yanks the chair; Guest drops to the floor, screams | insert clock; medium Sam pulling; react Guest scream | I/22/52 |
| 12 | Mom drops the soup, lifts the Guest back, holds it | medium Mom shocked, bowl falls; two-shot Mom holding Guest | 24/28 |
| 13 | Mom keeps holding; Sam watches | C Mom soft; react Sam | 38/52 |
| 14 | Guest winks over Mom's shoulder | two-shot; react Guest wink | 28/55 |
| 15 | Dark kitchen corner: Sam sits on the floor, watches the Guest eat pudding | medium Sam (dark look); medium Guest eating; C Sam noticing | 20/24/38 |
| 16 | Sam waves -> Guest waves 0.5 s later; Sam rubs eyes -> same | two-shot x2 (both whole), C Guest | 18/18/34 |
| 17 | Wall calendar-free: clock; Mom looks past Sam | C Sam; insert clock 6:01 | 38/I |
| 18 | Mom strokes the Guest's head: "my boy" | two-shot Mom + Guest; react Sam | 28/52 |
| 19 | Clock 5:57; Sam steps back; Guest stands up 0.5 s later | insert clock; two-shot side both; C Guest | I/18/34 |
| 20 | Mom asks the Guest; Sam walks to the back door | C Mom worried; medium Sam walking | 36/20 |
| 21 | Guest follows step for step; Sam opens the door | tracking two-shot; medium Sam at door, door swings | 18/22 |
| 22 | 5:59, Sam steps out into the yard, Guest steps out | low medium from the yard on Sam in the lit doorway; two-shot in the yard; C Guest | 22/18/34 |
| 23 | Sam spins and runs in; Guest spins late | medium Sam spin; two-shot Guest still facing away | 24/18 |
| 24 | Sam slides across the tiles, drops into the chair; clock 5:59 | tracking Sam; insert clock; C Sam in chair | 20/I/40 |
| 25 | Clock 6:00; Sam in chair; Guest standing behind | insert clock; medium Sam seated with Guest behind | I/24 |
| 26 | Guest's grin slips; Sam speaks | react Guest (smile gone); C Sam | 55/38 |
| 27 | Guest bursts into steam (flash) | medium Guest steam puff; C Sam | 26/36 |
| 28 | Mom drops her spoon, looks at Sam | C Mom shocked; two-shot | 38/24 |
| 29 | Mom hugs Sam hard, smiling | two-shot hug; react Mom smile | 28/52 |
| 30 | Whole family at a full table, no empty chair | medium table (warm); C Juno | 18/36 |
| 31 | Mom sets one extra place, frowns | medium Mom setting plate; insert plate; C Mom puzzled | 22/I/36 |
| 32 | Clock 6:00; the spare chair scrapes out by itself | insert clock; medium low on the chair sliding; react Sam | I/- /55 |

- Close-ups (HEAD >= 30): about 31 of ~75 beats (>= 20% target; the planner caps close at 35%, so ask `dist` for HEAD about 32).
- Inserts: clock (1, 5, 11, 17, 19, 24, 25, 32: 8 clock shots, different time each, alternate straight and angled; drop any the gate marks as repeated), peas, 41 sign, plate = 11 of 75 (15%, over the 10% target: the clock is the deadline and each shows a new number).
- Crowd wides: 1 (line 4). No tag or prop over a face.

## 5. Risk check
- KIT2 small rooms: room 36x32, camera has 12+ studs of depth; hand keys name `actor` / `focus`; stills before staging.
- JUMP: no two adjacent beats of the same subject at the same size and angle.
- Overlap: seats at 4+ studs apart (K.MIN_GAP 3.8); exact placement with the anchored `near`/`K.sit` helpers from Last Picked.
- Walkers followed (Sam, Guest in 21-24); re-anchor after walks.
- Frozen characters: family eats (arm poses), Guest copies, everyone turns on the word.
- Bold faces: face stills of every named actor from a full pass before "ready" (IMPROVEMENTS rule).
- Wink (line 14): no preset; hide one eye frame and draw a line in the Part; if it does not read on a still, use `sly`.

## 6. Length and take
- 32 lines / 499 words / about 122 s. Take about 125 s + 2 min.

## Review log
- Round 1 (Opus): NOT APPROVED, 8 fixes, all applied (built in Part.lua / EC.lua; they override sections 2-4): frame 1 = both Sams in one depth shot; Sam's wave beside Dad's face (line 7); lag shown in held two-shots, side by side 4.2 studs; double back door; per-actor walk targets; the Guest walks up behind the chair (25); clock shots cut on 5 and 17, line 24 reads 5:59:58; same dinner look on 15-16 with the table lamp turned down; inside doorway for line 3; the extra chair stays hidden until line 31. Fix 6 (grin slip) already works: the slip is a cue inside line 26.
- Approved after the one round (WORKFLOW §1).

## Open issues
- Opus frame review (2026-12-04): not approved; fix round done (faces front-on, win two-shot, yank, door slam, extra chair), then one small patch for shots still broken. Not re-reviewed.
- Last pass before the take: cam_gate fails about 22 of 104 beats (cut-off / blocked: hand keys checked on stills instead, plus wide planner fallbacks). Head >= 30% on 26 of 76 people beats (34%, target 20%); frame 1 head = 0.31 (hat included; the bare face is smaller).
- First 1.5 s, the half-second lag (line 16), the walks 21-24 and the line 2 shout were checked on timed stills. Not checked on video: camera motion, cut timing, sound.
- Line 11.3: a hat edge covers the left of the frame. Line 2.3: Sam half hidden by the door. Some wide table shots (5.2, 6.2) are planner fallbacks.
- The half-second lag is visible only in motion; not yet checked on video.
- Faces: BoldFace refitted inside the head (user complaint: eyes and mouth hung off); Last Picked shipped with the old fit.
- New kit changes under the freeze, all fixes for broken shots: BoldFace fit / no skin patches / teeth; Framer `tight` (head-only check); DirectorCam `trust` (hand-verified key).
