// MeetBridge Audio Tap (MIT) — Zero-driver macOS system audio capture via ScreenCaptureKit.
// Streams 16kHz mono 32-bit Float PCM to stdout, even when wearing wired or Bluetooth headphones.
//
// Looking for the full real-time Bilingual Meeting Copilot (Floating macOS HUD, <10ms Local KB,
// BYOK OpenAI / DeepSeek / Offline Ollama Streaming, IPA Hints & MCP Server)?
// -> https://ylanspark40.gumroad.com/l/meetbridge-live-copilot
import Foundation
import ScreenCaptureKit
import CoreMedia

final class TapOutput: NSObject, SCStreamOutput {
    private let outHandle = FileHandle.standardOutput
    private var sampleCounter: Int = 0
    private let downsampleFactor: Int = 3 // 48000 Hz -> 16000 Hz

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .audio, CMSampleBufferDataIsReady(sampleBuffer) else { return }
        guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { return }

        var length = 0
        var dataPtr: UnsafeMutablePointer<Int8>?
        let status = CMBlockBufferGetDataPointer(
            blockBuffer, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &dataPtr
        )
        guard status == kCMBlockBufferNoErr, let ptr = dataPtr, length >= 4 else { return }

        let count = length / 4
        var outFloats = [Float]()
        outFloats.reserveCapacity(count / downsampleFactor + 1)

        ptr.withMemoryRebound(to: Float.self, capacity: count) { fptr in
            for i in 0..<count {
                if sampleCounter % downsampleFactor == 0 {
                    let v = fptr[i]
                    outFloats.append(v.isFinite ? v : 0)
                }
                sampleCounter += 1
            }
        }

        if !outFloats.isEmpty {
            outFloats.withUnsafeBytes { rawBuf in
                if let base = rawBuf.baseAddress {
                    try? outHandle.write(contentsOf: Data(bytes: base, count: rawBuf.count))
                }
            }
        }
    }
}

signal(SIGINT) { _ in exit(0) }
signal(SIGTERM) { _ in exit(0) }

let sem = DispatchSemaphore(value: 0)
let tap = TapOutput()
var keepStream: SCStream?

Task {
    do {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let display = content.displays.first else {
            fputs("ERROR: no display found\n", stderr)
            exit(1)
        }
        let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
        let cfg = SCStreamConfiguration()
        cfg.capturesAudio = true
        cfg.sampleRate = 48000
        cfg.channelCount = 1
        cfg.width = 16
        cfg.height = 16
        cfg.minimumFrameInterval = CMTime(value: 1, timescale: 2)

        let stream = SCStream(filter: filter, configuration: cfg, delegate: nil)
        try stream.addStreamOutput(tap, type: .audio, sampleHandlerQueue: DispatchQueue(label: "meetbridge.audiotap"))
        try await stream.startCapture()
        keepStream = stream
        fputs("AUDIO_TAP_READY\n", stderr)
        fflush(stderr)
    } catch {
        fputs("ERROR: \(error)\n", stderr)
        fflush(stderr)
        exit(2)
    }
}

sem.wait()
