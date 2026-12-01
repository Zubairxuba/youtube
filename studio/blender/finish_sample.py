"""Shot timing + final assembly for a Blender Short. Run with studio/venv/bin/python.

  plan   <dir> [min_shot lead gap tail]: from voice.py's timings.json, give every line its own shot
                (>= min_shot s; the line starts `lead` s in and `gap` s of silence follows it; defaults 2.5 0.25 0.45)
                -> shots.json (used by Blender) and final/narration.mp3 (each line starts `lead` s into its shot)
  finish <dir>: frames/ + narration + sound effects + one-word captions -> short.mp4
"""
import json, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from render_long import SFX, sfx_file  # noqa: E402  (synthesised sounds: nothing to copyright-claim)
from render_short import words_with_times, write_captions  # noqa: E402

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
FPS, LEAD, MIN_SHOT, TAIL, PAD = 30, 0.25, 2.5, 1.2, 0.03
TARGET_I, TARGET_TP = -14.0, -1.5


def run(cmd):
    r = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    if r.returncode:
        raise SystemExit(r.stderr.decode()[-2000:])


def plan(d, min_shot=MIN_SHOT, lead=LEAD, gap=0.45, tail=TAIL):
    lines = json.loads((d / "timings.json").read_text())
    shots, t = [], 0.0
    for k, (a, b) in enumerate(lines):
        dur = max(min_shot, (b - a) + lead + gap) + (tail if k == len(lines) - 1 else 0)
        shots.append({"start": round(t, 3), "end": round(t + dur, 3), "say": [a, b], "lead": lead})
        t += dur
    (d / "shots.json").write_text(json.dumps(shots, indent=1))
    fin = d / "final"
    fin.mkdir(exist_ok=True)
    (fin / "script.txt").write_text((d / "script.txt").read_text())
    ins, mix = [], []
    for k, s in enumerate(shots):  # cut each spoken line out and drop it at its shot's start
        a, b = s["say"]
        pre = min(PAD, a)  # start a hair early so the first consonant isn't clipped
        ms = int((s["start"] + lead - pre) * 1000)
        dur = b - a + pre + 0.05
        ins += ["-ss", str(a - pre), "-t", str(dur), "-i", d / "narration.mp3"]
        # 10 ms fade in / 30 ms fade out: hard mp3 cuts click, and a click sounds like a break in the voice
        mix.append(f"[{k}:a]afade=t=in:d=0.01,afade=t=out:st={dur - 0.03:.3f}:d=0.03,adelay={ms}|{ms}[l{k}]")
    graph = ";".join(mix) + ";" + "".join(f"[l{k}]" for k in range(len(shots))) + f"amix=inputs={len(shots)}:normalize=0"
    run([FF, "-y", *ins, "-filter_complex", graph, "-t", str(t), "-codec:a", "libmp3lame", "-qscale:a", "2", fin / "narration.mp3"])
    print(f"{len(shots)} shots, {t:.1f}s:", [(s['start'], s['end']) for s in shots])


