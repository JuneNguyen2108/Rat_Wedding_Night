"""docs/prologue_script.csv, docs/chapter1_script.csv, docs/chapter2_script.csv, docs/chapter3_script.csv, docs/chapter4_script.csv -> godot/data/lines.json (run it after changing the sheet)."""
import csv, json, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); o = {}
for r in [r for f in ("prologue", "chapter1", "chapter2", "chapter3", "chapter4") for r in csv.DictReader(open(f"{R}/docs/{f}_script.csv", encoding="utf-8-sig"))]:
    s = r["speaker"].split(" (")[0]; a = [x.strip() for x in s.split(" / ")]; hide = s.startswith("[") or s.startswith(("Thư", "Báo", "?"))
    o[r["id"]] = {"who": {"vi": "", "en": ""} if hide else {"vi": a[0], "en": a[-1]}, "vi": r["vi"], "en": r["en"]}
json.dump(o, open(R + "/godot/data/lines.json", "w", encoding="utf-8"), ensure_ascii=False, indent=0); print(len(o), "lines")
