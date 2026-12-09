import Foundation

/// 网易云音乐音源
struct NetEaseSource: MusicSource {
    let id: SourceID = .netease
    let name = "网易云音乐"
    private let base = "https://music.163.com"

    func searchSongs(_ keyword: String) async throws -> [Song] {
        let q = NetworkClient.query(["s": keyword, "type": 1, "offset": 0, "limit": 40])
        guard let url = URL(string: "\(base)/api/search/get/web?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let songs = json["result"] as? [String: Any],
              let list = songs["songs"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let sid = item["id"] else { return nil }
            let artists = item["artists"] as? [[String: Any]]
            let album = item["album"] as? [String: Any]
            return Song(
                id: "netease_\(sid)",
                title: item["name"] as? String ?? "未知歌曲",
                artist: artists?.first?["name"] as? String ?? "未知歌手",
                album: album?["name"] as? String ?? "",
                coverURL: album?["picUrl"] as? String,
                source: .netease,
                sourceSongID: "\(sid)",
                duration: (item["duration"] as? Double ?? 0) / 1000
            )
        }
    }

    func searchPlaylists(_ keyword: String) async throws -> [Playlist] {
        let q = NetworkClient.query(["s": keyword, "type": 1000, "offset": 0, "limit": 30])
        guard let url = URL(string: "\(base)/api/search/get/web?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let result = json["result"] as? [String: Any],
              let list = result["playlists"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let pid = item["id"] else { return nil }
            return Playlist(
                id: "netease_pl_\(pid)",
                title: item["name"] as? String ?? "歌单",
                coverURL: item["coverImgUrl"] as? String,
                description: item["description"] as? String ?? "",
                source: .netease,
                sourcePlaylistID: "\(pid)",
                songCount: (item["trackCount"] as? Int) ?? 0,
                tags: item["tags"] as? [String] ?? []
            )
        }
    }

    func recommendPlaylists() async throws -> [Playlist] {
        let q = NetworkClient.query(["cat": "全部", "limit": 30, "offset": 0, "order": "hot"])
        guard let url = URL(string: "\(base)/api/playlist/list?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let list = json["playlists"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let pid = item["id"] else { return nil }
            return Playlist(
                id: "netease_pl_\(pid)",
                title: item["name"] as? String ?? "歌单",
                coverURL: item["coverImgUrl"] as? String,
                source: .netease,
                sourcePlaylistID: "\(pid)",
                songCount: (item["trackCount"] as? Int) ?? 0,
                tags: item["tags"] as? [String] ?? []
            )
        }
    }

    func playlistSongs(_ playlist: Playlist) async throws -> [Song] {
        guard let url = URL(string: "\(base)/api/v6/playlist/detail?id=\(playlist.sourcePlaylistID)&n=1000") else { return [] }
        let json = try await NetworkClient.json(url)
        let detail = json["result"] as? [String: Any] ?? json
        guard let tracks = detail["tracks"] as? [[String: Any]] else { return [] }
        return tracks.compactMap { item in
            guard let sid = item["id"] else { return nil }
            let artists = item["artists"] as? [[String: Any]]
            let album = item["album"] as? [String: Any]
            return Song(
                id: "netease_\(sid)",
                title: item["name"] as? String ?? "未知歌曲",
                artist: artists?.first?["name"] as? String ?? "未知歌手",
                album: album?["name"] as? String ?? "",
                coverURL: album?["picUrl"] as? String,
                source: .netease,
                sourceSongID: "\(sid)",
                duration: (item["duration"] as? Double ?? 0) / 1000
            )
        }
    }

    func rankings() async throws -> [Ranking] {
        guard let url = URL(string: "\(base)/api/toplist") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let list = json["list"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let rid = item["id"] else { return nil }
            return Ranking(
                id: "netease_r_\(rid)",
                title: item["name"] as? String ?? "榜单",
                source: .netease,
                sourceRankID: "\(rid)",
                coverURL: item["coverImgUrl"] as? String
            )
        }
    }

    func rankingSongs(_ ranking: Ranking) async throws -> [Song] {
        let p = Playlist(
            id: ranking.id,
            title: ranking.title,
            coverURL: ranking.coverURL,
            source: ranking.source,
            sourcePlaylistID: ranking.sourceRankID
        )
        return try await playlistSongs(p)
    }

    func playURL(for song: Song) async throws -> URL? {
        // 官方外链接口会 302 到实际音频，地区/版权限制时返回错误页
        return URL(string: "\(base)/song/media/outer/url?id=\(song.sourceSongID).mp3")
    }

    func lyric(for song: Song) async throws -> [LyricLine] {
        guard let url = URL(string: "\(base)/api/song/lyric?id=\(song.sourceSongID)&lv=1&kv=1&tv=-1") else { return [] }
        let json = try await NetworkClient.json(url)
        let lrc = (json["lrc"] as? [String: Any])?["lyric"] as? String ?? ""
        let trans = (json["tlyric"] as? [String: Any])?["lyric"] as? String ?? ""
        var lines = LyricParser.parse(lrc)
        let translations = LyricParser.parse(trans)
        // 按时间就近配对翻译
        for i in lines.indices {
            if let match = translations.first(where: { abs($0.time - lines[i].time) < 0.2 }) {
                lines[i].translation = match.text
            }
        }
        return lines
    }
}
