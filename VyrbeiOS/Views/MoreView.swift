import SwiftUI

struct MoreView: View {
    @EnvironmentObject var registry: SourceRegistry
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var library: LibraryViewModel
    @StateObject private var vm = LibraryViewModel()

    var body: some View {
        NavigationStack {
            List {
                // 用户卡片
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            LinearGradient(colors: settings.theme.gradientColors,
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                            Image(systemName: "person.fill").font(.title).foregroundColor(.white)
                        }
                        .frame(width: 56, height: 56).clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text("登录 / 注册").font(.headline)
                            Text("登录后可以同步歌单与听歌记录").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // 音乐库
                Section("音乐库") {
                    NavigationLink { FavoritesView(vm: vm) } label: {
                        Label("我喜欢的音乐", systemImage: "heart.fill").tint(.pink)
                    }
                    NavigationLink { SourcesView() } label: {
                        Label("播放源管理", systemImage: "slider.horizontal.3").tint(settings.theme.primary)
                    }
                    Label("本地音乐", systemImage: "folder.fill").tint(.blue)
                    Label("最近播放", systemImage: "clock.fill").tint(.orange)
                    Label("听歌识曲", systemImage: "waveform.path.ecg").tint(.green)
                }

                // 主题
                Section("外观") {
                    ThemePicker()
                    Stepper {
                        HStack { Label("字号", systemImage: "textformat.size"); Spacer(); Text(fontSizeName) }
                    } onIncrement: { if settings.fontSize < 3 { settings.fontSize += 1 } }
                    onDecrement: { if settings.fontSize > 0 { settings.fontSize -= 1 } }
                    Toggle(isOn: $settings.blurCover) {
                        Label("模糊封面", systemImage: "circle.lefthalf.filled")
                    }
                }

                // 工具
                Section("工具") {
                    Label("听歌统计", systemImage: "chart.bar.xaxis").tint(.purple)
                    Label("备份与恢复", systemImage: "externaldrive.fill").tint(.teal)
                    Label("定时关闭", systemImage: "moon.fill").tint(.indigo)
                    Label("歌单口令", systemImage: "key.fill").tint(.brown)
                }

                // 关于
                Section("关于 today") {
                    NavigationLink { AboutView() } label: {
                        Label("关于与鸣谢", systemImage: "info.circle")
                    }
                    Label("用户协议", systemImage: "doc.text")
                    Label("隐私政策", systemImage: "hand.raised.fill")
                    Label("意见反馈", systemImage: "envelope.fill")
                    HStack {
                        Label("版本", systemImage: "number")
                        Spacer()
                        Text("1.0 (iOS 重建版)").foregroundStyle(.secondary).font(.caption)
                    }
                }
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var fontSizeName: String {
        ["小", "标准", "大", "特大"][settings.fontSize]
    }
}

// 主题色选择器
private struct ThemePicker: View {
    @EnvironmentObject var settings: AppSettings
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("主题色", systemImage: "paintpalette.fill")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                ForEach(AppTheme.allCases) { t in
                    Button { settings.theme = t } label: {
                        ZStack {
                            Circle().fill(LinearGradient(colors: t.gradientColors,
                                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                            if settings.theme == t {
                                Image(systemName: "checkmark").font(.caption.bold()).foregroundColor(.white)
                            }
                        }
                        .frame(width: 30, height: 30)
                        .overlay(Circle().stroke(settings.theme == t ? Color.primary : Color.clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

struct FavoritesView: View {
    @ObservedObject var vm: LibraryViewModel
    var body: some View {
        List {
            if vm.favorites.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "heart").font(.system(size: 44)).foregroundStyle(.pink)
                    Text("听到喜欢的歌，点一下红心").foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 40)
            } else {
                ForEach(Array(vm.favorites), id: \.self) { id in
                    Text(id).font(.subheadline)
                }
            }
        }
        .navigationTitle("我喜欢的音乐")
    }
}

/// 播放源设置页
struct SourcesView: View {
    @EnvironmentObject var registry: SourceRegistry
    @EnvironmentObject var settings: AppSettings
    var body: some View {
        List {
            Section {
                ForEach(SourceID.allCases) { sid in
                    Toggle(isOn: Binding(
                        get: { registry.enabled.contains(sid) },
                        set: { _ in registry.toggle(sid) }
                    )) {
                        HStack(spacing: 10) {
                            Image(systemName: "waveform").foregroundStyle(settings.theme.primary)
                            Text(sid.displayName)
                        }
                    }
                }
            } header: {
                Text("已启用 \(registry.enabled.count) 个播放源")
            } footer: {
                Text("播放源本身不提供音乐，添加并启用后才能搜索和播放。至少保留一个。")
            }
            Section("音源说明") {
                Label("洛雪音源 / 自定义音源需在原版导入", systemImage: "info.circle")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("播放源")
    }
}

// 关于页
private struct AboutView: View {
    @EnvironmentObject var settings: AppSettings
    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                LinearGradient(colors: settings.theme.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: "music.note").font(.system(size: 60)).foregroundColor(.white)
            }
            .frame(width: 100, height: 100).cornerRadius(24).shadow(radius: 8)
            Text("today").font(.largeTitle.bold())
            Text("听见喜欢的每一首").font(.subheadline).foregroundStyle(.secondary)
            Text("本项目依据 Vyrbe（Melo）Android 版重建，为第三方开源重构版本，非官方发布。")
                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
        }
        .padding(.top, 40)
        .navigationTitle("关于")
    }
}
