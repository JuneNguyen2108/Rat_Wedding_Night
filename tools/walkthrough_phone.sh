#!/usr/bin/env bash
# The whole game (the Godot app, not the browser demo) as one small video per scene, to look at on a telephone: video/dien_thoai/, with a list in README.md.
#   tools/walkthrough_phone.sh                 records every scene and makes the videos
#   tools/walkthrough_phone.sh c1_road class   only these scenes (after a change)
#   ONLY=encode tools/walkthrough_phone.sh     no new recording, only the videos and the list
cd "$(dirname "$0")/.."; T=shots/tmp; V=video/dien_thoai; mkdir -p $V $T
NAMES="dream:01_ac_mong:Ác mộng|wake:02_ky_tuc_xa:Buổi sáng ở ký túc xá|school:03_san_truong:Sân trường|class:04_gio_hoc:Giờ học|letter:05_la_thu:Lá thư|night:06_bong_de:Bóng đè|pack:07_xep_do:Xếp đồ|station:08_ben_xe:Bến xe|busend:09_chuyen_xe_va_phim:Chuyến xe và phim mở đầu (cảnh 9 và 10)|c1_junction:11_nga_ba:Ngã ba Mường Khoang|c1_road:12_duong_sat:Đường sạt, cánh đồng|c1_tree:13_cay_gao:Cây gạo|c1_bridge:14_cau_da:Cầu đá, cổng làng|c1_lane:15_duong_lang:Con đường làng|c1_home:16_nam_cai_bat:Năm cái bát|c1_altar:17_hai_tam_anh:Hai tấm ảnh|c1_chores:18_duoi_gam_giuong:Dưới gầm giường|c1_rounds:19_dam_cuoi_chuot:Đám cưới chuột|c1_voice:20_meo_nhan_le:Mèo nhận lễ|c1_end:20b_het_chuong_mot:Hết Chương Một|c2_field:21_dem_nguoi:Chương Hai: Đếm người|c2_tent:22_rap_cuoi:Rạp cưới không người|c2_eyes:23_tat_den:Tắt đèn|c2_maze:23b_me_cung:Viết lại (mê cung)|c2_held:24_cai_then:Cài then|c2_letters:25_muoi_bon_la_thu:Mười bốn lá thư|c2_marks:26_dau_cao:Dấu cào|c2_names:27_ai_dung_ra:Ai đứng ra?|c3_bowl:28_bat_com_nguoi:Chương Ba: Bát cơm nguội|c3_village:29_lang_chuot:Làng dưới sàn đình|c3_paw:30_hai_nen_huong:Hai nén hương, bàn tay mèo|c3_letter:31_duong_cong:Mang thư qua cống|c3_roof:32_mai_dinh:Trên mái đình|c3_moon:33_dem_ram:Đêm rằm"
all() { echo "$NAMES" | tr '|' '\n'; }
WANT="${*:-$(all | cut -d: -f1 | tr '\n' ' ')}"
if [ "$ONLY" != encode ]; then for s in $WANT; do rm -f $T/rec_$s.avi $T/rec_$s.txt; done; JOBS="${JOBS:-6}" LIMIT="${LIMIT:-1500}" tools/walkthrough.sh $WANT; fi
enc() { grep -aq RESULT $T/rec_$1.txt 2>/dev/null || { echo "NO GOOD RECORDING of $1"; return; }
  ffmpeg -y -v error -i $T/rec_$1.avi -vf fps=30 -c:v libx264 -preset slow -crf 25 -maxrate 1200k -bufsize 2400k -pix_fmt yuv420p -c:a aac -b:a 96k -ar 48000 -movflags +faststart $V/$2.mp4 && echo "$2 $(du -h $V/$2.mp4 | cut -f1)"; }
export -f enc; export T V; for s in $WANT; do all | grep "^$s:" | cut -d: -f1,2 | tr ':' ' '; done | xargs -P 4 -L 1 bash -c 'enc $0 $1'
RAW=https://github.com/JuneNguyen2108/Rat_Wedding_Night/raw/game-reboot/$V
{ echo "# Xem game trên điện thoại"; echo; echo "Bản app Godot, do người chơi máy tự đi từ đầu đến cuối (quay $(date +%F)). Bấm tên cảnh để tải video rồi mở xem."; echo "Khi góp ý, ghi **số cảnh và phút:giây**, ví dụ: \"12, 1:35, cây chuối bay trên không\"."; echo; echo "| Cảnh | Dài | Nặng |"; echo "|---|---|---|"
  all | while IFS=: read -r s f n; do [ -s $V/$f.mp4 ] || continue; d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $V/$f.mp4 | cut -d. -f1); echo "| [${f%%_*}. $n]($RAW/$f.mp4) | $((d/60)):$(printf %02d $((d%60))) | $(( ($(stat -c %s $V/$f.mp4)+524288)/1048576 )) MB |"; done; } > $V/README.md
cat $V/README.md
