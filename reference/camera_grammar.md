# Camera grammar: ours vs reference Shorts (2026-12-01)

Source: `reference/cam_v4/*.jpg`. 32 shots per video, 3 frames each (start | middle | end), labelled by eye.
Ours = coins, santa, walk (96 shots). Refs = gbr (opposite_day), gneef, butterbloxe, sensbloxx (128 shots).

How the labels work:
- **HEAD** is measured on the middle frame. It runs from the chin to the top of the hat or hair of the largest *visible* face, as % of frame height, rounded to the nearest 5.
- **Size follows HEAD** whenever a face is visible: >=50 face-filling, 30-45 close, 20-25 medium, 10-15 full, <=5 wide. Insert means an object with no face. Over-the-shoulder shots are sized by the face you can see, not by the back of the head in front of it.
- **Move "unclear"**: the three frames show unrelated views, so the cause could be a missed cut, a dissolve or a fly-through. Three frames cannot tell these apart. This hits most sens shots (2-10 s long) and a few gbr ones.
- **Background "other"**: in our videos this is mostly signs and number tags, not people.
- Treat every % as rough, about ±5 points, judged by eye.

**Correction (measured 2026-12-01): the by-eye `move` labels are wrong for slow pushes.** Three small frames cannot show a 5% zoom. Use §0 for camera motion; the move rows in §1 only show big pans and tracks.

## 0. Camera motion, measured (`studio/templates/zoom_rate.py`: best centre zoom between two frames 0.6 s apart)

| | push-in >=2%/s | pull-out | any move | median zoom rate |
|---|---|---|---|---|
| gneef | 91% | 6% | 97% | +11.7%/s |
| gbr (3 videos) | 59-70% | 10-12% | 76-96% | +3.3 to +8.3%/s |
| sensbloxx | 59% | 18% | 86% | +9.2%/s |
| butterbloxe | 25% | 11% | 52% | 0 |
| **ours (3 videos)** | **4-11%** | 6-16% | 17-22% | **0** |

Ours read 4-11% with a still camera, so that is the noise floor. The references (butterbloxe aside) push on most shots: **the v3 rule "a slow push-in on every shot" matches them.** Camera v4 default: 7% closer per second, 5-10% per shot. Spot-checked by eye on 8 reference shots.

## 1. Label shares (% of shots)

