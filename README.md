# meetbridge-audio-tap

Small Swift command-line utility (~85 lines in `audio_tap.swift`) that captures macOS system audio through Apple's `ScreenCaptureKit` and writes raw 16 kHz mono 32-bit float PCM directly to `stdout`.

It does not rely on BlackHole, Loopback, or any virtual audio driver, so output keeps playing through AirPods, Bluetooth headsets, or USB headphones while you pipe the audio stream into Whisper, VAD, or another local script.

## Requirements

1. macOS 13.0 or newer (Ventura, Sonoma, Sequoia).
2. Xcode Command Line Tools (`swiftc`).
3. **Screen & System Audio Recording** permission granted to whichever terminal runs the binary.

## Build and test

```bash
chmod +x build.sh
./build.sh
```

`build.sh` compiles `audio_tap.swift` into a local binary (`audio_tap`). To verify audio capture with a live terminal RMS meter (requires `numpy`):

```bash
python3 example_pipe.py
```

## Stream format

Output on `stdout` is headerless little-endian `float32`, single channel, 16,000 Hz sample rate. Status messages and permission errors go to `stderr` so they do not corrupt the PCM stream.

When macOS prompts on first run, grant permission in System Settings -> Privacy & Security -> Screen & System Audio Recording and restart the terminal session. Without that permission `SCShareableContent` returns an empty display list and exits non-zero.

## Related project

This CLI is the open-source audio capture layer extracted from [MeetBridge Live Copilot](https://ylanspark40.gumroad.com/l/meetbridge-live-copilot) ($29 one-time), a local macOS menu bar HUD that adds live transcription (`Apple Speech`, `mlx-whisper`, `faster-whisper`), a local Markdown knowledge base, bilingual reply drafting, and a 6-tool MCP server.

## License

MIT (`LICENSE`).
