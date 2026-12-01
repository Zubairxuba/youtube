# Candle Animations: video workflow (current rules only; cleaned 2026-11-27)

Channel **Loophole** (**@Loophole**, renamed from Candle Animations on 2026-11-29): animated story Shorts made in **Roblox Studio**, 9:16 only, under 2:00, aim **60-100 s** (LEN, 2026-11-29).
One version of each rule lives here. Old lessons and replaced rules are in `WORKFLOW_HISTORY.md` (not rules). When a rule changes, **edit it here**; do not add a second section that overrides it.

## 0. Never break
- **Never upload.** The user uploads.
- **No burned-in captions** (`CAPTIONS = False`); the user adds their own.
- **A take records the real screen.** Film only after the user says they are ready (§7).
- Original stories only. Copy the reference channels' format, never their stories, lines or titles.

## 1. Credit budget
- One fresh chat per video. Main session on Sonnet 5.5 (`youtube/.claude/settings.local.json`); part writers `model: "sonnet"`; only the reviewers (plan review §4 Step P, frame review §6) are `model: "opus"`.
- Reuse sets, cast and project files. A new asset-built set is OK when the story needs it.
- Offer to approve 2-3 scripts at once and build them back to back in one fresh session.
- Read files by range, keep tool output short, look at few images.

## 2. Trigger: "let's start work" / "next video" / "script"
1. Check `Finalized_videos/` and memory; do not repeat a premise.
2. Check the latest ~10 titles of @GreenBroRants, @PotAnimations, @butterbloxe, @SensBloxx, @Gelo2MC, @Gneef (yt-dlp; @Gneef added by the user 2026-11-30).
3. Read `reference/transcripts/top_shorts_2026-11-27.txt` (their top Shorts) before writing.
4. Reply with **3 premises** (each with its title), **one full script** for the recommended one, its **cast list, sets and twist**.
5. Save the draft to `projects/<slug>/script_draft.txt`, run `python3 studio/templates/script_lint.py <draft>`, fix every FAIL.
6. **Wait for "approved".** Then write the build plan and get it reviewed by Opus (§4 Step P), then build without further approvals. The only other thing to ask for is "ready" before filming.

## 3. Script: rule-world mind game (approved with "I'm Fine")
- Follow the @GreenBroRants format: visual beat cuts, a face or emote cue for every line, tight conversational pacing, sharp escalation, a twist and a circular callback.
- **Line 1 states one big world rule in a plain sentence:** "In this world, anything you hide doubles at midnight."
- **Line 2-3 is the night the rule breaks** (first plot event by ~7 s). In the first 30 s **every line adds a new strange fact or an event**; no calm explaining (LEN: half the viewers left during 0:05-0:30 of Finders Keepers). World-building is fine when each fact is stranger than the last and on screen (GreenBroRants' Rubik's cube spends 30 s on the world and holds 20M views).
- The rule has **clear logic with numbers**, shown through the event, not a list of examples. One rule, one break, one twist; no second "example victim" side plot.
- Optional ending: a **Part 1** cliffhanger ("Part 2" card) instead of a full resolution, when the story splits naturally.
- **Plant the detail that wins the ending** early ("everyone who answers takes an equal piece").
- The hero wins or chooses **by using the rule itself**: a loophole or a paradox, with a cost.
- A twist gives earlier words a second meaning. End with a resolution, an epilogue and an emotional image that echoes a line. A final question to the viewer is optional.
- No random object curse; no "One. Two. Three." clue list unless the story needs it.
- **60-100 s: 20-32 lines, about 240-395 words** (`LIMIT = 100.0`; LEN 2026-11-29, replaced 1:45-1:55 / 470 words). The references run 2:00-3:00, so length is not the problem; a slow opening is. Cut setup, not story. First person, conversational, dialogue, escalating numbers.
- Show what the words say: signs, clocks, props, numbers; about a quarter to a third of shots are inserts.
- Shot 1 is the strongest, strangest image and matches line 1, with **the rule visible as text** on a sign, note or prop (sound-off viewers).
- Titles: `The <Noun> <one emoji>` (2-3 words) or a short rule teaser under 40 characters; no hashtags.
- Log the opening style and later the retention numbers in `channel/retention.csv` (target: 65-70% or more stayed to watch).

