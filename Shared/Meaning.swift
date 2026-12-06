import Foundation

/// 关于页的意义。跟网页一致。
enum Meaning {
    static func paragraphs(chinese: Bool) -> [String] {
        chinese ? chineseParagraphs : englishParagraphs
    }

    private static let chineseParagraphs = [
        "《庄子》里写着吐故纳新：把浊气吐出去，把清气纳进来。《素问》说「肺者，气之本」。气匀了，心才静得下来。",
        "这一口呼得比吸得长，是把气慢慢放掉，不是较劲。不计数，也不评分。做完就好。",
        "AI 把事情做快了，核对、选择和切换却堆回来，人越用越停不下来，注意力碎掉，气也乱了。这一口呼吸，是把气慢慢放回去。",
    ]

    private static let englishParagraphs = [
        "The Zhuangzi writes of breathing out the stale and drawing in the fresh. The Suwen says the lung is the root of qi. When the breath is even, the mind can be still.",
        "This exhale is longer than the inhale. It lets the breath out slowly. There is no count and no score. When it is done, it is done.",
        "AI made the work faster. Checking, choosing, and switching piled back up, and it got harder to stop. Attention came apart, and the breath with it. This breath puts it back.",
    ]
}
