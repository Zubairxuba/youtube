# Build plan: Keep Sweeping 🧹  (projects/keep-sweeping, WORKFLOW.md §4 step 1)

Script `script.txt` (approved 2026-12-10): 14 lines, 189 words, ~52 s. Title `Keep Sweeping 🧹`.

## 1. Block and arm
- **B4, arm A, slot 1** (voice energy: held). Held voice = VoiceStudio LF Young Narrator, tempo 1.06 (as Keep Pedaling/Pulling). Everything else held: classic cast, Sam hero look, camera v5, no captions.

## 2. Sets
- One new small set module `roblox/src/SW.lua`: a real LIVING ROOM, closed, 34-stud walls, ceiling above cameras (CanQuery=false). Sofa against the back wall (room for a bunny behind it), rug in the centre, a window on the left wall (the broom goes out of it), a chandelier over a dining table with a soup tureen, bookshelf, lamp, framed photos, wooden floor. Floor top y = 0.9 like RC. Spotless look: tidy, bright warm.
- Only one place (the house). Per §4.6 "6 places" is overridden by v5 §4.5 "simple sets fine, viewer knows where"; plus one wide at the start, and one exterior glimpse through the window (porch + yard) for the throw.
- Room: 28 x 22 studs; singles from the centre line. Light: warm indoor day (target brightness 60-80, faces CamFill), dark-grey dust tint increases from line 7, final line warm again.
- The Dust bunny: gray fuzzy ball body (Ball, Fabric/Grass texture), long ears, red neon eyes, teeth appear when it hisses. Scale 1 (cute, hip-high) at line 2; car-size (about 7 studs high) from line 7 on. Built in SW.lua; animated on the client (SWM.lua) like B3UM (pure function of story time).

## 3. Cast and props
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO | narrator, sweeps, yells the plan, throws the broom |
| Dad | existing Dad cast | sweeps the bunny flat, clutches his broom |
| Mom | existing Mom cast (red beanie, lavender cardigan) | sweeps under the rug |
| Grandpa | existing grandpa cast | hint, the carrot, final line |
| Dust bunny "Biscuit" | see above | villain, then pet |
Props with text: a framed sign over the sofa "NEVER STOP SWEEPING" (FM_SIGN, word for word the rule), carrot, brooms (4), rug. FM marks: FM_SIGN, FM_BUNNY, FM_RUG, FM_WINDOW, FM_CHAND.

## 4. Shot list (v5: speaker centred, medium, one lens FOV 60, static or one <=5% push; cut ~2 s; one wide on entering the room and only wide = the opening one)
| Line | Who does what | Shots |
|---|---|---|
| 1 | Sam sweeps, sign above the sofa; the rule is text | 1.1 Sam centred, sweeping hard under the NEVER STOP SWEEPING sign; on the bookshelf at his chest height a dust clump sprouts teeth by 1.0 s and he swats it (threat readable by 1.5 s); 1.2 opening wide, the only wide: Mom and Dad sweeping, two red eyes glinting under the sofa |
| 2 | Sam leans on the broom and yawns; bunny rises from the floorboards | 2.1 Sam yawns, broom propped; 2.2 it rises from the boards beside Sam, lower third of the same medium frame (scale 1: body at Sam's waist, ears to chest height); 2.3 Sam's startled face |
| 3 | Dad swings the broom, bunny flat, it hisses | 3.1 Dad centred swings; 3.2 same medium on Dad; the flattened bunny peels its front half up to his waist and hisses, teeth in frame |
| 4 | spotless 100 years, nobody looks under the couch | 4.1 Mom centred sweeping under the table, polished floor shining; 4.2 Sam kneeling, looks at the sofa skirt, then away |
| 5 | Grandpa swears there was a small friend | 5.1 Grandpa centred, holds up an old framed photo: young Grandpa with a small gray bunny (sets up the twist sound-off) |
| 6 | broom hits something soft, it breathes | 6.1 Sam centred, broom pokes behind sofa, the fuzz heaves; 6.2 same Sam medium, the sofa jolts behind him |
| 7 | the bunny, car size, red eyes | 7.1 car size means bulk, not height: eyes stay at 6 studs, red eyes just above Sam's head, screen-right, in his medium frame; Sam stands at the sofa end and turns, the bunny rises beside him; 7.2 same frame, Sam's face reacts. No shot from behind Sam |
| 8 | "Sweep it under the rug!" | 8.1 Sam yelling and pointing at the rug (medium); 8.2 Dad and Mom grab brooms |
| 9 | three sweep it under the rug, bunny sinks | 9.1 Mom, Dad, Sam sweeping the bunny onto the rug edge (medium); 9.2 medium on Dad, the bunny's head sinks out the bottom of frame |
| 10 | the floor rises, chandelier drops into the soup | 10.1 rug heaves like bread (medium on Sam, floor lifting); 10.2 Grandpa seated, centred; the chandelier drops into the tureen in front of him, soup splashes his face |
| 11 | "It hates the broom! Put the brooms down!" | 11.1 Sam centred screaming; 11.2 the bunny hissing at a broom |
| 12 | Dad clutches his broom; Sam pries it loose, throws it out the window | 12.1 Dad clutching, shaking his head; 12.2 Sam prying; 12.3 Sam centred at the window throws; the broom tumbles into the snowy yard behind him (FM_WINDOW) |
| 13 | bunny crawls out, sneezes, curls up in Sam's lap | 13.1 bunny crawls out of the rug; 13.2 sneeze: a dust puff, and the bunny shrinks to cat size; 13.3 Sam sitting on the sofa with the bunny in his lap, smiling |
| 14 | Grandpa gives it a carrot: "Hello, Biscuit. Who do you think wrote the rule?" | 14.1 Grandpa centred, carrot; 14.2 Grandpa grin, then the sign over him (the rule) |
- ~30 shots, median 1.7-2 s. Every shot medium centred except the two wides. Close-ups only as the same medium framing of the speaker.
- Every reaction shot (2.3, 11.1) uses the same medium framing; the bunny counts as a character only when acting (11.2, 13.1).
- Shot 1 shows the rule as text (the sign); the bunny's ears are in frame by 1.5 s.

## 5. Risk check
- Camera inside the furniture (sofa, table): the room is large and cameras are hand-keyed in the open centre.
- Giant bunny occupying the frame: frame Sam centred and the bunny beside/behind him.
- Frozen characters: poses per line in `SWM`, body actions on the words (sweep, yawn, swing, point, pry, throw, sit).
- First-frame blanks: warm-up lead-in as in B3BM; hold repairs in `repairs.json`.
- Restart Play between the 8 s test and the take (IMPROVEMENTS Dancing).

## 6. Length and take
- 14 lines / 189 words / ~52 s; take ~58 s (+2 min).

## 7. Build design
- Files: `roblox/src/SW.lua` (set, built in Edit), `roblox/src/SWM.lua` (client motion, pure function of story time, copying B3UM's patterns), `projects/keep-sweeping/Part.lua` (story data, ~30 hand-key cameras), `force.json`, `voices.json`.
- Cost caps: 1 Opus plan round (this), 1 on the contact sheet before the take, ~12 key shots checked, 2 advisor rounds total.

## Review log
- Round 1 (Opus): NOT APPROVED, 8 fixes (opening threat readable, small-bunny framing, car size = bulk, no inserts/second wide, lap bunny shrinks, line 5 photo, brightness 60-80, one reaction framing), all applied. One round only (§1): approved after it.

## Open issues
-
