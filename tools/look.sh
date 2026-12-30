#!/usr/bin/env bash
# Play with pictures and lay them on one page.   tools/look.sh out.jpg columns count from=night to=night ...
cd "$(dirname "$0")/.."; o=$1; c=$2; n=$3; shift 3; export PYTHONUTF8=1; rm -f shots/tmp/play_*.png
bash tools/play.sh pics "$@" > shots/tmp/play_pics.txt 2>&1; grep -E "FAIL|ERROR|at:|RESULT" shots/tmp/play_pics.txt | head -12
python - "$o" "$c" "$n" <<'PY'
import sys,glob,subprocess
L=sorted(glob.glob('shots/tmp/play_*.png')); n=min(int(sys.argv[3]),len(L)); P=[L[round(i*(len(L)-1)/max(1,n-1))] for i in range(n)]
subprocess.run([sys.executable,'tools/sheet.py',sys.argv[1],sys.argv[2],*P]); print(len(L),'pictures',*(f'{i}:{p[15:-4]}' for i,p in enumerate(P)))
PY
