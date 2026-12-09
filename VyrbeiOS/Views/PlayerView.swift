import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var player: AudioEngine
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) var dismiss
    @State private var tab: Int = 0  // 0 封面 1 歌词 2 调音
    @State private var showQueue = false
    @State private var soundEffect = "默认"
    @State private var sleepMinutes = 0

    private let effects = ["默认", "录音棚", "音乐厅", "教堂", "体育馆", "剧场", "流行", "摇滚", "爵士", "古典", "电子", "人声"]
    private let sleepOptions = [0, 15, 30, 45, 60, 90]

    var body: some View {
        ZStack {
            // 主题渐变背景
            LinearGradient(colors: settings.theme.gradientColors.map { $0.opacity(0.55) },
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.35).ignoresSafeArea())

            VStack(spacing: 0) {
                // 顶部栏
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down").font(.title3).foregroundColor(.white)
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("正在播放").font(.caption).foregroundColor(.white.opacity(0.7))
                        Text(player.currentSong?.source.displayName ?? "")
                            .font(.caption2).foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    Button { showQueue = true } label: {
                        Image(systemName: "list.bullet").font(.title3).foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 20).padding(.top, 8)

                // 内容切换区
                TabView(selection: $tab) {
                    CoverPage().tag(0)
                    LyricView().tag(1)
                    EQView().tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: tab)

                // 分页指示
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Capsule().fill(i == tab ? Color.white : Color.white.opacity(0.3))
                            .frame(width: i == tab ? 18 : 6, height: 6)
                            .animation(.easeInOut, value: tab)
                    }
                }
                .padding(.top, 4)

                // 歌曲信息
                VStack(spacing: 4) {
                    Text(player.currentSong?.title ?? "未播放")
                        .font(.title3.bold()).foregroundColor(.white).lineLimit(1)
                    Text(player.currentSong?.artist ?? "")
                        .font(.subheadline).foregroundColor(.white.opacity(0.7)).lineLimit(1)
                }
                .padding(.top, 12)

                // 进度条
                VStack(spacing: 2) {
                    Slider(value: Binding(get: { player.currentTime }, set: { player.seek(to: $0) }),
                           in: 0...max(player.duration, 1))
                        .tint(.white)
                    HStack {
                        Text(player.currentTime.formattedTime)
                        Spacer()
                        Text(player.duration.formattedTime)
                    }
                    .font(.caption2).foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 24)

                if let err = player.error {
                    Text(err).font(.caption2).foregroundColor(.white.opacity(0.8)).padding(.top, 2)
                }

                // 播放控制
                HStack(spacing: 44) {
                    Button { player.previous() } label: {
                        Image(systemName: "backward.fill").font(.title2).foregroundColor(.white)
                    }
                    Button { player.toggle() } label: {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 62)).foregroundColor(.white)
                    }
                    Button { player.next() } label: {
                        Image(systemName: "forward.fill").font(.title2).foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                .padding(.vertical, 8)

                // 底部工具：音效 / 定时 / 队列
                HStack(spacing: 0) {
                    Menu {
                        ForEach(effects, id: \.self) { e in
                            Button { soundEffect = e } label: {
                                HStack { Text(e); if soundEffect == e { Image(systemName: "checkmark") } }
                            }
                        }
                    } label: {
                        ToolButton(icon: "waveform", text: soundEffect)
                    }
                    Spacer()
                    Menu {
                        ForEach(sleepOptions, id: \.self) { m in
                            Button { sleepMinutes = m } label: {
                                HStack { Text(m == 0 ? "关闭定时" : "\(m) 分钟后停止"); if sleepMinutes == m { Image(systemName: "checkmark") } }
                            }
                        }
                    } label: {
                        ToolButton(icon: "moon", text: sleepMinutes == 0 ? "定时" : "\(sleepMinutes)分")
                    }
                    Spacer()
                    Button { showQueue = true } label: { ToolButton(icon: "list.bullet", text: "队列") }
                    Spacer()
                    Button { settings.blurCover.toggle() } label: {
                        ToolButton(icon: settings.blurCover ? "circle.lefthalf.filled" : "circle", text: "模糊封面")
                    }
                }
                .buttonStyle(.plain)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .sheet(isPresented: $showQueue) { QueueSheet().environmentObject(player) }
    }
}

