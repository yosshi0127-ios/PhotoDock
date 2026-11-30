//
//  StubNetworkStatusService.swift
//  PhotoDock
//

/// Preview 用。回線は見ず、常に「Wi-Fi にいる」ことにする
/// （Preview で iCloud の写真の診断を始めたときの表示が成立するように）
struct StubNetworkStatusService: NetworkStatusService {
    func condition() async -> NetworkCondition {
        .unmetered
    }
}
