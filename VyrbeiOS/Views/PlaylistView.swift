import SwiftUI

struct PlaylistView: View {
    @StateObject private var vm = LibraryViewModel()
    @EnvironmentObject var player: AudioEngine

    var body: some View {
        NavigationStack {
            ScrollView {
                if vm.isLoading { ProgressView("加载歌单…").padding() }
                if let msg = vm.message { Text(msg).foregroundStyle(.secondary).padding() }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(vm.playlists) { pl in
                        NavigationLink(value: pl) {
                            VStack(alignment: .leading, spacing: 6) {
                                AsyncImage(url: URL(string: pl.coverURL ?? "")) { img in
                                    img.resizable().scaledToFill()
                                } placeholder: {
                                    Color.gray.opacity(0.25).overlay(Image(systemName: "music.note.list"))
                                }
                                .frame(width: 160, height: 160).cornerRadius(10).clipped()
                                Text(pl.title).font(.subheadline).lineLimit(2)
                                Text(pl.source.displayName).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("歌单")
            .task { if vm.playlists.isEmpty { await vm.load() } }
            .refreshable { await vm.load() }
            .navigationDestination(for: Playlist.self) { pl in
                PlaylistDetailView(playlist: pl)
            }
        }
    }
}

struct PlaylistDetailView: View {
    let playlist: Playlist
    @StateObject private var vm = LibraryViewModel()
    @EnvironmentObject var player: AudioEngine
    @State private var songs: [Song] = []
    @State private var loading = true

    var body: some View {
        List {
            if loading { HStack { Spacer(); ProgressView(); Spacer() } }
            ForEach(songs) { song in
                SongRow(song: song) { player.play(song, from: songs) }
            }
        }
        .listStyle(.plain)
        .navigationTitle(playlist.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            songs = await vm.songs(for: playlist)
            loading = false
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("播放全部") { if !songs.isEmpty { player.setQueue(songs) } }
            }
        }
    }
}
