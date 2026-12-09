"""Sound + final video for "Keep Climbing". Run with studio/venv/bin/python.

  assemble.py audio   # exact owned files (Sonniss GDC, Kenney CC0) + polished voice -> final/full_audio.wav
  assemble.py video   # final/take.mp4 (screen recording, one white sync flash 0.5 s before t=0) -> full_video.mp4
"""
import json, random, re, subprocess, sys
from functools import lru_cache
from pathlib import Path

sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/studio/blender")
import finish_sample as F  # noqa: E402

HERE = Path(__file__).resolve().parent
FIN = HERE / "final"
LIB = HERE.parents[1] / "sfx_library"
FPS, SR = 30, 48000
shots = json.loads((HERE / "shots.json").read_text())
END = shots[-1]["end"]
END_F = round(END * FPS)
E = {e["id"]: (e["frame"] - 1) / FPS for e in json.loads((HERE / "events.json").read_text())}
FILES = sorted([*LIB.glob("sonniss/**/*.wav"), *LIB.glob("kenney/**/*.ogg")])


@lru_cache(maxsize=None)
def find(part):
    hits = [p for p in FILES if part in p.name]
    assert len(hits) == 1, (part, [h.name for h in hits])
    return hits[0]


def L(n, d=0.0):
    return shots[n - 1]["start"] + d


LOW = "asetrate=48000*{},aresample=48000,"


def cues():
    """(file name part, at s, length s, peak dB, extra filter, skip s into the file, is a bed)"""
    c = []
    def one(name, at, secs, peak, extra="", skip=0.0): c.append((name, at, secs, peak, extra, skip, False))
    def bed(name, at, until, peak, extra="", skip=0.0): c.append((name, at, until - at, peak, extra, skip, True))
    drag, factory = "Large Metal Box, Drag", "Factory Loop Heavy Machinery"
    stop = E["stop14"]
    # the machine: gets higher and louder as the stair speeds up, dies when everyone sits
    bed(factory, 0, L(7), -18, "", 3)
    bed(drag, 0, L(4), -17, LOW.format(0.7) + "lowpass=f=1600,", 5)
    bed(drag, L(4), E["yank5"], -23, LOW.format(0.45) + "lowpass=f=900,", 14)
    bed(drag, E["yank5"], L(8), -16, LOW.format(0.75) + "lowpass=f=1800,", 20)
    bed(drag, L(8), E["shout12"], -9, LOW.format(1.25), 25)
    bed(factory, L(7), E["sit12"], -12, LOW.format(1.3), 20)
    bed(drag, E["shout12"], E["all13"], -14, LOW.format(0.9) + "lowpass=f=1800,", 33)
    bed(drag, E["all13"], stop, -18, LOW.format(0.55) + "lowpass=f=1000,", 40)
    bed("Fire Crackling Crunchy Flame Burn 03", 0, stop, -22)
    bed("Dense Immersive Group", 0, E["sit12"], -27, "", 10)
    bed("ChimneyWind05", L(15), END, -24, "", 20)   # silence from the stop's ring to line 15
    bed("Meadow Pipits", L(15), END, -15, "", 5)
    one("Booms_Vol2_214", 0.0, 2.0, -7)                       # frame 1
    one("METAL SWING HIT", 1.35, 2.0, -7)                      # the crate goes in
    for i in range(4):
        one(f"impactPlank_medium_00{i}", 1.38 + i * 0.09, 0.6, -8)
    one("Metal Hit Thud Thump Low Ring Geofon 1", E["teeth1"], 1.2, -12)
    one("impactSoft_heavy_001", E["sit4"], 0.5, -10)
    one("Metal Scrape Low Tonal LFE 4", E["slow4"] - 0.3, 2.6, -10)
    one("Panting Male 02 04", 2.4, 1.6, -17)
    one("Wind, Rush, Whoosh, Long", E["yank5"], 1.0, -11)
    one("WHIP Snap Crack 05", E["bite6"], 1.2, -4)
    one("METAL SWING HIT", E["bite6"] + 0.05, 1.5, -12, LOW.format(1.2))
    one("Designed Metal Bowed Screech", E["fast8"] - 0.2, 3.2, -9, LOW.format(1.15))
    one("Dry Ice High Metal Squeal", E["fast8"] + 0.1, 2.0, -12)
    one("impactSoft_heavy_002", E["fall9"], 0.6, -5)
    one("Booms_Vol2_214", E["fall9"], 1.4, -11)
    one("impactSoft_medium_000", E["catch10"], 0.5, -7)
    one("Panting Male 02 04", E["catch10"] + 0.1, 2.4, -12, LOW.format(0.9))
    one("Booms_Vol2_011", E["turn11"], 2.4, -6)
    one("Booms_Vol2_214", E["shout12"], 1.2, -10)
    for i in range(10):                                        # row after row sitting down
        one(f"impactSoft_medium_00{i % 5}", E["mom13"] + i * 0.2, 0.4, -9 - (i % 3) * 2)
    one("Police Officer Cough Vocal Male 11", E["cough14"], 1.2, -12, LOW.format(0.55))
    one("Police Officer Cough Vocal Male 11", E["cough14"] + 0.45, 1.2, -15, LOW.format(0.45))
    one("Metal Hit Thud Thump Low Ring Geofon 1", stop, 1.4, -4)
    one("Church Bells, Far", E["meadow15"], 3.0, -15, "", 30)
    one("Church Bells, Far", E["end_swell"], END - E["end_swell"], -15, "", 45)
    rnd = random.Random(7)                                     # feet on stone: (from, to, steps per second, peak)
    for a, b, rate, peak in ((0, E["sit4"], 4, -17), (E["slow4"], E["yank5"], 1.5, -20), (E["yank5"], L(7), 4, -18),
                             (L(7, 0.6), L(10), 11, -12), (L(11), E["sit12"], 10, -13), (E["sit12"], E["all13"], 5, -18)):
        t = a + 0.05
        while t < b - 0.05:
            one(f"footstep0{rnd.randrange(10)}", t, 0.25, peak + rnd.uniform(-3, 1))
            t += (1 / rate) * rnd.uniform(0.75, 1.25)
    return c


