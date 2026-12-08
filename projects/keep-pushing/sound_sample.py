"""22 s sound-only sample for Keep Pushing, from exact Sonniss GDC 2026 files. Run from the repo root."""
import glob, re, subprocess

ROOT = "sfx_library/sonniss/GDC2026"
OUT = "sfx_library/samples/keep_pushing_sound_sample.m4a"


def find(part):
    hits = [p for p in glob.glob(ROOT + "/**/*.wav", recursive=True) if part in p]
    assert len(hits) == 1, (part, hits)
    return hits[0]


def level(args, chain=""):
    err = subprocess.run(["ffmpeg", "-hide_banner", *args, "-af", chain + "volumedetect", "-f", "null", "-"], capture_output=True, text=True).stderr
    return float(re.search(r"max_volume: (-?[\d.]+)", err).group(1))


# (part of the file name, start s in the sample, length s, peak dB, extra filter, skip s into the file)
CUES = [
    ("Meadow Pipits", 0.0, 9.0, -16, "", 5),                        # morning
    ("Dense Immersive Group", 0.0, 9.0, -22, "", 10),               # the town
    ("Large Metal Box, Drag", 0.0, 9.0, -12, "asetrate=48000*0.6,aresample=48000,lowpass=f=900,", 5),  # stand-in: stone grinding
    ("Panting Male 02 04", 1.5, 2.5, -12, "", 0),                   # Sam pushing
    ("Booms_Vol2_011", 4.0, 3.5, -3, "", 0),                        # eyes open
    ("Werewolf Growl Menacing", 4.3, 3.0, -9, "asetrate=48000*0.75,aresample=48000,", 0),
    ("Wooden Hit, Dark", 7.5, 1.5, -6, "", 0),                      # eyes shut
    ("Strong Wind On Trees", 9.0, 4.0, -14, "", 10),                # evening
    ("Church Bells, Far", 9.0, 4.0, -14, "", 10),
    ("Booms_Vol2_075", 14.0, 4.0, -3, "", 0),                       # after 1 s of silence
    ("Aggressive Whisper Harsh", 14.8, 3.0, -8, "", 0),
    ("Forest Crickets, Birds, Connecticut 02", 17.0, 5.0, -16, "", 3),  # night
]

cmd, chains = ["ffmpeg", "-y", "-v", "error"], []
for i, (part, at, secs, peak, extra, skip) in enumerate(CUES):
    path = find(part)
    src = ["-ss", str(skip), "-t", str(secs * 2 + 4), "-i", path]
    cmd += src
    # only one-shots lose their lead-in silence; quiet beds would be eaten whole
    trim = "silenceremove=start_periods=1:start_threshold=-35dB," if skip == 0 else ""
    shape = f"aformat=sample_rates=48000:channel_layouts=stereo,{trim}{extra}atrim=0:{secs},"
    gain = peak - level(src, shape)  # measured on exactly the part that is used
    chains.append(f"[{i}:a]{shape}asetpts=PTS-STARTPTS,"
                  f"volume={gain:.1f}dB,afade=t=in:d=0.05,afade=t=out:st={secs - 0.4}:d=0.4,adelay={int(at * 1000)}:all=1[a{i}]")
mix = "".join(f"[a{i}]" for i in range(len(CUES))) + f"amix=inputs={len(CUES)}:normalize=0,atrim=0:22,alimiter=limit=0.89:level=disabled[out]"
subprocess.run(cmd + ["-filter_complex", ";".join(chains + [mix]), "-map", "[out]", "-c:a", "aac", "-b:a", "192k", OUT], check=True)
length = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", OUT], capture_output=True, text=True).stdout)
assert length > 21.5, f"sample too short: {length} s"
quiet = level(["-ss", "13.1", "-t", "0.8", "-i", OUT])
assert quiet < -40, f"the gap before the twist is not silent: {quiet} dB"
for a in range(0, 22, 2):
    print(f"{a:2d}-{a + 2:2d} s peak {level(['-ss', str(a), '-t', '2', '-i', OUT]):6.1f} dB")
print("gap peak", quiet, "->", OUT)
