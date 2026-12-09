import Foundation

/// 轻量网络层：负责拼参数、设置 UA、解析 JSON / 文本
enum NetworkClient {

    static let sharedHeaders: [String: String] = [
        "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148",
        "Accept": "application/json, text/plain, */*"
    ]

    static func request(_ url: URL, headers: [String: String] = [:]) async throws -> Data {
        var req = URLRequest(url: url)
        sharedHeaders.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        headers.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        req.timeoutInterval = 12
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    static func requestString(_ url: URL, headers: [String: String] = [:]) async throws -> String {
        let data = try await request(url, headers: headers)
        if let s = String(data: data, encoding: .utf8) { return s }
        // 部分接口返回 GBK，iOS 用 CFString 转换
        return String(decoding: data, as: UTF8.self)
    }

    static func json(_ url: URL, headers: [String: String] = [:]) async throws -> [String: Any] {
        let data = try await request(url, headers: headers)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }

    /// 把字典编码成 query，支持数组值
    static func query(_ params: [String: Any]) -> String {
        var parts: [String] = []
        for (key, value) in params {
            if let arr = value as? [String] {
                for v in arr { parts.append("\(key)=\(escape(v))") }
            } else {
                parts.append("\(key)=\(escape("\(value)"))")
            }
        }
        return parts.joined(separator: "&")
    }

    private static func escape(_ s: String) -> String {
        s.addingPercentEncoding(withAllowedCharacters: .alphanumerics.union(CharacterSet(charactersIn: "-._~"))) ?? s
    }
}
