"""Generate the pictures for a video with FLUX.2 [klein] 4B on Cloudflare Workers AI (free tier, ~90 pictures/day).

usage: python3 gen_images.py <video_dir> [beat numbers to redo, e.g. 5 17]   (beat numbers count from 0)
beats.txt: 'narration || visual [| visual ...] [|| sfx]'
  - a visual using cast tokens ({YOU} {CAVEMAN} {PUP} {CAT}) is drawn from those characters' reference pictures,
    so the same characters appear in every scene
  - 'CARD: text ~ icon' is a word card: only the small doodle icon is generated here, render_long.py draws the card
style.json: {"style": "...", "cast": {"{YOU}": ["cast/you_ref.png", "the stick figure in the blue t-shirt"], ...}}
"""
import base64, hashlib, json, re, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).parent
ENV = dict(l.strip().split("=", 1) for l in (HERE / ".env").read_text().splitlines() if "=" in l)
MODEL = "@cf/black-forest-labs/flux-2-klein-4b"
URL = f"https://api.cloudflare.com/client/v4/accounts/{ENV.get('CLOUDFLARE_ACCOUNT')}/ai/run/{MODEL}"
# words that mean "a person" - scenes may only show the cast (user rule: same characters in the whole video)
PEOPLE = r"\b(man|men|woman|women|person|people|family|child|children|kid|kids|boy|girl|baby|babies|archaeologist|scientist|hunter|tribe|crowd|villager|friend|friends|mother|father)\b"


def style(d):
    return json.loads((d / "style.json").read_text())


def beats(d):
    return [l.split("||") for l in (d / "beats.txt").read_text().splitlines() if "||" in l and not l.startswith("#")]


def visuals(field):
    return [v.strip() for v in field.split("|") if v.strip()]


def card_icon(v):
    """'CARD: text ~ icon' -> 'icon' (or None)."""
    return v.split("~", 1)[1].strip() if v.startswith("CARD:") and "~" in v else None


def request(d, v):
    """(prompt, reference image paths, width, height) for one visual."""
    st = style(d)
    icon = card_icon(v)
    if icon:
        return f"a single simple doodle icon of {icon}, centered, isolated on a plain white background, {st['style']}", [], 512, 512
    cast = [t for t in re.findall(r"\{[A-Z]+\}", v) if t in st.get("cast", {})]
    cast = list(dict.fromkeys(cast))[:4]  # klein takes at most 4 reference images
    text = v
    for t in cast:
        text = text.replace(t, st["cast"][t][1])
    if cast:
        refs = ", ".join(f"image {n}: {st['cast'][t][1]}" for n, t in enumerate(cast, 1))
        text = (f"Using the exact characters from the reference images ({refs}), with the same faces, hair, clothes, colors "
                f"and line style: {text}. Only these characters appear, no other people or animals")
    return f"{text}. {st['style']}", [HERE / st["cast"][t][0] for t in cast], 1344, 768


def image_path(d, v):
    """Named after everything that shapes the picture (model, prompt, size, reference files), so nothing stale is reused."""
    prompt, refs, w, h = request(d, v)
    key = "|".join([MODEL, prompt, f"{w}x{h}"] + [hashlib.sha1(r.read_bytes()).hexdigest() for r in refs])
    return d / "images" / (hashlib.sha1(key.encode()).hexdigest()[:12] + ".jpg")


def cast_check(d):
    """Refuse prompts that mention people outside the cast, before any request is made."""
    bad = []
    for i, b in enumerate(beats(d)):
        for v in visuals(b[1]):
            if not v.startswith("CARD:") and re.search(PEOPLE, re.sub(r"\{[A-Z]+\}", "", v), re.I):
                bad.append(f"  beat {i}: {v[:100]}")
    if bad:
        raise SystemExit("Cast check failed - these pictures would add people outside the cast:\n" + "\n".join(bad))


def make(d, i, v, out, bump=0):
    prompt, refs, w, h = request(d, v)
    err = ""
    for attempt in range(5):
        form = ["-F", f"prompt={prompt}", "-F", f"width={w}", "-F", f"height={h}", "-F", f"seed={1000 + i + bump + attempt * 7919}"]
        for n, r in enumerate(refs):
            form += ["-F", f"input_image_{n}=@{r}"]
        r = subprocess.run(["curl", "-s", "-m", "180", URL, "-H", f"Authorization: Bearer {ENV['CLOUDFLARE_TOKEN']}", *form],
                           capture_output=True, text=True)
        try:
            res = json.loads(r.stdout)
        except json.JSONDecodeError:
            err = r.stdout[:200] or r.stderr[:200]
            time.sleep(5 * (attempt + 1))
            continue
        if res.get("success"):
            out.write_bytes(base64.b64decode(res["result"]["image"]))
            return f"B{i:03} ok"
        err = json.dumps(res.get("errors"))[:300]
        if "allocation" in err.lower() or "quota" in err.lower() or "neuron" in err.lower():
            raise SystemExit(f"Cloudflare free allowance used up for today ({err}). Re-run tomorrow; finished pictures are kept.")
        time.sleep(5 * (attempt + 1))  # rate limits / transient errors / safety-filter false positives (new seed)
    return f"B{i:03} FAILED: {err}"


def main(d, redo):
    cast_check(d)
    (d / "images").mkdir(exist_ok=True)
    jobs = [(i, v, image_path(d, v)) for i, b in enumerate(beats(d)) for v in visuals(b[1])
            if not v.startswith("CARD:") or card_icon(v)]
    jobs = [j for j in jobs if j[0] in redo or (not redo and not j[2].exists())]
    with ThreadPoolExecutor(4) as pool:
        bump = int(time.time()) % 100000 if redo else 0  # a redo needs a new seed, or it returns the same picture
        for msg in pool.map(lambda j: make(d, *j, bump), jobs):
            print(msg, flush=True)


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve(), {int(x) for x in sys.argv[2:]})
