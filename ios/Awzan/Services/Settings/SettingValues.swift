// The kinds of value a setting holds, other than on/off.

import SarfQuiz

/// Whether the app follows the phone's light or dark setting, or is always
/// Paper (light) or Night (dark).
///
/// Used by: the appearance setting.
enum Appearance: String, CaseIterable, SettingChoice {
    case system
    case paper
    case night

    var choiceLabel: String {
        switch self {
        case .system: return "System"
        case .paper:  return "Paper"
        case .night:  return "Night"
        }
    }
}

/// The quiz lengths Settings offers.
///
///     .twenty   →   20 questions
///     .endless  →   no end
///
/// Used by: the default quiz length setting.
enum QuizLengthChoice: String, CaseIterable, SettingChoice {
    case five
    case ten
    case twenty
    case endless

    /// How many questions. Nil when it never ends.
    var questionCount: Int? {
        switch self {
        case .five:    return 5
        case .ten:     return 10
        case .twenty:  return 20
        case .endless: return nil
        }
    }

    var choiceLabel: String {
        switch self {
        case .five:    return "5"
        case .ten:     return "10"
        case .twenty:  return "20"
        case .endless: return "∞"
        }
    }
}

// CHOICE: the quiz's own value is the setting's, so what is saved is the value a
// run is handed, with no second enum to map from.
/// How a parse card asks the doer, as the More tab offers it.
///
///     .genderPersonNumber   →   Gender, person, number
///
/// Used by: the doer question setting.
extension DoerQuestionStyle: SettingChoice {
    var choiceLabel: String {
        switch self {
        case .pronoun:            return "Pronoun"
        case .genderPersonNumber: return "Gender, person, number"
        }
    }
}
