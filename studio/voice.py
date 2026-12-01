"""Voice a script line by line. Run with chatterbox_studio's venv python.

usage: <venv python> voice.py <video_dir> [<video_dir> ...]   -> <video_dir>/narration.mp3 + timings.json (skips existing)
script.txt: one beat per line; *asterisks* (caption colour marks) are stripped before speaking.

Voice used:
- default: the channel voice in ~/Desktop/Channel Voice/voice_settings.json (Chatterbox full model, energetic)
- if <video_dir>/voice.json exists (archived horror videos): the old Turbo voice, {"pause": s, "tempo": 0.92}
Each spoken line is cached in <video_dir>/lines/ by its text + settings, so after editing script.txt
(and deleting narration.mp3) only the changed lines are re-voiced.
"""
import hashlib, json, subprocess, sys
from pathlib import Path

import numpy as np
import soundfile as sf

sys.path.insert(0, "/Users/macbookm1max/Desktop/chatterbox_studio")
import engine  # noqa: E402  (also patches torch.load for the Apple GPU)

HERE = Path(__file__).parent
CHANNEL = Path.home() / "Desktop" / "Channel Voice"
_full = None


def channel_voice():
    """Returns (speak(line) -> np.array, sample_rate, settings) for the Desktop channel voice."""
    global _full
    cfg = json.loads((CHANNEL / "voice_settings.json").read_text())
    assert cfg["engine"] == "chatterbox-full", cfg["engine"]
    if _full is None:
        from chatterbox.tts import ChatterboxTTS
        _full = ChatterboxTTS.from_local(Path("/Users/macbookm1max/Desktop/chatterbox_studio/models"), engine.DEVICE)
    def speak(line, over=None):
        c = {**cfg, **(over or {})}  # per-line voice/emotion from <video_dir>/voices.json
        engine.set_seed(c["seed"])
        wav = _full.generate(line, audio_prompt_path=str(CHANNEL / c["reference"]), exaggeration=c["exaggeration"],
                             cfg_weight=c["cfg_weight"], temperature=c["temperature"])
        return wav.squeeze(0).cpu().numpy()
    return speak, _full.sr, cfg


def horror_voice(cfg):
    assert engine.load_model() is None, engine._model_error

    def speak(line):
        ok, res = engine.synthesize(line, str(HERE / "voice/ref.wav"), temperature=0.8, top_k=1000, top_p=0.95,
                                    repetition_penalty=1.2, seed=42)
        assert ok, res
        return res[1]
    return speak, engine.model_sample_rate(), {"pause": 0.55, **cfg}


for d in map(Path, sys.argv[1:]):
    out = d / "narration.mp3"
    if out.exists():
        continue
    speak, sr, cfg = horror_voice(json.loads((d / "voice.json").read_text())) if (d / "voice.json").exists() else channel_voice()
    per_line = json.loads((d / "voices.json").read_text()) if (d / "voices.json").exists() else {}
    # channel pace (user 2026-11-22: pauses too long, talk faster like GreenBroRants ~4.4 words/s) -> ~4.5 words/s
    pace = per_line.pop("pace", {} if (d / "voice.json").exists() else {"pause": 0.05, "tempo": 1.25})
    pause, tempo = pace.get("pause", cfg["pause"]), pace.get("tempo", cfg.get("tempo", 1.0))
    cache = d / "lines"
    cache.mkdir(exist_ok=True)
    parts, timings, t = [], [], 0.0
    lines = [l.replace("*", "").strip() for l in (d / "script.txt").read_text().splitlines()]
    for n, line in enumerate((l for l in lines if l), 1):
        over = per_line.get(str(n), {})  # {"reference": "auditions/x.mp3", "exaggeration": 0.9}
        key = line + json.dumps(cfg, sort_keys=True) + (json.dumps(over, sort_keys=True) if over else "")
        f = cache / (hashlib.sha1(key.encode()).hexdigest()[:12] + ".wav")
        if not f.exists():
            sf.write(f, speak(line, over) if over else speak(line), sr)
        audio, _ = sf.read(f, dtype="float32")
        loud = np.where(np.abs(audio) > 0.01)[0]  # trim the ~0.27 s of silence Chatterbox leaves around each line (-40 dB)
        audio = audio[max(0, loud[0] - int(sr * 0.03)): loud[-1] + int(sr * 0.03)] if len(loud) else audio
        parts += [audio, np.zeros(int(sr * pause), dtype="float32")]
        timings.append([round(t / tempo, 3), round((t + len(audio) / sr) / tempo, 3)])  # speech start/end per line (after tempo)
        t += (len(audio) + int(sr * pause)) / sr
    wav = d / "narration.wav"
    sf.write(wav, np.concatenate(parts), sr)
    subprocess.run(["/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-af", f"rubberband=tempo={tempo}:pitchq=quality:formant=preserved",
                    "-codec:a", "libmp3lame", "-qscale:a", "2", out], check=True)
    wav.unlink()
    (d / "timings.json").write_text(json.dumps(timings))
    print("voiced", d.name, flush=True)
