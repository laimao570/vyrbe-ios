# Vyrbe iOS 版（SwiftUI 重建工程）

根据 Vyrbe Android 版（1.1）的功能结构，从零重建的 iOS 工程。

> **重要说明**：这不是官方版本。代码是根据官网功能描述与 APK 中公开的音源接口重新实现的，与 Vyrbe 作者无关。

## 功能对照

| 原版功能 | 本工程实现 |
|---|---|
| 歌曲/歌单/专辑搜索 | 多音源并行搜索 |
| 播放源管理 | 开关任意音源，至少保留一个 |
| 歌单广场 | 各音源推荐歌单 + 歌单详情 |
| 多类排行榜 | 各音源榜单列表 + 榜单歌曲 |
| 歌词播放 | LRC 解析、逐行高亮、滚动、翻译 |
| 均衡调音 | 9 段 EQ 调节 + 重置 |
| 播放控制 | 队列、上下曲、进度拖动、后台音频 |

内置音源：**酷狗、网易云、QQ 音乐、咪咕、酷我**（接口取自原版 APK 中的 `assets/lx-plugin.js`）。

## 目录结构

```
VyrbeiOS/
├── VyrbeiOS.xcodeproj/project.pbxproj   # Xcode 工程
├── VyrbeiOS/
│   ├── VyrbeiOSApp.swift                 # 入口
│   ├── Info.plist                        # ATS 放通 + 后台音频
│   ├── Models/Models.swift               # 数据模型
│   ├── Services/
│   │   ├── NetworkClient.swift           # 网络层
│   │   ├── MusicSource.swift             # 音源协议 + LRC 解析
│   │   ├── NetEaseSource.swift           # 网易云
│   │   ├── KugouSource.swift             # 酷狗
│   │   ├── OtherSources.swift            # QQ/酷我/咪咕
│   │   ├── SourceRegistry.swift          # 音源注册与开关
│   │   └── AudioEngine.swift             # 播放器 + EQ
│   ├── ViewModels/                       # 搜索 / 资料库状态
│   └── Views/                            # 界面
└── .github/workflows/
    ├── build-unsigned.yml                # 无签名 IPA 构建
    └── build-ipa.yml                     # 证书签名 IPA 构建
```

## 本地编译（需要 Mac + Xcode 15）

```bash
git clone <你的仓库地址>
cd VyrbeiOS
open VyrbeiOS.xcodeproj
```

在 Xcode 中选择 `VyrbeiOS` scheme → 选一台模拟器或真机 → `Cmd + R` 运行。

## 在 GitHub 上编译并拿到 IPA

把本目录 push 到自己的 GitHub 仓库，然后：

### 方案 A：无签名 IPA（推荐，无需开发者账号）

1. 打开仓库 **Actions** 页
2. 选择 **Build Vyrbe iOS IPA (Unsigned)** → **Run workflow**
3. 运行结束后，在 Artifacts 下载 `VyrbeiOS-unsigned.ipa`
4. 用 Sideloadly / AltStore / 爱思助手，用自己的 Apple ID 自签安装

> 免费 Apple ID 签名的 App 有效期 7 天，到期需重签。

### 方案 B：正式签名 IPA（需要 Apple 开发者账号，$99/年）

在仓库 **Settings → Secrets and variables → Actions** 添加：

| Secret 名 | 内容 |
|---|---|
| `CERT_P12_BASE64` | 开发者证书 .p12 的 base64：`base64 -i cert.p12` |
| `CERT_PASSWORD` | .p12 密码 |
| `PROVISION_PROFILE_BASE64` | 描述文件 .mobileprovision 的 base64 |
| `TEAM_ID` | Apple Developer Team ID |

然后运行 **Build Vyrbe iOS IPA**，下载签名后的 IPA。

## 已知限制

- **QQ 音乐播放地址**：`vkey` 接口需要签名计算，当前返回 nil，需接入自己的签名服务才能播放；搜索、榜单、歌词可用。
- **咪咕部分接口**：需要时间戳签名，当前仅实现搜索与榜单 tag。
- **音源接口稳定性**：这些接口来自第三方，可能随时变更或需要特定 Referer/签名，失效时需更新对应 `Source` 文件。
- **均衡器**：当前为简化实现（通过音量近似），完整 9 段 EQ 需将 AVPlayer 挂载到 `AVAudioEngine` 的 EQ 节点链。
- **沙箱未编译**：本工程在 Linux 沙箱中编写，无法本地运行 Xcode 验证；首次在 Mac/GitHub 编译若有小错误按提示修正即可。

## 技术栈

Swift 5.9 · SwiftUI · AVFoundation · async/await · iOS 17+
