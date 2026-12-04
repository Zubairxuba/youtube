"""Re-voice lines whose clock times were read wrong; keep the first seed that transcribes right and fits its slot. Run with chatterbox_studio's venv."""
import json, re, subprocess, sys
from pathlib import Path
import numpy as np, soundfile as sf
sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/studio")
sys.argv = ["voice.py"]   # voice.py voices every argv folder on import: give it none
import voice
LINES = {11: ("At five fifty-eight, I yanked the chair out from under it. The Guest hit the floor and screamed in my voice.", r"(5|five)\W*(58|fifty\W*eight).*chair out"),
         17: ("The third night was my last. At six oh one, Mom would forget my name.", r"last.*(6\W*0?\W*(1|one)|six\W*o\w*\W*one).*forget"),
         19: ("Five fifty-seven. I took one step back from my chair. Half a second later, it stood up.", r"(5|five)\W*(57|fifty\W*seven).*step back"),
         22: ("Five fifty-nine. I stepped out into the yard, and it stepped out too, copying me perfectly.", r"(5|five)\W*(59|fifty\W*nine).*yard")}
speak, sr, cfg = voice.channel_voice()
over = json.loads(Path("voices.json").read_text())
shots = json.loads(Path("shots.json").read_text())
for n, (text, want) in LINES.items():
    room = shots[n - 1]["end"] - shots[n - 1]["start"] - 0.08 - 0.02
    for seed in (None, 23, 7, 101, 55, 3):
        o = dict(over[str(n)]); o.update({"seed": seed} if seed is not None else {})
        a = speak(text, o)
        loud = np.where(np.abs(a) > 0.01)[0]
        a = a[max(0, loud[0] - int(sr * 0.03)): loud[-1] + int(sr * 0.03)]
        sf.write("retakes/_a.wav", a, sr)
        out = f"retakes/l{n}.wav"
        dur = len(a) / sr
        tempo = max(1.25, dur / room)
        if tempo > 1.36:
            print(n, seed, f"too long {dur / 1.25:.2f}s > {room:.2f}s", flush=True); continue
        subprocess.run(["/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg", "-v", "error", "-y", "-i", "retakes/_a.wav", "-af", f"rubberband=tempo={tempo}:pitchq=quality:formant=preserved", out], check=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", out, "-ar", "16000", "-ac", "1", "retakes/_w.wav"], check=True)
        heard = subprocess.run(["whisper-cli", "-m", "/Users/macbookm1max/Desktop/youtube/studio/models/ggml-base.en.bin", "-f", "retakes/_w.wav", "-nt", "-np"], capture_output=True, text=True).stdout.strip()
        ok = re.search(want, heard.lower()) is not None
        print(n, seed, f"{dur / tempo:.2f}s tempo {tempo:.2f}", "OK" if ok else "no", heard, flush=True)
        if ok:
            break
    else:
        Path(out).unlink(missing_ok=True)
        print(n, "NO GOOD TAKE", flush=True)
