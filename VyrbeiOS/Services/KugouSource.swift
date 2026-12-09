import Foundation

/// 酷狗音乐音源
struct KugouSource: MusicSource {
    let id: SourceID = .kugou
    let name = "酷狗音乐"

    func searchSongs(_ keyword: String) async throws -> [Song] {
        let q = NetworkClient.query([
            "keyword": keyword, "page": 1, "pagesize": 40,
            "bitrate": 0, "featuretype": 1, "platform": "iPhone",
            "userid": 0, "clientver": 1000
        ])
        guard let url = URL(string: "https://songsearch.kugou.com/song_search_v2?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let list = data["lists"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let sid = item["FileHash"] as? String else { return nil }
            return Song(
                id: "kugou_\(sid)",
                title: item["SongName"] as? String ?? "未知歌曲",
                artist: item["SingerName"] as? String ?? "未知歌手",
                album: item["AlbumName"] as? String ?? "",
                coverURL: item["AlbumPic"] as? String,
                source: .kugou,
                sourceSongID: sid,
                duration: item["Duration"] as? Double ?? 0
            )
        }
    }

    func rankings() async throws -> [Ranking] {
        guard let url = URL(string: "http://mobilecdnbj.kugou.com/api/v3/rank/list?showtype=0") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let list = data["list"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let rid = item["rankid"] else { return nil }
            return Ranking(
                id: "kugou_r_\(rid)",
                title: item["rankname"] as? String ?? "榜单",
                source: .kugou,
                sourceRankID: "\(rid)"
            )
        }
    }

    func rankingSongs(_ ranking: Ranking) async throws -> [Song] {
        guard let url = URL(string: "http://mobilecdnbj.kugou.com/api/v3/rank/song?rankid=\(ranking.sourceRankID)&page=1&pagesize=60") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let list = data["songlist"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let hash = item["hash"] as? String else { return nil }
            return Song(
                id: "kugou_\(hash)",
                title: item["songname"] as? String ?? "未知歌曲",
                artist: item["singername"] as? String ?? "未知歌手",
                album: item["albumname"] as? String ?? "",
                coverURL: item["album_img"] as? String,
                source: .kugou,
                sourceSongID: hash,
                duration: item["duration"] as? Double ?? 0
            )
        }
    }

    func playURL(for song: Song) async throws -> URL? {
        // 老接口：需要 hash + album_id，返回「\"hash\"|...」格式
        let q = NetworkClient.query([
            "hash": song.sourceSongID,
            "album_id": "",
            "type": "shiqq",
            "userid": 0
        ])
        guard let url = URL(string: "https://www.kugou.com/yy/index.php?r=play/getdata&\(q)") else { return nil }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let play = data["play_url"] as? String, !play.isEmpty else { return nil }
        return URL(string: play)
    }

    func lyric(for song: Song) async throws -> [LyricLine] {
        let q = NetworkClient.query([
            "ver": 1, "man": "no", "client": "pc",
            "hash": song.sourceSongID, "keyword": song.title,
            "duration": Int(song.duration)
        ])
        guard let searchURL = URL(string: "http://lyrics.kugou.com/search?\(q)") else { return [] }
        let searchJSON = try await NetworkClient.json(searchURL)
        guard let candidates = searchJSON["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let id = first["id"], let accessKey = first["accesskey"] else { return [] }
        let dlq = NetworkClient.query(["ver": 1, "client": "pc", "id": "\(id)", "accesskey": "\(accessKey)"])
        guard let dlURL = URL(string: "http://lyrics.kugou.com/download?\(dlq)") else { return [] }
        let dlJSON = try await NetworkClient.json(dlURL)
        guard let content = dlJSON["content"] as? String,
              let decoded = Data(base64Encoded: content),
              let raw = String(data: decoded, encoding: .utf8) else { return [] }
        return LyricParser.parse(raw)
    }
}
