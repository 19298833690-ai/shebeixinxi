# shebeixinxi · 设备信息

一个画面简洁的 iOS 设备信息查看工具（SwiftUI），打开即可查看 **IDFA、IDFV** 以及设备、屏幕、硬件、电池、网络与系统信息，支持单行点击复制、一键复制全部。

> 仓库里的 IPA 为 **未签名包**，下载后使用 **全能签 / 轻松签** 等工具自签安装即可。

## 功能

| 分组 | 内容 |
| --- | --- |
| 广告与追踪标识 | IDFA（广告标识符，需授权）、追踪授权状态、IDFV（供应商标识） |
| 设备 | 设备名称、设备类型、设备型号（如 iPhone 16 Pro）、型号标识（如 iPhone17,1）、芯片 |
| 屏幕 | 物理分辨率、逻辑分辨率、最高刷新率、屏幕亮度 |
| 硬件与电池 | 电池电量、电池状态、低电量模式、CPU 核心数 / 架构、物理内存、存储总容量、可用存储 |
| 网络 | 网络类型（Wi-Fi / 蜂窝 / 无网络）、Wi-Fi 地址、蜂窝网络地址 |
| 系统 | 系统版本、系统语言、国家/地区、时区、已运行时间 |

- 界面为卡片式分组布局，浅色 / 深色模式自适应
- 点击任意一行即可复制该项，右上角可刷新，顶部按钮可复制全部信息
- IDFA 说明：iOS 14+ 需用户同意追踪授权后 `ASIdentifierManager.advertisingIdentifier` 才返回真实值，未授权时显示「未授权」；被拒绝后可在系统「设置 → 隐私与安全性 → 追踪」中重新开启

## 下载安装

1. 打开仓库的 **Releases** 页面，下载最新的 `DeviceInfo-1.0.0-unsigned.ipa`
2. 用 **全能签** 打开该 IPA，选择自己的证书签名并安装
3. 首次打开后在「广告与追踪标识」卡片点击「请求 IDFA 授权」，允许后即可看到真实 IDFA

## 自动构建

推送到 `main` 分支（或在 Actions 页面手动触发 `Build Unsigned IPA`）后，GitHub Actions 会：

1. 用 `Scripts/make_icon.swift`（CoreGraphics）生成 1024×1024 应用图标
2. 用 XcodeGen 根据 `project.yml` 生成 `DeviceInfo.xcodeproj`
3. 以 `CODE_SIGNING_ALLOWED=NO` 构建 Release 版 arm64 App（不签名）
4. 打包成 `Payload/DeviceInfo.app` 结构的未签名 IPA
5. 上传构建产物（Artifact）并发布到 Releases（`latest`）

构建设备：`macos-15`，最低系统：iOS 15.0，Bundle ID：`com.shebeixinxi.deviceinfo`

## 目录结构

```
.
├── .github/workflows/build.yml   # 自动构建并发布未签名 IPA
├── project.yml                   # XcodeGen 工程描述
├── Sources/
│   ├── DeviceInfoApp.swift       # App 入口
│   ├── ContentView.swift         # 主界面（卡片、复制、授权按钮）
│   ├── InfoCollector.swift       # 设备信息采集
│   ├── NetworkMonitor.swift      # 网络类型监听
│   └── Assets.xcassets/          # AppIcon
├── Scripts/make_icon.swift       # 构建时用 CoreGraphics 生成 1024 应用图标
├── Support/Info.plist            # Info.plist
└── Design/AppIcon-1024.png       # 图标预览图（参考）
```

## 本地构建

```bash
brew install xcodegen
swift Scripts/make_icon.swift Sources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
xcodegen generate
xcodebuild -project DeviceInfo.xcodeproj -scheme DeviceInfo -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
mkdir -p Payload dist && cp -R build/Build/Products/Release-iphoneos/DeviceInfo.app Payload/
zip -qry dist/DeviceInfo-1.0.0-unsigned.ipa Payload
```
