# YouTube channel Loophole (@Loophole; was Candle Animations / @CandleAnimations until 2026-11-29)

When the user says "let's start work", "next video" or asks for a script, follow **WORKFLOW.md** (v4, 2026-12-01).
- **Start every session with `python3 channel/gate.py`.** If 48 h numbers are due, ask the user for them first, in one list.
- Scripts come in **batches of 3** (one day's posts): lint them, run one Opus review, then get **one approval** from the user (WORKFLOW §2). No 15-second opening-test stop.
- Build each video in a fresh chat: write `PLAN.md`, get one Opus review round, build, then rehearse with capped loops (WORKFLOW §4–6). Takes are batched: **one "ready" per day's batch** (§7). Deliver to `Finalized_videos/<Title>/`.
- Never upload to YouTube; the user does that.
- **Improve after every video:** follow `IMPROVEMENTS.md`. The `retention.csv` row gets `build_min` and the tool-call count. Commit code and docs to the local git repo (no push, no Claude attribution).
- The v4 upgrade status (camera v4, PartKit, `run.py`, `first2s.py`) is in `IMPROVEMENTS.md`. Build commands and kit facts are in `roblox/KIT.md`, read only while building. History is in `docs/history/`.

## How the user wants us to work
- **Growth over polish.** Judge every proposal by stayed-to-watch % and views at 48 h (WORKFLOW §G), and name the test block it serves. Say plainly what did not work.
- **Reviews:** when the user asks for an advisor review, run Opus review rounds until it answers APPROVED, applying each round's fixes.
- **Acting and camera (v6, user 2026-12-10 after rating Keep Shoveling 4/10):** characters travel through the world (walk, run, carry, work across the space, enter and leave the frame), with body actions caused by the words; never people standing in front of the lens acting. Every shot has a motivated camera move: pan, truck, dolly or tilt. Keep the hero readable and near centre, normal lens, a cut about every 2 s, and no chaotic aerials or cameras inside props. Show the user a 10-15 s style sample before the first full v6 build. WORKFLOW §5 camera v5 is superseded where it says static framing. A real, readable world (houses, a street, a room, snow). One consistent hero. No glitches. The user adds captions in CapCut (WORKFLOW §4, §5).
- **Numbers:** `channel/retention.csv` is the shared hand-off between Claude accounts. The user pastes Studio "Stayed to watch" % and views; never block on vidIQ (the connector here is linked to another channel).
- **Studio:** one Studio instance with `roblox/Stage_v1.rbxl`. The bridge `python3 roblox/bridge.py` must be running (127.0.0.1:8765) for pushes and takes.
