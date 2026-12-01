# Loophole: video workflow v2 (rewritten 2026-11-30 from the growth evidence; v1 kept in WORKFLOW_before_v2_2026-11-30.md)

Channel **Loophole** (**@Loophole**): animated rule-world story Shorts made in **Roblox Studio**, 9:16, **110-160 s** (hard cap 2:55).
One version of each rule lives here. Old lessons and replaced rules are in `WORKFLOW_HISTORY.md` (not rules). When a rule changes, **edit it here**; do not add a second section that overrides it.

**Why v2 (evidence: `reference/growth_evidence_2026-11-30.md`, advisor-reviewed).** 20 Shorts in 12 days all stopped at 1,000-1,800 views with 52-64% stayed-to-watch (proxy median of 14 measured = 56.0%): none passed the Shorts feed's first test batch. Our own data shows **length (103-169 s), rule-sentence titles and "rule in line 1" openings already varied without moving that number**, so they are not the main lever. What never varied: **the first 1-2 seconds a scroller sees and hears** (picture size and strangeness, colour/contrast, a face, the voice's energy) (premise size did not move it either: 5 measured world-rule Shorts median 56.2%, 10 object-curse Shorts 56.3%, retention.csv). v1 also spent each session on production polish that never moved the gate metric. v2 aims every step at one number: **stayed-to-watch**, and tests the untested levers first.

## 0. Never break
- **Never upload.** The user uploads.
- **No burned-in captions** (`CAPTIONS = False`); the user adds their own.
- **A take records the real screen.** Film only after the user says they are ready (§7).
- Original stories only. Copy the reference channels' format, never their stories, lines or titles.

