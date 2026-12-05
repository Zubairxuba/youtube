# Ideas from "Roblox Story Kit AI.zip" (Flashloop edition 2.2), read 2026-12-05

Source: SKILL.md, engine/PLAYBOOK.md (numbers from 9 popular videos), rbx/core.py (Cam), rbx/acting.py, tools/mix.py,
tools/voice.py, tools/finish.py, two worked videos (139 shots). Not run, not installed. Do not use: Flashloop, Blender,
the yt-dlp music download (copyright), burned-in captions (our rule).

## A. Camera and frame (try first)
1. Crash zoom on the shock word: lens 26 to 36 mm in 0.08-0.12 s, 35 uses in 139 shots. Studio: a quick FieldOfView drop.
2. Whip pan between subjects, 4-6 frames with motion blur, in the first 3 s and on big reveals.
3. ensure_motion: if a shot barely moves, add a slow push-in plus drift. Ours: frozen 15%, motion 2.4 (min 3.5).
4. Handheld rotation noise on every shot (panic scenes stronger). Ours: none.
5. Wide lenses 20-26 mm, camera 4-6 units from the face (big, slightly distorted faces). Ours: 55-58 mm from ~10 studs.
6. Depth of field on the subject (f/2.8) during pushes.
7. First frame already mid-action and mid-move; 11-19 cuts in the first 15 s; huge-eyes reaction close-up within 4 s.
8. Cut on the word that brings a new image; reaction close-up after every surprise; alternate scale every cut
   (wide, close, insert, medium, POV); top-down/high wide for crowds then back to a face; one set shot from 5-10 angles.
9. Framing math: visible width = 2 x distance x 6.75 / lens (two characters 3 units apart need ~5.5 units).

## B. Pace targets (add to qa_take / benchmark)
| measure | kit gold | ours (A Name By Sunset) |
| words per minute | 255-280 | ~264 |
| cuts per minute | 50-60 | ~40 |
| average shot | 0.9-1.3 s | ~1.5 s |
| words in first 15 s | 68-75 | not measured |
| pauses over 0.3 s | under 6 | not measured |
| pauses over 0.6 s | 0 | not measured |
Slow outliers (158-168 wpm, 28 cuts/min, 50 pauses) are the pattern to avoid.

## C. Script
Beat sheet: result-first hook line (ordinary action + impossible consequence, ends on the most visual word), 3-6 word
contradiction, "You see, in this world..." rule by 8 s, 2-3 society examples each in its own location, "But" pivot with a
number, escalation that doubles every 8-12 s, short shouted lines and onomatopoeia that get a sound, named rival at 40-50%,
1-2 planted mysteries, "Then I noticed something" (win with the world's own rule), 2-6 word closing button that reopens the loop.
Hook checklist: word 1 at 0.00 s, a cut by 0.6 s, the weird thing on screen in 2 s, the rule line illustrated, one open question past 15 s.

## D. Voice and sound
- Voice: speed 1.15-1.25x, then cut pauses to 0.10 s inside sentences and 0.22 s between, then timestamp (two passes).
- Voice peak -1.5 dB, SFX about -12 dB, music peak -13 dB ducked a further -5 dB under speech.
- Same sound again within 0.35 s gets quieter each time (x0.8, floor 0.5); music loops crossfade 30 ms.
- SFX pack: about 50 short wavs with a per-sound `lead` (seconds before the peak) so the hit lands on the cue. We have no lead offsets.
- SFX on every onomatopoeia, impact, whoosh, reveal.

## E. Acting and faces
- 20 gestures with overshoot 0.18 and settle 0.22 s (pose pops, never linear): shock, hands_head, hands_face, cheer, point,
  shrug, recoil, lean, slump, think, cross, phone, reach, push, hold, wave, fists, facepalm, brace.
- Blinks every 1.8-3.6 s on held faces; lip flaps per word; listeners nod, side-eye, blink.
- Face atlas: 16 eye states (normal, wide, half-lid, closed, happy arcs, squint, side-glance L/R, terror with ringed pupils,
  worried, angry, scared, wink, look up, look down, crying streaks) x 16 mouth states (flat, smile, open smile, laugh, frown,
  o, talk small/wide, grimace small/wide, scream, smirk, wavy, yawn, grin, ah). Named expressions: 30 (smug, bored, sus,
  confused, relief, determined, panic...).

## F. Production habits
- Shots keyed to script WORD INDEX, so re-voicing never breaks the edit (ours keys to seconds in beats.json and needed retiming).
- Fast preview: one contact sheet of all shots (12 per row) before any final render.
- Known traps: camera inside a prop gives blank tiles (we hit this); props on a character parent to the head, not the root.
- AI-generated textures for signs/posters (ours: text labels; fine).

## Test plan (name the block it serves)
Block B2 (hook/early retention): items A1, A2, A4, A7 + B pace numbers in the next video; compare stayed-to-watch against
A Name By Sunset. Then A5/A6 one at a time.

## Decisions after the second review (Opus, 2026-12-05)
Our camera already had a crash zoom (`snap_zoom`), handheld sway and close-shot depth of field; the gap was how rarely they ran.
- DONE A1: every hit sound (bang, glass, boom, stinger, stinger_soft, dong, creak, knock1, thud) gets the existing snap_zoom
  (`HIT`/`hitIn` in DirectorCam). Beat types unchanged. Lines 1-5 of A Name By Sunset: 0 -> 3 punches, no errors.
- DONE A4: handheld sway on every planned shot by default (0.002 rad, reactions 0.0035); `handheld = false` in a beat turns it off.
- DONE B: `studio/templates/pace.py` (report). A Name By Sunset: 264 wpm, 69 words in 15 s, 48.2 cuts/min (kit 50-60),
  1.24 s shots, 1 pause over 0.3 s, none over 0.6 s. Pace is already near the kit; the camera was the gap.
- LATER, one at a time with a stayed-% comparison: A2 whip pan (needs a cut transition), A5 wider lenses (changes every framing
  number in Framer and the face-size gates), F word-indexed beats (refactor of timeline.py/beats.json).
- SKIP: Flashloop, Blender, yt-dlp music (copyright risk), burned-in captions (user rule), voice speed-up (our voice is already
  at kit pace).
