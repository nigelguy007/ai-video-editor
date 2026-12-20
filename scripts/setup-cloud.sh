#!/usr/bin/env bash
# Idempotent, non-interactive setup for the cloud editing session.
# Installs only what is missing: ffmpeg/ffprobe and a CPU Whisper (faster-whisper).
# Does NOT install Remotion, HyperFrames or yt-dlp. Contains no secrets.
set -euo pipefail

WHISPER_MODEL="${WHISPER_MODEL:-base.en}"

if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffprobe >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y -qq ffmpeg
fi

# av is pinned: av>=17 dropped an argument faster-whisper 1.2.x still passes (decode_audio fails).
if ! python3 -c "import faster_whisper" >/dev/null 2>&1; then
  python3 -m pip install --quiet faster-whisper "av<17"
elif ! python3 -c "import av,sys; sys.exit(0 if int(av.__version__.split('.')[0])<17 else 1)" >/dev/null 2>&1; then
  python3 -m pip install --quiet "av<17"
fi

# Pre-fetch the model so the first transcription does not stall on a download.
python3 - <<PY
from faster_whisper import WhisperModel
WhisperModel("${WHISPER_MODEL}", device="cpu", compute_type="int8")
print("whisper model ready: ${WHISPER_MODEL}")
PY

ffmpeg -version | head -1
ffprobe -version | head -1
python3 -c "import faster_whisper; print('faster-whisper', faster_whisper.__version__)"
