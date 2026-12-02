# Build plan: Whoever Is Picked Last Gets Kept 🏐  (projects/last-picked, WORKFLOW.md §4 step 1)

Script `script.txt` (35 lines, 514 words, ~125 s, user approved 2026-12-02). Title in `title.txt`; alt "In This Town, The Last Pick Gets Kept 🏐".

## 1. Block and arm
- **B1, arm B, slot 1 (12:00 PKT)** = the v3 package at 3 a day, one arm vs baseline 57.0%. Pass: median >= 62 or one video >= 70% / >= 5K views.
- This video also carries: **camera v4 proof** (head >= 30% on >= 20% of beats, no cut-off / empty / face-covered beat), **bold faces + big heads Play check** (only named actors get HeadScale 1.35; extras small), moodier light (indoor day 60-80, night 35-60, first-2-s luma >= 70, face luma >= 90). Production otherwise frozen: no new kit features, one small set module `LP.lua`.

## 2. Sets (SET_KEEP = Yard, LP, SL (bench only), IF)
- **Reused `YD` school yard** (asphalt 100 x 70, hedge walls, school facade at local z -33, doors, tables at z 12, oak (20, 4)). Camera side -z; screen-right = -x.
- **New `LP.lua` -> `workspace.Set.LP` (small):** a painted wooden **fence** along the east edge (x 24, z -6..22, 3.2 studs high, 16 boards) with the **rule sign** on a board above it at y 6.5-9.5, `WHOEVER IS PICKED LAST GETS KEPT` in 3 lines, cream on dark red, readable at phone size; **the bench row** (one long bench, 12 seats, x 30..34, z -4..14; seat 12 empty until line 30); **ball bag** (net sack + 3 balls, welded for `K.hold`); **11 number shirts** (decals on Kid shirts, numbers 1-11) via cast outfits applied at runtime; **a teams line** painted on the asphalt; **a pudding cup** prop; **whistle** prop (hand, then neck); **"12" decal** swap for Coach's chest.
- **Coach look:** two stopwatch faces via `K.boldFace` custom preset (round white dials, ticking second hand rotates, red when happy) - uses existing BoldFace; if the preset is missing, a decal pair on the face part (no new kit feature).
- Places (>= 6, most shots outdoors-yard = one light; interiors where story allows): (1) fence line + sign, (2) mid-court captains' spot, (3) bench row, (4) school doors / corridor glass (lines 7-8 flash: Leo's empty desk seen through a window; or IF bedroom for line 9 inset: Leo in bed, fever), (5) lunch tables (pudding, line 15), (6) IF bedroom (Leo, line 9; Leo back, 33), (7) SL playground bench far shot not used. **Rule honest note:** the story is a school-yard story; interiors = Leo's bedroom (9), school corridor glass (7-8). Rest is the yard with 5 camera zones.
- Light: `K.LOOKS` overcast-late-afternoon (3 pm Friday), soft low sun, warm; shadows on, `sunOff()`; Leo's room warm lamp. Day target 60-80; the bench row slightly darker (threat). Frame 1 luma >= 70 after gamma.

## 3. Cast and props
| Actor | Outfit | Role / HEAD |
|-------|--------|------|
| Juno | hero bold: **mustard-yellow hoodie**, red hair ribbon (nobody else wears yellow) | hero, big head, in beats of her lines |
| Leo | regular (blue tee) | sick cameo line 8-9 (bed), 33 |
| Dez, Rina | `Kid1`, `Kid2` as captains: Dez a green bib, Rina a purple bib | captains |
| Tobias | `Kid3`, small (attr Stride), untied shoelace prop (loose lace part) | the last kid |
| Coach | `Hale` clone: grey tracksuit, whistle, stopwatch faces | villain |
| Bench kids x11 | `Kid4..Kid14` with number shirts 1-11, still, breathing via `K.clientCrowd` | the kept |
| Fence kids | `W1..W16` (16 then fewer) | the line against the fence, leave in groups |
| Girl on bench | `Kid5` | "Is it still Friday?" |
- Props with text: sign (FM_LP_SIGN), number shirts, "12". FM marks: FM_LP_SIGN, FM_LP_BENCH, FM_LP_STOPW (Coach face), FM_LP_PUDDING, FM_LP_SHOELACE, FM_LP_WHISTLE, FM_LP_BAG.

