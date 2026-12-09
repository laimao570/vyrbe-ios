import Foundation

/// 音源类型，对应 Android 版内置的几个音乐平台
enum SourceID: String, CaseIterable, Identifiable, Codable, Sendable {
    case kugou, netease, qq, migu, kuwo

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .kugou: return "酷狗音乐"
        case .netease: return "网易云音乐"
        case .qq: return "QQ音乐"
        case .migu: return "咪咕音乐"
        case .kuwo: return "酷我音乐"
        }
    }
}

/// 歌曲模型
struct Song: Identifiable, Hashable, Codable, Sendable {
    var id: String
    var title: String
    var artist: String
    var album: String
    var coverURL: String?
    var source: SourceID
    /// 音源内部 id，用于换取播放地址
    var sourceSongID: String
    var duration: TimeInterval = 0

    static func == (lhs: Song, rhs: Song) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// 歌单模型
struct Playlist: Identifiable, Hashable, Codable, Sendable {
    var id: String
    var title: String
    var coverURL: String?
    var description: String = ""
    var source: SourceID
    var sourcePlaylistID: String
    var songCount: Int = 0
    var tags: [String] = []

    static func == (lhs: Playlist, rhs: Playlist) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// 榜单分类
struct Ranking: Identifiable, Hashable, Codable, Sendable {
    var id: String
    var title: String
    var source: SourceID
    var sourceRankID: String
    var coverURL: String?
    var sourcePlaylistID: String = ""

    static func == (lhs: Ranking, rhs: Ranking) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// 搜索结果分组
struct SearchResults: Sendable {
    var songs: [Song] = []
    var playlists: [Playlist] = []
}

/// 一条歌词
struct LyricLine: Identifiable, Hashable, Sendable {
    var id: Int
    var time: TimeInterval
    var text: String
    var translation: String?
}
