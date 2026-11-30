//
//  NetworkCondition+Display.swift
//  PhotoDock
//

extension NetworkCondition {
    /// iCloud の写真を取り寄せる前の確認に出す一言。Wi-Fi なら何も出さない
    var cloudScanNote: String? {
        switch self {
        case .unmetered: nil
        case .metered: "いまは Wi-Fi に接続していません"
        case .constrained: "低データモードでは取り寄せできません"
        case .offline: "インターネットに接続していません"
        }
    }
}
