#!/usr/bin/env bash
# The first-time player in several scenes side by side, headless.   tools/walkbots.sh dream wake ...
cd "$(dirname "$0")/.."; for s in "$@"; do tools/walkbot.sh $s from=$s to=$s & done; wait
for s in "$@"; do echo "== $s"; grep -vE "Pages in use|resources still|RID|at: (~|clean)" shots/tmp/walk_$s.txt | cut -c1-230 | head -${N:-20}; done