@lru_cache(maxsize=None)
def shaped_peak(path, secs, skip, shape):
    err = subprocess.run([F.FF, "-hide_banner", "-ss", str(skip), "-t", str(secs * 2 + 4), "-i", path, "-af", shape + "volumedetect",
                          "-f", "null", "-"], capture_output=True, text=True).stderr
    return float(re.search(r"max_volume: (-?[\d.]+)", err).group(1))


def polish_voice():
    nar, raw = FIN / "narration.mp3", FIN / "narration_raw.mp3"
    if not raw.exists():
        nar.rename(raw)
    F.run([F.FF, "-y", "-i", raw, "-af", "highpass=f=80,equalizer=f=220:t=q:w=1:g=2,equalizer=f=3500:t=q:w=1.2:g=1.5,"
           "deesser=i=0.4,acompressor=threshold=-20dB:ratio=2.5:attack=8:release=120:makeup=2", "-codec:a", "libmp3lame", "-qscale:a", "2", nar])


def audio():
    polish_voice()
    ins, graph, tags = ["-i", FIN / "narration.mp3"], [], []
    for i, (part, at, secs, peak, extra, skip, is_bed) in enumerate(cues()):
        assert 0 <= at < END and secs > 0, (part, at, secs)
        path, secs = find(part), round(min(secs, END - at), 3)
        # only one-shots lose their lead-in silence; quiet beds would be eaten whole
        trim = "" if is_bed or skip else "silenceremove=start_periods=1:start_threshold=-35dB,"
        shape = f"aformat=sample_rates=48000:channel_layouts=stereo,{trim}{extra}atrim=0:{secs},"
        gain = peak - shaped_peak(path, secs, skip, shape)
        fade = min(0.4 if is_bed else 0.12, secs / 3)
        ins += ["-ss", str(skip), "-t", str(secs * 2 + 4), "-i", path]
        graph.append(f"[{i + 1}:a]{shape}asetpts=PTS-STARTPTS,volume={gain:.1f}dB,afade=t=in:d={fade if is_bed else 0.005},"
                     f"afade=t=out:st={secs - fade:.3f}:d={fade:.3f},adelay={int(at * 1000)}:all=1[a{i}]")
        tags.append(f"[a{i}]")
    # nothing dynamic touches the voice; the effects duck under it
    graph.append("[0:a]aresample=48000,aformat=channel_layouts=stereo,volume=12dB,alimiter=limit=0.75:attack=3:release=80:level=disabled,apad,asplit[v][key]")
    graph.append(f"{''.join(tags)}amix=inputs={len(tags)}:normalize=0,apad[sb];[sb][key]sidechaincompress=threshold=0.05:ratio=4:attack=15:release=350[sfx]")
    graph.append("[v][sfx]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.6:attack=5:release=60:level=disabled[out]")
    raw = FIN / "mix_raw.wav"
    F.run([F.FF, "-y", *ins, "-filter_complex", ";".join(graph), "-map", "[out]", "-t", f"{END:.3f}", "-ar", str(SR), "-c:a", "pcm_s16le", raw])
    i, tp = F.loudness(raw)
    gain = min(F.TARGET_I - i, F.TARGET_TP - tp)
    F.run([F.FF, "-y", "-i", raw, "-af", f"volume={gain:.2f}dB", "-ar", str(SR), "-c:a", "pcm_s16le", FIN / "full_audio.wav"])
    print(f"{len(tags)} cues; mix {i:.1f} LUFS / {tp:.1f} dBTP, gain {gain:+.2f} dB -> final {F.loudness(FIN / 'full_audio.wav')}")


