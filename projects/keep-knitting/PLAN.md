# Build plan: Keep Knitting 🧶  (projects/keep-knitting)

## 1. Block and arm
- B4 arm A (held voice: VoiceStudio LF Young Narrator, tempo 1.06, pause 0.10), slot 3. Voiced: 50.6 s, 15 lines, qa_voice all >= 0.93.
- **First video in camera/acting v6** (user 2026-12-10, after rating Keep Shoveling 4/10: "no character movement, characters just in front of the screen acting; add pan, truck, dolly, tilt"). So the build starts with a **style sample: lines 1-3 (0-10.6 s)** for the user to rate before the full build.

## 2. v6 grammar (what changes from Shoveling)
- **Characters travel.** Every beat has someone going somewhere: Sam walks the street knitting, the dog runs past, Mom runs in, people haul the scarf, the ball rolls, the cat trots. Feet step whenever the root moves (walk key), no sliding. Nobody stands facing the lens just gesturing; a standing beat is only allowed as the payoff after a move (still13-style).
- **Every shot has one motivated camera move**, chosen from four, all at eye level, FOV 50:
  - TRUCK: the camera travels sideways with a walker (follows the head, offset toward +z, background slides past).
  - DOLLY: the camera moves in (or out) along its view, 12 -> 8.5 studs, on a reaction or a reveal.
  - PAN: the camera stays put and turns to follow a moving thing (dog, thrown ball, the cat).
  - TILT: the camera stays put and tilts up from Sam to something tall (the cat's head, the frost climbing the window).
- Kept from v5: the hero readable and near centre (the 9:16 strip), normal lens, a cut about every 2 s, real world, one hero (Sam), no aerials / POV / cameras inside props, no glitches, no overlaps.
- Camera keys are written as `{u, from, to}` pairs per beat (the existing `shot()` format); helpers `truck(n, d, side)`, `dolly(n, d0, d1)`, `pan(pos, fromAim, toAim)`, `tilt(pos, low, high)`.

## 3. Set (reuse SH, re-dressed as module `KN.lua` built from SH)
- The SH snowy street: Sam's porch (x 0), Leo (-26), Sage (36), Rose (60), Blue (-78), lamps, pines, the hill road to the 3x house on the plateau, which becomes **Grandma's house** (the cat's home) at the top of the street.
- Removed: the Drift, the giant, the church bell gag (the church stays as the size reference for the cat).
- New: **the Scarf**, a red/cream striped knitted band, 0.9 high, at Sam's chest height (y 3.6) on short posts, running the whole street from Sam's needles to the far end (x -110). Built from 1-stud segments so it can **slide** (unravel toward the cat) as a pure function of time, and **tighten** (rise and straighten).
- **Frost**: a white-blue frost panel on Sam's front window that grows from one corner (scale by time); later on every window.
- **The Cold**: a low white fog bank with ice glints beyond the end of the scarf, pushing in when the gap opens (14).
- **Porch sign**: "KEEP KNITTING" (signBoard with a text parameter) over Sam's door; a DAY 100 board stays ("winter for a hundred years").
- Light: overcast day as Shoveling's final look (ex -0.7, fill 0.9, Neon grey sky deck); target output mean 80-90 at gamma 1.12.

## 4. Cast and props
| Actor | Outfit | Role |
|---|---|---|
| Sam | yellow jacket, as every video | hero, knits while walking |
| Mom | pink cardigan | catches the loop with her teeth; throws the giant yarn ball |
| Grandma | grey shawl, glasses (Grandpa's rig, new outfit) | at her open window at the top of the street; whistles |
| Leo, Dad, neighbours | as before | knit along the scarf (crowd of 4-6 in two beats, never overlapping) |
| Dog | Biscuit from SW | runs past on line 2 |
| The Cat | new: blocky ginger cat, church height (~30 studs sitting), eyes and paw animated | at the far end, unravels the scarf with one paw, chases the ball, trots home |
- Props: two needles per knitter (hand-attached, along the forearm, z axis like the shovels), loose loop (a dangling scarf segment), the Big Yarn Ball (8-stud sphere, rolls along the road), chimneys that shake loose (11).

## 5. Shot list (28 beats target; ~2 s each). Sample = lines 1-3 in detail.
| Line | Beats: who does what | Camera move |
|---|---|---|
| 1 (0-3.8) | 1.1 Sam walks screen-left along the street knitting, the scarf streaming from his needles, KEEP KNITTING sign passing behind; 1.2 the scarf runs off down the street into the grey fog at the end (the Cold) | 1.1 TRUCK with Sam (8 studs to the side), 1.2 PAN along the scarf from Sam to the fog |
| 2 (3.9-8.2) | 2.1 the dog runs past toward Sam, he lifts one hand off the needles to wave, a loop drops and dangles; 2.2 frost crawls across his front window behind him, he turns to it | 2.1 DOLLY in on Sam as he waves (12 -> 9), 2.2 TILT up from the dangling loop to the frosting window |
| 3 (8.3-10.6) | 3.1 Mom runs in from screen-right, grabs the loop in her teeth, knits it shut, the frost stops and recedes | 3.1 TRUCK with Mom running in, settling on the two-shot |
| 4-6 | winter 100 yrs (DAY 100 board as Sam walks past it), Grandma at her open window up the street, the wool goes tight and tugs in Sam's hands (he is pulled forward two steps) | truck, dolly, dolly-in on the tug |
| 7 | Sam looks down the street: the cat behind the church, paw on the scarf | TILT up from Sam to the cat's head (the reveal) |
| 8-9 | Sam yells; the whole street knits faster, the cat pulls harder (scarf slides, everyone dragged) | truck along the knitting crowd; pan to the paw |
| 10-11 | the street slides toward its paws, chimneys shake loose and fall | truck with Sam being dragged; tilt down a shaking chimney |
| 12-13 | Sam screams the idea; Mom throws the giant ball down the road | dolly-in; PAN with the ball rolling |
| 14-15 | the cat chases it, the Cold creeps in through the gap: just snow; Grandma whistles, the cat trots home up the hill to her porch | pan with the cat; truck with Sam walking into soft snow; final tilt up to the cat on Grandma's porch |

## 6. Risk check
- Walk without stepping feet = sliding: every travelling actor gets `walk = 1` keys; check on 3 stills mid-walk.
- Moving camera through props: each move is checked at u = 0, 0.5, 1 against the set (raycast from the aim to the camera, as CAMKEY clear=1).
- Hero off-centre during trucks: the camera follows the head; offsets only along the view's side axis.
- Overlaps (Sweeping rule): crowd stands 2.5+ apart along the scarf; Mom stops 2.5 from Sam; `[OVERLAP]` check stays on.
- Prop axis (Shoveling lesson): needles, ball and loop built around their origin with the long axis along z.
- Last shot checked in Play with `go <t>` + screen capture, not only rehearsal stills (Shoveling lesson).
- Cost: max 2 advisor rounds (this plan = round 1; the full-build contact sheet = round 2). The sample is judged by the user.

## 7. Length and take
- 15 lines, 50.6 s voice, ~52 s video; take 58 s.

## Review log
- Round 1 (advisor): NOT buildable as written, 6 fixes, all applied: walking verified (B3A swings hips +-26 deg; added a `cad` step rate for Mom's run), 3/4 lead instead of profile trucks (Sam walks +x, the scarf trails back to the Cold, which is in frame by 1.5 s), cameras follow the ROOT at a fixed height (no step bob), one move per beat, the sample built inside SH (no fork), sample delivered as video (Roblox MCP video_capture, 30 fps, 2048x976). Sample: motion 7.14 / frozen 2% (Shoveling: 2.84 / 5%).

## Open issues

- Sample v1 user feedback (2026-12-10): "very low class assets", "characters and assets should not overlap". Round 2 (advisor): store/generated assets for hero props; add an automatic prop-vs-body and body-vs-body contact check; zero contacts gates the sample. Applied:
  - Dog = Creator Store Beagle mesh (cube3D, 83287164348174) with a bounce-trot; the box dog and legs are gone. The store TabbyCat/YarnBall turned out to be placeholder boxes and were deleted; generate_mesh failed once (download error).
  - Frost = store decal "Window Frost" (image 19514583); the Cold = translucent wall + rolling smoke-particle mist.
  - SHM contactStep (GetPartsInPart every 0.1 s of story time; story.contactOK whitelists hands on needles, loop in Mom's teeth). First run logged ~300 contacts (dog turned sideways through Sam, ground yarn under his 1-stud feet, Mom's arms in his, knitted rows in his jacket); fixed to 0.
  - Sample v2: 0 contacts, motion 7.82 / frozen 4%.
