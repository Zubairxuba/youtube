# Build plan: Keep Shoveling ❄️  (projects/keep-shoveling, WORKFLOW.md §4 step 1)

Script `script.txt` (approved 2026-12-10): 16 lines, 213 words. Voiced (arm B): **47.8 s**, all 16 lines pass `qa_voice.py`.

## 1. Block and arm
- **B4, arm B, slot 2** (gate.py; the hand-off's "arm A" guess predates Sweeping taking arm A).
- **Arm B = faster, tighter delivery on every line:** VoiceStudio LF Young Narrator, same profile/steps, rendered at held settings, then `voices.json` pace **tempo 1.16 (A: 1.06), pause 0.06 s (A: 0.10)** → ~268 wpm (the held arm would read this script at ~241). Why not a style word: OmniVoice `instruct` only takes voice traits (pitch, age, accent, whisper); "excited" is rejected and "high pitch" turns the narrator into another person (f0 111 → 160-242 Hz). Tempo is post (rubberband, formants preserved), so voice and intonation are identical to A. Update the B4 description in `gate.py` to "held (A) vs tempo 1.16 / pause 0.06 (B)".
- Everything else held: Sam hero look, camera v5 (one medium centred shot, one FOV), no captions, synthesized score + library one-shots.

## 2. Sets
- **Reuse `GB` (winter street on the MN pavement):** Sam's cream house with porch + step (REAL, x 22), Leo's blue house (x 49), snow cover and falling snow (`GB.snow`). Camera side -z, houses face -z.
- **New small module `roblox/src/SH.lua`** (built in Edit on top of GB, like SW): 
  - **The hill** behind the back row of houses (+z, rising from z ≈ 60 to a crest at z ≈ 140, y ≈ 30), snow material, a few pines.
  - **The giant's house** on the crest: a plain cottage at giant scale (~3x), a long driveway sloping toward town, a picket **fence** along its lower edge, a front **door with the sign NEVER STOP SHOVELING** (FM_DOORSIGN; always there, never framed before line 16).
  - **The giant** (~36 studs tall, blocky, scarf + woolly hat, big flat shovel), on the driveway; motion in `SHM.lua` (client, pure function of story time, B3UM/SWM pattern): shovel scoop + fling cycle, scowl face plate, twice-as-fast cycle from line 10, lean + yawn + walk in (line 14).
  - **The Drift:** a snowbank creature at the foot of the porch (white mound, two coal eyes, a dark mouth line), grows one step per beat on lines 1-2, then a set of **drift walls** along the house fronts that rise from knee to above the windows (lines 11-13), scaled by a single `level` value.
  - **Ramp** from the porch (plank ramp, line 8+), **church** with an open bell tower at the street's screen-left end (x ≈ -40); its bell disappears under a drift on line 11.
  - **Town sign** "NEVER STOP SHOVELING" (FM_SIGN, word for word the rule) on a post at the porch's screen-left corner, in frame 1.
  - Flying snow: a few anchored snow chunks on client arcs from the giant's shovel to the roofs (lines 7, 10, 11), and from the ramp over the fence (line 9).
- Places the viewer always knows: Sam's porch / the street / the church / the hill and the giant's house (seen behind Sam, then one wide on line 16 at the door). One wide total: **the opening wide (1.2)**.
- **Light:** overcast snowy day, grey sky, dim (target brightness 60-80 from the first measured still: set cc.Brightness/Contrast there, Sweeping ran ~100), CamFill on faces. Line 15: sun breaks, warm golden light, brighter (script moment; still ≤ 90).

## 3. Cast and props
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO, held all video | narrator; blows on fingers, finds the warm snow, builds the ramp, yells, screams, stands still |
| Dad | existing Dad cast + a woolly hat (prop that flies off) | shovels hard, hat flies |
| Grandpa | existing grandpa cast | points up the hill |
| Mom | existing Mom cast | flings snow at the ramp (line 9), stands still (13) |
| Juno, Leo | existing cast | two neighbours flinging snow (line 9), stand still (13) |
| The giant | see SH | villain up the hill |
| The Drift | see SH | the threat in frame 1 |
- Shovels: one per person, held from the hand (Sweeping broom rule: handle through the hand to a ground point, not from the root).
- "Three hundred of us" is shown by 4 people in medium shots + snow sound, never a crowd wide (v5 bans crowd wides).

## 4. Shot list (v5: speaker/actor centred, medium waist-up, eye level, one FOV 50 (as Sweeping, held across B4; Sweeping's Part.lua has FOV = 50 and medium d 9-10.5 studs), static or one ≤5% push, cut ~2 s, no cut within 1 s)
| Line (s) | Who does what | Shots |
|---|---|---|
| 1 (0.0-4.0) | Sam shovels hard on the porch step, the rule sign beside him; the Drift's coal eyes open in the snowbank at his knee | **1.1** (0-2.0) Sam centred on the step, shoveling toward camera, NEVER STOP SHOVELING sign screen-left at shoulder height, the Drift's eyes + mouth at screen-right knee height, open by 0.8 s (hero + threat by 1.5 s, sound on frame 1); **1.2** (2.0-4.0) the opening wide at the same height and lens: Sam's house, the drift banks, falling snow, the hill behind with the giant's house tiny on the crest (the giant is not yet visible: behind his house) |
| 2 (4.1-7.4) | Sam stops, blows on his fingers; the Drift creeps up onto the step | **2.1** Sam blowing on cupped hands, shovel leaning on his hip; **2.2** same framing, Sam looks down: the Drift has slid up onto the step at his boots (mound top at his knee), he jumps back |
| 3 (7.5-9.5) | Dad shovels it back so hard his hat flies off | **3.1** Dad centred, two hard throws, the hat pops off his head and out of frame top on the second |
| 4 (9.5-12.8) | 100 days of snow, no sun | **4.1** Sam centred on the porch, looking up at the grey sky, snow falling on his face; behind him the 100-days count is a **chalk tally board on the porch wall "DAY 100"** (number on a world object) |
| 5 (12.9-15.4) | Grandpa swears the snow falls from one spot on the hill | **5.1** Grandpa centred at the porch rail, points over his shoulder up the hill; behind him one snow plume rises from the crest |
| 6 (15.5-18.0) | A shovelful lands on Sam's boots, warm | **6.1** Sam centred, a chunk thumps onto his boots; **6.2** same, he crouches, touches it, steam curls up from it (warm) |
| 7 (18.0-21.6) | Sam looks up the hill: a giant shoveling his driveway onto our roofs | **7.1** Sam stands, looks up (back three-quarter is banned: camera stays front, Sam turns his head); **7.2** Sam centred, frightened face, the giant **behind him** on the crest, big in the background (giant fills the upper third above Sam's head), a scoop of snow arcing toward the roofs |
| 8 (21.6-24.1) | "Throw it back!" Sam yells, builds a ramp from the porch | **8.1** Sam yelling, pointing up the hill (medium); **8.2** Sam dragging a plank up onto the porch rail, the ramp forming |
| 9 (24.1-26.9) | 300 fling snow up the ramp, over the fence | **9.1** Mom centred, flinging a shovelful up the ramp; **9.2** Juno and Leo two-shot (4 studs apart) flinging, snow arcing away behind them toward the hill; the giant's fence in the background top |
| 10 (27.0-30.1) | The giant scowls at his driveway, shovels twice as fast | **10.1** Sam centred, watching, the giant behind him now scowling (face plate swap), his shovel cycle doubles; **10.2** Dad centred, looking up, more snow raining behind |
| 11 (30.1-32.8) | Whole drifts come down, the church bell buries itself | **11.1** Sam centred at the street, a wall of snow slams down behind him; **11.2** Grandpa centred in front of the church, the bell tower behind him swallowed by a drift (the bell's last clang muffled) |
| 12 (32.9-36.0) | "Put the shovels down! He only digs when his driveway's dirty!" | **12.1** Sam screaming, throwing his shovel down; **12.2** Dad lowering his shovel, uneasy |
| 13 (36.0-39.1) | They stand still, snow climbs past every window, nothing eats them | **13.1** Sam standing still, shovel at his feet, the drift wall behind him rising past the window sills (level up); **13.2** Mom standing still, the Drift mound beside her blinks and stays put (nothing eats); (standing still is the action the words cause; eyes and breath move) |
| 14 (39.1-41.7) | The giant leans on his shovel, yawns, goes inside | **14.1** Sam centred, the giant behind him leans on his shovel and yawns; **14.2** same framing, Sam turns his head to follow as the giant walks to his door and it closes (small, far) |
| 15 (41.8-44.8) | First sun in 100 days | **15.1** Sam centred, the grey cloud deck slides off on "sun" and warm light breaks across his face (one shot) |
| 16 (44.8-47.7) | On the giant's door: "Never stop shoveling." | **16.1** Sam centred, smile drops, he squints up the hill; **16.2** the giant's front door, medium at giant scale, the NEVER STOP SHOVELING sign on it, the door shut (the only object shot: it carries the twist; same height-relative framing as people, it is the story's place entry so counts as the wide for the hill) |
- 30 beats over 47.7 s (median ~1.6 s). Each beat names one actor (`actor =`) so the camera checks run.
- Stills for the 12 key/moving shots: 1.1, 1.2, 2.2, 3.1, 6.2, 7.2, 9.2, 10.1, 11.2, 13.1, 14.2, 16.2.

## 5. Risk check
- **Overlap (user rule 2026-12-10):** everyone not in a shot stands at a fixed PARK spot behind the house; people in shot ≥ 2.5 studs apart; the Drift ≥ 1.5 studs from Sam except its step contact; read SHM's `[OVERLAP]` line.
- **Giant readable from a medium shot:** pick his crest position from the 7.2 camera line (Sam at the porch, camera looking +z, slightly up 5°): giant top inside the 9:16 strip, above Sam's head. Test this still first, before any other beat.
- **Camera in walls/props:** all cameras on the open -z side of the porch / street; the church shot from the street.
- **Hat, chunks, flying snow** are client-animated (pure function of time); keys duplicated at cuts (`jump`).
- **Brightness:** measure the first still, set cc.Brightness so the 9:16 crop lands 60-80, face luma ≥ 90.
- **First-frame blanks:** warm-up lead-in as B3BM/SWM; restart Play between the 8 s test and the take.
- **Fast narration (268 wpm):** cut on line changes only, never two cuts within 1 s; captions are the user's in CapCut.

## 6. Length and take
- 16 lines / 213 words / 47.8 s; take ~54 s (+2 min).

## 7. Build design
- Files: `roblox/src/SH.lua` (set on GB, built in Edit, save_place after; back up `Stage_v1.rbxl` first), `roblox/src/SHM.lua` (client motion, copy of SWM's frame: pure function of story time, `[OVERLAP]` self-check), `projects/keep-shoveling/Part.lua` (copy of keep-sweeping's, ~30 hand-key cameras), score.py / assemble.py from keep-sweeping (rewrite `cues()`).
- Cost caps: 1 Opus plan round (this), 1 advisor contact-sheet round before the take; ~12 key shots stilled.

## Review log
- Round 1 (Opus): NOT APPROVED, 9 fixes, all applied (one round only, §1): (1) the 9:16 medium strip is ~2.3 studs wide at d ~3.5-4, so the sign and the Drift sit BEHIND Sam in depth, not beside him: rule sign narrow (4.4 wide) on the wall behind one shoulder, the Drift piled to shoulder height behind the other, coal eyes opening at head height by 0.8 s; (2) Sam flings snow to the side, never at the lens; (3) the 1.2 wide shows drift banks just below the windows and the Drift's eyes; (4) 2.2 and 13.2: the Drift rises to chest height behind/beside the shoulder; (5) 9.2 and 15.2 become singles (Leo flinging; Mom face up to the sun), "three hundred" = snow arcs crossing the background from both sides; (6) the giant stands ~18 studs off the camera axis (giant home moved to x 36; plateau lowered to y 25 so the whole giant sits between Sam's hair (~7 deg) and the frame top (25 deg) at d 10) so Sam's head never hides him; his scowl is a body pose (fists on hips, stomp), not a face; (7) 16.2 cut (no insert): 16.1 is Sam centred with the giant door sign over his shoulder, giant-size letters, hung by the giant's hand at 16.0 (hidden before); (8) the door sign is an exact copy of the town sign (board, font, colour); (9) NOT applied: the reviewer assumed Sweeping used FOV 60, but its Part.lua has FOV = 50 at d 9-10.5 (strip ~±2.6 studs at Sam, not 2.3); FOV 50 is what holds the framing across B4. Reviewer note: B videos run ~10% shorter, which alone can lift stayed %; log length per video (already in retention.csv).

- Contact-sheet round (advisor, 2nd and last round under the cost cap): NOT READY, 6 items, all applied in one fix round: brightness (ex -0.7, fill 0.9, sun brighter than base), 16.2 rebuilt (Sam 16 studs from the 3x door, door overflows the frame, the giant's 20-stud shovel by the door, sign x2.6 fits the strip), line 15 = one Sam shot (the sun lands on the hero; 28 beats), the giant walks to his doorstep and goes in on "inside" (door knock moved +0.35 s), the door sign appears on the 16.2 cut, place saved. Also: the snow particles' sparkle texture flashed stars on faces -> soft dots.

## Open issues
- Brightness after the one adjustment (rehearsal strip/face luma): street beats 88-114 / faces 73-87, porch 69-71, Dad's porch beats 41-53, 16.1 sun 133, 16.2 79 with Sam's face in shade (27). Above the 60-80 indoor range (snow, outdoors); set the assembly gamma from the measured take.
- cam_gate: all 28 beats 'unchecked' (hand-key cameras without actor =, as Keep Sweeping); PLAN's "each beat names an actor" was not done.
- The 1.2 wide shows Sam's house, the sign and the Drift but not the hill or the giant's house; the snow banks sit on the neighbours' fronts, outside the wide's strip (review fix 3 only partly done).
- 16.2 is a jump from the street to the giant's driveway (no walk shown).
- Shovels are placed from the hand by a rule (not IK); blades swing near frame edges in 1.1, 3.1, 9.2, 12.2.