## G. The gate (the only scoreboard that decides what we keep)
- **Gate metric:** until the vidIQ extension is linked, score EVERY video with the same proxy as the baseline: **engagedViews / views at 48 h** (vidIQ video stats). Once Studio's real "Stayed to watch" is available (extension linked, or the user's Studio numbers for all rows), backfill it for every row and recompute the baseline before judging any block. Log the metric name in the `metric` column. **Baseline = 56.0%** (median of the 14 engaged/views proxy rows; "Keep your light on" uses Studio's metric and is excluded). Block pass line = median ≥ 61.0%. Target 70%+. Second number: **views at 48 h** (today 1.0-1.8K). "At 48 h" = read at the first session at least 48 h after posting; note the age in `notes`.
- **First (before Block 1):** (a) pull the proxy + 48 h views of the 10 logged Shorts without numbers (The Last Tooth ... Keep Walking) with vidIQ; (b) premise_size and title_type are filled for all rows (classified from titles 2026-11-30); (c) ask the user once to approve `brew install deno` (reference first frames, §5.0.6). Pull whatever is available: this does not block Block 1. These rows are logged as v1 baseline but do not change the 56.0% baseline (recomputed only on the Studio-metric backfill). Note: the 14 baseline values were read 3-10 days after posting (lifetime-to-date), new videos at 48 h.
- Log every video in `channel/retention.csv` (columns: date, title, premise_size world|object, title_type rule|noun, frame1, voice, length_s, words, metric, stayed_pct, avg_view_s, views_48h, block, notes).
- **Test in blocks of 3 videos, one variable per block, everything else held** (same voice, same length band, same title style, 1 post a day at 6 PM PKT: cadence is held so it cannot confound the blocks).
  - **Pass** = block median ≥ baseline + 5 points and no video under 52%, **or** any single video ≥ 70% or ≥ 5K views at 48 h. Pass = keep the variable and raise the baseline to the block median. **Below the pass line but median ≥ baseline:** run 3 more with the same variable and judge on all 6; after 6, pass by the same rule or drop (never a third extension). **Below baseline: drop it.** If Block 1 (the package) is dropped, keep the frame-1 checklist (§5.0) and return to v1's premise, title and length rules; Block 2 starts on that base.
  - **Buffered videos:** a video built before a block's result is logged keeps the current block's variable; the next block starts with the first video built after the result.
  - **Block 1 = the v2 package** (frame-1 checklist §5.0 + world premise §3a + rule-sentence title §3c + 110-160 s + 6 PM slot): the baseline used none of it consistently, so Block 1 tests the package as a whole against v1; later blocks isolate single variables.
  - **Block 2 = voice:** held setting = Channel Voice "Puck Energetic" (`exaggeration` 0.75 default, line 1 at 0.75, `cfg_weight` 0.4, temperature 0.8; per-line values in `voices.json` stay in 0.45-0.85). Test setting = the same reference voice with `exaggeration` 0.95 on every line and `cfg_weight` 0.3 (faster, punchier read), checked with `qa_voice.py`.
  - **Block 3 = character appeal** (bold face decals per line, bigger heads: CHAR). **Block 4 = premise size** (one object-curse video per pair; our data shows no difference so far, lowest priority). Then title style, then length, then **cadence** (1 vs 3 posts a day for one week: the one difference in the evidence no earlier block tests; held at 1 until then for clean blocks).
- **Production work is frozen** (no new kit features, cameras, looks, clip libraries) until a video passes the gate, **except** what the current block's variable needs (e.g. CHAR faces in Block 3) and a fix for something that visibly breaks a shot. The improvement loop (§11, IMPROVEMENTS.md) works on the gate first.

## 1. Credit and time budget
- One fresh chat per video. Main session on Sonnet 5.5 (`youtube/.claude/settings.local.json`); part writers `model: "sonnet"`; only the reviewers (script advisor §2.6, plan review §4 Step P, frame review §6) are `model: "opus"`.
- **Speed beats polish while no video passes the gate:** one video per session, build in 3 hours or less; the posting cadence stays at 1 a day (§G). Reuse sets, cast, kit and project files; a new set only when the world premise cannot be shown in an existing one (then build the smallest set that shows the rule, plus a crowd).
- Offer to approve 2-3 scripts at once and build them back to back in one fresh session (the user posts daily: keep a buffer of 1-2 finished videos).
- Read files by range, keep tool output short, look at few images.

## 2. Trigger: "let's start work" / "next video" / "script"
1. Check `Finalized_videos/` and memory; do not repeat a premise. Read `channel/retention.csv` (what the last block scored) and the current test block in IMPROVEMENTS.md (which variable this video tests).
2. Check the latest ~10 titles + view counts of @GreenBroRants, @PotAnimations, @butterbloxe, @SensBloxx, @Gelo2MC, @Gneef (yt-dlp; @Gneef added by the user 2026-11-30). Write them to `reference/hot_<date>.txt` (channel, title, views, age in days) so §3a.6 can be checked; never copy a premise.
3. Read `reference/transcripts/top_shorts_2026-11-27.txt` and `reference/growth_evidence_2026-11-30.md` before writing.
4. Reply with **5 premises**, each as its **title** (the rule sentence) + one line saying what frame 1 shows, scored on the premise test (§3a); then **one full script** for the best one with its cast, sets, twist and its alt title.
5. Save the draft to `projects/<slug>/script_draft.txt` and its title to `projects/<slug>/title.txt`, run `python3 studio/templates/script_lint.py <draft>`, fix every FAIL.
6. **Advisor check before the user sees it:** an Opus agent reads the draft, §3 and the evidence file and answers APPROVED or fixes (at most 2 rounds; after round 2 the script goes to the user anyway, with any open fixes listed). Then show the user.
7. **Wait for "approved".** Copy the approved draft to `projects/<slug>/script.txt` (and its title to `title.txt`). Then plan (§4 Step P) and build without further approvals. The only other thing to ask for is "ready" before filming.

## 3. Script: world-rule story (v2)
### 3a. Premise test (all six must pass; a premise that fails one is dropped)
1. **World-sized** (except a Block 4 object-curse video): the rule changes daily life for EVERYONE in the town/world ("Everyone has a string on their back", "You get 1,000,000 steps", "Everyone lives underwater"), not one cursed object or one place (no menus, carousels, lockers, single toys).
2. **Says itself in a title** of at most 45 characters, a sentence a 10-year-old understands: "In This Town, ...", "Everyone ...", "You ... every ...", "Never ...".
3. **Has a number or a countdown** (1,000,000 steps, 13th birthday, every hour).
4. **Frame 1 can show it happening** with people moving (strings on every back, a crowd counting steps), not a prop on a shelf.
5. **Has a loophole** the hero can find in the rule's own words, with a cost.
6. **Not a premise the references already used** (check their titles; same genre is fine, same rule is not).
### 3b. Structure (110-160 s, 455-655 words, 30-45 lines; pace 4.1 words/s incl. pauses, measured on the last 3 voiceovers)
- **Line 1 = the rule in one plain sentence** ("In this town, everyone gets exactly one million steps.") over frame 1 = the rule visibly happening + the rule as on-screen text (sign, counter, tattoo, wristband).
- **Lines 2-3 (by ~8 s): an event or threat aimed at the hero** (the rule breaks, or the hero's own number/date/count is wrong). Our own retention curve (Finders Keepers) lost 47% by 16 s during calm world-building with the first event at 0:31; the lint WARNs if lines 2-3 have no event.
- **Lines 4-10: world facts woven into the event**, each a NEW strange, shown fact with numbers (who has the most, what happens at zero, the rule nobody breaks), and the hero + the person they love (name + one detail) by ~20 s. No calm explaining: a line that adds no fact or event is cut.
- **Middle: escalation with a number ladder** and 2-3 dialogue exchanges; plant the detail that wins the ending.
- **Climax: the hero beats the rule with a loophole in its own wording, with a cost.**
- **Twist that re-reads an earlier line, an emotional final image that echoes line 1.** A final question to the viewer is optional.
- Show what the words say: signs, counters, props, numbers. One rule, one break, one twist; no second side plot.
### 3c. Title and text
- **Title = the rule sentence + one emoji**, at most 45 characters, Title Case, no hashtags, no "#shorts" (e.g. "Everyone Is Born With A Price Tag 🏷️"); save it in `projects/<slug>/title.txt` (the lint checks its length and that line 1 states the same rule). Title style is held constant until its own block (§G).
- The rule text in frame 1 matches the title word for word.
- Log the premise, title type and opening in `channel/retention.csv`, and the stayed % at 48 h.

## 4. After approval
**Step P: plan first, Opus reviews it (user 2026-11-29).** Write nothing else (no voice, sets, parts, kit changes) until this step is done.
1. Copy `studio/templates/PLAN.md` to `projects/<slug>/PLAN.md` and fill every section.
2. **Opus review, round 1:** an Agent with `model: "opus"` gets only file paths, not the builder's opinion: `projects/<slug>/script.txt`, `projects/<slug>/PLAN.md`, `WORKFLOW.md` §G, §3-5. It spends most of its effort on **the first 5 seconds** (does frame 1 show the rule happening, with motion and the rule as text matching `title.txt` word for word: this review is that check, the lint only warns) and on whether a sound-off viewer can follow the story. It must answer `APPROVED` or a numbered list of fixes, each naming the rule it breaks and the line or shot.
3. Apply every fix to PLAN.md. If round 1 was not `APPROVED`, run **round 2** (a new reviewer on the updated PLAN.md, same inputs) and apply its fixes too.
4. **After round 2 the plan is approved automatically.** No third review, no question to the user. Fixes that could not be applied go under "Open issues" in PLAN.md and in the end report.
5. Log each round in the plan's "Review log" (verdict and what changed). Then build exactly what the plan says; a change during the build goes into PLAN.md too.

**Step 0:** only while the gate is unmet (§G): no new kit feature. Build the current **test block's one variable** (IMPROVEMENTS.md) and nothing else. Fix only what visibly breaks a shot.

Project folder `projects/<slug>/`; start from the latest project's pipeline scripts (`projects/the-liar/`, static camera helpers; older `Part.lua` helpers build in camera moves). Part writers: `studio/templates/BRIEF.md`. Per-video data is written fresh, never copied: `repairs.json`, `force.json`, `voices.json`, the event list and walks in `timeline.py`/`assemble.py`, the speakers and cue words in `quotes.py`.

### 4.1 Voice and timeline
- `studio/voice.py` (Chatterbox, the channel voice **Puck**, one narrator for every line). `voices.json` = per-line `exaggeration` at the held setting (§G Block 2): default 0.75, per line 0.45-0.85 (calm low, scared high), `cfg_weight` 0.4, temperature 0.8; only Block 2's test videos differ. No `pace` key (measured 4.1 words/s incl. pauses, 2026-11-30).
- Check every line with `qa_voice.py`; Chatterbox drops words. Re-voice a bad line with a new `seed` and `cfg_weight: 0.4`.
- `timeline.py` (LEAD 0.08, GAP 0.06, MIN_SHOT 1.0; at most ~6 `EXTRA` pauses of 0.35 s or less) -> `make_timeline_lua.py` (~1.2 s beats; `force.json` forces cuts where an action needs its own shot) -> `quotes.py` (lip-sync clips, `studio/lips.py`).
- Word times are proportional inside each line (Whisper drifts).

### 4.2 Studio
- Place `roblox/Stage_v1.rbxl`. Back it up first (`Stage_v1_before_<slug>_<date>.rbxl`). From the shell: `RobloxStudio -task EditFile -localPlaceFile <path>`.
- Code is versioned in `roblox/src/`; `roblox/bridge.py` (127.0.0.1:8765) lets `execute_luau` set `Source`. **Push only in Edit** (a push during Play fails and a batched run rehearses old code). Compare Studio sources with the repo before rehearsing and before a take.
- Each video: a set module `roblox/src/<X>.lua` built in Edit with `require(mod:Clone()).build()`; one Part module in `ReplicatedStorage.Parts` (move older ones to `ServerStorage.OldParts`: the Director loads all of them); workspace attribute `Project = <slug>`; `SET_KEEP` lists every set the part touches.
- Creator Store assets: free only, delete every script, remove brand and company names.
- Audio: all Roblox audio off. `Players.CharacterAutoLoads = false`, `workspace.StreamingEnabled = false`.

### 4.3 Cast: classic blocky avatars
- Classic R15, textured Shirt/Pants, hats and hair, drawn faces (`K.classicHead`, `K.face`). No `generate_avatar`.
- Regulars look the same every video: **Sam** (hero: yellow smiley shirt, orange aviator beanie, navy jeans), **Mom** (red beanie, lavender cardigan), **Juno**, **Leo**. One signature colour each; per-video outfits applied at runtime (see `IF.dress`).
- `ShirtTemplate` needs the texture id (`InsertService:LoadAsset(catalogId)`), not the catalog id. Layered clothing shows as a black tank top. Look at every new outfit: some textures never load.
- Faces: every person shot has a face that matches the words; biggest face on the scare and twist. `smile` and `sleepy` are blank. Serious faces need a `K.OPEN_FACE` partner. `K.place` hides the dynamic head.
- Every actor does something in at least 2 of every 3 shots (walk, turn, gesture, pose). **Body actions must be caused by the words** (user 2026-11-28: video felt dead, but idle gestures read as overacting): the script draft lists one action per line (who does what to whom or to which prop), it plays on the word, and it is checked on frames for arms through bodies and props. Idle motion stays off (`K.noFidget`).

### 4.4 Sets and light
- Detailed, textured sets: real props, textured greenery from `ServerStorage.Scenery` (mesh ids in history, 3r; no ball trees, no flat backdrop sky, no SmoothPlastic ground), dozens of people in wides (wides at most 1 shot in 6, characters still clearly visible). The line from camera to the speaking actor stays clear.
- **Shadows on** (`GlobalShadows`, `CastShadow`); no shadow blob on a face.
- Day, overcast, dusk or night as the story needs; vary the look between videos (user 2026-11-28: not every script light), **but hold the look within a test block (§G)** and keep frame 1 at brightness ≥ 100 (§5.0.4). Overcast = `K.LOOKS` grey cloud cover, soft shadows, NO added light objects. Every light has a visible source. One look per story time, no theme jump inside a scene. Faces always readable (camera face fill).
- Brightness on the finished video: day 100-118, dusk 75-100, night 55-85. Bloom threshold >= 2.0. The screen take reads darker than the rehearsal (`gamma=1.22` in assembly).
- `sunOff()` and hidden Humanoid name tags in every stage.
- Interiors: walls 34 studs with a ceiling above every camera (`CanQuery=false`); never a low ceiling. Test a new set with stills before writing the lines.
- Existing sets: `MN`+`LM` Birch Street, `RC` Room Nine + kitchen, `IF` bedroom/doorway/night street, `YD` school yard, `SL` playground, `FT` family tree/diner, `CR` fairground, `GB` winter street, `CAL` town square, `KEY`, `PD`, `LK`, `TF`.

## 5. Camera, framing and staging
0. **The first 2 seconds (hard gate before filming).** Checklist, marked yes/no at 0.0, 0.5 and 1.5 s on the rehearsal stills; all yes or no take:
   1. **the camera is already moving at frame 1, among moving people** (3 of 4 reference openings move with people filling the frame; ours were all static): eye-level among the crowd, a moving character near the camera fills at least 30% of the frame height. A rule sign or counter only with moving people in the same frame (copy the counters over walkers' heads, not a sign alone). **How:** hand keyframes with `linear = true` on the key list, no `SPEC.CALM` on that line (constant speed, no ease-in; DirectorCam `sample`), moving at least 1 stud between 0.0 and 0.5 s; check on the 0.0 and 0.5 s stills that the framing visibly differs;
   2. a face or creature is visible and reads at thumbnail size, with a face that fits the line;
   3. the rule text is readable at phone size, matches the title and lives in the world (a sign, counter, tattoo, wristband): no title banner covering frame 1;
   4. bright, high-contrast colour: frame-1 brightness: mean luma ≥ 100 on the 0.0/0.5/1.5 s rehearsal stills after the assembly gamma (1.22), whatever the story time; re-checked on the finished video before delivery: mean luma of the first 2 s (`ffmpeg -t 2 -i full_video.mp4 -vf fps=2,scale=72:128,format=gray -f rawvideo -`, the benchmark.py method) ≥ 100, under 100: lower the gamma or relight; the whole-video brightness keeps the §4.4 ranges (no dark or beige-on-beige frame), no black lead-in, no still insert or slow push on a prop;
   5. sound on frame 1 (a hit and the voice's first word); the voice at the block's held setting (§G Block 2);
   6. side by side with the reference first frames in `reference/first_frames/` (0.0 / 0.5 / 1.5 s of 3 reference Shorts; needs a working yt-dlp download, see Licences and folders), ours is not smaller, darker or calmer. Create `reference/first_frames/` if missing. Until those frames exist, compare with the references' thumbnails (`yt-dlp --write-thumbnail --skip-download`, works without deno); item 6 is then judged on thumbnails, never skipped silently.
   In the first 10 s this cut rule wins over "one continuous action = one shot": cut every 1.0-1.5 s, each cut a new framing (size or angle).
1. **Still by default, motivated moves allowed (user 2026-11-28, pending final confirmation). Exception: the first 2 s always move (§5.0.1).** Move only to follow a walker, for one reveal, or one slow push on a scare or the twist (about 1 shot in 5 at most). No handheld sway, orbit or snap zoom.
2. **Level and straight, but not always from the front** (user 2026-11-28: "the camera angle is fixed in the front"). No roll or dutch; keep one side of the action (no 180-degree flips). Inside that side vary the angle with a reason: three-quarter views of a speaker, over-the-shoulder in a two-person talk, a profile for a hand-over or a walk, slightly low for a reveal or a threat, slightly high for a small or sad moment. Never more than two cuts in a row from the same angle.
3. **Consistent.** Same side and similar framing through a conversation; no angle flipping between cuts.
4. **Whole character in frame.** Head, both arms and both hands inside 9:16 with at least 8% margin, close shots included (except the reaction close-ups in item 5); step the camera back instead of cropping. Subject centred; both people of a two-shot fully visible.
5. **Face room.** A head (with hat and hair) fills at most 28% of the frame height; close-ups are chest-up or wider. **Exception (user 2026-11-29, CHAR):** reaction close-ups on the scare and the twist, about 1 shot in 5 at most: the face can fill about half the frame, whole head and hat still inside 9:16, with a bold face that matches the line. The plan marks these beats; `react = true` beats already allow it (built 2026-11-29); further CHAR work only in its test block (§G).
6. **No settling after a cut** (the §5.0.1 opening move is not a glide). The camera is in its final place on the first frame: place actors before the shot is planned (pre-stage them a line earlier); no glide or re-aim.
7. **No overlap.** No part of an actor inside a table, chair, bed, door or wall: standing spot, poses, walk paths. Arm poses need about 3.5 studs of clear space in front. Actors at least 3.8 studs apart (closer contact is placed by hand).
8. **Feet move whenever the body moves.** Travel only with `K.walk` (walk 7-9, run 12-16) and a visible leg cycle; never slide or teleport a visible actor.
9. **Motion comes from the characters,** never from camera moves added to satisfy a score, except the first-2-s move (§5.0.1), which must follow moving people.
- About 1.15-1.5 s per shot. Repeat a framing for a callback.
- **One continuous action = one shot (user 2026-11-28, The Liar 0:14-0:19: three cuts on one walk-in and pause).** Cut only when the picture changes: a new subject, an insert that shows something, a new place. Do not cut between near-identical framings of the same person; `force.json` `{"<line>": []}` makes a whole line one shot. Before filming, list the lines where nothing changes between beats and force them to one.

### Kit facts (`DirectorCam.client.lua`, `Framer.lua`, `Kit.lua`)
- Body clips: `K.clip(name, "fp_help"|"fp_startle"|"fp_pull"|"fp_hug"|"fp_dive", {from, speed, loop, hold})`; the client acting layer skips that actor. New clips: `generate_animation` in Edit, in-place prompts.
- Lying or riding: `K.prone(name, pos, lookAt, pose)` / `K.proneAt` (anchored, `Float` set). `K.STRIDE.walk` 6.5 (one step about 2.2 studs); small actors set attribute `Stride`.
- Reaction close-up: `react = true` on a `close` beat.
- Ground props and two-shots on open ground: hand-placed keys. Frame for the **centre 9:16 strip** only.
- Beat: `{frame, actor|actors, angle, move, move_strength, dist, focus, from, top, pad}`; no move and eye level unless a beat says otherwise. `top` = studs above the head to keep in frame (balloons), `pad` = extra arm room for a reaching or carrying pose.
- Close actors 5.4+ studs apart for clean singles, about 4 for a two-shot. Close-ups over 25% of shots are downgraded to medium.
- `dist` is a multiplier of the framing distance, not studs.
- Hand keyframes: `{{u, pos, look, fov}, ...}`; nothing checks that they keep the subject in frame.
- Inserts: focus a hidden mark (Model + transparent `CanQuery=false` part, `FM_*`, unique across `workspace.Set`); never `at = Vector3` on a wall feature. A focus created on a line's first beat may not exist yet: add `at`, or create it a line earlier. Props with text persist (do not rebuild them each line).
- `CanQuery=false` alone does not guarantee the camera ignores a part: keep decoration out of the camera line; check a blocker with a client raycast.
- **Every `stage()` must call `K.noFidget(name)` after `K.place`** (place starts idle shrugs / head shakes every 1-2 s: read as overacting, user 2026-11-28). The client ACT layer is the only idle motion.
- Never change a `beats` table inside setup/run (server and camera load the Part separately). A `local function` must be declared before use.
- Keep state changes at least 0.2 s away from a cut. The Director sets `Staged` after setup so a line's first stale frames get marked.
- `K.sit` places the root; `K.hold` props need every part welded to the root; poses run on the client (invisible in Edit) and arm poses are skipped on actors framed close; moving by code = anchor the root and `PivotTo`, the next `K.place` frees it.
- Never lay a ground part at the baseplate's height (top 0.5): it flickers. Use 0.75 or higher.
- Static crowds: anchored, collision group that ignores Default (else walkers float), breathing via `K.clientCrowd`.

## 6. Rehearsal and review (before asking "ready")
- Full pass: `From = 0`, `Go = now + 2` in Play, then `qa_log.py` (see `projects/the-liar/`) on `qa/camlog.txt` and the log for errors.
- Stills in Play: `screen_capture` after setting `From` = line start, `Until` = From + 0.01, `Hold` = a time inside the beat, `Go = now + 0.8`, `Staged = nil`.
- `video_capture` segments of 30 s or less show motion, if the permission check allows it (it was denied on 2026-11-27: do not work around a denial).
- Look at **a frame 0.2 s after every line start**, one mid-shot frame per beat (`dry_sheet.py`; `final_sheets.py` does both on a video) and 4-6 frames across every walk (`strip.py`). Check §5 on them: steady, level, whole character, no overlap, feet.
- Camera log: every beat has a `CAMQA`/`CAMKEY` line (read `qa/camlog.txt`; `get_console_output` dumps all of it into the chat).
- `motion_qa.py` on captures trimmed to the story (`trim_motion.py`) is a report, not a gate.
- Stills from one live pass: `studio/templates/stills.py $(swift ../../studio/bin/winid.swift)` run in the project folder (captures Studio's window only, never the screen; one still per beat + contact sheets). Delete `roblox/go.txt` afterwards.
- **Targeted Opus reviewer** on those frames: first the **§5.0 checklist** item by item (yes/no at 0.0, 0.5, 1.5 s, with the reference first frames beside ours), then story clarity sound-off, twist, climax, ending and flagged beats. Fix, then re-check the changed shots.

## 7. Record
- **Ask first.** Only after the user says ready: Studio in Play (restart Play before every take), then `READY=yes ./auto_take.sh final/take.mp4 <length + 6> 0` in the background. It waits for 60 s idle and deletes the take if the microphone is in use, the screen locks or Studio loses focus. Never open a take it did not call VALID.
- Pre-flight: login works (`GetProductInfo(376548738)`; if it fails, ask the user to save, log out and in, and reopen), not locked, auto-lock off, graphics quality 21, `record.sh VIEW` matches `[CAMVP]` x2 within 4 px (4096:1934:8:470 on 2026-11-27; the H.264 encoder fails above 4096 px wide), one still shows only Studio's viewport.
- **Delete `roblox/go.txt` before every Play restart** (a stale one starts the story at once and the take records the ending; 2026-11-30). Do not stop Play in the same step as the take command. Afterwards: no "403" in the output; copy `qa/camlog.txt` to `camlog_take1.txt`.

## 8. Assemble and check
- `assemble.py audio`, `score.py`, then `assemble.py video` (aligns on the white flash, freezes `[REPLAN]` frames, 1440x2560, x264 crf 15), `assemble_music.sh` (score -3 dB, sidechain threshold 0.1 ratio 2, `alimiter level=disabled`).
- On the finished video: `cut_sync.py` (median within +-0.05 s; if not, change the trim offset in `assemble.py`, 0.235 s on 2026-11-27), `flashes.py` plus frame grids (`strip.py`), contact sheets, `qa_take.py`, `motion_qa.py`, -14 LUFS on both versions, a transcript compared with the script.
- Bad frames: repair before asking for a retake (`repair.py` reads `repairs.json`: hold stray frames, or punch back from a later good frame). Off-centre subject: shift the crop from the full-width take (`studio/templates/reframe.py` + the `reframe.json` block in `projects/the-footprints/assemble.py`). Bright sets (snow): lower the assembly gamma (1.01).
- If the score has its own heartbeat, stop it where the sound-effects heartbeat starts.

## 9. Sound
- `sfx_library/`: Sonniss GDC + Freesound CC0 (Pixabay only to fill gaps). Never BBC, Roblox audio or IndexTTS2.
- Ambience, spot effects, foley, stingers; every visible action gets a sound (report any missed). Voice on top.
- Music: an original synthesized score every time (`score.py`), keyed to `events.json`, silence before scares. **Sound from frame 1** (a hit or the rule's signature sound on the first word); no silent opening.

## 10. Deliver
`Finalized_videos/<Title>/`: `full_video.mp4` (voice + effects), `full_video_with_music.mp4`, `background_music.mp3`, `voiceover.mp3`, `voiceover.wav`, `voiceover_script.txt`, `upload.txt`.

`upload.txt`:
- **(A)** only during the title block (§G): the alt title. First have the user confirm in Studio that "Test & compare" is offered for a Short; if not, the title block alternates styles across consecutive posts instead and (A) is dropped.
- **(B)** title as in §3c (the rule sentence); description = a one-line teaser in the narrator's voice that hides the ending, one keyword sentence, then `#roblox #horror #shorts`; tags = CORE + 2-3 story tags, 500 characters at most.
  CORE: roblox, robloxstory, robloxanimation, roblox horror, roblox horror story, roblox animation, roblox story, horror animation, animated horror story, scary story animation, horror short, horror shorts, creepy story, scary stories, scary story, horror story, twist ending, in this town roblox, in this world roblox story, roblox scary story, loophole, shorts, youtubeshorts, animation, storytime
- Both: `Category: Gaming  ->  Game title: Roblox (type it in the box that appears; same as GreenBroRants)`. Not made for kids (check after upload).
- Remind the user: Visibility **Public** (check Content > Visibility), 1 post a day (held, §G), post time 6:00 PM Pakistan, and send stayed-to-watch % + views at 48 h (or let vidIQ read them).

End report: title, length, cast, what was checked, what the plan review changed (and its open issues), concerns.

## 11. Improve after every video (see `IMPROVEMENTS.md`)
After delivery: `studio/venv/bin/python studio/templates/benchmark.py projects/<slug> "<Title>"` (production numbers: a check, not the goal) and the log entry. At 48 h: stayed % + views into `channel/retention.csv`. After every 3-video block: compare with the previous block (§G), keep or drop the tested variable, pick the next variable, tell the user the block result in one line.

## Licences and folders
- **yt-dlp video download** needs a JavaScript runtime since 2026-11 (YouTube "n challenge"): `brew install deno` (user approval needed; listing titles/views still works without it).
- Sonniss GDC (commercial, no credit), Freesound CC0, Chatterbox (MIT), Kokoro (Apache-2.0). **Still unchecked:** Roblox's terms for using its visuals and catalog items in monetized videos.
- `projects/<slug>/` work files; `Finalized_videos/`; `roblox/` place, backups, `src/`; `studio/` voice, templates (the check scripts named above are in `studio/templates/`), `venv/`, `models/` and `sfx/` (do not delete); `sfx_library/`; `reference/`; `channel/`; `skill-repo/` (separate public repo, not part of this workflow).
