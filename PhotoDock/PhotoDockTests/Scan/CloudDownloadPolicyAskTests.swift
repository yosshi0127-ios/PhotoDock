//
//  CloudDownloadPolicyAskTests.swift
//  PhotoDockTests
//

import Testing
@testable import PhotoDock

/// 「iCloud の写真も診断しますか」を聞く条件と、取り寄せてよい回線を固定する。
@Suite("CloudDownloadPolicy（聞く条件・回線）")
struct CloudDownloadPolicyAskTests {
    private let sut = CloudDownloadPolicy()

    @Test("Wi-Fi とモバイル回線では取り寄せてよい。低データモードと未接続では取り寄せない", arguments: [
        (NetworkCondition.unmetered, true),
        (.metered, true),
        (.constrained, false),
        (.offline, false)
    ])
    func allowsDownload(_ condition: NetworkCondition, _ expected: Bool) {
        #expect(sut.allowsDownload(on: condition) == expected)
    }

    @Test("診断の前に聞くのは、初回・iCloud に未診断がある・新しい写真がある、のどれか", arguments: [
        (Int?.none, 100, true),   // 初回。iCloud にしかない写真の枚数がまだ分からない
        (Int?.none, 0, true),
        (2, 0, true),             // iCloud に未診断がある
        (0, 5, true),             // 新しい写真が iCloud にしかないかもしれない
        (0, 0, false)             // どちらも無いと分かっている
    ])
    func shouldAsk(_ notAvailableLocally: Int?, _ newPhotoCount: Int, _ expected: Bool) {
        #expect(
            sut.shouldAskBeforeScan(notAvailableLocally: notAvailableLocally, newPhotoCount: newPhotoCount) == expected
        )
    }
}
