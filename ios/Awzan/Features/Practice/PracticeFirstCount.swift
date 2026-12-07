// Where Practice's first count of its draft is made.

/// Where the Practice model makes its first count of the draft: at once, or off the
/// main actor like every later recount.
///
///     .atOnce            the count is there when the model is
///     .offTheMainActor   nil until it lands; the setup bar waits for it
///
/// Used by: PracticeModel's init; AppModel.load, which the app entry point asks for
/// `.offTheMainActor`; the Practice previews and tests (`.atOnce`).
enum PracticeFirstCount {
    /// On the thread that makes the model, before it is handed back. Fine for the
    /// engines' reference set, whose first-open draft walks in a few ms.
    case atOnce
    /// Off the main actor, so launch does not wait for it. The imported lexicon's
    /// first-open draft walks in about 270 ms in a debug build.
    case offTheMainActor
}