def flash_time(take):
    """Timestamp of the white sync flash. By pts, not frame count: a take can start with a gap (0.33 s on 2026-12-09)."""
    r = subprocess.run([F.FF, "-i", take, "-vf", "scale=27:48,signalstats,metadata=print:key=lavfi.signalstats.YAVG", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    frames = re.findall(r"pts_time:([\d.]+)[^\n]*\n[^\n]*YAVG=([\d.]+)", r)
    return next(float(t) for t, y in frames if float(y) > 200)


# The take is Studio's WHOLE landscape viewport (3144x1932). Two outputs are cut from it:
#   full_video.mp4    9:16 Short = the centre strip the camera framed for (1080x1920)
#   full_video_16x9.mp4  16:9 long-format = full width, starting below Roblox's corner buttons (1920x1080)
def crops(take):
    """Both crops computed from the take's real resolution (the camera composes for the same strip, from ViewportSize)."""
    W, H = map(int, subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height",
                                    "-of", "csv=p=0", take], capture_output=True, text=True).stdout.strip().split(",")[:2])
    sw = round(H * 9 / 16) // 2 * 2                     # 9:16 strip: centred, full height
    sh = round(W * 9 / 16) // 2 * 2                     # 16:9: full width, bottom-aligned (drops Roblox's corner buttons)
    if sh > H:                                          # viewport too wide for a full-width 16:9 (4096x2014): centre crop, full height
        cw = round(H * 16 / 9) // 2 * 2
        c169 = f"crop={cw}:{H}:{(W - cw) // 2}:0,scale=1920:1080:flags=lanczos"
    else:
        c169 = f"crop={W}:{sh}:0:{H - sh},scale=1920:1080:flags=lanczos"
    # the device toolbar of Studio's Play mode ("Current device / Wifi / Auto") can sit on top of the viewport (2026-11-25): the viewport is the BOTTOM
    # [CAMVP] h x2 rows of the take; crop the toolbar and the 2 px selection border off (the camera framed the strip for the viewport height)
    log = HERE / "qa" / "camlog.txt"
    m = re.search(r"\[CAMVP\] (\d+) (\d+)", log.read_text()) if log.exists() else None
    vh = int(m.group(2)) * 2 if m else H
    off = H - vh if H - vh > 8 else 0
    Hs = H - off - (8 if off else 0)
    sw = round(Hs * 9 / 16) // 2 * 2
    return {"full_video.mp4": f"crop={sw}:{Hs}:{(W - sw) // 2}:{off + (4 if off else 0)},scale=1440:2560:flags=lanczos",
            "full_video_16x9.mp4": c169}


