#!/bin/bash
# Mac M4 文件夹全自动混剪工具 (绝对路径修复版 v2.0)
cd "$(dirname "$0")" || exit
WORK_DIR="$PWD"
OUTPUT_FILENAME="FINAL_MERGED_$(date +%Y%m%d_%H%M%S).mp4"
TEMP_DIR="$WORK_DIR/temp_fix_processing"
TARGET_RES="3840:2160"
FRAME_RATE=30
UPSCALE_FILTER="scale=${TARGET_RES}:force_original_aspect_ratio=decrease:flags=lanczos,unsharp=5:5:1.0:5:5:0.0"
VIDEO_OPTS="-nostdin -c:v h264_videotoolbox -b:v 20000k -allow_sw 1 -r ${FRAME_RATE}"
AUDIO_OPTS="-c:a aac -ac 2 -ar 44100 -b:a 320k"

rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"
LIST_FILE="$TEMP_DIR/concat_list.txt"
i=1

while IFS= read -r filename; do
    if [[ "$filename" == "folder_auto_mix.sh" ]]; then continue; fi
    if [[ "$filename" == "FINAL_MERGED_"* ]]; then continue; fi
    if [ ! -f "$filename" ]; then continue; fi

    echo "Processing: $filename"
    input_abs="$WORK_DIR/$filename"
    output_abs="$TEMP_DIR/part_${i}.mp4"

    ffmpeg -v error -i "$input_abs" \
    -filter_complex "[0:v]split=2[bg][fg];[bg]scale=${TARGET_RES},setsar=1,boxblur=40:20[bg_blurred];[fg]${UPSCALE_FILTER}[fg_sharp];[bg_blurred][fg_sharp]overlay=(W-w)/2:(H-h)/2:shortest=1" \
    $VIDEO_OPTS $AUDIO_OPTS -y "$output_abs"

    if [ -f "$output_abs" ]; then
        echo "file '$output_abs'" >> "$LIST_FILE"
    fi
    ((i++))
done < <(ls -trU | grep -iE '\.(mp4|mov|mkv|avi)$')

if [ -f "$LIST_FILE" ]; then
    ffmpeg -v error -f concat -safe 0 -i "$LIST_FILE" -c copy -y "$WORK_DIR/$OUTPUT_FILENAME"
    rm -rf "$TEMP_DIR"
fi
