# Build plan: The Secret Santa 🎁  (projects/the-secret-santa, WORKFLOW.md §4 Step P)

## 1. Step 0 (improvement item)
- **ONE named change (MEASURE): ANIM round 2 = body clips on talk and listen beats.** The Footprints still had 48.1% frozen frames, mostly people standing on talk lines. Every speaking or listening beat here plays a clip the words cause.
- **Success numbers, set in advance (benchmark on the final video):** frozen <= 35% (was 48.1), motion >= 3.5 (was 2.98). Logged either way.
- New generated clips (`generate_animation` in Edit, in-place prompts, classic cast; `K.ANIM` / `K.CLIPLEN` with an `ss_` prefix):
  1. `ss_talk`: one-hand explaining gesture with a small step forward (Juno 12; Mr. Hale 3, 14).
  2. `ss_whisper`: lean to the side, hand cupped at the mouth (Juno 8).
  3. `ss_listen`: head turns toward the speaker, small nod (Sam 8, 12, 15).
  4. `ss_bang`: both fists hitting the glass at chest height, looped (globe figures framed close: lines 1, 2, 18, 23).
  5. `ss_tear`: both hands rip down and apart at waist height (Leo 2, Mia 7, the class 18).
  6. `ss_shrink`: looks at both hands, then flinches inward (Mr. Hale 19).
  7. `ss_write`: writing on a table, head down (Ava 6, Sam 16).
  8. `ss_wrap`: fold paper, tape, push the gift aside (Sam 25; Mr. Hale at his desk 12).
- **Seated use:** `ss_tear`, `ss_write`, `ss_wrap` play on `K.sit` actors (lines 2, 6, 7, 16, 25): strip the lower-body and root tracks (or play them upper-body only) so the legs stay seated.
- **Gate:** if fewer than 4 `ss_` clips pass the Play test (no arm through the body, no T-pose at the end, readable at medium distance, and for the seated clips: played on a `K.sit` actor the legs stay seated), STOP, log it in PLAN.md and IMPROVEMENTS.md before building the set, and only then fall back to the emote library (`louder`, `point2`, `tantrum`, `confused`, `shy`).
- Kit changes:
  1. `K.globe(name, actors, pos, scale, animated)`: a snow globe prop (glass ball `Glass` material, transparency 0.6, wooden base with a `SurfaceGui` label, snow `ParticleEmitter` inside) holding anchored clones scaled with `Model:ScaleTo(0.11)`. `animated = true` only for globes framed close (they loop `ss_bang`); the 30 old globes (3-5 tiny kids each, one class per globe) and the 15 Hale globes hold static anchored clones (`K.clientCrowd` breathing only), for performance and face loading.
  2. `K.globeCrack(globe)`: cracked decal, snow burst, then hides the globe.
  3. Reuse the existing `K.shrink(name, scale, secs)` (Kit.lua, from Every Promise Shrinks You) for Ava (line 7) and Mr. Hale (line 20).
- Play test before writing the part: each new clip on Sam and Mr. Hale at medium distance; one animated globe with tiny Leo framed by a hand key (Every Promise Shrinks You: `dist` does not frame tiny actors closer than ~8.8 studs); `K.shrink` on Mr. Hale over 2 s (feet on the floor); one crack.
- Not in this video (one change only): CHAR head scale, new face decals. Existing `K.FACE_IMG` presets only.

