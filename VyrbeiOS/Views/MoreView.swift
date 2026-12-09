import SwiftUI

struct MoreView: View {
    @EnvironmentObject var registry: SourceRegistry
    @StateObject private var vm = LibraryViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("播放源管理") {
                    ForEach(SourceID.allCases) { sid in
                        Toggle(isOn: Binding(
                            get: { registry.enabled.contains(sid) },
                            set: { _ in registry.toggle(sid) }
                        )) {
                            Label(sid.displayName, systemImage: "waveform")
                        }
                    }
                    Text("至少保留一个音源。关闭的音源不会参与搜索和推荐。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("我的") {
                    NavigationLink { FavoritesView(vm: vm) } label: {
                        Label("我喜欢的（\(vm.favorites.count)）", systemImage: "heart.fill")
                    }
                }
                Section("关于") {
                    Label("Vyrbe for iOS · 开源重建版", systemImage: "info.circle")
                    Text("本项目依据 Vyrbe Android 版的功能描述重建，并非官方发布。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("更多")
        }
    }
}

struct FavoritesView: View {
    @ObservedObject var vm: LibraryViewModel
    var body: some View {
        List {
            if vm.favorites.isEmpty {
                Text("还没有收藏的歌曲").foregroundStyle(.secondary)
            } else {
                ForEach(Array(vm.favorites), id: \.self) { id in
                    Text(id).font(.subheadline)
                }
            }
        }
        .navigationTitle("我喜欢的")
    }
}

/// 播放源设置页（供发现页跳转）
struct SourcesView: View {
    @EnvironmentObject var registry: SourceRegistry
    var body: some View {
        List {
            ForEach(SourceID.allCases) { sid in
                Toggle(isOn: Binding(
                    get: { registry.enabled.contains(sid) },
                    set: { _ in registry.toggle(sid) }
                )) { Label(sid.displayName, systemImage: "waveform") }
            }
        }
        .navigationTitle("播放源")
    }
}