## 4. Shot list
**Frame 1 / first 10 s (hard gate §5.0).** Shot 1 (line 1, hand keys `linear = true`, subject named): low three-quarter, eye 2.2 studs, from (13, -8) pushing to (15, -5.5) in 1.7 s, Juno at the far end of the line against the fence, face filling >= 30% of frame height, `worried`; Coach walks in from frame-left toward the line (stopwatch faces visible, ticking sound, the first whistle on frame 1); sign upper third inside the centre strip, bench with still kids behind. Kids on the line shuffle (arms hug elbows). First 10 s (lines 1-4): a cut every 0.8-1.2 s, each a new size/angle. Compare with `reference/first_frames/compare_sheet.jpg` at 0.0 / 0.5 / 1.5 s.

HEAD target = head height % of frame. Close-ups (>= 30) marked C. Inserts marked I.

| Line | Who does what | Shots (size + angle, face) | HEAD | Insert |
|---|---|---|---|---|
| 1 | Juno at line end, arms hugging herself; Coach strides in; sign above | (a) low 3/4 push on Juno, worried C; (b) over-shoulder Coach's stopwatch face (scared Juno blurred); (c) tilt-up to sign | 38/ 20/ 12 | sign |
| 2 | Coach's stopwatches tick; he checks one dial, stands facing the line | (a) C Coach's face, both dials ticking; (b) medium low Coach wide stance, kids behind | 45 / 22 | no |
| 3 | Dez and Rina point and pick; last kid left walks to bench | (a) two-shot captains pointing, side; (b) tracking medium of a small kid walking to bench | 18 / 15 | no |
| 4 | 30 kids -> 19: a painted tally board on the fence reads 30 crossed to 19 (world text) | (a) insert tally; (b) wide-low of the empty yard half (cap 1 wide per act, front face Juno 15) | I/ 15 | tally |
| 5 | Eleven kids sit stiff on the bench in number shirts, heads forward | (a) medium bench row side-on push, named front kid No.7 face 20; (b) close No.3 face frozen C | 20 / 32 | no |
| 6 | Coach says it, whistle in his teeth | C Coach (calm), medium Coach from behind the line | 40 / 25 | no |
| 7 | Juno to camera; Leo pointing at her last Friday (flash, same yard, warmer) | C Juno talking; two-shot Leo pointing at Juno, Juno surprised | 32 / 28 | no |
| 8 | Eleven pointing beats: Leo points at Juno first, pointing hand, repeated 3 cuts | three quick cuts: Leo's pointing arm; Juno grinning C; the gold numbers 1..11 on a calendar strip (insert) | 18 / 35 / - | calendar |
| 9 | Today: Leo in bed with a thermometer (IF), then Dez and Rina take captains' bibs | (a) medium Leo in bed, sick C; (b) two-shot Dez and Rina | 35 / 20 | no |
| 10 | Dez looks Juno up and down, laughs, "Not her. She can't even catch" | (a) over-shoulder Dez laughing C onto Juno; (b) close Juno hurt (react) | 38 / 52 | no |
| 11 | Sixteen kids against fence; Juno counts them, small | (a) medium of the line from the end, rows of faces, front face Tobias 18; (b) Juno from behind shoulder to the line | 18 / 22 | no |
| 12 | Juno picks up the whole ball bag, struggles, shouts "pick me" | (a) medium Juno heaving the bag (`carry`), push; (b) C Juno shouting desperate | 24 / 40 | bag |
| 13 | Dez: "That's what the last pick does", Rina snorts | two-shot Dez + Rina over Juno's shoulder (smirk, snort), close Rina snort C | 22 / 38 | no |
| 14 | Fence empties: kids walk to teams in 3 cuts; counts as the line thins | (a) wide-low, fence 12 kids (front face = Tobias 18); (b) medium 8 kids; (c) low medium 5 kids, Juno visible | 18 / 20 / 26 | no |
| 15 | Juno holds out the lunch box, whispers | (a) C Juno whispering, box in frame, scared; (b) insert pudding cup in the box | 42 / - | pudding |
| 16 | Dez grabs pudding, picks Juno, she runs over | (a) medium Dez grabbing cup (hand), (b) tracking Juno running across court, nearly falls | 22 / 24 | no |
| 17 | Tobias alone against the fence holding his elbows | C Tobias, scared small, shoulders in | 45 | no |
| 18 | Coach's stopwatches tick fast, he looks at Juno, "Last" | (a) C stopwatch faces both red, happy; (b) over-shoulder Coach onto Tobias small | 48 / 25 | no |
| 19 | Rina sighs "Tobias"; he walks to the bench, loose shoelace | (a) medium Rina sigh; (b) insert shoelace dragging; (c) tracking side Tobias walking the long walk | 25 / - / 18 | shoelace |
| 20 | Juno: "I did this" | C Juno, sick, guilt (react) | 55 | no |
| 21 | Eleven bench kids turn their heads slowly to Juno | (a) medium bench row, heads turning in sequence (front face No.7 22); (b) C one bench kid's eyes at her | 22 / 38 | no |
| 22 | Juno realises: she remembers Coach saying it | C Juno eyes widening (react), then medium Coach saying it in memory (desaturate grade) | 50 / 22 | no |
| 23 | "Coach never says kid. He says whoever." | insert FM_LP_SIGN word WHOEVER; medium Juno nodding to herself | I / 28 | sign |
| 24 | "Wait!" Juno yells at Dez; Rina frowns | (a) medium Juno shouting, hand up; (b) two-shot Dez/Rina confused | 28 / 20 | no |
| 25 | She points at the stopwatch faces; Dez gulps | (a) over-shoulder Juno's pointing arm onto Coach; (b) C Dez gulp scared | 15 / 42 | no |
| 26 | Yard silent, ticking stops | insert both stopwatches freeze, second hands stop; wide-low silent yard (1 wide, front face Juno 16) | I / 16 | stopw |
| 27 | "I don't play", Juno: "You said whoever" | (a) C Coach shaking head, calm; (b) low medium Juno, determined | 40 / 30 | no |
| 28 | Whistle shrieks, stopwatches crack | (a) quick punch-in on the whistle (flash), (b) C stopwatch faces cracking C (react) | 20 / 55 | whistle |
| 29 | Coach walks to the bench, dragged, sits at the end, still | (a) tracking side Coach walking jerky; (b) medium Coach sitting at seat 12, stopwatch faces gone dark | 22 / 26 | no |
| 30 | Number twelve appears on his chest; Tobias runs to Juno, grabs sleeve | (a) insert "12" appearing; (b) medium Tobias grabbing Juno's sleeve (relief) | I / 28 | "12" |
| 31 | Eleven bench kids blink, stand; girl: "Is it still Friday?" | (a) medium bench kids blinking, rising (front face 22); (b) C the girl whispering | 22 / 40 | no |
| 32 | Next Friday: whole town plays, no captains, no fence line (new light: bright, warmer) | wide-low game of kids playing (front face Tobias laughing 18), medium Leo healthy | 18 / 26 | no |
| 33 | Leo asks; Juno holds up the whistle around her neck | two-shot Leo + Juno, Leo curious; insert whistle on her neck | 28 / - | whistle |
| 34 | Coach at the end of the bench, number 12 on his chest | low medium Coach still, push to chest "12"; kid sits beside him not looking | 22 | no |
| 35 | Stopwatch dials at night ticking again; Coach's dials glow | C stopwatch face in the dark ticking, one quick tick-light flash; end hold | 50 | no |
- Close-ups (HEAD >= 30): about 22 of ~64 beats = 34% (target >= 20%; reactions/scare/twist 35-55, talk lines 15-30).
- Inserts: sign (1, 23), tally, calendar, bag, pudding, shoelace, stopwatches, whistle (x2 - at lines 28 and 33, different framings), "12" = 9 of ~64 (< 14%: trim `calendar`, `tally` into wide shots if the gate flags; none repeated).
- Crowd wides: 1 per act with named front face (lines 11/14 act 1, 26 act 2, 32 act 3).
- Shot 1 shows the rule as world text (the sign); no tag or prop over a face (number shirts are on chests).

