// A recount a test lets through plan by plan, so it chooses which count lands first, and guards that stop a lost recount or a Start left waiting from hanging a test.

import SarfQuiz

/// A recount the test lets through plan by plan, so it chooses which count lands first.
/// It stands for a walk already under way: it never stops for a cancel, it only notes one.
///
///     let held = HeldRecount(counter: counter)
///     model.toggle(Voice.majhul)              // its recount waits
///     await held.letThrough(plusMajhul)       // now it counts, and lands
///
/// Used by: PracticeModelRecountTests; its two guards also by PracticeModelTests,
/// and `ended` by AppModelPracticeTests.
actor HeldRecount {
    /// What counts each plan once it is let through.
    let counter: SetupCounter
    /// The recounts waiting on each plan. A list, because a tap, a tap back and a
    /// tap again hold two recounts of one plan at once.
    private var waiting: [QuizPlan: [CheckedContinuation<Void, Never>]] = [:]
    /// The plans let through. A recount of one that starts later goes straight on.
    private var plansLetThrough: Set<QuizPlan> = []
    /// How many recounts of each plan had been cancelled when they were let through.
    private var cancelledCounts: [QuizPlan: Int] = [:]

    init(counter: SetupCounter) {
        self.counter = counter
    }

    /// The model's recount: waits until the test lets this plan through, notes
    /// whether its task was cancelled, then counts it with `counter.count(_:doerQuestionChoice:)`.
    /// It never throws.
    ///
    /// Used by: the model, as its recount, in PracticeModelRecountTests.
    nonisolated func recount(_ plan: QuizPlan, _ doerQuestionChoice: DoerQuestionChoice)
        async throws(CancellationError) -> CountedSetup {
        await waitUntilLetThrough(plan)
        return counter.count(plan, doerQuestionChoice: doerQuestionChoice)
    }

    /// Holds a recount until its plan is let through, then notes a cancel.
    ///
    /// Used by: recount(_:).
    private func waitUntilLetThrough(_ plan: QuizPlan) async {
        if !plansLetThrough.contains(plan) {
            await withCheckedContinuation { waiting[plan, default: []].append($0) }
        }
        // Only noted: a walk under way runs to its end.
        if Task.isCancelled { cancelledCounts[plan, default: 0] += 1 }
    }

    /// Lets every recount of this plan finish, now or as soon as it starts.
    ///
    /// Used by: PracticeModelRecountTests, to choose the order counts land in.
    func letThrough(_ plan: QuizPlan) {
        plansLetThrough.insert(plan)
        for held in waiting.removeValue(forKey: plan) ?? [] { held.resume() }
    }

    /// How many recounts of this plan had been cancelled when they were let through.
    ///
    /// Used by: PracticeModelRecountTests, to check a newer change cancels the older recount.
    func cancelledRecounts(of plan: QuizPlan) -> Int {
        cancelledCounts[plan] ?? 0
    }

    // CHOICE: nil has not ended. It is a recount never started, so an intent
    // that forgets to recount fails its test.
    /// Awaits a recount the model started, for at most `limit`: false if it
    /// had not ended by then.
    ///
    /// A time limit on the test can't end a hung `value`, so two tasks race: one
    /// awaits the recount, one sleeps for the limit, and the first to finish answers.
    ///
    /// Used by: every Practice model test that awaits a recount, or Start's count.
    static func ended(_ recount: Task<Void, Never>?, within limit: Duration = .seconds(5)) async -> Bool {
        guard let recount else { return false }
        let (answers, answer) = AsyncStream.makeStream(of: Bool.self)
        Task {
            await recount.value
            answer.yield(true)
        }
        let timer = Task {
            try? await Task.sleep(for: limit)
            answer.yield(false)
        }
        let hasEnded = await answers.first { _ in true } ?? false
        timer.cancel()
        return hasEnded
    }

    /// Awaits Start's count, for at most `limit`: nil if it had not come by then,
    /// so a Start left waiting fails its test instead of hanging it.
    ///
    ///     let start = Task { await model.currentCount() }
    ///     let count = try #require(await HeldRecount.count(of: start))
    ///
    /// Used by: every Practice model test that taps Start.
    static func count(of start: Task<CountedSetup, Never>, within limit: Duration = .seconds(5)) async
        -> CountedSetup? {
        guard await ended(Task { _ = await start.value }, within: limit) else { return nil }
        return await start.value
    }
}
