import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var keyword = ""
    @Published var songs: [Song] = []
    @Published var playlists: [Playlist] = []
    @Published var isLoading = false
    @Published var message: String?

    private var task: Task<Void, Never>?

    func search() {
        task?.cancel()
        let key = keyword.trimmingCharacters(in: .whitespaces)
        guard !key.isEmpty else {
            songs = []; playlists = []
            return
        }
        isLoading = true
        message = nil
        task = Task {
            let sources = SourceRegistry.shared.activeSources
            async let songLists = sources.concurrentMap { source in
                try? await source.searchSongs(key)
            }
            async let playlistLists = sources.concurrentMap { source in
                try? await source.searchPlaylists(key)
            }
            let s = await songLists
            let p = await playlistLists
            guard !Task.isCancelled else { return }
            songs = s.flatMap { $0 }
            playlists = p.flatMap { $0 }
            isLoading = false
            if songs.isEmpty && playlists.isEmpty { message = "没有找到相关结果，试试其他音源或关键词" }
        }
    }

    func cancel() { task?.cancel(); isLoading = false }
}

extension Sequence {
    func concurrentMap<T>(_ transform: @escaping (Element) async throws -> T) async -> [T] where Element: Sendable, T: Sendable {
        await withTaskGroup(of: T?.self) { group in
            for element in self {
                group.addTask { try? await transform(element) }
            }
            var results: [T] = []
            for await value in group { if let value { results.append(value) } }
            return results
        }
    }
}