## 4. After approval
**Step P: plan first, Opus reviews it (user 2026-11-29).** Write nothing else (no voice, sets, parts, kit changes) until this step is done.
1. Copy `studio/templates/PLAN.md` to `projects/<slug>/PLAN.md` and fill every section.
2. **Opus review, round 1:** an Agent with `model: "opus"` gets only file paths, not the builder's opinion: `projects/<slug>/script.txt`, `projects/<slug>/PLAN.md`, `WORKFLOW.md` §3-5, the open rows of `IMPROVEMENTS.md`. It must answer `APPROVED` or a numbered list of fixes, each naming the rule it breaks and the line or shot.
3. Apply every fix to PLAN.md. If round 1 was not `APPROVED`, run **round 2** (a new reviewer on the updated PLAN.md, same inputs) and apply its fixes too.
4. **After round 2 the plan is approved automatically.** No third review, no question to the user. Fixes that could not be applied go under "Open issues" in PLAN.md and in the end report.
5. Log each round in the plan's "Review log" (verdict and what changed). Then build exactly what the plan says; a change during the build goes into PLAN.md too.

**Step 0:** build the top item(s) of `IMPROVEMENTS.md` into the kit and test in Play. Open on 2026-11-30: **ANIM** round 2 (The Footprints: frozen 48%, motion 2.98) and **CHAR** (bold faces, head scale).

Project folder `projects/<slug>/`; start from the latest project's pipeline scripts (`projects/the-liar/`, static camera helpers; older `Part.lua` helpers build in camera moves). Part writers: `studio/templates/BRIEF.md`. Per-video data is written fresh, never copied: `repairs.json`, `force.json`, `voices.json`, the event list and walks in `timeline.py`/`assemble.py`, the speakers and cue words in `quotes.py`.

### 4.1 Voice and timeline
- `studio/voice.py` (Chatterbox, the channel voice **Puck**, one narrator for every line). `voices.json` = per-line `exaggeration` (calm 0.4-0.5, scared 0.75-0.9); no `pace` key (default ~4.5 words/s).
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
- Day, overcast, dusk or night as the story needs; **vary the look between videos (user 2026-11-28: not every script light)**. Overcast = `K.LOOKS` grey cloud cover, soft shadows, NO added light objects. Every light has a visible source. One look per story time, no theme jump inside a scene. Faces always readable (camera face fill).
- Brightness on the finished video: day 100-118, dusk 75-100, night 55-85. Bloom threshold >= 2.0. The screen take reads darker than the rehearsal (`gamma=1.22` in assembly).
- `sunOff()` and hidden Humanoid name tags in every stage.
- Interiors: walls 34 studs with a ceiling above every camera (`CanQuery=false`); never a low ceiling. Test a new set with stills before writing the lines.
- Existing sets: `MN`+`LM` Birch Street, `RC` Room Nine + kitchen, `IF` bedroom/doorway/night street, `YD` school yard, `SL` playground, `FT` family tree/diner, `CR` fairground, `GB` winter street, `CAL` town square, `KEY`, `PD`, `LK`, `TF`.

