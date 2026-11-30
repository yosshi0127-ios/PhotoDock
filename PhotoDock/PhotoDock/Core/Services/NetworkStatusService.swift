//
//  NetworkStatusService.swift
//  PhotoDock
//

/// いまの回線の状態を見る。実装は NWPathMonitor。
///
/// iCloud の写真を取り寄せる前に、Wi-Fi をすすめるか・取り寄せを止めるかを決める根拠。
/// PhotoKit には回線の種類で絞る指定が無いので自前で見る。
/// 判定できないときは `.offline`（通信しない側に倒す）
protocol NetworkStatusService: Sendable {
    func condition() async -> NetworkCondition
}
