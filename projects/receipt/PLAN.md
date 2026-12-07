# Build plan: Every Kid In This Town Has A Receipt 🧾  (projects/receipt)

Script `script.txt`: 38 lines, 573 words, ~156 s. Approved 2026-12-07. Notes: `notes.txt`.

## 1. Block and arm (gate.py)
- **B2, arm B, slot 2**: the bold opening. Only the first 2 s differ from arm A (Ignored All Day). Frame 1 = a flash-forward to line 23 in the STORE: the Clerk holds Sam up by the collar, Sam yells "MOM, NO!" (extra voiced clip 1.0 s before line 1, not in script.txt), the price-gun BEEP and the yell are loud on frame 1; the camera is already on a constant push-in (no whip, no settle: Sam's kicking legs and the BEEP flash are the motion). 1a = low three-quarter, Sam's head 35-40% of frame height so the barcode face, the glove on the collar and the gun show in the upper frame. Hang height: the Clerk's glove at 7.1 studs above the floor, Sam's feet about 2 studs up, so Mom reaches the ankle on L24. 1b (1.0-2.2 s) = kitchen, the receipt sticking out of the purse with the rule `EVERY KID IN THIS TOWN HAS A RECEIPT` in big type (60% of the width) and Mom's hand pulling it. The rule text is in shot 2: the sanctioned B-arm exception to 3c / 5.0.

## 2. Sets (2 places: kitchen + store; waiver below)
| Set | Lines | Light |
|---|---|---|
| RC Kitchen (reused; table, purse, receipt added at runtime) | 1-5 | evening, `if_dinner` |
| Store: one long aisle, shelves both sides, paint-can end cap, counter + register, big wall clock, FINAL SALE sign (new, small, `roblox/src/RSProps.lua`, built once at runtime into `workspace.Set.Store` at (700,0,0), no ceiling: a high lamp row) | 6-35 | cold fluorescent mixed with warm, `if_dinner` held, dim |
| Shelf (part of the store, back wall) | 8, 31-33, 37 | same as store |
- Brightness: indoor 60-80 target, first-2-s luma >= 70, face mean luma >= 90 on the 9:16 crop (checked on stills).

## 3. Cast and props
| Actor | Look | Role |
|---|---|---|
| Sam | hero look, BoldFace.HERO | hero |
| Mom | regular, red beanie, lavender cardigan, big purse | loves him, brings coins |
| Clerk | new rig `RSProps.clerk`: ~11 studs, red apron, white barcode plate face with black bars, long arms, price gun in the right hand; BEEP | villain |
| Shelf Boy | existing Kid actor, hugging knees on the shelf, blank sticker on forehead | saves Sam on line 32 |
| OK1-OK4 | extras in the queue, four grown-ups | queue |
- Props with text: receipt (EVERY KID IN THIS TOWN HAS A RECEIPT, nothing else), register sign (FINAL SALE STAMP $10 NO RETURNS EVER), wall clock (8:15 STORE CLOSES 9:00 L5, 8:56 L28, countdown 0:10 down to 0:02 on L31-33). 13 receipt shreds (counted in lines 18, 29, 33). Price-gun stickers (blank). FM_ marks: FM_Receipt, FM_Clerk, FM_Sign, FM_Clock, FM_Paint, FM_Shoe, FM_Stamp.

## 4. Shot list (HEAD% of frame; I = insert)
**First 2 s:** as in section 1 (1a store flash-forward, constant push-in, Sam head 35-40%; 1b receipt, kitchen; 1c Mom close at the table, eyes red). Cut every 0.8-1.2 s in the first 10 s. "BEFORE 9" lives on the L5 wall clock (`8:15  STORE CLOSES 9:00`). Store first-2-s luma >= 70, face luma >= 90 on the 9:16 crop.

| L | Who does what | Shots | HEAD |
|---|---|---|---|
| 1 | flash-forward yell (Sam held by the Clerk) / receipt pulled from the purse (rule) / Mom's eyes red | 1a-1c | 38/I/34 |
| 2 | Mom's hand slides the receipt toward her; Sam backs a step | two-shot with Mom's hand on the receipt / Mom's hand and face (person shot) | 24/30 |
| 3 | Sam lists mischief on his fingers, holds up the soup bowl | Sam medium with bowl in hand / Mom's face (neutral) | 28/28 |
| 4 | Mom stares at the slip on the table, eyes red | Mom close (react) / Sam worried | 50/34 |
| 5 | Mom grabs her purse and shoes; the wall clock reads 8:15, STORE CLOSES 9:00 | Mom stands / Sam pulls shoes on / clock in frame over Mom (the one clock shot) | 24/30/I |
| 6 | store door; the long aisle with the Clerk at the end | wide aisle, Clerk small (the one wide) / Sam walks in | -/30 |
| 7 | Clerk looms, barcode face | low shot up at Clerk / head close | -/45 |
| 8 | shelf behind him, boy hugging knees, blank sticker | boy close (react) / shelf wide | 45/- |
| 9 | Mom joins the queue of four, counts coins | Mom medium, coins in palm / queue medium | 26/24 |
| 10 | Sam squints at the sign, too scared | Sam's face with the sign small behind him / over the shoulder | 30/26 |
| 11 | Sam pleads; Mom counts again, "Not now" | Sam medium-close / Mom medium | 30/28 |
| 12 | beep, queue shuffles; three left | over-the-shoulder: Clerk beeps the gun at the next grown-up / queue steps up | 24/24 |
| 13 | Clerk crouches to Sam's ear: "Your mom looks tired" | Clerk close beside Sam (over shoulder) / Sam react | 40/50 |
| 14 | "Nobody can return a kid without the receipt"; taps purse | over-the-shoulder Clerk taps the purse / Sam looks at purse | 24/36 |
| 15 | "That was my way out": Sam's eyes go to the purse, his fist clenches | Sam close, fist enters frame | 40 |
| 16 | Sam slides the receipt out while Mom digs for a coin | medium over Mom's shoulder, Sam's hand in the purse, face glancing up / Mom's profile digging | 26/30 |
| 17 | behind paint cans, tears in half and half | paint cans, Sam tears (medium) / Sam's face and hands tearing | 28/32 |
| 18 | 13 pieces thrown up like snow | Sam throws (low, up) / Sam's face under the falling pieces | 30/34 |
| 19 | "Ha!" stomps on the pieces | Sam stomping (full, low) / Sam yelling close | 24/34 |
| 20 | Mom turns, colour drains | Mom react close | 55 |
| 21 | Beep. sticker slapped on his forehead | Clerk's gun slaps Sam's forehead (medium close, both faces) / Sam react | 34/55 |
| 22 | "No receipt. No owner.": the Clerk points to the shelf, the boy's sticker visible | Clerk close / two-shot Clerk pointing, boy on the shelf behind | 40/22 |
| 23 | Clerk lifts him by the collar, feet off the floor | low up (the big moment) / Sam dangling | 30/40 |
| 24 | Mom catches ankle; "Prove it" | Mom hands on ankle / Clerk smug close | 40/45 |
| 25 | coins slammed on counter; she reads the sign | Mom slams coins (medium) / Mom reads (react) | 26/50 |
| 26 | the sign text; Mom presses her finger on FINAL SALE | sign with Mom's finger (the one sign insert, 1.0 s) / Sam reads | I/30 |
| 27 | Mom did not bring me to give me back: she looks at Sam, her hand goes to his cheek | Mom close, hand reaches / Sam close | 35/35 |
| 28 | clock 8:56; Sam kicks loose, lands on knees | Sam kicks (full) / lands (medium, clock in frame behind) | 24/28 |
| 29 | crawl under the shelves collecting pieces | low under shelf, faces / Sam with a piece in his teeth / Mom | 26/30/28 |
| 30 | Mom tapes pieces, one corner missing | over-the-shoulder Mom taping, hands moving / Mom close, shaking | 24/35 |
| 31 | Clerk lifts him toward the shelf; the wall clock counts 0:10 down | Clerk lifts (low), clock visible behind / Sam dangling, boy behind | 24/30 |
| 32 | "Your shoe!" the boy points | boy shouts (react) / Sam looks at his foot / shoe sole with the paper corner (FM_Shoe, 0.8 s, swinging) | 55/36/I |
| 33 | Sam kicks shoe to Mom; she presses the corner as the clock reads 0:02 | Sam kicks (full) / Mom catches the shoe, presses the corner, clock above | 24/30 |
| 34 | Clerk's own hand brings down the stamp | low: stamp lands on the taped receipt, red FINAL SALE mark / Mom watches | I/30 |
| 35 | sticker drops off Sam's forehead | Sam close, sticker peels and falls past his face | 55 |
| 36 | Mom carries Sam down the aisle toward the door (the car is never shown) | Mom carrying (medium, camera at the door end) / Sam on her arm close | 30/38 |
| 37 | over her shoulder: boy waves from the shelf | Sam over shoulder close / boy waving small | 45/24 |
| 38 | Nobody was coming to prove he was theirs: the boy lowers his waving hand and hugs his knees again | boy close, push-in, hand drops | 40 |

- Counts: hard cap of **5 inserts**: L1b receipt, L5 clock, L26 sign with Mom's finger, L32 shoe sole, L34 stamp landing (no repeats; L2 is a two-shot, L10 is Sam's face). People close-ups (HEAD >= 30) planned about 25 of ~85 table shots; the 35% cap applies to the final ~150 padded beats and is checked with `cam_gate.py`/the camlog, not by the table. 50-65% only on L7, L13, L20, L21, L23 (40-45), L32, L35 (L4 and L25 react at 50).
- Lift mechanism (L1a, L23, L31): the Clerk's glove position is read each Heartbeat (`rig.hand`); Sam is anchored and PivotTo'd to hang from that point (collar), pose `flinch`, small leg swing; no Motor6D or constraint. Sticker, tape, shoe, stamp and the 13 shreds are plain welded or tweened parts.
- Places (round-1 fix 14/16): the new RSProps store plus the RC kitchen = 2 places; WORKFLOW 4.5 asks for >= 6: accepted as a one-location story, logged under Open issues. notes.txt (KEY shop, car interior) is out of date: the store is built new, L36 ends in the store aisle, the car is never shown.
- Rule text: on the receipt (shot 1b) and the register sign (L10 small, L26 readable).

