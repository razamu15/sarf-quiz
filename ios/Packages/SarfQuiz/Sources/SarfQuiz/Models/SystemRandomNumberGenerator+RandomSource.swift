// The app's random source: the system's own generator.

/// The source the app passes to the draw, the builders and every shuffle. A new
/// one is made where it is needed; it has no state to keep.
///
///     var random = SystemRandomNumberGenerator()
///     pool.draw(meeting: [], using: &random)
///
/// Used by: the quiz run, the drills.
extension SystemRandomNumberGenerator: RandomSource {}
