// A check that compiles only for a Sendable type, so a type that stops being one stops the tests building.

/// Compiles only for a Sendable type. A class is Sendable here only through its actor.
///
///     requireSendable(WordPool.self)      builds while WordPool is Sendable
///
/// Used by: SendableTests (the pool and rule values), RunConcurrencyTests (the
/// run and its recorders), QuizCoverTests (the cover), RandomSourceTests (every
/// random source).
func requireSendable<Value: Sendable>(_: Value.Type) {}
