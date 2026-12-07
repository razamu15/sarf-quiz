// The app's name and the one sentence that says what it is, shown by Home and the welcome screen.

/// The words more than one screen writes about the app itself.
///
///     name      Abwab
///     tagline   The easiest way to learn ṣarf
///
/// Used by: the Home screen and the welcome screen, under the wordmark (and as the
/// wordmark's spoken name); AppWordingTests.
enum AppWording {
    /// The wordmark's name, as a screen reader says it.
    static let name = "Abwab"

    /// The one sentence under the wordmark.
    static let tagline = "The easiest way to learn ṣarf"
}
