# Build plan: Keep Pedaling 🚲  (projects/keep-pedaling, WORKFLOW.md §4 step 1)

Script `script.txt` (approved 2026-12-08): 15 lines, 211 words. Voice done (VoiceStudio, tempo 1.03): speech 54.3 s, timeline 56.99 s = 1710 frames, about 233 words/min incl. pauses.
Look approved by the user 2026-12-09 ("go ahead"): `reference/visual_gap_2026-12-08/pedaling_looktest.jpg` (stills 1-4). Set module `roblox/src/B3B.lua`.

## 1. Block and arm (gate.py)
- **B3 (ride stories), slot 1 of the day's three**, arm B, one arm vs the 58.3% baseline. Held: voice, classic cast, Sam's hero look, bold faces, no captions.
- Told in near silence (script: "we ride without a sound"): the only sounds are a bike-chain tick, the Mouth's own noises, and ONE bell. No loud machine bed, no wind bed.

## 2. World (B3B, built in the look test; Step 2 adds the play state)
- One road high above a cloud sea: arm A (+z) from the Mouth, a hairpin (radius 70) at z = 500, arm B back at x = 140 past the Mouth's flank and the tail tip. 200 bikes (one bike from parts, cloned), real avatars seated on them.
- The Mouth (no eyes) and its long fat tail are built from parts and move on the client. Light: `morning` the whole video (a bright sky story; faces readable); no night.
- The road behind the Mouth is removed as it advances (the Mouth is eating it). No floating counters; the rule sign "KEEP PEDALING" travels with Sam (his road distance plus a fixed offset) in 1.1 and 15.3, the Mouth never drives through it.

## 3. Cast
| Actor | Look | Role |
|---|---|---|
| Sam | hero look, green bike | narrator, rides in the back row, takes the bell, leads the loophole |
| Dad | Cast "Dad", teal bike | whispers the plan, grabs Juno's handlebars |
| Juno | Cast "Juno", pink bike, bell on the bar | will not take off her bell, slides toward the Mouth |
| Baker | Cast "Baker" | the rider who stops pedaling in line 1 (the rule shown) |
| Crowd | 196 other avatars on 196 bikes | the two hundred |
| The Mouth | eyeless red head, lips, teeth, tongue; tail 400 studs | villain |

## 4. Motion (new `roblox/src/B3BM.lua`, client only, a pure function of story time; rigs, key lists and clock from B3A)
- **Formation.** Sam's road distance `u(t)` is a key list (jumps allowed at cuts); every bike sits at u + its row offset and lateral lane, so rows follow the road round the hairpin. Sam and Baker, Dad, Juno have their own row-offset and lane key lists (Sam goes back row -> front in 12.2). Wheel angle = distance / wheel radius, crank = half the wheel turn + a phase per rider, legs solved from the crank (two-bone solve, joint angles from the rig attachments, not guessed), hands fixed on the bars.
- **The Mouth:** key list `{u, s, jaw, tongue, yaw, gulp, eaten}`. Lips plane trails Sam's row by a gap; `s` 1 -> 2 in line 7; jaw opens and snaps; tongue licks; burp puff; yaw whip in line 13; `eaten` 0 -> 1 in line 14 (tail balls vanish from the tip, head shrinks to the lips). The deck and piers behind its lips are hidden.
- **The tail:** 90 balls on a spline from the head's rear; the last control points blend to the lips during the whip (it listens to the bell, then curls round to its own mouth).
- **Props:** bags, boots, lunch boxes thrown on arcs into the throat (line 6); crumbling edge chunks (line 9); burp puff (line 8); dust where the jaws snap.
- **Faces:** every mood drawn once on its own plate and only moved (`P.face`, actor key `mood=`, never `face=`); a mood change on a cut is shown 0.1 s BEFORE the cut. Sign font preloaded before frame 1.
- Hand and leg poses are solved from the rig (grid search / two-bone), not typed by hand.