| | gbr | gneef | butter | sens | REFS (4) | OURS (3) |
|---|---|---|---|---|---|---|
| wide | 6 | 0 | 3 | 28 | 9 | **17** |
| full | 31 | 38 | 53 | 53 | 44 | 43 |
| medium | 22 | 34 | 34 | 16 | 27 | 22 |
| close | 22 | 22 | 6 | 3 | 13 | **3** |
| face-filling | 6 | 3 | 3 | 0 | 3 | 1 |
| insert | 12 | 3 | 0 | 0 | 4 | **15** |
| angle eye / high / low | 66/16/6 | 66/12/3 | 78/3/12 | 41/28/19 | 62/15/10 | 71/16/4 |
| over-shoulder / profile / top-down | 6/3/3 | 12/0/6 | 6/0/0 | 3/0/9 | 7/1/5 | 6/3/0 |
| move static | 34 | 66 | 91 | 0 | 48 | 70 |
| push-in / pull-out | 12/0 | 12/0 | 0/0 | 3/6 | 7/2 | **2**/0 |
| track / pan-tilt / orbit | 16/22/0 | 12/6/0 | 9/0/0 | 22/3/6 | 15/8/2 | 24/1/0 |
| unclear (3 frames can't tell) | 16 | 3 | 0 | 59 | 20 | 3 |
| camera moves (known) | 50 | 31 | 9 | 41+ | 32 | 27 |
| centre / off-centre / cut-off | 69/12/19 | 66/28/6 | 69/25/6 | 84/12/3 | 72/20/9 | 68/20/12 |
| bg plain / room / street / other | 16/56/9/19 | 6/53/19/22 | 28/28/22/22 | 0/9/78/12 | 12/37/32/19 | 16/16/34/34 |
| HEAD median (p25-p75), non-insert | 20 (10-30) | 20 (10-30) | 15 (15-25) | 10 (10-15) | 15 (10-25) | 15 (10-20) |
| HEAD>=50 | 6 | 3 | 3 | 0 | 3 | 1 |
| HEAD>=30 | 28 | 25 | 9 | 3 | 16 | **4** |
| shots with a visible framing problem | ~9 | ~13 | ~16 | n/a | ~12 | **52** |

HEAD>=50 and HEAD>=30 are shares of *all* shots. The median skips inserts and shots with no face. The problem counts for gbr, gneef and butter use the same yardstick as ours, applied afterwards. Almost all of their flagged shots are deliberate over-the-shoulder shots where a face can still be read.

**Where the references disagree:**
- **sensbloxx is a different genre:** 4 s cinematic fly-throughs, 78% outdoor, faces small. Its "moves 100%" is mostly unclear multi-view shots.
- **butterbloxe** keeps the camera still in 91% of shots, with 0 push-ins, and is still successful.
- **gbr and gneef** are the closest match to our format (indoor story, talking characters, about 1 s shots).
- **So the targets in §4 come from gbr + gneef + butter**, with sens left out.

## 2. Measured (same tool for all): median shot length s / frozen frames % / motion

| ours | | refs | |
|---|---|---|---|
| coins | 1.23 / 36.5 / 3.03 | gbr (opposite_day) | 1.00 / 0.1 / 6.24 |
| santa | 1.83 / 75.6 / 1.95 | gneef | 1.03 / 0.0 / 5.81 |
| walk | 1.40 / 27.3 / 5.51 | butterbloxe | 1.77 / 3.7 / 3.72 |
| | | sensbloxx | 4.00 / 0.0 / 10.56 |

Frozen frames is the only measure where all four references agree: 0-4%, against 27-76% for ours.
- butterbloxe has a still camera and still gets 3.7%, because its characters, mouths and on-screen text keep moving.
- The gap is a still *picture*, not only a still camera.

## 3. The 5 biggest gaps (ranked by harm to a phone swiper)

Frame pairs are written `ours | reference`, and each pair carries the same kind of line.

**1. The picture freezes.**
- Frozen frames: ours 27-76% (santa 75.6) vs refs 0-4%.
- Camera measured as moving: ours 17-22% vs gbr 76-96% / gneef 97% / butter 52% (§0).
- Refs with a still camera still change something every frame: expression, gesture, walking toward the lens.
- On the sheets, our frozen shots show three identical frames.
- Pairs:
  - santa 3 (seated talk, 3.1 s, nothing changes) | gneef 30 (seated talk, the expression changes each frame)
  - santa 50 (4.8 s, still full shot) | butter 82 (still camera, boy walks into a medium)
  - santa 15 (still snow-globe insert, 1.8 s) | gbr 16 (clock insert, tilt up)

**2. Broken frames: no readable face.**
- 52% of our shots carry a framing problem, vs about 12% for refs by the same yardstick.
- Our problems:
  - tiny subjects: 18
  - back of a head or a body blocking the view: 17
  - empty, black or lost-subject frames: 9
  - subject cut by the top or bottom edge: 7
  - sign or tag clutter: 7
  - camera inside or against geometry: 3
- When refs shoot over the shoulder, a face is still readable.
- Pairs:
  - santa 42 (camera behind a head, facing a shelf, no face) | gneef 88 (over the shoulder, face clear)
  - walk 26 (subject lost, 2 of 3 frames empty) | gneef 125 (tracking run, subject held)
  - santa 6 (camera passes through a desk) | gbr 19 (clean move along the lockers)

**3. Too many tiny-subject wides.**
- Wide: ours 17% vs gbr/gneef/butter 0-6%.
- Our wides hold HEAD 5: coins wides are static crowd shots (19% of coins), walk wides are side-on tracks (25% of walk).
- sens has 28% wide, but those are moving scenic flights. It is the exception.
- Pairs:
  - walk 4 (side-on crowd, HEAD 5) | gneef 125 (walk, HEAD 20, tracking)
  - coins 95 (high crowd with tag clutter) | gbr 52 (cafeteria crowd, front faces at HEAD 15)
  - coins 21 (crowd under the sign) | gneef 34 (group at the table, HEAD 15)

**4. No close-ups.**
- HEAD>=30: ours 4% vs gbr 28% / gneef 25% (butter 9%).
- Close + face-filling: ours 4% vs gbr/gneef 25-28%.
- HEAD p75: ours 20 vs gbr/gneef 30.
- Pairs:
  - santa 31 (surprised face at 25, hair cut by the top edge) | gbr 27 (shout, face-filling)
  - coins 34 (talk, medium, 25) | gneef 100 (laugh, close, 35)
  - santa 23 (talk, full, 15) | gneef 30 (talk, close, 35)

**5. The camera almost never pushes in (second only to gap 1; see §0).**
- Push-in, measured: ours 4-11% (noise) vs gbr 59-70%, gneef 91%. Big punches seen by eye: ours 2%, gbr/gneef 12%.
- In refs, the pushes land on reactions and emotional lines.
- Our inserts are 15% of shots and 10 of 14 are static; gbr moves 2 of its 4 inserts.
- Pairs:
  - coins 82 (big grin, static) | gneef 129 (look away, push +60%)
  - santa 45 (close reaction, static) | gbr 23 (sigh, push +25%)
  - santa 9 (gift-tag insert, static) | gbr 100 (clock insert, tilt)

What is not a gap:
- **Angle mix** is close (eye 71 vs 70 in gbr/gneef/butter), apart from low angles (4 vs 7).
- **Centring** is close (68 vs 68-69).
- **Median HEAD** for pooled refs (15) equals ours. The gap is in the top quarter, not the middle.

## 4. Targets for our virtual camera

Taken from gbr + gneef + butter (96 shots). n is the number of reference shots behind each line.

| Item | Target | Basis |
|---|---|---|
| Size mix | full 35-45%, medium 25-35%, close + face-filling 20-25%, wide <=5%, insert <=5% | 3-ref: 41 / 30 / 21 / 3 / 5 |
| HEAD, normal talk shot | 15-30 (median 20) | talk n=49, p25-p75 15-25, max 45 |
| HEAD, reaction shot | 35-55 | reaction n=7: 30, 35, 35, 45, 50, 55, 55 |
| HEAD>=30 share | >=20% of shots | gbr 28, gneef 25, butter 9 |
| Talk line | Slow push-in (about 7%/s). Characters must move: gesture, mouth, expression. | §0 (measured) |
| Walk line | Track with the subject, holding HEAD 15-25. Never lose the subject. | n=14: track 8, static 3, push 2 |
| Reaction / emotional peak | Push in, or cut to a close shot | n=7: push 3, static 2, pan 1, unclear 1 |
| Scare | Too few to set a number. Seen: a still shot of the shout, a crash insert, one fast top-down dive. | n=6, all different |
| Reveal | Hold a still wide-full shot (HEAD 10-20) or tilt up from the body to the face or the sky | n=11: static 7, tilt 4 |
| Opening | Too few to set a number. Seen: a wide street with a push or track, or a still group wide. | n=3 |
| Object insert | Too few to set a number. Seen: a tilt across the object, or a still shot under 1 s. Ours run 1-2 s still. | n=4: tilt 2, static 2 |
| Push strength, drift | +5 to +15% size change from start to end | gneef 42, 55, 79, gbr 97 (n=4) |
| Push strength, punch | +25 to +60% | gbr 23 +25, gbr 27 +35, gneef 129 +60 (n=3) |
| Angle mix | eye about 70%, high about 10%, low about 7%, over-shoulder about 8% (face readable), top-down 3% | 3-ref shares |
| Subject position | about 70% centre. Cuts at the frame edge only when on purpose (an exit, or a foreground shoulder). | 3-ref 68 / 22 / 10 |
| Shot length / frozen frames | median 1.0-1.8 s, frozen frames <5% | measured, §2 |

Push strength is a rough figure:
- It is read from the change in face size between the start and end frames, ±10 points.
- Fast pushes in gbr 64/75 and gneef 112 are left out, because they may be cuts.
