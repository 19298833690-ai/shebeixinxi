import SwiftUI
import UIKit
import Combine
import AppTrackingTransparency

// MARK: - 配色

extension Color {
    static let appBackground = Color(UIColor.systemGroupedBackground)
    static let cardBackground = Color(UIColor.secondarySystemGroupedBackground)
    static let appBlue = Color(red: 0.17, green: 0.40, blue: 0.96)
    static let appCyan = Color(red: 0.22, green: 0.72, blue: 0.98)
}

// MARK: - 主界面

struct ContentView: View {
    @StateObject private var network = NetworkMonitor.shared
    @Environment(\.scenePhase) private var scenePhase

    @State private var refreshToken = 0
    @State private var trackingStatus: ATTrackingManager.AuthorizationStatus = ATTrackingManager.trackingAuthorizationStatus
    @State private var toast: String?
    @State private var toastTask: DispatchWorkItem?

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerCard

                    ForEach(sections) { section in
                        if section.showsTrackingFooter {
                            SectionCard(section: section, onCopy: { item in copy(item.value) }) {
                                trackingFooter
                            }
                        } else {
                            SectionCard(section: section, onCopy: { item in copy(item.value) })
                        }
                    }

                    footer
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 48)
            }

            if let toast = toast {
                ToastView(text: toast)
                    .padding(.bottom, 28)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in
            refreshToken += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in
            refreshToken += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScreen.brightnessDidChangeNotification)) { _ in
            refreshToken += 1
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                trackingStatus = ATTrackingManager.trackingAuthorizationStatus
                refreshToken += 1
            }
        }
    }

    // MARK: 顶部卡片

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(systemName: DeviceInfo.deviceType == "iPad" ? "ipad" : "iphone")
                    .font(.system(size: 30, weight: .light))
                    .foregroundColor(.white)
                    .frame(width: 58, height: 58)
                    .background(Color.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(DeviceInfo.marketingName)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(subtitleText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Spacer(minLength: 0)

                Button(action: refresh) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.18))
                        .clipShape(Circle())
                }
                .accessibilityLabel("刷新")
            }

            Button(action: copyAll) {
                HStack(spacing: 6) {
                    Image(systemName: "doc.on.doc")
                    Text("复制全部设备信息")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.appBlue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color.appBlue, Color.appCyan],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.appBlue.opacity(0.28), radius: 14, x: 0, y: 8)
    }

    private var subtitleText: String {
        let system = "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
        let chip = DeviceInfo.chipName
        return chip.isEmpty ? system : "\(system) · \(chip)"
    }

    private var footer: some View {
        Text("未签名 IPA · 使用全能签等工具自签后安装")
            .font(.system(size: 12))
            .foregroundColor(.secondary)
            .padding(.top, 4)
    }

    // MARK: 追踪授权按钮

    @ViewBuilder
    private var trackingFooter: some View {
        VStack(spacing: 0) {
            Divider()
            switch trackingStatus {
            case .notDetermined:
                Button(action: requestTracking) {
                    HStack(spacing: 6) {
                        Image(systemName: "hand.tap.fill")
                        Text("请求 IDFA 授权")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.appBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(14)
            case .denied, .restricted:
                Button(action: openSettings) {
                    HStack(spacing: 6) {
                        Image(systemName: "gear")
                        Text("前往系统设置开启追踪权限")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.appBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.appBlue.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(14)
            case .authorized:
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    Text("已授权，IDFA 为真实广告标识")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            @unknown default:
                EmptyView()
            }
        }
    }

    // MARK: 数据

    private var sections: [InfoSection] {
        _ = refreshToken

        var result: [InfoSection] = []

        // 广告与追踪标识
        result.append(InfoSection(
            title: "广告与追踪标识",
            icon: "megaphone.fill",
            tint: .orange,
            items: [
                InfoItem(title: "IDFA · 广告标识符",
                         value: trackingStatus == .authorized ? DeviceInfo.idfa : "未授权",
                         mono: true,
                         copyable: trackingStatus == .authorized),
                InfoItem(title: "追踪授权状态", value: DeviceInfo.trackingStatusText, copyable: false),
                InfoItem(title: "IDFV · 供应商标识", value: DeviceInfo.idfv, mono: true, copyable: true)
            ],
            showsTrackingFooter: true
        ))

        // 设备
        var deviceItems: [InfoItem] = [
            InfoItem(title: "设备名称", value: UIDevice.current.name),
            InfoItem(title: "设备类型", value: DeviceInfo.deviceType, copyable: false),
            InfoItem(title: "设备型号", value: DeviceInfo.marketingName, copyable: false),
            InfoItem(title: "型号标识", value: DeviceInfo.modelIdentifier)
        ]
        if !DeviceInfo.chipName.isEmpty {
            deviceItems.append(InfoItem(title: "芯片", value: DeviceInfo.chipName, copyable: false))
        }
        result.append(InfoSection(title: "设备", icon: "iphone", tint: .blue, items: deviceItems))

        // 屏幕
        result.append(InfoSection(
            title: "屏幕",
            icon: "display",
            tint: .purple,
            items: [
                InfoItem(title: "物理分辨率", value: DeviceInfo.screenResolution, copyable: false),
                InfoItem(title: "逻辑分辨率", value: DeviceInfo.screenLogical, copyable: false),
                InfoItem(title: "最高刷新率", value: DeviceInfo.screenRefreshRate, copyable: false),
                InfoItem(title: "屏幕亮度", value: DeviceInfo.screenBrightness, copyable: false)
            ]
        ))

        // 硬件与电池
        let storage = DeviceInfo.storage
        let lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled ? "已开启" : "未开启"
        result.append(InfoSection(
            title: "硬件与电池",
            icon: "cpu",
            tint: .green,
            items: [
                InfoItem(title: "电池电量", value: DeviceInfo.batteryLevel, copyable: false),
                InfoItem(title: "电池状态", value: DeviceInfo.batteryState, copyable: false),
                InfoItem(title: "低电量模式", value: lowPowerMode, copyable: false),
                InfoItem(title: "CPU 核心数", value: DeviceInfo.cpuCount, copyable: false),
                InfoItem(title: "CPU 架构", value: DeviceInfo.cpuArchitecture, copyable: false),
                InfoItem(title: "物理内存", value: DeviceInfo.memory, copyable: false),
                InfoItem(title: "存储总容量", value: storage.total, copyable: false),
                InfoItem(title: "可用存储", value: storage.free, copyable: false)
            ]
        ))

        // 网络
        let networkText = network.statusText + (network.isConstrained ? "（低数据模式）" : "")
        result.append(InfoSection(
            title: "网络",
            icon: "wifi",
            tint: .cyan,
            items: [
                InfoItem(title: "网络类型", value: networkText, copyable: false),
                InfoItem(title: "Wi-Fi 地址", value: DeviceInfo.wifiIP, mono: true),
                InfoItem(title: "蜂窝网络地址", value: DeviceInfo.cellularIP, mono: true)
            ]
        ))

        // 系统
        result.append(InfoSection(
            title: "系统",
            icon: "gearshape.fill",
            tint: .gray,
            items: [
                InfoItem(title: "系统版本", value: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"),
                InfoItem(title: "系统语言", value: DeviceInfo.preferredLanguage),
                InfoItem(title: "国家/地区", value: DeviceInfo.regionCode, copyable: false),
                InfoItem(title: "时区", value: DeviceInfo.timeZoneText),
                InfoItem(title: "已运行时间", value: DeviceInfo.uptime, copyable: false)
            ]
        ))

        return result
    }

    // MARK: 操作

    private func copy(_ value: String) {
        UIPasteboard.general.string = value
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showToast("已复制")
    }

    private func copyAll() {
        let text = sections.map { section -> String in
            var lines = ["【\(section.title)】"]
            lines += section.items.map { "\($0.title)：\($0.value)" }
            return lines.joined(separator: "\n")
        }.joined(separator: "\n\n")
        UIPasteboard.general.string = text
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showToast("已复制全部信息")
    }

    private func refresh() {
        refreshToken += 1
        trackingStatus = ATTrackingManager.trackingAuthorizationStatus
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showToast("已刷新")
    }

    private func requestTracking() {
        ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.async {
                trackingStatus = status
                refreshToken += 1
                showToast(status == .authorized ? "已获取 IDFA" : "未获得授权")
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func showToast(_ text: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            toast = text
        }
        let task = DispatchWorkItem {
            withAnimation(.easeOut(duration: 0.25)) {
                toast = nil
            }
        }
        toastTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6, execute: task)
    }
}

// MARK: - 信息卡片

struct SectionCard<Footer: View>: View {
    let section: InfoSection
    let onCopy: (InfoItem) -> Void
    let footerContent: Footer

    init(section: InfoSection, onCopy: @escaping (InfoItem) -> Void, @ViewBuilder footer: () -> Footer) {
        self.section = section
        self.onCopy = onCopy
        self.footerContent = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: section.icon)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(section.tint)
                    .frame(width: 24, height: 24)
                    .background(section.tint.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                Text(section.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)

            VStack(spacing: 0) {
                ForEach(Array(section.items.enumerated()), id: \.element.id) { index, item in
                    InfoRow(item: item) {
                        onCopy(item)
                    }
                    if index < section.items.count - 1 {
                        Divider().padding(.leading, 16)
                    }
                }
            }

            footerContent
        }
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

extension SectionCard where Footer == EmptyView {
    init(section: InfoSection, onCopy: @escaping (InfoItem) -> Void) {
        self.init(section: section, onCopy: onCopy) { EmptyView() }
    }
}

// MARK: - 单行信息

struct InfoRow: View {
    let item: InfoItem
    let onTap: () -> Void

    var body: some View {
        if item.mono {
            monoRow
        } else {
            standardRow
        }
    }

    private var monoRow: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(item.title)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                Spacer()
                if item.copyable {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.accentColor)
                }
            }
            Text(item.value)
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundColor(item.copyable ? Color.primary : Color.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            if item.copyable { onTap() }
        }
    }

    private var standardRow: some View {
        HStack(spacing: 10) {
            Text(item.title)
                .font(.system(size: 15))
                .foregroundColor(.primary)
                .fixedSize(horizontal: true, vertical: false)
            Spacer(minLength: 8)
            Text(item.value)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
            if item.copyable {
                Image(systemName: "doc.on.doc")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.accentColor)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
        .onTapGesture {
            if item.copyable { onTap() }
        }
    }
}

// MARK: - 轻提示

struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.82))
            .clipShape(Capsule())
    }
}
