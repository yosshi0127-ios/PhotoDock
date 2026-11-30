//
//  CloudScanConfirmView.swift
//  PhotoDock
//

import SwiftUI

/// iCloud にある写真も取り寄せて診断するかを聞く。
/// 通信量・時間・端末に保存されることを見せてから、選んでもらう（数GB の通信を黙って始めない）
struct CloudScanConfirmView: View {
    /// 取り寄せる枚数が分かっていれば、その見積もり。初回の診断の前は分からないので nil
    let estimate: CloudDownloadEstimate?
    /// 1枚あたりの通信量の目安（MB）。見積もりが無いときに出す
    let megabytesPerPhoto: Double
    /// いまの回線。まだ見ていなければ nil
    let network: NetworkCondition?
    /// いまの回線では取り寄せられない（低データモード・未接続）
    let isBlocked: Bool
    /// 診断を始めるときに聞いている（「端末の写真だけ」を出す）。false なら「やめる」を出す
    let offersLocalScan: Bool
    let onStart: () -> Void
    let onLocalScan: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Text("iCloud の写真も診断しますか？")
                    .font(.screenTitle)

                if let estimate {
                    figures(estimate)
                }

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    if estimate == nil {
                        // 枚数は一度診断するまで分からない。1枚あたりの目安だけ言う
                        point("1枚あたり 約 \(Int(megabytesPerPhoto.rounded()))MB")
                    }
                    point("Wi-Fi 接続をおすすめします")
                    // 消すと、数GB が端末に入ることを黙って始めることになる
                    point("端末にも保存されます")
                }
            }
            .frame(maxWidth: Metrics.readableWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.xl)
            .padding(.bottom, Spacing.m)
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground)
        .safeAreaInset(edge: .bottom) { footer }
    }

    private func figures(_ estimate: CloudDownloadEstimate) -> some View {
        VStack(spacing: 0) {
            figure("写真", "\(estimate.photoCount.formatted()) 枚")
            Divider().overlay(Color.hairline)
            figure("通信量", estimate.sizeText)
            Divider().overlay(Color.hairline)
            figure("時間", estimate.durationText)
        }
        .background(Color.surface, in: .rect(cornerRadius: Metrics.cardRadius))
        .clipShape(.rect(cornerRadius: Metrics.cardRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Metrics.cardRadius)
                .stroke(Color.hairline, lineWidth: Metrics.hairlineWidth)
        }
    }

    private func figure(_ label: String, _ value: String) -> some View {
        HStack(spacing: Spacing.s) {
            Text(label)
                .font(.rowLabel)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .font(.rowValue)
                .monospacedDigit()
        }
        .padding(.horizontal, Spacing.m)
        .frame(minHeight: Metrics.rowMinHeight)
        .accessibilityElement(children: .combine)
    }

    private func point(_ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "info.circle")
                .accessibilityHidden(true)
        }
        .font(.note)
        .foregroundStyle(Color.inkSecondary)
    }

    private var footer: some View {
        VStack(spacing: Spacing.xs) {
            if let note = network?.cloudScanNote {
                // 取り寄せられないときは危険の色、すすめるだけのときは要注意の色
                Text(note)
                    .font(.note)
                    .foregroundStyle(isBlocked ? Color.danger : Color.caution)
                    .multilineTextAlignment(.center)
            }
            ActionButton(title: "iCloud も診断") { onStart() }
            if offersLocalScan {
                ActionButton(title: "端末の写真だけ", style: .secondary) { onLocalScan() }
            } else {
                ActionButton(title: "やめる", style: .secondary) { onCancel() }
            }
        }
        .frame(maxWidth: Metrics.readableWidth)
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.s)
        .frame(maxWidth: .infinity)
        .background(Color.ground)
    }
}

#Preview("初回（枚数が分からない）") {
    CloudScanConfirmView(
        estimate: nil, megabytesPerPhoto: 1.87, network: .unmetered, isBlocked: false, offersLocalScan: true,
        onStart: {}, onLocalScan: {}, onCancel: {}
    )
}

#Preview("2,169 枚・Wi-Fi でない") {
    CloudScanConfirmView(
        estimate: CloudDownloadPolicy().estimate(photoCount: 2_169), megabytesPerPhoto: 1.87,
        network: .metered, isBlocked: false, offersLocalScan: true,
        onStart: {}, onLocalScan: {}, onCancel: {}
    )
}

#Preview("結果票から・低データモード") {
    CloudScanConfirmView(
        estimate: CloudDownloadPolicy().estimate(photoCount: 20), megabytesPerPhoto: 1.87,
        network: .constrained, isBlocked: true, offersLocalScan: false,
        onStart: {}, onLocalScan: {}, onCancel: {}
    )
}
