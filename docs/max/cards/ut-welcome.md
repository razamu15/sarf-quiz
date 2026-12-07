# ut-welcome · A welcome screen before Home, and callouts on each quiz type's first question

*Branch `u/ut-welcome` · base `2b2a07e1` · kind: Screen + Wording + Service*

## What was built

**The saved facts** (`Services/Guides/`)

| file | one line |
|---|---|
| `GuidesSeen.swift` | `@Observable`: how the welcome was left (`welcomeExit`) and how each quiz type's callouts ended (`quizGuideEnding(for:)`). Nil means not yet. `forgetAll()` clears both. Stored in UserDefaults under `guides.welcome` and `guides.quiz.<quiz type>`, next to the settings but not among them. |
| `GuidesSeenStore.swift` | The two-call store protocol, with UserDefaults as the real one. Tests use an in-memory one. |
| `WelcomeExit.swift`, `QuizGuideEnding.swift` | `startedFirstDrill` / `lookedAroundFirst`; `finished` / `skipped`. A stored name that is no case reads as never seen. |
| `GuidesInThisLaunch.swift` | `shownUntilSeen` or `heldBack`, decided once per launch. |

**The welcome screen**

| file | one line |
|---|---|
| `App/WelcomeVisit.swift` | `firstLaunch` / `fromMore`, and `atLaunch(seen:)`: the welcome shows when it was never left, and not when the launch holds guides back. Someone updating from an older build has no `guides.welcome`, so they see it once too. |
| `App/AppModel.swift`, `App/RootView.swift` | `AppModel.welcome`, set at launch. RootView draws `WelcomeScreen` over the tabs and hides the tabs from VoiceOver while it's up. |
| `Features/Welcome/WelcomeScreen.swift` | The wordmark, the tagline, the three steps, then Start my first drill and Look around first. A scroll view at least the screen's height, so the buttons sit at the bottom and everything scrolls at AX5. |
| `Features/Welcome/WelcomeStepsSection.swift` | The numbered steps: يَكْتُبُونَ, the three pills, and the tip in a box with the lightbulb. |
| `Features/Welcome/WelcomeExample.swift` | The word, the pills' labels and the tip line, all read from the glossary and the quiz's own tip. |
| `Features/Welcome/WelcomeModel.swift`, `AppModel+Welcome.swift` | Start my first drill opens Sound verbs the way Home's Quick practice Start does. When it can't start, Start is off and Home's reason shows under it. Either button saves how the welcome was left and lands on Home at its root. |
| `Features/Shared/AppWording.swift` | The app's name and tagline, now read by both Home and the welcome. |
| SarfQuiz `Glossary/IntroductionExample.swift` | يَكْتُبُونَ as data (كتب, Form I, present marfūʿ, they m. 3+) and the tip its Iʿrāb row gives. A test checks the parse card's own lookup gives that tip. |
| `Features/More/MoreAboutSection.swift`, `MoreScreen.swift` | The How it works row, first in About, reopens the welcome. |

**The callouts** (`Features/Quiz/Guide/`)

| file | one line |
|---|---|
| `QuizGuideWording.swift` | The table: every `QuizType` gets `.callouts([steps])` or `.noCallouts(reason)`, and the card's words. |
| `QuizGuideStep.swift`, `QuizGuideStage.swift`, `QuizGuideCallout.swift`, `QuizGuidePlan.swift`, `QuizGuideNoneReason.swift`, `QuizGuideTarget.swift` | A step is `.whileAsked(callout)` or `.onceChecked(right:missed:missedWithWhyButtons:)`. The stage is asked, checked right, checked missed, or checked missed with Why? buttons. Targets are named anchors. |
| `QuizGuide.swift`, `QuizGuideShownStep.swift` | One quiz's callouts: which step shows at this stage, Next, Skip, and leaving a question. The fact is saved at the last step's Done or at Skip. |
| `QuizGuideAnchors.swift` | The anchor preference and `.quizGuideAnchor(_:)`. |
| `QuizGuideLayer.swift`, `QuizGuideSpotlight.swift`, `QuizGuideCard.swift` | The dim with an outlined hole over the target's real frame, and the card on the side with more room. The card has its bold line, sentence, `1 of 3`, Skip and Next (Done on the last step). |
| `AppModel+QuizGuide.swift`, `QuizModel+GuideStage.swift` | Starts a guide for a quiz type, and works out the stage from the question. |
| `QuizScreen.swift` (394 lines), `QuizCoverScreen.swift`, `QuizParseAnswers.swift` | The anchors, the overlay, and Continue passing a checked step. While an asked callout shows, the keyboard waits; it rises when the asked callouts clear. The previews moved out to `QuizScreenPreviews.swift` first, so QuizScreen stays under its lines. |

