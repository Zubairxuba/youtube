"""words_full.json + shots.json -> force.json: each line cuts just before these words ("word:2" = its 2nd hearing)."""
import json
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
CUTS = {2: "by is and", 3: "take she the every", 4: "i:2 and slid with", 5: "on saying snail", 6: "i hopped our slid", 7: "said around i'm",
 8: "slide jumped seven", 9: "small", 10: "stepped his long like", 11: "tape and map nobody", 12: "he unrolling i faster", 13: "straight i and ran",
 14: "jumped and two eight", 15: "i for he not", 16: "i see red", 17: "across last straight", 18: "so ducked and two eleven", 19: "curb with no",
 20: "snail his blue right", 21: "i leo i:2 chase", 22: "mom just she how", 23: "pushes maybe long pulls", 24: "walked around groan our into",
 25: "the you run", 26: "around mailbox bench nine", 27: "every around around:2 around:3 seven", 28: "bike fire trash four the:4 ringing",
 29: "and only blocking with", 30: "he spread wide like", 31: "walked around very on", 32: "slammed i through just", 33: "you she and",
 34: "mom so cut and slid with", 35: "i as carried take"}
out = {"1": [1.0, 1.9, 2.8]}
for line, spec in CUTS.items():
    s = SH[line - 1]; dur = s["end"] - s["start"]
    cuts = []
    for tok in spec.split():
        word, _, n = tok.partition(":")
        hits = [t for x, t in W[str(line)] if x == word]
        if len(hits) < int(n or 1):
            print(f"line {line}: word {tok!r} missing; words: {[x for x, _ in W[str(line)]]}"); continue
        x = round(hits[int(n or 1) - 1] - s["start"] - 0.05, 2)
        if x - (cuts[-1] if cuts else 0) >= 0.45 and dur - x >= 0.45:
            cuts.append(x)
        else:
            print(f"line {line}: cut at {tok} ({x:.2f}s) too close, dropped")
    out[str(line)] = cuts
json.dump(out, open("force.json", "w"))
