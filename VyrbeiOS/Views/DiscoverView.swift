import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var player: AudioEngine

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // 顶部欢迎
                    VStack(alignment: .leading, spacing: 6) {
                        Text("把喜欢的音乐\n都放在一起").font(.largeTitle.bold())
                        Text("搜索 · 播放源 · 歌单 · 歌词 · 调音 · 榜单")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.top, 8)

                    // 快捷入口
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 14) {
                        NavigationLink(value: "search") { Tile(icon: "magnifyingglass", title: "找歌", subtitle: "搜索歌曲与歌单") }
                        NavigationLink(value: "rank") { Tile(icon: "chart.bar.fill", title: "榜单", subtitle: "发现热门好歌") }
                        NavigationLink(value: "playlist") { Tile(icon: "music.note.list", title: "歌单", subtitle: "按心情与场景") }
                        NavigationLink(value: "sources") { Tile(icon: "slider.horizontal.3", title: "播放源", subtitle: "管理音源开关") }
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading) {
                        Label("从发现开始", systemImage: "sparkles").font(.headline)
                        Text("已经知道名字时，搜索框最直接；暂时没有目标时，推荐与榜单可以提供方向。")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("发现")
            .navigationDestination(for: String.self) { value in
                switch value {
                case "search": SearchView()
                case "rank": RankingView()
                case "playlist": PlaylistView()
                case "sources": SourcesView()
                default: EmptyView()
                }
            }
        }
    }
}

private struct Tile: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).font(.title).foregroundStyle(.cyan)
            Text(title).font(.headline)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}
