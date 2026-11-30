//
//  FindingPolicy+IdentityNumber.swift
//  PhotoDock
//

/// マイナンバーと運転免許証の番号の判定。
extension FindingPolicy {

    /// 行の集まり（1枚の写真、または1行）に、どの身分証のラベル語があるか。
    /// 行は正規化済みのものを渡す
    func labelledIdentityDocuments(in lines: [String]) -> Set<IdentityNumberFormat.Document> {
        Set(
            rules.identityNumberFormats
                .filter { format in lines.contains(where: format.isLabelled) }
                .map(\.document)
        )
    }

    /// 行の中の身分証の番号と、その数字が行の何文字目にあるか。無ければ nil。
    ///
    /// チェック数字が通る12桁の並びを候補にする。
    /// - その身分証のラベル語が同じ写真にある → **危険**（断定してよい）。**区切り方は問わない**
    ///   （Vision が区切りの空白を落とす。`個人番号 1234 5678 9018` を `12345678 9018` と読んだ — 実測済み）
    /// - ラベル語が無い → **要注意**。ただし次の3つは拾わない
    ///   - 区切り方がその身分証の書き方と違う番号
    ///   - ハイフンで区切った番号（`1234-5678-9012` は宅配伝票の書き方）
    ///   - ほかの数字と並んでいる番号（長い通し番号の一部かもしれない）
    ///
    /// 危険が1つでもあればそれを返す。無ければ最初に見つかった要注意を返す。
    func identityNumberMatch(
        in text: String,
        labelled: Set<IdentityNumberFormat.Document>
    ) -> (severity: Severity, digitOffsets: [Int])? {
        let characters = Array(text)
        var unlabelled: [Int]?

        for groups in digitClusters(in: text) {
            for start in groups.indices {
                var digits: [Int] = []

                for end in start..<groups.count {
                    digits += groups[end].digits.compactMap(\.wholeNumberValue)
                    guard digits.count <= IdentityNumberFormat.digitCount else { break }

                    let candidate = groups[start...end]
                    let grouping = candidate.map(\.digits.count)
                    let formats = rules.identityNumberFormats.filter { $0.matches(digits) }
                    guard !formats.isEmpty else { continue }

                    let offsets = candidate.flatMap(\.offsets)

                    if formats.contains(where: { labelled.contains($0.document) }) {
                        return (.danger, offsets)
                    }
                    if unlabelled == nil,
                       formats.contains(where: { $0.groupings.contains(grouping) }),
                       candidate.count == groups.count,
                       let first = offsets.first, let last = offsets.last,
                       !characters[first...last].contains("-") {
                        unlabelled = offsets
                    }
                }
            }
        }

        return unlabelled.map { (.caution, $0) }
    }
}