## 5. Risk check
- KIT2 / small rooms: the yard is 100 x 70, open; Leo's bedroom (IF) is a small room, **singles only** there, camera outside the wall line.
- JUMP near-identical framings: no two adjacent beats of the same kid at the same size and angle; the bench row three times (5, 21, 31) at three different angles.
- Overlap: bench kids seated with `K.sit` and the bench seat gap checked; fence boards collide with kids lined against them -> kids stand 1.2 studs in front.
- Push-in on every shot; head <= 40% except react 50-65%; head inside 9:16 on hand keys (named actors).
- Frozen / still characters: kids on the line shift weight/hug elbows with `K.anim`; bench kids are anchored still **by story**, but breathe (`K.clientCrowd`); everyone else acts on the word.
- Face lint for BOLD: Coach's stopwatches must read on a phone; extras use small heads; check `K.setHeads` shrink on Play.
- IMPROVEMENTS open: CAM unchecked keys (every hand key names `actor`/`focus`), "tiny crowd wides" (cap), "insert repeats" (clock tower repeated: here whistle appears twice with different framing).

## 6. Length and take
- 35 lines / 514 words / about 125 s (110-160 OK). Take length about 130 s; batch ready asks for 3 x (length + 2 min).

## Review log
- Round 1 (Opus): NOT APPROVED, 10 fixes; all applied in section 7 below (they override sections 2-4 where they conflict). Approved after the one round (WORKFLOW §1); geometry to be confirmed with Edit stills before lines are staged.

