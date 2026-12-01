---
name: youtube-horror-channel
description: "User's YouTube work — old channel SceneBurst (@SceneBurst-b4d, pop-culture clips) and a new horror-story Shorts pipeline in ~/Desktop/youtube/horror"
metadata:
  node_type: memory
  type: project
  originSessionId: 8c13820a-96d3-4d39-ab67-38382e1aff49
  modified: 2026-11-16T18:10:08.001Z
---

- 2026-11-16: user owns SceneBurst (@SceneBurst-b4d, 2.3K subs, 99 Shorts, mostly reused movie clips, idle since 2026-08-21). I recommended a NEW channel for original horror Shorts; keep SceneBurst.
- Pipeline in /Users/macbookm1max/Desktop/youtube/horror: Chatterbox voice clone (../chatterbox_studio venv, clone.py, voice/ref.wav), whisper-cli base.en for word timing, render_short.py (ffmpeg-full at /opt/homebrew/opt/ffmpeg-full/bin) → 1080x1920 with word captions (*word* = red).
- 2026-11-17 DECISION: user chose LONG videos only (9–12 min single stories, ≥8 min for mid-rolls), 1/week to start. Shorts pipeline (render_short.py, compile_long.py, shorts/) is parked.
- Long pipeline: videos/<NN-name>/beats.txt ('narration || FLUX prompt || sfx') → voice.py (voice.json pause 0.9 tempo 0.92) → gen_images.py (Replicate flux-dev, ~$0.03/img, images named by prompt hash, {LILY}-style character tokens) → render_long.py (zoompan, synthesized sfx, subtitles.srt). Thumbnails: FLUX bg + Impact drawtext (zsh: brace ${F} before :textfile).
- Earlier goal: batch of horror Shorts + one 16:9 compilation >5 min. Original scripts only; footage only from licensed stock (Pixabay + Replicate keys in horror/.env; Pexels paused new keys; stock footage looked unattractive → switched to AI pictures); no reuploaded YouTube clips.
- Voice: user said (2026-11-16) "use this voice always" for /Users/macbookm1max/Desktop/AUDIO-2026-05-01-22-07-17.mp3 (a documentary narration; never said yes/no to it being theirs). Flagged twice; don't re-ask.
- Never upload to YouTube without explicit per-upload OK.

- 2026-11-17 PIVOT: user disliked horror; now an ANCIENT-HUMANS doodle explainer channel in the genre of @Inkexplainer96 (172K subs; own cast/colours, no copying). Approved plan: ~/.claude/plans/cheeky-coalescing-planet.md (format bible, approval stops 1a/1b/1c/2/3/4/5 — user insists on PLAN FIRST, approve before generating). First video: "Did Ancient Humans Have Pets?".
- Folder renamed: ~/Desktop/youtube/horror -> ~/Desktop/youtube/studio (horror + shorts in studio/archive/).
- FREE ONLY (user: no paid credits; Replicate balance is 0). Voice = local Chatterbox full model cloning Kokoro am_puck, exaggeration 0.75 ("Puck Energetic"), saved in ~/Desktop/Channel Voice/ (reference.wav + voice_settings.json); voice.py uses it by default. Pictures = Cloudflare Workers AI free tier (FLUX.2 klein 4B w/ cast-sheet reference, ~90/day; flux-1-schnell for no-character) — needs user's free Cloudflare account id + token.
- Same characters in every scene (user rule): fixed cast YOU / CAVEMAN (+ topic animal), never new people.
- 2026-11-17 PIVOT #2: after the user saw @PotAnimations (26 Roblox-style 3D horror Shorts, 43.7M views, monetized) they chose BLENDER 3D blocky-character horror Shorts. Plan (approved): ~/.claude/plans/cheeky-coalescing-planet.md. Blender 5.3 at /Applications/Blender.app; code in studio/blender/ (common/characters/sets/sample/finish_sample/textures/assets.py; CC0 Poly Haven assets 555MB). Cast KID/MOM/THING (own designs, never Roblox IP). Cycles GPU 1440x2560, ~30-45 s/frame. Sample: studio/shorts3d/01-sample. Chatterbox repeats phrases after leading "..." and can add trailing words - always Whisper-check lines.
- 2026-11-18: second 3D Short at ~/Desktop/youtube/new/sidewalk (scene.py, finish.py -> short.mp4). User showed github mromidev/claude-animated-shorts (three.js+Remotion 2D-in-3D cartoon skill, MIT); user chose to PORT bits, not adopt it: studio/blender/short_qa.py (frame QA: black/frozen/pops/loudness; caption word swaps show as "pops"), characters.push_in (lens creep on holds), finish_sample.finish(drone=True) (phone-audible bed ducked under voice). Their march music didn't fit horror.
