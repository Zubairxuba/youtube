# Build kit: how-to for the Studio, assembly and QA steps

Read this only while building, rehearsing, filming or assembling. The rules are in `WORKFLOW.md`; this file holds the commands and kit facts behind them (moved from WORKFLOW v3 on 2026-12-01). When a fact here is wrong, fix it here.

## K1. Voice and timeline
- `studio/voice.py` (**VoiceStudio, since 2026-12-08, user request**: design voice "LF Young Narrator", profile `6aa93f0b`, 32 steps, local MCP `http://127.0.0.1:3900/mcp/`; VoiceStudio must be running and the OmniVoice licence accepted). Pace: pause 0.1 s, tempo 1.06 (about 220 wpm; 2-line test gave 231 at 1.12). `voices.json` per line: `speed`, `instruct` (e.g. "whisper"), `pace`. The old Chatterbox voice runs only if the video folder has `chatterbox.txt`. Candidates: `voice/candidates/`.
- Check every line with `qa_voice.py` (TTS can drop or misread words). Re-voice a bad line by deleting its cached file in `lines/` or giving it a different `speed`.
- `timeline.py` (LEAD 0.08, GAP 0.06, MIN_SHOT 1.0; at most ~6 `EXTRA` pauses of 0.35 s or less) -> `make_timeline_lua.py` (~1.2 s beats; `force.json` forces cuts where an action needs its own shot) -> `quotes.py` (lip-sync clips, `studio/lips.py`).
- Word times are proportional inside each line (Whisper drifts).
- Write clock times and big numbers as words ('five fifty-eight'): Chatterbox misreads '5:58' and `qa_voice.py` can pass it (2026-12-04).

## K2. Studio
- Place `roblox/Stage_v1.rbxl`. Back it up first (`Stage_v1_before_<slug>_<date>.rbxl`). From the shell: `RobloxStudio -task EditFile -localPlaceFile <path>`.
- Code is versioned in `roblox/src/`; `roblox/bridge.py` (127.0.0.1:8765) lets `execute_luau` set `Source`. **Push only in Edit** (a push during Play fails and a batched run rehearses old code). Compare Studio sources with the repo before rehearsing and before a take.
- Each video: a set module `roblox/src/<X>.lua` built in Edit with `require(mod:Clone()).build()`; one Part module in `ReplicatedStorage.Parts` (move older ones to `ServerStorage.OldParts`: the Director loads all of them); workspace attribute `Project = <slug>`; `SET_KEEP` lists every set the part touches.
- Creator Store assets: free only, delete every script, remove brand and company names.
- Audio: all Roblox audio off. `Players.CharacterAutoLoads = false`, `workspace.StreamingEnabled = false`.

## K3. Cast: classic blocky avatars
- Classic R15, textured Shirt/Pants, hats and hair, drawn faces (`K.classicHead`, `K.face`). No `generate_avatar`.
- Regulars look the same every video: **Sam** (hero: yellow smiley shirt, orange aviator beanie, navy jeans), **Mom** (red beanie, lavender cardigan), **Juno**, **Leo**. One signature colour each; per-video outfits applied at runtime (see `IF.dress`).
- **One hero per video** in a bold outfit nobody else wears, filling the frame; most shots hold 1-3 characters; crowds only where the story needs them.
- `ShirtTemplate` needs the texture id (`InsertService:LoadAsset(catalogId)`), not the catalog id. Layered clothing shows as a black tank top. Look at every new outfit: some textures never load.
- Faces: every person shot has a face that matches the words; biggest face on the scare and twist. `smile` and `sleepy` are blank. Serious faces need a `K.OPEN_FACE` partner. `K.place` hides the dynamic head.
- **Mouths (user 2026-12-05, flat black shapes looked cheap):** curved drawn mouths from `roblox/faces/make.py` (one atlas per shape, ids in `BoldFace.M.MOUTHS`; upload through the bridge URL). The hero uses `determined` on action lines. Sam's smiley shirt stays (user). Show the user face stills (front and three-quarter, mouth closed and open) before the first take after any face change. The first capture after a change is blank.
- Every actor does something in at least 2 of every 3 shots (walk, turn, gesture, pose). **Body actions must be caused by the words** (user 2026-11-28: video felt dead, but idle gestures read as overacting): the script draft lists one action per line (who does what to whom or to which prop), it plays on the word, and it is checked on frames for arms through bodies and props. Idle motion stays off (`K.noFidget`).