**Debug**

- `MoreDebugSection`: a row, Show the guides again, that calls `forgetAll()`.
- `AppRoot`: `AWZAN_GUIDES=show` documented beside AWZAN_TAB and AWZAN_QUIZ. AWZAN_TAB or AWZAN_QUIZ hold the welcome and callouts back for that launch; `AWZAN_GUIDES=show` shows them. Any other value stops the app.

**Wiring** (`58adbf53 wiring: ut-welcome`)

- `AppWording` takes over the name and tagline from `HomeWording`.
- `HomeModel.findWords(of:)` lets the welcome look up its drill's words before Start.

### When the callouts show

| quiz type | callouts | where they don't show |
|---|---|---|
| Break down the word (identify) | 3 steps, below | |
| Write the word (produce) | 3 steps, below | |
| Pick the derivative (derived) | none: one tap answers it (`.oneTapAnswersIt`) | |
| From the meaning (fromMeaning) | none: one tap answers it | |
| any | | History's question screen (it isn't the Quiz screen), the gallery, tests (the store is in memory), any launch with AWZAN_TAB / AWZAN_QUIZ unless AWZAN_GUIDES=show |

## Every sentence worded

**The welcome**

| where | the words |
|---|---|
| Wordmark | Abwab (the drawn wordmark) |
| Title | The easiest way to learn ṣarf |
| Step 1 | You see a word · يَكْتُبُونَ |
| Step 2 | You say what it is · pills: present · marfūʿ · they (m, 3+) |
| Step 3 | You see why · The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. يَكْتُبُونَ · لَنْ يَكْتُبُوا |
| Step numbers, VoiceOver | Step 1 · Step 2 · Step 3 |
| Buttons | Start my first drill · Look around first |
| Under Start, when it can't start | Home's own reason for that drill |

**More**

| row | title | subtitle |
|---|---|---|
| About, first | How it works | What a drill asks, in three steps |
| Debug, last | Show the guides again | Forgets that the welcome and each quiz's callouts were seen. The welcome shows at the next launch, the callouts at the next quiz. |

**The callouts**

| type | step | points at | bold line | sentence |
|---|---|---|---|---|
| Break down the word | 1, asked | the first parse row | Answer every row | Each row is one fact about the word. Some take more than one answer. |
| | 2, asked | Check | Then tap Check | You can change your picks until you do. |
| | 3, checked right | the answer sheet | The sheet sums it up | Tap Full table to see the word in its chart. |
| | 3, missed | the answer sheet | Drag up to see why | The sheet says what went wrong, with a tip. |
| | 3, missed, Why? buttons on | the first missed row | Tap Why? to see the mistake | It puts what you picked beside what it is. |
| Write the word | 1, asked | the prompt card | These facts describe one word | Your answer must match all of them. |
| | 2, asked | the typed field | Type it with every ḥaraka | Then tap Check. |
| | 3, checked right | the answer sheet | The sheet sums it up | Tap Full table to see the word in its chart. |
| | 3, missed | the answer sheet | See where it went wrong | The sheet marks the first letter that differs. |

The card's own words: Next · Done (last step) · Skip · `1 of 3`.

## Choices made

