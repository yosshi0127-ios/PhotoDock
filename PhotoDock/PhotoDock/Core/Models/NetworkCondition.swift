//
//  NetworkCondition.swift
//  PhotoDock
//

/// いまの回線の状態。iCloud の写真を取り寄せる前に見る
enum NetworkCondition: Sendable, Equatable {
    /// Wi-Fi など、通信量を気にしなくてよい回線
    case unmetered
    /// モバイル回線やテザリング。通信量がかかる
    case metered
    /// 低データモード。ユーザーが OS の設定で通信を絞っている
    case constrained
    /// つながっていない（判定できないときもこれ）
    case offline
}
