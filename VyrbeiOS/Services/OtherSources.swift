import Foundation

/// QQ 音乐音源
struct QQSource: MusicSource {
    let id: SourceID = .qq
    let name = "QQ音乐"

    func searchSongs(_ keyword: String) async throws -> [Song] {
        let q = NetworkClient.query(["w": keyword, "p": 1, "n": 40, "format": "json", "platform": "yqq.json"])
        guard let url = URL(string: "https://c.y.qq.com/soso/fcgi-bin/client_search_cp?\(q)") else { return [] }
        let data = try await NetworkClient.request(url)
        // 该接口有时返回 JSONP
        var clean = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespaces)
        if let open = clean.firstIndex(of: "("), clean.hasSuffix(")") {
            clean = String(clean[clean.index(after: open)..<clean.index(before: clean.endIndex)])
        }
        guard let d = clean.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
              let dataObj = json["data"] as? [String: Any],
              let songObj = dataObj["song"] as? [String: Any],
              let list = songObj["list"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let mid = item["songmid"] as? String else { return nil }
            let singers = item["singer"] as? [[String: Any]]
            let album = item["album"] as? [String: Any]
            return Song(
                id: "qq_\(mid)",
                title: item["songname"] as? String ?? "未知歌曲",
                artist: singers?.first?["name"] as? String ?? "未知歌手",
                album: album?["name"] as? String ?? "",
                coverURL: album?["mid"].map { "https://y.gtimg.cn/music/photo_new/T002R500x500M000\($0).jpg" },
                source: .qq,
                sourceSongID: mid,
                duration: item["interval"] as? Double ?? 0
            )
        }
    }

    func rankings() async throws -> [Ranking] {
        let q = NetworkClient.query(["g_tk": 5381, "inCharset": "utf-8", "outCharset": "utf-8", "format": "json"])
        guard let url = URL(string: "https://c.y.qq.com/splcloud/fcgi-bin/fcg_get_diss_by_tag.fcg?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let list = data["list"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let mid = item["dissid"] as? String else { return nil }
            return Ranking(
                id: "qq_r_\(mid)",
                title: item["dissname"] as? String ?? "榜单",
                source: .qq,
                sourceRankID: mid,
                coverURL: item["imgurl"] as? String
            )
        }
    }

    func rankingSongs(_ ranking: Ranking) async throws -> [Song] {
        let q = NetworkClient.query(["disstid": ranking.sourceRankID, "format": "json", "inCharset": "utf-8", "outCharset": "utf-8"])
        guard let url = URL(string: "https://c.y.qq.com/qzone/fcg-bin/fcg_ucc_getcdinfo_byids_cp.fcg?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let list = json["songlist"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let mid = item["songmid"] as? String else { return nil }
            let singers = item["singer"] as? [[String: Any]]
            let album = item["album"] as? [String: Any]
            return Song(
                id: "qq_\(mid)",
                title: item["songname"] as? String ?? "未知歌曲",
                artist: singers?.first?["name"] as? String ?? "未知歌手",
                album: album?["name"] as? String ?? "",
                coverURL: album?["mid"].map { "https://y.gtimg.cn/music/photo_new/T002R500x500M000\($0).jpg" },
                source: .qq,
                sourceSongID: mid,
                duration: item["interval"] as? Double ?? 0
            )
        }
    }

    func playURL(for song: Song) async throws -> URL? {
        nil // vkey 签名接口需服务端配合，iOS 端可在此接入自己的签名服务
    }

    func lyric(for song: Song) async throws -> [LyricLine] {
        let q = NetworkClient.query([
            "songmid": song.sourceSongID, "format": "json",
            "inCharset": "utf-8", "outCharset": "utf-8", "nobycat": 1
        ])
        guard let url = URL(string: "https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg?\(q)") else { return [] }
        var req = URLRequest(url: url)
        req.setValue("y.qq.com", forHTTPHeaderField: "Referer")
        req.setValue(NetworkClient.sharedHeaders["User-Agent"]!, forHTTPHeaderField: "User-Agent")
        let data = try await URLSession.shared.data(for: req).0
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let b64 = json["lyric"] as? String,
              let decoded = Data(base64Encoded: b64),
              let raw = String(data: decoded, encoding: .utf8) else { return [] }
        return LyricParser.parse(raw)
    }
}

/// 酷我音乐音源
struct KuwoSource: MusicSource {
    let id: SourceID = .kuwo
    let name = "酷我音乐"

    func searchSongs(_ keyword: String) async throws -> [Song] {
        let q = NetworkClient.query([
            "all": keyword, "ft": "music", "pn": 1, "rn": 40, "al": 1
        ])
        guard let url = URL(string: "http://search.kuwo.cn/r.s?\(q)") else { return [] }
        let text = try await NetworkClient.requestString(url)
        // 返回类 JSON 但 key 无引号，做简单修补
        let fixed = text.replacingOccurrences(of: "&", with: "\",\"")
        guard let d = fixed.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
              let list = json["SONGLIST"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let rid = item["RID"] as? String else { return nil }
            return Song(
                id: "kuwo_\(rid)",
                title: item["NAME"] as? String ?? "未知歌曲",
                artist: item["ARTIST"] as? String ?? "未知歌手",
                album: item["ALBUM"] as? String ?? "",
                source: .kuwo,
                sourceSongID: rid
            )
        }
    }

    func playURL(for song: Song) async throws -> URL? {
        guard let url = URL(string: "http://m.kuwo.cn/newh5/singles/songinfoandlrc?musicId=\(song.sourceSongID)") else { return nil }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let info = data["songinfo"] as? [String: Any],
              let urlStr = info["url"] as? String else { return nil }
        return URL(string: urlStr)
    }
}

/// 咪咕音乐音源（搜索与榜单用官方 H5 接口）
struct MiguSource: MusicSource {
    let id: SourceID = .migu
    let name = "咪咕音乐"

    func searchSongs(_ keyword: String) async throws -> [Song] {
        let q = NetworkClient.query(["text": keyword, "pageSize": 30, "pageNo": 1, "type": 0])
        guard let url = URL(string: "https://pd.musicapp.migu.cn/MIGUM3.0/v1.0/content/search_all.do?\(q)") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let items = data["items"] as? [[String: Any]] else { return [] }
        return items.compactMap { item in
            let song = item["songInfo"] as? [String: Any] ?? item
            guard let sid = song["id"] as? String else { return nil }
            return Song(
                id: "migu_\(sid)",
                title: song["name"] as? String ?? "未知歌曲",
                artist: song["singer"] as? String ?? "未知歌手",
                album: song["album"] as? String ?? "",
                source: .migu,
                sourceSongID: sid
            )
        }
    }

    func rankings() async throws -> [Ranking] {
        guard let url = URL(string: "https://app.c.nf.migu.cn/MIGUM3.0/v1.0/template/musiclistplaza-taglist/release") else { return [] }
        let json = try await NetworkClient.json(url)
        guard let data = json["data"] as? [String: Any],
              let list = data["tagList"] as? [[String: Any]] else { return [] }
        return list.compactMap { item in
            guard let rid = item["tagId"] as? String else { return nil }
            return Ranking(
                id: "migu_r_\(rid)",
                title: item["tagName"] as? String ?? "榜单",
                source: .migu,
                sourceRankID: rid
            )
        }
    }
}
