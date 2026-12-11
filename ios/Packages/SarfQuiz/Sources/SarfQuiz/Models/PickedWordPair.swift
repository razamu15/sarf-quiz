// The word a missed parse row's pick would have made, beside the card's word, with the letters that differ in each.

import SarfCore

/// Two words side by side: the one a wrong pick would have made, and the card's
/// own, each with the letters (a letter with its ḥarakāt) that differ from the other.
///
///     maʿrūf picked for يُكْتَبُ   picked يَكْتُبُ, letters 0 and 2 · card يُكْتَبُ, letters 0 and 2
///
/// Used by: init(picking:inPlaceOf:form:shape:slot:root:conjugation:), which makes one
/// for Answer.pickedWordPair(in:root:conjugation:) and IntroductionExample; the Quiz
/// screen's Why? card and the welcome screen's third step, which colour the letters.
public struct PickedWordPair: Hashable, Sendable {
    /// The word the pick would have made: يَكْتُبُ.
    public let pickedWord: String
    /// The card's word: يُكْتَبُ.
    public let cardWord: String
    /// The letters of `pickedWord` that differ, counted from 0 in `ArabicText.clusters`.
    public let pickedWordDiffering: Set<Int>
    /// The letters of `cardWord` that differ, counted the same way.
    public let cardWordDiffering: Set<Int>

    // CHOICE: a letter differs when it is not part of the longest run of letters the
    // two words share in order, so a letter added in front does not mark every letter
    // after it: كَتَبَ against أَكْتَبَ marks كَ and أَ كْ, not all of both.
    /// The two words with their differing letters. Nil when they are spelt the same,
    /// since then nothing differs.
    ///
    ///     يَكْتُبُ, يُكْتَبُ        →   [0, 2], [0, 2]
    ///     يَكْتُبُ, يَكْتُبُونَ      →   [], [4, 5]
    ///     يَكْتُبُ, يَكْتُبُ        →   nil
    ///
    /// Used by: init(picking:inPlaceOf:form:shape:slot:root:conjugation:); PickedWordPairTests.
    init?(pickedWord: String, cardWord: String) {
        let picked = ArabicText.clusters(pickedWord)
        let card = ArabicText.clusters(cardWord)
        if picked == card { return nil }
        let shared = Self.sharedLetters(picked, card)
        self.pickedWord = pickedWord
        self.cardWord = cardWord
        pickedWordDiffering = Set(picked.indices).subtracting(shared.map(\.left))
        cardWordDiffering = Set(card.indices).subtracting(shared.map(\.right))
    }

    /// The letters the two words share in order, as pairs of positions, the longest
    /// such run: يَكْتُبُ and يُكْتَبُ share كْ (1, 1) and بُ (3, 3).
    ///
    /// Used by: init.
    private static func sharedLetters(_ left: [Character], _ right: [Character]) -> [(left: Int, right: Int)] {
        // longest[i][j]: how many letters left[i...] and right[j...] share in order.
        var longest = Array(repeating: Array(repeating: 0, count: right.count + 1), count: left.count + 1)
        for i in left.indices.reversed() {
            for j in right.indices.reversed() {
                longest[i][j] = left[i] == right[j]
                    ? longest[i + 1][j + 1] + 1
                    : max(longest[i + 1][j], longest[i][j + 1])
            }
        }
        var pairs: [(left: Int, right: Int)] = []
        var i = 0
        var j = 0
        while i < left.count && j < right.count {
            if left[i] == right[j] {
                pairs.append((i, j))
                i += 1
                j += 1
            } else if longest[i + 1][j] >= longest[i][j + 1] {
                i += 1
            } else {
                j += 1
            }
        }
        return pairs
    }
}
