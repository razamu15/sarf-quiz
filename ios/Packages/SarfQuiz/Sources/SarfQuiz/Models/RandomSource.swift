// Where every random choice in the quiz comes from.

// CHOICE: a protocol over the standard generator, taken `inout`; not a closure,
// and not one shared object.
/// The source of every random choice the quiz makes: the pool's draw, each
/// builder's picks, every shuffle. Each of them takes one. The app passes the
/// system's generator; a test passes a seeded one and gets the same questions
/// every time it runs.
///
/// It is a `RandomNumberGenerator`, so the standard `shuffled(using:)` and
/// `randomElement(using:)` take it as they are.
///
/// Used by: the word pool, the four builders, the shuffles.
public protocol RandomSource: RandomNumberGenerator, Sendable {}
