//
//  NWPathMonitorNetworkStatusService.swift
//  PhotoDock
//

import Network

struct NWPathMonitorNetworkStatusService: NetworkStatusService {

    /// いまの経路を1回だけ見て判定する。監視し続けはしない
    /// （スキャン開始時に1回判定する用途。途中で切れた分は取得の失敗として次回再挑戦される）
    func condition() async -> NetworkCondition {
        await withCheckedContinuation { continuation in
            let monitor = NWPathMonitor()

            monitor.pathUpdateHandler = { path in
                // 最初の通知で判定を終える。handler を外してから cancel しないと、
                // cancel 前にもう一度呼ばれて continuation が二度 resume されうる
                monitor.pathUpdateHandler = nil
                monitor.cancel()

                continuation.resume(returning: Self.condition(of: path))
            }

            monitor.start(queue: DispatchQueue(label: "PhotoDock.NetworkStatus"))
        }
    }

    /// 低データモードを先に見る（Wi-Fi でも低データモードにできる。ユーザーが明示的に絞っている合図）。
    /// isExpensive = モバイル回線やテザリング
    private static func condition(of path: NWPath) -> NetworkCondition {
        guard path.status == .satisfied else { return .offline }
        if path.isConstrained { return .constrained }
        return path.isExpensive ? .metered : .unmetered
    }
}
