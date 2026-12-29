#!/usr/bin/env python3
"""Example: read live 16kHz Float32 PCM system audio chunks from ./audio_tap and print RMS volume."""
import subprocess
import numpy as np

proc = subprocess.Popen(["./audio_tap"], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
assert proc.stderr and proc.stdout
ready = proc.stderr.readline().decode("utf-8", errors="ignore").strip()
print("Status:", ready)
try:
    while True:
        raw = proc.stdout.read(1600 * 4)  # 100ms at 16kHz float32
        if not raw:
            break
        samples = np.frombuffer(raw, dtype=np.float32)
        rms = float(np.sqrt(np.mean(samples * samples)))
        bars = "#" * min(40, int(rms * 250))
        print(f"\rLevel {rms:.4f} | {bars:<40}", end="", flush=True)
except KeyboardInterrupt:
    proc.terminate()
