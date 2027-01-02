#!/usr/bin/env bash
# Joins the recordings of tools/walkthrough.sh into one 60 fps film on the graphics card.   tools/walkthrough_video.sh [ch1|ch2|ch3|ch4]
cd "$(dirname "$0")/.."; set -e; V=video/Dam_Cuoi_Lang_Chuot_walkthrough_full.mp4; T=shots/tmp; S="dream wake school class letter night pack station busend"
[ "$1" = ch1 ] && { V=video/Dam_Cuoi_Lang_Chuot_chapter1.mp4; S="c1_junction c1_road c1_tree c1_bridge c1_lane c1_home c1_altar c1_chores c1_rounds c1_voice c1_end"; }
[ "$1" = ch2 ] && { V=video/Dam_Cuoi_Lang_Chuot_chapter2.mp4; S="c2_field c2_tent c2_eyes c2_maze c2_held c2_letters c2_marks c2_names"; }
[ "$1" = ch3 ] && { V=video/Dam_Cuoi_Lang_Chuot_chapter3.mp4; S="c3_bowl c3_village c3_paw c3_letter c3_roof c3_moon"; }
[ "$1" = ch4 ] && { V=video/Dam_Cuoi_Lang_Chuot_chapter4.mp4; S="c4_ask c4_field c4_roof c4_warm c4_gates c4_throat c4_count c4_name"; }
for s in $S; do [ -s $T/rec_$s.avi ] && grep -aq RESULT $T/rec_$s.txt || { echo "recording of $s is missing or unfinished"; exit 1; }; done
enc() { ffmpeg -y -v error -i $T/rec_$1.avi -c:v h264_nvenc -preset p5 -rc vbr -cq 27 -maxrate 6M -bufsize 12M -g 120 -pix_fmt yuv420p -r 60 -c:a aac -b:a 160k -ar 48000 $T/seg_$1.mp4 && echo "$1 $(ffprobe -v error -show_entries format=duration -of csv=p=0 $T/seg_$1.mp4)"; }
export -f enc; export T; echo $S | tr ' ' '\n' | xargs -P 3 -I{} bash -c 'enc {}'
for s in $S; do echo "file 'seg_$s.mp4'"; done > $T/list.txt
ffmpeg -y -v error -f concat -safe 0 -i $T/list.txt -c copy -movflags +faststart $V
ffprobe -v error -show_entries stream=codec_name,width,height,avg_frame_rate -show_entries format=duration,size -of default=nw=1 $V