| what I chose | what I passed over | where |
|---|---|---|
| A screenshot launch (AWZAN_TAB or AWZAN_QUIZ) holds the guides back and saves nothing, so other units' shot scripts are unchanged. `AWZAN_GUIDES=show` overrides. | Showing the welcome on every scripted fresh install. | `AppRoot`, CHOICE |
| A step shows only at its own stage. After Check, the first checked step from the student's place shows, skipping asked steps they never passed. Before Check, a checked step waits. | Showing steps in strict order whatever the student does. | `QuizGuide`, CHOICE |
| Continue on a checked question passes its checked step, so the callout doesn't come back on every later answer. | Waiting for Done. | `QuizGuide`, CHOICE |
| The dim lets every touch through; only the card takes taps. The student can pick chips with a callout up. | A dim that blocks the quiz. | `QuizGuideLayer`, CHOICE |
| A step whose target isn't drawn shows nothing. | A card that points nowhere. | `QuizGuideLayer`, CHOICE |
| The dim is black at 50%, darker than the Why? card's, because no scrim token exists yet. | A new design token. | `QuizGuideSpotlight`, CHOICE |
| The callout table lives in the wording file, each step's target next to its two lines. | A table in the guide's code. | `QuizGuideWording`, CHOICE |
| Both welcome buttons land on Home at its root, including from More. | Returning to More after How it works. | `AppModel+Welcome`, CHOICE |
| Start my first drill goes through a Home model of its own, so it starts Sound verbs exactly as Home's Start does. | Copying Home's start. | `WelcomeModel`, CHOICE, and the FUTURE FIX below |
| The step number is the design's 28pt circle, scaled with the headline. | A fixed 28pt. | `WelcomeStepsSection`, CHOICE |
| The seen facts sit in UserDefaults beside the settings, not inside `Settings`: no screen offers them as a choice. | A field on `Settings`. | `GuidesSeen`, CHOICE |
| An unknown stored value reads as never seen. | Crashing on it. | `GuidesSeen`, CHOICE |
| The tip is named beside the word in SarfQuiz, and a test checks it matches the Iʿrāb row's own lookup. | Copying the tip's text into the app. | `IntroductionExample`, CHOICE |

**Named future fixes**

- **FUTURE FIX, a drill's start** (`WelcomeModel`): finding a drill's words and opening it belongs to `HomeModel`, and the welcome borrows it. A drill starter that both own would be its proper home.
- **FUTURE FIX, a target below the fold** (`QuizGuideLayer`): at AX5 the first parse row starts below the fold. The card shows, and the student scrolls the quiz to bring the row up (the spotlight follows). Scrolling the target into view when its step shows would save that scroll.

## Needs the owner

1. **Step 3 after a right answer.** The brief's step 3 is for a miss. I wrote one for a right answer too ("The sheet sums it up / Tap Full table to see the word in its chart."), so a student who gets the first question right still finishes the guide. Keep it, reword it, or drop it (then a right first answer ends the guide on Continue)?
2. **What the third step points at.** The Why? button and the sheet's "Drag up to see why" line are drawn inside design-system components that have no anchors. So the step points at the whole first missed row, or the whole sheet. Adding anchors inside those components would let it point at the button and the line.
3. **The keyboard waits** on Write the word while steps 1 and 2 show, so the card has room. It rises when the student passes step 2. Is that right, or should the keyboard rise at once?
4. **A *Same setup again* run** shows callouts if that type was never seen. I took the brief's "History's replay" to mean History's question screen, which has no callouts because it isn't the Quiz screen.
5. **The dim on Night** is faint against the near-black page (see `breakdown-1-dark.png`). The gold outline still marks the target. Should Night get a stronger dim, through a scrim token?
6. **The pills read "they (m, 3+)"**, the glossary's label for the doer. The mock-up may have written it differently.
7. **The title is in `.screenTitle`**, the app's screen-title style, not the mock-up's 28/34.
8. **At AX5 the card's buttons can need a scroll inside the card** once the target is scrolled up (`breakdown-1-ax5-dark.png`: the card fills the room above the row, and Skip and Next are below its fold). It works, but it's cramped. This ties to the FUTURE FIX above.
9. **Outside the listed folders**:
   - one SarfQuiz file (`IntroductionExample`), because the tip constants are internal to SarfQuiz;
   - `QuizParseAnswers` (two anchors).
