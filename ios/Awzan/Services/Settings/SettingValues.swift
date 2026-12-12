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

// ACCEPTED TRADE-OFF: "ten" and "twenty" were choices once. A saved one names no
// case now, so it reads as the setting's initial and stays saved until the student
// picks a length again. A saved plan keeps its own length; it never holds a choice.
/// The quiz lengths Settings and Practice's length row offer.
///
///     .fifteen  →   15 questions
///     .endless  →   no end
///
/// Used by: the default quiz length setting; Practice's length row.
enum QuizLengthChoice: String, CaseIterable, SettingChoice {
    case five
    case fifteen
    case endless

    /// How many questions. Nil when it never ends.
    var questionCount: Int? {
        switch self {
        case .five:    return 5
        case .fifteen: return 15
        case .endless: return nil
        }
    }

    var choiceLabel: String {
        switch self {
        case .five:    return "5"
        case .fifteen: return "15"
        case .endless: return "∞"
        }
    }

    /// What a screen reader says in place of the label; nil for the lengths whose
    /// figure reads as it is drawn.
    ///
    ///     .endless   →   "Endless"
    ///     .five      →   nil
    ///
    /// Used by: Practice's length row; More's default quiz length row.
    var spokenLabel: String? {
        switch self {
        case .five:    return nil
        case .fifteen: return nil
        case .endless: return "Endless"
        }
    }
}

/// The word on the doer's row, as the debug page offers it.
///
///     .subject   →   Subject
///
/// Used by: the doer row name setting.
extension DoerRowName: SettingChoice {
    var choiceLabel: String { word }
}

// CHOICE: the quiz's own value is the setting's, so what is saved is the value the
// quiz resolves, with no second enum to map from. The two fixed cases save as
// `DoerQuestionStyle` always did, so an earlier choice still reads.
/// How the student wants a parse card to ask the doer, as the More tab offers it.
///
///     .decidedBySetup       →   Auto
///     .genderPersonNumber   →   Split
///
/// The third option is short so it fits the segmented control; the row's note says
/// what is split.
///
/// Used by: the doer question setting.
extension DoerQuestionChoice: SettingChoice {
    var choiceLabel: String {
        switch self {
        case .decidedBySetup:     return "Auto"
        case .pronoun:            return "Pronoun"
        case .genderPersonNumber: return "Split"
        }
    }
}
