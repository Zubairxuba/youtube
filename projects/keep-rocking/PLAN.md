# Build plan: Keep Rocking 🍼  (projects/keep-rocking, WORKFLOW.md §4 step 1)

Script `script.txt` (approved): 15 lines, 200 words. Voice done: 55.5 s, about 216 words/min. Beats: `beats.json` (49, from `force.json`).
Look approved by the user 2026-12-09: `reference/visual_gap_2026-12-08/rocking_looktest.jpg` (stills 1-4).

## 1. Block and arm (gate.py)
- **B3 (ride stories), slot 3**, one arm vs the 58.3% baseline: 45-60 s, one moving outdoor set, crowd, one big threat.
- Held: voice, classic blocky cast, Sam's hero look, bold faces, no captions.

## 2. Set and light
- One set `roblox/src/B3R.lua`: cobbled square, houses, church with spire, mountains; a 70x34 giant cradle on rockers (rim 21 studs up, sign KEEP ROCKING on its near side); nine ropes to about 300 haulers who stand AWAY from the cradle, ropes over their shoulders (+z = toward them and the main camera side).
- New for this build: one house right beside the cradle (for "as big as a house" and "bigger than our doors"), a pile of townspeople inside the cradle (from line 12), a sitting baby body outside the cradle (lines 14-15), breaking windows.
- Looks: `morning` lines 1-5, `night` (warm windows, lamps, faces filled) lines 6-15. Camera stays on the haulers' side of the cradle.

## 3. Cast
| Actor | Look | Role |
|---|---|---|
| Sam | hero look | narrator, hauls the middle rope |
| Mom | red beanie, lavender cardigan | yanks, whispers |
| Juno | as in earlier videos | rides Sam's rope, lands on the tummy |
| Baby | head 24 studs (classic head + drawn face, bonnet, curl), blue onesie, big fists, pacifier | threat, then the rocker |
| Crowd | ~180 avatars + ~117 block figures | the three hundred |

## 4. Motion (new `roblox/src/B3RM.lua`, client only, pure function of story time; rigs, key lists and clock from B3A)
- One rocking rhythm: haulers lean and step in unison, the cradle tilts with them, the rope twists slide. Stop one and all stop. This is the rule, visible with no sound.
- Cradle: swing size, tilt, lift (line 8 toss, lines 14-15 swung up). Baby: head path, mood, mouth, pacifier, two arms with open/shut fists, kicking legs, climb out. Crowd: heave, droop (line 6), crouch (line 7), yanked and flying in arcs (line 12). Windows shatter (line 10). Camera shake on hits.
- **Blank first frames (cause):** all 3 blank faces in Keep Climbing were cuts where the face changed on that frame (the drawn face is cleared and redrawn). Fix: every face a head will use is drawn once at start on its own plate; a change only MOVES plates. No plate is ever disabled or redrawn. Sign font preloaded; the sign is never re-parented.