10. **`agent-screen-shot.sh` doesn't mention AWZAN_GUIDES.** It's documented only in AppRoot, beside the other switches.

## Tests run

| command | result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter IntroductionExampleTests` | 3 tests passed |
| `agent-app-test.sh … -only-testing:` GuidesSeenTests, WelcomeVisitTests, AppRootLaunchGuidesTests, WelcomeModelTests, WelcomeWordingTests, QuizGuideWordingTests, QuizGuideTests, HomeWordingTests, HomeModelTests, AppModelHomeTests, AppRootLaunchQuizTests, AppRootLaunchTabTests | 63 tests in 12 suites passed (run again after the last code change) |

What the tests cover:

- **The welcome's rule:** first launch, seen, held back, from More.
- **Storage:** round trip, an unknown value, forget all, survives a new `GuidesSeen` on the same store.
- **The callout table:** every type has an entry; both tables' targets and words, step by step and stage by stage.
- **Each step showing and ending:**
  - Next walks the steps;
  - checking early goes straight to step 3;
  - Skip at every step;
  - Continue passes a checked step;
  - quitting halfway saves nothing;
  - the stage follows a real question.

**On the simulator** (Awzan Agents):

- A fresh install shows the welcome. Start my first drill opened Sound verbs with step 1 up, and the guide walked through all 3 steps.
- After Done, `guides.quiz.identify = finished` and `guides.welcome = startedFirstDrill` were saved.
- A relaunch into a Break down quiz showed no welcome and no callouts.
- Skip on Write the word's step 3 saved `skipped`.
- How it works reopened the welcome. Look around first landed on Home.
- Show the guides again cleared every `guides.*` key.
- With `guides.welcome` deleted (an update from an older build), the welcome showed again.

## Screenshots

In `docs/max/cards/ut-welcome-shots/`, the real app on the agents' simulator (iPhone 17 Pro), reset by uninstalling first.

| what | Paper | Night |
|---|---|---|
| The welcome | `welcome-light.png` | `welcome-dark.png` |
| Break down, step 1 | `breakdown-1-light.png` | `breakdown-1-dark.png` |
| Break down, step 2 | `breakdown-2-light.png` | `breakdown-2-dark.png` |
| Break down, step 3 | `breakdown-3-missed-light.png` (missed, Why? row) | `breakdown-3-right-dark.png` (right, the sheet) |
| Write the word, step 1 | `write-1-light.png` | `write-1-dark.png` |
| Write the word, step 2 | `write-2-light.png` | `write-2-dark.png` |
| Write the word, step 3 | `write-3-missed-light.png` (missed) | `write-3-right-dark.png` (right) |
| The welcome at AX5 | `welcome-ax5-light.png` | `welcome-ax5-dark.png`, `welcome-ax5-dark-end.png` (scrolled to the buttons) |
| A callout at AX5 | | `breakdown-1-ax5-dark.png` (after scrolling the row up) |
| More: How it works and Show the guides again | `more-row-light.png` | `more-row-dark.png` |

## Not checked

- **VoiceOver** wasn't listened to. The card moves focus to its bold line and is a contained element, not a modal; the welcome hides the tabs behind it.
- **Reduce Motion** wasn't turned on. The layer drops its fade when it's set, and nothing else moves.
- **Step 3 for Break down with Why? buttons off** (the sheet, "Drag up to see why") wasn't shot. The table test covers it.
- **The welcome's Start when it can't start** was tested (`aDrillThatCantStartSaysWhyAndStaysUp`), not shot: Sound verbs always has words.
- **The gallery** has no bench for the welcome or the card. Previews cover them in Paper, Night and AX5.
- **The simulator ignores `simctl ui appearance`.** Paper shots were made by writing the app's own appearance setting.
- **No whole-app test run**, as the brief asks.