## 5. Shot list (HEAD = head share of the 9:16 frame height; W = wide). Cut times: `force.json`. Review round 1 fixes applied (see log).
Baker (the stopper) rides in the BACK row next to Sam, so his bike is the one the lips reach.
| Line | Shots (who does what) | HEAD |
|---|---|---|
| 1 (0-4.8) | 1.1 (0-0.95) approved opening, pushing in: Sam face-on, the sign above him (it travels with Sam), the Mouth behind him; 1.2 (-1.9) high three-quarter SIDE wide: the lips over the deck edge, chunks of deck breaking off into the mouth, no road behind it, 200 bikes streaming ahead, all in one frame; 1.3 (-3.0) low: wheels and legs turning together, chain ticking; 1.4 (-4.0) low three-quarter side on the back row: everyone pedals, Baker's legs freeze on "stops", the others pull ahead, he drifts back with the lips in the same frame; 1.5 (-4.79) same side, about 1 s: his bike rolls into the lips and the jaws shut on "dinner" | 20 / - / - / - / - |
| 2 (4.8-9.3) | 2.1 the Mouth's smooth red forehead and no eyes, pushing in; 2.2 the eyeless head sways left then right, tongue out, snapping at empty air (blind searching); 2.3 W high: it chases, the long fat tail trailing in the clouds; 2.4 tail close, its tip flicking | - |
| 3 (9.3-13.7) | 3.1 riders pedal with lips pressed shut, one finger to the lips, silent; 3.2 Sam glances sideways, worried; 3.3 Juno, chin up, bell on her bar; 3.4 (12.6-13.7, "will not take off her bell") Dad's hand reaches for the bell, Juno yanks her bar away, the bell large in the foreground | - / 40 / 45 / - |
| 4 (13.7-16.7) | 4.1 Juno's thumb rings the bell (the bell shakes), the Mouth turning toward her in the same frame; 4.2 low: jaws snap shut a hand's width behind her back wheel (wheel and teeth in one frame); 4.3 Juno grins, the teeth clacking behind | 35 / - / 40 |
| 5 (16.7-18.4) | 5.1 Dad close, finger to his lips; 5.2 (17.6-18.4, "fill it up") Dad lifts a lunch box and mimes tossing it at the maw, Sam looks from the box to the maw | 45 / 30 |
| 6 (18.4-21.3) | 6.1 hands grab a lunch box, a boot, a bag; 6.2 W: dozens of things arcing from the crowd into the Mouth; 6.3 low in front of the throat: boots and bags falling in | - |
| 7 (21.3-24.1) | 7.1 the throat gulps (the whole head squashes); 7.2 the tongue licks round the lips; 7.3 the same riders in front, the Mouth behind swelling to twice the size | - |
| 8 (24.1-26.4) | 8.1 burp: a cream puff blasts out over the riders, who duck and flinch; 8.2 W behind: the Mouth lunges at double speed, riders pedal hard | 30 / - |
| 9 (26.4-29.8) | 9.1 low: Juno's back wheel on the road edge, a chunk crumbling away; 9.2 (27.5-28.6) Juno's scared face, the maw growing behind her; 9.3 (28.6-29.76) W: her bike slides off sideways and back toward the teeth (lands on "sliding" 28.98 and `slide9`) | - / 45 / - |
| 10 (29.8-33.1) | cuts 29.76 / 30.8 / 31.6: 10.1 Dad's hand clamps her handlebar (hand and bar in one frame); 10.2 Dad and Juno side by side, pulled along; 10.3 (from 31.6, the jaws open at `open10` 31.77) the Mouth opens wide over both: Dad and Juno whole in the lower third, the jaws filling the rest | - / 35 / - |
| 11 (33.1-37.2) | 11.1 from behind the riders: the road ahead curls away in the hairpin; 11.2 top-down: the hairpin, the tail tip beside the far arm (approved still 4); 11.3 the tail tip beside the road edge, close; 11.4 Sam looks at the bend, then at the bell | - / - / - / 40 |
| 12 (37.2-42.7) | 12.1 Sam's hand snatches the bell off Juno's bar (hand and bell in one frame); 12.2 W low, follow: Sam moves up from the back row to the front, overtaking riders, round the bend; 12.3 both arms of the road in frame: the teeth snap at Dad's and Juno's back wheels on arm A while Sam passes on arm B; 12.4 Sam rings the bell, his face, the bell and the tail tip in one frame; 12.5 the tail tip perks up toward the sound | - / - / - / 35 / - |
| 13 (42.7-46.1) | 13.1 (-43.8, "heard dinner") the lips and tongue perk toward the ring, no head swing yet; 13.2 W (from "whipped around" 43.85): the head swings away from Dad and Juno at its lips and whips round over the road; 13.3 the jaws clamp the tail tip, Sam riding clear in the same frame | - |
| 14 (46.1-51.4) | cuts 46.13 / 46.88 / 47.6 / 48.6 / 49.7 / 51.37: 14.1 chewing the tail, tip going in; 14.2 (on "swallowed" 46.81) a bulge travels down the tail; 14.3 the 11.2 top-down hairpin with the tail half gone (the proof it eats itself); 14.4 only the head left, still chewing; 14.5 (49.8, "pair of lips") nothing but surprised lips hanging in the sky | - |
| 15 (51.4-57.0) | 15.1 the lips, riders cycling past; 15.2 three-shot: Dad, Juno and Sam grin at each other; 15.3 REVEAL mirroring frame 1: Sam face-on, the sign above him (it travels with Sam), the lips where the Mouth was; 15.4 W: the road, 200 bikes, the sky; 15.5 the sign close on the lips | - / - / 31 / - / - |

