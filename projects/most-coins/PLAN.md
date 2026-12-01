# Build plan: Never Hold The Most Coins At Noon 🪙  (projects/most-coins, WORKFLOW.md §4 Step P)

Script: `script.txt` (44 lines, user approved 2026-11-30). Title: `title.txt`. Alt title (unused this block): "The Most 🪙".

## 1. Step 0 (improvement item)
- **Block 1, video 1: the v2 package** (WORKFLOW §G): frame-1 checklist §5.0 + world premise + rule-sentence title + 110-160 s + 6 PM slot. Gate: stayed-to-watch (engaged/views) at 48 h; pass line is the block median >= 61.0%.
- **No new kit features** (production freeze): no new generated clips, no new face decals, no `Kit.lua`, `DirectorCam` or `Framer` changes. Existing `K.ANIM`, `K.POSES`, `fp_*` / `ss_*` clips, `K.walk`, `K.cross`, `K.clientCrowd`, `K.LOOKS.day`, `CAL.clock`.
- Per-video props live in one new set module `roblox/src/MC.lua` (counters, coins, fountain, sign, doors, shoes), tested on Play stills before the lines are staged.

## 2. Sets
- **Reused: `CAL` town square** (cobbled square, clock tower at x -23 z 12, ~60 crowd extras, cocoa stall, lamps) with **`Calendar`, `Doors`, `Cards`, `Figures`, `Stand`, `Cell`, `Crack`, hat, puddle, stool hidden** by `MC.setup()`; behind them the **`Street` (MN) houses** at z 34 show (checked on an Edit still 2026-11-30: bright pastel houses, green trees, blue sky; it is NOT a snow scene). No ice-cream truck (`MC.setup` clears it like `CAL.clearStreet`). `SET_KEEP` = Street, CAL, MC.
- Coordinates are CAL-local (`CAL.R(x, z)`; camera side -z; screen-right = -x).
- **New in `MC.lua` -> `workspace.Set.MC`:**
  - **Fountain** at (0, 4): stone ring radius 4.2, rim top 1.8 (wide enough to stand and sit on), blue glass water, a low centre column with a bowl (**top below y 5**, clear of the sign line), **the basin bottom empty until line 41** (the fountain keeps only a loved coin). Built from textured parts (Cobblestone/Marble/Glass), no Creator Store asset.
  - **Rule sign**: wooden board 12 x 5.4 studs on two tall posts at (0, 12), **bottom at y 12.5** (above every head and counter on screen), facing -z, text exactly `NEVER HOLD THE MOST COINS AT NOON` in three big lines, cream on dark red.
  - **Mom's door**: swinging door over HouseC's door (22, 33.8) plus a coin heap (~70 coins) that spills out.
  - **Three slamming doors** over HouseB, HouseD and HouseA doors (Mrs. Gray = HouseB).
  - **Shoes** full of coins (two shoes + heap), used by the clock and for flashbacks.
  - **Population board** by the clock: `PEOPLE: 50` struck through, `40`, and `COINS: 401`.
  - **Counters**: a gold pill over each head, `BillboardGui` sized in **studs** (about 3 x 1.4) so it reads on a phone; text = coin count. Colours: gold = normal, **red with the word MOST** = the holder of the most, green = 10 when all are equal. (Pattern copied from `WD.tag`.)
  - **Coin toss**: small gold discs flying in an arc from one hand to another; the counters of both change when it lands.
- Light: `K.LOOKS.day` for the whole video (one story morning to noon; the clock shows the time). Target brightness 105-118, frame 1 >= 100 after gamma 1.22. Shadows on, `sunOff()`.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | regular | hero, narrator |
| Mom | regular | never says no |
| Frost (as Mrs. Gray) | her calendar-video outfit | refuses, later first-hand helper |
| Baker (as Mr. Cole) | existing | pushes his coins on Mom, mocks, then helps |
| Juno6, Rosie | existing small girls | Cole's two little girls |
| Dad | clone of `ServerStorage.OldCast.Dad` | flashbacks (lines 13-14, 28) |
| Dottie, Ava | existing | the two sisters (line 24 flashback) |
| W1-W20 | existing walkers | the moving town (counters on all) |
| CAL crowd groups Back/Side | existing static extras, breathing via `K.clientCrowd` | the square (counters on ~16) |

