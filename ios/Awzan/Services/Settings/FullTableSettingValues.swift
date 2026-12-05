// The kinds of value the Full table settings hold.

/// Where the Full table's person labels stand, or whether they show.
///
///     .left   →   the person labels beside the plural column
///
/// Used by: the person labels setting, and Settings.fullTableLabelling.
enum FullTablePersonLabels: String, CaseIterable, SettingChoice {
    case right
    case left
    case off

    var choiceLabel: String {
        switch self {
        case .right: return "Right"
        case .left:  return "Left"
        case .off:   return "Off"
        }
    }
}

/// Which language the Full table's person labels are written in.
///
///     .arabicOverEnglish   →   غَائِب with 3rd under it
///
/// Used by: the label language setting, and Settings.fullTableLabelling.
enum FullTableLabelLanguage: String, CaseIterable, SettingChoice {
    case arabicOverEnglish
    case english
    case arabic

    var choiceLabel: String {
        switch self {
        case .arabicOverEnglish: return "Both"
        case .english:           return "English"
        case .arabic:            return "Arabic"
        }
    }
}

/// How the Full table shows a row's gender.
///
///     .stripe   →   a stripe of the gender's colour along the row's edge
///
/// Used by: the gender setting, and Settings.fullTableLabelling.
enum FullTableGenderMark: String, CaseIterable, SettingChoice {
    case text
    case colour
    case stripe
    case none

    var choiceLabel: String {
        switch self {
        case .text:   return "m / f"
        case .colour: return "Colour"
        case .stripe: return "Stripe"
        case .none:   return "None"
        }
    }
}
