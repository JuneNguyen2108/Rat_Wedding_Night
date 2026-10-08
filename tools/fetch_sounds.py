# Downloads the game's CC0 / public-domain sounds and prepares them for Godot (requirements §13 audio, M6).
#   python tools/fetch_sounds.py            (needs ffmpeg on PATH, numpy)
# Sources: Kenney packs (CC0) and Wikimedia Commons files whose licence metadata says CC0 or public domain (checked
# through the Commons API on every run: a file that is not CC0/PD is skipped). Output: godot/assets/audio/<id>.ogg,
# credits appended to docs/ASSETS.md (section "Sounds").
import io, json, os, re, shutil, subprocess, sys, tempfile, time, urllib.error, urllib.parse, urllib.request, zipfile
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "godot", "assets", "audio")
CACHE = os.path.join(tempfile.gettempdir(), "rwn_sound_cache")
UA = {"User-Agent": "RatWeddingNight-asset-fetch/1.0 (student game project)"}

KENNEY = ["impact-sounds", "interface-sounds", "rpg-audio"]
# id -> (pack, file inside the pack)
KENNEY_FILES = {
    **{f"step_wood_{i}": ("impact-sounds", f"footstep_wood_00{i}.ogg") for i in range(5)},
    **{f"step_stone_{i}": ("impact-sounds", f"footstep_concrete_00{i}.ogg") for i in range(5)},
    **{f"step_soft_{i}": ("impact-sounds", f"footstep_carpet_00{i}.ogg") for i in range(5)},
    **{f"step_grass_{i}": ("impact-sounds", f"footstep_grass_00{i}.ogg") for i in range(5)},
    **{f"step_mud_{i}": ("impact-sounds", f"footstep_snow_00{i}.ogg") for i in range(5)},
    "hit_wood": ("impact-sounds", "impactWood_medium_000.ogg"),
    "hit_wood_heavy": ("impact-sounds", "impactWood_heavy_000.ogg"),
    "hit_plate": ("impact-sounds", "impactPlate_medium_000.ogg"),
    "hit_soft": ("impact-sounds", "impactSoft_medium_000.ogg"),
    "hit_metal": ("impact-sounds", "impactMetal_medium_000.ogg"),
    "hit_punch": ("impact-sounds", "impactPunch_heavy_000.ogg"),
    "trap_snap": ("impact-sounds", "impactMetal_heavy_002.ogg"),
    "ui_select": ("interface-sounds", "select_002.ogg"),
    "ui_click": ("interface-sounds", "click_002.ogg"),
    "ui_back": ("interface-sounds", "back_002.ogg"),
    "ui_open": ("interface-sounds", "open_002.ogg"),
    "ui_note": ("rpg-audio", "bookFlip2.ogg"),
    "cloth": ("rpg-audio", "cloth2.ogg"),
    "creak": ("rpg-audio", "creak1.ogg"),
    "drag": ("rpg-audio", "cloth4.ogg"),
}

# id -> (Commons file title, what to do).  do: ("full"|"trim", start, length) / ("peaks", n, length) / ("loudest", length)
COMMONS = {
    "rain_loop": ("Rain (1).ogg", ("trim", 0.0, 44.0), "amb"),
    "storm_loop": ("Thunderstorm after hot summer day 17 minutes 01 of 04.ogg", ("trim", 20.0, 90.0), "amb"),
    "thunder": ("Thunderstorm after hot summer day 17 minutes 02 of 04.ogg", ("peaks", 3, 7.0), "sfx"),
    "wind_loop": ("Howling wind.ogg", ("trim", 5.0, 60.0), "amb"),
    "cat_meow_1": ("Maullido de gata hembra joven.ogg", ("full",), "sfx"),
    "cat_meow_2": ("Meow of a Siamese cat - freemaster2.wav", ("full",), "sfx"),
    "cat_meow_3": ("Kcg-nyan (scar).ogg", ("full",), "sfx"),
    "cat_hiss": ("Cat hissing - Zabuhailo.wav", ("full",), "sfx"),
    "growl": ("Monster growls.ogg", ("loudest", 4.0), "sfx"),
    "ghost_moan": ("Zombie moan.ogg", ("full",), "sfx"),
    "ghost_whisper": ("Whispering-example.ogg", ("full",), "sfx"),
    "gong": ("Gong55.ogg", ("full",), "sfx"),
    "heartbeat": ("Heartbeat mitral valve 150 bpm.ogg", ("trim", 0.0, 8.0), "sfx"),
    "dizi": ("DiZi Chinese Flute Sample.ogg", ("full",), "music"),
    "music_menu": ("John Bartmann - bowed-voices-master.ogg", ("full",), "music"),
    "music_night": ("John Bartmann - dark-highway-master.ogg", ("full",), "music"),
    "music_chase": ("John Bartmann - breathing-down-my-neck-master.ogg", ("full",), "music"),
}
LOUD = {"amb": -24.0, "sfx": -16.0, "music": -20.0}   # integrated loudness targets (LUFS)


