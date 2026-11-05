// One value of a setting, as a screen that doesn't know the setting's type lists it.

/// One value a setting can take, as a screen that doesn't know the setting's
/// type lists it: its name in storage, which tells the options apart, and its
/// label.
///
///     SettingOption(Appearance.night)   →   stored "night", label "Night"
///
/// Used by: SettingEntry, and the More tab's settings rows.
struct SettingOption: Hashable, Sendable {
    let stored: String
    let label: String
}

extension SettingOption {
    init<Value: SettingChoice>(_ value: Value) {
        self.init(stored: value.stored, label: value.choiceLabel)
    }
}
