import SwiftUI

struct RankingView: View {
    @StateObject private var vm = LibraryViewModel()
    @EnvironmentObject var player: AudioEngine

    var body: some View {
        NavigationStack {
            List {
                if vm.isLoading { HStack { Spacer(); ProgressView(); Spacer() } }
                if let msg = vm.message { Text(msg).foregroundStyle(.secondary) }
                ForEach(vm.rankings) { r in
                    NavigationLink(value: r) {
                        HStack(spacing: 12) {
                            AsyncImage(url: URL(string: r.coverURL ?? "")) { img in
                                img.resizable().scaledToFill()
                            } placeholder: {
                                Color.gray.opacity(0.25).overlay(Image(systemName: "chart.bar"))
                            }
                            .frame(width: 48, height: 48).cornerRadius(6).clipped()
                            VStack(alignment: .leading) {
                                Text(r.title)
                                Text(r.source.displayName).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("榜单")
            .task { if vm.rankings.isEmpty { await vm.load() } }
            .refreshable { await vm.load() }
            .navigationDestination(for: Ranking.self) { r in RankingDetailView(ranking: r) }
        }
    }
}

struct RankingDetailView: View {
    let ranking: Ranking
    @StateObject private var vm = LibraryViewModel()
    @EnvironmentObject var player: AudioEngine
    @State private var songs: [Song] = []
    @State private var loading = true

    var body: some View {
        List {
            if loading { HStack { Spacer(); ProgressView(); Spacer() } }
            ForEach(Array(songs.enumerated()), id: \.element.id) { idx, song in
                HStack {
                    Text("\(idx + 1)").frame(width: 24).foregroundStyle(.secondary)
                    SongRow(song: song) { player.play(song, from: songs) }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(ranking.title)
        .navigationBarTitleDisplayMode(.inline)
        .task { songs = await vm.songs(for: ranking); loading = false }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("播放全部") { if !songs.isEmpty { player.setQueue(songs) } }
            }
        }
    }
}
