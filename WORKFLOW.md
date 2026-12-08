# Loophole: video workflow v4 (2026-12-01, system upgrade; v3 is in docs/history/)

Channel **Loophole** (@Loophole): animated rule-world story Shorts made in **Roblox Studio**, 9:16, **110-160 s** (**block B3: 45-60 s**; hard cap 2:55), **3 posts a day**.
Rules live here, one version each: when a rule changes, **edit it here**. Build commands and kit facts: `roblox/KIT.md` (read only while building). History: `docs/history/` (not rules). Evidence: `reference/growth_evidence_2026-11-30.md`.

## 0. Never break
- **Never upload.** The user uploads. **No burned-in captions** (`CAPTIONS = False`).
- **A take records the real screen:** film only after the user says "ready" (§7).
- Original stories only: copy the reference channels' format, never their stories, lines or titles.
- **Rules change only when a test block closes, or when the user asks.** A rejected video is logged with `block = single` and does not reset the block.
- Production is frozen (no new kit features, looks or clip libraries) except the current block's variable and fixes for a visibly broken shot.
- After every delivered video, commit code and docs in the local git repo (media is ignored; no push, no Claude attribution).

## G. The gate (the only scoreboard that decides what we keep)
- **Run `python3 channel/gate.py` at the start of every session.** It prints the baseline, each block's verdict, the videos due for 48 h numbers, and the next video's block, arm and slot. If numbers are due, ask the user for them first, in one list (Studio "Stayed to watch" % and views; never block on vidIQ).
- **Metric:** Studio "Stayed to watch" % at 48 h (`metric = studio_stayed`) and views at 48 h. Baseline = median of the v1 rows (the proxy until the user's Studio backfill lands). Log every video in `channel/retention.csv` (incl. `posted_at` PKT, `slot`, `arm`, `build_min`, `calls`).
- **Blocks:** interleaved A/B, 6 videos per arm, arms alternating A,B,A / B,A,B across the 3 daily slots, so both arms share days and slots. **Pass** = mean stayed of B ≥ mean of A + 3 points, or median 48 h views of B ≥ 1.5x A, or any B video ≥70% or ≥5K views at 48 h. Pass = B becomes the new A; otherwise drop it. No extensions. `gate.py` prints the odds (about 83% to pass a real +5, about 7% to pass no effect); a DROP means "not shown to help", and a dropped idea may come back as a bigger version.
- **Slots (PKT):** 1 = 12:00, 2 = 18:00, 3 = 21:00 (confirmed by the user 2026-12-01).
- **Buffered videos:** a video built before a block's result is read keeps the old A. The next block starts posting while the last one waits for its 48 h read.
- **Agenda** (`BLOCKS` in `gate.py`):
  - **B1** = the v3 package at 3 a day (story §3, camera §5, rooms and light, rule-sentence title, 110-160 s). One arm, 6 videos, judged against the baseline: pass at median ≥ baseline + 5, or one video ≥70% / ≥5K.
  - **B2** = the first 2 seconds: A = v3 opening; B = a very different opening (a face filling the frame mid-line or mid-scream, a camera already whipping, a loud first word, the rule sign in shot 2). Only the first 2 s differ.
  - **B2 closed unread** (user, 2026-12-08).
  - **B3** = ride/challenge stories (user, 2026-12-08; `reference/ride_format_2026-12-08.md`). One arm, 6 videos, same pass rule as B1. Overrides for B3 only: brightness follows the script (day moments bright, night and smoke dark, faces readable; user 2026-12-08), not the §4.5 ranges; one moving ride set instead of 6 places, outdoors; the kit may gain scrolling scenery, a crowd, a creature and free store models (delete every script in them; back up the place first). Script rules that replace §3 for B3 (user 2026-12-08: short videos, focus on interesting scripts): **45-60 s, 165-220 words (aim 180-210), 10-20 lines**; title = `Keep <Verb>ing` + one emoji; line 1 states the ride rule and the threat in our own words; at most one line of world facts; the surprise lands by ~10 s; one rule, one plan that backfires, one loophole; the last line is a reveal that flips the story, not a joke added after it.
  - **B4** = voice energy: A = the channel voice at its default; B = a more energetic setting on every line (the voice itself changed to VoiceStudio on 2026-12-08, user request: Puck/Chatterbox exaggeration numbers no longer apply; set B when the block starts).
  - **B5** = character appeal (bold face decals per line, bigger heads).
  - Then premise class (world vs object), then length.
- **Pivot rule:** if B1-B5 give no pass and no video above 3K views at 48 h, stop tuning production and bring the user one format-change proposal (for example Gneef-style 30-40 s skits, or a "that's called X" fact style) on the same kit.

## 1. Budget and sessions
- Main session on Sonnet 5.5; part writers `model: "sonnet"`; only reviewers are `model: "opus"`.
- **Sessions:** one chat for the day's script batch (3 scripts); one fresh chat per video build, up to a checked rehearsal; one chat for the day's batched takes, assembly and delivery.
- **Targets (measured per video in `retention.csv`):** ≤75 min build, tool calls about half of the old ~120. Reuse sets, cast and kit first (`roblox/KIT.md` K4 lists the sets); a new set only when nothing fits, small.
- **Review loops are capped:** one full rehearsal, one stills pass, one Opus frame review, one fix round, re-stills of the changed shots only. What is still open goes into the end report; it does not start another loop. Wait on a rehearsal with a background command or Monitor, never `sleep` polls.
- Read files by range, keep tool output short, look at few images.

## 2. Trigger: "let's start work" / "next video" / "script"
1. Run `gate.py` (§G). Check `Finalized_videos/` and the memory status entry; do not repeat a premise.
2. Check the latest ~10 titles and view counts of @GreenBroRants, @PotAnimations, @butterbloxe, @SensBloxx, @Gelo2MC, @Gneef, @ItsBaseplate (yt-dlp) into `reference/hot_<date>.txt` (channel, title, views, age in days). Never copy a premise.
3. Read the evidence file and 4 transcripts from `reference/transcripts/top_shorts_2026-11-27.txt` (66 KB: read by line range, one `###` entry = 3 lines; pick ones near the premise).
4. **Write 3 scripts (one day's posts)**, each with its title, a one-line frame 1, cast, sets (reused first), twist and alt title. Save each to `projects/<slug>/script_draft.txt` + `title.txt`; run `python3 studio/templates/script_lint.py <draft>` and fix every FAIL.
5. **One Opus review for the batch** (one round): it reads the drafts, §3 and the evidence file, and answers APPROVED or fixes per script. Apply the fixes, then show the user all 3 for **one approval**.
6. After "approved": copy each to `script.txt`. From here on, no more approvals except "ready" before takes (§7).

## 3. Script: personal rule story
### 3a. Premise test (all must pass)
1. **Personal:** line 1 puts a fear on the hero that a child feels without explanation (replaced, blamed, left out, not believed).
2. **One rule** in one sentence that applies to everyone in the town (an object curse only in its own block). No second rule or exception needed.
3. **A visible villain** with one frightening look.
4. **Says itself in a title** of at most 45 characters a 10-year-old understands ("In This Town, ...", "Everyone ...", "Never ...").
5. **A deadline or a number.** 6. **Frame 1 can show the hero and the threat together.** 7. **A plan the hero tries that can backfire.** 8. **Not a premise the references already used.**
### 3b. Structure (110-160 s, 405-585 words, 30-45 lines; narration 220 words a minute incl. pauses, user 2026-12-06)
- **Line 1 = the hero's problem inside the rule**, over frame 1 showing it, with the rule as world text (a sign, paper or screen).
- **Rule explained and an event hitting the hero by 0:10**; after that every line is an event or an action, never explanation. The hero and the person they love are clear by ~20 s.
- **Middle:** the villain wins ground in short shown beats, 2-3 dialogue exchanges; plant the line that explains the twist.
- **Climax and twist:** the hero's own plan backfires because the villain wanted it; end on one short, sharp line. Vary the device between videos; never copy the references' devices.
- Each line names one body action caused by the words (who does what to whom or to which prop). One rule, one twist, no side plot.
### 3c. Title and text
- **Title = the rule sentence + one emoji**, ≤45 characters, Title Case, no hashtags. The rule text in frame 1 matches it word for word.

## 4. Build (one fresh chat per video)
**HOLD lifted (user 2026-12-02, option A).** The B1 variable includes the v3 camera: push-in on every shot, the §5 face sizes in the guard, the close-up cap at 35%. **Camera v4 proof = the first B1 video's rehearsal** (`cam_gate.py`, 9:16 stills): head >= 30% of frame height on at least 20% of beats, and no cut-off, empty or face-covered beat. If it misses, fix that Part's shots (one fix round, §1) and note it in IMPROVEMENTS; it does not stop the batch. The plan lists a HEAD target per shot (PLAN.md §4): at most 1 crowd wide per act with a named front face, at most 1 insert in 10 and none repeated, tags and props never over a face.
1. **Plan:** copy `studio/templates/PLAN.md` to `projects/<slug>/PLAN.md` (first-10-s shot list, set and cast reuse, the block's variable). **One Opus review round** (inputs: file paths only; most effort on the first 5 s and sound-off clarity); apply its fixes; open items go under "Open issues". Build exactly what the plan says.
2. **Apply the block's arm** (`gate.py` says which) and hold everything else.
3. Start from the latest project's scripts (`projects/most-coins/`); part writers get `studio/templates/BRIEF.md`; per-video data is written fresh, never copied (`repairs.json`, `force.json`, `voices.json`, events and walks, quotes). Voice, timeline, Studio, cast, sets: `roblox/KIT.md` K1-K5.
4. **Cast:** classic blocky avatars; the regulars look the same every video (Sam, Mom, Juno, Leo); one hero in a bold outfit; most shots hold 1-3 characters; every person shot has a face matching the words; body actions caused by the words, no idle fidgets, never people just standing.
5. **Sets and light:** at least 6 places, most shots indoors, reused sets first; detailed props, no flat backdrops; numbers live on world objects (no floating counters or name tags); shadows on; warm, dim, contrasted light indoors, night for the threat; brightness (user 2026-12-02: our looks were too light and bright) indoor day 60-80, night 35-60, faces still readable (CamFill; face mean luma >= 90 on the 9:16 crop); the look is held within a block.

## 5. Camera
0. **The first 2 seconds** (checked on rehearsal stills and the finished video; all yes or no take): the camera is already pushing in at frame 1 toward the hero or villain with something moving, the main face at least 30% of frame height; the threat is visible by 1.5 s; the rule text is readable at phone size and lives in the world; mean luma of the first 2 s ≥70 (lowered from 85 on 2026-12-02 for the moodier look; if B1 shows a worse first-seconds drop, raise it again); sound on frame 1; ours side by side with `reference/first_frames/` is not smaller, darker or calmer (yt-dlp video downloads work: deno installed 2026-12-01). In the first 10 s cut every 0.8-1.2 s, each cut a new framing.
1. **Every shot moves:** a slow constant push-in (5-10% closer by the cut) from the first frame; follow walkers; one quick punch-in on the scare. No handheld sway, orbit or roll.
2. **Level, one side of the action, varied angles with a reason** (three-quarter, over-the-shoulder, profile, slightly low for a threat, slightly high for a small moment); never more than two cuts in a row from the same angle; no near-identical framings back to back.
3. **Subject whole and centred where it matters:** the head stays inside 9:16 for the whole push, with the hand or prop the line is about; both people of a two-shot visible.
4. **Closer faces:** normal shots waist- or chest-up, head ≤40% of frame height; scare, twist and big reactions 50-65% (about 1 shot in 4).
5. **No settling after a cut, no overlap with furniture or walls, feet move whenever the body moves** (walk with a leg cycle; never slide or teleport).
6. **A picture change about every second** (median ≤1.0 s).
- Kit facts for all of this: `roblox/KIT.md` K5.

## 6. Rehearse and review (before asking "ready")
- One full pass in Play, then `studio/templates/cam_gate.py` and `qa_log.py` on `qa/camlog.txt` (every beat has a CAMQA/CAMKEY line); stills of every beat with `stills.py`; check §5 on them, the gate's failing beats first.
- Transcribe the narration (`qa_voice.py` + one full transcript) and fix unclear lines now; re-still every camera changed after the last stills.
- One Opus frame review: §5.0 item by item, then sound-off story clarity, twist, ending and flagged beats. One fix round (§1). Details: `roblox/KIT.md` K6.

## 7. Record (batched)
- **Ask first. One "ready" covers the day's batch of up to 3 takes** (user-approved 2026-12-01; about 3 x (length + 2 min) of an idle Mac). For each video: swap its Part in, set `workspace.Project`, delete `roblox/go.txt`, compare sources, restart Play, run `auto_take.sh` (its idle, lock and focus checks stay), stop Play, copy the camlog. Every set in the batch must already be built and saved in the place (backup first). Stop at the first invalid take and report it. Pre-flight and commands: `roblox/KIT.md` K7.

## 8. Assemble, check, sound
- After `timeline.py`, run `python3 studio/templates/pace.py <project>` (kit pace numbers; a report, not a gate).
- Assemble, music, cut sync, flashes, `qa_take.py`, `motion_qa.py`, -14 LUFS on both versions, a transcript checked against the script: `roblox/KIT.md` K8. Repair bad frames before asking for a retake. Report a missed target plainly; it is not by itself a reason for a retake.
- Sound (`roblox/KIT.md` K9): Sonniss GDC and Freesound CC0 only (Pixabay to fill gaps; never BBC, Roblox audio or IndexTTS2); every visible action has a sound; an original score keyed to `events.json`; sound from frame 1.

## 9. Deliver
`Finalized_videos/<Title>/`: `full_video.mp4`, `full_video_with_music.mp4`, `background_music.mp3`, `voiceover.mp3`, `voiceover.wav`, `voiceover_script.txt`, `upload.txt`.
- `upload.txt`: the title (§3c); description = a one-line teaser in the narrator's voice that hides the ending, one keyword sentence, then `#roblox #horror #shorts`; tags = CORE + 2-3 story tags (≤500 characters). CORE: roblox, robloxstory, robloxanimation, roblox horror, roblox horror story, roblox animation, roblox story, horror animation, animated horror story, scary story animation, horror short, horror shorts, creepy story, scary stories, scary story, horror story, twist ending, in this town roblox, in this world roblox story, roblox scary story, loophole, shorts, youtubeshorts, animation, storytime. Category: Gaming, game title Roblox. Not made for kids.
- Remind the user: Visibility Public, **the video's slot** (`gate.py`; slots in §G are fixed PKT times), and send stayed % + views at 48 h.
- End report: title, length, block and arm, what was checked, what the plan review changed, open issues, `build_min` and tool calls.

## 10. Improve after every video
After delivery: `studio/venv/bin/python studio/templates/benchmark.py projects/<slug> "<Title>"` (a check, not the goal), the `retention.csv` row, one short entry in `IMPROVEMENTS.md`, the git commit. When a block closes: `gate.py` verdict, keep or drop, tell the user in one line, start the next block.
