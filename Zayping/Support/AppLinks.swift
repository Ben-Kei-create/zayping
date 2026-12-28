import Foundation

/// App Store とアプリ内から開く公式ページ。審査用のサポート / プライバシー URL と揃える。
enum AppLinks {
    static let home = URL(string: "https://www.givetex.org/apps/zayping/")!
    static let support = URL(string: "https://www.givetex.org/apps/zayping/support/")!
    static let privacy = URL(string: "https://www.givetex.org/apps/zayping/privacy/")!
}
