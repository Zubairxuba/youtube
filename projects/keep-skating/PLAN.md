# Build plan: Keep Skating ⛸️  (projects/keep-skating)

## 1. Block, arm, length
- B4 arm A (held voice, VoiceStudio LF Young Narrator, tempo 1.06, pause 0.1), slot 2. Voiced 54.8 s, 17 lines, qa_voice all >= 0.93; timeline 57.45 s, 35 beats (force.json, all >= 1.2 s).
- WORKFLOW v4.1: build, take and deliver automatically; advisor rounds capped at 2 (this plan = round 1; the pre-take contact sheet = round 2). Camera/acting v6, no-overlap staging, contact check, as Keep Whistling.

## 2. Set: SH town with a frozen lake (`SH.build{lake = true, sign = "KEEP\nSKATING"}`)
- Same SH ground/houses/church/hill, kept as the **backdrop**. New in SH: an ice sheet over the snow front of the town (x -90..90, z 24..120, y 0.9, translucent blue-white, Glass-like), a snow shore bank along z 21, a boat shed + dock, pines on the far shore, a rule sign on a post at the shore (z 22).
- Cameras stand on the lake and look **toward -z** (town, church, hill behind the skaters); the lake side (+z) is never shot except as a short sunset sky. Skaters travel along x.
- Under the ice: the Shadow (Drift-like part set "Shadow": long dark ellipsoid ~40 studs, two big eyes with lids, one pale pupil each) 2.2 studs under the ice, plus a deep-blue water slab so it reads as under glass; Fish (goldfish: orange body, tail, eye) and the Lump (round clear ice ball, Glass, radius 1.2) at the end, props placed per frame by SKM.
- Cracks: a pool of 60 thin white/blue-black ice "scratch" parts (Fx pool style) that grow from a blade point; cracks race by story time. Blade props under every skater's feet (two thin dark parts per skater, placed from the feet each frame).
- Light: **day** (cold bright blue sky, low sun, hard shadows) lines 1-14, **dusk** at line 15-16 (warm low sun, the melted lake), **cold blue night-ish** at 17 (the cracks are back, nobody skating). Brightness target: day output mean 60-80 (assembled at a measured gamma; screen take renders ~20% darker), faces >= 90.

## 3. Cast
| Actor | Role |
|---|---|
| Sam | hero, boy skater (new pose set `skate`: lean forward, one leg back; cadence 0.5 so feet move while he glides) |
| Dad | scoops Sam away (3), the ice splits in front of him (10), skids still (13) |
| Grandpa | tells the rumour (5), on the shore bench |
| Mailman | Otto (old coat) + blue mailbag + cap, skating with a letter (4) |
| Crowd | Mom, Leo, Juno, Whip, Grey: skating loops / skidding still |
| Shadow, Fish | props (above) |

## 4. Shots (38 beats; force.json sets the cuts)
Every shot: pan, truck, dolly or tilt; a skater travels through the frame; the town/church is always behind.
| Line | Beat: who does what | Move |
|---|---|---|
| 1 (3) | 1.1 the rule post `NEVER STOP SKATING` as Sam glides past it; 1.2 skaters loop across the lake, one stands still, ice opens under his feet (a gap, a splash); 1.3 Sam skates on | TRUCK, DOLLY out, LEAD |
| 2 (3) | 2.1 Sam stops, kneels to tie his lace; 2.2 crack races across the ice at his boot; 2.3 skaters spin past | TRUCK, TILT down, PAN |
| 3 (3) | 3.1 Dad skates up behind him; 3.2 "Never stop!", scoops him; 3.3 they glide off | TRUCK, DOLLY with, LEAD |
| 4 (2) | 4.1 wide of the whole town skating; 4.2 mailman skates by with a letter | PAN, TRUCK |
| 5 (2) | 5.1 Grandpa on the shore bench raises a finger; 5.2 a dark shape drifts under the ice | DOLLY in, TILT down |
| 6 (2) | 6.1 the shadow slides under Sam's skates (long, church scale); 6.2 it keeps pace | TILT down + TRUCK |
| 7 (2) | 7.1 two eyes open under the ice; 7.2 they blink at him | DOLLY in, TILT |
| 8 (2) | 8.1 Sam yells and points at the shore; 8.2 the town turns and skates after him | DOLLY, PAN |
| 9 (2) | 9.1 the town speeds up; 9.2 the shadow races beneath | TRUCK, TILT |
| 10 (2) | 10.1 cracks shoot from the blades; 10.2 the ice splits in front of Dad | TRUCK, DOLLY |
| 11 (3) | 11.1 Sam sees; 11.2 cracks start at the blades, shadow is not even there; 11.3 hold | TILT down, TRUCK |
| 12 (2) | 12.1 he digs the blades in front of the crack; 12.2 it stops at his toe | DOLLY in, TILT |
| 13 (2) | 13.1 "Freeze!"; 13.2 the whole town skids still | TRUCK, PAN |
| 14 (1) | 14.1 the shadow circles once and swims away under the ice | TILT + TRUCK |
| 15 (2) | 15.1 spring: the lake melted, water and grass, Sam and Grandpa on the shore; 15.2 they find the lump | PAN, TRUCK |
| 16 (2) | 16.1 truck past the clear lump: the goldfish looks huge through it; 16.2 beside it, thumb-size, Sam's thumb for scale | TRUCK past the lump, DOLLY |
| 17 (3) | 17.1 winter again, crack spreads under the empty ice; 17.2 the skates lie on the shore; 17.3 a crack runs by itself, long hold | TILT, PAN, DOLLY out |

## 4b. Review round 1 (advisor) fixes applied
- Ice: Ice/SmoothPlastic with Transparency (never Glass); snow ground shortened to the shore (z 21); dark water slab under the ice; Shadow 0.5 studs under the surface. One still at eye level, 10-14 studs, FOV 50, 9:16 before any lines.
- Every crack in lines 1-13 starts at a blade; line 17 is the only crack from nothing. NO still skater falls through (old 1.2 dropped). Line 2: skaters spin past, crack trails their blades, reaches his boot. Frame 1: Sam + sign + a crack trailing a blade.
- Cuts: force.json -> 35 beats, none under 1.2 s (plan table is per line; beat splits follow force.json).
- Sign text `KEEP\nSKATING` (= title). Mailman = Otto. Snow emitter off in spring (15-16), on at 17. Spring is a warm day, no dusk. Blades in the body-contact pass, not the set pass.
- Shadow scale read: it passes under 3+ skaters at once; church behind. Under-ice beats are tilts from Sam's skates down. Drift/DriftRoot reuse for the Shadow (eye parts rotated so local Y is the visible height).
- Character fix this session: skates + skating pose (log). Brightness target: day snow/ice exterior output ~88-90 with faces >= 90 (as Shoveling/Knitting), measured with luma.py.

## 5. Risks
- Ice must read: translucent ice + dark water + the shadow visible through it; check one still before writing the lines.
- Skating glide with moving feet: cadence 0.5 + lean; never slide a standing pose.
- Contact: skaters pass within 2.5 studs; staging by lanes (z) 5 apart; contact check stays on (props + blades are counted).
- Twist shot 16: fish huge only inside the lump, small beside it: one truck, scale switch on the cut.
- The cracks as parts on the ice: Z-fighting at ice height: ice top at 0.9, cracks at 0.95.
- Not an empty side: shots face -z (town) always; lake wides face the town.
