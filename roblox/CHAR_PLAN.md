# Character upgrade plan (user 2026-12-02: all three parts, shipped inside B1)

B1 now = v3 package + camera v4 + this upgrade, judged against the baseline (WORKFLOW §G). B4 is folded in. Look at `reference/char_upgrade/` first.

## A. Faces and heads (prototype DONE in Studio, not wired)
- `roblox/src/BoldFace.lua`: thick eyes, brows, mouths drawn in a SurfaceGui on a plate in front of the classic head. 10 presets (neutral, scared, shocked, angry, sly, grin, sad, cry, blank, creepy), mouth opening 0..1 for talking.
- Head scale 1.35 (Humanoid `HeadScale` + `ClassicHead.Size = OriginalSize.Value * scale * 0.95`; the head then sits on the neck and hats and hair scale with it). 1.0 -> 1.35 reads far better (`2_head_scale...jpg`).
- Facts found: the SurfaceGui only draws at plate Transparency <= 0.95 (1 and 0.98 hide it); position the plate BEFORE welding it (a welded part drags the rig); the first capture after a change is blank, wait a few seconds; the Cast rigs differ in default facing.
- To do: (1) `K.face`/`K.applyFace`/`K.clientFaces` call BoldFace when `workspace.Project` is flagged (map the 19 old face ids to presets; talking flap = mouth opening, not a texture swap); (2) set head scale in the cast builder for speaking and foreground actors only, extras keep decals; (3) Play-mode check of render timing, shadows and the take; (4) face lint: no smile or neutral on a scary line, a different face on every line; (5) camera guards re-measured with bigger heads (HEAD 40% rule).

## B. Body acting
- `generate_animation` clips for the B1 scripts: carry a bag, point, hand over, shove or pull a chair, grab, hug, climb on a table, run, scream, step back. Existing `K.ANIM` ids first; every new clip checked in Play for arms through bodies.
- Rule stays: body actions are caused by the words (WORKFLOW §4.4).

## C. Signature looks
- One bold silhouette per hero and villain: Coach (stopwatch eyes: a `clock` eye type in BoldFace), the Guest (creepy grin on Sam's face and sweater), the Eraser (grey coat, pink rubber hands), Mia (new regular). Regulars (Sam, Mom, Juno, Leo) keep their colours; add one bold item each only if it reads on stills.

## Test (per WORKFLOW §G, B1 proof)
Stills side by side with `reference/first_frames` and the old Most Coins frames; `cam_gate.py`; HEAD >= 30% on >= 20% of beats; `zoom_rate.py` and frozen % on a capture; Opus frame review; never ship a face that fails on a phone-size crop.

## D. Skin, outfits and looks (user 2026-12-02)
- **Skin:** lighten the darkest tones one or two steps, still clearly brown, before/after lineup first: Leo (92,60,42) -> about (140,98,72), Mom (160,110,80) -> about (190,140,106), Dad (141,95,69) -> about (176,126,95); Sam, Juno, Hale, Ava stay. Apply to every skin-coloured part (head, ClassicHead, limbs) of each Cast actor; keep a copy of the old values.
- **Outfits:** each story's hero and best friend get a distinct bold two-colour outfit with one signature item (PLAN.md §3); the regulars keep a base look.
- **Looks:** moodier, darker (WORKFLOW §4.5 and §5.0 numbers lowered). New darker `K.LOOKS` presets are tuned on stills in a lab before the B1 builds; faces stay readable through CamFill. Watch the first-seconds drop in B1.
