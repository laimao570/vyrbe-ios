import Foundation

@MainActor
final class LibraryViewModel: ObservableObject {
    static let shared = LibraryViewModel()

    @Published var playlists: [Playlist] = []
    @Published var rankings: [Ranking] = []
    @Published var isLoading = false
    @Published var message: String?
    @Published var favorites: Set<String> {
        didSet { UserDefaults.standard.set(Array(favorites), forKey: "vyrbe.favorites") }
    }

    init() {
        favorites = Set(UserDefaults.standard.stringArray(forKey: "vyrbe.favorites") ?? [])
    }

    func isFavorite(_ song: Song) -> Bool { favorites.contains(song.id) }
    func toggleFavorite(_ song: Song) {
        if favorites.contains(song.id) { favorites.remove(song.id) }
        else { favorites.insert(song.id) }
    }
    var favoriteSongs: [Song] { [] }

    func load() async {
        isLoading = true
        let sources = SourceRegistry.shared.activeSources
        async let pl = sources.concurrentMap { try await $0.recommendPlaylists() }
        async let rk = sources.concurrentMap { try await $0.rankings() }
        let p = await pl
        let r = await rk
        playlists = p.flatMap { $0 }
        rankings = r.flatMap { $0 }
        isLoading = false
        if playlists.isEmpty && rankings.isEmpty { message = "暂时无法获取推荐内容，请检查网络或启用更多音源" }
    }

    func songs(for playlist: Playlist) async -> [Song] {
        guard let source = SourceRegistry.shared.source(for: playlist.source) else { return [] }
        return (try? await source.playlistSongs(playlist)) ?? []
    }

    func songs(for ranking: Ranking) async -> [Song] {
        guard let source = SourceRegistry.shared.source(for: ranking.source) else { return [] }
        return (try? await source.rankingSongs(ranking)) ?? []
    }
}
