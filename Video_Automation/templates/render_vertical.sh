#!/usr/bin/env bash
# render_vertical.sh — يبني فيديو ٩:١٦ من صور + تعليق صوتي + ترجمة محروقة.
# الاستخدام:  bash render_vertical.sh projects/ant-40s
# المتطلبات: ffmpeg و ffprobe. مفيش أي أداة مدفوعة.
set -euo pipefail

PROJECT="${1:-.}"
cd "$PROJECT"
PROJECT_NAME="$(basename "$PWD")"

W=1080; H=1920; FPS=30; XFADE=0.4; CRF=18
SUBS="audio/subs.ass"
OUT="out/${PROJECT_NAME}_1080x1920.mp4"

command -v ffmpeg  >/dev/null || { echo "ffmpeg مش موجود"; exit 1; }
command -v ffprobe >/dev/null || { echo "ffprobe مش موجود"; exit 1; }

mkdir -p build out

shopt -s nullglob
audios=(audio/seg_*.wav)
images=(visuals/shot_*.jpg visuals/shot_*.jpeg visuals/shot_*.png)
n=${#audios[@]}

if [ "$n" -eq 0 ]; then echo "مفيش مقاطع صوت في audio/seg_*.wav"; exit 1; fi
if [ "${#images[@]}" -ne "$n" ]; then
  echo "العدد مش متساوي: ${#images[@]} صورة مقابل $n مقطع صوت. رتّب الملفات بالأرقام (shot_00 مع seg_00)."
  exit 1
fi
echo "المشروع: $PROJECT_NAME — $n مقطع"

# ---------- ١) حساب المدد: كل مقطع بياخد مدة صوته + تداخل الانتقال ----------
durs=()
for i in "${!audios[@]}"; do
  a="${audios[$i]}"
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$a")
  if [ "$i" -lt "$((n - 1))" ]; then
    durs+=("$(awk -v d="$d" -v x="$XFADE" 'BEGIN{printf "%.3f", d + x}')")
  else
    durs+=("$(awk -v d="$d" 'BEGIN{printf "%.3f", d}')")
  fi
done

# ---------- ٢) مقطع لكل صورة بحركة زووم بطيئة ----------
for i in "${!images[@]}"; do
  ffmpeg -y -loglevel error -loop 1 -i "${images[$i]}" -t "${durs[$i]}" -r "$FPS" \
    -vf "scale=2160:3840:force_original_aspect_ratio=increase,crop=2160:3840,zoompan=z='min(1+0.0009*on,1.12)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=${W}x${H}:fps=${FPS},setsar=1" \
    -an -c:v libx264 -preset medium -crf "$CRF" -pix_fmt yuv420p "build/clip_$i.mp4"
  echo "  مقطع $i جاهز (${durs[$i]} ث)"
done

# ---------- ٣) دمج المقاطع بانتقالات ناعمة ----------
inputs=(); for i in "${!images[@]}"; do inputs+=(-i "build/clip_$i.mp4"); done
filter=""; cur="0:v"; off=0
for ((i = 1; i < n; i++)); do
  off=$(awk -v o="$off" -v d="${durs[$((i - 1))]}" -v x="$XFADE" 'BEGIN{printf "%.3f", o + d - x}')
  filter+="[$cur][$i:v]xfade=transition=fade:duration=${XFADE}:offset=${off}[v$i];"
  cur="v$i"
done
ffmpeg -y -loglevel error "${inputs[@]}" -filter_complex "${filter%;}" \
  -map "[$cur]" -c:v libx264 -preset medium -crf "$CRF" -pix_fmt yuv420p build/video.mp4
echo "الفيديو المدموج جاهز"

# ---------- ٤) تجميع الصوت ----------
: > build/audio_list.txt
for a in "${audios[@]}"; do echo "file '$PWD/$a'" >> build/audio_list.txt; done
ffmpeg -y -loglevel error -f concat -safe 0 -i build/audio_list.txt \
  -ar 48000 -ac 1 -c:a pcm_s16le build/voice.wav
echo "الصوت المجمّع جاهز"

# ---------- ٥) حرق الترجمة + تطبيع الجهارة ----------
SUBS_ARG=()
[ -f "$SUBS" ] && SUBS_ARG=(-vf "subtitles=${SUBS}:fontsdir=fonts")
ffmpeg -y -loglevel error -i build/video.mp4 -i build/voice.wav \
  "${SUBS_ARG[@]}" \
  -af "loudnorm=I=-16:TP=-1.5:LRA=11" \
  -map 0:v:0 -map 1:a:0 \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -ar 48000 -movflags +faststart -shortest "$OUT"

# ---------- ٦) فحص سريع ----------
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT")
echo "تم: $OUT — المدة ${D} ث"

mkdir -p build/frames
for t in 0 5 15 30; do
  ffmpeg -y -loglevel error -ss "$t" -i "$OUT" -frames:v 1 "build/frames/f_$t.jpg" || true
done
echo "صور الفحص في build/frames — اتفرج عليها قبل النشر."
