You are one of two agents changing the Practice tab of the Awzan iOS app at the same time. Another agent is building the "This setup asks" block in parallel, and a third will merge your work afterwards. So keep to the files listed under **You own** and don't touch anything else. If you find you need a file you don't own, stop and say so in your report. Don't work around it.

## Set up (do this first)

The repo is `/Users/saad/Desktop/sarf-quiz-app`. Work only in a new worktree of your own:

```bash
cd /Users/saad/Desktop/sarf-quiz-app
git worktree add .claude/worktrees/u-pr-page -b u/pr-page main
```

From then on, every read, edit, build and test happens in `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-page`. Never edit the main folder, never switch its branch, never push. When you're done, commit on `u/pr-page` only: one commit, message `Practice page: floating Start, line under the title, sub-headings with sentences`.

Read these before writing code: `CLAUDE.md` (the rules that bite hardest), `~/.claude/CLAUDE.md` (the owner's coding rules: naming, `Used by:` doc lines, files under ~400 lines, no invented defaults), `product-spec/screens/03-practice.md`, and `docs/ARCHITECTURE.md` §10 if you touch anything engine-side (you shouldn't need to).

## What the owner decided (from a reviewed mockup)

The reviewed mockups and today's screenshots are in `/Users/saad/Desktop/sarf-quiz-app/.lavish/practice-feedback/`. Open `practice-feedback.html` in a browser, or look at `today-*.png`. Section 1 (option A), section 3 and section 5 are yours. Section 2 was **dropped**: closed cards keep hiding their line while another card is open, exactly as today, so don't change `PracticeCard.closedCardsShowTheirLine`.

1. **Floating Start, option A.** The opaque setup bar goes. Two floating controls sit over the scrolling page, above the tab bar:
   - the length control `5 | 15 | ∞` as a capsule;
   - **Start** as a gold capsule filling the rest of the row.
   Details:
   - Start reads only **"Start"**. The count (`≈ 1,400 words`) is no longer on it, or anywhere in the bar.
   - The row has 16 pt side margins and sits about 12 pt above the tab bar. Start is about 52 pt tall. Both capsules have a soft shadow. The length capsule uses the raised colour with a hairline.
   - No band behind them. Instead, a short gradient from clear to `Midad.ground`, about 96 pt tall, sits behind the row so text doesn't collide with the buttons.
   - The scroll view needs enough bottom inset that the last content can scroll clear of the row.
   - Use Midād tokens (colours, radii, spacing, shadows, `tap-target`), not system glass materials. Both targets must be at least 44 pt.
   - Start's enabled and disabled behaviour stays exactly as today.
2. **The asks line leaves the bar.** Remove the "Show what a setup asks" asks line and its expandable panel from the bar entirely, in both layouts. The other agent is building a replacement block that sits below the three cards. Where that block will go in `PracticeScreen`, directly after the last card inside the scrolling `VStack`, leave exactly this comment: `// WIRING: the "This setup asks" block (PracticeSetupAsksSection) goes here at merge, shown while showsWhatASetupAsks() is true.` Keep the `showsWhatASetupAsks` parameter on `PracticeScreen`, even though nothing reads it for now.
3. **A setup that gives no question still says why.** Today the bar prints "Nothing — widen the selection" (or "No question could be drawn — widen the selection" after a failed Start) and Start turns off. Keep that, whatever the setting:
   - Show the line as one short muted line just above the floating row, on a small raised capsule so it stays readable over the page.
   - It appears only in those two states.
   - Never show a count there.
   - This is a design call the owner hasn't seen yet. List it in your report as "built on, not confirmed".