## 5. Risk check
- KIT2 small rooms: the store aisle is 14 studs wide, 50 long, walls 34 high; singles at the counter use hand keys through the aisle.
- JUMP: no two consecutive shots from one angle; alternate three-quarter left/right.
- Overlap: queue extras stand 3 studs apart; the camera never inside shelves (shelf row 3 studs off the centre line, keys at x = 0).
- Frozen/still: Clerk breathes and swings arms; Mom and Sam do a caused action per line; no idle fidgets.
- Open IMPROVEMENTS rows: push BoldFace (derived HERO faces) first and look at all Sam moods; camera log first, `cam_gate.py` after the pass, hand keys name `actor` and are not `trust`ed blindly; frozen frames under 8% (user); held inserts under 1.0 s.

## 6. Length and take
- 38 lines / 573 words / about 156 s. Take length about 162 s (plus yell lead 1.0 s).

## Review log
- Round 1 (Opus): NOT APPROVED, 16 fixes (flash-forward opening to L23 since the Clerk is never in the kitchen, one-line receipt, sound-off shots for L22/L26-27/L31/L32/L34, caused actions L15/L27/L38, inserts cut to <= 10%, close-ups capped at 35%, lift mechanism, store vs notes.txt, 2 places logged). All applied above.
- Round 2 (Opus): NOT APPROVED, but it read the plan before the round-1 edits were saved. Still valid and applied: cut pace (the table lists 1-3 *shot types* per line; the build pads every line with planner beats so a picture changes every ~1.0 s, about 150 beats; the first 10 s get 10 cuts), face luma target >= 90 on the 9:16 crop, places waiver recorded below, lift mechanism specified in section 4.
- Round 3 (Opus): NOT APPROVED, 6 fixes: section 1 rewritten to match section 4, 1a is a constant push-in (no whip) at Sam head 35-40% with the hang height written, L31 countdown on the wall clock (blocky hands have no fingers), inserts capped at 5 (L2 and L10 are person shots), counts stated for the padded ~150 beats, sections 2-3 made consistent. All applied.
- Round 4 (Opus): NOT APPROVED, 4 fixes (section 4 opening paragraph and the L1 row to match section 1, yell length 1.0 s everywhere, L34 HEAD column I/30, face luma in section 2). All applied.
- Round 5 (Opus): NOT APPROVED, 2 fixes (section 6 yell lead 1.0 s; L2 second shot is a person shot, not an insert). Applied.
- Round 6 (Opus): NOT APPROVED, 2 fixes (L3 bowl is a person shot; insert hold 1.0 s everywhere). Applied; the review loop stops here (the rest is judged on the rehearsal frames, per WORKFLOW 1: review loops are capped).

## Cut pace
- Beat padding as in Ignored All Day (`SPEC` pass at the end of Part.lua): each line's beats are extended with alternating `med`/`close` planner beats until beats are <= 1.2 s; median cut <= 1.0 s target; first 10 s = 10 cuts (L1 gets 4 beats of 0.9-1.2 s, L2-3 about 3 each). Frozen frames under 8% (user): no held inserts over 1.0 s, no still characters.

## Open issues
- 2 places only (WORKFLOW 4.5 wants 6): one-location story, accepted.
- Car never shown (script L36 says car).
