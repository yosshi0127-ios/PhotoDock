//
//  SpyNetworkStatusService.swift
//  PhotoDockTests
//

@testable import PhotoDock

/// 呼び出しを記録する `NetworkStatusService`。
/// callCount を残すのは「ダウンロード許可がオフなら回線を見にも行かない」ことを検証するため
actor SpyNetworkStatusService: NetworkStatusService {
    private let stubbed: NetworkCondition

    private(set) var callCount = 0

    init(condition: NetworkCondition) {
        stubbed = condition
    }

    /// Wi-Fi（true）か、モバイル回線（false）か
    init(unmetered: Bool) {
        stubbed = unmetered ? .unmetered : .metered
    }

    func condition() -> NetworkCondition {
        callCount += 1
        return stubbed
    }
}
