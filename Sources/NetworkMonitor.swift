import Foundation
import Combine
import Network

/// 监听当前网络类型（Wi-Fi / 蜂窝 / 无网络）
final class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()

    @Published private(set) var statusText: String = "检测中…"
    @Published private(set) var isExpensive: Bool = false
    @Published private(set) var isConstrained: Bool = false

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.shebeixinxi.network-monitor")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            var text = "无网络连接"
            if path.status == .satisfied {
                if path.usesInterfaceType(.wifi) {
                    text = "Wi-Fi"
                } else if path.usesInterfaceType(.cellular) {
                    text = "蜂窝移动网络"
                } else if path.usesInterfaceType(.wiredEthernet) {
                    text = "有线网络"
                } else {
                    text = "其他网络"
                }
            }
            let expensive = path.isExpensive
            let constrained = path.isConstrained
            DispatchQueue.main.async {
                self?.statusText = text
                self?.isExpensive = expensive
                self?.isConstrained = constrained
            }
        }
        monitor.start(queue: queue)
    }
}