def loudness(path):
    """(integrated LUFS, true peak dBTP) of an audio file."""
    e = subprocess.run([FF, "-hide_banner", "-nostats", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    tail = e[e.rfind("Summary:"):].split()
    return float(tail[tail.index("I:") + 1]), float(tail[tail.index("Peak:") + 1])


def mix_audio(d, cues, drone, end, out, voice_db=12.0):
    """Voice + beds -> out (48 kHz wav), BEFORE the final gain. Nothing dynamic ever touches the voice: the sound effects
    and the drone duck under it instead (a loudness normaliser on the whole mix pulled the voice down whenever an
    effect hit and back up after; that read as the voice breaking).
    voice_db: the voice (and the beds with it, so the balance holds) is raised first and its own peaks are caught by a
    limiter that listens ONLY to the voice, so the track can reach -14 LUFS without an effect ever moving the voice.
    cues: (time, name, seconds[, gain]) with gain scaling that one effect."""
    ins, graph, sfx = ["-i", d / "final" / "narration.mp3"], [], []
    for t, name, secs, *g in cues:
        ins += ["-i", sfx_file(name, secs)]
        ms = int(t * 1000)
        graph.append(f"[{len(sfx) + 1}:a]aresample=48000,volume={SFX[name][2] * 0.6 * (g[0] if g else 1):.3f},"
                     f"volume={voice_db}dB,adelay={ms}|{ms},apad[s{len(sfx)}]")
        sfx.append(f"[s{len(sfx)}]")
    keys = (1 if sfx else 0) + (1 if drone else 0)
    graph.append(f"[0:a]aresample=48000,volume={voice_db}dB,alimiter=limit=0.75:attack=3:release=80:level=disabled,apad" + (f",asplit={keys + 1}[v]" + "".join(f"[k{i}]" for i in range(keys)) if keys else "[v]"))
    beds, k = [], 0
    if sfx:  # effects bus: dips ~6 dB while a word is spoken, recovers over 0.4 s
        graph.append(f"{''.join(sfx)}amix=inputs={len(sfx)}:normalize=0[sb];"
                     f"[sb][k{k}]sidechaincompress=threshold=0.03:ratio=6:attack=15:release=350[sfx]")
        beds, k = beds + ["[sfx]"], k + 1
    if drone:  # low bed with 110-250 Hz energy so phone speakers play it; slow release so it doesn't breathe between lines
        graph.append(f"anoisesrc=color=brown:amplitude=0.4:d={end}:r=48000,bandpass=f=160:width_type=h:w=150[dn];"
                     f"sine=f=55:d={end}:r=48000[d1];sine=f=110:d={end}:r=48000[d2];sine=f=116.4:d={end}:r=48000[d3];"
                     f"[dn][d1][d2][d3]amix=inputs=4,volume=0.6*0.35,volume={voice_db}dB,afade=t=in:d=2,afade=t=out:st={end - 2}:d=2,apad[dr];"
                     f"[dr][k{k}]sidechaincompress=threshold=0.02:ratio=2:attack=80:release=1500[drone]")
        beds.append("[drone]")
    graph.append(f"[v]{''.join(beds)}amix=inputs={1 + len(beds)}:duration=first:normalize=0[a]")
    run([FF, "-y", *ins, "-filter_complex", ";".join(graph), "-map", "[a]", "-t", str(end), "-ar", "48000", "-c:a", "pcm_s16le", out])
    return out


def finish(d, cues, drone=False):
    """drone=True: a low synthesized bed ducked under the voice, with energy at 110-250 Hz so phone speakers play it."""
    shots = json.loads((d / "shots.json").read_text())
    end = shots[-1]["end"]
    fin = d / "final"
    words = words_with_times(fin)  # Whisper timing on the placed narration, spelling from script.txt (*word* = red)
    write_captions(words, end, fin / "captions.ass")
    raw = mix_audio(d, cues, drone, end, fin / "mix_raw.wav")
    i, tp = loudness(raw)
    gain = min(TARGET_I - i, TARGET_TP - tp)  # ONE fixed gain for the whole track: never louder than the peak allows
    graph = [f"[1:a]volume={gain:.2f}dB[a]",
             # gentle grade (cool night, a bit of contrast), light sharpen, then captions on top
             f"[0:v]eq=contrast=1.06:saturation=1.08,unsharp=5:5:0.6,"
             f"ass={fin / 'captions.ass'}:fontsdir=/System/Library/Fonts/Supplemental,format=yuv420p[vid]"]
    run([FF, "-y", "-framerate", str(FPS), "-i", d / "frames/%04d.png", "-i", raw, "-filter_complex", ";".join(graph),
         "-map", "[vid]", "-map", "[a]", "-t", str(end), "-c:v", "libx264", "-preset", "slow", "-crf", "16",
         "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart", d / "short.mp4"])
    print(d / "short.mp4", f"{end:.1f}s, mix {i:.1f} LUFS / {tp:.1f} dBTP, fixed gain {gain:+.1f} dB")


if __name__ == "__main__":
    d = Path(sys.argv[2]).resolve()
    if sys.argv[1] == "plan":
        plan(d, *map(float, sys.argv[3:7]))
    else:
        s = json.loads((d / "shots.json").read_text())
        # sound cues for this sample: wind under shot 1, clock ticks in shot 2, 3 knocks in shot 3, stinger on shot 4
        finish(d, [(0.0, "wind", round(s[0]["end"] + 0.5, 1)), (s[1]["start"], "tick", round(s[1]["end"] - s[1]["start"], 1)),
                   (s[2]["start"] + 0.9, "knock", 2.4), (s[3]["start"] + 0.5, "stinger", 3)])