# stale frames the camera could not mark itself: (first bad, first good, frame to hold), from studio/templates/flashes.py on THIS take
STRAY = []


def video():
    take = FIN / "take.mp4"
    t0 = flash_time(take) + 0.5 + 0.028   # per take, from cut_sync.py (median -0.150 s at 0.178)
    end = END_F / FPS
    look = "vignette=PI/10,eq=contrast=1.02:saturation=1.03:gamma=1.12,format=yuv420p"   # take measured 77 over the first 2 s at 1.0 (KIT K4)
    # BLINK FIX: DirectorCam logs "[REPLAN] key cut=<s> t=<s>" when a shot's first frames aimed at a stale spot.
    # Replace those frames with the first good one (freezeframes), so nothing flashes at the cut.
    log = FIN.parent / "qa" / "camlog.txt"   # written by DirectorCam v2 through the bridge
    if not log.exists(): log = FIN.parent / "qa" / "camqa.txt"   # older projects: pasted Studio output
    fixes = []
    if log.exists():
        for cut, t in re.findall(r"\[REPLAN\] \S+ cut=([\d.]+) t=([\d.]+)", log.read_text()):
            a, b = round(float(cut) * FPS), round(float(t) * FPS) + 1
            if 0 <= a <= b < END_F - 1 and b - a <= 15:
                fixes.append((a, b))
    print(f"blink fix: {len(fixes)} cut(s) cleaned")
    for name, crop in crops(take).items():
        if name != "full_video.mp4": continue   # Shorts only
        g, cur = ["[0:v]fps=30[v0]"], "[v0]"   # fps first, so freezeframes counts the same frames as the output
        for i, (a, b) in enumerate(fixes):
            g.append(f"{cur}split[x{i}][y{i}];[x{i}][y{i}]freezeframes=first={max(0, a - 1)}:last={b}:replace={b + 1}[f{i}]")   # a - 1: the stale frame can land one early
            cur = f"[f{i}]"
        for i, (a, b, hold) in enumerate(STRAY):
            g.append(f"{cur}split[u{i}][w{i}];[u{i}][w{i}]freezeframes=first={a}:last={b - 1}:replace={hold}[s{i}]")
            cur = f"[s{i}]"
        rf = HERE / "reframe.json"
        # the crop filter's n runs one behind the output frame index (measured 2026-11-30), hence n+1
        if rf.exists() and json.loads(rf.read_text()):   # per-beat sideways shift of the 9:16 crop (reframe.py)
            m = re.match(r"crop=(\d+):(\d+):(\d+):(\d+),(.*)", crop)
            w, h, x0, y0, rest = m.groups()
            unit = (2 * int(x0) + int(w)) / 640
            terms = []
            for a, z, o0, o1, n in json.loads(rf.read_text()):
                u = f"clip((n+1-{a})/{max(1, n)},0,1)"
                terms.append(f"between(n+1,{a},{z})*({o0 * unit:.0f}+{(o1 - o0) * unit:.0f}*{u}*{u}*(3-2*{u}))")
            crop = f"crop=w={w}:h={h}:x='{x0}+" + "+".join(terms) + f"':y={y0},{rest}"
        g.append(f"{cur}{crop},{look}" + ",setsar=1[vout]")
        F.run([F.FF, "-y", "-ss", f"{t0:.3f}", "-t", f"{end:.3f}", "-i", take, "-i", FIN / "full_audio.wav",
               "-filter_complex", ";".join(g), "-map", "[vout]", "-map", "1:a", "-r", str(FPS),
               "-c:v", "libx264", "-preset", "medium", "-crf", "8",
               "-c:a", "aac", "-b:a", "192k", "-ar", str(SR), "-t", f"{end:.3f}", "-movflags", "+faststart", FIN / "assembled.mp4"])
        F.run([sys.executable, HERE / "repair.py", FIN / "assembled.mp4", HERE / name])
        print(HERE / name, f"story starts {t0:.2f}s into the take, {end:.2f}s long")


if __name__ == "__main__":
    {"audio": audio, "video": video}[sys.argv[1]]()
