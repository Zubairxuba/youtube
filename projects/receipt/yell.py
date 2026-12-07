"""The arm-B opening yell 'MOM, NO!' (not in script.txt): final/yell.wav, trimmed to at most 0.95 s. Run with the chatterbox venv python."""
import sys; sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/studio")
import numpy as np, soundfile as sf
import voice
speak, sr, cfg = voice.channel_voice()
best = None
for seed in (11, 12, 13):
    w = speak("MOM, NO!", {"exaggeration": 1.0, "cfg_weight": 0.3, "temperature": 0.8, "seed": seed})
    nz = np.where(np.abs(w) > 0.02)[0]
    w = w[nz[0]:nz[-1] + 1] if len(nz) else w
    print(seed, len(w) / sr)
    if best is None or abs(len(w) / sr - 0.8) < abs(len(best) / sr - 0.8): best = w
best = best[: int(sr * 0.95)]
best = best * 0.98 / max(1e-6, np.abs(best).max())
sf.write("final/yell.wav", best, sr); print("yell", len(best) / sr)
