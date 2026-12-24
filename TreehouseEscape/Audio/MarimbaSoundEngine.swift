import AVFoundation
import Foundation

/// Cheerful wooden marimba, rainbow xylophone, bubble pop, and magic chime procedural audio engine.
final class MarimbaSoundEngine {
    static let shared = MarimbaSoundEngine()

    var isSoundEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: "TreehouseEscape.sound") == nil { return true }
            return UserDefaults.standard.bool(forKey: "TreehouseEscape.sound")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "TreehouseEscape.sound")
        }
    }

    private let engine = AVAudioEngine()
    private let players: [AVAudioPlayerNode]
    private var nextIdx = 0
    private let format: AVAudioFormat
    private var configured = false

    // Bright C-major pentatonic / xylophone scale (C5, D5, E5, F5, G5, A5, C6)
    private let bellFreqs: [Double] = [523.25, 587.33, 659.25, 698.46, 783.99]

    private init() {
        self.format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        self.players = (0..<8).map { _ in AVAudioPlayerNode() }
        setupIfNeeded()
    }

    private func setupIfNeeded() {
        guard !configured else { return }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif
        for p in players {
            engine.attach(p)
            engine.connect(p, to: engine.mainMixerNode, format: format)
        }
        engine.mainMixerNode.outputVolume = 0.85
        configured = true
        ensureRunning()
    }

    private func ensureRunning() {
        if !engine.isRunning {
            try? engine.start()
        }
    }

    private func play(_ buffer: AVAudioPCMBuffer) {
        guard isSoundEnabled else { return }
        ensureRunning()
        let node = players[nextIdx]
        nextIdx = (nextIdx + 1) % players.count
        node.stop()
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        node.play()
    }

    private func makeBuffer(duration: Double, fn: (Double) -> Float) -> AVAudioPCMBuffer? {
        let sr = format.sampleRate
        let frames = AVAudioFrameCount(max(1, Int(sr * duration)))
        guard let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buf.frameLength = frames
        guard let ptr = buf.floatChannelData?[0] else { return nil }
        for i in 0..<Int(frames) {
            ptr[i] = max(-0.92, min(0.92, fn(Double(i) / sr)))
        }
        return buf
    }

    func playWoodPop() {
        guard let buf = makeBuffer(duration: 0.11, fn: { t in
            let freq = 420.0 + 380.0 * min(1.0, t / 0.05)
            let env = Float(exp(-t * 36.0))
            return Float(sin(2.0 * .pi * freq * t)) * env * 0.42
        }) else { return }
        play(buf)
    }

    func playMarimbaTick() {
        guard let buf = makeBuffer(duration: 0.14, fn: { t in
            let env = Float(exp(-t * 24.0))
            let s = sin(2.0 * .pi * 659.25 * t) * 0.65 + sin(2.0 * .pi * 2637.0 * t) * 0.15 * exp(-t * 40.0)
            return Float(s) * env * 0.36
        }) else { return }
        play(buf)
    }

    func playCandyBell(index: Int) {
        let f = bellFreqs[max(0, min(bellFreqs.count - 1, index))]
        guard let buf = makeBuffer(duration: 0.48, fn: { t in
            let env = Float(exp(-t * 6.5))
            let s = sin(2.0 * .pi * f * t) * 0.6 + sin(2.0 * .pi * f * 2.0 * t) * 0.22 + sin(2.0 * .pi * f * 4.0 * t) * 0.08 * exp(-t * 20.0)
            return Float(s) * env * 0.42
        }) else { return }
        play(buf)
    }

    func playBoing() {
        guard let buf = makeBuffer(duration: 0.24, fn: { t in
            let freq = 260.0 - 80.0 * sin(t * 28.0)
            let env = Float(exp(-t * 11.0))
            return Float(sin(2.0 * .pi * freq * t)) * env * 0.38
        }) else { return }
        play(buf)
    }

    func playPickupSparkle() {
        let notes: [Double] = [523.25, 659.25, 783.99]
        guard let buf = makeBuffer(duration: 0.36, fn: { t in
            var sum = 0.0
            for (i, f) in notes.enumerated() {
                let st = Double(i) * 0.065
                if t >= st {
                    let lt = t - st
                    sum += sin(2.0 * .pi * f * lt) * exp(-lt * 12.0)
                }
            }
            return Float(sum) * 0.32
        }) else { return }
        play(buf)
    }

    func playMagicCraft() {
        let notes: [Double] = [523.25, 659.25, 783.99, 1046.50, 1318.51]
        guard let buf = makeBuffer(duration: 0.68, fn: { t in
            var sum = 0.0
            for (i, f) in notes.enumerated() {
                let st = Double(i) * 0.075
                if t >= st {
                    let lt = t - st
                    sum += (sin(2.0 * .pi * f * lt) * 0.55 + sin(2.0 * .pi * f * 2.0 * lt) * 0.2) * exp(-lt * 7.5)
                }
            }
            return Float(sum) * 0.30
        }) else { return }
        play(buf)
    }

    func playVictoryFanfare() {
        let notes: [(Double, Double)] = [
            (0.00, 523.25), (0.09, 659.25), (0.18, 783.99),
            (0.28, 1046.50), (0.40, 783.99), (0.50, 1046.50)
        ]
        guard let buf = makeBuffer(duration: 1.25, fn: { t in
            var sum = 0.0
            for (st, f) in notes {
                if t >= st {
                    let lt = t - st
                    sum += (sin(2.0 * .pi * f * lt) * 0.55 + sin(2.0 * .pi * f * 2.0 * lt) * 0.18) * exp(-lt * 4.2)
                }
            }
            return Float(sum) * 0.28
        }) else { return }
        play(buf)
    }
}
