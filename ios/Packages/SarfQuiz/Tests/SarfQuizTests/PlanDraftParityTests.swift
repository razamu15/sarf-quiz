// The Swift draft against the JS one (Fixtures/draft-plans.json): the plan on first open, and after each chip of the Practice screen is tapped once.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Practice draft matches the JS")
struct PlanDraftParityTests {
    /// draft-plans.json as `web-prototype/tools/dump-draft-plans.mjs` writes it.
    private struct Dump: Decodable {
        let playableTypes: [VerbType]
        let firstOpen: DumpedPlan
        let taps: [DumpedTap]
    }

    /// A plan as the JS writes it: lists in the order they were ticked, `types`
    /// and `count` under the JS names.
    private struct DumpedPlan: Decodable {
        let quizType: QuizType
        let tenses: [Tense]
        let voices: [Voice]
        let moods: [Mood]
        let forms: [VerbForm]
        let types: [VerbType]
        let count: QuizPlan.Length

        var plan: QuizPlan {
            QuizPlan(quizType: quizType, tenses: Set(tenses), voices: Set(voices), moods: Set(moods),
                     forms: Set(forms), verbTypes: Set(types), length: count)
        }
    }

    /// One chip tapped on the first-open draft, and the plan after it.
    private struct DumpedTap: Decodable {
        let tap: Tap
        let plan: DumpedPlan
    }

    /// One chip of the Practice screen: its row, and the value it stands for. A
    /// verb-type chip keeps the JS's group name.
    private enum Tap: Decodable, Hashable {
        case quizType(QuizType)
        case tense(Tense)
        case voice(Voice)
        case mood(Mood)
        case form(VerbForm)
        case verbTypeGroup(String)
        case length(QuizPlan.Length)

        private enum CodingKeys: String, CodingKey { case control, value }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let control = try container.decode(String.self, forKey: .control)
            switch control {
            case "quizType":      self = .quizType(try container.decode(QuizType.self, forKey: .value))
            case "tense":         self = .tense(try container.decode(Tense.self, forKey: .value))
            case "voice":         self = .voice(try container.decode(Voice.self, forKey: .value))
            case "mood":          self = .mood(try container.decode(Mood.self, forKey: .value))
            case "form":          self = .form(try container.decode(VerbForm.self, forKey: .value))
            case "verbTypeGroup": self = .verbTypeGroup(try container.decode(String.self, forKey: .value))
            case "length":        self = .length(try container.decode(QuizPlan.Length.self, forKey: .value))
            default:
                throw DecodingError.dataCorruptedError(
                    forKey: .control, in: container, debugDescription: "no Practice control \(control)")
            }
        }
    }

    // CHOICE: the dump keeps the JS's names (`types`, `count`, `lafif_mafruq`), and
    // the test maps them. Both of the JS's lafīf chips map to Swift's one lafīf group.
    /// The JS's verb-type chips, as Swift's groups.
    private static let groupNamedInJS: [String: VerbTypeGroup] = [
        "salim": .salim, "mahmuz": .mahmuz, "mudaaf": .mudaaf, "mithal": .mithal,
        "ajwaf": .ajwaf, "naqis": .naqis, "lafif_mafruq": .lafif, "lafif_maqrun": .lafif,
    ]

    /// The lengths the JS screen's Questions row offers.
    private static let lengthsOffered: [QuizPlan.Length] = [.fixed(5), .fixed(10), .fixed(20), .endless]

    /// The default quiz length, as both apps' settings start.
    private static let defaultLength = QuizPlan.Length.fixed(10)

    private let dump: Dump

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "draft-plans.json"))
    }

    /// The first-open draft with one chip tapped, as the Practice screen will tap it.
    private func draft(after tap: Tap) throws -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: Self.defaultLength)
        switch tap {
        case .quizType(let quizType): draft.quizType = quizType
        case .tense(let tense):       draft.toggle(tense)
        case .voice(let voice):       draft.toggle(voice)
        case .mood(let mood):         draft.toggle(mood)
        case .form(let form):         draft.toggle(form)
        case .verbTypeGroup(let name):
            let group = try #require(Self.groupNamedInJS[name], "no Swift group for the JS chip \(name)")
            draft.toggle(group, playableTypes: dump.playableTypes)
        case .length(let length):     draft.length = length
        }
        return draft
    }

    @Test func firstOpenMatches() {
        #expect(PlanDraft.firstOpen(length: Self.defaultLength).plan(playableTypes: dump.playableTypes)
            == dump.firstOpen.plan)
    }

    @Test func everyTapMatches() throws {
        var mismatches: [String] = []
        for dumped in dump.taps {
            let plan = try draft(after: dumped.tap).plan(playableTypes: dump.playableTypes)
            if plan != dumped.plan.plan {
                mismatches.append("\(dumped.tap): JS \(dumped.plan.plan), Swift \(plan)")
            }
        }
        #expect(mismatches.isEmpty, "\(mismatches.count) of \(dump.taps.count) differ: \(mismatches)")
    }

    /// Every chip of every row is in the dump once, so a tap Swift has and the
    /// dump lacks can't pass unseen. A stale dump fails here: regenerate it with
    /// `node tools/dump-draft-plans.mjs`.
    @Test func theDumpTapsEveryChipOnce() {
        let everyChip: [Tap] = QuizType.allCases.map(Tap.quizType) + Tense.allCases.map(Tap.tense)
            + Voice.allCases.map(Tap.voice) + Mood.allCases.map(Tap.mood) + VerbForm.allCases.map(Tap.form)
            + Self.groupNamedInJS.keys.map(Tap.verbTypeGroup) + Self.lengthsOffered.map(Tap.length)
        #expect(dump.taps.count == everyChip.count)
        #expect(Set(dump.taps.map(\.tap)) == Set(everyChip))
        #expect(Set(Self.groupNamedInJS.values) == Set(VerbTypeGroup.allCases))
    }

    /// The JS chips put in the types Swift plays, with mahmūz and lafīf held back
    /// as both apps' settings start.
    @Test func theJSPlaysWhatSwiftPlays() throws {
        let swiftPlays = try LexiconService.load().availableTypes(
            gate: ContentGate(mahmuz: false, lafif: false), conjugation: try ConjugationService.load())
        #expect(Set(dump.playableTypes) == Set(swiftPlays))
    }
}
