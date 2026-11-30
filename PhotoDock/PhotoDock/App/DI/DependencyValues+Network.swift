//
//  DependencyValues+Network.swift
//  PhotoDock
//

import Dependencies

// いまの回線の状態（Wi-Fi・モバイル回線・低データモード・未接続）。iCloud の写真を取り寄せて
// 診断する前に見る。preview は常に Wi-Fi 扱い（取り寄せる診断を始めたときの表示が成立する）。
private enum NetworkStatusServiceKey: DependencyKey {
    static let liveValue: any NetworkStatusService = NWPathMonitorNetworkStatusService()
    static let previewValue: any NetworkStatusService = StubNetworkStatusService()
    static let testValue: any NetworkStatusService = UnimplementedNetworkStatusService()
}

extension DependencyValues {
    var network: any NetworkStatusService {
        get { self[NetworkStatusServiceKey.self] }
        set { self[NetworkStatusServiceKey.self] = newValue }
    }
}
