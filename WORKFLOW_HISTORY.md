# WORKFLOW HISTORY (not rules)
Full copy of WORKFLOW.md as it was on 2026-11-27, before the clean-up: old lessons, measurements and replaced rules.
**The only current rules are in WORKFLOW.md.** Read this only to look up why something was done.

---

# Candle Animations: video workflow (v2, Roblox), agreed 2026-11-20

Channel: **@CandleAnimations**. Animated horror Shorts with a twist, made in **Roblox Studio** (strictly following the **@GreenBroRants** format for every script, per user instruction 2026-11-23), **no burned-in captions** (user 2026-11-27: they add captions themselves; tick 4 withdrawn). **Reference channels: @GreenBroRants, @PotAnimations, @butterbloxe** (all three use classic blocky Roblox avatars, so we do too: see CLASSIC AVATARS).

**Length (user, 2026-11-22):** **under 2:00** (aim 1:45–1:55): about 38–42 lines, ~400 words. Set `LIMIT = 119.0` in timeline.py. (Was 2:15–2:55 on 2026-11-21.) "Count Your Shadows" was the last 90 s video.

## STEADY, ALIGNED CAMERA (user 2026-11-27, after I'm Fine: "the camera is unnecessarily shifting and camera angles are not aligned"). OVERRIDES every camera-motion and angle rule below (MUST-HAVES 1, 3c moves/angles, 3j moves/dutch, QA shot-mix and angle-variety targets).
1. **Still by default.** A shot holds. A move only when the story needs it: following a walker, one reveal, one slow push on a scare or the twist (about 1 shot in 5 at most). No handheld sway, no orbit, no snap zoom.
2. **Level and straight.** Eye level, no roll or dutch. Low or high only when the line is about looking up or down (an object, a looming figure).
3. **Aligned.** The subject sits centred, whole head and both people of a two-shot inside 9:16 with a margin. Keep the same side and similar framing through a conversation: no angle flipping between cuts.
4. **No settling after a cut.** The camera is in its final place on the first frame: plan it after the actors are placed; no glide or re-aim (IMPROVEMENTS Q0).
5. **Motion comes from the characters** (walks, gestures, faces), never from extra camera moves added to pass `motion_qa.py`: its frozen-frame limit is now a warning, not a gate.
6. **Check before filming:** a frame 0.2 s after every line start and one mid-shot; any tilted, off-centre or cropped subject is fixed first.
7. **Whole character in frame (user screenshots, `reference/feedback_2026-11-27_im-fine/`).** Head, both arms and both hands sit inside 9:16 with at least 8% margin, close shots included: step the camera back instead of cropping. This beats any face-size or close-up size rule. The subject is centred, not pushed to one side.
8. **No overlap.** No part of an actor goes into a table, chair, bed, door or wall: standing spot, during poses, and along walk paths. Arm poses need about 3.5 studs of clear space in front. Check it before filming with an overlap test on the limbs, and by eye.
9. **Feet move whenever the body moves.** Travel only with `K.walk` and a visible leg cycle; never slide or teleport a visible actor. Check 4-6 frames across every walk in the rehearsal.

## LOOK UPGRADE (user ticks 1-5, 2026-11-26, approved with The Carousel). OVERRIDES every older rule it conflicts with.
**Why:** "why do their videos look premium and ours cheap?" The gap is what is IN the frame (IMPROVEMENTS.md P1-P6).
1. **Shadows ON.** `Lighting.GlobalShadows = true` in every `K.look`; `CastShadow` on for actors and sets. Replaces MUST-HAVE 4 "shadows off", the Mailbox Flag declutter-for-shadows note and 3h's "off". Check one still per scene: no shadow blob over a face (a face fill light is allowed).
2. **Detailed sets + crowds.** Textured ground, asset-built props (Creator Store: delete every script, remove brand/company names), dozens of people in wides, several areas, a cold-open wide with a crowd. Replaces "plain ground", `SET_KEEP` declutter and "6 extras". Still: the centre line from camera to the speaking actor stays clear, and every close shot keeps a readable face.
3. **Evening / night + lamps.** Dusk and night are allowed for as long as the story needs. Every light has a visible source (lamp, bulb, window, lantern). Replaces daytime-only and "no extra lights". Targets: night average brightness 55-85, dusk 75-100, faces always readable (face fill that does not drop to 0 at night), bloom threshold >= 2.0 (lamps may glow, skin and white clothes may not). No theme jump inside a scene.
4. ~~One-word captions~~ WITHDRAWN (user 2026-11-27: "don't add captions, I will add them myself"). Deliver both videos with NO burned-in text; `assemble.py` has `CAPTIONS = False`.
5. **More credits per video** are OK for new asset-built sets (still one fresh chat per video, Sonnet main + Opus reviewer).

## MUST-HAVES for every Short (user 2026-11-23: "good animation, light theme, visible characters"). These override older sections.
**Why:** measured 3 GreenBroRants Shorts vs ours. Same cut rate (his 1.4-1.6 s/shot, ours 1.3), but **his picture is never still (0-1% frozen frames, in-shot motion 4.5-6.1); ours was frozen 29-36% of the time (motion 2.5)**. Our characters stood posed facing the lens, got teleported (Ready or Not: 7 walks in 78 shots) and slid when they walked; medium/full cameras stood still. His camera follows the kids walking in from behind, then tilts up to reveal the sign.
**Shorts only:** deliver 9:16 only (see §6).

