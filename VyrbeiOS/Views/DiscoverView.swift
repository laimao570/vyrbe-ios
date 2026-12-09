import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var player: AudioEngine
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var library: LibraryViewModel
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            ScrollView {
                // 顶部渐变头图
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: settings.theme.gradientColors,
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(height: 200)
                    LinearGradient(colors: [.clear, Color.black.opacity(0.35)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 200)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("听见喜欢的每一首").font(.title2.bold()).foregroundColor(.white)
                        Text("想听什么？").font(.subheadline).foregroundColor(.white.opacity(0.85))
                    }
                    .padding(20)
                }
                .onTapGesture { showSearch = true }

                VStack(alignment: .leading, spacing: 26) {
                    // 快捷入口
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 14) {
                        QuickTile(icon: "magnifyingglass", title: "搜索", color: settings.theme.primary) { showSearch = true }
                        NavigationLink(value: "rank") {
                            QuickTile(icon: "chart.bar.fill", title: "排行榜", color: .orange, needsLink: false)
                        }
                        NavigationLink(value: "playlist") {
                            QuickTile(icon: "music.note.list", title: "歌单广场", color: .pink, needsLink: false)
                        }
                        NavigationLink(value: "sources") {
                            QuickTile(icon: "slider.horizontal.3", title: "播放源", color: .green, needsLink: false)
                        }
                    }
                    .buttonStyle(.plain)

                    // 今日推荐歌单
                    if !library.playlists.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "今日推荐", subtitle: "按分类找歌单")
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 14) {
                                    ForEach(Array(library.playlists.prefix(12))) { pl in
                                        NavigationLink(value: pl) {
                                            PlaylistCard(playlist: pl, primary: settings.theme.primary)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 2)
                            }
                        }
                    }

                    // 大家在听 / 排行榜预览
                    if !library.rankings.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "大家在听", subtitle: "点开看看榜上的歌")
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 14) {
                                    ForEach(Array(library.rankings.prefix(10))) { rk in
                                        NavigationLink(value: rk) {
                                            RankingCard(ranking: rk, primary: settings.theme.primary)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 2)
                            }
                        }
                    }

                    if library.isLoading {
                        HStack { Spacer(); ProgressView("正在准备推荐…"); Spacer() }
                    }
                    if let msg = library.message, library.playlists.isEmpty, library.rankings.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "music.note.list").font(.system(size: 44)).foregroundStyle(.secondary)
                            Text(msg).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            Text("打开一个播放源，这里就会出现内容")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 40)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 4)
            }
            .background(Color(.systemBackground))
            .navigationTitle("today")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Label("播放源", systemImage: "slider.horizontal.3")
                        .font(.caption).foregroundStyle(settings.theme.primary)
                        .onTapGesture { }
                }
            }
            .navigationDestination(for: String.self) { value in
                switch value {
                case "rank": RankingView()
                case "playlist": PlaylistView()
                case "sources": SourcesView()
                default: EmptyView()
                }
            }
            .navigationDestination(for: Playlist.self) { pl in PlaylistDetailView(playlist: pl) }
            .navigationDestination(for: Ranking.self) { rk in RankingDetailView(ranking: rk) }
            .sheet(isPresented: $showSearch) { SearchView() }
            .task { if library.playlists.isEmpty { await library.load() } }
        }
    }
}

private struct QuickTile: View {
    let icon: String
    let title: String
    let color: Color
    var needsLink: Bool = true
    var action: (() -> Void)? = nil
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(color.opacity(0.16))
                Image(systemName: icon).font(.title3).foregroundStyle(color)
            }
            .frame(height: 52)
            Text(title).font(.caption).foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
        .onTapGesture { action?() }
    }
}

private struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.title3.bold())
            if let subtitle { Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            Spacer()
        }
    }
}

private struct PlaylistCard: View {
    let playlist: Playlist
    let primary: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: playlist.coverURL ?? "")) { img in
                img.resizable().scaledToFill()
            } placeholder: {
                ZStack { primary.opacity(0.2); Image(systemName: "music.note.list").foregroundStyle(primary) }
            }
            .frame(width: 130, height: 130).cornerRadius(12).clipped()
            Text(playlist.title).font(.subheadline.weight(.medium)).lineLimit(2)
                .frame(width: 130, alignment: .leading)
            Text("\(playlist.songCount) 首 · \(playlist.source.displayName)")
                .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                .frame(width: 130, alignment: .leading)
        }
    }
}

private struct RankingCard: View {
    let ranking: Ranking
    let primary: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: ranking.coverURL ?? "")) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    LinearGradient(colors: [primary.opacity(0.5), primary.opacity(0.15)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
                .frame(width: 120, height: 120).cornerRadius(12).clipped()
                Image(systemName: "chart.bar.fill").font(.title).foregroundColor(.white.opacity(0.9))
                    .padding(10).shadow(radius: 2)
            }
            Text(ranking.title).font(.subheadline.weight(.medium)).lineLimit(1).frame(width: 120, alignment: .leading)
        }
    }
}
