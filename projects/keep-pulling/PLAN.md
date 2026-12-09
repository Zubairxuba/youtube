# Build plan: Keep Pulling ☀️  (projects/keep-pulling, WORKFLOW.md §4 step 1)

Script `script.txt` (approved 2026-12-09, batch 2): 16 lines, 209 words, ~57 s. Title `Keep Pulling ☀️`. Voice not yet made.
NOT used: `script_draft.txt` / `title_draft.txt` ("Never Let Go Of The Rope", new line 1). Uncommitted, unapproved; `script_original.txt` equals `script.txt`. Ask the user which line 1 stands before voicing.

## 1. Block and arm (gate.py)
- **B3, arm B, slot 3**, one arm vs the 58.3% baseline: 45-60 s, one moving outdoor ride set, a crowd, one big threat, a reveal that flips the story.
- Held: voice (VoiceStudio LF Young Narrator, tempo 1.06), classic blocky cast, Sam's hero look and faces, no captions, camera v4, wide readable cameras ([[wide-readable-cameras]]).

## 2. Set and light (lean: reuse first)
- Road + crowd + rope pull: `B3P` (uphill road, ~230 avatars + stand-ins, heave motion in `B3A`) and the rope-through-crowd of `B3R`. New and small, one module `roblox/src/B3U.lua`: the SUN (R27 sphere, orange, two eyes, mouth that grins/laughs, glow), a thick rope from the sun back through the crowd, the KEEP PULLING gold sign (copy of B3P's), the square at the top (oak, 6 houses that can catch fire, cobbles), the dark below the road edge, stars.
- Looks: `morning` lines 1-6 (bright), `noon` 7-11 (sun huge and close, hot), `dusk then night` 12-16: the dark below is cool and still, lights come out on the last line. Faces filled (CamFill).
- **Gate before any build: a look still the user approves** (as for Pushing, Rocking, Dancing). Studio MCP is not connected in this chat (reconnect with /mcp).

## 3. Cast and props
| Actor | Look | Role |
|---|---|---|
| Sam | hero look + BoldFace.HERO | narrator, lets go, yells the plan, swings the axe |
| Dad | existing Dad | digs in heels, will not move |
| Grandpa | existing grandpa cast, axe | sharpens the axe; "Told you" |
| Crowd | 5 front pullers + ~230 avatars + stand-ins | the town |
| Sun | sphere + eyes + mouth | villain (grins at 0:20, laughs) |
Props with text: gold KEEP PULLING sign (FM_SIGN). FM marks: FM_ROPE, FM_AXE, FM_OAK.

## 4. Shot list (HEAD = head height % of frame; W = crowd wide)
| Line | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | crowd hauls the sun uphill on one rope; Sam leans on it | 1.1 opening: Sam face-on mid-heave, sign + sun above, rope taut, pushing in; 1.2 W behind the crowd up the rope to the sun; 1.3 sun low, eyes shut, dark behind it | 20 |
| 2 | Sam lets go, scratches nose; the sun rolls back | 2.1 Sam's hand leaves the rope, scratches nose; 2.2 the rope slackens, sun rolls (side, wide); 2.3 Sam's shocked face | 35 |
| 3 | Dad digs in, drags it up | 3.1 Dad's heels in the dirt; 3.2 the sun creeps up, low angle | 30 |
| 4 | no night in a hundred years | 4.1 W high: the road, the sun, the day sky | - |
| 5 | Grandpa sharpens axe, crowd laughs | 5.1 Grandpa at a whetstone; 5.2 laughing crowd over his shoulder | 25 |
| 6 | shoes melt, rope smokes | 6.1 Sam's shoes bubble (insert, close low); 6.2 rope smoking, sun huge | - |
| 7 | the sun grins | 7.1 sun face fills the sky, eyes open, grin (react, from below) | 40 |
| 8 | "Tie it to the oak" | 8.1 Sam yelling, pointing at the oak (react); 8.2 the oak in the square | 50 |
| 9 | 300 haul it up and loop the oak | 9.1 W the crowd hauling to the square; 9.2 rope loops round the oak (side) | - |
| 10 | the sun laughs | 10.1 giant mouth opens (react, low) | - |
| 11 | roofs catch fire | 11.1 W the sun among the houses, roofs burning; 11.2 Sam small, the glow on his face | 20 |
| 12 | the dark below, cool, a bed | 12.1 high over the road edge into the dark, cool blue (the only calm shot) | - |
| 13 | "Cut the rope!" | 13.1 Sam screaming (react); 13.2 Dad frozen | 50 |
| 14 | Dad won't move; Sam grabs the axe, swings | 14.1 Sam takes Grandpa's axe (hand, medium); 14.2 swing at the rope (side, snap) | 30 |
| 15 | the sun drops, road cools | 15.1 W the sun falling away into the dark; 15.2 the road turns blue-grey | - |
| 16 | the sky fills with lights; "Told you." | 16.1 Sam looks up; 16.2 stars come out over the crowd; 16.3 Grandpa grinning (react) | 40 |
- Close-ups (HEAD>=30): 2.1/2.3, 3.1, 7.1, 8.1, 13.1, 14.1, 16.3 = about 20% of shots. Inserts at most 1 in 10, none repeated. One crowd wide per act, named front face (Dad).
- Shot 1 shows the rule as text (the sign); no tag or prop over a face.

## 4b. Review fixes (round 1)
- **Geometry:** haulers stand UPHILL of the sun, rope over the right shoulder (B3R hauler pose, one rope), sun below them. 1.1 = camera uphill, low-behind-Sam looking down: Sam's face, taut rope running down to the sun, the dark just past it, sign in shot. 1.2 low beside the sun looking up the rope at the crowd.
- **Dark made visible:** a moving edge (mist tendril, `FM_DARK`) creeping up in 1.1/1.3, reaching for the sun in 2.2 (now a medium on sun + dark); 12.1 is the still, calm flip.
- **Cut rate:** about 50 shots, median <=1.0 s; line 1 gets 6 shots (sign, Sam face, rope, haulers, sun, dark edge); first 10 s cut every 0.8-1.2 s.
- **Wides cut to <=1 in 6:** 4.1 becomes an insert, a carved post "DAYS WITHOUT NIGHT 36500" (world object, `FM_POST`); 2.2 medium; keep wides only at 9.1, 11.1, 15.1 (+12.1 high). 16.2 names Dad as front face.
- **Line 5:** Grandpa points up at the sky and the whetstone has stars scratched in it; crowd points and laughs.
- **Faces:** 2.3 is react, HEAD 50+. Old 13.2 replaced: Dad clutches the rope, shaking his head, in line 14 (14.0). Act breaks: line 6 (heat) and line 12 (the dark).
- **Marks:** FM_SUN, FM_DARK, FM_SHOES, FM_POST added.
- **Reuse (code-checked by reviewer):** `B3P.stone()` (R=18) for the sun body and roll; `B3R.town()/house()` for the oak square; B3U only adds the face, glow, dark edge, oak, one-rope variant.

## 5. Risk check
- Camera inside the crowd: high angles or behind a hero, faces at 10+ studs.
- Frame rate with ~230 avatars hauling: measure in the first rehearsal, Studio in front.
- First-frame blanks (face plates, sign font): warm-up lead-in, hold in `repairs.json`.
- Known from Dancing (IMPROVEMENTS 2026-12-10): restart Play between the 8 s test and the take; `find()` substring sound names; palm/hand shots not needed here.

## 6. Length and take
- 16 lines / 209 words / ~57 s; take about 63 s (+ 2 min per take for the batch "ready" ask).

## Review log
- Round 1 (Opus): not approved, 9 fixes, all applied below (one round only, WORKFLOW §1).

## Open issues
- Which line 1 and title (see top).
- Studio MCP not connected in this chat; no set or look still exists yet.