## K4. Sets and light
- **Rooms (v3):** at least 6 places per video, most shots indoors; detailed textured props and greenery from `ServerStorage.Scenery` (mesh ids in history, 3r; no ball trees, no flat backdrop sky, no SmoothPlastic ground); one subject per shot against a readable background; wides at most 1 shot in 6. The line from camera to the speaking actor stays clear. Big insert close-ups of story objects (a poster, a paper, a clock, a lock), at most 1 shot in 10.
- **No floating counters or name tags above heads:** numbers live on world objects (a paper, screen or sign).
- **Shadows on** (`GlobalShadows`, `CastShadow`); no shadow blob on a face.
- **Warm, dim, contrasted light** indoors; night for the threat. Overcast = `K.LOOKS` grey cloud cover, soft shadows. Vary the look between videos (user 2026-11-28), **but hold it within a test block (§G)**. Every light has a visible source. One look per story time, no theme jump inside a scene. Faces always readable (camera face fill).
- Brightness on the finished video (v3): indoor day 60-80, night 35-60 (user 2026-12-02; was 80-100 and 55-85). Bloom threshold >= 2.0. The screen take reads darker than the rehearsal: set the assembly gamma from the measured take (1.0-1.22).
- `sunOff()` and hidden Humanoid name tags in every stage.
- Interiors: walls 34 studs with a ceiling above every camera (`CanQuery=false`); never a low ceiling. Test a new set with stills before writing the lines.
- Existing sets: `MN`+`LM` Birch Street, `RC` Room Nine + kitchen, `IF` bedroom/doorway/night street, `YD` school yard, `SL` playground, `FT` family tree/diner, `CR` fairground, `GB` winter street, `CAL` town square, `KEY`, `PD`, `LK`, `TF`.


## K5. Kit facts (`DirectorCam.client.lua`, `Framer.lua`, `Kit.lua`)
- Body clips: `K.clip(name, "fp_help"|"fp_startle"|"fp_pull"|"fp_hug"|"fp_dive", {from, speed, loop, hold})`; the client acting layer skips that actor. New clips: `generate_animation` in Edit, in-place prompts.
- Lying or riding: `K.prone(name, pos, lookAt, pose)` / `K.proneAt` (anchored, `Float` set). `K.STRIDE.walk` 6.5 (one step about 2.2 studs); small actors set attribute `Stride`.
- Reaction close-up: `react = true` on a `close` beat.
- Camera v4: every push runs at constant speed from the cut's first frame (auto shots and hand keys; `keys.ease = true` to settle on purpose). The 0.0 and 0.5 s stills must visibly differ.
- Ground props and two-shots on open ground: hand-placed keys. Frame for the **centre 9:16 strip** only.
- Beat: `{frame, actor|actors, angle, move, move_strength, dist, focus, from, top, pad}`; eye level unless a beat says otherwise. Default move: `push_in` (7% a second, 5-10% a shot); `snap_zoom` on the beat that holds the scare sound; walkers are followed. `move = "static"` = hold still (cam_gate does not flag it). `angle = "profile"` = side view. `top` = studs above the head to keep in frame (balloons), `pad` = extra arm room for a reaching or carrying pose.
- Close actors 5.4+ studs apart for clean singles, about 4 for a two-shot. Close-ups over 35% of shots are downgraded to medium. A head with its hat fills at most 40% of the frame (the camera pulls back); `react` beats push 52→60%, and scare / twist close-ups become react on their own.
- `dist` is a multiplier of the framing distance, not studs.
- Hand keyframes: `{{u, pos, look, fov}, ...}`. **Name the subject in the table** (`actor =`, `actors =` or `focus =`): it is then checked at start, middle and end (inside a wall, cut off, off centre, blocked) and a failing key falls back to the planner (`[KEYFAIL]`). Keys without a subject are never checked and fail `cam_gate.py` as `unchecked`. Identical start and end positions get a 7% push; **match-cut locks set `hold = true`** (or the second beat reads as a pull-back).
- Inserts: focus a hidden mark (Model + transparent `CanQuery=false` part, `FM_*`, unique across `workspace.Set`); never `at = Vector3` on a wall feature. A focus created on a line's first beat may not exist yet: add `at`, or create it a line earlier. Props with text persist (do not rebuild them each line).
- `CanQuery=false` alone does not guarantee the camera ignores a part: keep decoration out of the camera line; check a blocker with a client raycast.
- **Every `stage()` must call `K.noFidget(name)` after `K.place`** (place starts idle shrugs / head shakes every 1-2 s: read as overacting, user 2026-11-28). The client ACT layer is the only idle motion.
- Never change a `beats` table inside setup/run (server and camera load the Part separately). A `local function` must be declared before use.
- Keep state changes at least 0.2 s away from a cut. The Director sets `Staged` after setup so a line's first stale frames get marked.
- `K.sit` places the root; `K.hold` props need every part welded to the root; poses run on the client (invisible in Edit) and arm poses are skipped on actors framed close; moving by code = anchor the root and `PivotTo`, the next `K.place` frees it.
- Never lay a ground part at the baseplate's height (top 0.5): it flickers. Use 0.75 or higher.
- Static crowds: anchored, collision group that ignores Default (else walkers float), breathing via `K.clientCrowd`.


