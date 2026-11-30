//
//  IdentityNumberFormat.swift
//  PhotoDock
//

/// 身分証の番号の形（区切り方・先頭の番号・チェック数字）と、その身分証を指すラベル語。
///
/// チェック数字は、でたらめな12桁でも約10個に1個が偶然通る。宅配の伝票番号や注文番号も
/// 12桁なので、番号だけで「写っています」と断定しない。同じ写真にラベル語があるときだけ
/// 断定する（カード番号を「Luhn + ブランドの番号帯」で見るのと同じ考え方）。
struct IdentityNumberFormat: Sendable, Equatable {
    /// どの身分証か。チェック数字の算式はこれで決まる
    enum Document: Sendable, Hashable {
        /// マイナンバー（個人番号）。12桁目が検査用数字（総務省令第85号 第5条）
        case individualNumber
        /// 運転免許証。11桁目がチェック数字、12桁目は再交付の回数。
        /// 算式は公表されておらず、広く知られた方式（モジュラス11・重み 5,4,3,2,7,6,5,4,3,2）を使う
        case driversLicense
    }

    let document: Document

    /// 番号の区切り方（かたまりごとの桁数）。マイナンバーはカードに4桁ずつ印刷される。
    /// **ラベル語が無いときだけ見る**（ラベル語があれば、区切り方が崩れていても番号とみなす）
    let groupings: [[Int]]

    /// 先頭2桁が取りうる値。nil なら制限しない。
    /// 免許証の先頭2桁は、最初に交付した公安委員会の番号
    let leadingCodes: Set<Int>?

    /// 同じ写真にあれば「この身分証が写っている」と言えるラベル語。空白を除いて照合する
    let labels: [String]

    /// 番号の桁数（マイナンバーも免許証も12桁）
    static let digitCount = 12

    /// 数字の並びが、この身分証の番号として成り立つか（桁数・先頭の番号・チェック数字）
    func matches(_ digits: [Int]) -> Bool {
        // 全部 0 の並びは検査用数字が偶然合う。入力欄の見本（`0000 0000 0000`）なので番号にしない
        guard digits.count == Self.digitCount, digits.contains(where: { $0 != 0 }) else { return false }

        if let leadingCodes, !leadingCodes.contains(digits[0] * 10 + digits[1]) { return false }

        return switch document {
        case .individualNumber: Self.hasValidIndividualNumberCheckDigit(digits)
        case .driversLicense: Self.hasValidDriversLicenseCheckDigit(digits)
        }
    }

    /// 行にこの身分証のラベル語があるか。OCR が語の途中に空白を入れることがあるので、空白を除いて見る
    func isLabelled(by line: String) -> Bool {
        let compact = line.filter { !$0.isWhitespace }

        return labels.contains { compact.contains($0) }
    }

    /// 先頭11桁を右から数えて n 番目の数字に、n が 1〜6 なら n+1、7〜11 なら n-5 を掛けて足す。
    /// 11で割った余りが 1 以下なら 0、それ以外は 11 から余りを引いた数が検査用数字
    private static func hasValidIndividualNumberCheckDigit(_ digits: [Int]) -> Bool {
        let body = digits.prefix(digitCount - 1).reversed()
        let sum = zip(body, 1...).reduce(0) { partial, pair in
            partial + pair.0 * (pair.1 <= 6 ? pair.1 + 1 : pair.1 - 5)
        }
        let remainder = sum % 11

        return digits[digitCount - 1] == (remainder <= 1 ? 0 : 11 - remainder)
    }

    /// 先頭10桁に重みを掛けて足し、11で割った余りを 11 から引いた数が11桁目。
    /// 余りが 1 のときは 0。余りが 0 のときは出典によって 0 と 1 に割れるので、
    /// 見逃さないよう両方を通す（公的な資料が無いため、どちらが正しいか確かめられない）
    private static func hasValidDriversLicenseCheckDigit(_ digits: [Int]) -> Bool {
        let sum = zip(digits, driversLicenseWeights).reduce(0) { $0 + $1.0 * $1.1 }
        let remainder = sum % 11
        let checkDigit = digits[driversLicenseWeights.count]

        return switch remainder {
        case 0: checkDigit == 0 || checkDigit == 1
        case 1: checkDigit == 0
        default: checkDigit == 11 - remainder
        }
    }

    private static let driversLicenseWeights = [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]
}
