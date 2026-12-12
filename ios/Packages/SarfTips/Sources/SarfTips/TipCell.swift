// What one cell of the tip book holds: a tip, no tip and why, or a split by something about the word.

import SarfQuiz

/// One cell of a matrix or a table, as the book's JSON writes it.
///
///     "form-viii"                                  tip(id: "form-viii")
///     { "noTip": "notWritten" }                    noTip(.notWritten)
///     { "splitBy": "voice", "boxes": { … } }       split(by: .voice, boxes: ["malum": …, "majhul": …])
///
/// Used by: TipMatrix, TipBook.
indirect enum TipCell: Hashable, Sendable {
    /// This tip, by its id.
    case tip(id: String)

    case noTip(NoTipReason)

    /// The word decides. Every value has its box, and each box is a cell again.
    case split(by: TipCellAxis, boxes: [String: TipCell])

    /// Why a cell gives no tip.
    enum NoTipReason: String, Decodable {
        /// No word lands here.
        case noWords
        /// Words land here and nobody has written a tip.
        case notWritten
    }

    /// The box this word is in, with every split followed: a tip or no tip. Nil
    /// when a split asks for something the word has no value for, such as whether
    /// a lafīf verb is nāqiṣ.
    ///
    /// Used by: TipBook.tip(in:for:); TipWalkTests.
    func box(for word: WordSpec) -> TipCell? {
        switch self {
        case .tip, .noTip:
            return self
        case .split(let axis, let boxes):
            return axis.value(of: word).flatMap { boxes[$0] }?.box(for: word)
        }
    }
}

extension TipCell: Decodable {
    private enum CodingKeys: String, CodingKey {
        case noTip, splitBy, boxes
    }

    init(from decoder: Decoder) throws {
        if let id = try? decoder.singleValueContainer().decode(String.self) {
            self = .tip(id: id)
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if container.contains(.noTip) {
            self = .noTip(try container.decode(NoTipReason.self, forKey: .noTip))
        } else {
            self = .split(by: try container.decode(TipCellAxis.self, forKey: .splitBy),
                          boxes: try container.decode([String: TipCell].self, forKey: .boxes))
        }
    }
}