## 5. Camera, framing and staging
1. **Still by default, motivated moves allowed (user 2026-11-28, pending final confirmation).** Move only to follow a walker, for one reveal, or one slow push on a scare or the twist (about 1 shot in 5 at most). No handheld sway, orbit or snap zoom.
2. **Level and straight, but not always from the front** (user 2026-11-28: "the camera angle is fixed in the front"). No roll or dutch; keep one side of the action (no 180-degree flips). Inside that side vary the angle with a reason: three-quarter views of a speaker, over-the-shoulder in a two-person talk, a profile for a hand-over or a walk, slightly low for a reveal or a threat, slightly high for a small or sad moment. Never more than two cuts in a row from the same angle.
3. **Consistent.** Same side and similar framing through a conversation; no angle flipping between cuts.
4. **Whole character in frame.** Head, both arms and both hands inside 9:16 with at least 8% margin, close shots included (except the reaction close-ups in item 5); step the camera back instead of cropping. Subject centred; both people of a two-shot fully visible.
5. **Face room.** A head (with hat and hair) fills at most 28% of the frame height; close-ups are chest-up or wider. **Exception (user 2026-11-29, CHAR):** reaction close-ups on the scare and the twist, about 1 shot in 5 at most: the face can fill about half the frame, whole head and hat still inside 9:16, with a bold face that matches the line. The plan marks these beats; the `MAX_HEAD` guard in DirectorCam needs a per-beat override for them (backlog CHAR).
6. **No settling after a cut.** The camera is in its final place on the first frame: place actors before the shot is planned (pre-stage them a line earlier); no glide or re-aim.
7. **No overlap.** No part of an actor inside a table, chair, bed, door or wall: standing spot, poses, walk paths. Arm poses need about 3.5 studs of clear space in front. Actors at least 3.8 studs apart (closer contact is placed by hand).
8. **Feet move whenever the body moves.** Travel only with `K.walk` (walk 7-9, run 12-16) and a visible leg cycle; never slide or teleport a visible actor.
9. **Motion comes from the characters,** never from camera moves added to satisfy a score.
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
- **Targeted Opus reviewer** on those frames: hook, twist, climax, ending and flagged beats. Fix, then re-check the changed shots.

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
- Music: an original synthesized score every time (`score.py`), keyed to `events.json`, silence before scares.

## 10. Deliver
`Finalized_videos/<Title>/`: `full_video.mp4` (voice + effects), `full_video_with_music.mp4`, `background_music.mp3`, `voiceover.mp3`, `voiceover.wav`, `voiceover_script.txt`, `upload.txt`.

`upload.txt`:
- **(A)** teaser title + one emoji, empty description, no tags.
- **(B)** title as in §3; description = a one-line teaser in the narrator's voice that hides the ending, one keyword sentence, then `#roblox #horror #shorts`; tags = CORE + 2-3 story tags, 500 characters at most.
  CORE: roblox, robloxstory, robloxanimation, roblox horror, roblox horror story, roblox animation, roblox story, horror animation, animated horror story, scary story animation, horror short, horror shorts, creepy story, scary stories, scary story, horror story, twist ending, in this town roblox, in this world roblox story, roblox scary story, loophole, shorts, youtubeshorts, animation, storytime
- Both: `Category: Gaming  ->  Game title: Roblox (type it in the box that appears; same as GreenBroRants)`. Not made for kids (check after upload).
- Remind the user: Visibility **Public** (check Content > Visibility), 1-2 posts a day at most, post time 6:00 PM Pakistan, send stayed-to-watch % and average view duration after 48 h.

End report: title, length, cast, what was checked, what the plan review changed (and its open issues), concerns.

## 11. Improve after every video (see `IMPROVEMENTS.md`)
After delivery: `studio/venv/bin/python studio/templates/benchmark.py projects/<slug> "<Title>"`, add the log entry, re-rank the backlog, update the rules here, tell the user the scoreboard line and what is next.

## Licences and folders
- Sonniss GDC (commercial, no credit), Freesound CC0, Chatterbox (MIT), Kokoro (Apache-2.0). **Still unchecked:** Roblox's terms for using its visuals and catalog items in monetized videos.
- `projects/<slug>/` work files; `Finalized_videos/`; `roblox/` place, backups, `src/`; `studio/` voice, templates (the check scripts named above are in `studio/templates/`), `venv/`, `models/` and `sfx/` (do not delete); `sfx_library/`; `reference/`; `channel/`; `skill-repo/` (separate public repo, not part of this workflow).
