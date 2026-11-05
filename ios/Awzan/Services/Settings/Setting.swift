// What a setting is. The settings themselves are listed in SettingsTable.swift.

/// A setting's name in storage. A saved value is filed under it, so never rename one.
enum SettingID: String, CaseIterable, Sendable {
    case aiExplain
    case detailedStats
    case compareCharts
    case monetization
    case mahmuzVerbs
    case lafifVerbs
    case appearance
    case defaultQuizLength
}

/// Who a setting is for. `dev` levers are flipped by us and never shown in
/// Settings; `user` preferences are what the Settings screen lists.
enum SettingAudience: Sendable {
    case dev
    case user
}

/// A kind of value a setting can hold, how it is written to storage, and what
/// a screen offers and calls each value. Anything with a `String` raw value gets
/// its storage for free, and anything `CaseIterable` offers its cases in order.
protocol SettingChoice: Sendable, Hashable {
    init?(stored: String)
    var stored: String { get }
    /// Every value, in the order a screen offers them.
    static var choices: [Self] { get }
    /// What a screen calls the value: "Night", "∞".
    var choiceLabel: String { get }
}

extension SettingChoice where Self: RawRepresentable, RawValue == String {
    init?(stored: String) { self.init(rawValue: stored) }
    var stored: String { rawValue }
}

extension SettingChoice where Self: CaseIterable {
    static var choices: [Self] { Array(allCases) }
}

extension Bool: SettingChoice {
    init?(stored: String) { self.init(stored) }
    var stored: String { description }
    static var choices: [Bool] { [false, true] }
    var choiceLabel: String { self ? "On" : "Off" }
}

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

/// The part of a setting that doesn't depend on its value, so settings holding
/// different kinds of value can sit in one list, and a screen can show and
/// change them without knowing their types.
///
/// Used by: Settings.entries, and the More tab, which lists the `user` ones.
protocol SettingEntry: Sendable {
    var id: SettingID { get }
    var audience: SettingAudience { get }
    var label: String { get }
    /// Every value it can take, in the order a screen offers them.
    var options: [SettingOption] { get }
    /// The value it reads as now.
    @MainActor func currentOption(in settings: Settings) -> SettingOption
    /// Sets it to one of its own options. Any other option stops the app.
    @MainActor func choose(_ option: SettingOption, in settings: Settings)
}

/// One setting. Read and written as `settings[.compareCharts]`, which has the
/// type of the setting's value.
///
///     Setting(id: .appearance, audience: .user, initial: Appearance.system, label: "Appearance")
///
/// Used by: Settings, and SettingsTable (which declares them all).
struct Setting<Value: SettingChoice>: SettingEntry {
    let id: SettingID
    let audience: SettingAudience
    /// What it reads as until it is changed.
    let initial: Value
    /// The name the Settings screen (`user`) or the debug screen (`dev`) shows.
    let label: String
}

extension Setting {
    var options: [SettingOption] { Value.choices.map { SettingOption($0) } }

    @MainActor func currentOption(in settings: Settings) -> SettingOption {
        SettingOption(settings[self])
    }

    @MainActor func choose(_ option: SettingOption, in settings: Settings) {
        guard let value = Value(stored: option.stored), options.contains(option) else {
            preconditionFailure("\(option.stored) is not one of \(id.rawValue)'s options")
        }
        settings[self] = value
    }
}
