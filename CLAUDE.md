# YouTube channel Loophole (@Loophole; was Candle Animations / @CandleAnimations until 2026-11-29)

When the user says "let's start work", "next video" or asks for a script, follow **WORKFLOW.md** in this folder.
- Your first reply follows WORKFLOW §2 (5 premises + one full script + cast, after script_lint and the Opus advisor check).
- After the user approves the script, write `projects/<slug>/PLAN.md` first and get it reviewed by Opus (at most 2 rounds, then it is approved automatically; WORKFLOW.md §4 Step P). Then build the 15-second opening test, show it, and wait for the user's OK (WORKFLOW.md §4.0). Only then build the whole video in Roblox Studio with no more approvals, and deliver it to `Finalized_videos/<Title>/`.
- Never upload to YouTube; the user does that.
- **Improve after EVERY video (user 2026-11-23):** follow **IMPROVEMENTS.md**. Before building, apply the current test block's one variable (IMPROVEMENTS.md loop step 1; production is frozen per WORKFLOW §G). After delivery run `studio/templates/benchmark.py` and log the video; read stayed % and views at the first session at least 48 h after posting; after each 3-video block tell the user the result and what's next.

## How the user wants us to work (copied from account memory 2026-11-30, so every account and chat gets it)
- **Growth over polish.** Judge every proposal by stayed-to-watch % and views at 48 h (WORKFLOW §G), and name the test block it serves. Production polish that does not move that number is not progress. Say plainly what did not work.
- **Reviews:** when the user asks for an advisor review, run Opus review rounds until it answers APPROVED, applying each round's fixes.
- **Acting and camera (v3, user 2026-12-01):** body actions caused by the words (no idle fidgets, but never people just standing), a slow push-in on every shot, varied angles on one side of the action, a picture change about every second (WORKFLOW §4.3, §5).
- **Numbers without vidIQ:** `channel/retention.csv` is the shared hand-off between Claude accounts. An account without vidIQ reads it and never blocks on vidIQ; if a video's 48 h numbers are missing, ask the user to paste Studio's "Stayed to watch" % and views (or to run "update the 48 h numbers" from the account that has vidIQ).
- **vidIQ:** channel ID `UCl1iAIfUXeAX6DPql7yGy-w`. Each Claude account needs its own vidIQ connector; if `vidiq_user_channels` is empty, run `vidiq_connect_youtube_channel` and have the user tick every Google permission box.
- **Studio:** one Studio instance with `roblox/Stage_v1.rbxl`; the bridge `python3 roblox/bridge.py` must be running (127.0.0.1:8765) for pushes and the take start.
