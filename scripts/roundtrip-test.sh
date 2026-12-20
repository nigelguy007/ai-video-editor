#!/usr/bin/env bash
# Local half of the round-trip test: ffprobe -> timestamped transcript -> 1080x1920 preview -> decode check.
# Download from and upload to Google Drive happen outside this script (Drive connector or API).
# Usage: scripts/roundtrip-test.sh <input.mp4> <outdir> [preview-name]
# Keep <outdir> outside the git working tree. Nothing here is written to the repo.
set -euo pipefail

IN="${1:?usage: roundtrip-test.sh <input.mp4> <outdir> [preview-name]}"
OUT="${2:?usage: roundtrip-test.sh <input.mp4> <outdir> [preview-name]}"
NAME="${3:-roundtrip-preview-v01.mp4}"
SECONDS_TO_USE="${SECONDS_TO_USE:-20}"
WHISPER_MODEL="${WHISPER_MODEL:-base.en}"

mkdir -p "$OUT"

echo "== 1. ffprobe"
ffprobe -v error -show_entries format=duration,size:stream=codec_type,codec_name,width,height \
  -of default=nw=1 "$IN"

echo "== 2. transcript (first ${SECONDS_TO_USE}s, CPU, local)"
ffmpeg -v error -y -t "$SECONDS_TO_USE" -i "$IN" -vn -ac 1 -ar 16000 "$OUT/section.wav"
OUT="$OUT" WHISPER_MODEL="$WHISPER_MODEL" python3 - <<'PY'
import os
from faster_whisper import WhisperModel
out = os.environ["OUT"]
model = WhisperModel(os.environ["WHISPER_MODEL"], device="cpu", compute_type="int8")
segments, _ = model.transcribe(os.path.join(out, "section.wav"))
rows = [(s.start, s.end, s.text.strip()) for s in segments]
with open(os.path.join(out, "transcript.tsv"), "w") as f:
    f.write("start_seconds\tend_seconds\ttext\n")
    for a, b, t in rows:
        f.write(f"{a:.2f}\t{b:.2f}\t{t}\n")
print(f"{len(rows)} timestamped segments")
for a, b, t in rows[:5]:
    print(f"[{a:6.2f} -> {b:6.2f}] {t}")
if not rows:
    raise SystemExit("no segments: clip may have no speech")
PY

echo "== 3. render 1080x1920 preview"
ffmpeg -v error -y -t "$SECONDS_TO_USE" -i "$IN" \
  -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1" \
  -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart \
  "$OUT/$NAME"

echo "== 4. decode check"
ffmpeg -v error -i "$OUT/$NAME" -f null - && echo "decode OK"
ffprobe -v error -show_entries stream=codec_name,width,height:format=duration,size \
  -of default=nw=1 "$OUT/$NAME"
