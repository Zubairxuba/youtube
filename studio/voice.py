"""Voice a script line by line. Run with chatterbox_studio's venv python.

usage: <venv python> voice.py <video_dir> [<video_dir> ...]   -> <video_dir>/narration.mp3 + timings.json (skips existing)
script.txt: one beat per line; *asterisks* (caption colour marks) are stripped before speaking.

Voice used:
- default (user 2026-12-08): VoiceStudio design voice "LF Young Narrator" over local MCP (127.0.0.1:3900, 32 steps)
- if <video_dir>/chatterbox.txt exists: the old Chatterbox channel voice in ~/Desktop/Channel Voice/voice_settings.json
- if <video_dir>/voice.json exists (archived horror videos): the old Turbo voice, {"pause": s, "tempo": 0.92}
Each spoken line is cached in <video_dir>/lines/ by its text + settings, so after editing script.txt
(and deleting narration.mp3) only the changed lines are re-voiced.
"""
import hashlib, json, subprocess, sys
from pathlib import Path

import numpy as np
import soundfile as sf

sys.path.insert(0, "/Users/macbookm1max/Desktop/chatterbox_studio")  # engine (torch) is imported only by the Chatterbox paths

HERE = Path(__file__).parent
CHANNEL = Path.home() / "Desktop" / "Channel Voice"
_full = None


def channel_voice():
    """Returns (speak(line) -> np.array, sample_rate, settings) for the Desktop channel voice."""
    global _full
    import engine  # noqa: E402  (also patches torch.load for the Apple GPU)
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


VS_URL = "http://127.0.0.1:3900/mcp/"
VS_PROFILE = "6aa93f0b"  # voiceStudio design voice "LF Young Narrator" (user 2026-12-08); needs VoiceStudio running + OmniVoice licence accepted
_vs_sid = None


def _vs_post(body):
    import urllib.request
    h = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream", "X-OmniVoice-Client-Id": "claude-code"}
    if _vs_sid:
        h["mcp-session-id"] = _vs_sid
    r = urllib.request.urlopen(urllib.request.Request(VS_URL, json.dumps(body).encode(), h), timeout=600)
    out = [json.loads(l[6:]) for l in r.read().decode().splitlines() if l.startswith("data: ")]
    return r.headers.get("mcp-session-id"), (out[-1] if out else None)


def voicestudio_voice():
    """Returns (speak(line, over) -> np.array, sample_rate, settings) for the VoiceStudio channel voice (32 steps = top quality)."""
    global _vs_sid
    cfg = {"engine": "voicestudio", "profile": VS_PROFILE, "steps": 32, "pause": 0.1, "tempo": 1.06}  # 2-line test: 231 wpm at 1.12, so ~220 wpm at 1.06
    _vs_sid, _ = _vs_post({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "claude-code", "version": "1"}}})
    sr = [None]

    def speak(line, over=None):
        c = {**cfg, **(over or {})}  # per-line {"speed": 1.0, "instruct": "whisper"} from voices.json
        args = {"text": line, "profile_id": c["profile"], "steps": c["steps"], "language": "English"}
        args.update({k: c[k] for k in ("speed", "instruct") if k in c})
        _, res = _vs_post({"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "generate_speech", "arguments": args}})
        assert not res["result"].get("isError"), res["result"]["content"][0]["text"]  # e.g. licence not accepted
        import base64, io
        audio, sr[0] = sf.read(io.BytesIO(base64.b64decode(json.loads(res["result"]["content"][0]["text"])["wav_base64"])), dtype="float32")
        return audio if audio.ndim == 1 else audio.mean(axis=1)
    speak("Ready.")  # warm-up: loads the model, fixes the sample rate
    return speak, sr[0], cfg


def horror_voice(cfg):
    import engine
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
    speak, sr, cfg = horror_voice(json.loads((d / "voice.json").read_text())) if (d / "voice.json").exists() else (channel_voice() if (d / "chatterbox.txt").exists() else voicestudio_voice())
    per_line = json.loads((d / "voices.json").read_text()) if (d / "voices.json").exists() else {}
    # channel pace (user 2026-11-22: pauses too long, talk faster like GreenBroRants ~4.4 words/s) -> ~4.5 words/s
    pace = per_line.pop("pace", {} if (d / "voice.json").exists() else {"pause": 0.05, "tempo": 1.25} if (d / "chatterbox.txt").exists() else {})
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
    subprocess.run(["/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-af", f"rubberband=tempo={tempo}:pitchq=quality:formant=preserved,asetnsamples=n=1152",  # without re-framing libmp3lame can reject rubberband's last frame (2026-12-09)
                    "-codec:a", "libmp3lame", "-qscale:a", "2", out], check=True)
    wav.unlink()
    (d / "timings.json").write_text(json.dumps(timings))
    print("voiced", d.name, flush=True)
