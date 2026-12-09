import Foundation

/// 所有音源统一实现的协议
protocol MusicSource: Sendable {
    var id: SourceID { get }
    var name: String { get }

    /// 搜索歌曲
    func searchSongs(_ keyword: String) async throws -> [Song]
    /// 搜索歌单
    func searchPlaylists(_ keyword: String) async throws -> [Playlist]
    /// 热门歌单广场
    func recommendPlaylists() async throws -> [Playlist]
    /// 歌单详情
    func playlistSongs(_ playlist: Playlist) async throws -> [Song]
    /// 榜单列表
    func rankings() async throws -> [Ranking]
    /// 榜单歌曲
    func rankingSongs(_ ranking: Ranking) async throws -> [Song]
    /// 获取播放地址
    func playURL(for song: Song) async throws -> URL?
    /// 获取歌词
    func lyric(for song: Song) async throws -> [LyricLine]
}

extension MusicSource {
    func searchSongs(_ keyword: String) async throws -> [Song] { [] }
    func searchPlaylists(_ keyword: String) async throws -> [Playlist] { [] }
    func recommendPlaylists() async throws -> [Playlist] { [] }
    func playlistSongs(_ playlist: Playlist) async throws -> [Song] { [] }
    func rankings() async throws -> [Ranking] { [] }
    func rankingSongs(_ ranking: Ranking) async throws -> [Song] { [] }
    func playURL(for song: Song) async throws -> URL? { nil }
    func lyric(for song: Song) async throws -> [LyricLine] { [] }
}

/// LRC 歌词解析（公共实现）
enum LyricParser {
    static func parse(_ raw: String) -> [LyricLine] {
        var lines: [LyricLine] = []
        // 匹配 [mm:ss.xx] 或 [mm:ss:xx]
        let pattern = #"\[(\d{1,3}):(\d{2})[.:](\d{1,3})\](.*)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = raw as NSString
        let matches = regex.matches(in: raw, range: NSRange(location: 0, length: ns.length))
        for (idx, m) in matches.enumerated() {
            guard m.numberOfRanges >= 5 else { continue }
            let min = Double(ns.substring(with: m.range(at: 1))) ?? 0
            let sec = Double(ns.substring(with: m.range(at: 2))) ?? 0
            let fracRaw = ns.substring(with: m.range(at: 3))
            let frac = (Double(fracRaw) ?? 0) / pow(10, Double(fracRaw.count))
            let time = min * 60 + sec + frac
            let text = ns.substring(with: m.range(at: 4)).trimmingCharacters(in: .whitespaces)
            if !text.isEmpty { lines.append(LyricLine(id: idx, time: time, text: text)) }
        }
        return lines.sorted { $0.time < $1.time }
    }
}
