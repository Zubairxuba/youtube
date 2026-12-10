# Build plan: Keep Whistling 😗  (projects/keep-whistling)

## 1. Block, arm, length
- B4 arm B (VoiceStudio LF Young Narrator, tempo 1.16, pause 0.06), slot 1. Voiced 52.6 s, 16 lines, qa_voice all >= 0.93; timeline 55.75 s.
- WORKFLOW v4.1: build, take and deliver automatically; advisor rounds capped at 2 (this plan = round 1; the pre-take contact sheet = round 2).
- Camera/acting v6 as Keep Knitting (characters travel, one motivated move per shot: lead, truck, dolly, pan, tilt; FOV 50, eye level, hero centred in the 9:16 strip). Reuse the Knitting kit wholesale: SHM, smoothFill keys, contact check + setCheck, capture in halves with `go <s>`.

## 2. Set: SH street at NIGHT, built with {whistle = true, sign = "KEEP\nWHISTLING"}
- Same snowy street. The house with the open lit window room (Rose's, window centre x 64.6, y 7.2) becomes **our house**: the toddler brother stands at the lit window. The rule sign moves onto this house (opts.signAt) so line 1 shows sign + window + lamps.
- The old box lamps are deleted; **14 lamp creatures** replace them along both sidewalks (house side z 1.5, far side z 22, x -50..80).
- Lamp creature (one model, reused): a generated Victorian lantern head (generate_mesh, black iron + glass) with a Neon bulb ball + PointLight inside; a dark-iron pole of 5 cylinder segments (2.2 studs each, total ~11), a round cast base. Built as one chain `Chain_Lamps` (attributes i, L, k) so every segment is placed per frame: the pole bends as a smooth arc (bend angle split over the segments), the head pitches/turns (sniff = small fast nods), glow brightness per lamp. Pole pulled out of the ground = base lifts, snow puff burst. Walking = Pixar hop (base up/down 1.2 studs, tilt forward), bobbing heads = rhythmic nods.
- Taken-boy flashback: a sepia look (light keys: saturation -0.8, warm tint) on line 4 only.
- Light: night (new SHM light field `ck` = ClockTime; 0.5 = deep night with stars), cool blue ambient, the lamps' warm glow lights the faces (CamFill fill 0.9). Line 14-15 morning (ck 7.5, warm low sun). Line 16 night again. Targets: night output mean 35-60, faces >= 90.

## 3. Cast
| Actor | Model | Role |
|---|---|---|
| Sam | Sam (yellow jacket) | hero, whistles while walking (new face preset `whistle`: small round O mouth) |
| Mom | Mom | whistles the lamp back up; "Whistle louder!" |
| Baby brother | Pip (4.1 tall, green hoodie), on a step behind the lit window (h 3) | can't whistle: blows a raspberry, giggles |
| Grandpa | Grandpa | walks the street remembering; hugs his brother at the end |
| Little brother (Bro) | LilBro + Otto's flat cap | taken in the flashback, comes back not one day older |
| Crowd | Dad, Leo, Juno + Otto, Whip, Grey (old coats, line 14 only) | whistle in a line (5 studs apart); wake up yawning in the snow |

## 4. Shots (34 beats, force.json sets the cuts)
| Line | Beat: who does what | Move |
|---|---|---|
| 1 | 1.1 Sam walks the night sidewalk whistling under the lamps; 1.2 the lamp he just passed turns its head after him; 1.3 it bends low over the empty spot behind him | 1.1 LEAD (dolly back ahead of him), 1.2 TILT up from Sam to the turning head, 1.3 PAN after the bending head |
| 2 | 2.1 he walks, stops, sneezes (ACHOO pose); 2.2 the lamp above creaks down; 2.3 its head sniffs his hair, he freezes | 2.1 TRUCK then stops, 2.2 TILT up, 2.3 DOLLY in |
| 3 | 3.1 Mom runs out of the house whistling up into the bulb, the lamp snaps back up; 3.2 she walks Sam on, wagging a finger | 3.1 TRUCK with Mom, 3.2 DOLLY out |
| 4 (sepia) | 4.1 Grandpa walks past an old lamp; 4.2 flashback: Bro walks along whistling, stops, scratches his head (forgot the tune); 4.3 the lamp bends over him, he is gone, his cap drops | TRUCK, TRUCK, TILT down |
| 5 | 5.1 every lamp's head turns, one after another, toward our house | PAN along the row |
| 6 | 6.1 Pip at the lit window; 6.2 he tries to whistle, blows a raspberry | DOLLY in, TILT up from Sam |
| 7 | 7.1 Mom runs into the street yelling; 7.2 neighbours run out of their doors whistling into a line | TRUCK, TRUCK along the line |
| 8 | 8.1 the lamps blaze brighter; 8.2 a lamp yanks its pole out of the snow (snow burst); 8.3 more pull free | TILT up, PAN, DOLLY out |
| 9 | 9.1 the lamps hop down the street at us; 9.2 Sam backs to the house under the window | DOLLY back, TRUCK |
| 10 | 10.1 Sam sees the heads bob; 10.2 heads bob in rhythm; 10.3 the lamps dance (sway and hop in sync) | DOLLY in, PAN, TRUCK |
| 11 | 11.1 Sam turns to the line and shouts; 11.2 he walks toward the lamps whistling slowly, hands conducting | TRUCK, DOLLY with him |
| 12 | 12.1 the lamps sway slower; 12.2 they lie down in the snow one after another | PAN, TILT down |
| 13 | 13.1 Pip giggles at the window; 13.2 the nearest lamp under the window dims and nuzzles, Sam pats it | DOLLY in, TRUCK |
| 14 (morning) | 14.1 a bare pole with no lantern; 14.2 the row of empty poles; 14.3 Otto, Whip, Grey sit up in the snow, stretch, yawn | TILT down, PAN, TRUCK |
| 15 | 15.1 Grandpa hurries up the street to Bro; 15.2 they hug | TRUCK, DOLLY in |
| 16 (night) | 16.1 one lamp still standing at the street's end, head turned to our house; 16.2 it leans over the baby's window, glow on the glass; 16.3 Pip looks up into the light; Sam below looks up | DOLLY in, TILT up, slow DOLLY in to the end |

## 5. Risks
- The lamp is the villain: if it reads as a box on a stick the video fails. Generated lantern head + iron pole + base; check one still before building shots.
- The sniff over Sam's head: head stays >= 0.6 studs above his hair (contact check covers chain parts? no: chains are not in contactStep; add `Lamps` parts to the contact pass or keep a 1-stud margin by design and still-check 2.3).
- Flashback must read as the past: sepia look + the boy's cap; Bro wears the same cap in 15.
- Pip in the window: face readable at night (room PointLight + CamFill).
- 14 lamps x 7 parts = ~100 chain parts per frame: cheap.
- Hop walking with no feet: base bob + forward tilt, never sliding.
- Morning wake-up people: Otto/Whip/Grey lie in the snow where lamps lay (h -0.6, pitched back) then sit up (pose keys).
