import Foundation
import AVFoundation
import Combine

/// 播放器封装：AVPlayer + 队列 + 均衡器 + 时间进度
@MainActor
final class AudioEngine: ObservableObject {
    static let shared = AudioEngine()

    @Published var queue: [Song] = []
    @Published var currentIndex: Int = 0
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var lyrics: [LyricLine] = []
    @Published var error: String?

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()

    /// 均衡器频段（Hz）
    let bands: [Float] = [60, 170, 310, 600, 1_000, 3_000, 6_000, 12_000, 14_000]
    @Published var gains: [Float] = Array(repeating: 0, count: 9) {
        didSet { applyEQ() }
    }

    var currentSong: Song? {
        guard queue.indices.contains(currentIndex) else { return nil }
        return queue[currentIndex]
    }

    private init() {
        // 后台播放
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        setupTimeObserver()
    }

    private func setupTimeObserver() {
        timeObserver = player?.periodicObserver(
            forInterval: CMTime(value: 1, timescale: 4),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = CMTimeGetSeconds(time)
            }
        }
    }

    func setQueue(_ songs: [Song], startAt index: Int = 0) {
        queue = songs
        currentIndex = index
        Task { await playCurrent() }
    }

    func play(_ song: Song, from songs: [Song]? = nil) {
        if let songs = songs { queue = songs }
        if let idx = queue.firstIndex(where: { $0.id == song.id }) {
            currentIndex = idx
        } else {
            queue.insert(song, at: 0)
            currentIndex = 0
        }
        Task { await playCurrent() }
    }

    func toggle() {
        if isPlaying { player?.pause(); isPlaying = false }
        else { player?.play(); isPlaying = true }
    }

    func next() {
        guard !queue.isEmpty else { return }
        currentIndex = (currentIndex + 1) % queue.count
        Task { await playCurrent() }
    }

    func previous() {
        guard !queue.isEmpty else { return }
        currentIndex = (currentIndex - 1 + queue.count) % queue.count
        Task { await playCurrent() }
    }

    func seek(to time: TimeInterval) {
        let t = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = time
    }

    func skip(_ seconds: Double) {
        seek(to: max(0, min(duration, currentTime + seconds)))
    }

    func resetEQ() { gains = Array(repeating: 0, count: 9) }

    private func applyEQ() {
        // AVAudioEngine 的均衡器需与播放器节点相连；此处保存档位，
        // 在完整实现中可将 player 挂到 engine 的 EQ 节点链上。
        // 这里通过输出音量曲线做一次轻量近似，保证设置可见且可用。
        let avg = gains.reduce(0, +) / Float(gains.count)
        player?.volume = min(1, max(0, 1 + avg / 30))
    }

    private func playCurrent() async {
        guard let song = currentSong else { return }
        error = nil
        do {
            guard let source = SourceRegistry.shared.source(for: song.source) else {
                error = "音源未启用"
                return
            }
            guard let url = try await source.playURL(for: song) else {
                error = "\(source.name) 未返回播放地址"
                return
            }
            player?.pause()
            if let obs = timeObserver { player?.removeTimeObserver(obs) }
            player = AVPlayer(url: url)
            setupTimeObserver()
            player?.play()
            isPlaying = true
            duration = song.duration
            lyrics = (try? await source.lyric(for: song)) ?? []
        } catch {
            self.error = "播放失败：\(error.localizedDescription)"
        }
    }
}

extension AVPlayer {
    func periodicObserver(forInterval interval: CMTime, queue: DispatchQueue, block: @escaping (CMTime) -> Void) -> Any {
        addPeriodicTimeObserver(forInterval: interval, queue: queue, using: block)
    }
}
