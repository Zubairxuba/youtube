"""Render a 16:9 video from beats: pictures + word cards with gentle motion, narration, music bed, sound effects.

usage: studio/venv/bin/python render_long.py <video_dir>
needs: beats.txt ('text || visual [| visual ...] [|| sfx]'), style.json, images/ (gen_images.py), narration.mp3 + timings.json (voice.py)
writes: video.mp4 (1920x1080) and subtitles.srt (upload to YouTube as captions)
visuals: a beat's time is split evenly between its visuals; 'CARD: text ~ icon' is drawn by cards.py and gets a 'pop'
sfx: pop | whoosh | knock | ring | stinger | heartbeat[:secs] | wind[:secs]   (all synthesised: nothing to copyright-claim)
style.json "render": {"grade", "grain", "vignette", "zoom", "drone", "music", "music_volume"}; the defaults are the
horror look, so archived horror videos render exactly as before.
"""
import json, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from gen_images import card_icon, image_path, visuals

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
FP = "/opt/homebrew/opt/ffmpeg-full/bin/ffprobe"
HERE = Path(__file__).parent
FPS, TAIL = 30, 3.0
DEFAULTS = {"grade": True, "grain": True, "vignette": True, "zoom": 0.15, "drone": True, "music": None, "music_volume": 0.15}
SFX = {  # name: (aevalsrc expression or None for wind, default seconds, mix volume)
    "pop": ("0.7*sin(2*PI*(500+900*t)*t)*exp(-t*35)", 0.2, 0.5),
    "whoosh": ("(random(0)-0.5)*pow(sin(PI*t/0.7),2)", 0.7, 0.35),
    "tick": ("0.8*sin(2*PI*2400*mod(t,1))*exp(-mod(t,1)*180)", 3, 0.5),
    "knock": ("if(lt(t,2.1),(0.9*sin(2*PI*85*mod(t,0.7))+0.5*(random(0)-0.5))*exp(-30*mod(t,0.7)),0)", 2.4, 1.0),
    "ring": ("if(lt(mod(t,3),1.6),0.18*(sin(2*PI*440*t)+sin(2*PI*480*t))*(0.6+0.4*sin(2*PI*20*t)),0)", 6, 0.6),
    "stinger": ("0.9*sin(2*PI*42*t)*exp(-1.5*t)+0.5*(random(0)-0.5)*exp(-6*t)+0.25*sin(2*PI*(220+80*t)*t)*exp(-2*t)", 3, 0.9),
    "heartbeat": ("0.9*(sin(2*PI*50*mod(t,0.85))*exp(-22*mod(t,0.85))+gt(mod(t,0.85),0.25)*sin(2*PI*45*(mod(t,0.85)-0.25))*exp(-22*(mod(t,0.85)-0.25)))", 6, 0.8),
    "wind": (None, 30, 0.45),
}


def run(cmd):
    r = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    if r.returncode:
        raise SystemExit(r.stderr.decode()[-2000:])


