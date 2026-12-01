"""Render a vertical horror Short: narration + word-by-word captions + footage (or generated dark background) + drone.

usage: python3 render_short.py <story_dir>
story_dir needs: narration.mp3, script.txt (one beat per line, *word* = red caption).
Optional: shots.txt (one line per script line, 'query | query' = clips) + footage/Lxx_k.mp4 from fetch_footage.py.
writes: story_dir/short.mp4 (1080x1920)
"""
import difflib, json, re, subprocess, sys
from pathlib import Path

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
FP = "/opt/homebrew/opt/ffmpeg-full/bin/ffprobe"
HERE = Path(__file__).parent
W, H, FPS = 1080, 1920, 30
MAX_SHOT = 3.0  # seconds before forcing a cut, even mid-sentence


def run(cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


def duration(p):
    return float(subprocess.check_output([FP, "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)]))


def norm(w):
    return re.sub(r"[^a-z0-9]", "", w.lower())


def words_with_times(d: Path):
    """Whisper gives timing; script.txt gives spelling. Returns [(start, word, line_no)]."""
    wav = d / "work16k.wav"
    run([FF, "-y", "-i", d / "narration.mp3", "-ar", "16000", "-ac", "1", wav])
    run(["whisper-cli", "-m", HERE / "models/ggml-base.en.bin", "-f", wav, "-ml", "1", "-sow", "-oj", "-of", d / "words"])
    wav.unlink()
    seg = json.loads((d / "words.json").read_text())["transcription"]
    heard = [(s["offsets"]["from"] / 1000, s["text"].strip()) for s in seg if s["text"].strip()]
    script = [(w, i) for i, line in enumerate(l for l in (d / "script.txt").read_text().splitlines() if l.strip()) for w in line.split()]
    times = [None] * len(script)
    sm = difflib.SequenceMatcher(None, [norm(w) for w, _ in script], [norm(t) for _, t in heard], autojunk=False)
    for a, b, n in sm.get_matching_blocks():
        for k in range(n):
            times[a + k] = heard[b + k][0]
    known = [i for i, t in enumerate(times) if t is not None]
    print(f"voice check: {len(known)}/{len(script)} script words heard", file=sys.stderr)  # low = skipped/garbled lines, listen to it
    assert len(known) > len(script) * 0.6, f"only {len(known)}/{len(script)} words matched; narration and script.txt differ"
    for i in range(len(times)):  # interpolate words whisper misspelled (e.g. 2:13 -> 2013)
        if times[i] is None:
            lo = max([k for k in known if k < i], default=None)
            hi = min([k for k in known if k > i], default=None)
            t0 = times[lo] if lo is not None else 0.0
            t1 = times[hi] if hi is not None else t0 + 0.4 * (i - (lo or 0))
            a, b = (lo if lo is not None else -1), (hi if hi is not None else len(times))
            times[i] = t0 + (t1 - t0) * (i - a) / (b - a)
    for i in range(1, len(times)):
        times[i] = max(times[i], times[i - 1])
    return [(t, w, ln) for t, (w, ln) in zip(times, script)]


def ass_time(t):
    return f"{int(t // 3600)}:{int(t % 3600 // 60):02}:{t % 60:05.2f}"


def write_captions(words, end, path):
    head = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: W,Impact,135,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,2,0,1,9,4,2,60,60,600,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    lines = []
    for i, (t, w, _) in enumerate(words):
        nxt = words[i + 1][0] if i + 1 < len(words) else end
        red = w.startswith("*") or w.rstrip(".,!?\"'").endswith("*")
        text = w.replace("*", "").upper()
        color = r"\c&H1A1AE6&" if red else ""  # ASS colours are BGR
        lines.append(f"Dialogue: 0,{ass_time(t)},{ass_time(min(nxt, t + 1.2))},W,,0,0,0,,{{\\fscx75\\fscy75\\t(0,90,\\fscx100\\fscy100){color}}}{text}")
    path.write_text(head + "\n".join(lines) + "\n")


def shots(d: Path, words, end):
    """One script line = one beat; shots.txt line i lists its clips ('a | b' = two cuts). Returns [(start, end, clip_path|None)]."""
    sp = d / "shots.txt"
    plan = [l.split("|") for l in sp.read_text().splitlines() if l.strip()] if sp.exists() else []
    nlines = words[-1][2] + 1
    starts = [next(t for t, _, ln in words if ln == i) for i in range(nlines)]
    starts[0] = 0.0
    cuts = []
    for i, (a, b) in enumerate(zip(starts, starts[1:] + [end])):
        n = len(plan[i]) if i < len(plan) else max(1, round((b - a) / MAX_SHOT + 0.49))
        for k in range(n):
            clip = d / "footage" / f"L{i:02}_{k}.mp4"
            cuts.append((a + (b - a) * k / n, a + (b - a) * (k + 1) / n, clip if clip.exists() else None))
    return cuts


GRADE = f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},eq=brightness=-0.06:saturation=0.55:contrast=1.15,vignette=PI/3.2,noise=alls=10:allf=t,fps={FPS},format=yuv420p"


def background(cuts, end, out):
    if not any(c for _, _, c in cuts):  # generated placeholder: drifting dark gradient + grain + rare flicker
        run([FF, "-y", "-f", "lavfi", "-i", f"gradients=s={W}x{H}:r={FPS}:c0=0x05050a:c1=0x2a0808:c2=0x000000:n=3:speed=0.004:d={end}",
             "-vf", f"noise=alls=22:allf=t,vignette=PI/3,eq=eval=frame:brightness='-0.02-0.08*gt(sin(t*1.7)*sin(t*0.43),0.92)',format=yuv420p",
             "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", out])
        return
    parts, last = [], None
    for i, (a, b, src) in enumerate(cuts):
        src = src or last  # a line without footage holds the previous clip
        last = src
        seg = out.parent / f"seg{i:03}.mp4"
        off = min(0.5, max(0.0, duration(src) - (b - a) - 0.1))
        loop = ["-stream_loop", "-1"] if duration(src) < (b - a) else []
        z = f"scale={int(W*1.12)}:{int(H*1.12)}:force_original_aspect_ratio=increase,crop={W}:{H}:(iw-ow)/2:(ih-oh)/2*(1-t/{b-a:.2f})"  # slow push
        run([FF, "-y", *loop, "-ss", f"{off:.2f}", "-i", src, "-t", f"{b - a:.3f}", "-an", "-vf", f"{z},{GRADE}",
             "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", seg])
        parts.append(seg)
    lst = out.parent / "segs.txt"
    lst.write_text("".join(f"file '{p.name}'\n" for p in parts))
    run([FF, "-y", "-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", out])
    for p in parts:
        p.unlink()
    lst.unlink()


def main(d: Path):
    end = duration(d / "narration.mp3") + 1.0
    words = words_with_times(d)
    write_captions(words, end, d / "captions.ass")
    bg = d / "bg.mp4"
    background(shots(d, words, end), end, bg)
    # drone: brown noise + two detuned low sines (beating), all generated so there is no music licence to worry about
    drone = (f"anoisesrc=color=brown:amplitude=0.4:d={end},lowpass=f=160[n];sine=f=55:d={end}[s1];sine=f=58.2:d={end}[s2];"
             f"[n][s1][s2]amix=inputs=3,volume=0.5,afade=t=in:d=1.5,afade=t=out:st={end-1.5}:d=1.5[m];")
    fonts = "/System/Library/Fonts/Supplemental"
    run([FF, "-y", "-i", bg, "-i", d / "narration.mp3", "-filter_complex",
         drone + f"[1:a]apad[v];[v][m]amix=inputs=2:duration=shortest:weights='1 0.22',loudnorm=I=-14:TP=-1.5[a];"
         f"[0:v]ass={d / 'captions.ass'}:fontsdir={fonts}[vid]",
         "-map", "[vid]", "-map", "[a]", "-t", f"{end}", "-c:v", "libx264", "-preset", "medium", "-crf", "19",
         "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", d / "short.mp4"])
    bg.unlink()
    print(d / "short.mp4", f"{end:.1f}s", f"{len(words)} words")


if __name__ == "__main__":
    try:
        main(Path(sys.argv[1]).resolve())
    except subprocess.CalledProcessError as e:
        sys.exit(e.stderr.decode()[-2000:])
