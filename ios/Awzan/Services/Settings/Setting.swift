// What a setting is. The settings themselves are listed in SettingsTable.swift.

/// A setting's name in storage. A saved value is filed under it, so never rename one.
enum SettingID: String, CaseIterable, Sendable {
    case aiExplain
    case detailedStats
    case compareCharts
    case monetization
    case mahmuzVerbs
    case lafifVerbs
    case doerRowName
    case appearance
    case defaultQuizLength
    case doerQuestionStyle
    case showWhatASetupAsks
    case showHistory
    case whyButtons
    case wholeWordOnAnswerCard
    case fullTablePersonLabels
    case fullTableLabelLanguage
    case fullTableGenderMark
}

/// Who a setting is for. `dev` levers are flipped by us and never shown in
/// Settings; `user` preferences are what the Settings screen lists.
enum SettingAudience: Sendable {
    case dev
    case user
}

/// Where a setting is listed. Every setting states one.
///
///     .study       →   More's Study group
///     .fullTable   →   More's Full table group
///     .developer   →   the debug page
///
/// Used by: SettingEntry, SettingsTable, and the More tab, which draws one group
/// per section.
enum SettingSection: CaseIterable, Sendable {
    case study
    case fullTable
    case developer
}

// CHOICE: a value's label belongs to its type, so every setting holding that
// type offers all its values, with the same labels.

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

/// Off and On, as More's rows and the debug page offer an on/off setting.
extension Bool: SettingChoice {
    init?(stored: String) { self.init(stored) }
    var stored: String { description }
    static var choices: [Bool] { [false, true] }
    var choiceLabel: String { self ? "On" : "Off" }
}

/// The part of a setting that doesn't depend on its value, so settings holding
/// different kinds of value can sit in one list, and a screen can show and
/// change them without knowing their types.
///
/// Used by: Settings.entries, the More tab, which lists each section's settings
/// (the `user` ones), and its debug page, which lists the developer section's.
protocol SettingEntry: Sendable {
    var id: SettingID { get }
    var audience: SettingAudience { get }
    /// Where it is listed.
    var section: SettingSection { get }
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
///     Setting(id: .appearance, audience: .user, section: .study, initial: Appearance.system, label: "Appearance")
///
/// Used by: Settings, and SettingsTable (which declares them all).
struct Setting<Value: SettingChoice>: SettingEntry {
    let id: SettingID
    let audience: SettingAudience
    /// Which group of the More tab (or the debug page) lists it.
    let section: SettingSection
    /// What it reads as until it is changed.
    let initial: Value
    /// The name the Settings screen (`user`) or the debug screen (`dev`) shows.
    let label: String
}

// CHOICE: a screen that can't name a setting's type reads and writes it by
// option. An option that is not the setting's own stops the app.
extension Setting {
    var options: [SettingOption] { Value.choices.map { SettingOption($0) } }

    @MainActor func currentOption(in settings: Settings) -> SettingOption {
        SettingOption(settings[self])
    }

    /// The value one of its own options names. Nil for any other option, even
    /// one with a value's stored name: `SettingOption(stored: "night", label: "Dark")`.
    ///
    /// Used by: choose(_:in:), and SettingOptionsTests.
    func value(for option: SettingOption) -> Value? {
        guard let value = Value(stored: option.stored), options.contains(option) else { return nil }
        return value
    }

    @MainActor func choose(_ option: SettingOption, in settings: Settings) {
        guard let value = value(for: option) else {
            preconditionFailure("\(option.stored) is not one of \(id.rawValue)'s options")
        }
        settings[self] = value
    }
}