## 2. Sets
- **New module `roblox/src/SS.lua` -> `workspace.Set.SS`** (Room Nine `RC` is too small and has 3 desks), origin x 0, z 1500. Built from the `RC.lua` helpers (room, desk, chair, label) copied in, not required.
- **Classroom 72 x 56 studs (bigger for the 9-stud desk grid), walls 34 high with a ceiling (`CanQuery=false`)**. Front wall (-z): whiteboard reading "SECRET SANTA FRIDAY 3:00 — OPEN YOURS ON FRIDAY" and the wall clock (hands set per line, `FM_SS_CLOCK`). Back wall (+z): Mr. Hale's shelf (5 rows, 40 slots, 9 new globes on the lowest row (each globe has a hidden white snow-fill part inside; line 9 tweens its Size and Position up to the figures' knees, since particles cannot rise) + 30 old ones, each base with a year 1996-2025, each old globe holding 3-5 tiny kids; a brass shelf label in sharp text: "SECRET SANTA: THE NAME ON YOUR TAG GOES IN THE GLOBE") and above it 30 framed class photos with Mr. Hale in the same red sweater (each a `SurfaceGui` + `ViewportFrame` holding a Hale clone and a few kid clones, a year `TextLabel` per photo; no image upload). Right wall (+x): three tall windows with falling snow outside (particles on a hidden outdoor part), so the room reads as December. Left wall (-x): the door (locks on line 13: bolt `FM_SS_DOOR`) and the coat closet.
- Furniture: 24 student desks in 4 rows of 6, **9 studs centre to centre** (aisles about 5 studs: arm room 3.5, actors 3.8+ apart); kids are seated with `K.sit`; standing actions happen only in the centre aisle, the window aisle and at the front, chairs; teacher desk front-left; the class tree front-right (cone tree with ornaments and a lit star, 14 studs high) with 24 wrapped gifts under it; a **gift table** centre-front for lines 15-18. **Camera lane:** the centre aisle (x 0) and the right-side aisle by the windows stay clear of props so two-shots have room.
- Light looks (new in `K.LOOKS`): `ss_day` (Mon-Thu, Friday morning and lunch through line 16, and the epilogue Monday: winter daylight through the windows, overcast white outside, warm room light from visible ceiling lamps; target brightness 100-118) and `ss_party` (Friday 3:00, lines 17-23, switched on line 17's clock insert showing 3:00: late-afternoon dusk outside the windows, the tree lights and ceiling lamps carry the room; target 80-100). One look per story time; the cut between them is at line 13, a new day. Shadows on, `sunOff()`.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | regular (yellow smiley shirt, orange aviator beanie, navy jeans) | hero, narrator |
| Juno | regular | the one who explains the rule |
| Leo | regular | first victim, comes back |
| Ava | existing girl clone, purple hoodie | swaps the tags |
| Mia | existing girl clone, green sweater | opens Ava's box |
| Mr. Hale | `Hale` from `cast_regulars.lua` + red sweater shirt template, never ages | villain |
| 13 classmates | existing kid clones, sweaters | the class (15 left on Friday incl. Sam and Juno) |
| ~20 "old class" kids | existing clones with older-looking outfits (dull colours) | line 22 walk out |

- Text props, each with an `FM_SS_*` focus mark: whiteboard (line 3), gold gift tags (SAM, LEO, JUNO, AVA, MIA, MR. HALE, blank; `SurfaceGui` on a small card, built once, text toggled), globe bases (years, new year "2026"), class photo captions (years), the wall clock (3:00), the door bolt, the red marker.
- Hand props welded to the hand (`K.hold`): red marker (Ava line 6, Sam line 16), gift box (Leo 2, Mia 7, kids 18), Mr. Hale's globe (Sam line 23).

## 4. Shot list (one row per script line; faces from `K.FACE_IMG`; angle and its reason on every person beat)
| Line | Who does what (to whom / which prop) | Shots (face, angle) | Insert? | Beats |
|------|--------------------------------------|---------------------|---------|-------|
| 1 | Shot 1: hand-keyed insert on the shelf: an OLD globe (base 2011) with one tiny kid looping `ss_bang`, snow falling; the brass rule label in two lines on the shelf edge right under it, "SECRET SANTA: / THE NAME ON YOUR TAG GOES IN THE GLOBE", sharp in frame; slow push. Cut to the class: Mr. Hale walks the centre aisle dropping gold tags on desks, kids pick them up ("Twenty-four tags") | insert old globe + label (tiny kid scared); wide high of 24 kids + tree + gifts with Hale walking and kids reaching (high: shows the whole class) | globe, wide | 2 |
| 2 | Leo at his desk tears the paper (`ss_tear`); cut: the globe on his desk with him inside banging | medium three-quarter Leo (glee, eager); insert globe on the desk, hand key (scared, `ss_bang`) | globe | 2 |
| 3 | Mr. Hale walks past Leo's empty chair, picks the globe up off the desk, smiles and says the line (`ss_talk`), carrying it toward the shelf; board text "OPEN YOURS ON FRIDAY" readable behind him | medium low three-quarter Mr. Hale (grin; low = threat), one shot following the walk | no | 1 |
| 4 | Sam reads his tag "SAM" and puts the gift down fast | medium high Sam with the tag in his hand (worried; high = small) | no | 1 |
| 5 | Two kids peek under the paper (`ss_tear`) and vanish; Mr. Hale's hand places globes on the shelf: 3, then 6 | medium profile two kids peeking (glee; profile = sneaking); insert shelf filling 3 -> 6 (Hale's hand moving in frame) | shelf | 2 |
| 6 | Ava grins, crosses out MIA on a tag and writes AVA, swaps it onto Mia's box (`ss_write`); Sam watches from behind her | over-the-shoulder from behind Sam onto Ava (sly grin; OTS = Sam sees it: the plant); insert tag: "MIA" crossed out, "AVA" written, marker moving | tag | 2 |
| 7 | Mia tears the box marked AVA (`ss_tear`) and lifts out a globe; across the aisle Ava shrinks (`K.shrink`); the globe in Mia's hands now holds tiny Ava | medium low three-quarter Mia tearing, ends with the globe in her hands (glee -> shocked); `react` close Ava (shocked) as she shrinks | no | 2 |
| 8 | Juno leans to Sam and whispers (`ss_whisper`), holding up the crossed-out tag; Sam turns to her (`ss_listen`) | two-shot three-quarter Juno+Sam with the tag in Juno's hand (worried) | no | 1 |
| 9 | Thursday: nine globes, snow rising inside to the figures' knees; Sam walks up to the shelf | insert nine globes, snow rising; medium profile Sam walking to the shelf (scared; profile = travel) | globes | 2 |
| 10-11 | One slow hand-keyed push up the shelf: old globes with 3-5 tiny kids each, bases 1996, 2003, 2011, then up to the class photos, Mr. Hale in the same red sweater in every one; then Sam looking up | insert push globes -> photos (one shot across both lines); medium low Sam looking up (shocked; low = the shelf towers) | 1 push | 2 |
| 12 | Juno beside Sam explains (`ss_talk`), glancing at Mr. Hale's desk; Sam turns to look (`ss_listen`); Mr. Hale at his desk wraps a gift in red paper (plants line 24's red paper) | medium three-quarter Juno (worried); over-the-shoulder from Sam toward Mr. Hale wrapping at his desk (grin) | no | 2 |
| 13 | Friday morning (`ss_day`). 15 kids at desks; Mr. Hale turns the door bolt; it clicks | wide high of the 15 kids (high = trapped); insert bolt turning | wide, bolt | 2 |
| 14 | Mr. Hale points back at the clock behind him (`ss_talk`), the clock (9:00) readable | medium low profile Mr. Hale with clock behind (grin) | no | 1 |
| 15 | Lunch: Juno and Sam at the gift table; 15 gold tags and one red marker; Sam nods (`ss_listen`) as Juno slides the marker over | two-shot high three-quarter at the table, tags + marker in frame (determined) | no | 1 |
| 16 | Sam crosses out SAM and writes (hand covers the new name, `ss_write`), then fans through the stack | insert marker on the SAM tag, moving; medium three-quarter Sam writing fast (determined) | tag | 2 |
| 17 | 3:00 (`ss_party` switches here): Mr. Hale claps (`applaud`) at the front; the kids hold their gifts | insert clock 3:00; medium low Mr. Hale clapping (grin) | clock | 2 |
| 18 | 15 kids tear the paper together (`ss_tear`); a kid stares at the globe: tiny Mr. Hale banging inside; reveal the tag: MR. HALE | wide of all tearing; `react` close of a kid (shocked); insert tag "MR. HALE" next to the globe, tiny Hale banging | wide, tag | 3 |
| 19 | Mr. Hale looks at his hands (`ss_shrink`) as `K.shrink` starts (1.0 -> 0.85 over the line, hands in frame); he reaches toward Sam; Sam steps back hiding the marker | `react` close Mr. Hale (shocked), hands in frame, visibly shrinking; medium three-quarter Sam stepping back (determined) | no | 2 |
| 20 | He finishes shrinking to globe size (`K.shrink` 0.85 -> 0.11); the last globe rolls across the floor, snowing; on the cut after it the 15 tiny-Hale globes on the table are empty (snow only): all 15 were him, now one | medium low profile Mr. Hale shrinking (one shot, force); insert globe rolling (follow) | globe | 2 |
| 21 | Nine globes crack (`K.globeCrack`); Leo appears in his chair coughing snow | insert globes cracking (snow burst); medium three-quarter Leo (shocked) coughing, looking around | globes | 2 |
| 22 | The old globes crack in a snow burst; 40+ old-class kids appear at the shelf on the cut and walk out from the back wall along the centre and window aisles (clear of the 15 kids at the gift table) past Sam | wide high from the front: 40+ kids walking out (`K.walk`, a few walkers + static crowd); medium low two old kids passing Sam (dazed: `shocked` decal, not `blank`) | wide | 2 |
| 23 | Sam sets Mr. Hale's globe at the end of the shelf; base reads 2026 | medium profile Sam placing it (sad); insert base 2026, tiny Mr. Hale banging (`ss_bang`, scared), hand key | base | 2 |
| 24 | Monday (`ss_day`): Sam walks to his desk; a red hat and a roll of red paper are on it, in frame | medium three-quarter Sam walking in, hat + paper on the desk in front (neutral -> stare) | no | 1 |
| 25 | Sam's hands wrap gifts on their own (`ss_wrap`: fold red paper, tape, push aside), the stack growing | `react` close Sam (scared); medium high of Sam's hands wrapping red paper with the stack growing in the same shot | no | 2 |
| 26-27 | Gold tags write themselves letter by letter, every name but one; the last stays blank; Sam pulls his hand back | insert tags writing, last one blank (one shot across both lines); medium high three-quarter Sam pulling his hand back (stare) | 1 insert | 2 |
| 28 | Sam holds up the blank tag toward the lens | close Sam (suspicious), eye level, holding the tag (echo of the shot 1 label) | no | 1 |
- **Counts:** about 47 beats (the timeline will split long lines to about 70 cuts; added beats are person shots). Inserts: lines 1, 2, 5, 6, 9, 10-11, 13, 16, 17, 18, 20, 21, 23, 26-27 = 14 of 47 = 30%. Every kept insert has motion in frame (snow, a banging figure, a moving marker or hand, a turning bolt, a rolling globe, letters appearing).
- Reaction close-ups (`react = true`): lines 7, 18, 19, 25 = 4 of 47 (under 1 in 5).
- Wides: lines 1, 13, 18, 22 = 4 of 47 (1 in 12).
- Angles: no run of three person beats shares an angle (lines 2-8: three-quarter, low three-quarter, high, profile, OTS, low three-quarter, three-quarter two-shot; 12-17 and 19-25 checked the same way).
- Forces (`force.json`): line 3 one shot (walk + pick-up); line 20 shrink one shot; line 28 one shot; lines 10-11 and 26-27 one insert each.
- Shot 1 shows the rule as text: the brass shelf label in sharp focus under an old 2011 globe (checked as a 4 fps still before filming; a 0.11-scale figure is ~0.5 studs tall, so the hand key sits close).

