#!/bin/bash
# Rebuilds media/showreel.mp4 and the work-section clips from the original finished videos.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); R=$(cd "$HERE/../.." && pwd); O=$HERE/../media; T=$(mktemp -d); export O T
seg(){ ffmpeg -nostdin -v error -y -ss $3 -i "$2" -t 1.7 -an -vf "${6}scale=864:1080:force_original_aspect_ratio=increase:flags=lanczos,crop=864:1080:(iw-864)*${4:-.5}:(ih-1080)*${5:-.5},fps=24,setsar=1,format=yuv420p" -frames:v 36 -c:v libx264 -preset fast -crf 12 -threads 3 $T/$1.mp4; }
F=$R/atlanta-dealership/no-bad-credit/3_woman-grey-tshirt-ford_no-bad-credit.mp4 W=$R/rcolorcraft/rcolorcraft_premium_edit_v2.mp4 N=$R/nuvia-ontario-summit/out/nuvia_summit_v4.mp4
TY=$R/other-edits/video-erasio-45_subtitulado_es.mp4 J=$R/IMG-edits/IMG_8532_dhanteras.mp4 M=$R/maa-chudail/final/Maa_Ki_Chudail.mp4 D=$R/soldier-diya/final/Soldier_Diya_Real.mp4 G=$R/college-investing-film/out/500_Se_Shuru_captions.mp4 V=$R/visiblo/Visiblo_Promo.mp4 B=$R/radhe-marble/radhe_marble_clean.mp4 S=$R/mindsurve/MindSurve_MindGenomics_Explainer_9x16.mp4
seg 11 $F 25.6 .35 & seg 12 $W 11.2 & seg 13 $TY 4 & wait
seg 14 $M 18.2 .35 .5 "crop=iw:ih*0.84," & seg 15 $J 4.2 & seg 16 $N 2.6 & wait
seg 17 $D 0.6 .5 .75 & seg 18 $V 13.6 & seg 19 $G 365 & wait
seg 20 $W 22.5 & seg 21 $B 13.5 & seg 22 $N 9.8 & wait
seg 23 $D 23.3 & seg 24 $F 31 .3 & wait
for f in $T/[12][0-9].mp4; do echo "file '$f'"; done > $T/l.txt
python3 - "$T" "$HERE/music.py" <<'P'
import sys
s=open(sys.argv[2]).read();a=s.index('for t in(4,10.5');b=s.index('x=np.stack')
exec((s[:a]+s[b:]).replace("'bed.wav'",repr(sys.argv[1]+'/bed.wav')))
P
ffmpeg -v error -y -f concat -safe 0 -i $T/l.txt -ss 4 -t 21 -i $T/bed.wav -map 0:v -map 1:a -af "loudnorm=I=-16:TP=-1.5,afade=t=out:st=20.5:d=0.5" -ar 44100 -c:v libx264 -crf 22 -preset slow -pix_fmt yuv420p -c:a aac -b:a 160k -t 21 -movflags +faststart $O/showreel.mp4
ffmpeg -v error -y -ss 0.5 -i $O/showreel.mp4 -frames:v 1 -q:v 2 $O/showreel.jpg
clip(){ ffmpeg -nostdin -v error -y -ss $3 -t $4 -i "$2" -map 0:v:0 -map 0:a:0 -vf "scale=$5:flags=lanczos,fps=24,format=yuv420p" -af "afade=t=in:d=0.15,afade=t=out:st=$(echo "$4-0.7"|bc):d=0.7" -c:v libx264 -crf ${7:-24} -preset medium -threads 3 -c:a aac -b:a 128k -ac 2 -movflags +faststart $O/$1.mp4; ffmpeg -nostdin -v error -y -ss $6 -i $O/$1.mp4 -frames:v 1 -q:v 3 $O/$1.jpg; }
P=720:1280 L=1280:720
clip toyota $TY 0 10 $P 5 & clip jeweller $J 2 15 $P 3 30 & clip wallart $W 9 16 $P 8.5 & wait
clip ford $F 21 12.2 $L 5.2 & clip visiblo $V 11 14 $P 3 & clip event $N 2 12 $P 6 & wait
clip marble $B 8 12 $P 6 & clip shortfilm $M 11 10 $L 8 & clip diwali $D 0 12 $P 1 & wait
clip mindsurve $S 8 15 $P 3.5 & clip student $G 222 13 $L 6 & wait
rm -r "${T:?}"
