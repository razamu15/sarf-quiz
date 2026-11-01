// The marks a vowelled word is written with.

/// The three vowels, the sukūn and the shadda, each as the one scalar it is.
///
///     Mark.fatha   ـَ   U+064E
///
/// Used by: Templates, the stem and ending tables.
enum Mark {
    static let fatha = Haraka.fatha.scalar
    static let damma = Haraka.damma.scalar
    static let kasra = Haraka.kasra.scalar
    static let sukun: Unicode.Scalar = "\u{0652}"
    static let shadda: Unicode.Scalar = "\u{0651}"
}
