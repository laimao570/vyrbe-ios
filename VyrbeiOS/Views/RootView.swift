import SwiftUI

struct RootView: View {
    @EnvironmentObject var player: AudioEngine
    @EnvironmentObject var settings: AppSettings
    @State private var showPlayer = false

    var body: some View {
        TabView {
            DiscoverView()
                .tabItem { Label("发现", systemImage: "compass.fill") }
            RankingView()
                .tabItem { Label("榜单", systemImage: "chart.bar.fill") }
            PlaylistView()
                .tabItem { Label("歌单广场", systemImage: "square.grid.2x2.fill") }
            MoreView()
                .tabItem { Label("我的", systemImage: "person.fill") }
        }
        .tint(settings.theme.primary)
        .safeAreaInset(edge: .bottom) {
            if player.currentSong != nil {
                MiniPlayer { showPlayer = true }
            }
        }
        .fullScreenCover(isPresented: $showPlayer) { PlayerView() }
    }
}

/// 底部迷你播放条（贴近原版：封面 + 歌名 + 播放/下一首 + 进度条）
struct MiniPlayer: View {
    @EnvironmentObject var player: AudioEngine
    @EnvironmentObject var settings: AppSettings
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: player.currentSong?.coverURL ?? "")) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ZStack { settings.theme.primary.opacity(0.25); Image(systemName: "music.note") }
                }
                .frame(width: 46, height: 46)
                .cornerRadius(9)
                .clipped()
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)

                VStack(alignment: .leading, spacing: 3) {
                    Text(player.currentSong?.title ?? "").font(.subheadline.weight(.medium)).lineLimit(1)
                    Text(player.currentSong?.artist ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.borderless)
                Button { player.next() } label: {
                    Image(systemName: "forward.fill").font(.title3).foregroundStyle(.primary)
                }
                .buttonStyle(.borderless)
                .padding(.trailing, 4)
            }
            .padding(.horizontal, 14).padding(.vertical, 9)
            .background(.ultraThinMaterial)
            .overlay(alignment: .bottom) {
                GeometryReader { geo in
                    Rectangle().fill(settings.theme.primary)
                        .frame(width: geo.size.width * progress, height: 2.5)
                }
            }
            .overlay(alignment: .top) { Divider() }
        }
        .buttonStyle(.plain)
    }

    private var progress: CGFloat {
        guard player.duration > 0 else { return 0 }
        return CGFloat(player.currentTime / player.duration)
    }
}