def duration(p):
    return float(subprocess.check_output([FP, "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)]))


def segment(img, i, frames, out, rs):
    zm = 1 + rs["zoom"]
    moves = [  # (z, x, y), cycled so consecutive pictures move differently
        (f"1+{rs['zoom']}*on/{frames}", "iw/2-(iw/zoom/2)", "ih/2-(ih/zoom/2)"),
        (f"{zm}-{rs['zoom']}*on/{frames}", "iw/2-(iw/zoom/2)", "ih/2-(ih/zoom/2)"),
        (f"{zm}", f"(iw-iw/zoom)*on/{frames}", "ih/2-(ih/zoom/2)"),
        (f"{zm}", f"(iw-iw/zoom)*(1-on/{frames})", "ih/2-(ih/zoom/2)"),
    ]
    z, x, y = moves[i % len(moves)]
    vf = [f"scale=3840:2160:force_original_aspect_ratio=increase,crop=3840:2160",  # upscale first: zoompan jitters on small images
          f"zoompan=z='{z}':x='{x}':y='{y}':d={frames}:s=1920x1080:fps={FPS}"]
    vf += ["eq=contrast=1.05:saturation=0.95"] * rs["grade"] + ["vignette=PI/5"] * rs["vignette"] + ["noise=alls=5:allf=t"] * rs["grain"]
    run([FF, "-y", "-i", img, "-vf", ",".join(vf + ["format=yuv420p"]), "-frames:v", str(frames),
         "-c:v", "libx264", "-preset", "veryfast", "-crf", "19", out])


def sfx_file(name, secs):
    out = HERE / "sfx" / f"{name}_{secs:g}.wav"
    if out.exists():
        return out
    out.parent.mkdir(exist_ok=True)
    expr = SFX[name][0]
    if expr:
        run([FF, "-y", "-f", "lavfi", "-i", f"aevalsrc='{expr}':s=44100:d={secs}", "-af", f"afade=t=out:st={max(0, secs - 0.5)}:d={min(0.5, secs)}", out])
    else:  # wind: band-passed pink noise with slow gusts
        run([FF, "-y", "-f", "lavfi", "-i", f"anoisesrc=color=pink:amplitude=0.6:d={secs}:r=44100",
             "-af", f"bandpass=f=500:width_type=h:w=400,volume='0.35+0.25*sin(2*PI*t/6)':eval=frame,afade=t=in:d=3,afade=t=out:st={secs - 3}:d=3", out])
    return out


def srt(texts, timings, out):
    ts = lambda t: f"{int(t // 3600):02}:{int(t % 3600 // 60):02}:{int(t % 60):02},{int(t % 1 * 1000):03}"
    out.write_text("\n".join(f"{n}\n{ts(a)} --> {ts(b)}\n{t}\n" for n, (t, (a, b)) in enumerate(zip(texts, timings), 1)))


def main(d):
    st = json.loads((d / "style.json").read_text())
    rs = {**DEFAULTS, **st.get("render", {})}
    beats = [[p.strip() for p in l.split("||")] for l in (d / "beats.txt").read_text().splitlines() if "||" in l and not l.startswith("#")]
    timings = json.loads((d / "timings.json").read_text())
    assert len(beats) == len(timings), f"{len(beats)} beats but {len(timings)} voiced lines; re-voice after editing beats.txt"
    missing = [i for i, b in enumerate(beats) for v in visuals(b[1])
               if (not v.startswith("CARD:") or card_icon(v)) and not image_path(d, v).exists()]
    assert not missing, f"missing pictures for beats {sorted(set(missing))}; run gen_images.py"
    try:  # voice check: how much of the script Whisper hears (low = skipped or garbled lines; listen to those)
        from render_short import words_with_times
        words_with_times(d)
    except AssertionError as e:
        print("voice check:", e, file=sys.stderr)

    end = duration(d / "narration.mp3") + TAIL
    starts = [round(a * FPS) for a, _ in timings] + [round(end * FPS)]
    starts[0] = 0
    work = d / "segs"
    work.mkdir(exist_ok=True)
    jobs, cues = [], []  # jobs: (picture, frames); cues: (seconds, sfx name, sfx seconds)
    for i, b in enumerate(beats):
        vs = visuals(b[1])
        a, z = starts[i], starts[i + 1]
        for k, v in enumerate(vs):
            f0, f1 = a + (z - a) * k // len(vs), a + (z - a) * (k + 1) // len(vs)
            if v.startswith("CARD:"):
                from cards import make_card
                pic = work / f"card_{len(jobs):04}.png"
                make_card(v[5:].split("~")[0].strip(), image_path(d, v) if card_icon(v) else None, pic)
                cues.append((f0 / FPS, "pop", SFX["pop"][1]))
            else:
                pic = image_path(d, v)
            jobs.append((pic, f1 - f0))
        for tag in (b[2].split(",") if len(b) > 2 and b[2] else []):
            name, _, secs = tag.strip().partition(":")
            cues.append((timings[i][0], name, float(secs or SFX[name][1])))
    segs = [work / f"S{n:04}.mp4" for n in range(len(jobs))]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda n: segment(jobs[n][0], n, jobs[n][1], segs[n], rs), range(len(jobs))))
    (work / "list.txt").write_text("".join(f"file '{s.name}'\n" for s in segs))
    run([FF, "-y", "-f", "concat", "-safe", "0", "-i", work / "list.txt", "-c", "copy", work / "video_only.mp4"])

    inputs, graph, mix = ["-i", work / "video_only.mp4", "-i", d / "narration.mp3"], [], []
    for t, name, secs in cues:
        inputs += ["-i", sfx_file(name, secs)]
        ms = int(t * 1000)
        graph.append(f"[{inputs.count('-i') - 1}:a]volume={SFX[name][2]},adelay={ms}|{ms}[s{len(mix)}]")
        mix.append(f"[s{len(mix)}]")
    graph.append("[1:a]apad,asplit=2[v][key]" if rs["music"] else "[1:a]apad[v]")  # the voice also drives music ducking
    beds, weights = [], []
    if rs["drone"]:
        graph.append(f"anoisesrc=color=brown:amplitude=0.4:d={end},lowpass=f=160[n];sine=f=55:d={end}[s1];sine=f=58.2:d={end}[s2];"
                     f"[n][s1][s2]amix=inputs=3,volume=0.5,afade=t=in:d=3,afade=t=out:st={end - 3}:d=3[drone]")
        beds, weights = ["[drone]"], ["0.22"]
    if rs["music"]:  # music bed: looped, faded, and ducked under the voice
        inputs += ["-stream_loop", "-1", "-i", HERE / rs["music"]]
        graph.append(f"[{inputs.count('-i') - 1}:a]volume={rs['music_volume']},afade=t=in:d=2,afade=t=out:st={end - 3}:d=3[mus];"
                     f"[mus][key]sidechaincompress=threshold=0.02:ratio=3:attack=30:release=500[bed]")
        beds, weights = beds + ["[bed]"], weights + ["1"]
    w = " ".join(["1"] + weights + ["0.5"] * len(mix))  # sfx at 0.5 x their own volume, as in the horror mix
    graph.append(f"[v]{''.join(beds)}{''.join(mix)}amix=inputs={1 + len(beds) + len(mix)}:duration=first:normalize=0:"
                 f"weights='{w}',loudnorm=I=-14:TP=-1.5[a]")
    graph.append(f"[0:v]fade=t=in:d=1,fade=t=out:st={end - 2}:d=2[vid]")
    run([FF, "-y", *inputs, "-filter_complex", ";".join(graph), "-map", "[vid]", "-map", "[a]", "-t", f"{end}",
         "-c:v", "libx264", "-preset", "slow", "-b:v", "6M", "-maxrate", "8M", "-bufsize", "12M",  # ~6 Mbps: YouTube re-encodes anyway
         "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", d / "video.mp4"])
    srt([b[0] for b in beats], timings, d / "subtitles.srt")
    for s in work.iterdir():
        s.unlink()
    work.rmdir()
    print(d / "video.mp4", f"{int(end // 60)}:{int(end % 60):02}")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