def get(url):
    os.makedirs(CACHE, exist_ok=True)
    path = os.path.join(CACHE, re.sub(r"[^\w.-]", "_", urllib.parse.unquote(url.rsplit("/", 1)[-1])))
    for attempt in range(6):                     # Wikimedia answers 429 when downloads come too fast: wait and retry
        if os.path.exists(path):
            return path
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120) as r:
                data = r.read()
            open(path, "wb").write(data)
            time.sleep(2.0)
        except urllib.error.HTTPError as e:
            if e.code != 429:
                raise
            time.sleep(15 * (attempt + 1))
    raise RuntimeError("could not download " + url)


def ff(*args):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *args], check=True)


def pcm(path, rate=22050):
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", path, "-ac", "1", "-ar", str(rate), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32), rate


def encode(src, dst, kind, start=None, length=None, mono=True):
    af = [f"loudnorm=I={LOUD[kind]}:TP=-1.5:LRA=11"]
    if length:
        af.append(f"afade=t=in:d=0.05,afade=t=out:st={max(length - 0.4, 0)}:d=0.4")
    args = []
    if start is not None:
        args += ["-ss", str(start)]
    if length:
        args += ["-t", str(length)]
    args += ["-i", src, "-af", ",".join(af), "-ar", "44100"]
    if mono:
        args += ["-ac", "1"]
    ff(*args, "-c:a", "libvorbis", "-q:a", "4", dst)


def commons_info(titles):
    q = {"action": "query", "format": "json", "prop": "imageinfo", "iiprop": "url|extmetadata",
         "titles": "|".join("File:" + t for t in titles)}
    req = urllib.request.Request("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(q), headers=UA)
    pages = json.load(urllib.request.urlopen(req, timeout=60))["query"]["pages"]
    out = {}
    for p in pages.values():
        if "imageinfo" not in p:
            continue
        ii = p["imageinfo"][0]
        md = ii.get("extmetadata", {})
        strip = lambda k: re.sub(r"<[^>]+>", "", md.get(k, {}).get("value", "")).strip()
        out[p["title"][5:]] = {"url": ii["url"], "page": ii.get("descriptionurl", ""), "license": strip("LicenseShortName"),
                               "artist": strip("Artist")[:80] or "unknown"}
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    credits = []
    # ---- Kenney (CC0)
    packs = {}
    for p in KENNEY:
        page = urllib.request.urlopen(urllib.request.Request(f"https://kenney.nl/assets/{p}", headers=UA), timeout=60).read().decode()
        url = re.search(rf"https://kenney.nl/media/pages/assets/{p}/[^\"]+\.zip", page).group(0)
        packs[p] = zipfile.ZipFile(get(url))
    for sid, (p, name) in KENNEY_FILES.items():
        member = next(n for n in packs[p].namelist() if n.endswith("/" + name))
        with open(os.path.join(OUT, sid + ".ogg"), "wb") as f:
            f.write(packs[p].read(member))
    for p in KENNEY:
        credits.append(f"| {p} (Kenney) | {', '.join(s for s, v in KENNEY_FILES.items() if v[0] == p)} | CC0 | [kenney.nl](https://kenney.nl/assets/{p}) | Kenney |")
    # ---- Wikimedia Commons (CC0 / public domain only)
    info = commons_info(sorted({v[0] for v in COMMONS.values()}))
    for sid, (title, do, kind) in COMMONS.items():
        meta = info.get(title)
        if meta is None:
            print("  missing on Commons:", title)
            continue
        lic = meta["license"].lower()
        if not ("cc0" in lic or "public domain" in lic):
            print("  SKIP (licence):", title, meta["license"])
            continue
        src = get(meta["url"])
        mono = kind == "sfx"
        if do[0] == "full":
            encode(src, os.path.join(OUT, sid + ".ogg"), kind, mono=mono)
        elif do[0] == "trim":
            encode(src, os.path.join(OUT, sid + ".ogg"), kind, do[1], do[2], mono=mono)
        elif do[0] in ("peaks", "loudest"):
            x, sr = pcm(src)
            win = sr // 10
            env = np.sqrt(np.convolve(x * x, np.ones(win) / win, "same"))
            n, length = (do[1], do[2]) if do[0] == "peaks" else (1, do[1])
            picks = []
            order = np.argsort(env)[::-1]
            for i in order:
                t = i / sr
                if all(abs(t - u) > length for u in picks) and t > 1.0 and t < len(x) / sr - length:
                    picks.append(t)
                if len(picks) == n:
                    break
            for k, t in enumerate(sorted(picks)):
                name = sid if n == 1 else f"{sid}_{k + 1}"
                encode(src, os.path.join(OUT, name + ".ogg"), kind, max(t - 1.0, 0.0), length, mono=mono)
        credits.append(f"| {title} | {sid} | {meta['license']} | [Commons]({meta['page']}) | {meta['artist']} |")
        print("  ok", sid)
    # ---- credits
    md = os.path.join(ROOT, "docs", "ASSETS.md")
    text = open(md, encoding="utf-8").read()
    text = text.split("\n## Sounds")[0].rstrip() + "\n\n## Sounds\n\nCC0 or public domain only (checked by `tools/fetch_sounds.py`).\n\n" \
        "| Source | Used as | Licence | Link | Author |\n|---|---|---|---|---|\n" + "\n".join(credits) + "\n"
    open(md, "w", encoding="utf-8", newline="\n").write(text)
    print(len(os.listdir(OUT)), "files in", OUT)


if __name__ == "__main__":
    main()