## 5. Risk check (each known fault, how this plan avoids it)
- KIT2 small rooms / text inserts cropped: 72 x 56 room; gift tags 1.2 studs wide with 0.4-stud text, framed with hidden `FM_SS_*` marks; globe inserts checked at 4 fps before filming.
- JUMP near-identical framings in a row: same-actor beats differ in size or angle (lines 2, 7, 19-20 checked); line 10/11 merged pushes; no walker-follow ending in a push.
- Overlap with furniture, camera inside furniture: desks 9 studs centre to centre, kids seated with `K.sit`; actors stand in aisles, not between desk and chair; camera lane = centre aisle and window aisle; seated kids use `K.sit`; shelf and tree are against walls, inserts framed from the room side.
- Face room (head <= 28%), whole character in frame: auto framing; 4 `react` beats (lines 7, 18, 19, 25); close beats on Sam line 28 checked for the 28% limit.
- Frozen / still characters (ACT, INTERACT, ANIM): every person beat plays a clip or a walk caused by the words (§4); globe clones loop `ss_bang`; seated listeners get the client acting layer; `K.noFidget` in every `stage()`.
- Tiny figures in globes: every globe and tag insert uses a hand key or an `FM_SS_*` mark facing the text side; only the close globes are animated, the rest are static clones; faces checked at insert distance.
- Continuity: Leo's globe is carried from his desk to the shelf by Mr. Hale on line 3; Mr. Hale's hand places the next globes on line 5; the old classes come out of the globes at the shelf (line 22), not the closet.
- Logic: the tag on a gift names whoever goes into the globe (lines 1, 6-8); one globe per kid for the new class; the old globes hold whole classes of 1996-2025 (line 10 "a year on every base", line 22 "thirty classes"); Sam pays the cost (becomes the Santa, line 24-27).
- Other open rows: Q3 gamma; MEASURE: log the opening style in `channel/retention.csv`; RETAKE: run `qa_take.py` checks on the rehearsal camlog before asking "ready".

