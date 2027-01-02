"""Downloads the real recordings behind the game's sounds: CC0 clips of the FSD50K set (Freesound).  python tools/fetch_sounds.py
Reads tools/sound_cast.txt (name: id id ...), writes sound_src/<id>.wav and docs/SOUND_CREDITS.md. Uses tools/sound_meta.json; the full catalogue (to choose new sounds) is unpacked from tools/sound_catalogue.zip into sound_src/meta/."""
import json, os, re, sys, zipfile, urllib.request, concurrent.futures as cf
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S = R + "/sound_src"; os.makedirs(S, exist_ok=True)
meta = {}
if not os.path.exists(f"{S}/meta/dev.json") and os.path.exists(R + "/tools/sound_catalogue.zip"): zipfile.ZipFile(R + "/tools/sound_catalogue.zip").extractall(S + "/meta")
full = os.path.exists(f"{S}/meta/dev.json")              # the whole FSD50K catalogue, needed only to choose new sounds
for s in ("dev", "eval"):
    for k, v in (json.load(open(f"{S}/meta/{s}.json", encoding="utf-8")) if full else json.load(open(R + "/tools/sound_meta.json", encoding="utf-8"))[s]).items(): meta[k] = (s, v)
cast = {}
for line in open(R + "/tools/sound_cast.txt", encoding="utf-8"):
    line = line.split("#")[0].strip()
    if line: n, ids = line.split(":"); cast[n.strip()] = ids.split()
ids = sorted({i for v in cast.values() for i in v})
bad = [i for i in ids if i not in meta or "zero" not in meta[i][1]["license"]]
if bad: sys.exit(f"not CC0 or not in the set: {bad}")
def get(i):
    p = f"{S}/{i}.wav"
    if os.path.exists(p) and os.path.getsize(p) > 1000: return
    u = f"https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/{meta[i][0]}/{i}.wav"
    for t in range(4):
        try:
            d = urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "sound-fetch/1.0"}), timeout=60).read()
            assert d[:4] == b"RIFF"; open(p, "wb").write(d); return
        except Exception as e: err = e
    print("failed", i, err)
with cf.ThreadPoolExecutor(6) as ex: list(ex.map(get, ids))
o = ["# Sound credits", "", "Real recordings, all released as CC0 on Freesound and taken from the FSD50K dataset", "(Fonseca et al., 2020, dataset CC BY 4.0). They were cut, cleaned, layered and mixed for this game.", "", "| Used for | Recording | By |", "|---|---|---|"]
for n, v in cast.items():
    for i in v: m = meta[i][1]; o.append(f"| {n} | [{re.sub(r'[|]', ' ', m['title'].strip())}](https://freesound.org/s/{i}/) | {m['uploader'].split('@')[0]} |")
open(R + "/docs/SOUND_CREDITS.md", "w", encoding="utf-8").write("\n".join(o) + "\n"); print(len(ids), "clips", sum(os.path.exists(f"{S}/{i}.wav") for i in ids), "on disk")
