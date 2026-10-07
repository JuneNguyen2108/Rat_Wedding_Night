"""Set import options for the CC0 textures so they are light on low-end GPUs (requirement TEC-4):
VRAM-compressed (BC/ASTC), mipmaps, normal maps flagged as normal maps. Then deletes the cached imports so Godot redoes them.

    python tools/fix_texture_imports.py && godot --headless --path godot --import
"""
import glob
import os
import re

GODOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot"))
SETTINGS = {"compress/mode": "2", "mipmaps/generate": "true", "detect_3d/compress_to": "0"}


def fix(path):
    text = open(path, encoding="utf-8").read()
    if 'importer="texture"' not in text:
        return False
    is_normal = bool(re.search(r"(nor_gl|normal|_nor)", os.path.basename(path), re.I))
    wanted = dict(SETTINGS, **{"compress/normal_map": "1" if is_normal else "0"})
    new = text
    for k, v in wanted.items():
        new = re.sub(rf"^{re.escape(k)}=.*$", f"{k}={v}", new, flags=re.M)
    if new == text:
        return False
    open(path, "w", encoding="utf-8", newline="\n").write(new)
    for dest in re.findall(r'"res://(\.godot/imported/[^"]+)"', text):
        for f in glob.glob(os.path.join(GODOT, dest.replace(".ctex", "")) + "*"):
            os.remove(f)
    return True


def main():
    changed = sum(fix(p) for p in glob.glob(os.path.join(GODOT, "assets", "cc0", "**", "*.import"), recursive=True))
    print(f"updated {changed} texture imports")


if __name__ == "__main__":
    main()