## 6. Length and take
- Lines / words / estimated length: 28 lines, 372 words, ~94 s (lint PASS).
- Take length: about 100 s plus 6; the user steps away about 4 minutes.

## Review log
- Round 1 (Opus): NOT approved, 12 fixes, all applied: inserts cut to 14 of 47 = 30% by folding props into person beats (1); shot 1 gets a sharp rule label on the shelf, push replaced by a cut to the wide (2); `ss_day` kept to line 16, `ss_party` from the 3:00 insert on 17 (3); an angle with a reason on every person beat (4); success numbers, `ss_listen`, reuse of `K.shrink`, a 4-clip gate (5); the plant: Sam watches Ava re-write MIA -> AVA (6); hand keys / FM_ marks for tiny globes, static clones on far globes (7); 9-stud desk grid, seated kids (8); old classes come out of the globes, 40+ kids, 3-5 figures per old globe (9); Hale carries Leo's globe to the shelf (10); line 26 Juno beat replaced (11); react on 7, 18 added (12).
- Round 2 (Opus): NOT approved, 11 fixes, all applied: shot 1 uses an old 2011 globe (Leo is not shrunk yet) with the label under it (1); line 1 wide gets Hale dropping tags (2); seated clips strip leg/root tracks, gate checks it (3); new `ss_wrap` for line 25 (4); shrink starts on line 19 (5); Hale wraps red paper on line 12 (6); snow-fill part for rising snow (7); class photos via ViewportFrame, no upload (8); Ava's globe in Mia's hands, the 15 Hale globes go empty after 20 (9); risk-check numbers made consistent (10); line 22 faces `shocked`, aisle paths (11). Reviewer's risk: 8 generated clips may not all pass the gate.
- Approved: automatically after round 2 (WORKFLOW §4 Step P.4), 2026-11-30.

