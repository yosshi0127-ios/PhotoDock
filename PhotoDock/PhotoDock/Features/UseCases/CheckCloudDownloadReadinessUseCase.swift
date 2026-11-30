//
//  CheckCloudDownloadReadinessUseCase.swift
//  PhotoDock
//

import Dependencies

/// iCloud の写真を取り寄せる前に、いまの回線を見る。
/// 診断を始める**前に**確かめる。始めてから黙って取り寄せないまま終わると、
/// 「診断したのに未診断のまま」になり、理由が分からない。
/// 取り寄せてよいかどうかは `CloudDownloadPolicy` が決める
struct CheckCloudDownloadReadinessUseCase: Sendable {
    @Dependency(\.network) private var network

    func callAsFunction() async -> NetworkCondition {
        await network.condition()
    }
}
