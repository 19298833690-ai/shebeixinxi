import SwiftUI
import UIKit
import AdSupport
import AppTrackingTransparency
import Darwin

struct InfoItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    var mono: Bool = false
    var copyable: Bool = true
}

struct InfoSection: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let tint: Color
    let items: [InfoItem]
    var showsTrackingFooter: Bool = false
}

/// 设备信息采集
enum DeviceInfo {

    // MARK: - 机型映射（型号标识 -> 市场名称 / 芯片）

    static let models: [String: (name: String, chip: String)] = [
        // iPhone
        "iPhone11,2": (name: "iPhone XS", chip: "A12 Bionic"),
        "iPhone11,4": (name: "iPhone XS Max", chip: "A12 Bionic"),
        "iPhone11,6": (name: "iPhone XS Max", chip: "A12 Bionic"),
        "iPhone11,8": (name: "iPhone XR", chip: "A12 Bionic"),
        "iPhone12,1": (name: "iPhone 11", chip: "A13 Bionic"),
        "iPhone12,3": (name: "iPhone 11 Pro", chip: "A13 Bionic"),
        "iPhone12,5": (name: "iPhone 11 Pro Max", chip: "A13 Bionic"),
        "iPhone12,8": (name: "iPhone SE (第二代)", chip: "A13 Bionic"),
        "iPhone13,1": (name: "iPhone 12 mini", chip: "A14 Bionic"),
        "iPhone13,2": (name: "iPhone 12", chip: "A14 Bionic"),
        "iPhone13,3": (name: "iPhone 12 Pro", chip: "A14 Bionic"),
        "iPhone13,4": (name: "iPhone 12 Pro Max", chip: "A14 Bionic"),
        "iPhone14,2": (name: "iPhone 13 Pro", chip: "A15 Bionic"),
        "iPhone14,3": (name: "iPhone 13 Pro Max", chip: "A15 Bionic"),
        "iPhone14,4": (name: "iPhone 13 mini", chip: "A15 Bionic"),
        "iPhone14,5": (name: "iPhone 13", chip: "A15 Bionic"),
        "iPhone14,6": (name: "iPhone SE (第三代)", chip: "A15 Bionic"),
        "iPhone14,7": (name: "iPhone 14", chip: "A15 Bionic"),
        "iPhone14,8": (name: "iPhone 14 Plus", chip: "A15 Bionic"),
        "iPhone15,2": (name: "iPhone 14 Pro", chip: "A16 Bionic"),
        "iPhone15,3": (name: "iPhone 14 Pro Max", chip: "A16 Bionic"),
        "iPhone15,4": (name: "iPhone 15", chip: "A16 Bionic"),
        "iPhone15,5": (name: "iPhone 15 Plus", chip: "A16 Bionic"),
        "iPhone16,1": (name: "iPhone 15 Pro", chip: "A17 Pro"),
        "iPhone16,2": (name: "iPhone 15 Pro Max", chip: "A17 Pro"),
        "iPhone17,1": (name: "iPhone 16 Pro", chip: "A18 Pro"),
        "iPhone17,2": (name: "iPhone 16 Pro Max", chip: "A18 Pro"),
        "iPhone17,3": (name: "iPhone 16", chip: "A18"),
        "iPhone17,4": (name: "iPhone 16 Plus", chip: "A18"),
        "iPhone17,5": (name: "iPhone 16e", chip: "A18"),
        "iPhone18,1": (name: "iPhone 17 Pro", chip: "A19 Pro"),
        "iPhone18,2": (name: "iPhone 17 Pro Max", chip: "A19 Pro"),
        "iPhone18,3": (name: "iPhone 17", chip: "A19"),
        "iPhone18,4": (name: "iPhone Air", chip: "A19 Pro"),
        // iPad
        "iPad13,4": (name: "iPad Pro 11 英寸 (M1)", chip: "M1"),
        "iPad13,5": (name: "iPad Pro 11 英寸 (M1)", chip: "M1"),
        "iPad13,6": (name: "iPad Pro 11 英寸 (M1)", chip: "M1"),
        "iPad13,7": (name: "iPad Pro 11 英寸 (M1)", chip: "M1"),
        "iPad13,8": (name: "iPad Pro 12.9 英寸 (M1)", chip: "M1"),
        "iPad13,9": (name: "iPad Pro 12.9 英寸 (M1)", chip: "M1"),
        "iPad13,10": (name: "iPad Pro 12.9 英寸 (M1)", chip: "M1"),
        "iPad13,11": (name: "iPad Pro 12.9 英寸 (M1)", chip: "M1"),
        "iPad13,18": (name: "iPad (第 10 代)", chip: "A14"),
        "iPad13,19": (name: "iPad (第 10 代)", chip: "A14"),
        "iPad14,1": (name: "iPad mini (第 6 代)", chip: "A15"),
        "iPad14,2": (name: "iPad mini (第 6 代)", chip: "A15"),
        "iPad14,3": (name: "iPad Pro 11 英寸 (M2)", chip: "M2"),
        "iPad14,4": (name: "iPad Pro 11 英寸 (M2)", chip: "M2"),
        "iPad14,5": (name: "iPad Pro 12.9 英寸 (M2)", chip: "M2"),
        "iPad14,6": (name: "iPad Pro 12.9 英寸 (M2)", chip: "M2"),
        "iPad14,8": (name: "iPad Air 11 英寸 (M2)", chip: "M2"),
        "iPad14,9": (name: "iPad Air 11 英寸 (M2)", chip: "M2"),
        "iPad14,10": (name: "iPad Air 13 英寸 (M2)", chip: "M2"),
        "iPad14,11": (name: "iPad Air 13 英寸 (M2)", chip: "M2"),
        "iPad15,3": (name: "iPad Air 11 英寸 (M3)", chip: "M3"),
        "iPad15,4": (name: "iPad Air 11 英寸 (M3)", chip: "M3"),
        "iPad15,5": (name: "iPad Air 13 英寸 (M3)", chip: "M3"),
        "iPad15,6": (name: "iPad Air 13 英寸 (M3)", chip: "M3"),
        "iPad15,7": (name: "iPad (A16)", chip: "A16"),
        "iPad15,8": (name: "iPad (A16)", chip: "A16"),
        "iPad16,1": (name: "iPad mini (A17 Pro)", chip: "A17 Pro"),
        "iPad16,2": (name: "iPad mini (A17 Pro)", chip: "A17 Pro"),
        "iPad16,3": (name: "iPad Pro 11 英寸 (M4)", chip: "M4"),
        "iPad16,4": (name: "iPad Pro 11 英寸 (M4)", chip: "M4"),
        "iPad16,5": (name: "iPad Pro 13 英寸 (M4)", chip: "M4"),
        "iPad16,6": (name: "iPad Pro 13 英寸 (M4)", chip: "M4")
    ]