## Open issues (fixes not applied, carried to the end report)
-

## Build log (2026-11-30)
- Step 0: 11 clips generated on Sam's rig (8 standing `ss_*` + 3 seated `*_sit`), ids in `Kit.lua` (`K.ANIM`/`K.CLIPLEN`), Kit pushed to Studio.
- **Gate PASSED (9 of 11 confirmed on Play stills, need 4):** talk, whisper, bang, tear, shrink, write, wrap (standing) and tear_sit, wrap_sit (legs stay seated). listen (small head turn) and write_sit not caught mid-motion: use, and check them on the rehearsal frames.
- Fixes found by the gate: (1) `K.anim` refused every clip on a seated actor: `*_sit` clips now pass; (2) a clip's first play shows the rest pose for ~2 s on the client while it loads: `DirectorCam` now preloads every `K.ANIM` clip; (3) black stills in Play = the Director's black cover ScreenGui, not the screen (hide it for test stills); (4) the earlier `K.sit` nil-root error = an actor placed over empty space fell out of the world (test on a floor).
- Set `SS.lua` built (classroom 72x56, desk grid 9 studs, board, clock, door + bolt, windows with snow, Creator Store tree (Roblox asset 67187806, no scripts) + 24 gifts, shelf with 30 dated globes of 3-5 tiny kids, brass rule label, 30 class photos). Shot 1 framing checked on an Edit still: label and 2011 globe read. Static tiny figures had raw T-pose arms: arms now rotated down at build.
- Cast: Mr. Hale and Ava copied from `OldCast` (Hale's shirt tinted red; Ava scaled to kid height); 24 faded "OK" kids cloned for line 22 (44 old-class kids with 20 W extras).
- Changed during build: `K.globe` lives in `SS.lua` (`SS.globe`), not Kit; `Director` got `S.beat(k)`; one camera per beat via `gen_force.py` (no cycling repeats). Class photos render blank in Edit stills (ViewportFrame): recheck in Play.
- Voice, timeline, quotes, assemble, score scripts written; voice running.
- Rehearsal stills (stills.py: Studio WINDOW only, one still per beat, sheets in qa/): 3 passes. Fixed: missing Mia (cloned OldCast.Extra), nil clock/bolt constants, tag label name clash, crack emitter path, globes built twice, kids vanishing a line early, Sam/Juno inside back-row chairs, shelf inserts (hand-keyed pans), line 10 push 1996->2003->2011, bolt/marker/stack/roll cameras, blank tag in front of Sam, class photos now 3D minis (ViewportFrames rendered blank), carry = per-frame follow (a welded globe dragged Mia out of the world), Lips.lua trimmed to this video (was over Studio's 200 KB limit; archive roblox/Lips_archive_2026-11-30.lua).
- Last fix (old-globe loop hit FM_ marks; crashed setups 23-28) and the line 20 roll camera are pushed + saved but NOT yet re-checked on stills.
- NEXT: stills pass 4 -> Opus frame review (WORKFLOW 6) -> ask the user "ready" -> take -> assemble (assemble.py, score.py, assemble_music.sh) -> deliver -> benchmark + IMPROVEMENTS log.
- Open issues: 49 beats, avg 2.0 s/shot (target 1.15-1.5); react close-ups crop the top of the head; line 22 old-class walk-out not yet confirmed on a frame.
- Stills passes 4-6: no setup/run errors left. Line 22 old classes now move anchored (K.slide + walk; their collision group ignores the floor, a physics walk dropped them through it). Opus frame review (1 round, 15 items): applied hook label framing, globe insert pull-back, early MIA->AVA tag, photo push, Hale angles 14/17, 19.1 chest-up, aisle hand keys 6/7/8/9/19, front wide 18, 22 wide, 26-27 = one insert + one Sam shot, faces (Leo shocked, Sam stare 24/28), blank tag beside Sam's face; 16.1 and 5.2 re-keyed after pass 6 (not re-checked on stills).
- Score (final/score.wav, 98.83 s) and voice+SFX mix (final/full_audio.wav) built. 47 beats, avg 2.1 s/shot.
- NEXT: user "ready" -> take -> assemble video + music -> deliver -> benchmark.
- DELIVERED 2026-11-30 to Finalized_videos/The Secret Santa/ (take 1; title "The Name On Your Tag Goes In The Globe 🎁"). Benchmark: frozen 75.6%, motion 1.95: Step 0 targets missed. Logged in IMPROVEMENTS.md and channel/retention.csv (v1 baseline, last).
