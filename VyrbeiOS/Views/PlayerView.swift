import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var player: AudioEngine
    @Environment(\.dismiss) var dismiss
    @State private var showEQ = false
    @State private var showLyrics = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // 封面
                AsyncImage(url: URL(string: player.currentSong?.coverURL ?? "")) { img in
                    img.resizable().scaledToFit()
                } placeholder: {
                    Color.gray.opacity(0.2).overlay(Image(systemName: "music.note").font(.system(size: 60)))
                }
                .frame(width: 260, height: 260).cornerRadius(16).shadow(radius: 12)
                .padding(.top, 20)

                // 歌曲信息
                VStack(spacing: 4) {
                    Text(player.currentSong?.title ?? "未播放").font(.title2.bold())
                    Text(player.currentSong?.artist ?? "").foregroundStyle(.secondary)
                }

                // 进度
                VStack(spacing: 4) {
                    Slider(value: Binding(
                        get: { player.currentTime },
                        set: { player.seek(to: $0) }
                    ), in: 0...max(player.duration, 1))
                    HStack {
                        Text(player.currentTime.formattedTime)
                        Spacer()
                        Text(player.duration.formattedTime)
                    }
                    .font(.caption).foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                if let err = player.error { Text(err).font(.caption).foregroundStyle(.red) }

                // 控制键
                HStack(spacing: 36) {
                    Button { player.previous() } label: {
                        Image(systemName: "backward.fill").font(.title)
                    }
                    Button { player.toggle() } label: {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 56))
                    }
                    Button { player.next() } label: {
                        Image(systemName: "forward.fill").font(.title)
                    }
                }
                .buttonStyle(.plain)
                .tint(.primary)

                // 歌词 / 调音切换
                Picker("", selection: $showLyrics) {
                    Text("歌词").tag(true)
                    Text("调音").tag(false)
                }
                .pickerStyle(.segmented).padding(.horizontal)

                if showLyrics {
                    LyricView()
                } else {
                    EQView()
                }
                Spacer(minLength: 0)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "chevron.down") }
                }
            }
        }
    }
}

/// 歌词滚动视图
struct LyricView: View {
    @EnvironmentObject var player: AudioEngine

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 14) {
                    ForEach(player.lyrics) { line in
                        VStack(spacing: 2) {
                            Text(line.text)
                                .font(.body)
                                .foregroundStyle(isActive(line) ? .cyan : .secondary)
                            if let tr = line.translation {
                                Text(tr).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .id(line.id)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 180)
            .mask(LinearGradient(gradient: Gradient(colors: [.clear, .black, .black, .clear]), startPoint: .top, endPoint: .bottom))
            .onChange(of: player.currentTime) { _, new in
                if let active = player.lyrics.last(where: { $0.time <= new }) {
                    withAnimation { proxy.scrollTo(active.id, anchor: .center) }
                }
            }
        }
    }

    private func isActive(_ line: LyricLine) -> Bool {
        guard let idx = player.lyrics.firstIndex(where: { $0.id == line.id }) else { return false }
        let next = player.lyrics.indices.contains(idx + 1) ? player.lyrics[idx + 1].time : .infinity
        return player.currentTime >= line.time && player.currentTime < next
    }
}

/// 九段均衡器
struct EQView: View {
    @EnvironmentObject var player: AudioEngine

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(player.bands.indices, id: \.self) { i in
                    VStack {
                        Slider(value: Binding(
                            get: { player.gains[i] },
                            set: { player.gains[i] = $0 }
                        ), in: -12...12)
                        .rotationEffect(.degrees(-90))
                        .frame(width: 60, height: 22)
                        Text(bandLabel(player.bands[i])).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 150)
            Button("重置") { player.resetEQ() }.buttonStyle(.bordered)
        }
    }

    private func bandLabel(_ f: Float) -> String {
        f >= 1000 ? "\(Int(f / 1000))k" : "\(Int(f))"
    }
}

private extension TimeInterval {
    var formattedTime: String {
        guard isFinite, self >= 0 else { return "0:00" }
        let t = Int(self)
        return String(format: "%d:%02d", t / 60, t % 60)
    }
}
