"""Transcribe each voiced line on its own and flag lines whose words differ from the script (Chatterbox can drop or garble words)."""
import json, re, subprocess, difflib
from pathlib import Path
T = json.loads(Path("timings.json").read_text())
L = [l.strip() for l in open("script.txt") if l.strip()]
M = "/Users/macbookm1max/Desktop/youtube/studio/models/ggml-base.en.bin"
NUM = {"15": "fifteen", "23": "twentythree", "19": "nineteen", "29": "twentynine", "39": "thirtynine", "38": "thirtyeight", "35": "thirtyfive", "30": "thirty", "27": "twentyseven", "21": "twentyone", "24": "twentyfour", "13": "thirteen", "18": "eighteen", "1": "one", "40": "forty", "11": "eleven", "12": "twelve", "300": "threehundred", "100": "onehundred", "360": "threehundredandsixty", "401": "fourhundredandone", "90": "ninety", "200": "twohundred", "20": "twenty", "50": "fifty", "55": "fiftyfive", "2": "two", "3": "three", "6": "six", "9": "nine", "10": "ten"}
norm = lambda s: [NUM.get(w, w) for w in re.sub(r"[^a-z0-9 ]", "", s.lower().replace("-", "")).split()]
for i, ((a, b), line) in enumerate(zip(T, L), 1):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(max(0, a - 0.05)), "-t", str(b - a + 0.15), "-i", "narration.mp3", "-ar", "16000", "-ac", "1", "qa/_l.wav"], check=True)
    heard = subprocess.run(["whisper-cli", "-m", M, "-f", "qa/_l.wav", "-nt", "-np"], capture_output=True, text=True).stdout.strip()
    r = difflib.SequenceMatcher(None, "".join(norm(line)), "".join(norm(heard))).ratio()
    if r < 0.93:
        print(f"{i:2} {r:.2f} {b - a:.1f}s  script: {line}\n          heard: {heard}")
