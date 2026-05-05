import Foundation
import AVFoundation
import Combine

@MainActor
final class AudioRecorder: NSObject, ObservableObject {
    @Published private(set) var isRecording: Bool = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var peakLevel: Float = 0   // 0...1, smoothed
    @Published private(set) var lastError: String?

    private(set) var fileURL: URL?

    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var startedAt: Date?

    func requestPermission() async -> Bool {
        await withCheckedContinuation { cont in
            AVAudioApplication.requestRecordPermission { granted in
                cont.resume(returning: granted)
            }
        }
    }

    func start(at url: URL) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.allowBluetooth, .defaultToSpeaker])
        try session.setActive(true)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let r = try AVAudioRecorder(url: url, settings: settings)
        r.delegate = self
        r.isMeteringEnabled = true
        guard r.prepareToRecord(), r.record() else {
            throw NSError(domain: "AudioRecorder", code: -1, userInfo: [NSLocalizedDescriptionKey: "Recorder failed to start."])
        }

        self.recorder = r
        self.fileURL = url
        self.startedAt = Date()
        self.isRecording = true
        self.elapsed = 0
        self.peakLevel = 0

        observeInterruptions()
        startMetering()
    }

    @discardableResult
    func stop() -> URL? {
        guard let r = recorder else { return nil }
        r.stop()
        meterTimer?.invalidate()
        meterTimer = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let url = fileURL
        recorder = nil
        return url
    }

    func cancel() {
        guard let r = recorder, let url = fileURL else { return }
        r.stop()
        meterTimer?.invalidate()
        meterTimer = nil
        isRecording = false
        try? FileManager.default.removeItem(at: url)
        recorder = nil
        fileURL = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Metering

    private func startMetering() {
        meterTimer?.invalidate()
        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tickMeter()
            }
        }
    }

    private func tickMeter() {
        guard let r = recorder, let started = startedAt else { return }
        r.updateMeters()
        let db = r.averagePower(forChannel: 0) // dBFS, ~ -160...0
        let normalized = max(0, min(1, (db + 60) / 60)) // map -60dB...0dB → 0...1
        // Smooth a bit so the bars are not jittery
        peakLevel = peakLevel * 0.6 + normalized * 0.4
        elapsed = Date().timeIntervalSince(started)
    }

    // MARK: - Interruptions

    private func observeInterruptions() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
    }

    @objc private func handleInterruption(_ note: Notification) {
        guard
            let info = note.userInfo,
            let raw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
            let type = AVAudioSession.InterruptionType(rawValue: raw)
        else { return }

        if type == .began {
            recorder?.pause()
        } else if type == .ended {
            if
                let optsRaw = info[AVAudioSessionInterruptionOptionKey] as? UInt
            {
                let opts = AVAudioSession.InterruptionOptions(rawValue: optsRaw)
                if opts.contains(.shouldResume) {
                    recorder?.record()
                }
            }
        }
    }
}

extension AudioRecorder: AVAudioRecorderDelegate {
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task { @MainActor in
            self.isRecording = false
        }
    }

    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            self.lastError = error?.localizedDescription ?? "Encoding error"
            self.isRecording = false
        }
    }
}
