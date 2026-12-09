import SwiftUI

struct RootView: View {
    @EnvironmentObject var player: AudioEngine
    @State private var showPlayer = false

    var body: some View {
        TabView {
            DiscoverView().tabItem { Label("发现", systemImage: "house.fill") }
            SearchView().tabItem { Label("搜索", systemImage: "magnifyingglass") }
            PlaylistView().tabItem { Label("歌单", systemImage: "music.note.list") }
            RankingView().tabItem { Label("榜单", systemImage: "chart.bar.fill") }
            MoreView().tabItem { Label("更多", systemImage: "ellipsis.circle") }
        }
        .tint(.cyan)
        .safeAreaInset(edge: .bottom) {
            if player.currentSong != nil {
                MiniPlayer { showPlayer = true }
            }
        }
        .sheet(isPresented: $showPlayer) { PlayerView() }
    }
}

/// 底部迷你播放条
struct MiniPlayer: View {
    @EnvironmentObject var player: AudioEngine
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: player.currentSong?.coverURL ?? "")) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3).overlay(Image(systemName: "music.note"))
                }
                .frame(width: 44, height: 44).cornerRadius(8).clipped()

                VStack(alignment: .leading, spacing: 2) {
                    Text(player.currentSong?.title ?? "").font(.subheadline).lineLimit(1)
                    Text(player.currentSong?.artist ?? "").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title)
                }
                .buttonStyle(.borderless)
                Button { player.next() } label: {
                    Image(systemName: "forward.fill").font(.title3)
                }.buttonStyle(.borderless)
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .overlay(alignment: .bottom) {
                GeometryReader { geo in
                    Rectangle().fill(.cyan)
                        .frame(width: geo.size.width * progress, height: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var progress: CGFloat {
        guard player.duration > 0 else { return 0 }
        return CGFloat(player.currentTime / player.duration)
    }
}