// 封面页
private struct CoverPage: View {
    @EnvironmentObject var player: AudioEngine
    @EnvironmentObject var settings: AppSettings
    var body: some View {
        VStack {
            Spacer(minLength: 10)
            AsyncImage(url: URL(string: player.currentSong?.coverURL ?? "")) { img in
                img.resizable().scaledToFit()
            } placeholder: {
                ZStack {
                    LinearGradient(colors: settings.theme.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "music.note").font(.system(size: 70)).foregroundColor(.white.opacity(0.8))
                }
            }
            .frame(width: 300, height: 300)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.45), radius: 20, y: 10)
            .blur(radius: settings.blurCover ? 6 : 0)
            Spacer(minLength: 10)
        }
    }
}

// 歌词页
struct LyricView: View {
    @EnvironmentObject var player: AudioEngine
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 18) {
                    ForEach(player.lyrics) { line in
                        VStack(spacing: 3) {
                            Text(line.text)
                                .font(.body.weight(isActive(line) ? .semibold : .regular))
                                .foregroundColor(isActive(line) ? .white : .white.opacity(0.45))
                            if let tr = line.translation {
                                Text(tr).font(.caption).foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .id(line.id)
                        .frame(maxWidth: .infinity)
                    }
                    if player.lyrics.isEmpty {
                        Text("这首歌暂时没有歌词").font(.subheadline).foregroundColor(.white.opacity(0.5))
                            .frame(maxWidth: .infinity).padding(.top, 80)
                    }
                }
                .padding(.horizontal, 30).padding(.vertical, 20)
            }
            .mask(LinearGradient(gradient: Gradient(colors: [.clear, .black, .black, .clear]),
                                 startPoint: .top, endPoint: .bottom))
            .frame(maxHeight: 340)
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

// 十段均衡器
struct EQView: View {
    @EnvironmentObject var player: AudioEngine
    private let labels = ["60", "170", "310", "600", "1k", "3k", "6k", "12k", "14k"]
    var body: some View {
        VStack(spacing: 12) {
            Text("十段均衡器").font(.subheadline.weight(.semibold)).foregroundColor(.white)
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(player.bands.indices, id: \.self) { i in
                    VStack(spacing: 6) {
                        Text(String(format: "%+.0f", player.gains[i]))
                            .font(.caption2).foregroundColor(.white.opacity(0.6)).frame(width: 30)
                        Slider(value: Binding(get: { player.gains[i] }, set: { player.gains[i] = $0 }), in: -12...12)
                            .rotationEffect(.degrees(-90))
                            .frame(width: 130, height: 26)
                            .tint(.white)
                        Text(labels[i]).font(.caption2).foregroundColor(.white.opacity(0.7))
                    }
                    .frame(width: 34)
                }
            }
            .frame(height: 210)
            Button { player.resetEQ() } label: {
                Text("恢复原声").font(.caption).padding(.horizontal, 16).padding(.vertical, 6)
                    .background(Color.white.opacity(0.18), in: Capsule()).foregroundColor(.white)
            }
        }
    }
}

private struct ToolButton: View {
    let icon: String
    let text: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.title3)
            Text(text).font(.caption2).lineLimit(1)
        }
        .frame(minWidth: 60)
    }
}

// 播放队列
private struct QueueSheet: View {
    @EnvironmentObject var player: AudioEngine
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("正在播放 \(player.queue.count) 首") {
                    ForEach(player.queue.indices, id: \.self) { i in
                        let song = player.queue[i]
                        Button {
                            player.currentIndex = i
                            player.play(song)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: i == player.currentIndex ? "waveform" : "music.note")
                                    .foregroundColor(i == player.currentIndex ? .accentColor : .secondary)
                                VStack(alignment: .leading) {
                                    Text(song.title).lineLimit(1)
                                    Text(song.artist).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if i == player.currentIndex { Image(systemName: "speaker.wave.2.fill").foregroundColor(.accentColor) }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("播放队列")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

private extension TimeInterval {
    var formattedTime: String {
        guard isFinite, self >= 0 else { return "0:00" }
        let t = Int(self)
        return String(format: "%d:%02d", t / 60, t % 60)
    }
}