1. **Every shot moves (animation).**
   - **Camera:** the kit default is now medium = `push_in`, full = `orbit` (Framer.lua). Dialogue lines and OTS shots no longer default to static (2026-11-23: DirectorCam forced every quoted line to `static`, the main source of frozen frames). Never set `move = "static"`/`"hold"`, except the one held beat right before a scare.
   - **Characters move in at least 2 of every 3 shots:** a walk, a run, a turn or an action from `K.ANIM` (36 emotes: point2, beckon, cower, shrug, sneaky, tantrum...). At most 1 shot in 5 is idle.
   - **Walk, don't teleport:** inside a scene, characters `K.walk` to their next spot during the line. `K.place` only for a scene's first beat and for offstage. Walk speed 7-9, run 12-16 (`K.walk` now matches the leg animation to the speed via `K.STRIDE`, so feet don't slide).
   - **Film the action, not a pose:** each scene gets at least one FOLLOW shot (`move = "track"`, behind or 3/4 side of the walkers) and one REVEAL (the shot after a look/point shows what they see: `move = "tilt_up"` onto the sign, house, thing; added 2026-11-23). Walking beats don't need the faces to the lens.
   - **First thing in the next build:** check one walk in Play. If the feet still slide, tune the two `K.STRIDE` numbers in Kit.lua (they are estimates).
   - **2026-11-23 walk check:** Sam, Juno, Mia and Extra had EVERY limb anchored in the place (cause unknown), so `K.walk` did nothing for them and only `K.place` moved them: that is why Ready or Not "teleported". Freed in the place, and `K.place` now unanchors the whole body. Sam then walked at 8 studs/s with a full leg cycle; foot slide not yet judged in a real take.
   - **QA gate:** `studio/venv/bin/python studio/templates/motion_qa.py <dry segments or take>` must PASS: frozen frames <= 8%, in-shot motion >= 3.5. It lists the longest frozen stretches: give those beats a walk, action or camera move, then re-check. Ready or Not FAILS it (29% frozen); GreenBroRants passes (1%).
2. **Light theme.**
   - **The whole video is daytime:** `K.look("day")` (or `"golden"`). Write scripts that happen in daylight: the scare comes from staging, faces, sound and the twist, not darkness.
   - **No dusk/night** unless the user asks for it. If a script truly needs it, at most ONE short beat, with brightness still >= 100.
   - **Targets:** average brightness 100-118, <= 5% dark frames, bloom threshold >= 2.6, no glowing skin or white clothes (check one still).
3. **Visible characters.**
   - **Faces readable on a phone:** sun behind or beside the camera (never a backlit silhouette), the camera fill light on, close/medium framing for every line a character speaks.
   - **In the open:** stage on backlot spots (`Spots.lua`), never behind poles, fences, bushes or furniture. Saturated, distinct outfit colours, never dark clothes on a dark background.
   - **Wides:** at most 1 in 6 shots, and the characters are still clearly visible in it (not specks).
   - **Every person shot plays an action and a face** (`K.face`: a bold drawn face decal on the classic cast) that matches the words; the scare and twist get the biggest face.
4. **No shadows, plain ground (user suggestion 2026-11-23: "remove shadows from every character, tree or others, use simple plain ground for visible characters, focus on the story and sync it with the perfect visuals").** This OVERRIDES the "hard sun shadows" lines (3h item 4, 3i `K.look`) and the "dense dressing" line (3h 4b).
   - **Shadows off everywhere:** `Lighting.GlobalShadows = false` in every `K.look` + `CastShadow = false` on every BasePart of actors, trees, props and sets (one pass in the set-up of each line; `Kit.lua:120` `K.actor` already has a CastShadow switch). No dark blobs under characters, no tree shadows across faces.
   - **Plain ground under every visible character:** a flat, clean, evenly lit ground (one solid or lightly textured colour) in the shot area, no clutter, shadows or patterns at the feet. Contrast: ground colour differs from clothes and skin so feet and legs read without a shadow.
   - **Story first:** dress only what the story needs (the sign, the clock, the button, the prop in the spoken word); every shot shows the thing the words say, in sync with the line. Fewer background objects, never behind or on top of the characters.
   - **Check:** one still per scene: no shadow on faces or ground, ground plain, characters not floating (feet clearly on the ground).
5. **Review:** the Opus reviewer checks these four must-haves first (motion, light, visible characters), using `motion_qa.py` output + `sheet_sme.py --beats` frames.

## CLASSIC AVATARS (user decision 2026-11-24: "switch to classic avatars from the next script"). OVERRIDES the AI CAST section below for CAST LOOK ONLY.
**Why:** all 3 reference channels (@GreenBroRants, @PotAnimations, @butterbloxe) use plain blocky Roblox avatars with bold drawn faces, none uses an AI cast. The first AI-cast Short (Roll Call) had 4 views, but it was private/unlisted at first, so the cast is not proven to be the cause.
- **Cast:** classic R15 blocky avatars: textured Shirt/Pants, hats and hair accessories, a classic head with a bold drawn face (`cast_regulars.lua`, `K.classicHead`, `K.face` decal presets). Do NOT call `generate_avatar`. Recurring regulars (Sam, Juno, Leo, Mom...) stay the same every video, each with a clearly different outfit and hair.
- **Keep from the AI CAST + ACTING KIT:** Stage_v1.rbxl, the acting poses and `K.ANIM` emotes, line timing, DirectorCam, benchmark and motion gate. **First thing after "approved" (Step 0 for the classic switch):** port the classic-cast code (`cast_regulars.lua`, `K.classicHead`, drawn face presets) into Stage_v1, check the mouth: `Lips.lua` clip lip-sync drives FaceControls (AI heads), so on classic heads use the old jaw flap / mouth-decal swap and verify it in one 10 s take. Test one still per actor (outfit contrast, face readable) before building the video.
- **Titles (@butterbloxe style):** `The <Noun> <one emoji>`, 2-3 words, or a short rule teaser under 40 characters ("Keep your light on… 💡"). No hashtags in the title. In the 3 premises, give each one its title.
- **Publishing (we lost a day to this on 2026-11-24):** tell the user in the end report to set the video to **Public** in Studio and check Content > Visibility reads Public (4 videos sat Unlisted with 0 views). Post at most 1-2 per day.
- **Sam (HERO, user 2026-11-24: "teal hoodie is not good"):** bright YELLOW classic shirt with a smiley (catalog 5227483717 "Yellow Noob Shirt") + the orange aviator beanie + navy jeans, so he is the one bright warm character in every scene. Never teal.
- **Putting a catalog shirt on a classic rig:** `ShirtTemplate` needs the Shirt's TEXTURE id, not the catalog id: `InsertService:LoadAsset(catalogId)`, find the `Shirt`, copy its `ShirtTemplate` (about catalogId - 24). Setting the catalog id directly shows a black tank top. Layered-clothing items (jackets, letterman) also show as the black tank: pick items from the `ClassicShirts` search (`catalog.roblox.com/v1/search/items?category=Clothing&subcategory=ClassicShirts&keyword=...`, then `economy.roblox.com/v2/assets/<id>/details` AssetTypeId 11 = classic shirt).
- **Already built with the AI cast (Roll Call, Locker Thirteen, Fourth Bell):** do not rebuild; they are the comparison data.

## AI CAST + ACTING KIT (user approved 2026-11-24: "use this AI cast and the kit changes in the next video"). **CAST LOOK, FACES AND `generate_avatar` ARE SUPERSEDED BY CLASSIC AVATARS (above) from the next script.** Still valid here: Stage_v1 place, sets, animation, camera, light, rights. Used by Roll Call, Locker Thirteen and Fourth Bell only.
**Why:** the user's verdicts on the old cast:
- "the chest is too wide";
- "zero dressing sense";
- "we don't need CandleTown any more, we just need to show a story and the best casting animations".

AI actors with moving 3D faces, real lip sync and generated acting clips beat flat-shirt blocky actors with sticker faces. Test clips are in `roblox/looktest/2026-11-24_ai_cast/`, and the API facts in `ROBLOX_DOCS_NOTES.md`.

- **Place: `roblox/Stage_v1.rbxl`.**
  - The town is moved to `ServerStorage.OldTown` and the old cast to `ServerStorage.OldCast`. Every kit script is kept.
  - To open it from the shell: `/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio -task EditFile -localPlaceFile <absolute path>` (`open -a` does not load it).
  - Back it up before each build.
- **Sets:** each story gets a small, sparse set on plain ground (MUST-HAVE 4), built per video in a `roblox/src/set_*.lua`. The backlot spots (3i) belonged to the old town.
- **Cast (OLD, 3 videos only; new videos use classic avatars):** in `workspace.Cast`, all AI-generated with dynamic heads (FaceControls).

  | Actor | Look | Pack |
  |---|---|---|
  | **Sam** (HERO) | red/white letterman with an "S", light baggy jeans, white sneakers. The "S" is a welded `S_Patch` part with SurfaceGui text over the AI's "A"; the AI can't draw letters, so never regenerate Sam for it | `cartoony` |
  | **Leo** | denim jacket over a white hoodie, khakis | `stylish` |
  | **Juno** | braids, mustard sweater, light jeans | `bubbly` |
  | **Mom** | lavender cardigan, white blouse, dark jeans. Regenerated 2026-11-24; the blocky v1 is in `ServerStorage.AltCast` | `rthro` |
  | **PaleMan** | the villain: grey suit, wide grin | `elder` |

  - **New characters:** create them only when the story needs them.
    - **[NOT FOR NEW VIDEOS: classic avatars only]** **Call:** `generate_avatar(textPrompt, pipelineName="npc", dynamicHead=true)`. It takes about 6 min each, so start them in the background the moment the script is approved.
    - **Timeouts:** the MCP call often says "Request timeout" but the model still arrives. Check `workspace` before you retry.
    - **Moderation:** no brand or trademark names in prompts.
  - **Prep every new actor** with `roblox/src/cast_ai.lua`: `prep(model, name, pack, scale, pos, faceTo)`. It fixes the pivot, faces +Z, scales and parents to Cast.
    - Kids use scale about 0.8; the AI adult is 6 studs.
    - **Never rewrite an AI rig's RigAttachments:** its A-pose rest is correct, and catalog idles and emotes play fine.
  - **Outfit rule:** one signature colour per character, light or neutral pants, no black bottoms, no neon. Two characters never share a colour in a scene.
  - **Legacy:** `cast_regulars.lua` and classic drawn faces were the old system; **RESTORED 2026-11-24 (evening): they are the standard again, see CLASSIC AVATARS.**
- **Faces:** `K.face(name, preset, fade)` drives the FaceControls of AI heads (presets in `K.FACES`; scared and worried were strengthened 2026-11-24).
  - It runs on the client via attributes.
  - Every person shot changes the face with the line; the scare and twist get `scared` (big).
- **Lip sync:**
  - **Make the data:** `python3 studio/lips.py <clip> <audio> [start end]` writes `roblox/src/Lips.lua`. Push it to `ReplicatedStorage.Lips`.
  - **Play it:** call `K.talk(name, seconds, clip)` at the line start.
  - Without a clip, the jaw flaps as before.
  - Use one clip per spoken line, cut from the narration with timings.json.
- **Animation:**
  - **Walk and idle:** each actor's `Pack` attribute gives its walk and idle (`K.PACKS`).
  - **Acting and emotes:** these play at Action priority, so they win over the pack.
  - **Fidget:** `K.place` no longer fidgets pack actors (the random emotes wrecked their poses).
  - **Story beats the emotes can't do:** use `generate_animation(textPrompt, instance_path="Workspace.Cast.<Name>")`. It works now (seconds per clip).
    - Generate on the untouched rig, then put the returned id in the part file: `K.ANIM.stumble = 72227659792559` ("scared kid flinches and stumbles back").
- **Head turns:** use `K.pose(name, "lookback")` plus `EyesLook*`. IKControl is untested on these R15+ rigs, so don't use it in a take.
- **Camera:** DirectorCam now sets `cam.Focus` every frame, as the docs require.
- **Light:** the docs' claim that "OutdoorAmbient is ignored with shadows off" is FALSE in our place (A/B tested). Keep both `amb` and `out` in `K.LOOKS`.
- **Rights:** the Roblox docs say nothing about using AI-generated or catalog assets in monetized videos. The user is to check the Terms of Use.

## Credit budget (user, 2026-11-22: "this flow takes too much Claude credits")
Finders Keepers cost ~430K tokens for the Opus review alone and ~400K for 3 part writers, plus a very long main chat. Keep quality, cut cost:
1. **One fresh chat per video.** The user says "let's start work" in a NEW session; never build a second video in a long chat (every turn re-sends the whole history).
2. **Models (user, 2026-11-22): everything runs on Sonnet 5.5 EXCEPT the reviewer, which is Opus.** The main session defaults to Sonnet 5.5 (`youtube/.claude/settings.local.json` → `"model": "claude-sonnet-5-5"`); part writers use `model: "sonnet"`; the reviewer uses `model: "opus"`.
   **Targeted review:** the Opus reviewer looks only at the beats the automatic QA flags (`occ`/`seen` X, `safe916=0`, `[BLOCKER]`), plus the hook (1.x) and the twist lines: about 15 beats, not all 126.
3. **Reuse existing sets first.** Birch Street, Sam's house, the school yard (gate, trunk, swings, lunch tables), the classroom, the park, the bus stop. Write stories that fit them; build a new set only when the story truly needs it.
4. **Lean part writing.** One Sonnet writer for all lines, or 3 writers with a SHORT brief (story + world coordinates + the K API names; point to studio/templates/BRIEF.md for camera details instead of copying it).
5. **Few images.** Sheets only with `--beats` for flagged beats, at small size; no full 126-beat sheets unless the QA is bad. Prefer the text camlog + `qa_take.py` over looking at frames.
6. **One dry run.** The camera fixes are done (§3f); one dry-run pass plus short spot checks of the fixed beats, then the real take.
7. **Don't escalate the main session.** It stays on Sonnet 5.5 for script, voice, timeline, Studio build, recording and assembly; only the reviewer sub-agent is Opus.
8. **Batch scripts.** Offer to approve 2–3 scripts at once and build them back to back in one fresh session.
- Read files with grep/sed ranges, not whole files; keep tool output short (tail/grep), no transcripts or full logs in the chat.

## Trigger
The user opens a new chat and says "let's start work" (or "next video" / "script").

1. **Check what exists:** read `Finalized_videos/` and the memory notes. Don't repeat a premise we've already made.
2. **Check the reference channels' latest uploads** (yt-dlp, last ~10 titles each) so the idea doesn't overlap theirs. Stories are always original.
3. **Reply with 3 one-line premises,** then the **full script** for the one you recommend:
   - under 2:00 total (about 38–42 lines);
   - **HOOK RULE (user data, 2026-11-21):** "Keep your light on" kept only 56% of viewers and they watched ~28 s on average.
     - **HOOK v2 (2026-11-25, from the transcripts of GBR Missing Poster 4.1M, Hartwell 4.5M, Mall 3.6M, Neighbors Grass 3.5M, Partying 1.8M):** line 1 is a **strange fact or event that already happened** with a **number** and **physical danger**, ideally first person ("I found my own face on a missing poster. The date on it is next Tuesday."). The RULE comes in lines 2-3, not line 1: a line 1 that starts "In our town, never…" is the PotAnimations style and scored weaker. Leave one open question by line 3.
     - **Line 1** = the DANGER or oddity in one sentence, never just the setting and never a bare rule.
     - **Run `python3 studio/templates/script_lint.py projects/<slug>/script_draft.txt` on EVERY draft BEFORE showing it; fix every FAIL.** Save the draft there.
     - **Beat 1.1** = the strongest, scariest image of the video (a cold open), not a calm wide shot.
     - **Target:** ≥ 65–70% "stayed to watch".
   - **GreenBroRants script format (user 2026-11-23):** written for rapid ~1.2 s visual beat cuts ("show what the words say"—tangible signs, clocks, props, numbers), bold face/emote cues planned per line, tight conversational pacing, sharp escalation, twist ending, and a circular callback;
   - a **cast list** of classic blocky Roblox avatars: name, role, hair/hat, outfit (one signature colour each), skin tone, face style, voice. Reuse the regulars (Sam, Juno, Leo, Mom...) when the story fits;
   - **sets** and the **twist**.
4. **Wait for "approved".** That is the **only** approval. After it: no previews, no samples, no questions. Raise a concern only if something is truly blocked (e.g. Studio is closed).

## Improvement loop (user 2026-11-23, mandatory): see IMPROVEMENTS.md
- **Step 0 after approval:** build the TOP backlog item of IMPROVEMENTS.md into the kit and test it in Play, then build the video with it.
- **Last step after delivery:** `studio/venv/bin/python studio/templates/benchmark.py projects/<slug> "<Title>"`, write the log entry + re-rank the backlog in IMPROVEMENTS.md, report the scoreboard line to the user.
- **Music versions:** `full_video*_with_music.mp4` = the voice mix + `final/score.wav` at -10 dB, side-chain ducked under the voice (ffmpeg `sidechaincompress` threshold 0.02 ratio 4, `alimiter` 0.89); assemble.py does not do it.

## After approval: build without asking
Project folder: `projects/<slug>/`. Start from `studio/templates/` (timeline.py, assemble.py, BRIEF.md).
The audio template's `make_sfx` still writes the old synthesized sounds to `studio/sfx/`; switch it to pick files from `sfx_library/` on the first build.

### 1. Voice
- `studio/voice.py` (Chatterbox, licence OK) on `script.txt`, then Whisper word timings, then `timeline.py` → `events.json`.
- **Pace (user 2026-11-22: "pauses too long, talk a little faster like the reference channels"):** ~4.5 words/s, ~0.15 s between lines.
  - `voice.py` trims Chatterbox's silence around every line and speeds it up 1.25× with `rubberband` (formant kept; `atempo` warbled). That is the default: **don't put `"pace"` in voices.json** (old projects have 1.18, don't copy it).
  - `timeline.py`: LEAD 0.08, GAP 0.06, MIN_SHOT 1.0 (template). `EXTRA` silence only for on-screen beats the voice doesn't cover (scare, knock): ≤ 0.3 s, about 6 per video.
- **Emotion per line:** calm ≈ 0.4 exaggeration, scared/shouting ≥ 0.9, whispers quiet and breathy.
- **One voice per character**, cast from `~/Desktop/Channel Voice/auditions/`.
- **Polish chain:** highpass 80 Hz, gentle EQ warmth, de-ess, compressor, light room.

### 2. Roblox build (Studio MCP `Roblox_Studio`)
- **Studio:** `list_roblox_studios` must show the saved kit place. If Studio is closed, ask the user to open it; that's the one allowed blocker.
- **Sets:** Creator Store `search_asset` + `insert_asset`, free models only. **Destroy every script inside each inserted model** (LuaSourceContainer). Real trees, houses, props. Night, fog or day lighting via Lighting/Atmosphere/Bloom/ColorCorrection.
- **Cast:** **[RESTORED 2026-11-24 evening: see CLASSIC AVATARS]**
  - Built with `Players:CreateHumanoidModelFromDescription` (R15), wearing **Roblox-made catalog items**. Verify each id with `MarketplaceService:GetProductInfo`.
  - Every character has distinct hair, outfit and skin tone.
  - Classic textured Shirt/Pants + 3D accessories; no puffy layered jackets; never strip textures to recolour (3h).
  - Put the hair inside `SetAccessories(..., true)`, or it is dropped.
  - Reuse the recurring hero from the kit.
- **Settings for recording:** `Players.CharacterAutoLoads=false`, `workspace.StreamingEnabled=false`, **all Roblox audio off**. Roblox audio is only licensed for use inside Roblox.
- **Cutscene:**
  - A Server Script plus a camera LocalScript, written with `multi_edit`, all keyed to the workspace attribute `Go` (server time) + `events.json`.
  - The LocalScript hides CoreGui, the topbar, chat and the mouse icon.
  - **Camera:** automatic, CAMERA v2 (section 3c).
  - **Acting:** an action from `K.ACT` + a bold face decal on EVERY character beat, never just idle (3h).
- **Check stills** with `screen_capture` before recording: framing, nothing blocking the camera, faces visible.

### 3. Parts and agents
- **Sonnet part writer(s):** one writer for all lines, or 3 in parallel with a short brief (see "Credit budget"). Each writes its part's **Luau cutscene + set-dressing plan** as files in `projects/<slug>/partN/` and does **not** touch Studio. There is only one Studio, and parallel edits would clash.
- **The main session** applies each part in Studio, records it, and makes contact sheets.
- **A targeted Opus reviewer** (`model: "opus"`, see "Credit budget") checks start/mid/end frames (`sheet_sme.py --beats`) of the QA-flagged beats + the hook + the twist: sync, twist, continuity, characters and visual detail before the final mux. It also notes **angle variety** (not one angle for long stretches, dutch only on the twist) and **motion** (moves that read, no whips or drift into poles). Fix whatever it finds.

### 3b. GreenBroRants craft (built 2026-11-21, used in projects/count-your-shadows-2)
- **Beats:** `studio/templates/make_timeline_lua.py` cuts every line into ~1.2 s beats on phrases, then writes Timeline.lua (T.beats) + beats.json.
  - Part specs use `beats = { camera per beat }`.
  - Cameras are PRESETS in DirectorCam: `{frame="close"|"medium"|"full"|"wide"|"extreme"|"insert", actor=..., angle, height, push, polaroid}`, so the subject is always centred and facing the lens.
- **Props:** `K.sign` (readable boards), `K.prop` (ServerStorage.Props), `K.towerNames`, `K.darken`, polaroid beats.
- **Voice pacing:** see §1 (default ~4.5 words/s; no `pace` in voices.json).
- **Script:** 550–600 words, 50–56 lines (2:30–2:50).
- **Roblox code is versioned in `roblox/src/`.** `roblox/bridge.py` (127.0.0.1:8765) lets Studio pull/push files: `execute_luau` + HttpService GetAsync/PostAsync. Start it before a build.

### FACE ROOM (user 2026-11-27: "camera is too close to face"). OVERRIDES every close-up size below (3c close ~28% / extreme ~46%, 3j "face-filling").
- A head never fills more than **28% of the frame height** (about 20% visible face under a hat): the whole hat, the shoulders and chest stay in the picture. A close-up is chest-up, never face-filling.
- Enforced in `DirectorCam.client.lua` (`MAX_HEAD`) for automatic AND hand-placed shots; write keyframes with the same room (about 8 studs from the head at fov 30).
- **Fixed 2026-11-27 (The Calendar):** the guard only widened the lens and ignored hats, so close-ups still filled 40-45%. It now measures chin to the top of the highest hat/hair (Accessory handles, or parts named `Hair`/`Bun`) and DOLLIES the camera back (widening the lens only where a wall stops it). Measure on the dry sheet: head with hat <= ~120 px of a 426 px tile. `[CAMQA] fov` is the planned lens, not the final one.
- **Static crowd extras with a Humanoid turn solid in Play** (the Humanoid resets CanCollide): they lifted walking actors ~4 studs and lit false "floating" shots. Put crowd parts in a collision group that does not collide with Default (CAL.lua `CALCrowd`); check every set's crowd before filming.

### NO BLANK FACES (user 2026-11-27: a face was blank for about a second, then appeared)
- `DirectorCam` keeps every drawn face as tiny 3D tiles riding the camera in the left margin of the landscape viewport (outside the 9:16 strip), so each face is already on the graphics card before an actor switches to it. Custom face ids join automatically. After a take, check the first second of every face change.

### 3c. CAMERA v2: the automatic camera (default since 2026-11-21; tested on Never Wave Back: 121 shots, 0 QA fails)
Code: `roblox/src/Framer.lua` (shot maths) + `roblox/src/DirectorCam.client.lua` (driver). Parts never place the camera by hand.
- **Vertical first:** every shot is composed for the 9:16 strip (computed from the recording resolution, 4% margin) (SHORTS ONLY since 2026-11-23: the 16:9 crop no longer matters).
  - **(2026-11-23, user: match GreenBroRants)** `close` = chest-up, face ~28% (QA max 0.40). `extreme` = the face fills the frame, ~46% (QA max 0.60; hat may be cropped, only the head must fit 9:16). Scares and the twist turn a single person's `close` into `extreme` automatically. Medium/full/wide: face ≤ 16% as before.
  - Walkers and groups of 3+ get full-body shots.
  - Headroom above the hair; never underground; never closer than ~2 studs to a face. Characters stay ≥ 3.8 studs apart (K.place).
- **Distance from size:** `dist = (subjectHeight / targetFraction) / (2·tan(vFOV/2))`. FOV 50–70; 35–45 only for compression shots.

  | size | subject fraction | FOV | camera height | default move |
  |---|---|---|---|---|
  | close | 0.72 | 55 | eyes | push_in |
  | medium | 0.57 | 58 | eyes − 0.3 | push_in (was static) |
  | full | 0.44 | 60 | eyes − 0.6 | orbit (was static) |
  | wide | 0.23 | 65 | eyes + 2.5 | pull_out |
  | insert | 0.55 of the object, text readable | 50 | object | push_in |
- **Angles:** eye_level, three_quarter (38°, dialogue default), low (waist height: threats, the grumpy adult, hero moments), high (the hero scared or small), ots (listener's shoulder soft at the edge; only when the two face each other 2.5–9 studs apart), dutch (7° roll; twist/panic only, max 3 per video).
  - Chosen automatically from the beat type (hook, dialogue, clue, plan, scare, twist, ending), worked out from the line/sounds or set with `beat = "twist"` on a line.
  - 180° rule per scene. Never the same angle + size more than 3 shots in a row.
  - **A numeric `angle = 20` in a beat is kept EXACTLY** (scenes use it to dodge poles); a preset only adds height/roll.
- **Motion:** the camera is a pure function of the recording clock (BindToRenderStep, Camera priority + 1, Scriptable).
  - **Cuts:** instant cuts between beats; moves are eased (sine).
  - **Moves:** static (1.5% drift), push_in (4–8%), pull_out, track (exponential follow), orbit (≤ 15°), snap_zoom (3–4 frames on the scare sound).
  - It holds still before a scare. Speed is capped at 6 studs/s relative to the subject; a capped move is logged.
- **Occlusion:** the camera checks head, torso and shoulders from both directions at 5 points along the move, with walkers predicted ahead. Glass and invisible parts don't count.
  - If blocked, it rotates in 15° steps, then shortens the move, then changes size. The angle is locked for the whole shot.
  - People acting inside an insert or a crowd shot are content, not a block.
- **Scene format (optional beat fields, old files still work):** `angle` (preset name or number), `move`, `move_strength`, `focus`, plus a line-level `beat`. Use them sparingly; the defaults are good. See `studio/templates/BRIEF.md`.
- **QA (automatic):**
  - DirectorCam writes one `[CAMQA]` line per shot to `projects/<slug>/qa/camlog.txt` through the bridge: angle, move, FOV, distance, subject fraction, face, `safe916`, `ok169`, planned `occ` (5 points), `seen` from the real camera (start/mid/end) and peak speed. `[BLOCKER]` lines name what blocked a shot.
  - `python3 studio/templates/qa_take.py <take> qa/camlog.txt` FAILS on:
    - outside the 9:16 safe area;
    - face > 16%;
    - angle+size repeated more than 3 times;
    - speed over the cap;
    - any occluded frame.
  - Most fails are STAGING. Fix them in the Part file (move the actor off a pole, tree or porch, or give the beat a numeric yaw), not in the camera.
  - **Dry run before the real take:** Studio's built-in `video_capture` needs no idle Mac.
    - Record segments with workspace `From` = 0, 25, 50, … (≈30 s each).
    - Then run `python3 studio/templates/sheet_sme.py s0.mp4@0,s25.mp4@25,… qa/sme` to get start/mid/end frames for every beat.
    - It crops the top ~10%, so headroom looks tighter than in the real take.
- **Looks:** `K.look("day"|"golden"|"sunset"|"dusk"|"night")` are bright presets; parts set `look =` per line. Default day/golden. Brightness must be ≥ 92 with ≤ 10% dark frames.

### 3f. Lessons from "Finders Keepers" (2026-11-22)
- **Inserts:** the camera now honours a `from` that points clearly UP (Y > 0.25 × horizontal): it looks DOWN at that tilt (lids, the inside of a box, things on the ground or in a hand). A label's real text face (SurfaceGui.Face) is the insert's front, not the part's LookVector.
- **A fixed `at = Vector3` insert never gets closer than ~7.5 studs** (span is forced to ≥ 7 when no text part is there). For small objects pin them: `at = {actor = "Sam", off = Vector3}` (world-space offset; an FX prop's name works as the actor).
- **Part modules are required separately by the server and the camera client:** never change a `beats` table inside setup/run; it never reaches the camera.
- **At a cut the camera re-plans if the actor moved > 3 studs OR turned > ~45°** in the first 0.6 s, and drops the stale 180-degree side (lines filmed from behind in the first dry run).
- **Offstage actors now park UNDER the baseplate** (y −40, anchored): never visible in wides.
- **Decorative props the camera must see into** (the trunk and its contents): set `CanQuery = false` so they never count as blockers.
- **Interior rooms:** a preset insert can end inside a wall (white frame); use a short hand-made keyframe beat for that one shot.
- **Studio `video_capture` stops at 30 s:** dry-run segments are ≤ 29 s (From = 0, 25, 50, 75, 100, then the twist part in ~29 s pieces).
- **K.sit / K.swing** (swings, benches, classroom chairs); a later K.place stands the actor up and stops the swing.

### 3g. Lessons from "Come In Anytime" (2026-11-22)
- **`CanQuery = false` does NOT hide a part from the camera's occlusion rays** (a raycast still hit a CanQuery=false ceiling). Make the obstruction transparent (>= 0.6) or move/delete it. Check a blocker with an `execute_luau` raycast in the Client DataModel during Play, not from the `[BLOCKER]` log (it prints the LAST candidate tried, often stale).
- **Interior sets (kitchen): NO ceiling.** The camera's "stay above ground" ray and its fallback lifted every kitchen shot above the roof (top-down hair shots, blank white frames). Light the room with its own lamps + `K.interior()` (call it in the setup of indoor lines: lower exposure, no haze, bloom off). Keep furniture low/away from the lens line; a 24x22 room fits close/medium shots only.
- **Wide two-shots need ~25 studs**: not in a small room (the camera ends outside the wall). Use close/medium cuts between the two people.
- **A first-beat `focus` object created in setup may not have replicated at t=0:** also give `at = Vector3` as a fallback.
- **`K.place` ray starts 6 studs above the spot** (was 20): under a roof overhang a higher start stood the actor ON the roof.
- **Dry-run segments that start mid-shot log fake `vpeak` spikes** (47, 155...): judge speed only from the real take.
- **Porch/roof geometry swallows close inserts**: hang the bell on a free-standing post (Set.SamBellPost). Round props (bells, wheel) can read "outside 9:16 safe" in QA although they look right.
- **Real take as the first full check saved time:** after one dry pass, do the real take and review it with `sheet_sme.py --beats` on QA-flagged + hook + twist + ending beats; retake once for the fixes (2 takes total, ~25 min of Mac time).

### 3h. VISUAL QUALITY UPGRADE (user 2026-11-22: "our characters and visuals are not as good as GreenBroRants")
Compared frame by frame: 2 latest GreenBroRants Shorts vs "Come In Anytime". Each gap below is now a RULE.
**The kit work below is done ONCE, in the backlot session (§3i)**, and then it is the kit default:
1. **Acting library (`K.ACT`).** Make ~20 R15 actions with `generate_animation` and save their ids in Kit.lua:
   - point, hold an item up, hands on head, cower, kneel, knock, eat, run scared, shrug, cross arms;
   - look around, jump back, peek, hug, drag, carry, push, sit and talk, beckon, shush.
   - We only had 8 old stock gestures, used 19 times in 124 shots.
   - **RULE:** no character beat is just `idle`. Every close/medium/full shot of a person plays an action or gesture that matches the words.
2. **Bold faces (`K.face` now swaps a drawn decal face per preset; old calls keep working).** **[RESTORED 2026-11-24 evening: see CLASSIC AVATARS]** Dynamic-head FaceControls changes are too subtle to read on a phone; the references use bold drawn faces, so we do again.
   - Pick ~10 face decals (scared, shocked "O", grimace, smirk, crying, angry, happy, suspicious, sleepy, blank stare) and swap the face per beat.
   - Verify each id with GetProductInfo.
   - **RULE:** a character's face changes with the line, and the scare and twist get the biggest face.
3. **Clothes.** **[RESTORED 2026-11-24 evening: see CLASSIC AVATARS]**
   - Use classic textured Shirt/Pants (knit, denim, print) + 3D hats and accessories. **No puffy layered jackets:** they clip and show a white torso gap.
   - **Never strip a texture to recolour** (cast `recolor()` set TextureID = "", so Leo's shirt looked like plastic). Pick an item already in the right colour instead.
   - Shoes/white parts must not glow: bloom threshold ≥ 2.6 in every look, and check the whites in a still.
   - Sam keeps the orange beanie (brand). Every character gets a distinct silhouette (hat/hair) + a saturated outfit colour.
4. **Light.**
   - Default `day` = bright sun with hard shadows (ShadowSoftness ≤ 0.1) and a real cloud sky. Use no blue cast and no dark vignette on day shots.
   - `night`/`dusk`: see MUST-HAVES 2 (daytime only; at most one short beat if the user asks). Target brightness 100–118, ≤ 8% dark frames.
4b. **Sets.**
   - Realistic materials (Grass, Concrete, WoodPlanks, Brick, Cobblestone) and Terrain grass with `Decoration = true`. Dense dressing in every frame: fences, flowers, trees, power lines, cars, signs, bins, lamps.
   - Interiors get furniture, shelves, wall art, a window with daylight and a readable sign/menu. No empty boxes.
   - Props must look like the real thing: a bell has a mesh/shape, not a plain sphere.
   - **Creator Store free models** are the fastest way to get this density (as §2 already says): insert them, then destroy every script inside.
5. **Camera variety.**
   - Per scene, at least one insert from an unusual angle: low against the sky, overhead, POV, through an object.
   - Not more than 3 frontal "standing against a wall" shots in a row.
6. **QA must catch what the viewer sees** (extend `qa_take.py`):
   - FAIL a shot whose subject's head leaves the frame (the chest-only shot at ~0:28 passed);
   - FAIL a shot whose first 0.5 s is darker than luma 40 (line 21's dark opening passed).

**Review:** the Opus reviewer also checks acting, faces, clothes and set density against these rules, not only framing.

### 3j. GreenBroRants shot grammar (measured 2026-11-23 on The Mall Keeps One, Opposite Day, Neighbors Grass)
- **Cuts:** 96-119 shots per ~2:20 video, 1.15-1.5 s each (ours already match).
- **Shots are much tighter than ours:** most person shots are chest-up or face-filling (face 25-50% of frame height). Ours are head-to-knees with the face capped at 16%. (Cap left as is pending the user's call, see 3e.)
- **Angles:** many low wide-lens shots (camera near knee height, the character looming); top-down overheads (lawn, map of the street); tilted/dutch framing several times per video, not only on the twist; characters often off-centre or cropped.
- **About a quarter to a third of shots are inserts** that show the spoken word: clocks, signs, plaques, shirts, a ruler in grass, an eye, a drain.
- **Moves:** slow pushes that go far (a wide house to the drain, a face to an eye), overhead rise/fall, follows of walkers, a faint constant sway. Kit now: scare/clue/twist shots of 2.5 s+ push 22% (push_in limit raised to 0.3).
- **Writer rule (user 2026-11-23): about a THIRD of all shots are inserts** of the word being spoken (sign, clock, button, sneakers, number). Plan them in `beats` per line.
- **Depth:** foreground objects in front of the lens (grass, fence, lockers, glass).
- **Callbacks:** the same framing repeated for a montage (rain / snow / birthday) and again at the end.
- **Now in the kit:** `tilt_up` reveal, automatic on the first insert of a line that looks/points/reads; faint handheld sway on every shot except the held beat and snap zoom; dialogue no longer static.

### 3k. Lessons from "The Crosswalk Button" (2026-11-23; final: 7% frozen, motion 8.1, 3 takes)
- **Never stage on the signal pole** (-53.5, -45): curb spots are now Sam (-55, -37.5) and Leo (-56.5, -41.5). Every PedSignal face (button, plaque, screen) points to the street (-X): inserts use `from = V3(-1, 0.12, 0)`. Lamp1 moved to z -51.5 (it stood in front of the plaque).
- **Inserts ignore their own prop**: the focus object and its parent Model never count as blockers (Framer `selfModels`).
- **Tight shots follow walkers fast** (rate 14, starts after 0.4 studs): the old rate-6 lag left chest-up shots half out of frame.
- **No dead-still shots**: wides orbit by default; inserts >= 1.5 s push 15%; track adds an 8% push; snap_zoom creeps 3% before the punch.
- **The Tall figure is all black**: never a close-up, an insert of his feet, or a low angle against the sky (black blob). Full/medium, three-quarter, eye level.
- **`cower` bows the head and hides the face**: never on a line about a face ("his face turned toward me").
- **Studio's `video_capture` dry runs match the real take's motion numbers**: use them to fix frozen beats before the take (`frozen_beats` = per-beat frozen seconds).
- **assemble.py does not add music**: the `_with_music` files are voice mix + score at -10 dB, side-chain ducked under the voice.

### 3i. THE BACKLOT: fixed, pre-tested locations (user 2026-11-22: "2–3 hours per video is too long")
Measured on "Come In Anytime": approval → delivery took ~1 h 20 min. **40 min of it was building and debugging NEW sets** (ceiling, porch bell, white kitchen). Fix: polish a fixed set of locations ONCE, test the camera there ONCE, and reuse them.
- **Locations** (all in CandleTown.rbxl; centres in studs): **[SUPERSEDED 2026-11-24: see AI CAST + ACTING KIT]**
  - STREET: Birch St road/sidewalk/lamps/bus stop/crosswalk, x −90..−40, z −100..100;
  - SAM_HOUSE: front yard + porch (−40, 0, 10), interior behind it (House at 4, 8, −4);
  - NEIGHBOURS: House2 (−125, −70), House3 (−5, 95), House4 (−118, 65);
  - KITCHEN: interior at (156, 6, −300);
  - CLASSROOM: (160, 6, −220);
  - SCHOOLYARD: Set.SchoolYard;
  - PARK: swings (−25, −75) + bench (−42, −55);
  - STORE: HardwareStore (−132, 10, −15).
- **Spot registry (BUILT 2026-11-22):** `roblox/src/Spots.lua` = `{LOC = {spot = {pos, look, bad = {"wE", ...}}}}`. 27 spots in 7 locations (STREET, SAM_HOUSE, KITCHEN, CLASSROOM, SCHOOLYARD, PARK, STORE).
  - `bad` = shot codes that were blocked or had to shift: size letter c/m/f/w + angle E (eye_level) / 3 (three_quarter). The camera lands IN FRONT of the actor (it faces `look`).
  - Tested in Play with Framer.plan (close/medium/full/wide × 2 angles). Spot-test code: `roblox/src/spot_test.client.lua` (paste into a Client `execute_luau`; HttpService doesn't work on the client).
  - Part writers stage actors ONLY on registry spots: `local s = Spots.PARK.swings; K.place("Sam", s.pos, s.look)`, or a second actor ~4 studs to one side of a spot. Never on raw coordinates in a tested location.
  - Dressing added: flower beds on Sam's house front (`Set.Dressing`), bookcase + cabinet in the kitchen (free Creator Store models, scripts removed).
- **Regular cast (BUILT):** **[RESTORED 2026-11-24 evening: see CLASSIC AVATARS]** `roblox/src/cast_regulars.lua` rebuilds Sam, Juno, Leo, Ava, Mom, Dad, Okafor, Hale. It uses classic textured Shirt/Pants, natural-colour hair/hats and a classic head with a drawn face (`K.classicHead`). New characters only when the story needs one (copy a row in that file).
- **Kit (BUILT):**
  - `K.face(name, preset)` swaps the drawn face. Presets: neutral smile laugh glee scared shocked worried uhoh sad cry stare suspicious smirk awkward grimace angry sleepy creepy hypno.
  - `K.anim(name, action)` adds 28 official Roblox emotes to the old 8: agree disagree applaud beckon bored celebrate confused cower curtsy dizzy getout haha happy hello herolanding highwave jumpcheer louder point2 sad salute shrug shy sleep sneaky tantrum tilt zombie.
    - Held poses loop: cower, sad, sleep, zombie, shy, bored, confused, sneaky, dizzy.
    - One-shots return to idle when they end.
  - `K.look("day")` = hard shadows (ShadowSoftness 0.05), clear air, Terrain clouds.
  - `generate_animation` FAILED twice in Studio (2026-11-22). **[SUPERSEDED 2026-11-24: see AI CAST + ACTING KIT]** (It works now: seconds per clip.)
- **Studio safety:** on 2026-11-22 the Kitchen, Bells and ForSale sets vanished from the open place mid-session (cause unknown; no other session touched Studio). `roblox/src/set_cia.lua` rebuilt them. Keep every set in a `roblox/src/set_*.lua` file and back up the .rbxl before each build.
- **Rule:** scripts are written FOR the backlot. A new location is built only when the story truly needs it, and then it is spot-tested and added to the registry (it stays in the backlot).
- **Per-video flow after approval** (target 40–50 min):
  1. voice starts at once in the background;
  2. one Sonnet writer writes all parts on registry spots;
  3. no dry run: the real take, then `qa_take.py`;
  4. re-record only failed lines (segment retake), no second full take;
  5. the Opus reviewer only when QA flags something it can't settle.

### 3e. Overlap, blinks, zoom (user feedback 2026-11-21 on Never Wave Back)
- **Characters placed in the same line keep at least 3.8 studs apart** (K.place spread; the Tall One is exempt). Two-shots stand ~4 studs apart, side by side.
- **Blinks at cuts:**
  - The camera re-aims if actors arrive late. It logs `[REPLAN] key cut= t=`.
  - `assemble.py video` reads them from `qa/camlog.txt` and freezes those 1-2 stale frames. This (late replication), not the camera binding, is what caused the blinks.
  - Re-aims only happen within 0.6 s of the cut, never mid-shot.
- **Bright looks:** keep bloom low (day: 0.12 at threshold 2.6), so saturated yellows and white hair don't glow.

### 3d. PRE-FLIGHT before every take (lesson 2026-11-21: a whole take had INVISIBLE characters)
- Studio's Roblox login can expire. Then everything downloaded at play time fails with HTTP 403: avatar body meshes (characters render INVISIBLE in Play although Edit looks fine), animations (no wave/walk), the catalogue, and the Creator Store.
- **Before each take,** run `execute_luau`: `pcall(MarketplaceService.GetProductInfo, MarketplaceService, 376548738)`. If it fails, STOP and ask the user to:
  1. save (File > Save to File, roblox/Stage_v1.rbxl);
  2. log out/in of Studio;
  3. reopen the file.
- **After the take,** grep the Studio output for "403". Any hit invalidates the take.

### 4. Record (lessons from video 1, all built into projects/count-your-shadows)
- **Hands-free takes:** run `auto_take.sh <out> <secs>` in the background (Studio in Play). It:
  1. keeps the display awake;
  2. checks the screen size;
  3. waits for 60 s of idle;
  4. films "Capture screen 0" (BY NAME: an iPhone camera can take device index 1);
  5. writes `roblox/go.txt` so the Director starts by itself;
  6. if the Mac was touched, keeps the take as `*_touched.mp4` (check its frames for a cursor or window change before using it).
  - **Before every take, check the recording area:** the `[CAMVP] w h` line in qa/camlog.txt × 2 must equal `VIEW` in record.sh (currently `3534:2014:574:390`). If Studio's panels or window change, re-measure (the viewport has a blue border) or the 9:16 strip comes out off-centre (lesson 2026-11-21: take 7 cut the WAVERS sign).
  - The Mac locks itself after ~25 min idle; a take then films the lock screen. Arm takes while the user is nearby.

  Restart Play before every take (Go only fires once per session).
- **Reuse:** the Kit/Director/DirectorCam/Timeline modules from the last project, plus `record.sh`, `wait_idle.sh`, `warp.sh` and `sheet.py`.
- **Load part files** with `python3 -m http.server 8765` in the project + an `execute_luau` HttpService GetAsync that sets ModuleScript.Source. No pasting.
- **Recording needs an idle Mac:** `wait_idle.sh 60` before each take. Check HIDIdleTime ≥ take length afterwards, or the take is invalid. `record.sh` hides Warp (it floats over Studio) and unhides it after.
- **Faces:** FaceControls don't replicate, so faces and jaw run client-side via attributes (K.face/K.talk already do this). A camera-riding fill light keeps faces readable in backlit shots.
- **Offstage:** actors go offstage ON the baseplate and anchored. Off the baseplate they fall and get deleted.
- **Sync:** DirectorCam shows black, then one white sync flash 0.5 s before t=0. `assemble.py video` finds it and trims.
- **Review cycle:** take → `sheet_sme.py` (start/mid/end per beat) → targeted Opus reviewer (flagged beats + hook + twist) edits the part files → reload → retake. 3 takes were enough.

- `open -a RobloxStudio`, play, then ffmpeg:
  `ffmpeg -f avfoundation -pixel_format nv12 -framerate 30 -capture_cursor 0 -i "1:none" -vf crop=1080:1920:X:Y`
  The crop was `1080:1920:1604:397` for the 2026-11-20 window layout. **Re-measure it** from a full-screen grab if the window has moved.
- Built-in `video_capture` is only 15 fps and crops the view. Use it for dry runs only, never for the delivered take.
- Find each part's start by a known on-screen event (e.g. a light-flicker luma drop) and trim to the timeline.

### 5. Sound
- **Library:** `~/Desktop/youtube/sfx_library/`. **Sonniss GDC** (main) + **Freesound CC0 only**. Pixabay only to fill gaps. **Never** BBC sounds, Roblox audio or IndexTTS2.
- **Layers:** ambience bed + spot effects + foley (steps per surface, cloth) + stingers/risers. Use random variations, distance volume/low-pass, room reverb per location, and pan by screen position.
- **Every visible action** (impact, door, light, call) gets a sound. List any that were missed in the report.
- **Mix:** voice on top with SFX ducked under it; final **-14 LUFS / -1 dBTP**. **Music (user, 2026-11-21): ALWAYS deliver it.** Write an original score with `score.py` (numpy synth, nothing to copyright-claim; template in projects/count-your-shadows-2/score.py). Use the channel music-box motif, keyed to events.json, with silence before the scares.

### 6. Deliver
- **SHORTS ONLY (user 2026-11-23: "focus on the short videos not long"):** deliver only the 9:16 files; skip `full_video_16x9*.mp4`. The old two-format note below is kept for reference.
- **Two formats from ONE take (user, 2026-11-21):** record.sh captures Studio's whole viewport (`VIEW`, now 3534x2014), and assemble.py cuts the 9:16 Short (centre strip) + the 16:9 long video (full width, below Roblox's corner buttons). The mouse is parked in the corner by studio/bin/parkmouse before every take (a cursor once showed in the video).
- **Highest quality (user, 2026-11-24):** the Short is exported at **1440x2560** (YouTube gives 1440p+ uploads a better codec and more bitrate), x264 `-crf 15 -preset slow`, no film grain (it ate ~88 Mbps and YouTube turns it into blotches); takes are recorded at 100 Mbps. Before a take, set Studio's graphics quality to the maximum (File > Studio Settings > Rendering: Edit and Play Quality Level = 21, not Automatic: Automatic drops detail under recording load).
- **Write `Finalized_videos/<Title>/`:**
  - `full_video.mp4` (voice + SFX, no music, no captions);
  - `background_music.mp3` (the original score, same length);
  - `full_video_with_music.mp4` (score at −11 dB, sidechain-ducked under the narration, loudnorm −14 LUFS);
  - `upload.txt`.
- `upload.txt` has both styles:
  - **(A) PotAnimations:** teaser title + emoji, empty description, no tags.
  - **(B) SEO, GreenBroRants formula (measured 2026-11-23 on his last 30 Shorts: median 2.7M views):**
    - **Title:** the story name, 2-3 words, Title Case + ONE emoji of the object ("The Seeker 🫣", "Missing Poster ❓", @butterbloxe: "The Timer ☠️"); a pun when there is one. Alternate with rule-style titles ("Never cross on zero… 🚦"). One emoji, no hashtags in the title.
    - **Description:** line 1 = a one-line TEASER in the narrator's voice that hides the key noun and never gives the ending ("I was on the poster", "He was wearing Leo's jacket."). Line 2 = one keyword sentence ("... An animated Roblox horror story from our town."). Then `#roblox #horror #shorts`.
    - **Tags:** he reuses ONE generic tag set on every video (set once as the channel upload default). Ours: the CORE set below (also set it in Studio > Settings > Upload defaults) + 2-3 per-video tags (story keywords). Never copy his off-topic tags ("rant", "relatable", "funny").
      CORE: roblox, robloxstory, robloxanimation, roblox horror, roblox horror story, roblox animation, roblox story, horror animation, animated horror story, scary story animation, horror short, horror shorts, creepy story, scary stories, scary story, horror story, twist ending, in this town roblox, in this world roblox story, roblox scary story, candle animations, shorts, youtubeshorts, animation, storytime
    - ≤ 500 characters of tags in total; not made for kids (check after upload that YouTube did not override it).
  - **Category, BOTH styles (user 2026-11-23): `Gaming` → Game title `Roblox`**, like GreenBroRants (all his Shorts are Gaming; it reaches Roblox viewers). Write it as
    `Category: Gaming  ->  Game title: Roblox (type it in the box that appears; same as GreenBroRants)`. Never People & Blogs or Film & Animation.
  - Copy the reference channels' FORMAT (category, hook rule, hero, title + 1 emoji, pace, length), never their stories, lines or titles: YouTube's reused/inauthentic-content review rejects copies from monetization.
- **Never upload.** The user uploads.
- **End report:** title, length, the cast, what was checked, any concerns.
- **After the FIRST Roblox video only:** offer to add a cleaned, generic `roblox-horror-shorts` skill to `skill-repo/` (v0.3.0). No personal paths, channel strategy or creator names. Show the diff and push only with the user's OK.

## Visual bar
Match or beat the reference channels:
- real-looking sets;
- varied, well-dressed avatars with BOLD faces and an action in every shot (3h);
- bright daylight with hard sun shadows, dense realistic sets (3h);
- motivated light (lamps, windows, flicker);
- fog and atmosphere;
- cinematic eased camera;
- every shot readable on a phone.

## Licences (checked 2026-11-20)
- **Sonniss GDC:** commercial use, no credit.
- **Freesound:** CC0 only.
- **Chatterbox (MIT) + Kokoro (Apache-2.0):** OK.
- **Still to check:** monetization terms for Roblox *visuals* in YouTube videos. Do this before the first Roblox-made upload, and record the answer here.

## Folder map (`~/Desktop/youtube`, cleaned 2026-11-21)
- `Finalized_videos/<Title>/`: delivered videos (full_video.mp4 + upload.txt).
- `projects/<slug>/`: work files for the video in progress. Move it to the Trash after delivery.
- `roblox/`: the kit place **`Stage_v1.rbxl`** (since 2026-11-24; old town places `CandleTown*.rbxl` kept as backups) + `pilot/` + `looktest/`.
- `sfx_library/`: `sonniss/` + `freesound_cc0/`.
- `studio/`: voice.py (per-line voice/emotion via `voices.json`), Whisper timing (render_short.py + `models/` ggml model), mix helpers (blender/finish_sample.py, blender/look.py), `sfx/` (synthesized fallback sounds), `templates/`, `venv/`.
  - Don't delete `models/` or `sfx/`.
  - The latest working project (`projects/count-your-shadows/`) is the best template: Kit/Director/Timeline Luau, assemble.py with the library picker, the white sync flash.
- `channel/`: channel avatar/banner art.
- `skill-repo/`: the separate public GitHub skill, not part of this workflow.

The Blender pipeline was retired on 2026-11-21. Its files went to the Trash folder `youtube_cleanup_2026-11-21`.

### 3k. Lessons from "Ready or Not" (2026-11-23, 1:43, delivered)
- **Recording width: the H.264 hardware encoder fails above 4096 px** ("Cannot create compression session: -12903", 0-byte take). If the viewport is wider (Studio full screen = 4100), crop `VIEW="4096:2014:8:394"` (re-measure the blue border with a screen grab; `ffmpeg -frames:v 1` of "Capture screen 0"). `[CAMVP] w h` x2 should match it within 4 px.
- **16:9 crop:** when the take is 4096x2014 a full-width 16:9 is taller than the take: assemble.py `crops()` now centre-crops `H*16/9` wide at full height.
- **Lighting (user: "characters glow too much at night, the theme seems to change")**. Opus review found: dusk/night bloom thresholds 1.1-1.2 (rule is >= 2.6), a camera-riding fill light that ignored the look, floodlight `fill()` parts, hard look jumps at cuts, glare 0.5 in every non-day look. Now: bloom {0.1-0.15, 2.6-2.8}; CamFill brightness follows `Lighting.Brightness` (0 at night); `fill()` <= 1.0/range 22; Atmosphere Glare only on golden/sunset; per-scene looks, no theme jump inside a scene; sunrise uses `K.tweenTime`.
- **Brightness (first take avg 72, 30% dark):** dark looks need a FLAT lift, not exposure: `lift` in K.LOOKS = ColorCorrection.Brightness (0.07 sunset, 0.13 dusk, 0.12 night) + higher ambient + dusk clock 17.7 (sun still up). Result avg 99, 2% dark. Check dusk + night stills (screen_capture after `K.look` in Edit) BEFORE the take.
- **Camera occlusion and thin props:** the occlusion ray ends slightly BEHIND the focus point, so a poster board with posters on it always "blocks" its own inserts. Fix: make backing + posters near-invisible (Transparency 0.92, a `Paper` Frame in each SurfaceGui draws the colour), wrap the focus part in a Model (a plain Part focus fails `GetBoundingBox`), keep lamps/fence out of the line. `focus` on tiny/flat props needs a Model; shoe rows read best from the row's end (`at = {actor = prop, off}` + `from = (1, 0.22, 0.1)`).
- **Catalog search works in Studio:** `AvatarEditorService:SearchCatalog(CatalogSearchParams.new())` (Shirt/Pants queries return fast; HairAccessory queries hang >120 s: avoid, clone a hair Accessory from an existing cast model instead).
- **CSG works in Edit:** `SubtractAsync` made the playground tunnel (cylinder minus cylinder minus box). Code is not in a set file: tunnel = Part cylinders r 6.5/5.9, length 12, centre (192, 0.5, -108), lower half cut by a box (see set_ron.lua for the rest; Studio file CandleTown_ron_v1.rbxl holds the built set).
- **Don't walk crowds toward a close camera** (a `speed 87-175` log on the walking beat was a cut artifact: add a `[REPLAN] line.k cut= t=` line to qa/camlog.txt to freeze its first stale frames in assemble.py).
- **get_console_output dumps the whole CAMQA log into the chat** (huge): read `qa/camlog.txt` + `qa_take.py` instead.
- **The Mac was in use (YouTube playing) when a take was due:** ask for an idle window first; a take needs ~4 min hands-off (60 s idle check + 112 s film).

### 3l. Lessons from "Picture Day" (2026-11-23, 1:43, delivered)
- **Before every take: `osascript -e 'tell application "RobloxStudio" to activate'`** and grab one still of "Capture screen 0": the first take filmed the lock screen (Mac idle 22 min), the second filmed the code editor (Studio was not frontmost). Never keep a take that shows other apps; delete it (it can contain private files).
- **Dynamic Head shows through the drawn face in Play** (pale kid scowl, Leo's double marks): `K.place` now sets Head.Transparency = 1. Face ids `smile` and `sleepy` are blank templates: use glee / smirk / laugh. The client preloads all faces (DirectorCam).
- **Nothing neon/solid above the lens in a no-ceiling room:** F.safe's ground ray hit a lamp bar and lifted every hallway photo shot into the sky.
- **Pre-stage an actor one line EARLIER** when a scene change starts with them in a new place (Sam in the hallway at line 25): the camera plans at the cut while the actor is still parked offstage and films an empty field for 0.3 s.
- **Keep the crowd thin (6 extras) and the centre open**; a full front row blocked every back-row shot. Black clothes (Hale) block tracking shots: keep him off the camera's side.
- **Drawn SurfaceGui photos: make them portrait** (3.9 x 4.7 studs) so the whole photo fits the 9:16 strip; first render needs a second to load the Gui (Edit screenshots show the bare frame at first).
- **School set:** pillars at x >= 247.7 push actors onto the awning; the steps now stand at x 232-256 (rows x 234.5 / 239 / 244.5). Hallway at (100, 258): `PD.hall{y26, leo, sam, pale}` switches the 2026 photo state. Code: roblox/src/set_pd.lua, PD.lua, Spots PICTURE + HALL.
- **Dry-run timing:** `video_capture` records only while the call is open: start it, set `Go`, run a background `sleep 29`, stop it when notified.

### 3m. Lessons from "The Mailbox Flag" (2026-11-23, 1:44, 1 take; look test + mood track)
- **Light = a mood track:** `K.look(name, secs)` with calm / uneasy / scare / aftermath; `blend` only on lines without clock/interior/cloud. No extra light objects. Shadows are off everywhere (K.lookNow). Scare stayed >= 100 brightness: keep ambient >= ~76.
- **Dry run = Studio `video_capture` in 30 s segments** (set `Go = now + 4` BEFORE starting the capture, `From` = segment start; RESTART Play between segments). Camera log: `projects/<slug>/qa/camlog.txt`; client errors: `LogService:GetLogHistory()` on the Client datamodel (deduped). One Play session = one story; never re-arm Go in a running session.
- **Props that must show text** (signs, notes, clock boards) must NOT be re-created each line (blank first frame): stage() has `keep = {"Name"}`; create the prop one line early. Part objects in FX are objects, not actors (Framer.actorModel = Models only).
- **Staging for inserts:** a standing actor between the camera line and the prop blocks it (Leo hid "Raise Sam's flag"): stand actors 3+ studs aside along the sidewalk. For a limb that comes out of a prop (the pale arm), put the actor along the sidewalk so the limb crosses the frame sideways.
- **Row of props viewed from the front:** insert `from` straight on (no z component) or neighbouring boxes occlude the shot.
- **Sync:** `assemble.py` trims `flash + 0.5 + 0.22` (measured visual lag). Check with scene-cut times vs beats.json (median lag must be ~0).
- **New sets** are `roblox/src/MBX.lua` (animated mailboxes: flag/door/stamp/pale arm/tongs) + Spots untouched; cast = the regulars (Sam, Leo, Okafor, Hale, kids), no restyle.
- **Take:** `auto_take.sh final/take.mp4 112 0` after `Project` attribute is set; VIEW 4096:2014:8:394 verified. User must keep the Mac idle (~4 min incl. the 60 s wait).
- **(user 2026-11-23, after this video) "the light is too bright, too much extra things":**
  - Moods are ~28% darker: calm measured 154 -> 110 in Play (exp -0.3, saturation 0.1, lift -0.03). Target: calm ~105-115, scare ~95-100, never under 92. Ground: grass (84,130,70), sidewalk (158,154,148), road (86,90,98), all SmoothPlastic.
  - **Story-first sets:** every Part file starts with `SET_KEEP = {...}` (the Set pieces the story needs); the Director hides everything else at Play start (Play-only, the place is untouched). The street keep list: Road, Sidewalk, Path, SidewalkFar, House, House3, House4, ForSale, Fence, Mailboxes, Backdrop. Add props only when a line names them.
  - Shadows stay off (K.lookNow); nothing to re-check.
- **Big-three upgrade (2026-11-23, after The Mailbox Flag):**
  - **Poses** `K.pose(name, pose)` (pockets, reach, pull, shove, flinch, lookback) + always-on breathing/look-around, applied on the client after the Animator (joint.Transform in PreSimulation; works on the AnimationConstraint rigs). Tested in Play; Edit mode does NOT show them.
  - **Angle variety:** downgraded mediums go `low` (`high` only for a scared hero); never 3 eye-level person shots in a row. Short inserts push 12%.
  - **QA:** close shots are judged by the head (no more chest-up false fails); tilt-up reveals are excluded from the speed check; `qa_take.py` prints a SHOT-MIX lint (inserts 25-35%, low/high/dutch 25%+). Run it on the dry-run camlog BEFORE the real take.
  - Frozen frames (7.9%) were half on still inserts and half on people; walkers tracked on the plain ground also read as frozen. Poses/breathing fix the people half only; keep inserts under a third.

### 3n. Lessons from "The Spare Key" (2026-11-23, 1:51, 3 takes)
- **Word times:** Whisper's word timings drifted by up to 3 s in the middle of the voice track; `timeline.py` now places each word proportionally inside its line (Whisper only when within 0.3 s). Check `words_full.json` against `shots.json` if events look late.
- **Every beat needs a camera:** after a take, `grep -c CAMQA qa/camlog.txt` must equal the beat count (85 here). A missing beat = a first-beat focus object made in setup that had not replicated: give it `at = Vector3` (K.hold props, FX inserts) or create it one line earlier.
- **Insert focus names must be unique and be Models** (`KeyWall`, `HookKey`, `NB_Door`, `Machine`): findObject takes the first match in FX, then Set, then workspace, and a plain Part fails the bounding box. `dist = 1.3-1.5` keeps a wide object (machine, doormat key) inside the 9:16 strip.
- **Filming people behind a counter:** the camera lands in front of the actor, so a shopkeeper facing the room needs a waist-high counter (top y <= 3.6) and 7+ studs of room in front; otherwise she is filmed from behind. Kids face the room too (backs to the counter), never the wall.
- **No ceilings, no K.interior** in open-top rooms (shop, hallway); keep tags/props 1 stud clear of walls so inserts are not occluded.
- **Dry-run video_capture drifts** against the story clock (content shows 1-3 s early/late): use it for staging, not for sync; use `strip_sheet.sh` for a time-ordered look and the real take for sync (median lag -0.04 s).
- **Held inserts freeze the picture:** `move = "hold"` on a static object cost 5% frozen frames; use `push_in` with `move_strength` 0.25-0.3.
- **Moods vs dark clothes:** the calm/uneasy/scare/aftermath lifts are now +0.04/+0.07/+0.08/+0.06 (were -0.03/0/0/0); a video with navy/black outfits still measures ~89 average.
- **Take procedure that worked:** save place, Play, `osascript activate`, still of the screen, `auto_take.sh final/take.mp4 114 0`, then `assemble.py video`, the music mix, `motion_qa.py`, `qa_take.py`, `benchmark.py`.


### 3o. Lessons from "The Fourth Bell" (2026-11-24, 1:42, 4 takes; motion_qa PASS: frozen 6.5%, motion 5.08)
- **Beat `dist` is a MULTIPLIER** of the framing distance (1 = the object fills ~55% of the frame), never studs. Wide objects (bell lip, tag, table) need 1.5-2.4 to sit inside the 9:16 strip.
- **Inserts on wall features** (windows, doors, a rope on a wall): never `insert at = Vector3` (the wall behind blocks it). Build a hidden focus mark in the set (a Model with one transparent `CanQuery=false` part, named `FM_*`, sized like the frame you want) and use `ins("FM_Win3", from, {dist})`. Example set: `roblox/src/YD.lua`.
- **`K.hold` props**: weld EVERY part to the root inside the prop (K.hold welds only the root, the rest falls). Scale hand props to ~0.5 of a "looks right" size; a held prop near the lens reads huge. Do not insert-frame a prop in a hand that walks or shakes; use a person shot.
- **Extras / decoration that can move** (the mannequin kids) block the camera even with `CanQuery=false`: keep them 15+ studs from the actors and off the camera line. Watchers stand BEHIND the actor being filmed, not between them and the lens.
- **Sets with a second room**: RC helpers touch `KitchenRC`; list every room the part calls into in `SET_KEEP` or the setup dies and its beats get no camera (check `grep -c CAMQA` = beat count).
- **Hide Humanoid name tags** (`DisplayDistanceType = None`) and call `sunOff()` in every stage, outdoors too (the low sun washed out faces).
- **A seated actor whose desk faces the camera** hides desk props: seat them sideways to the open aisle (`K.sit(name, seat, lookAtToTheSide)`).
- **Edit-mode tests:** `require` caches a ModuleScript's old table; clone the module (`RS.YD:Clone()`) to test a rebuilt set in Edit. Play starts fresh.
- **Take idle flag:** 3 of 4 takes said "TOUCHED" (idle 21/66/51 s) with clean frames; check the frames, not only the flag.
- **Dry run without recording** (Play + `Go`, no capture) still logs the full camlog in ~2.5 min: use `camprob.py`-style filtering of `[CAMQA]`/`[BLOCKER]` lines to fix blocked/missing beats before the real take.

## 3p. The Menu lessons (2026-11-24, first classic-avatar video)
- **Actor standing inside a window (ice cream truck):** medium/full/wide shots fail ("feet hidden"); film him with `close`, and add a hidden focus mark on his face (`FM_WhipFace` in MN.lua) for the key close-up. Make the window top higher than the actor's hat.
- **Two actors + a window actor:** the camera's 180-degree side memory can place the camera inside the truck (blank pink wall). Staging the pair at x = -8 (in front of the board) worked; at x = -3.4 (beside the window) it broke every Whip close-up.
- **Actors beside a doorway or porch can vanish from the camera (4.2, 35.2):** film the visible actor only.
- **Houses:** a flat box with a door reads cheap. Use gable roofs (two slanted slabs + ridge cap + chimney), siding lines, white corner trim, 4-pane windows with shutters, flower boxes, a framed door with a lit window, bushes, fences, trees, lamps; SmoothPlastic walls (WoodPlanks looks blotchy). Roof slab angle: `(side == 0 and -1 or 1) * theta * dir`.
- **Classic avatar shirts:** `ShirtTemplate` needs the texture id from `InsertService:LoadAsset(catalogId)`; layered clothing shows a black tank top.
- **Story depth (audience "boring"):** see IMPROVEMENTS item S: stakes, an escalating number ladder, a planted clue paid off at the end, a cost to the hero, an ending question to the viewer.

## 3q. The Last Tooth lessons (2026-11-25)
- **Restore Studio first:** a minimized window renders black screenshots. **Viewport toolbar:** if Play shows "Current device / Wifi / Auto", `assemble.py crops()` (projects/the-last-tooth) crops it from `[CAMVP]`; copy that version forward.
- **Ground inserts (doormats):** keep actors 4+ studs to the side; make the `FM_*` mark the size of the prop; check the prop text reads upright in the first take.
- **Run `script_lint.py` before showing a script** (HOOK v2, see Trigger step 3).
- **Music mix:** score -3 dB, sidechain threshold 0.1 ratio 2, `alimiter level=disabled` (projects/the-last-tooth/assemble_music.sh): stem about 14 dB under the voice. The old -10 dB / 4:1 recipe leaves it inaudible.
- **Before EVERY take check the lock:** `ioreg -n Root -d1 | grep ScreenIsLocked` must print nothing; a locked Mac films the lock screen and `auto_take.sh` still says VALID. Ask the user to turn off auto-lock for build nights.
- **Hook staging:** a crowd cold open needs a hand-made keyframe beat with the crowd in a pyramid; `wide` makes faces specks. Contact lines need actors about 4 studs apart.
- **Cast:** `roblox/src/cast_tf.lua` (Pell, Kid7-14). Restore base faces to neutral after a video changes them.


### 3r. SCENERY STANDARD (user 2026-11-25: "trees and houses in the background seem very cheap")
**Never again:** ball-shaped trees/bushes, flat blue backdrop walls as sky, SmoothPlastic ground, a street that ends in a wall.
- **Greenery = textured meshes** (Roblox `generate_mesh`, first-party), kept in `ServerStorage.Scenery`. To rebuild one: a MeshPart with these ids.
  | name | MeshId | TextureID |
  |---|---|---|
  | Oak | 94578412681404 | 104362683537441 |
  | Bush | 140677762573988 | 107151623959226 |
  | Pine (far belts only) | 95494761946695 | 80316092494724 |
  | Bare | 129299027754402 | 92399756616600 |
  Free Creator Store trees/houses were checked and skipped (spam re-uploads, unclear rights, some with scripts).
- **Houses (`MN.house`):** Plaster + clapboard boards, shingle roof, wedge gables, gutter, slatted shutters, curtains, shrubs. `o.far = true` = light version.
- **Street:** textured asphalt/grass/concrete, real Sky, a second house row + tree belts + power lines (`MN far()`, CanQuery off). Near trees keep the old footprint (scale 0.94) so staging marks stay clear.
- Characters are NOT touched by scenery work (user: "characters look perfect").
- Rebuild order: `MN.build()` then `LM.build()` (it adds `Street.Stand`), then the video's own set module.

### 3s. The Family Tree lessons (2026-11-25)
- **Rehearse in Play with `video_capture`** (30 s per recording, restart Play per range, set `From`): real frames of every shot BEFORE the idle take. Align on the white flash. Found 12+ bad shots that the camera log passed.
- **FM_ mark names must be unique across all of `workspace.Set`** (an insert aimed at the Menu truck's `FM_Board`). `FT.build` now asserts it.
- **An insert whose focus is created in `setup` on a line's first beat gets no camera:** give `at = pos, span = n`, or use a keyframe beat.
- **Porch roof/posts block seated shots:** hide them in the set's `reset()`. Lamp posts in front of a hero tree: hide too.
- **Held props on posed arms rotate** (poses are client-side): carry them with a follow-the-root helper (`FT.carry`), at waist height.
- **Frame rate:** Studio runs ~15 fps in the background, 30 during the take (1763 unique frames per 60 s). Don't judge performance while another app is in front.
- **Brightness:** textured sets are darker; moods lifted in `K.LOOKS`, assemble vignette PI/10 (not PI/6).
- **Sync:** check cuts against `beats.json` after assembly (median within ±0.05 s); trim offset is 0.32 s now.

### 3t. The Slide lessons (2026-11-26)
- **Review the REHEARSAL, not the take:** `video_capture` segments (From 0, 25, 50, 75, 95) + `studio/templates/dry_sheet.py qa/d seg.mp4@From ...` (one frame per shot) show every problem before filming. Send those sheets to the targeted reviewer. `video_capture` works while the Mac is locked; screen recording does not.
- **Rehearsals overwrite `qa/camlog.txt`:** copy it to `camlog_take<N>.txt` right after a take; run assemble and benchmark on that copy.
- **Age changes:** separate actors scaled with `Model:ScaleTo` (correct only in Play), plus grey hair / mustache / socks (`cast_slide.lua`). A change must be seen happening beside a size reference (`SL.grow` next to the other kid), not cut to.
- **Moving actors by code** (slide, ladder, push): anchor the root and PivotTo each frame (`SL.ride / pushPair / climb`); the next `K.place` frees them.
- **Luau order:** a function that calls a `local function` declared further down fails at run time and silently drops the rest of that line's `run`. Check the client/server log after a rehearsal.
- **Recording:** `VIEW="4096:1934:8:470"` for the current window (measure the blue border in Play); film length + 6 s; a macOS paste or "Texture Streaming" dialog can sit over the viewport, so look at one screen still first.
- **Close-ups:** hair-heavy heads (bun) read at eye level, not three-quarter or low.


### 3u. The Carousel lessons (2026-11-26)
- **A TAKE RECORDS THE REAL SCREEN. Never arm one on idle time alone.** On 2026-11-26 an idle-gated take filmed the user's video call (deleted). Rule: ask the user, and only after they say they are ready run `READY=yes ./auto_take.sh final/take.mp4 <secs> 0` (projects/the-carousel/auto_take.sh): it refuses while any app but Apple's corespeechd holds the microphone, needs Studio frontmost for the whole recording, and deletes the take otherwise. Never open a take or its sheet if the script did not say VALID.
- **A minimized Studio renders white** in `video_capture` too. Restore it (`show_studio.sh`) only when the Mac is idle.
- **Set:** `roblox/src/CR.lua` night fairground (Creator Store asset 115160694770913 carousel with scripts/sounds removed + 6 cloned horses = 30; props in `ServerStorage.CRAssets`). Cast: `roblox/src/cast_carousel.lua`.
- **Never lay a ground part at the baseplate's height** (top 0.5): it flickers. CR uses grass 0.75, ring 0.87, path 0.99.
- **Actors on a ride (under a canopy):** the auto camera's ground ray lands on the roof beams. Use keyframe cameras for every shot of a seated rider.
- **Spin:** `CR.spin("car", rate, riders)` turns the ride (seen from outside); `CR.spin("world", rate)` turns the fair round a still rider (looks like riding). Not in a shot that films an actor or prop standing outside the ride.
- **Look:** `K.look("fair_dusk" | "fair_night" | "fair_morning")`, one per story time. Captions: `assemble.py captions()` (one word, from words_full.json).
- **Faces:** a drawn face used for the first time in a short rehearsal can render blank; it is fine once loaded. Serious faces need an `K.OPEN_FACE` partner or the talk flap shows a happy grin.
- **Review before the take** worked: a targeted Opus review of one frame per beat (~125k tokens) found 10 real problems.

### 3v. The Calendar lessons (2026-11-27, 1 take delivered)
- **Check these on the finished video, every time** (scripts in `projects/the-calendar/qa/`): `cut_sync.py full_video.mp4` (median within +-0.05 s; change the offset in `assemble.py`, it differed from the last take by 0.17 s), `flashes.py full_video.mp4` (1-3 stale frames at hand-keyed cuts: look, then list them in `STRAY`), 10 fps strips around face changes.
- **Blink fix:** put `fps=30` before `freezeframes`, or frame numbers are off by one against the output.
- **The screen take reads about 25% darker than the rehearsal `video_capture`:** judge night/dusk targets on the final video (`gamma=1.22` in `look` fixed this one).
- **Shot filled by a door or prop:** if the neighbouring shot shows the same thing, replay it punched in (`assemble.py` 19.2) instead of a retake.

### 3w. I'm Fine lessons (2026-11-27)
- **Push-ins vs face guard:** `faceRoom` now limits the END of a push/pull (`rem`); before, it cancelled the move and close-ups froze.
- **Rehearsal sheets only show mid-beat frames:** also check a frame 0.2 s after every line start (the camera can be outside a room while it glides to a seated actor). `projects/im-fine/qa/final_sheets.py` does both on a video.
- **Push Studio sources only in Edit:** `execute_luau` on Edit fails during Play and a batched run then rehearses old code. Compare Studio sources with the repo before every take.
- **Catalog pajama textures did not load** (naked-looking rigs); nightcaps + pillows read well.
- **Repair instead of retake:** `projects/im-fine/repair.py` (hold stray spans, punch back from a later good frame) on a crf-8 intermediate.
- **Frozen gate on rehearsals:** trim each capture to the story first (`qa/trim_motion.py`), then `motion_qa.py`.



---

# Old studio/templates/BRIEF.md (replaced 2026-11-27)

# BRIEF (template): Roblox vertical horror Short, GreenBroRants style. Copy into the project and fill in the story + world

Write ONE Luau ModuleScript for your part: `projects/count-your-shadows-2/partN/Part.lua`. Do NOT use Roblox Studio.
Read this brief, `Timeline.lua` (lines, ~1.2 s BEATS with the words spoken in each, events) and `script.txt`.

## The style we copy (measured on GreenBroRants)
- **A NEW SHOT ON EVERY BEAT.** Beats are already cut for you in `T.beats` (about 1.2 s each, split on phrases). Give every beat its own camera, and never repeat the same framing twice in a row.
- **Framing:**
  - The subject is dead centre and FACING THE LENS: front or 3/4 (angle −35..35). Use a back or profile only when the story needs it, e.g. walking away into the trees.
  - Mostly medium (knees/waist up) and close.
  - Eye level or slightly low. A slow push (default) or static.
- **Show what the words say.** When a beat mentions a thing or a number, show that thing in an `insert` shot: the sign, the clock 7:42, the water tower names, the flashlights, the bike wheel, the footprints, the dog, the photo.
- **Wide shots:** use them to establish a place (`wide`/`full`), often with a crowd of extras.
- **Big acting (RULE, WORKFLOW.md 3h):** NO character beat is just idle. Every close/medium/full shot of a person plays a `K.anim(...)` action from `K.ACT`/`K.ANIM` that matches the words (point, hold up, cower, kneel, eat, knock...) and a bold face swap (`K.face`) that changes with the line. The scare and twist get the biggest face and pose.
- **Staging (backlot):** put actors ONLY on spots from `roblox/src/Spots.lua` (`local s = Spots.PARK.swings; K.place("Sam", s.pos, s.look)`), and avoid the shot codes in each spot's `bad` list. Actions = `K.anim` names listed in WORKFLOW.md 3i; faces = `K.face` presets listed there.
- **Busy frames:** stage people in front of dressed set (props, signs, windows, plants), not a bare wall. Each scene gets at least one insert from an unusual angle (low against the sky, overhead, POV).

## Module format
```lua
return {
  [12] = {                      -- script line number
    clock = 17.4,               -- optional ClockTime at this line's first beat (sun height). 16.8 (golden) .. 17.95; 18.05 = dusk
    setup = function(K, S) ... end,   -- at the line's start: K.clearFX(), K.only(...), K.place(...), props
    run = function(K, S) ... end,     -- timed actions: S.at(rel, fn), S.waitUntil(rel), S.ev(id), S.say0/S.say1
    beats = {                   -- one camera per beat of this line, in order (k = 1, 2, 3...). Extra beats repeat the last list cyclically.
      {frame = "close", actor = "Milo", angle = 15},
      {frame = "insert", at = Vector3.new(-56, 5, -30), from = Vector3.new(1, 0, 0), dist = 1.2},
      {frame = "medium", actors = {"Sam", "Milo"}, side = Vector3.new(1, 0, 0)},
    },
  },
}
```
- **Each line's own beats:** look in Timeline.lua (`T.beats`, entries with that `line`) to see how many beats it has, their times and their words. Then write that many cameras.
- **S fields** are relative to the LINE start: `S.dur`, `S.say0`, `S.say1`, `S.ev(id)`, `S.at`, `S.waitUntil`, `S.now`. For an action on a specific beat, use the beat's `start` minus the line's `start` (both in Timeline.lua).

## Camera (Framer v2: automatic, vertical-first). ALWAYS use these presets for people
Every beat gets ONE camera entry. Most of the time you only write `frame` + `actor`, and the camera chooses the angle,
the move and the exact position from the story beat. Add the optional fields **sparingly and with a reason**.

- **`frame` = shot size**, set by distance from the vertical FOV: `distance = (subjectHeight / frac) / (2 * tan(FOV / 2))`.

  | size | subject fills | FOV | default move |
  |---|---|---|---|
  | `close` | head to knees (72% of frame height) | 55 | push_in |
  | `medium` | full body, a little room (57%) | 58 | static |
  | `full` | full body + surroundings (44%) | 60 | static |
  | `wide` | the place, actor small (23%) | 65 | pull_out |
  | `insert` | an object / sign / clue (55%, text readable) | 50 | push_in |

  - `extreme` is an alias of `close`: a face never exceeds ~16% of the frame.
  - Walkers and groups of 3+ are auto-widened to `full`.
- **Who:** `actor = "June"`, or `actors = {"A","B"}` (two-shot, fitted to the narrow 9:16 width; keep them ~4 studs apart).
  - Inserts: `focus = "SignName"` (preferred: frames the object's real size and faces its text), or the legacy `at = Vector3` + `from` + `span`.
- **Composition is automatic:**
  - The subject is centred in the 9:16 strip with 13% headroom, so it is also clean in the 16:9 crop.
  - The camera never goes underground, and never comes closer than ~2 studs to a face.
- **Occlusion is automatic:**
  - Visibility is checked at the start, middle and end of the move.
  - If blocked, the camera rotates in 15-degree steps, then shortens the move, then goes one size wider. The angle is locked for the whole shot.

### Optional fields (leave them out unless the beat needs it)
- **`angle`** = `"eye_level"` | `"three_quarter"` | `"low"` | `"high"` | `"ots"` | `"dutch"`.
  - **When blank,** it is chosen from the beat:
    - hook = eye_level or low;
    - dialogue = three_quarter or ots;
    - clue = high;
    - scare = high on Sam, low on a threat;
    - twist = dutch;
    - ending = eye_level;
    - otherwise three_quarter and eye_level alternate.
  - `low`: threats, the grumpy adult, hero moments.
  - `high`: Sam scared or small.
  - `ots`: only when two characters FACE each other 3-8 studs apart. The listener's shoulder frames the edge (soft focus).
  - `dutch`: twist/panic only, max 3 per video (extra ones become `low`).
  - The 180-degree rule is automatic per character pair. Never 4 identical angle+size shots in a row (auto-varied).
  - A number (legacy) = a yaw offset in degrees; its sign picks the side.
- **`move`** = `"static"` (1.5% drift) | `"push_in"` (4-8%, reveals) | `"pull_out"` (endings, establishing) | `"track"` (walkers) | `"orbit"` (≤15 degrees, tension) | `"snap_zoom"` (a fast punch-in on the boom/stinger word) | `"hold"` (dead still: the stillness before a scare). | `"tilt_up"` (REVEAL: starts on the ground/feet below the subject and tilts up onto it by 60% of the shot, then a slow push; use on the insert after a look/point, e.g. `{frame="insert", focus="CrosswalkSign", move="tilt_up"}`; strength 0.4-1, default 1 = starts on the ground under it). Dialogue lines now push in by default (were static).
  - **When blank:**
    - a scare beat holds still, then snap-zooms exactly on its boom/stinger;
    - the hook and clues push in;
    - the ending pulls out;
    - dialogue is static;
    - walkers are tracked.
  - Speed is capped (6 studs/s), so nothing whips.
- **`move_strength`**: override the amount (push 0.04-0.08, orbit degrees ≤ 15, snap 0.06-0.18).
- **`focus`**: the character or object name the shot is about.
- **Line-level `beat = "twist"`** (or hook, dialogue, clue, plan, scare, ending): tell the camera what the line IS when it can't guess. Use it for the twist line(s).
- **Also:**
  - `handheld = true` (subtle sway, tense scenes only);
  - `fov` (35-45 only for a dramatic compression shot);
  - `dist` (multiplier);
  - `polaroid = true`.
- **Hand-made keyframes `{ {u, pos, look, fov}, ... }`:** ONLY for establishing crane shots over the town or a moving vehicle. Never for people.

## Lighting (the lighter GreenBroRants look: measured 92-118 average brightness, 0-8% dark frames)
- **Per line, `look = "day" | "golden" | "sunset" | "dusk" | "night"`** sets the whole lighting preset; `clock` then fine-tunes the sun.
- **DEFAULT TO "day" or "golden".** Use "sunset" for the evening ritual; "dusk"/"night" ONLY for the few climax lines. QA fails a take with an average under 92 or over 10% dark frames.

## K (Kit) API (server)
- **Actors:**
  - Cast: Sam (narrator, ORANGE BEANIE, teal hoodie), Milo (best friend, grey hooded jacket, NO shadow ever), Ava (pink hair, pink sweater), Okafor (Mrs. Okafor, cream sweater, ginger bun), Hale (old Mr. Hale, grey hair, brown jacket), NeighborKid, and extras Kid1..Kid6 (varied kids).
  - Functions: `K.place(name, pos, lookAtPoint)`, `K.only(...)` (everyone else offstage), `K.offstage(...)`, `K.turn(name, point)`, `K.walk(name, to, speed)` (call via task.spawn), `K.anim(name, idle|walk|run|wave|point|cheer|laugh)`.
- **Faces and talking:** `K.face(name, neutral|smile|laugh|scared|sad|cry|worried|stare|suspicious, blendSec)`, `K.talk(name, seconds)` (mouth flap). Call it on every line a character speaks:
  - Milo: 11, 45, 46, 47, plus the quoted parts of 14, 19, 41, 44;
  - Sam: 12;
  - Ava: the quote in 25;
  - Hale: the quotes in 23 and 52.
- **Shadows:**
  - `K.castShadow(name, on)`.
  - `local sh = K.shadow(name, opacity)`: a black silhouette lying flat from the actor's CURRENT feet, so place the actor first. Methods: `sh:lie(dir, stretch)` (default sun direction ≈ +X and length ≈ 8× height; use stretch 2.5–3.5 to keep it in frame), `sh:rise(sec)` (stands up into a black 3D figure), `sh:glide(feetPos, sec)`, `sh:moveTo(pos)`, `sh:opacity(a)`, `sh:destroy()`.
  - `K.lateShadow(name, lag)` → `:stop()`.
- **Props:**
  - `K.sign(text, cframeFacingCamera, size, {bg, fg, font, glow})`: readable boards (clock "7:42", notes, price tags "3 FOR $1").
  - `K.prop("Flashlight"|"Chair"|"Puddle", cframe)`: clones from ServerStorage.Props into FX.
  - `K.towerNames({"A. REED"})`: adds wet red names on the water tower; `{}` resets. Ava's name is added at line 29 ("A. REED"); Milo's at 51 ("A. REED", "M. CRUZ").
  - `K.darken(name, true/false)`: turns an actor pitch black (the photo beats).
  - `K.lights(on, filter)`, `K.setTime(clock)`, `K.tweenTime(a, b, sec)`.
- **Bike** (one mesh, workspace.Set.Bike) for line 28: tip it over with `:PivotTo(...)`. Show the "spinning" with a quick camera push and the tick sound; don't build wheels.

## The world (studs; +Y up; sun sets WEST (−X); sun shadows point EAST (+X))
- **Street:** runs N–S along Z.
  - Road at x = −70.
  - Near sidewalk x = −52 (top y≈1), far sidewalk x = −88.
  - Street lamps at x −55, z = −45, −14, 45, 95.
- **Sam's house:** east side, brick.
  - Front door (−29.4, 8.6); porch bulb (−30.6, 8.6, 11.2).
  - Front path z 8.6 from x −48 to −31; lawn x −48..−30.
  - Carport with a white car on the north side (≈ x −20, z 25), which works as "the garage".
  - Mailbox (−47.5, 12.5). Biscuit the dog (static model, workspace.Set.Biscuit) at (−40, 14); you may `:PivotTo` him.
- **Hale Hardware:** WEST side across the road, front faces the street (+X). Front wall x = −104, centre z = −15, 57 wide; the door is at the centre.
  - Red sign "HALE HARDWARE". Mr. Hale's "porch" = the strip in front (x −102..−92, z −30..0).
  - Put a `K.prop("Chair", ...)` there for him to sit by (no sitting animation: stand him beside it, facing the street).
- **Water tower:** across the road behind Hale's at (−175, 15). Its tank (≈ y 85–97) carries the painted names on the side facing +X (the names panel centre is (−165, 91, 15)).
  - Shoot it from the street looking west/up: `insert`/`wide` with `at = Vector3.new(-165, 91, 15)`, `from = Vector3.new(1, -0.15, 0)`, `dist` ≈ 6–10 (multiplier of 3.5 studs). The sunset glows behind it.
- **"Count to one" sign:** doesn't exist yet. Make it with `K.sign` at the end of Birch Street = the SOUTH end of the street (z ≈ −40, x ≈ −58, facing +X/north), yellow, with "COUNT TO ONE.\nTHEN GO INSIDE."
- **Park:** at the south end, swings (−25, −75), bench (−42, −55), bike (−38, −95). The forest edge ("the trees") is at z ≈ −120 and beyond; misty pines.
- **School classroom:** far away at (160, −220), 26×30, big windows on both long sides (x ≈ 147 and 173). For the Friday shadow drill, line Kid1..Kid6 + Sam up inside facing the WEST windows (x 147), all looking down.
- **Lighting:** sunset golden pink. Night/dusk = clock 18.05+ with `K.lights(true)`.

## Rules
- **Every line fully stages itself in setup:** clearFX, only, place, props. Never rely on the previous line.
- **Readability:** cameras ≥ 2 studs from actors (except `extreme`), nothing between the lens and the subject (watch trees at (−44,−26), (−46,40), lamp posts, the porch posts), above ground.
- **Valid Luau only.** Only the API above plus plain Roblox API (Vector3, CFrame, Instance.new, task.*). No `require`s.

## GreenBroRants rules (user 2026-11-23)
- About a THIRD of all beats are inserts of the word being spoken (sign, clock, button, sneakers, a number): show what the words say.
- `close` is now chest-up and `extreme` fills the frame with the face. Use `close` for every spoken line; scares/twist become `extreme` automatically.
- The first insert of a line that looks/points/reads tilts up onto it automatically (`tilt_up`). Long scare/clue shots push far by themselves.

## 2026-11-23 upgrades (use them)
- **Story-first set:** the Part file's table starts with `SET_KEEP = {"Road", "Sidewalk", ...}`: only the Set pieces this story needs. The Director hides everything else at Play start.
- **Light = mood track:** per line `look = "calm" | "uneasy" | "scare" | "aftermath"`; `blend = seconds` to melt into it (only on lines without `clock`). No extra lights. Moods are mid-bright (calm ~110). In `scare`, check every dark-skinned close-up; ease to `uneasy` on an emotional face beat.
- **Poses (acting the emotes can't do):** `K.pose(name, "pockets" | "reach" | "pull" | "shove" | "flinch" | "lookback", fade)`; `K.pose(name)` releases; `K.place` clears it. Poses blend on top of walks/emotes (a kid walks with hands in pockets). Every actor also breathes and looks around a little by itself.
- **Shot mix:** inserts ~25-33% of beats (never over 35%); the rest are people. Give mediums and inserts a `low` or `high` angle often (target 25%+ low/high/dutch). The camera caps close-ups at ~25% and turns the extras into low-angle mediums.
- **Props with text** (notes, clock boards) persist across lines with `keep = {"Name"}` in the stage helper and are created one line early; Parts in FX are objects, never actors.
- **Pre-stage** any actor who opens a line in the previous line's setup (out of shot), or the first frame shows an empty place.