    static var modelIdentifier: String {
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of: &info.machine) { raw in
            guard let base = raw.baseAddress else { return "" }
            return String(cString: base.assumingMemoryBound(to: CChar.self))
        }
    }

    static var marketingName: String {
        models[modelIdentifier]?.name ?? modelIdentifier
    }

    static var chipName: String {
        models[modelIdentifier]?.chip ?? ""
    }

    // MARK: - 标识符

    static var idfv: String {
        UIDevice.current.identifierForVendor?.uuidString ?? "未知"
    }

    static var idfa: String {
        ASIdentifierManager.shared().advertisingIdentifier.uuidString
    }

    static var trackingStatusText: String {
        switch ATTrackingManager.trackingAuthorizationStatus {
        case .authorized: return "已授权"
        case .denied: return "已拒绝"
        case .restricted: return "受限制"
        case .notDetermined: return "未请求"
        @unknown default: return "未知"
        }
    }

    // MARK: - 屏幕

    static var screenResolution: String {
        let bounds = UIScreen.main.nativeBounds
        return "\(Int(bounds.width)) × \(Int(bounds.height)) px"
    }

    static var screenLogical: String {
        let bounds = UIScreen.main.bounds
        let scale = Int(UIScreen.main.scale)
        return "\(Int(bounds.width)) × \(Int(bounds.height)) pt (@\(scale)x)"
    }

    static var screenRefreshRate: String {
        "\(UIScreen.main.maximumFramesPerSecond) Hz"
    }

    static var screenBrightness: String {
        String(format: "%.0f%%", UIScreen.main.brightness * 100)
    }

    // MARK: - 电池与硬件

    static var batteryLevel: String {
        let level = UIDevice.current.batteryLevel
        return level < 0 ? "未知" : String(format: "%.0f%%", level * 100)
    }

    static var batteryState: String {
        switch UIDevice.current.batteryState {
        case .charging: return "充电中"
        case .full: return "已充满"
        case .unplugged: return "使用电池"
        case .unknown: return "未知"
        @unknown default: return "未知"
        }
    }

    static var cpuCount: String {
        "\(ProcessInfo.processInfo.processorCount) 核"
    }

    static var cpuArchitecture: String {
        #if arch(arm64)
        return "arm64"
        #else
        return "x86_64"
        #endif
    }

    static var memory: String {
        bytes(Int64(ProcessInfo.processInfo.physicalMemory))
    }

    static var storage: (total: String, free: String) {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        let values = try? url.resourceValues(forKeys: keys)
        let total = Int64(values?.volumeTotalCapacity ?? 0)
        let free = values?.volumeAvailableCapacityForImportantUsage ?? 0
        return (bytes(total), bytes(free))
    }

    static func bytes(_ count: Int64) -> String {
        guard count > 0 else { return "未知" }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .decimal
        formatter.isAdaptive = true
        return formatter.string(fromByteCount: count)
    }

    // MARK: - 网络

    static func ipv4Address(interface target: String) -> String? {
        var results: [String: String] = [:]
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var cursor: UnsafeMutablePointer<ifaddrs>? = first
        while let pointer = cursor {
            let interfacePtr = pointer.pointee
            if let addr = interfacePtr.ifa_addr, addr.pointee.sa_family == UInt8(AF_INET) {
                let name = String(cString: interfacePtr.ifa_name)
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(addr, socklen_t(addr.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 {
                    results[name] = String(cString: host)
                }
            }
            cursor = interfacePtr.ifa_next
        }
        return results[target]
    }

    static var wifiIP: String {
        ipv4Address(interface: "en0") ?? "未连接"
    }

    static var cellularIP: String {
        ipv4Address(interface: "pdp_ip0") ?? "未连接"
    }

    // MARK: - 系统环境

    static var preferredLanguage: String {
        Locale.preferredLanguages.first ?? "未知"
    }

    static var regionCode: String {
        (Locale.current as NSLocale).object(forKey: .countryCode) as? String ?? "未知"
    }

    static var timeZoneText: String {
        let tz = TimeZone.current
        let seconds = tz.secondsFromGMT()
        let hours = seconds / 3600
        let minutes = abs(seconds / 60) % 60
        let offset = String(format: "GMT%@%02d:%02d", hours >= 0 ? "+" : "-", abs(hours), minutes)
        return "\(tz.identifier)（\(offset)）"
    }

    static var uptime: String {
        let total = Int(ProcessInfo.processInfo.systemUptime)
        let days = total / 86400
        let hours = (total % 86400) / 3600
        let minutes = (total % 3600) / 60
        if days > 0 { return "\(days) 天 \(hours) 小时 \(minutes) 分钟" }
        if hours > 0 { return "\(hours) 小时 \(minutes) 分钟" }
        return "\(minutes) 分钟"
    }

    static var deviceType: String {
        switch UIDevice.current.userInterfaceIdiom {
        case .phone: return "iPhone"
        case .pad: return "iPad"
        case .mac: return "Mac"
        case .tv: return "Apple TV"
        case .carPlay: return "CarPlay"
        case .unspecified: return "未知"
        @unknown default: return "未知"
        }
    }
}
