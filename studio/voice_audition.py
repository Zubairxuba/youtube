"""Free, local voice audition: one sample paragraph read by many voices, to pick the channel voice by ear.

usage:  studio/venv/bin/python voice_audition.py kokoro                       (Kokoro voices, Apache-2.0)
        ~/Desktop/chatterbox_studio/venv/bin/python voice_audition.py chatterbox (Chatterbox, MIT; run after kokoro)
writes: ~/Desktop/Channel Voice/auditions/K_<voice>.mp3 and C_<voice>.mp3
"""
import subprocess, sys
from pathlib import Path

import soundfile as sf

HERE = Path(__file__).parent
OUT = Path.home() / "Desktop" / "Channel Voice" / "auditions"
FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
SAMPLE = ("Your dog does absolutely nothing useful. You feed it. You pay its vet bills. You let it sleep on your bed. "
          "And honestly? You'd do it all again tomorrow. Now, rewind fourteen thousand years. A tiny puppy is dying "
          "of a terrible disease. And somebody, somewhere in ancient Germany, refuses to let it die. Why?")
KOKORO = ["am_michael", "am_puck", "am_fenrir", "am_eric", "am_liam", "am_adam", "am_onyx",
          "bm_george", "bm_fable", "bm_daniel", "af_heart", "af_bella", "af_nicole", "bf_emma"]
CLONE = ["am_michael", "am_puck", "af_heart"]  # Kokoro voices Chatterbox re-performs with more energy


def save(name, audio, sr):
    wav = OUT / f"{name}.wav"
    sf.write(wav, audio, sr)
    subprocess.run([FF, "-loglevel", "error", "-y", "-i", wav, "-b:a", "160k", OUT / f"{name}.mp3"], check=True)
    if not name.startswith("K_") or name[2:] not in CLONE:  # keep only the WAVs Chatterbox needs as references
        wav.unlink()
    print("ok", name, flush=True)


def kokoro():
    from kokoro_onnx import Kokoro
    k = Kokoro(str(HERE / "models/kokoro/kokoro-v1.0.int8.onnx"), str(HERE / "models/kokoro/voices-v1.0.bin"))
    for v in KOKORO:
        audio, sr = k.create(SAMPLE, voice=v, speed=1.1, lang="en-us" if v[0] == "a" else "en-gb")
        save(f"K_{v}", audio, sr)


def chatterbox():
    sys.path.insert(0, "/Users/macbookm1max/Desktop/chatterbox_studio")
    import engine  # applies the Apple-GPU torch.load patch
    from chatterbox.tts import ChatterboxTTS
    m = ChatterboxTTS.from_local(Path("/Users/macbookm1max/Desktop/chatterbox_studio/models"), engine.DEVICE)
    runs = [("builtin_calm", None, 0.5), ("builtin_energetic", None, 0.8)] + \
           [(f"{v}_energetic", OUT / f"K_{v}.wav", 0.75) for v in CLONE]
    for name, ref, exag in runs:
        wav = m.generate(SAMPLE, audio_prompt_path=str(ref) if ref else None, exaggeration=exag, cfg_weight=0.4)
        save(f"C_{name}", wav.squeeze(0).cpu().numpy(), m.sr)
    for v in CLONE:
        (OUT / f"K_{v}.wav").unlink(missing_ok=True)
    subprocess.run(["open", OUT])


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    {"kokoro": kokoro, "chatterbox": chatterbox}[sys.argv[1]]()
