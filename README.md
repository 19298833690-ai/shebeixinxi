# shebeixinxi · 设备信息

画面简洁的 iOS 设备信息查看工具（Objective-C + UIKit，纯代码布局，无第三方依赖），打开即可查看 **IDFA、IDFV** 以及设备、屏幕、硬件、电池、网络与系统信息；点击任意一行复制，顶部可一键复制全部。

> 仓库产出的 IPA 为 **未签名包**，下载后使用 **全能签 / 轻松签** 等工具自签安装即可。

## 功能

| 分组 | 内容 |
| --- | --- |
| 广告与追踪标识 | IDFA（广告标识符，需授权）、追踪授权状态、IDFV（供应商标识） |
| 设备 | 设备名称、设备类型、设备型号（如 iPhone 16 Pro）、型号标识（如 iPhone17,1）、芯片 |
| 屏幕 | 物理分辨率、逻辑分辨率、最高刷新率、屏幕亮度 |
| 硬件与电池 | 电池电量、电池状态、低电量模式、CPU 核心数 / 架构、物理内存、存储总容量、可用存储 |
| 网络 | 网络类型（Wi-Fi / 蜂窝 / 无网络）、Wi-Fi 地址、蜂窝网络地址 |
| 系统 | 系统版本、系统语言、国家/地区、时区、已运行时间 |

- 卡片式分组布局，浅色 / 深色模式自适应
- 点击任意一行复制该项，右上角刷新，顶部按钮复制全部信息
- IDFA 说明：iOS 14+ 需用户同意追踪授权后 `ASIdentifierManager.advertisingIdentifier` 才返回真实值，未授权时显示「未授权」；被拒绝后可在系统「设置 → 隐私与安全性 → 追踪」中重新开启

## 下载安装

1. 打开仓库 **Releases** 页面，下载最新的 `DeviceInfo-1.0.0-unsigned.ipa`
2. 用 **全能签** 打开该 IPA，选择自己的证书签名并安装
3. 首次打开后在「广告与追踪标识」卡片点击「请求 IDFA 授权」，允许后即可看到真实 IDFA

## 自动构建（GitHub Actions）

推送到 `main` 分支（或在 Actions 页面手动触发 `Build Unsigned IPA`）后，`ubuntu-22.04` 运行器会：

1. 安装 `clang`、`lld`（`ld64.lld`）、`python3-pil`
2. 稀疏拉取 theos 修补版 `iPhoneOS16.5.sdk`
3. 运行 `scripts/build_ipa.sh`：`clang -target arm64-apple-ios15.0` 编译 → `ld64.lld` 链接 → 组装 `Payload/DeviceInfo.app`（不签名）
4. 校验并打包 `dist/DeviceInfo-1.0.0-unsigned.ipa`
5. 上传 Artifact，并发布到 Releases（`latest`）

最低系统：iOS 15.0，架构：arm64，Bundle ID：`com.shebeixinxi.deviceinfo`

## 目录结构

```
.
├── .github/workflows/build.yml     # 自动构建并发布未签名 IPA
├── scripts/build_ipa.sh            # 交叉编译 + 打包脚本
├── src/
│   ├── main.m                      # 入口
│   ├── AppDelegate.h/.m            # UIWindow
│   ├── DeviceInfoViewController.h/.m  # 主界面（卡片、复制、授权按钮）
│   └── DeviceInfoCollector.h/.m    # 设备信息采集 + 机型映射
├── Support/Info.plist              # Info.plist
└── Design/AppIcon-1024.png         # 应用图标源图（构建时生成各尺寸图标）
```

## 本地构建

```bash
sudo apt-get install -y clang lld python3-pil
git clone --depth 1 --filter=blob:none --sparse https://github.com/theos/sdks.git /tmp/sdks
(cd /tmp/sdks && git sparse-checkout set iPhoneOS16.5.sdk)
SDK=/tmp/sdks/iPhoneOS16.5.sdk bash scripts/build_ipa.sh
# 产物: dist/DeviceInfo-1.0.0-unsigned.ipa
```