- Hand props: Mom's coin bag (a brown sack with gold on top, welded with `K.hold`), Dad's coin on a string (gold disc on Sam's chest, welded), single coins for passes.
- `FM_MC_*` focus marks on: sign, fountain basin, coin bottom (used from line 41), porch heap, shoes, population board, Sam's chest coin, each hero counter.

## 4. Shot list
**Frame 1 (hard gate §5.0), checked on 0.0 / 0.5 / 1.5 s rehearsal stills:**
1. Moving camera: hand keys `linear = true`, no `SPEC.CALM`: eye 4.8 studs, from (1.5, -17) to (0.5, -13.5) over 1.7 s (>= 1 stud by 0.5 s), **pitched up so the sign fills the top third and the counters sit mid-frame** (framing tuned on the stills).
2. Moving people: W1 and W2 **walk toward the lens on shallow diagonals along the left and right edges** (5-8 studs away, >= 30% of frame height, three-quarter faces, in frame for the whole 1.7 s, never crossing), their own counters OFF for line 1; walkers 10-15 studs away carry the counters and shove coins at each other (`reach`). **The rule happens in the middle distance:** one walker wears a red **MOST** counter, others push coins onto them, they fling coins back, and when a coin lands the red MOST tag jumps to the new holder (twice in line 1). Walks start in the lead-in.
3. Face: W1 `scared`, W2 `angry`/`shocked`, drawn faces, readable at thumbnail size.
4. Rule text: the sign behind the walkers, inside the centre strip, matching `title.txt` word for word; no banner overlay. **All three sign lines unblocked on the 0.0 / 0.5 / 1.5 s stills** (no head, counter, coin or fountain part over them).
5. Brightness >= 100 (day look, pale cobbles, blue sky).
6. Sound: coin crash + the first word on frame 1.
7. Compared with `reference/first_frames/compare_sheet.jpg` at 0.0 / 0.5 / 1.5 s: not smaller, darker or calmer.
**First 10 s (lines 1-4):** a cut every 1.0-1.5 s, each a new size or angle.

| Line | Who does what (to whom / which prop) | Shots: size + angle (reason); face | Insert? | Beats |
|---|---|---|---|---|
| 1 | Town shoves coins at each other under the sign; the red MOST tag jumps between two walkers; then a closer tug-pass of a coin, clock behind | first shot >= 1.5 s, moving eye-level push among walkers (frame 1); low medium on the pass, clock tower behind (threat) | no | 2 |
| 2 | Before-sunrise leftovers: a neighbour tips a bag of coins onto Sam's step; the heap; neighbours' backs hurry away | medium neighbour tipping; insert heap (fast push); wide-low: 3 neighbours walking off the lawn | heap | 3 |
| 3 | Mom opens the door, coins pour over her feet; she turns and pushes Sam back | medium Mom as door swings (shocked), counter jumps to 299 red MOST; insert feet + coins; two-shot Mom turning to Sam (scared) | feet | 3 |
| 4 | Neighbours at the gate point at the door; a neighbour hands Mom one more coin and she accepts: 299 > 300 | over-the-shoulder from behind a neighbour onto Mom with the coin arcing; close Mom nodding (worried smile) | no | 2 |
| 5 | Clock hands sweep to point at 12 preview; Sam on the porch looks at it | insert clock; low medium Sam looking up (scared) | clock | 2 |
| 6 | Past example (flashback grade): a walker with red MOST; the same locked framing empty, only shoes full of coins | medium walker scared; locked match cut: empty frame + shoes | shoes | 2 |
| 7 | Population board 50 struck to 40; Sam walks past it into the square | insert board; side medium Sam walking | board | 2 |
| 8 | The board: PEOPLE 40, COINS 401; then the square, every head with a number; Mom enters with her red 300 | insert board (COINS: 401); high wide; medium Mom walking in with the sack | board | 3 |
| 9 | Porch heap = Mom's; then one hand takes one coin from another, counters -1 / +1 | insert heap with Mom's counter; two-shot profile of the hand-over | heap | 2 |
| 10 | The scramble: walkers run, beg, shove coins; one pleads on his knees (`kneel`/`plead`) | medium tracking walker pair; low medium the kneeler; high wide chaos | no | 3 |
| 11 | A man flings a coin in the empty fountain; it shoots straight back and hits him | medium three-quarter at the fountain; insert splash and the coin flying back out of the empty basin | splash | 2 |
| 12 | Same man stares at the coin in his palm, shrugs; the basin stays empty | close man (`shrug`, annoyed); insert the empty basin bottom, ripples | basin | 2 |
| 13 | Sam holds the coin on his string; Dad's shoes by the clock (memory) | medium Sam, counter "1" over him (sad smile); insert chest coin; insert empty shoes | coin | 3 |
| 14 | Flashback grade, **no counters**: clock 11:59; Dad (seen from behind) grabs Mom's sack and runs; Mom reaches after him | insert clock 11:59; medium Mom + Dad's back yanking the sack; medium Mom reaching (`reach`, shocked) | clock | 3 |
| 15 | Today: Mom in the square, red 300; others show small numbers and edge away | low medium Mom; wide of others backing off | no | 2 |
| 16 | Sam runs door to door with **empty hands**, pleads and points back at Mom, her red 300 visible down the street | tracking side Sam running; medium Sam at Mrs. Gray's door pointing back, Mom's red counter far behind | no | 2 |
| 17 | Mrs. Gray looks at Mom, then at Sam, shakes her head, slams | over Sam's shoulder onto Gray (sad); close Gray shaking head; insert door slamming | door | 3 |
| 18 | Three doors slam one after another; Sam alone on the walk | wide of the houses, doors closing; high small Sam (sad) | no | 2 |
| 19 | Cole by the clock, arms crossed, looks at Mom | low medium Cole (smirk); over-the-shoulder Cole onto Mom | no | 2 |
| 20 | Cole holds out his last coins; Mom takes them; her counter 300 to 320, his to 0 | two-shot profile with the coins arcing; insert Mom's counter turning 320 | counter | 2 |
| 21 | Sam shouts at Mom; she shrugs; Cole's two girls hug his legs | medium Sam (angry); medium Mom shrug (soft); medium two girls looking up at Cole | no | 3 |
| 22 | Clock sweeps to 11:00; more neighbours toss coins into her sack, counter ticks 320 > 360 | insert clock; low medium Mom sagging under the sack (`carry`) with coins arcing in and the counter ticking | clock | 2 |
| 23 | Sam reaches for half the sack; Mom pulls it back, shakes her head | two-shot three-quarter; insert two hands on the sack | hands | 2 |
| 24 | Flashback grade: two sisters side by side, both red 90 MOST; clock strikes; the same locked framing empty, two pairs of shoes | medium sisters (scared); locked match cut: empty + shoes | shoes | 2 |
| 25 | Clock 11:55; Sam grabs the sack with both hands and pulls | insert clock 11:55; low medium Sam pulling (`fp_pull`, determined) | clock | 2 |
| 26 | Mom catches Sam's wrist and says no | two-shot tight; react close Mom (scared, firm) | no | 2 |
| 27 | Mom whispers, holding Sam's wrist | close Mom (sad); close Sam (shocked) | no | 2 |
| 28 | Flashback grade, the twist: Dad and Mom in one two-shot, both counters: the red MOST passes from Mom to Dad as he takes the sack; he smiles back; the same framing: Dad gone, his shoes | two-shot with both counters (Dad soft smile, Mom shocked); close Mom crying (`sad`); locked match cut: shoes where he stood | shoes | 3 |
| 29 | Sam looks down at the sack, then at the fountain | high medium Sam with sack (thinking); insert fountain from Sam's eyes | fountain | 2 |
| 30 | (cut) Sam stands on the fountain rim, arms up, shouting | low medium Sam on the rim, sign behind; wide: the town turns to look | no | 2 |
| 31 | Cole laughs and points | medium Cole (laugh, `point`); medium crowd muttering | no | 2 |
| 32 | Sam argues from the rim, pointing at the counters | low medium Sam (determined, `ss_talk`); high wide of the numbers | no | 2 |
| 33 | Cole shouts the question; Sam answers, pointing at the girls | medium Cole (worried); over Sam's shoulder down to the girls | no | 2 |
| 34 | Cole looks at the girls, then the clock, holds out his hand | close Cole (sad); insert clock 11:57; insert hand opening, one coin | hand | 3 |
| 35 | (Sam steps down at the cut) Mrs. Gray's hand, then many; coins arc to everyone | medium Gray reaching in; high wide of coins flying | no | 3 |
| 36 | Mom's counter falls 360 > 200 > 90 > 30 > 10 and turns green; she laughs | insert counter ticking to green 10; medium Mom (glee) | counter | 2 |
| 37 | Everyone green 10 except one small red counter at the fountain's edge; clock 11:59 | high wide: 39 green + one small red at the fountain; insert clock 11:59 | clock | 2 |
| 38 | The red one is Sam: red 11 MOST; Sam looks down at the chest coin | medium Sam with the red 11 counter; react close Sam (shocked); insert chest coin | coin | 3 |
| 39 | Mom reaches for the coin; Sam steps back | two-shot Mom reaching; close Sam shaking head | no | 2 |
| 40 | Sam kisses the coin and drops it in | close Sam (sad), coin at his mouth; high medium the drop arcing into the water | no | 2 |
| 41 | Splash; the coin sinks and lies still; Sam's counter turns green 10 | insert coin sinking from above to the bottom (one shot) | basin | 1 |
| 42 | Clock strikes 12, bells; everyone holds still, then cheers | insert clock 12:00; wide, nobody vanishes, `cheer` | clock | 2 |
| 43 | Morning after: Mom sits on the rim looking into the water at the one coin; Sam walks up | medium Mom seated (soft); insert the single coin on the bottom; wide Sam walking to her | coin | 3 |
| 44 | Sam asks; Mom wraps her arms around Sam | two-shot Sam + Mom; react close hug (`fp_hug`, Mom smile, eyes closed); hold with sign soft behind | no | 3 |
- **Counts:** 101 planned beats on ~142 s (1.41 s per shot). Inserts 25 of 101 = 25%. React close-ups: lines 3, 26, 38, 44 (<= 4 of 100). Wides: lines 2, 8, 10, 15, 18, 30, 32, 35, 37, 42, 43 = 11 of 99 (1 in 9); line 6 and 24/28 match cuts reuse one framing on purpose.
- **Angles:** each line names a size/angle change; no three person beats in a row at one angle.
- **One shot (force.json):** line 41 (sink), lines where nothing changes between beats are forced to one after the dry sheet.

### Coin counters (the sound-off story; 401 coins, 40 people)
| From line | Mom | Sam | Cole | everyone else (37) | Total |
|---|---|---|---|---|---|
| 1-2 (general) | no counter shown yet on Mom | - | - | small mixed numbers on walkers | - |
| 3 | 299 red | 1 (not shown until 8) | 20 | 81 | 401 |
| 4-7 | 299 > 300 red | 1 (hidden) | 20 | 81 > 80 | 401 |
| 8-12 | 300 red | 1 (line 8 on) | 20 | 80 | 401 |
| 14 (flashback) | no counters | - | - | no counters | flashback |
| 28 (flashback) | red falls to 0 | - | - | Dad rises to red 301 | flashback |
| 15-19 | 300 red | 1 | 20 | 80 | 401 |
| 20-21 | 320 red | 1 | 0 | 80 | 401 |
| 22 | 320 > 360 red | 1 | 0 | 80 > 40 | 401 |
| 23-34 | 360 red | 1 | 0 | 40 | 401 |
| 24 (flashback) | - | - | - | sisters 90 + 90 red | flashback |
| 35-36 | 360 > 200 > 90 > 30 > 10 (green at 10) | 1 > 11 (kept out of frame until 37-38) | 0 > 10 | rising to 10 | 401 |
| 37-39 | 10 green | 11 red MOST (revealed on 38) | 10 green | 10 green each | 401 |
| 41-44 | 10 | 10 green | 10 | 10 | 400 in hands + 1 in the fountain |
- Walkers' visible numbers: 0-4 on lines 8-21, 0-2 from line 22, so nobody but Mom/Cole looks near "the most"; Cole holds 20 until line 20.
- Flashbacks (lines 6, 14, 24, 28) get a desaturated grade in assembly (ffmpeg per segment; no kit change).

## 5. Risk check
- KIT2 small rooms / text inserts cropped: all outdoors; sign, board, clock and counters framed with `FM_MC_*` marks on the text face; each text insert checked on stills at phone size.
- JUMP near-identical framings: consecutive same-actor beats change size or angle (table); no walker-follow ending in a push.
- Overlap / furniture: actors 3.8+ studs apart; fountain radius 4.2 kept clear (actors stand >= 5.5 from its centre except the planned rim shots); porch scene stands on the lawn; no arms through the sack (carry pose with 3.5 studs clear).
- Fountain rim: Sam placed on it only at a cut (anchored on a stand spot at rim height), never a visible teleport; Mom sits with `K.sit`.
- Face room <= 28% (react beats about half), whole character in frame; dist multipliers from the Framer.
- Frozen / still: every line has an action caused by the words (table); 20 walkers keep crossing in wides; crowd breathes; `K.noFidget` in every `stage()`.
- Counters: sized in studs; checked on a 360-px-wide still; `AlwaysOnTop = false` so they never cover faces of nearer actors; hidden on actors framed close if they cover the head.
- Brightness: day look; frame-1 stills measured with the benchmark method.
- Sound: coin sounds on every pass, slam on doors, splash, 12 bells, heartbeat under 11:55-12:00 (one heartbeat source only).
- Crowd performance: counters only on ~38 people; coin tosses capped at 12 discs live.

## 6. Length and take
- 44 lines, 584 words, ~142 s (lint PASS; held band 110-160 s).
- Take length about 150 s; the user steps away about 5 minutes.

## Review log
- Round 1 (Opus): not approved, 7 fixes, all applied: sign unblocked in frame 1 (side-routed walkers, no near counters, low fountain column, still check); MOST tag visibly jumps in frame 1; fountain bottom empty until line 41; counts 299 > 300 on 3-4, coins arcing on 22, table to 401; one small red counter on 37, Sam revealed on 38; locked match cuts for vanishings (6, 24, 28) + flashback grade, Dad's counter hidden on 14 and passed on 28; line 2 has 3 beats.
- Round 2 (Opus): not approved, 5 fixes, all applied: sign raised to y 12.5 + camera pitched up, W1/W2 walk toward the lens on the edges (1); no counters on line 14, twist counters only on 28 (2); Sam's hands empty on 16 (3); red counter at the fountain edge on 37, Sam steps down on 35 (4); board shows COINS: 401 on line 8 (5).
- Approved: automatically after round 2 (WORKFLOW §4 Step P.4), 2026-11-30.

## Open issues (fixes not applied, carried to the end report)
- 2.1: the neighbour pouring coins is partly hidden by their own arm.
- 8.1-8.2 (0:21-0:23): a foreground counter "1" covers the lower edge of the board shot.
- motion_qa WARN: frozen 36.5% (max 8), in-shot motion 3.03 (min 3.5).
- First 2 s mean luma 99.8 (target >= 100; whole video 116).
- qa_take: 8.3, 10.1, 14.3, 19.2 flagged outside the 9:16 safe region; subjects are in frame on the sheets.
- Voice (transcript check only, not listened to): line 33 "your girls" is heard as "a girls"; the "I" opening line 30 is weak.
- Listen before posting: 1:38 (line 33), 1:28 (line 30), 1:46 (line 36: "Two hundred. Ninety." transcribes as "290"; the file has a 0.12 s pause between them).

## Build log (2026-11-30)
- Backup: `roblox/Stage_v1_before_most-coins_2026-11-30.rbxl`.
- Plan approved; build started.
- 2026-11-30 (part writer): `roblox/src/MC.lua` + `part1/Part.lua` (44 lines, 101 beats) pushed, set built, place saved. Smoke-tested in Play with a scratch Timeline made from this project's shots/events/words; the Studio Timeline was restored afterwards.
- Built differently from the plan:
  - Background people: 14 clones of CAL extras in `MC.Crowd` (8 behind, 6 flanks), CAL crowd hidden, so exactly 40 people. Otto replaces W20 (the man on lines 11-12).
  - Walkers (Play only): collision group set to Default (saved group ignored the floor, they fell and died); clothes/hair/aprons varied; W1 and W4 straw hats removed; W1 scaled 0.86.
  - Also hidden/changed (Play only): stall sign, snow caps, tree bulbs, left pine, two front lamps, FenceB; porch roof and posts raised 2.8.
  - Door entries stand proud of the houses; Mom's is 8.8 tall so her counter shows. Rule sign has the same text on its back.
  - Counters: 3.0 x 1.4 studs (MOST 3.0 x 2.08), scaled on the client (TextScaled stops at 100 px); hidden when the frame top would cut them, and by script on a few beats (4.2, 16.2, 30.1, 33.2, 44.2).
  - Shot changes: line 7 order swapped (Sam walks, then board); hand keys on 1, 2.1, 2.3, 4.2, 6, 8.2, 14.2, 15.2, 16, 18, 23.2, 24, 27, 28, 29.2, 30, 33.2, 35.2, 37.1, 40.2, 42.2, 43.3, 44.2, 44.3 and others (see CAM); lines 12.1 and 34.1 medium instead of close (the kit's arm guard would drop the shrug / reach); line 3 has no react close-up (counter must read).
  - Line 44 hug is the `sidehug` pose in a two-face frame, not `fp_hug` (it bowed Mom's face out of sight).
  - Mom's sack hangs from her hip on line 21 and from her left hand on lines 26-27. Line 6 flashback counter shows 212.
  - `gen_force.py`: reads CAM up to `-- END CAM`; new `WORDCUTS` table pins cuts to words so each action falls in its beat.
- Fixed `quotes.py` SPEAKERS key 15 -> 16. Sam's counter turns green at the splash on line 40 (line 41 is basin only).
- Open: line 28 beats are only 0.85/0.6/0.6 s; rehearsal stills read bright (frame 1 mean luma 142-148 after gamma 1.22, target 100-118), check on the take; frame-1 walkers move at 0.75 studs/s (slight foot skate).
- 2026-11-30 22:28: voice (135.17 s), timeline, lips done; 4 rehearsal passes; Opus frame review (11 items) applied and re-checked on stills (line 16 follow key changed afterwards, not re-stilled). Added `K.LOOKS.mc_day` (day, lower exposure). Background extras moved off Sam's path. Place saved, Studio sources match repo, login OK.
- NEXT: user says "ready" -> restart Play -> `READY=yes ./auto_take.sh final/take.mp4 141 0` -> check VALID -> copy qa/camlog.txt to camlog_take1.txt -> `assemble.py audio`, `score.py`, `assemble.py video` (flashback desaturation is in assemble.py; check gamma: rehearsal frames read bright; check picture lag with cut_sync) -> `assemble_music.sh` -> QA -> deliver to `Finalized_videos/Never Hold The Most Coins At Noon/` + upload.txt -> benchmark.py, retention.csv row, IMPROVEMENTS.md log.
- 2026-12-01 DELIVERED: take 1 VALID (00:36-00:39, no 403). Sync offset 0.224 (median -0.029 s). Grade gamma 1.0. Crop shift on line 16 (reframe.json, Sam was half out of frame). Stray frames: STRAY in assemble.py + repairs.json (freezeframes ignores single-frame spans). Lines 15 and 42 re-voiced ("Today", "Twelve bells" were unclear) and spliced without moving timing: run splice.py after timeline.py if it is ever rerun. Both videos -14.0 LUFS, 135.17 s, 1440x2560. NEXT: user posts; read stayed % + views at 48 h.