## Open issues
- "Most shots indoors" (§4.5) is waived for this story: the script is set in a school yard. Six distinct backgrounds are used instead (section 7.4).
- Opus did not run Studio: fence/oak/bench geometry must be checked with Edit stills.

## 7. Review round 1 fixes (override earlier text)
1. **First 2 s:** sign on the fence boards directly behind Juno's head, y 4-7, facing the camera side; frame 1 = Juno's worried face 30-38% with the rule readable over her shoulder. Cut (b) Coach's stopwatch faces lands by 1.0 s. No sign insert in line 1 (sign insert returns once, line 23, as a tilt across WHOEVER).
2. **Geometry:** fence runs along x (so the sign faces -z camera side) at z 22, x -14..24; oak (20, 4) stays clear of it. Bench on the yard side at x 8..34, z 14 (12 seats at 2.3 studs = 27.6 long), kids sit facing the court. Shoot shot 1 from the court looking +z at the fence. Screen-right = -x.
3. **Sound-off twist:** line 3 last kid sits on the bench, freezes, eyes go blank; line 24 Rina sweeps a hand at the empty fence; line 25 Dez's arm points at Coach, Coach's dials swivel to Dez, Rina's jaw drops; line 23 Juno looks from Coach to the sign (tilt across WHOEVER).
4. **Six backgrounds:** (1) fence + sign, (2) mid-court, school facade behind captains, (3) bench row against the hedge, (4) IF bedroom, Leo in bed (line 9), (5) IF kitchen / Juno's room wall calendar with 11 gold stars (line 8, replaces the calendar strip), (6) SL playground, bright, for line 32; line 35 = the bench at night (`if_midnight`-style look). Lunch tables dropped (line 15 stays at the fence). SET_KEEP = Yard, LP, IF, SL. Looks: yard afternoon, IF warm lamp, next-Friday bright, night, plus `lp_memory` (K.look, desaturated) for line 22.
5. **Cut rate:** plan about 100 beats; lines 1-4 get 12+ cuts (0.8-1.2 s), every beat over 1.3 s names a mid-shot action (whistle, dial tick, flinch).
6. **HEAD:** non-react <= 40; react = 52+. Lines 2, 15, 17, 18, 25, 35 become react or 38-40. Close-ups aim for HEAD about 28 so the 35% cap does not downgrade them.
7. **Wides/inserts:** act 1 has one crowd wide (line 14a); line 4b = tally + bench row, no empty-yard wide. Line 33 = two-shot with the whistle on her chest, not an insert. Whistle insert only at line 28.
8. **Stopwatch eyes:** two physical dials in LP.lua (cylinder + SurfaceGui face + rotating hand part; red, cracked and dark states), welded proud of the face on a BigHead Coach (`OldCast.Hale` cloned into Cast, classic head, mouth-only face preset). Lint a still of them before any lines are staged; they must read on a phone at frame 1.
9. **Fence kids:** extras W1-W14 (16 with Juno and Tobias; 16 + Dez + Rina + Leo = 19). Line 14 stages exactly 12, 8, 5. W# models within 6 studs of the camera are hidden: near-camera kids use Kid/OK names.
10. Bench girl (Kid5) keeps a big head: seat her at the end. Number-shirt decals not under crossed arms.
