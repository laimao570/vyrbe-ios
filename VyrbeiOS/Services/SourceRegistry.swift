import Foundation

/// 音源注册表：集中管理启用的音源
@MainActor
final class SourceRegistry: ObservableObject {
    static let shared = SourceRegistry()

    @Published var enabled: Set<SourceID> {
        didSet { UserDefaults.standard.save(enabled) }
    }

    private let all: [SourceID: any MusicSource] = [
        .kugou: KugouSource(),
        .netease: NetEaseSource(),
        .qq: QQSource(),
        .migu: MiguSource(),
        .kuwo: KuwoSource()
    ]

    private init() {
        self.enabled = UserDefaults.standard.loadSources() ?? Set(SourceID.allCases)
    }

    func source(for id: SourceID) -> (any MusicSource)? {
        guard enabled.contains(id) else { return nil }
        return all[id]
    }

    var activeSources: [any MusicSource] {
        SourceID.allCases.filter { enabled.contains($0) }.compactMap { all[$0] }
    }

    func toggle(_ id: SourceID) {
        if enabled.contains(id) {
            if enabled.count == 1 { return } // 至少保留一个
            enabled.remove(id)
        } else {
            enabled.insert(id)
        }
    }
}

private extension UserDefaults {
    func loadSources() -> Set<SourceID>? {
        guard let raw = stringArray(forKey: "vyrbe.sources") else { return nil }
        return Set(raw.compactMap { SourceID(rawValue: $0) })
    }
    func save(_ set: Set<SourceID>) {
        setUserDefault(set.map(\.rawValue).sorted(), forKey: "vyrbe.sources")
    }
    func setUserDefault(_ value: Any?, forKey key: String) { set(value, forKey: key) }
}