## 5. Shot list (HEAD = head height share of frame; W = wide)
| Line | Time | Shots (who does what) | HEAD |
|---|---|---|---|
| 1 | 0.0-5.9 | 1.1 approved opening, pushing in; 1.2 W high: three hundred heave, cradle tips with them; 1.3 haulers' legs driving with the rocker rolling behind; 1.4 all nine ropes go slack and droop, cradle settles, music cuts; 1.5 baby face: eyelids stir, eyes snap open, pacifier pops out; 1.6 the fist reaches down at the nearest hauler (cowering), then all heave again, fist sags back, eyes close | 31 / - / - / - / 60 / 20 |
| 2 | 5.9-10.2 | 2.1 Sam hauling; 2.2 in ONE frame: the rope rips from his hand, the cradle lurches, the fist starts to flop; 2.3 the fist flops over the side; 2.4 fist and a low cottage side by side: same size | 40 / 30 / - / - |
| 3 | 10.2-14.5 | 3.1 low: the open hand falling over Sam, he looks up; 3.2 (approved still 3) Mom yanks him out as the hand slams shut on his spot, dust; 3.3 Sam's face, the shut fist beside him; 3.4 Mom close, finger to lips, whispering | 25 / 18 / 45 / 45 |
| 4 | 14.5-18.3 | 4.1 baby face asleep, sucking the pacifier; 4.2 his fist hanging beside the near house's door, a neighbour in the doorway: fist far taller than the door; 4.3 the neighbour looks up and steps back | 60 / - / - |
| 5 | 18.3-22.2 | 5.1 Sam hauling, Juno sitting on his rope behind his shoulder; 5.2 Juno close on the rope; 5.3 side: rope swings up, Juno rises squealing, cradle tilting behind in the same frame; 5.4 Juno laughing as she drops | 30 / 40 / 20 / 45 |
| 6 | 22.2-25.7 | NIGHT. 6.1 ONE frame: haulers drooping, ropes sagging, cradle slowing, baby fussing; 6.2 Sam's face, arms trembling; 6.3 baby face crying; 6.4 W: feet kick up out of the cradle | - / 45 / 60 / - |
| 7 | 25.7-28.8 | 7.1 Sam shouting and acting out a huge two-arm heave upward; 7.2 faces nod; 7.3 front row crouches and takes up the rope, crying baby above | 45 / 25 / 15 |
| 8 | 28.8-33.0 | 8.1 W: all haul back together; 8.2 side: ropes snap taut, cradle leaves the ground; 8.3 (approved still 4) cradle flies higher than the church | - / - / - |
| 9 | 33.0-36.3 | 9.1 up in the sky, church spire below his face in the same frame: eyes snap open (swung too high, so he woke); 9.2 claps; 9.3 screams with joy | 40 / 40 / 65 |
| 10 | 36.3-38.9 | 10.1 laughing face, camera shaking; 10.2 house front: every window bursts, the laughing baby behind in the same frame | 55 / - |
| 11 | 38.9-41.4 | 11.1 cradle down; both fists reach over and gather up all nine ropes; 11.2 Sam clinging to his rope end looks up at the fists | - / 35 |
| 12 | 41.4-44.2 | 12.1 from among the front haulers, ropes running up to his fists: he yanks, they leave their feet; 12.2 W: dozens flying into the cradle; 12.3 one corner: Sam and Mom landing in front, his grin above | 40 / - / 15 |
| 13 | 44.2-46.6 | 13.1 Juno falls onto the tummy and bounces; 13.2 Juno close, arms up: "Higher!", baby grinning behind | 20 / 40 |
| 14 | 46.6-50.8 | 14.1 the baby heaves himself out over the rim; 14.2 he sits on the square, ropes over his shoulder, in exactly Sam's opening pose; 14.3 he leans and hauls: cradle full of people lifts behind him | - / 40 / - |
| 15 | 50.8-55.5 | 15.1 REVEAL mirroring frame 1: baby in front hauling, cradle swung up above him, a row of townspeople with arms up along the rim, sign visible; 15.2 Sam and Mom queasy at the rim, Mom's finger to her lips (her "gently" from line 3); 15.3 W: wild tip, people flung up | 33 / 40 / - |

- First 10 s: cuts every 0.65-1.1 s; threat and rule text in frame 1; rule shown by action (1.2-1.6). Wides: 1.2, 6.4, 8.1, 12.2, 15.2. Inserts: 1.3 only. No prop or sign over a face.

## 6. Risk check
- Frame rate (about 300 moving): measured in rehearsal 1, Studio in front. Fallback: fewer real avatar rows.
- Cameras inside people: placed first with `scrub.py` from live head positions, first AND last frame of each shot, before any full pass.
- Far aim points: push k about 0.99.
- Blank first frames: see §4; `cutsheet.py` after the take, first frame of every shot at full size.
- Faces: stills (front and three-quarter, mouth shut and open) to the user before the first take.
- At most 3 rehearsal passes. Fresh "ready" before every take.

## 7. Length and take
- 55.5 s. One take about 62 s plus 2 min idle.
- Sound: owned `sfx_library/sonniss/` first, then Kenney; nothing downloaded without telling the user. Original score (`score.py` pattern): a lullaby that stops when the rocking stops.

## Review log
- Round 1 (Opus, plan): NOT APPROVED, 8 fixes, all applied: slack ropes show the stop, 1.6 ends with the heave restarting; 2.2 cause in one frame, flop before the size compare, low cottage; reveal reads by a row of arms; ending order mirror / queasy / wild tip; 12.3 one corner; 12.1 ropes to fists; spire in 9.1; 6.1 sag in one frame, 7.1 acted heave.

## Open issues
-

## Result (2026-12-09)
Take 1 valid (1850 frames, 42 fps with the crowd moving), one rehearsal pass. Delivered to Finalized_videos/Keep Rocking 🍼/. Repairs: black frames 0-1, blank Grandpa face at 4.3 (frame 511). Open: cam_gate unchecked (hand cameras), baby blink frame at 13.2, busy reveal at 15.2, 48 h numbers pending. Full notes in IMPROVEMENTS.md.
