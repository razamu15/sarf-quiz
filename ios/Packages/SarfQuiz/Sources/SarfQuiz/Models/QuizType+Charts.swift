// Whether a quiz type's words sit in conjugation charts, so a plan's tenses, voices and iʿrāb choose them.

// CHOICE: a switch over every quiz type, with no default, so a new one has to say
// whether its words sit in charts.
extension QuizType {
    /// Whether this quiz type asks about words that sit in a conjugation chart, so
    /// the plan's tenses, voices and iʿrāb states decide which words it draws. A
    /// derived noun sits in no chart: a Derived nouns plan keeps those choices, but
    /// they choose nothing.
    ///
    ///     identify      true     تَنْصُرُ, a cell of the muḍāriʿ maʿrūf marfūʿ chart
    ///     derived       false    مُسْتَخْرَج, the ism mafʿūl of اِسْتَخْرَجَ
    ///
    /// Used by: PlanDraft.chartAxesApply (Practice's chart scope); the History
    /// session header's setup line.
    public var wordsSitInCharts: Bool {
        switch self {
        case .identify:    return true
        case .produce:     return true
        case .derived:     return false
        case .fromMeaning: return true
        }
    }
}
