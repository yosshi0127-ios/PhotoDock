//
//  IdentityNumberFormatTests.swift
//  PhotoDockTests
//

import Testing
@testable import PhotoDock

/// マイナンバーと運転免許証の番号の形（先頭の番号・チェック数字・ラベル語）を固定する。
@Suite("IdentityNumberFormat")
struct IdentityNumberFormatTests {
    private let individualNumber = FindingRules.standard.identityNumberFormats[0]
    private let driversLicense = FindingRules.standard.identityNumberFormats[1]

    private func digits(_ text: String) -> [Int] {
        text.compactMap(\.wholeNumberValue)
    }

    @Test("表の並びは マイナンバー → 運転免許証")
    func order() {
        #expect(individualNumber.document == .individualNumber)
        #expect(driversLicense.document == .driversLicense)
    }

    @Test("マイナンバーの検査用数字（総務省令の算式）", arguments: [
        ("123456789018", true),    // 先頭11桁の重み付きの和は 212。11で割った余りは 3、11 - 3 = 8
        ("987654321093", true),
        ("123456789012", false),
        ("000000000000", false),   // 算式は通るが、見本の並びなので番号にしない
        ("12345678901", false)     // 11桁
    ])
    func individualNumberCheckDigit(_ number: String, _ expected: Bool) {
        #expect(individualNumber.matches(digits(number)) == expected)
    }

    @Test("運転免許証のチェック数字（11桁目）と公安委員会の番号", arguments: [
        ("309912345660", true),    // 東京（30）。和 137 を11で割った余りは 5、11 - 5 = 6
        ("309912345661", true),    // 12桁目（再交付の回数）は見ない
        ("309912345670", false),
        ("319912345620", false)    // チェック数字は合うが、31 は公安委員会の番号に無い
    ])
    func driversLicenseCheckDigit(_ number: String, _ expected: Bool) {
        #expect(driversLicense.matches(digits(number)) == expected)
    }

    @Test("免許証で余りが 0 のときは 0 と 1 の両方を通し、余りが 1 のときは 0 だけ", arguments: [
        ("309910000500", true),    // 余り 0
        ("309910000510", true),    // 余り 0
        ("309910000520", false),
        ("309910000000", true),    // 余り 1
        ("309910000010", false)
    ])
    func driversLicenseRemainderEdges(_ number: String, _ expected: Bool) {
        #expect(driversLicense.matches(digits(number)) == expected)
    }

    @Test("ラベル語は空白を除いて照合する")
    func labels() {
        #expect(individualNumber.isLabelled(by: "個人 番号"))
        #expect(individualNumber.isLabelled(by: "マイナンバーカード"))
        #expect(driversLicense.isLabelled(by: "東京都公安委員会"))
        #expect(!driversLicense.isLabelled(by: "個人番号"))
    }
}
