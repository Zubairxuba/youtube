# Build plan: Every Promise Shrinks You 🤏  (projects/small-promises, WORKFLOW.md §4 Step P)

## 1. Step 0 (improvement items)
- **ONE named change (MEASURE): ANIM round 2** = clips on talk/listen beats and short moves on held two-shots (The Footprints: frozen 48%, motion 2.98).
- Small item with it: **CHAR (1,3)** make 5 bold decals (scream, cry, shocked, tender, plead) + one matched face per line (no smile on a scary line); **head scale 1.25x** (SpecialMesh already 1.25 in `K.classicHead`: test hat and hair fit on Sam, Pip, Mom); reaction close-ups (`react = true`) on lines 6, 21, 25 only (about 1 in 5 shots at most).
- **ANIM round 2 beats (the named change):** clips or short moves on talk/listen beats: line 2 (`handout` + Mom shrug), 9 (Sam turns, neighbors flinch/listen nods via `startle`), 12 (`kneel` + `plead` reach), 15 (`hug`), 17 (Pip counts, Sam pats: `help`), 22 (`cheer`), 24 (`plead`), 25 (`kneel`, take Pip's hand).
- Kit changes and Play test:
  1. Reuse `K.ANIM` clips (help, startle, pull, hug, dive). Add 4 new with `generate_animation` in Edit: `plead` (Mom reaches/clutches, lines 12, 24), `cheer` (neighbors, line 22), `kneel` (Mom crouches to ground level, lines 12 and 25; reach hand down to 6-in Sam / 10-in Pip), `handout` (hand held out and shaken, lines 2-3; classic hands have no fingers). Test each on a still stage in Play: plays on the word, blends back, no arm through body, root stays put.
  2. **`K.shrink(name, scale, secs)`** (new, Kit): `Model:ScaleTo()` tweened (scales parts, joints, accessories, meshes). Scales: Sam 1 (50 in) -> 0.12 (6 in); Pip is 0.8 of Sam (40 in) -> 0.2 (10 in), so shrunk Pip is visibly taller than shrunk Sam. Test HipHeight, root on the ground (no float, no feet in ground), face decal and hat fit, camera near-clip at 0.12, `K.walk` stride via attribute `Stride`.
  3. **Height chart** prop `K.chart`: ONE place, the Birch Street **front-porch doorframe of Sam's house** in sight of the grate (street end of the porch). Coloured marks per actor: Pip 40 -> 10 (line 4), Sam 50 -> 6 and back (lines 11, 21), Mom one tick below her old mark (line 26). Lines 8 and 11 cut to the chart as a person-free insert (no walking there). Test legibility as an insert.
  4. Measure walk step for the small Sam (scale 0.12) before building the pipe so one step reads as a step.
  5. Run the `qa_take.py` checks on the rehearsal camlog before asking "ready" (RETAKE).

## 2. Sets
- Reused: Birch Street (lines 1-12 and 20-27): **the one grate** (street end of Sam's porch, ring of neighbors, chart in sight) and **the one porch/doormat** (the chart porch) are Birch Street pieces, built in SP.lua as additions to the street; SP otherwise holds only the oversized pipe, pond mouth and lawn (lines 13-19); lines 1-4 at dusk with no rain, rain from line 5. Birch Street storm night (`MN` + `LM`: houses, fence, lamps, street). `SET_KEEP = {"MN","LM","SP"}`.
- New module `roblox/src/SP.lua` -> `workspace.Set.SP` (own ground far from other sets): (a) **street-scale** storm drain: grate with a hole **0.6 studs wide (6 in; Pip 10 in = 1 stud, shrunk Sam 0.6 stud tall)** in a flat Part ring; line 8's insert shows her hand and a 6-inch ruler tick against it; a full-size Sam never fits; and a separate **oversized pipe interior** (8.3x scale; **Sam `ScaleTo(1)`, Pip `ScaleTo(1.67)`** here so Pip stays 1.67x taller than Sam, about 8.35 studs: a cut hides the cheat): a round tunnel 60 studs long, **20 studs across**, concrete texture, lit by a visible grate-light shaft overhead and one orange emergency lamp (every light has a source), flowing water strip on the floor (Part, Neon-free, texture-scrolled), a bottle cap raft (16 studs wide, fits both with 3.8+ apart); (b) oversized pond mouth and lawn (line 19); lines 20-27 return to the Birch Street porch (street scale). Actors are set shrunk with `K.shrink(..., secs=0)` in setup a line ahead (line 19), so line 20 opens already small; they visibly grow only on line 21. Pipe ceiling `CanQuery=false`.
- Scale logic (one scale per set): street + doormat/porch = street scale, Sam/Pip shrunk with `K.shrink`; pipe + pond mouth + lawn = 8.3x scenery (Sam scale 1, Pip 1.67). Transitions are cuts on lines 13 and 19/20. Pipe lines are singles or one two-shot on the cap (20 studs across).
- Light looks: `sp_dusk` (lines 1-4, warm dusk, no rain, raincoat off), `sp_storm` (lines 5-12 night rain, `K.LOOKS` dusk-blue, rain particles, lamps visible, face fill), `sp_pipe` (13-17, dark with orange lamp + cool shaft, faces readable), `sp_pond` (18-22, grey rain easing; line 22 is the same moment as 21, Sam still in her raincoat), `sp_morning` (23-27, next morning, bright warm overcast, no added lights). Brightness targets: dusk 75-100, night/pipe 60-85 (floor 70), morning 100-118. Shadows on.
- Room sizes / camera space: street open; pipe 60 x 20 studs (singles on actors; the cap two-shot fits); lines 23-27 play on the porch step and doorway (the chart doorframe), outdoors, so there is no interior and no wall risk.

## 3. Cast and props
| Actor | Outfit | Role |
|-------|--------|------|
| Sam | yellow smiley shirt, orange aviator beanie, navy jeans; from line 5 to 21 a red raincoat as a **Shirt texture swap** (layered clothing renders black) and red boots (welded parts that shrink/grow with her until flung on line 21) | hero (narrator "I") |
| Pip | red pyjamas with rocket print, scale 0.8 of Sam (40 in), bold stripe hat | 4-year-old brother |
| Mom | red beanie, lavender cardigan | never promises, then does |
| Neighbors | 44 extras in coloured raincoats: 5 walk in with `K.walk` (line 7), the rest pre-placed in 2-3 staggered rows around the grate, 3.8+ studs apart, camera side open (static `clientCrowd`); the same 44 are re-staged on the Birch Street porch and street (street scale) for line 22. **Mom is NOT among them**: she is indoors from line 5 to line 12, then `K.walk`s out. | the listeners |
| Mrs. Ortiz, Mr. Grey | named front two in the ring | cheer, etc. |
- Shoe props (red boots, 2 welded parts each, line 21 flung with a short impulse). Props with text: height chart (insert, `FM_Chart`), sign "1 PROMISE = -1 INCH PER LISTENER" taped on the chart (shot 1, `FM_Sign`), grate (`FM_Grate`), bottle cap, doormat "HOME" (`FM_Mat`), plate of peas.

## 4. Shot list (one row per script line)
| Line | Who does what | Shot size + angle | Insert? | One shot (force)? |
|------|---------------|-------------------|---------|-------------------|
| 1 | **flash-forward tiny Pip (10 in) stands at the chart under the `FM_Sign` text, his mark sliding down from 40 to 10 as the first frame moves** (no Sam yet) | chart insert + Pip, slightly high, sign readable | chart (shot 1) | no |
| 2 | Mom shrugs "we'll see" (clip `handout` = a whole hand held out and shaken; no finger detail on classic rigs) , Sam holds out her hand, Mom ignores it; Sam then leaves (out of earshot before line 3) | profile two-shot, 4 studs apart | no | yes |
| 3 | **event** (`K.shrink` Pip 0.8 -> 0.2 across the line, in steps with each promise): Pip holds out his hand to Mom (`handout`) over and over (only Mom hears), dropping several notches on the chart each time | low three-quarter on Pip, then chart insert | chart | no |
| 4 | back to Friday dinner (Pip stays at 0.2 through line 22): Pip stands against the chart, **Mom's mark (adult, ~65 in) and Sam's (50) are also visible on it**, Pip's mark at 10 | low three-quarter, wider than shot 1 (different angle) | no | yes |
| 5 | rain starts (raincoat on Sam, rain particles); Pip toddles toward the street edge | low ground-level medium on Pip at the kerb | no | yes |
| 6 | gust, Pip slides through grate, Sam lunges, misses; face: scream | wide-medium of gust, slide and lunge first, then **react close-up** on Sam, then grate insert | grate | no |
| 7 | five neighbors `K.walk` in, cut to the rest already standing in the ring (Mom indoors) | high wide-ish medium, 44 extras | no | no |
| 8 | Sam kneels, hands measure the hole, then cut to the chart insert showing her 50 mark | grate insert, then chart insert | grate/chart | no |
| 9 | Sam turns in a circle to every neighbor; neighbors flinch (`startle`) as she faces them | three-quarter medium, one side | no | yes |
| 10 | Sam holds out her hand to the crowd: "I promise I'll bring Pip home" (44 listeners, Mom indoors) | low medium, crowd behind | no | yes |
| 11 | crowd gasps, Sam shrinks 1 -> 0.12 in the puddle, chart mark -> 6 | medium slightly high, then chart insert | chart | no |
| 12 | Mom runs out (`K.walk`), grabs for Sam, Sam steps back; Mom face: plead | medium two-shot first (action reads), then cut in on Mom | no | no |
| 13 | tiny Sam climbs through the grate into the pipe (cut: scale cheat) | grate insert, then pipe-interior wide with the black water as a second beat | grate | no |
| 14 | Pip on a bottle cap, Sam reaches; face: shock | medium, 3/4 | no | no |
| 15 | Pip hugs Sam (`hug`); "I promised" (Sam: warm, tender) | over-the-shoulder two-shot | no | yes |
| 16 | both climb on cap, current carries them (cap anchored and moved by code) | profile tracking, slow | no | yes |
| 17 | Pip lifts one hand per promise and apologises (face: cry on Pip), Sam pats his hand | medium two-shot | no | no |
| 18 | cap shoots out of the pipe mouth into the pond | pipe-mouth wide, one reveal move | no | yes |
| 19 | Sam drags Pip onto grass and leads him up the lawn (full-scale actors on oversized lawn, measured stride) | profile follow, one shot | no | yes |
| 20 | (already small from setup) cut to street scale: shrunk Sam leads shrunk Pip by the hand onto the doormat: "Home." | doormat insert + low two-shot | mat | no |
| 21 | Sam grows 0.12 -> 1 in one second, shoes fly off, chart mark -> 50; face: shocked | wide-medium framed for her FINAL size (growth + shoes), then a react close-up of her face, then chart insert 6 -> 50 | chart | no |
| 22 | neighbors (re-staged on the Birch Street porch/street, street scale) cheer (clip `cheer`); Pip looks at his small hands | wide medium, then Pip close | no | no |
| 23 | next morning on the porch step: Pip eats peas, naps; each action a notch on his chart mark and `K.shrink` Pip 0.2 -> 0.24 | medium, then chart insert | chart | no |
| 24 | Mom in the doorway by the chart, hands twisting (`plead`); Sam is out of sight | three-quarter medium | no | yes |
| 25 | Mom kneels and takes Pip's hand: "I promise I'll never let go." Only Pip hears it (Sam is inside). Face: tender | **react close-up** on Mom, then two-shot | no | no |
| 26 | Mom shrinks one inch: her chart mark moves one tick below the old one | chart insert, then medium | chart | no |
| 27 | Mom, Pip and Sam on the porch by the chart, her mark one tick under the old one; she smiles (`tender` decal, never `smile`) | wide medium, three-quarter, final image | no | yes |
- Inserts share: chart 7x (lines 1, 3, 8, 11, 21, 23, 26), grate 3x, mat 1x = 11 of ~42 beats = 26%; peas plate optional.
- Shot 1 shows the rule as text: yes (`FM_Sign` taped on the height chart, readable at 9:16).
- Opening (MEASURE/LEN): the event is line 3 (Pip drops notches, about 7 s); shot 1 is tiny Pip on the chart with motion from frame 1. First 30 s (lines 1-10) every line adds a new fact or an event.

## 5. Risk check
- Event timing is line 3 (about 7 s), not 12 s.
- KIT2 small rooms / text inserts cropped: chart insert dist tested at 4 fps; pipe is oversized; neighbors at least 3.8 apart.
- JUMP near-identical framings: same-actor consecutive beats differ by a framing step; no walker-follow ending in a push; line 19 walk strip checked.
- Overlap / camera inside furniture: porch singles; chart and doormat clear of the lens line; ring of neighbors leaves the camera side open.
- Face room (head <= 28%) and whole character: scaled actors framed by scale (small Sam's `dist` for 0.12); react beats the only exceptions.
- Frozen characters (ACT, INTERACT): action per line (see `actions_draft.txt`), played on the word, `K.noFidget` after every `K.place`.
- Scale risks: root height after shrink, stride, hat fit, `K.sit`/`Stage` pivot offset; shrunk hands vs `K.hold`. All measured in Step 0 test.
- Open rows applying: ANIM (this item), CHAR (faces), MEASURE (one change named above), RETAKE (pre-ask QA), LEN (event at line 3, about 7 s, rule as text).

## 6. Length and take
- 27 lines, 353 words, ~89 s (limit 100 s), about 38-40 beats.
- Take length about 95 s: ask the user for "ready", they step away about 4 min.

## Review log
- Round 1 (Opus): 13 fixes, all applied: listener count (Mom indoors lines 7-11, Sam out of earshot lines 3 and 25), Mom's one-inch shown as a chart tick, Pip 0.8 (shrunk 0.2; grows to 0.24 after his peas and nap on line 23, stays 0.24 on 24-27) vs Sam 0.12, scale per set with ScaleTo, shot 1 = tiny Pip, event at line 3, dusk look for lines 1-4, one chart place (porch doorframe), force fixes on 13/19, walking neighbors, CHAR decals + head scale, ANIM beats marked, face fixes.
- Round 3 (Opus, user asked for a third review): 13 fixes, applied: pipe 20 wide / 8.3x everywhere, line 22 at street scale and same light as 21, `handout` name, line 4 vs mark, Pip K.shrink steps on lines 3 and 23, `kneel` clip, line 6 wide first, line 21 chart beat, insert recount (26%), staggered rows, line 20 leads by hand, Sam's boots and Shirt-swap raincoat, formatting.
- Round 2 (Opus): 12 fixes, applied: Pip 1.67 / Sam 1 in oversized sets, tunnel 20 wide, grate 0.6 studs, one grate and one porch on Birch Street, no finger actions (handout), line 21 framed for final size + shoe props, line 20 shrunk in setup, line 5 low medium, line 13 pipe wide beat, Mom's mark visible from line 4, tender decal, file consistency, line 1 flash-forward.
- Approved: automatically after round 3 (user: fix and proceed without waiting).

## Open issues
-

## Build log
- 2026-11-30: Step 0 `K.shrink` built + tested in Play (feet stay grounded; Sam 0.67 studs at 0.12, Pip 1.08 at 0.2; Pip rig starts at 0.72, set to 0.8 in setup). `roblox/src/SP.lua` written and built in Edit (grate hole 0.6, chart board + sign + 3 marks on porch post, HOME doormat, 20-wide pipe with cap/lights, pond mouth + lawn). Not yet checked in Play with declutter (Edit view is crowded by other sets). Voice render running.
- TODO: new looks (sp_dusk/storm/pipe/pond/morning), clips handout/plead/cheer/kneel, 5 face decals, Pip scale setup, Part.lua, timeline/quotes, rehearsal.
