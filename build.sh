#!/bin/bash
set -euo pipefail
xcrun swiftc -O audio_tap.swift \
  -framework ScreenCaptureKit -framework CoreMedia -framework Foundation \
  -o audio_tap
chmod +x audio_tap
echo "Built ./audio_tap (16kHz mono Float32 PCM via ScreenCaptureKit)"