- First 10 s: cuts about every 1 s; the threat (Mouth) in frame 1; the rule is shown by action (1.4-1.5: the rider who stops is eaten). Wides: 1.2, 2.3, 6.2, 8.2, 9.3, 11.2, 12.2, 13.2, 14.3, 15.4. Inserts: 3.4, 6.1, 10.1, 12.1.
- Every cause and effect shares a frame: stopped bike and lips (1.4-1.5), jaws and wheel (4.2), the doubled Mouth behind the same riders (7.3), Dad and Juno under the jaws (10.3), bell and tail tip (12.4), jaws and tail tip with Sam clear (13.3).
- Sound off: the Mouth never reads as a bite without the closing jaws visible; the rule needs 1.4-1.5; the hairpin needs 11.2 and 14.3.
- 54 shots over 57 s, median about 1.0 s.

## 6. Risks and checks
- **Frame rate**: 200 bikes with riders ~ 50 parts each moving; measured in rehearsal 1 with Studio in front and the screen unlocked (`CGSSessionScreenIsLocked`). Fallback: far rows culled by distance, fewer real avatars.
- Frames 0-1 black in Rocking: find the cause, else hold them (`repairs.json` [[0, 2]]).
- Cameras placed with `scrub.py` (frozen story, live head positions) before the first full pass; first AND last frame of each shot. A push-in with a far aim point uses k about 0.99.
- Blank first frames: see §4; `cutsheet.py` after the take, first frame of every shot at full size; read tile labels twice before writing `repairs.json`.
- Faces: stills (front and three-quarter, mouth shut and open) to the user before the first take.
- At most 3 rehearsal passes. Fresh "ready" before every take. Never upload.

## 7. Length and sound
- 57.0 s. One take about 64 s plus idle.
- Sound (near silence): a bike-chain tick bed (the generated `chain` and a Sonniss ratchet/click) that stops at "stops" and returns; Mouth noises (gulp, lick, burp, crunch, bite) from owned `sfx_library/sonniss/` and `studio/sfx/`; ONE bell (`bell`), heard at `ding4` (Juno's thumb, 4.1) and at `ring12`; no ring at `bell3`; `dinner1` is a `bite`; no whoosh at `bent11`; nothing downloaded without telling the user. Score: a thin original music-box pulse only under lines 11-15, silence before the bite.

## Review log
- Round 1 (Opus, 2026-12-09): NOT APPROVED, 10 fixes, all applied: Baker in the back row and 1.4-1.5 on a low side view; sign travels with Sam, HEAD target for 1.1 is 20 (Sam's head in the approved still); 1.2 high side wide; 2.2 blind sway and snaps; 3.1 shut lips and a finger, 3.4 bell yanked away; bell3 and bent11 sounds dropped, dinner1 is a bite; 5.2 lunch-box mime; 8.1 duck and flinch; 9.2/9.3 swapped; line 10 cuts 29.76/30.8/31.6; Sam's own row offset in 12.2; 12.3 both arms; 13.1 perk, 13.2 swing past Dad and Juno, 13.3 Sam clear; line 14 cuts, bulge key, 14.3 top-down; 15.2 three-shot, 5th shot in line 15.

## Open issues
- §5.0 main face >= 30% of frame height is met in frame 1 by the Mouth's teeth filling the frame, not by Sam (head about 20% in the approved still).
- The bulge needs a `bulge` key (ball-radius bump moving along the tail).
- Fps with 200 moving bikes is unmeasured.