## K6. Rehearsal and review
- Full pass: `From = 0`, `Go = now + 2` in Play, then `qa_log.py` (see `projects/the-liar/`) on `qa/camlog.txt` and the log for errors.
- Stills in Play: `screen_capture` after setting `From` = line start, `Until` = From + 0.01, `Hold` = a time inside the beat, `Go = now + 0.8`, `Staged = nil`.
- `video_capture` segments of 30 s or less show motion, if the permission check allows it (it was denied on 2026-11-27: do not work around a denial).
- Look at **a frame 0.2 s after every line start**, one mid-shot frame per beat (`dry_sheet.py`; `final_sheets.py` does both on a video) and 4-6 frames across every walk (`strip.py`). Check §5 on them: push-in, level, face inside frame, no overlap, feet.
- **Before asking "ready" (user 2026-12-01):** transcribe the final narration (`qa_voice.py` and one full transcript) and fix unclear lines now; re-still every camera changed after the last stills.
- Camera log: every beat has a `CAMQA`/`CAMKEY` line (read `qa/camlog.txt`; `get_console_output` dumps all of it into the chat). **Run `python3 ../../studio/templates/cam_gate.py` first:** it lists the failing beats (unchecked, blocked, inside, cut-off, off-centre, static, head size, same angle 3x); take stills of those.
- `motion_qa.py` on captures trimmed to the story (`trim_motion.py`) is a report, not a gate.
- Stills from one live pass: `studio/templates/stills.py $(swift ../../studio/bin/winid.swift)` run in the project folder (captures Studio's window only, never the screen; one still per beat + contact sheets). Delete `roblox/go.txt` afterwards.
- **Targeted Opus reviewer** on those frames: first the **§5.0 checklist** item by item (yes/no at 0.0, 0.5, 1.5 s, with the reference first frames beside ours), then story clarity sound-off, twist, climax, ending and flagged beats. Fix, then re-check the changed shots.

## K7. Record
- **Ask first** (one "ready" covers the day's batch of up to 3 takes, WORKFLOW §7). Only after the user says ready: Studio in Play (restart Play before every take), then `READY=yes ./auto_take.sh final/take.mp4 <length + 6> 0` in the background. It waits for 60 s idle and deletes the take if the microphone is in use, the screen locks or Studio loses focus. Never open a take it did not call VALID.
- Pre-flight: login works (`GetProductInfo(376548738)`; if it fails, ask the user to save, log out and in, and reopen), not locked, auto-lock off, graphics quality 21, `record.sh VIEW` matches `[CAMVP]` x2 within 4 px (4096:1954:8:470 on 2026-12-06, exactly the viewport; extra rows below it show as a dark bar; the H.264 encoder fails above 4096 px wide), one still shows only Studio's viewport.
- **Delete `roblox/go.txt` before every Play restart** (a stale one starts the story at once and the take records the ending; 2026-11-30). Do not stop Play in the same step as the take command. Afterwards: no "403" in the output; copy `qa/camlog.txt` to `camlog_take1.txt`.

## K8. Assemble and check
- `assemble.py audio`, `score.py`, then `assemble.py video` (aligns on the white flash, freezes `[REPLAN]` frames, 1440x2560, x264 crf 15), `assemble_music.sh` (score -3 dB, sidechain threshold 0.1 ratio 2, `alimiter level=disabled`).
- On the finished video: `cut_sync.py` (median within +-0.05 s; if not, change the trim offset in `assemble.py`, 0.235 s on 2026-11-27), `flashes.py` plus frame grids (`strip.py`), contact sheets, `qa_take.py`, `motion_qa.py`, -14 LUFS on both versions, a transcript compared with the script.
- **v3 targets (not yet reached):** frozen frames under 5% and movement 5 or more (`motion_qa.py`; Most Coins 37% / 3.0). Cut rate: about 2 s (camera v5, WORKFLOW §5). Report a miss plainly; it is not by itself a reason for a retake.
- Bad frames: repair before asking for a retake (`repair.py` reads `repairs.json`: hold stray frames, or punch back from a later good frame). Off-centre subject: shift the crop from the full-width take (`studio/templates/reframe.py` + the `reframe.json` block in `projects/the-footprints/assemble.py`). Bright sets (snow): lower the assembly gamma (1.01).
- If the score has its own heartbeat, stop it where the sound-effects heartbeat starts.

- **Sync on timestamps, not frame numbers** (a 2026-12-09 take started with a 0.33 s gap), and look at the first and last frame of every cut for one-frame strays (`studio/templates/cutsheet.py`): `projects/keep-pushing/assemble.py`, `repairs.json`.

## K9. Sound
- `sfx_library/`: Sonniss GDC + Freesound CC0 (Pixabay only to fill gaps). Never BBC, Roblox audio or IndexTTS2.
- Ambience, spot effects, foley, stingers; every visible action gets a sound (report any missed). Voice on top.
- **Library state 2026-12-08:** Sonniss GDC 2026 (347 wav) is in `sfx_library/sonniss/GDC2026`, names and lengths in `sfx_library/sonniss/INDEX.txt` (licence v2.0: commercial, no credit, never share the sounds themselves, no AI training). Also 538 Kenney UI sounds, 15 generated, `studio/sfx/`; `freesound_cc0/` is empty. **Name exact files in each video's sound list** (see `projects/keep-pushing/sound_sample.py`); `lib_file`'s keyword match would now grab an arbitrary vendor file. Take one channel of Ambisonic/Quad/Surround files, do not downmix them.
- Music: an original synthesized score every time (`score.py`), keyed to `events.json`, silence before scares. **Sound from frame 1** (a hit or the rule's signature sound on the first word); no silent opening.


## K10. Licences and folders
- **yt-dlp video download** needs a JavaScript runtime since 2026-11 (YouTube "n challenge"): `brew install deno` (user approval needed; listing titles/views still works without it).
- Sonniss GDC (commercial, no credit), Freesound CC0, Kokoro (Apache-2.0), Chatterbox (MIT). **VoiceStudio / OmniVoice weights are CC-BY-NC (non-commercial; its registry says commercial output "unknown"): the user accepted the licence 2026-12-08, the monetisation risk is theirs and was flagged.** **Still unchecked:** Roblox's terms for using its visuals and catalog items in monetized videos.
- `projects/<slug>/` work files; `Finalized_videos/`; `roblox/` place, backups, `src/`; `studio/` voice, templates (the check scripts named above are in `studio/templates/`), `venv/`, `models/` and `sfx/` (do not delete); `sfx_library/`; `reference/`; `channel/`; `skill-repo/` (separate public repo, not part of this workflow).