4. **A line under the "Practice" title:** "Build a quiz on exactly the ṣarf you want to practise."
   - 16 pt (the app's body-size token), muted ink, directly under the title. The usual card spacing follows.
   - `ScreenTitle` is shared by every tab. Add an optional line to it, or draw the line in `PracticeScreen`, whichever keeps other tabs unchanged.
   - The text lives in `PracticeWording`.
5. **Sub-headings inside the open cards get bigger and get a sentence.**
   - Each group's label ("Verb type", "Form", "Tense", "Iʿrāb", "Voice") goes from today's small muted label to **17 pt semibold, full ink** (the closest existing `MidadType` style, probably `headline`; don't invent a size).
   - One muted sentence goes under each label, about 14–15 pt (the closest existing style).
   - Use these sentences exactly, in `PracticeWording`:
     - Verb type: "Select verb types you want to include."
     - Form: "Select which forms you want to include."
     - Tense: "Select the tenses you want to practice."
     - Iʿrāb: "Select which endings of the muḍāriʿ you want to include."
     - Voice: "Select which voices you want."
     - What kind of question (it has rows, not sub-headings, so the sentence sits at the top of the open card): "Choose one kind of question for the quiz."
   - The existing hints stay as they are: "Tick muḍāriʿ to choose iʿrāb." and "Tick māḍī or muḍāriʿ to choose a voice."
   - The change belongs in `ChipGroup`, so every group gets it at once. Don't do it per screen. Change `SectionLabel` only if that's truly the only way, because it is shared by Tables, More, the parse card and Results, and they must not change.
6. **Remove "Hamzated and lafīf verbs arrive in a later version."** from the Which verbs card.
   - Delete `PracticeWording.arriveLater` and its use, and its tests.
   - The dev switches that unlock those verb types must keep working as they do now.

## You own (the only files you may edit, create or delete)

- `ios/Awzan/Features/Practice/` — **every existing file**. Don't create a file named `PracticeSetupAsks*`; the other agent owns that name.
- `ios/Awzan/DesignSystem/Components/SetupBar.swift`, `SetupBarMode.swift`, `SetupBarAsks.swift`, `SetupBarAsksLine.swift`, `SetupBarSummary.swift`, `RetiredQuestionKind.swift`. You may reshape, rename or delete these; delete whatever the asks-line removal leaves dead. A new component file for the floating row is fine, under a name that says what it is.
- `ios/Awzan/DesignSystem/Components/ChipGroup.swift`, `ChipGroupStack.swift`, `ChartScope.swift`, `ScreenTitle.swift` (only to add the optional line, with every other caller unchanged), and `SectionLabel.swift` (only if unavoidable; see point 5).
- `ios/Awzan/DesignSystem/Gallery/PracticeHomeBench.swift`.
- The tests for all of the above in `ios/AwzanTests/`: `PracticeSetupBarSectionTests`, `SetupBar*Tests`, `ChipGroupTests`, `ChartScopeTests`, `PracticeRig`, `HeldRecount`, `PlanDraft+Tenses`, and any `Practice*Tests`. Plus new test files you add, named after what they test.

**Keep these exactly as they are**, because the other agent calls them: `PracticeWording.count(_:)`, `PracticeWording.nothingInScope`, `PracticeWording.widenTheSelection`, `PracticeWording.noQuestionDrawn`, and `PracticeModel.counted` / `PracticeModel.startGaveNoQuestion`. Don't rename them or change what they return, even if the bar stops using some of them.

## You must not touch

- `ios/Packages/` (SarfQuiz, SarfCore). The other agent is changing `SarfQuiz/Rules/`.
- Any other screen's files, and `docs/`, `product-spec/`, `design/`. The merge agent updates the spec, ledger and work log.
- `ios/Awzan.xcodeproj` (its groups are synchronized; new files need no project edit).

## How to check your work

- Build and run only the tests you touched or added, through the queue that keeps agents off each other's simulator: `ios/tools/agent-app-test.sh /Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-page -only-testing:AwzanTests/<TestClass>`. Repeat `-only-testing` for each class.
- At the end, run the whole app suite once with the same script and no filter.
- Look at the screen in Paper and Night: `ios/tools/agent-screen-shot.sh <your worktree> /tmp/u-pr-page-practice-light.png light practice`, and the same with `dark`.
  - Known limit: the agents' simulator may draw Night as light. Say so in your report if it does. Don't chase it.
  - The shot shows the tab as it first opens. If a check needs a card open or a scroll, use the SwiftUI previews in your files to cover it.
- Previews: update the `#Preview`s in `PracticeScreen` and in any component you change, and add one for the empty-setup line.

## What to report when you finish

Keep the report short:
- The commit hash on `u/pr-page`.
- The files changed, created and deleted.
- Test results: the counts, plus the classes you ran.
- The screenshot paths.
- Every choice you made that the owner didn't, as "built on, not confirmed" lines. The empty-setup line in point 3 is one; sizes and token picks are others.
- Anything you'd log as a named future fix.
