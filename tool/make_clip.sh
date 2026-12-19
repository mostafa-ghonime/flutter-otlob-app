#!/usr/bin/env bash
# Turns a folder of captured frames into a clip for the style gate.
#
#   bash tool/make_clip.sh <frames-dir> <out.mp4> [fps]
#
# The frames are captured phone-shaped (390x844 at 2x) from the running web
# build, one every 100ms, so 10 fps is the honest rate: claiming 60 would be
# claiming frames that were never captured. The clip is scaled to 780x1688 and
# encoded with a still-image friendly setting, because the content is UI and
# the only thing that has to survive is the motion.
set -euo pipefail

frames="${1:?frames directory}"
out="${2:?output mp4}"
fps="${3:-10}"

count=$(find "$frames" -name '*.png' | wc -l | tr -d ' ')
if [ "$count" -lt 2 ]; then
  echo "need at least two frames in $frames, found $count" >&2
  exit 1
fi

ffmpeg -y -loglevel error \
  -framerate "$fps" \
  -pattern_type glob -i "$frames/*.png" \
  -vf "scale=780:1688:force_original_aspect_ratio=decrease:flags=lanczos,pad=780:1688:(ow-iw)/2:(oh-ih)/2:color=0xFBF7F2,format=yuv420p" \
  -c:v libx264 -preset slow -crf 18 -movflags +faststart \
  "$out"

echo "wrote $out from $count frames at ${fps}fps"
