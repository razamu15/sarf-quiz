// Every setting in the app, in one place. Adding one is a case in `SettingID`,
// a row here that names its section, and a line in `Settings.entries`. A `user`
// one then shows in its section on the More tab, with its value type's choices,
// and no edit to the screen.

import SarfQuiz

extension Setting where Value == Bool {
    // Developer levers. All off in this version, except detailedStats and compareCharts.

    /// Later version.
    static var aiExplain: Self {
        Setting(id: .aiExplain, audience: .dev, section: .developer, initial: false, label: "AI explanations")
    }

    /// The Stats | History page and every way into it. On in every build; off
    /// removes the page and its rows. Nothing that records history reads it.
    static var detailedStats: Self {
        Setting(id: .detailedStats, audience: .dev, section: .developer, initial: true, label: "Detailed stats")
    }

    /// Tables' Compare button. On in every build; off removes the button and
    /// any comparison that is open.
    static var compareCharts: Self {
        Setting(id: .compareCharts, audience: .dev, section: .developer, initial: true, label: "Compare charts")
    }

    /// No paid tier in this version.
    static var monetization: Self {
        Setting(id: .monetization, audience: .dev, section: .developer, initial: false, label: "Subscription")
    }

    /// Lets mahmūz verbs into the quiz.
    static var mahmuzVerbs: Self {
        Setting(id: .mahmuzVerbs, audience: .dev, section: .developer, initial: false, label: "Mahmūz verbs")
    }

    /// Lets lafīf verbs into the quiz.
    static var lafifVerbs: Self {
        Setting(id: .lafifVerbs, audience: .dev, section: .developer, initial: false, label: "Lafīf verbs")
    }
}

extension Setting where Value == DoerRowName {
    // FUTURE FIX, one word for the doer row: the owner is comparing Pronoun and Subject. When he picks, this
    // lever, DoerRowName and every doerRowName parameter go, and the glossary says the one word.
    /// The word on the doer's row wherever it is named: Pronoun or Subject. Read each
    /// time a screen is drawn; a quiz on screen keeps the word it was drawn with.
    static var doerRowName: Self {
        Setting(id: .doerRowName, audience: .dev, section: .developer, initial: .pronoun, label: "Doer row name")
    }
}

extension Setting where Value == Appearance {
    static var appearance: Self {
        Setting(id: .appearance, audience: .user, section: .study, initial: .system, label: "Appearance")
    }
}

extension Setting where Value == QuizLengthChoice {
    // CHOICE: 15 until the owner picks between 5 and 15; this initial is the one line to change.
    static var defaultQuizLength: Self {
        Setting(id: .defaultQuizLength, audience: .user, section: .study, initial: .fifteen, label: "Default quiz length")
    }
}

extension Setting where Value == DoerQuestionChoice {
    /// How a parse card asks the doer: the full pronoun, its gender, person and
    /// number, or whichever the setup's size decides. Read when a quiz starts; a
    /// quiz going on keeps the way it started with.
    static var doerQuestionStyle: Self {
        Setting(id: .doerQuestionStyle, audience: .user, section: .study, initial: .decidedBySetup,
                label: "Ask the doer by")
    }
}

extension Setting where Value == Bool {
    /// Whether Practice's floating row starts with an ?. It opens a pop-up listing the
    /// kinds the quiz asks and each kind it does not ask.
    static var showWhatASetupAsks: Self {
        Setting(id: .showWhatASetupAsks, audience: .user, section: .study, initial: true, label: "Show what a setup asks")
    }

    /// Whether the Stats page has its History segment, the list of past quizzes.
    /// Off, the page is Stats alone. Answers are saved either way.
    static var showHistory: Self {
        Setting(id: .showHistory, audience: .user, section: .study, initial: true, label: "Show history")
    }

    /// Whether a checked parse card puts an Explain button on each missed row that has
    /// something to explain. Off, the card is as it was before.
    static var whyButtons: Self {
        Setting(id: .whyButtons, audience: .user, section: .study, initial: true, label: "Explain buttons")
    }

    /// Whether the answer sheet's Mistakes tab starts with the word every pick makes
    /// together beside the right word. Off, it is the list of mistakes alone.
    static var wholeWordOnAnswerCard: Self {
        Setting(id: .wholeWordOnAnswerCard, audience: .user, section: .study, initial: true, label: "Compare the whole word")
    }
}

extension Setting where Value == FullTablePersonLabels {
    /// Where the Full table's person labels stand, or whether they show at all.
    static var fullTablePersonLabels: Self {
        Setting(id: .fullTablePersonLabels, audience: .user, section: .fullTable, initial: .right,
                label: "Person labels")
    }
}

extension Setting where Value == FullTableLabelLanguage {
    /// Which language the Full table's person labels are written in.
    static var fullTableLabelLanguage: Self {
        Setting(id: .fullTableLabelLanguage, audience: .user, section: .fullTable, initial: .arabicOverEnglish,
                label: "Label language")
    }
}

extension Setting where Value == FullTableGenderMark {
    /// How the Full table shows each row's gender.
    static var fullTableGenderMark: Self {
        Setting(id: .fullTableGenderMark, audience: .user, section: .fullTable, initial: .text, label: "Gender")
    }
}
