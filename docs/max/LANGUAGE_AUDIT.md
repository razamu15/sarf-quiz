# Language audit: English, transliteration and Arabic in the iOS app

Read from the code on branch main, 2026-12-07. Nothing was built or run. Every claim has a file and line. "Not traced" means I did not follow it.

**Summary**

1. The app has one label table for grammar words, `Term(english, arabic)`. Its `english` field holds transliteration for tenses, voices, iʿrāb, derived nouns and Lafīf, and real English for pronouns and quiz types (Term.swift:12-14).
2. Of 94 concepts, 29 read the same everywhere they appear (20 English only, 9 transliteration only) and none shows Arabic everywhere. 65 differ between places: 48 change the word or the language, 17 only gain or lose the Arabic (section 6).
3. Tense, form, derived noun and the doer have the most variants. Tense is written five ways: "māḍī مَاضٍ", "māḍī", "past مَاضٍ", "past (māḍī)" and "past" (section 2, rows 1 to 4).
4. English only is the largest steady group (20 concepts: row names, session kinds, tab titles). Transliteration with no Arabic appears for voices and iʿrāb in Tables, Results and History, and for ṣarf, ṣiyagh, ḥaraka and the quote sources.
5. Only one language control exists, the Full table label language (Both, English, Arabic), and it changes only the person labels on the Full table (FullTableSettingValues.swift:27-37).

## How to read this file

- E is English, T is transliteration (Latin letters for an Arabic word, such as māḍī), A is Arabic script. "E+A" means both are shown together. "A over E" means Arabic on top and English under it.
- A file name with a line is the only place to look. File names are unique in the repo; section 5 lists their folders.
- `Terms.swift` and `QuizTerms.swift` are in ios/Packages/SarfQuiz/Sources/SarfQuiz/Glossary/. They hold the central label table.
- "Tip rules" are the 196 tip texts in ios/Packages/SarfQuiz/Sources/SarfQuiz/Tips/Tables/. Counts are the number of tips whose English text contains the word.
- Hamzated and Lafīf are switched off by a developer setting today (SettingsTable.swift:35,40). They are listed because the code is written for them.
- Debug pages, the design gallery, tests and the web prototype are left out, as asked.
- A row with "n" in its heading line stands for that many concepts that behave the same way.

## 1. Inventory by concept

Columns, left to right: Practice chips (open cards); Practice pills (closed cards); Quiz prompt; Quiz answer options; Answer sheet and tips; Results; History and stats; Tables; Home and Welcome; Settings / More.

### 1.1 Question kinds

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Break down the word (identify) | mixed: Arabic present or absent | E+A "Break down the word تَحْلِيل صَرْفِي"; E+T line "You see a word — name its form, tense, iʿrāb, voice and doer." [QuizTerms.swift:13-16, QuizTerms.swift:40, PracticeQuizTypeSection.swift:58] | E+A "Break down the word تَحْلِيل صَرْفِي" [PracticeCardAnswers.swift:19] | E "Break down this word" (heading) [QuizTerms.swift:203]; E "Pick an answer in every row, then tap Check." [QuizTerms.swift:235] | — | — | E "… · Break down the word" in the score line [ResultsWording.swift:14] | E "Break down the word" in session rows and the setup line [HistoryWording.swift:51, HistoryWording.swift:140]. A one-word "Breakdown" exists [QuizTerms.swift:28]; no caller found | — | E "You see a word" (Welcome step 1) [WelcomeWording.swift:9] | — |
| Write the word (produce) | mixed: Arabic present or absent | E+A "Write the word صِيَاغَة"; E "You're given the grammar — type the Arabic." [QuizTerms.swift:13-16, QuizTerms.swift:41, PracticeQuizTypeSection.swift:58] | E+A "Write the word صِيَاغَة" [PracticeCardAnswers.swift:19] | E "Write this verb" (heading) [QuizTerms.swift:214]; E "Write the word that is all of these" [QuizWording.swift:100]; E+T "Put a ḥaraka on every letter:" [QuizTerms.swift:246]; E "Write the word is answered in Arabic, and this phone has no Arabic keyboard yet." [QuizWording.swift:352] | — | — | E "Write the word" in the score line [ResultsWording.swift:14] and in By question [QuizTerms.swift:158] | E "Write the word" [HistoryWording.swift:51, HistoryWording.swift:140] | — | — | — |
| Derived nouns (derived) | mixed: word or language differs | E+A "Derived nouns المُشْتَقَّات"; E+T "From a verb, pick its ism fāʿil, ism mafʿūl or maṣdar." [QuizTerms.swift:13-16, QuizTerms.swift:42, PracticeQuizTypeSection.swift:58] | E+A "Derived nouns المُشْتَقَّات" [PracticeCardAnswers.swift:19] | E "derivative" and "derived noun" in headings and hints: "Which derivative is this?" [QuizTerms.swift:210], "Select the type of derived noun that this word is." [QuizTerms.swift:242] | — | — | E "Derived nouns" in the score line [ResultsWording.swift:14] | E "Derived nouns" [HistoryWording.swift:51, HistoryWording.swift:140] | — | — | — |
| Match the meaning (fromMeaning) | mixed: word or language differs | E+A "Match the meaning مِنَ المَعْنَى"; E "You read an English meaning — choose the Arabic word that says it." [QuizTerms.swift:13-16, QuizTerms.swift:43, PracticeQuizTypeSection.swift:58] | E+A "Match the meaning مِنَ المَعْنَى" [PracticeCardAnswers.swift:19] | E "Which verb says this?" [QuizTerms.swift:216]; E "Tap the Arabic verb that has this meaning." [QuizTerms.swift:248] | — | — | E "Match the meaning" in the score line [ResultsWording.swift:14]; E "Pick the verb from its meaning" in By question [QuizTerms.swift:159] | E "Match the meaning" [HistoryWording.swift:51, HistoryWording.swift:140] | — | — | — |
| Pick the derivative (a kind of question the results count) | mixed: word or language differs | E chip "Pick the derivative" in the "This setup asks" block, which shows only when "Show what a setup asks" is on (default off, SettingsTable.swift:70) [QuizTerms.swift:155, PracticeSetupAsksSection.swift:61] | — | E "Which is the doer noun (ism fāʿil) of this verb?" [QuizTerms.swift:208]; E+T "Tap the correct ism fāʿil." [QuizTerms.swift:240] | — | — | E "Pick the derivative" in By question [ResultsByQuestionSection.swift:30, QuizTerms.swift:155] | E "Derivative" as a Stats row name [QuizTerms.swift:180] | — | — | — |
| Which derivative it is | E only | E chip "Which derivative it is" in the "This setup asks" block [QuizTerms.swift:156, PracticeSetupAsksSection.swift:61] | — | E "Which derivative is this?" [QuizTerms.swift:210]; E "Select the type of derived noun that this word is." [QuizTerms.swift:242] | — | — | E "Which derivative it is" in By question [ResultsByQuestionSection.swift:30, QuizTerms.swift:156] | E "Kind" as a Stats row name [QuizTerms.swift:181] | — | — | — |
| Which form it is from | E only | E chip "Which form it is from" in the "This setup asks" block [QuizTerms.swift:157, PracticeSetupAsksSection.swift:61] | — | E "Which form is this derivative from?" [QuizTerms.swift:212]; E "Select the verb form it's built on." [QuizTerms.swift:244] | — | — | E "Which form it is from" in By question [ResultsByQuestionSection.swift:30, QuizTerms.swift:157] | E "Source form", e.g. "Source form · Form VII" [QuizTerms.swift:182, StatsWording.swift:68] | — | — | — |

### 1.2 Home drills (Quick practice)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Sound verbs drill (salim) | E only | — | — | — | — | — | E "Sound verbs · Break down the word" in the score line [ResultsWording.swift:14, SessionKind+SetupName.swift:21] | E "Sound verbs" as a session title [SessionKind+SetupName.swift:21] | — | E "Sound" on the switch, "Sound verbs" read aloud [HomeQuickPracticeSection.swift:30, QuizTerms.swift:71, QuizTerms.swift:57]. The Arabic سَالِم is in the data [QuizTerms.swift:57] but no screen reads it | — |
| Weak verbs drill (mutall) | E only | — | — | — | — | — | E "Weak verbs" in the score line [ResultsWording.swift:14, SessionKind+SetupName.swift:21] | E "Weak verbs" as a session title [SessionKind+SetupName.swift:21] | — | E "Weak" on the switch, "Weak verbs" read aloud [HomeQuickPracticeSection.swift:30, QuizTerms.swift:72, QuizTerms.swift:58]. The Arabic مُعْتَلّ is in the data and unused | — |
| Mazīd fīhi drill (mazeed) | T only | — | — | — | — | — | T "Mazīd fīhi" in the score line [ResultsWording.swift:14, SessionKind+SetupName.swift:21] | T "Mazīd fīhi" as a session title [SessionKind+SetupName.swift:21] | — | T "Mazīd" on the switch, "Mazīd fīhi" read aloud [HomeQuickPracticeSection.swift:30, QuizTerms.swift:73, QuizTerms.swift:59]. The Arabic مَزِيد فِيه is in the data and unused | — |

### 1.3 Verb types (the chips Practice offers are the groups below; Hamzated and Lafīf are switched off by a developer setting today, SettingsTable.swift:35,40)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Sound (salim) | mixed: Arabic present or absent | E+A "Sound سَالِم" [PracticeVerbTypeSection.swift:55, Terms.swift:72] | E+A "Sound سَالِم"; E "All five verb types" [PracticeCardAnswers.swift:39, PracticeWording.swift:74] | — | — | — | — | E "Sound" in the setup line [HistoryWording.swift:150]; E "Sound verbs" in the left-out line [HistoryWording.swift:204] | E "Sound" in the search-row subtitle [TablesWording.swift:63] | E (the drill, row above) | — |
| Hamzated (mahmuz) | mixed: word or language differs | E+A "Hamzated مَهْمُوز" [PracticeVerbTypeSection.swift:55, Terms.swift:73] | E+A "Hamzated مَهْمُوز" [PracticeCardAnswers.swift:39] | — | — | — | — | E "Hamzated" in the setup line; E "Hamzated verbs" in the left-out line [HistoryWording.swift:150, HistoryWording.swift:204] | E "Hamzated" in the search-row subtitle [TablesWording.swift:63] | — | T "Mahmūz verbs", a developer switch [SettingsTable.swift:35] |
| Doubled (mudaaf) | mixed: word or language differs | E+A "Doubled مُضَاعَف" [PracticeVerbTypeSection.swift:55, Terms.swift:74] | E+A "Doubled مُضَاعَف" [PracticeCardAnswers.swift:39] | — | — | T "muḍāʿaf" in 4 tip rules, e.g. FormTips.swift:22; E "doubled" in 3 tip rules, e.g. DerivedFormTips.swift:16 [tip text in Tips/Tables/*.swift] | — | E "Doubled" in the setup line [HistoryWording.swift:150] | E "Doubled" in the search-row subtitle [TablesWording.swift:63] | — | — |
| Assimilated (mithal) | mixed: word or language differs | E+A "Assimilated مِثَال" [PracticeVerbTypeSection.swift:55, Terms.swift:75] | E+A "Assimilated مِثَال" [PracticeCardAnswers.swift:39] | — | — | T "mithāl" in 1 tip rule, FormTips.swift:106 [tip text in Tips/Tables/*.swift] | — | E "Assimilated" in the setup line [HistoryWording.swift:150] | E "Assimilated" in the search-row subtitle [TablesWording.swift:63] | — | — |
| Hollow (ajwaf) | mixed: word or language differs | E+A "Hollow أَجْوَف" [PracticeVerbTypeSection.swift:55, Terms.swift:76] | E+A "Hollow أَجْوَف" [PracticeCardAnswers.swift:39] | — | — | T "ajwaf" in 6 tip rules, e.g. DerivedKindTips.swift:22 [tip text in Tips/Tables/*.swift] | — | E "Hollow" in the setup line [HistoryWording.swift:150]; E "Hollow verbs" in the left-out line [HistoryWording.swift:204] | E "Hollow" in the search-row subtitle [TablesWording.swift:63] | — | — |
| Defective (naqis) | mixed: word or language differs | E+A "Defective نَاقِص" [PracticeVerbTypeSection.swift:55, Terms.swift:77] | E+A "Defective نَاقِص" [PracticeCardAnswers.swift:39] | — | — | T "nāqiṣ" in 19 tip rules, e.g. DoerTips+ItWasInMadi.swift:15 [tip text in Tips/Tables/*.swift] | — | E "Defective" in the setup line [HistoryWording.swift:150] | E "Defective" in the search-row subtitle [TablesWording.swift:63] | — | — |
| Lafīf (lafif) | mixed: Arabic present or absent | T+A "Lafīf لَفِيف" [PracticeVerbTypeSection.swift:55, Terms.swift:78] | T+A "Lafīf لَفِيف" [PracticeCardAnswers.swift:39] | — | — | — | — | T "Lafīf" in the setup line [HistoryWording.swift:150] | T "Lafīf" in the search-row subtitle [TablesWording.swift:63] | — | T "Lafīf verbs", a developer switch [SettingsTable.swift:40] |

### 1.4 Forms (I to X) and the pattern (wazn)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Form I | mixed: word or language differs | numeral+A "I مُجَرَّد" [PracticeFormSection.swift:42, Terms.swift:181] | E "Form I" or "Forms I, II, X" [PracticeCardAnswers.swift:48, PracticeWording.swift:87-100] | E "Form" row with value "I" (no Arabic) [QuizSpecPrompt.swift:62]; E pill "Form X" on the derived card [QuizDerivedRequestPrompt.swift:46] | numeral+A "I مُجَرَّد" parse chip [QuizModel+AnswerArea.swift:127]; E+A "Form I / الثلاثي المجرد" which-form option, Arabic unvowelled [QuizModel+AnswerArea.swift:154, Terms.swift:228] | E "from … · Form I" [QuizWording.swift:191]; E+T "Form II (tafʿīl) takes no bāb." is the form-fullName used for II to X [ParseQuestion.swift:91]; E "Form I" in tip rules [tip text in Tips/Tables/*.swift] | E "Form I" in miss sentences [WhatWasSaid+Answer.swift:101] | E "Form I" or "Forms I, II" in the setup line [HistoryWording.swift:146-147]; E "I" alone as a Stats map column [StatsWording+WeakSpots.swift:16]; E "Form I" in weak-spot labels [StatsWording.swift:68] | numeral+A "I فَعَلَ", the pattern of the verb being shown [FormChipsSection.swift:18, TablesModel+Chart.swift:77]; E "Form I" in the chart line [TablesWording.swift:26] | — | — |
| Forms II to X (each) (n=9) | mixed: word or language differs | numeral+A "II فَعَّلَ" … "X اِسْتَفْعَلَ"; no chip for IX [PracticeFormSection.swift:32, 42, Terms.swift:182-190] | E "Forms I, II, X"; a run of three or more is shortened, "Forms I–IV" [PracticeCardAnswers.swift:48, PracticeWording.swift:87-100] | E value "II" under row "Form" [QuizSpecPrompt.swift:62]; E pill "Form X" [QuizDerivedRequestPrompt.swift:46] | numeral+A "II فَعَّلَ" parse chip [QuizModel+AnswerArea.swift:127]; E+A "Form II / بَابُ التَّفْعِيل" which-form option, a second Arabic name for the same form [QuizModel+AnswerArea.swift:154, Terms.swift:229] | E "Form II" [QuizWording.swift:191]; E+T "Form II (tafʿīl) takes no bāb." [ParseQuestion.swift:91]; E "Form II" in tip rules [tip text in Tips/Tables/*.swift] | E "Form II" [WhatWasSaid+Answer.swift:101] | E "Forms I, II", every form listed with no shortening [HistoryWording.swift:146-147]; E "II" as a Stats map column [StatsWording+WeakSpots.swift:16] | numeral+A "II فَعَّلَ" chip [FormChipsSection.swift:18]; E "Form II" in the chart line [TablesWording.swift:26]; numeral+A Compare chip [TablesCompareLabels.swift:56-58] | — | — |
| Wazn (the word for a form's pattern) | mixed: word or language differs | — | — | — | — | E "patterns" in one tip rule DerivedFormTips.swift:60 | — | — | T+A "Wazn فَعَلَ" Compare preset and chip [TablesCompareWording.swift:131, TablesCompareLabels.swift:48]. On the form chips the same pattern shows with no label | — | — |

### 1.5 Tenses

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Past (madi) | mixed: word or language differs | T+A "māḍī مَاضٍ" [PracticeChartScopeSection.swift:56, Terms.swift:16]; T inside "Tick māḍī or muḍāriʿ to choose a voice." [PracticeWording.swift:129] | T "māḍī" [PracticeCardAnswers.swift:64] | E+A "Tense  past مَاضٍ" [QuizSpecPrompt.swift:63, Terms.swift:31] | E+A "past مَاضٍ" parse chip [QuizModel+AnswerArea.swift:128] | E+A "مَاضٍ / past" fact [FeedbackFact+Terms.swift:19]; T "māḍī" in 27 tip rules, e.g. TenseTips.swift:23; E "past" in FromMeaningTips.swift:18 | E+T "past (māḍī)" in miss sentences [WhatWasSaid+Answer.swift:102] | T "māḍī" in the setup line [HistoryWording.swift:164]; T in the Full table chart label "Form I · māḍī · maʿrūf" [QuizWording.swift:292]; T in Stats "whereFrom" [StatsWording.swift:215] | T+A "māḍī مَاضٍ" tense row [TablesSegments.swift:12]; T in the chart line [TablesWording.swift:26]; T+A Compare chip [TablesCompareLabels.swift:66] | — | — |
| Present (mudari) | mixed: word or language differs | T+A "muḍāriʿ مُضَارِع" [PracticeChartScopeSection.swift:56, Terms.swift:17]; T in "Tick muḍāriʿ to choose iʿrāb." and "Select which endings of the muḍāriʿ you want to include." [PracticeWording.swift:127, 122] | T "muḍāriʿ" [PracticeCardAnswers.swift:64] | E+A "Tense  present مُضَارِع" [QuizSpecPrompt.swift:63, Terms.swift:32] | E+A "present مُضَارِع" parse chip [QuizModel+AnswerArea.swift:128] | E+A "مُضَارِع / present" fact [FeedbackFact+Terms.swift:19]; T "muḍāriʿ" in 33 tip rules, e.g. TenseTips.swift:9; E "present" in FromMeaningTips.swift:18 | E+T "present (muḍāriʿ)" in miss sentences [WhatWasSaid+Answer.swift:102] | T "muḍāriʿ" in the setup line [HistoryWording.swift:164]; T in the chart label [QuizWording.swift:295] | T+A "muḍāriʿ مُضَارِع" tense row [TablesSegments.swift:12]; T in the chart line [TablesWording.swift:26]; T in "Only the muḍāriʿ has a … chart." [TablesCompareWording.swift:94] | E "present" on a Welcome pill, no Arabic [WelcomeExample.swift:35, WelcomeStepsSection.swift:27] | — |
| Command (amr) | mixed: word or language differs | T+A "amr أَمْر" [PracticeChartScopeSection.swift:56, Terms.swift:18] | T "amr" [PracticeCardAnswers.swift:64] | E+A "Tense  command أَمْر" [QuizSpecPrompt.swift:63, Terms.swift:33] | E+A "command أَمْر" parse chip [QuizModel+AnswerArea.swift:128] | E+A "أَمْر / command" fact [FeedbackFact+Terms.swift:19]; T "amr" in 22 tip rules, e.g. TenseTips.swift:36 [tip text in Tips/Tables/*.swift]; E "command" in FromMeaningTips.swift:24 | E+T "command (amr)" in miss sentences [WhatWasSaid+Answer.swift:102] | T "amr" in the setup line [HistoryWording.swift:164]; T in the chart label "Form II · amr" [QuizWording.swift:298] | T+A "amr أَمْر" tense row [TablesSegments.swift:12]; T in "The amr has neither voice nor iʿrāb." [TablesWording.swift:94] and "The amr has no majhūl chart." [TablesCompareWording.swift:96] | — | — |

### 1.6 Voice

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Active (maʿrūf) and passive (majhūl) — one row for both (n=2) | mixed: Arabic present or absent | T+A "maʿrūf مَعْرُوف", "majhūl مَجْهُول" [PracticeChartScopeSection.swift:96, Terms.swift:45-46]; Practice setup block says "always maʿrūf" [PracticeSetupAsksWording.swift:26] | T "maʿrūf", "majhūl" [PracticeCardAnswers.swift:67] | T+A "Voice  maʿrūf مَعْرُوف" [QuizSpecPrompt.swift:68, Terms.swift:45-46] | T+A parse chip [QuizModel+AnswerArea.swift:130] | T+A "مَعْرُوف / maʿrūf" fact [FeedbackFact+Terms.swift:26]; T "maʿrūf" 7 times and "majhūl" 13 times in tip rules, e.g. VoiceTips.swift:28 [tip text in Tips/Tables/*.swift] | T "maʿrūf" / "majhūl" in miss sentences [WhatWasSaid+Answer.swift:104] | T in the setup line [HistoryWording.swift:166]; T in the chart label [QuizWording.swift:292] | T only "maʿrūf", "majhūl" (no Arabic) voice row, majhūl struck through with "خَرَجَ has no majhūl. It is intransitive." when the verb has no passive [TablesSegments.swift:19, TablesWording.swift:85]; T only Compare chip [TablesCompareLabels.swift:71-73] | — | — |

### 1.7 Iʿrāb (mood)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Marfūʿ, manṣūb, majzūm — one row for the three (n=3) | mixed: Arabic present or absent | T+A "marfūʿ مَرْفُوع", "manṣūb مَنْصُوب", "majzūm مَجْزُوم" [PracticeChartScopeSection.swift:75, Terms.swift:57-59]; Practice setup block "muḍāriʿ always marfūʿ" [PracticeSetupAsksWording.swift:28] | T "marfūʿ" … [PracticeCardAnswers.swift:71] | T+A "Iʿrāb  marfūʿ مَرْفُوع" [QuizSpecPrompt.swift:73] | T+A parse chip [QuizModel+AnswerArea.swift:129, QuizTerms.swift:112-114] | T+A "مَرْفُوع / marfūʿ" fact [FeedbackFact+Terms.swift:33]; T in 13 / 11 / 22 tip rules, e.g. IrabTips.swift:41 [tip text in Tips/Tables/*.swift] | T in miss sentences [WhatWasSaid+Answer.swift:103] | T in the setup line [HistoryWording.swift:169]; T in the chart label [QuizWording.swift:295] | T only Iʿrāb row [TablesSegments.swift:25]; T only Compare chip [TablesCompareLabels.swift:79]; T in "Only the muḍāriʿ has a manṣūb chart." [TablesCompareWording.swift:94] | T "marfūʿ" on a Welcome pill, no Arabic [WelcomeExample.swift:35] | — |
| Mabnī (fixed ending) | mixed: Arabic present or absent | — | — | — | T+A "mabnī — no iʿrāb مَبْنِيّ" parse chip [QuizModel+AnswerArea.swift:129, QuizTerms.swift:115] | T+A "مَبْنِيّ / mabnī — no iʿrāb" fact [FeedbackFact+Terms.swift:33]; T "mabnī" in 4 tip rules, e.g. IrabTips.swift:15 [tip text in Tips/Tables/*.swift] | T "mabnī — no iʿrāb" in miss sentences [WhatWasSaid+Answer.swift:103] | — | — | — | — |

### 1.8 Pronoun (doer), person, gender, number

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Pronoun (the 14 doer slots, e.g. he هُوَ, you two (m) أَنْتُمَا) (n=14) | mixed: word or language differs | — | — | E+A "Doer  he هُوَ" fact on the write-the-word card [QuizSpecPrompt.swift:75, Terms.swift:97-110] | E+A "he هُوَ" chip in the Who the doer can be row [QuizModel+AnswerArea.swift:131] | A over E fact "هُوَ / he" [FeedbackFact+Terms.swift:40]; Full table peek rows: A only (pronoun in the cell) [QuizPeekModel.swift:55] | E "he", "you (m)" in miss sentences [WhatWasSaid+Answer.swift:105] | A only in the Stats pronoun chart squares [StatsWording+WeakSpots.swift:60]; E only when read aloud [StatsWording.swift:142,145]; E+T+A line "Form I · muḍāriʿ · هِيَ" under a mistake card [StatsWording.swift:215] | E over A row "he هُوَ" [TablesWording.swift:74]; A over E hint "هُوَ / he" in the Compare table [TablesCompareLabels.swift:20-21] | — | E "Pronoun" and E "Gender, person, number" as the two choices of "Ask the doer by" [SettingValues.swift:65-66, SettingsTable.swift:62] |
| Person (1st, 2nd, 3rd) (n=3) | mixed: word or language differs | — | — | — | E+A "3rd غَائِب" chip, when the doer is asked by gender, person, number [QuizModel+AnswerArea.swift:133, Terms.swift:141-143] | The answer sheet builds no person fact (its facts come from the pronoun, FeedbackFact+Terms.swift:39-40); Full table peek row labels, A over E "غَائِب 3rd" [QuizWording.swift:323-325]; E "1st", "2nd", "3rd" in 2, 3 and 2 tip rules [tip text in Tips/Tables/*.swift] | E "3rd" in miss sentences [WhatWasSaid+Answer.swift:107] | E "3rd m", "3rd f", "2nd m", "2nd f", "1st" as the Stats chart row labels [StatsWording.swift:122-126] | — | — | E "Both", "English", "Arabic" choose the language of the Full table person labels [FullTableSettingValues.swift:34-36, SettingsTable.swift:98] |
| Gender (masculine, feminine) (n=2) | mixed: word or language differs | — | — | — | E+A "masculine مُذَكَّر" chip [QuizModel+AnswerArea.swift:132, Terms.swift:126-127] | The answer sheet builds no gender fact (FeedbackFact+Terms.swift:39-40); Full table peek: E marks "m" and "f" only [QuizWording.swift:326-327]; E "masculine" in 5 and "feminine" in 3 tip rules [tip text in Tips/Tables/*.swift] | E "masculine" in miss sentences [WhatWasSaid+Answer.swift:106] | E "3rd m" in the Stats chart rows [StatsWording.swift:122-125] | — | — | E "m / f", "Colour", "Stripe", "None" as the Full table gender setting [FullTableSettingValues.swift:54-57] |
| Number (singular, dual, plural) (n=3) | mixed: word or language differs | — | — | — | E+A "singular مُفْرَد" chip [QuizModel+AnswerArea.swift:134, Terms.swift:158-160] | The answer sheet builds no number fact (FeedbackFact+Terms.swift:39-40); Full table peek column heads, A over E "مُفْرَد one", "مُثَنًّى two", "جَمْع three +" [QuizWording.swift:312-314]; E "singular" in 4, "dual" in 4, "plural" in 5 tip rules [tip text in Tips/Tables/*.swift] | E "singular" in miss sentences [WhatWasSaid+Answer.swift:108] | E "singular", "dual", "plural" as the Stats chart column heads [StatsWording.swift:112-114] | — | — | — |

### 1.9 Derived nouns (ism fāʿil, ism mafʿūl, maṣdar)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| The three derived noun types — one row for the three (n=3) | mixed: word or language differs | — | — | E+A pill "doer noun اسْم فَاعِل" [QuizDerivedRequestPrompt.swift:47]; E+T heading "Which is the doer noun (ism fāʿil) of this verb?" [QuizTerms.swift:208]; T hint "Tap the correct ism fāʿil." [QuizTerms.swift:240] | T+A "ism fāʿil اسْم فَاعِل" option when the question is which derivative it is [QuizModel+AnswerArea.swift:153, Terms.swift:251-253] | E+A fact "doer noun / اسْم فَاعِل" [FeedbackFact+Terms.swift:61, Terms.swift:265-267]; T "ism fāʿil" 3 tip rules, "ism mafʿūl" 3, "maṣdar" 4; no tip says "doer noun" [tip text in Tips/Tables/*.swift] | E+T "doer noun (ism fāʿil)" in miss sentences [WhatWasSaid+Answer.swift:100] | E+T "doer noun (ism fāʿil)" in the Stats mistake sentences [WhatWasSaid+Answer.swift:100]; the History question screen redraws the options as T+A [QuizModel+AnswerArea.swift:153] | — | — | T "ism fāʿil" in the "This setup asks" block when a noun is the fixed value [PracticeSetupAsksWording.swift:52]; T "ism fāʿil, ism mafʿūl or maṣdar" in the Practice card line [QuizTerms.swift:42] |

### 1.10 Row names and other grammar words in labels and sentences

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Form (the row name) | E only | E "Form" [PracticeWording.swift:114] | — | E "Form" fact label [QuizSpecPrompt.swift:62, QuizTerms.swift:88] | E "Form" row label [QuizTerms.swift:88 via QuizModel+AnswerArea.swift:32] | E "Form" in the line naming the rows missed [QuizTerms.swift:88] | E "Form" By question row [QuizTerms.swift:147] | — | E "Form" [FormChipsSection.swift:14]; E "Form" in the Compare editor [TablesCompareEditorSection.swift:20] | — | — |
| Tense (the row name) | E only | E "Tense" [PracticeWording.swift:119] | — | E "Tense" [QuizSpecPrompt.swift:63, QuizTerms.swift:89] | E "Tense" row label [QuizTerms.swift:89] | E "Tense" [QuizTerms.swift:89] | E "Tense" By question row [QuizTerms.swift:148] | — | E "Tense" [ChartPickersSection.swift:19]; E "Tense" [TablesCompareWording.swift:129, TablesCompareEditorSection.swift:25] | — | — |
| Iʿrāb (the row name) | mixed: Arabic present or absent | T "Iʿrāb" [PracticeWording.swift:121]; T "iʿrāb" in "Choose which tenses, voices and iʿrāb to include." [PracticeWording.swift:41] and "No iʿrāb ticked" [PracticeWording.swift:59] | — | T "Iʿrāb" fact label [QuizSpecPrompt.swift:73, QuizTerms.swift:90] | T "Iʿrāb" row label [QuizTerms.swift:90] | T "Iʿrāb" [QuizTerms.swift:90]; E "mood" in 1 tip rule [tip text in Tips/Tables/*.swift] | T "Iʿrāb" By question row [QuizTerms.swift:149] | T "iʿrāb “marfūʿ”" in a saved setup line [HistoryWording.swift:208] | T "Iʿrāb" [ChartPickersSection.swift:32]; T "Iʿrāb" [TablesCompareWording.swift:128, TablesCompareEditorSection.swift:38]; T "iʿrāb" in "The amr has neither voice nor iʿrāb." [TablesWording.swift:94] | — | — |
| Voice (the row name) | E only | E "Voice" [PracticeWording.swift:123] | — | E "Voice" [QuizSpecPrompt.swift:68, QuizTerms.swift:91] | E "Voice" row label [QuizTerms.swift:91] | E "Voice" [QuizTerms.swift:91] | E "Voice" By question row [QuizTerms.swift:150] | E "Voice" short label, read aloud for a map cell [StatsWording.swift:100, QuizTerms.swift:175] | E "Voice" [ChartPickersSection.swift:23]; E "Voice" [TablesCompareWording.swift:127, TablesCompareEditorSection.swift:31] | — | — |
| Who the doer can be / Doer | mixed: word or language differs | — | E "Who the doer can be" in the "This setup asks" block [QuizTerms.swift:151, via PracticeSetupAsksSection.swift:61]; E "Doer" when the line is short [QuizTerms.swift:176] | E "Doer" fact label [QuizWording.swift:107] | E "Who the doer can be" row label [QuizTerms.swift:92] | E "Who the doer can be" in the line naming the rows missed [QuizTerms.swift:92] | E "Who the doer can be" By question row [QuizTerms.swift:151] | E "Who the doer is" heading of the Stats pronoun chart [StatsWording.swift:110] | — | — | E "Ask the doer by" [SettingsTable.swift:62] |
| Gender, Person, Number (the row names) (n=3) | E only | — | E "Gender", "Person", "Number" short labels [QuizTerms.swift:177-179] | E [QuizTerms.swift:93-95] | E row labels [QuizTerms.swift:93-95] | E [QuizTerms.swift:93-95] | E By question rows [QuizTerms.swift:152-154] | — | — | — | E "Gender", the name of the Full table gender-mark setting [SettingsTable.swift:105] |
| Ḥaraka, ḥarakāt (the short vowel marks) | T only | — | — | T "Put a ḥaraka on every letter:" [QuizTerms.swift:246] | T "Type it with its ḥarakāt" placeholder [QuizWording.swift:340] | T "Type it with every ḥaraka" in the guide [QuizGuideWording.swift:45]; T fatḥa/kasra/ḍamma/sukūn in 30 / 13 / 16 / 9 tip rules [tip text in Tips/Tables/*.swift] | — | — | — | — | — |
| Bāb (the vowel pattern of a Form I verb) (n=6) | mixed: Arabic present or absent | — | — | — | — | T+A "fatḥa / ḍamma  نَصَرَ يَنْصُرُ" fact [FeedbackFact+Terms.swift:47, Terms.swift:281-286]; E+T "Form II (tafʿīl) takes no bāb." [ParseQuestion.swift:91]; E "It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma." [QuizWording.swift:201, QuizModel+SheetFacts.swift:28] | — | — | — | — | — |
| Ṣiyagh (the forms of one chart) | T only | — | — | — | — | — | — | — | T "14 ṣiyagh" in the chart line [TablesWording.swift:33] | — | — |
| Ṣarf (the subject) | T only | T "Build a quiz on exactly the ṣarf you want to practise." [PracticeWording.swift:17] | — | — | — | — | — | — | — | T "The easiest way to learn ṣarf" [AppWording.swift:15] | — |

### 1.11 Other groups (session kinds, tabs, quote sources, settings)

| Concept | Bucket | Practice chips (open cards) | Practice pills (closed cards) | Quiz prompt | Quiz answer options | Answer sheet and tips | Results | History and stats | Tables | Home and Welcome | Settings / More |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Session kinds: Custom setup, Endless, Same setup again, Your misses again, Weak spot drill (n=5) | E only | — | — | — | — | — | E "Custom setup · Break down the word" in the score line [SessionKind+SetupName.swift:22-26, ResultsWording.swift:14] | E in session rows and headers [SessionKind+SetupName.swift:22-26] | — | — | — |
| Tab titles: Home, Practice, Tables, More (n=4) | E only | — | — | — | — | — | — | — | — | E tab bar titles [AppTab.swift:16-19]; screen title "Practice" [PracticeWording.swift:15], "More" [MoreWording.swift:75] | — |
| App name | T only | — | — | — | — | — | — | — | — | T "Abwab" [AppWording.swift:12]; the wordmark image (AbwabWordmark.imageset) was not read | — |
| Quote source kinds: Qurʾān, Ḥadīth, Athar, Said by (n=4) | T only | — | — | — | — | — | — | — | — | T "Qurʾān", "Ḥadīth", "Athar" and E "Said by" printed before the source [HomeWording.swift:79-82] | — |
| Full table language setting (the only place a language is chosen) | E only | — | — | — | — | — | — | — | — | — | E "Label language: Both / English / Arabic"; it changes only the person labels on the Full table [FullTableSettingValues.swift:27-37, ParadigmGridLabelling.swift:24-31] |

## 2. Inconsistencies

One row each. The variants are exact. The last column lists the places.

| # | Concept | Variants | Where |
|---|---|---|---|
| 1 | Tense: māḍī (past) | T+A "māḍī مَاضٍ"; T "māḍī"; E+A "past مَاضٍ"; E+T "past (māḍī)"; T inside sentences; E "past" in one tip | Practice chips PracticeChartScopeSection.swift:56; Practice pills PracticeCardAnswers.swift:64; quiz prompt QuizSpecPrompt.swift:63; parse chip QuizModel+AnswerArea.swift:128; answer sheet FeedbackFact+Terms.swift:19; Results WhatWasSaid+Answer.swift:102; Tables TablesSegments.swift:12; setup line HistoryWording.swift:164; tip FromMeaningTips.swift:18 |
| 2 | Tense: muḍāriʿ (present) and amr (command) | Same five variants as māḍī. The Welcome screen shows "present" with no Arabic. | WelcomeExample.swift:35; the rows above |
| 3 | Tense translation | "past", "present", "command" exist only as `Tense.translation`. Practice and Tables never use them; the quiz and Results always do. | Terms.swift:29-35; used by QuizModel+AnswerArea.swift:128, QuizSpecPrompt.swift:63, FeedbackFact+Terms.swift:19, WhatWasSaid+Answer.swift:102 |
| 4 | Same quiz, tense seen twice | On the question card the tense reads "past مَاضٍ". On the Full table peek and the chart label it reads "māḍī". | QuizSpecPrompt.swift:63 and QuizWording.swift:292 |
| 5 | Voice (maʿrūf, majhūl) | T+A in Practice, quiz and answer sheet; T only in Practice pills, Tables voice row, Compare chip, Results and History. | PracticeChartScopeSection.swift:96; PracticeCardAnswers.swift:67; TablesSegments.swift:19; TablesCompareLabels.swift:71-73; WhatWasSaid+Answer.swift:104 |
| 6 | Iʿrāb (the row name) | The word "Iʿrāb" is typed as a plain literal in four more production files besides the glossary, and a fifth in preview data; "Mood" is the internal name and shows nowhere except one tip ("mood"). | QuizTerms.swift:90,149,174; PracticeWording.swift:121; ChartPickersSection.swift:32; TablesCompareWording.swift:128; TablesCompareEditorSection.swift:38; QuizParseAnswers.swift:93 (preview data) |
| 7 | Iʿrāb states (marfūʿ, manṣūb, majzūm) | T+A on chips, quiz and answer sheet; T only on Practice pills, Tables, Results, History, Welcome. | PracticeChartScopeSection.swift:75; PracticeCardAnswers.swift:71; TablesSegments.swift:25; WhatWasSaid+Answer.swift:103; WelcomeExample.swift:35 |
| 8 | Verb type: Doubled | E+A "Doubled مُضَاعَف" in Practice; E "Doubled" in setup lines; T "muḍāʿaf" in 4 tips; E "doubled" in 3 tips | Terms.swift:74; HistoryWording.swift:150; FormTips.swift:22; DerivedFormTips.swift |
| 9 | Verb type: Hollow, Defective, Assimilated | E+A in Practice; E in setup lines; T "ajwaf" (6 tips), "nāqiṣ" (19), "mithāl" (1) in tips. No tip says Hollow, Defective or Assimilated. | Terms.swift:75-77; DoerTips+ItWasInMadi.swift:15; DerivedKindTips.swift:22; FormTips.swift:106 |
| 10 | Verb type: Hamzated | E+A "Hamzated مَهْمُوز" in Practice; T "Mahmūz verbs" in the developer switch | Terms.swift:73; SettingsTable.swift:35 |
| 11 | Verb type: Sound, Weak, Mazīd | Home: E "Sound", "Weak" and T "Mazīd" on the switch; "Sound verbs", "Weak verbs", "Mazīd fīhi" aloud. Practice has no "Weak" or "Mazīd" chip; it has six other types. The Arabic of the three Home drills is in the data and no screen shows it. | QuizTerms.swift:57-59,71-73; HomeQuickPracticeSection.swift:30; Terms.swift:72-78 |
| 12 | Form I has three Arabic names | "مُجَرَّد" on chips and the parse chip; "الثلاثي المجرد" on the which-form option; "فَعَلَ" (the verb's own pattern) on the Tables chip | Terms.swift:181 and :228; TablesModel+Chart.swift:77 |
| 13 | Form II to X have two Arabic names | Chips show the pattern "فَعَّلَ"; the which-form option and the answer sheet show "بَابُ التَّفْعِيل". The English beside them is "Form II" in both. | Terms.swift:182 and :229; QuizModel+AnswerArea.swift:127 and :154; FeedbackFact+Terms.swift:12 |
| 14 | Form name | Numeral alone "II" (Practice, Stats map); "Form II" (pills, sheet, setup line, Tables line); "Form II (tafʿīl)" (one note); bare "I" in the "This setup asks" block (PracticeSetupAsksWording.swift:46); "Forms I, II, III, IV" in History but "Forms I–IV" in Practice pills | PracticeFormSection.swift:42; Terms.swift:204-213; ParseQuestion.swift:91; HistoryWording.swift:146-147; PracticeWording.swift:87-100; StatsWording+WeakSpots.swift:16 |
| 15 | Derived noun type | T+A "ism fāʿil اسْم فَاعِل" (option); E+A "doer noun اسْم فَاعِل" (prompt pill, answer sheet); E+T "doer noun (ism fāʿil)" (ask, Results); T "ism fāʿil" (hint, tips, setup asks); E "derivative", "derived noun", "Derivative" (asks, labels) | QuizModel+AnswerArea.swift:153; QuizDerivedRequestPrompt.swift:47; FeedbackFact+Terms.swift:61; QuizTerms.swift:208,240,242,155,180 |
| 16 | Name of the derived question kinds | "Derived nouns" (card), "Pick the derivative", "Which derivative it is", "Which form it is from", "Derivative", "Kind", "Source form" | QuizTerms.swift:15,155-157,180-182 |
| 17 | Name of "Match the meaning" | "Match the meaning" (card, score line); "Pick the verb from its meaning" (By question); "Meaning" (short label); "Which verb says this?" (ask) | QuizTerms.swift:16,159,184,216 |
| 18 | Quiz type: Arabic name | Practice cards show E+A ("Write the word صِيَاغَة"). Every other screen shows English only. The Arabic is in `QuizType.term` and no other screen reads it. | PracticeCardAnswers.swift:19; QuizTerms.swift:13-16; ResultsWording.swift:14; HistoryWording.swift:51 |
| 19 | The doer | "Who the doer can be" (row, By question, setup asks); "Doer" (fact label, short label); "Who the doer is" (Stats); "Ask the doer by" (setting); "Pronoun" and "Gender, person, number" (setting choices) | QuizTerms.swift:92,151,176; QuizWording.swift:107; StatsWording.swift:110; SettingsTable.swift:62; SettingValues.swift:65-66 |
| 20 | Pronoun | E+A chip "he هُوَ"; A only in the Stats chart squares; A over E in the Compare table; E over A in the Tables list; E only in Results and in aloud text | QuizModel+AnswerArea.swift:131; StatsWording+WeakSpots.swift:60; TablesCompareLabels.swift:20-21; TablesWording.swift:74; WhatWasSaid+Answer.swift:105 |
| 21 | One line with three languages | The line under a mistake card reads "Form I · muḍāriʿ · هِيَ": E, T and A in one line | StatsWording.swift:214-216 |
| 22 | Number words | Chips "singular مُفْرَد"; Full table heads "one / two / three +" with the Arabic; Stats chart heads "singular / dual / plural" in English only | QuizModel+AnswerArea.swift:134; QuizWording.swift:312-314; StatsWording.swift:112-114 |
| 23 | Gender | Chips "masculine مُذَكَّر"; Full table marks "m" and "f", always English, and the Full table language setting does not touch them; Stats rows "3rd m" | QuizModel+AnswerArea.swift:132; QuizWording.swift:326-327 (its comment says the marks stay English); StatsWording.swift:122-126 |
| 24 | Wazn | T+A "Wazn فَعَلَ" in Compare only. Practice and Tables show the same pattern on the form chips with no label. One tip says "patterns". | TablesCompareWording.swift:131; TablesCompareLabels.swift:48; PracticeFormSection.swift:42; DerivedFormTips.swift:60 |
| 25 | Practice chip against Practice pill | A tick on a chip such as "māḍī مَاضٍ" or "II فَعَّلَ" closes into the pill "māḍī" or "Forms I, II, X". Verb types keep their Arabic on the pill; tenses, voices, iʿrāb and forms lose it. | PracticeChartScopeSection.swift:56; PracticeCardAnswers.swift:39,48,64 |

Not an inconsistency: the transliteration marks are the same everywhere I looked (ʿ U+02BF for ʿayn, ʾ U+02BE for hamza, as in "Qurʾān"). I did not check every tip.

## 3. English or transliteration with no Arabic

### 3.1 Domain terms

| Term | Form | Where | File:line |
|---|---|---|---|
| Tenses (māḍī, muḍāriʿ, amr) | T | Practice pills, Tables chart line, setup lines, Full table chart label, Stats line | PracticeCardAnswers.swift:64; TablesWording.swift:26; HistoryWording.swift:164; QuizWording.swift:292; StatsWording.swift:215 |
| Tenses as translation (past, present, command) | E | Welcome pills; the "present" pill has no Arabic | WelcomeExample.swift:35 |
| Voices (maʿrūf, majhūl) | T | Practice pills, Tables voice row, Compare chip, Results, History | PracticeCardAnswers.swift:67; TablesSegments.swift:19; TablesCompareLabels.swift:71-73; WhatWasSaid+Answer.swift:104 |
| Iʿrāb states (marfūʿ, manṣūb, majzūm) | T | Practice pills, Tables row, Compare chip, Results, History, Welcome, Practice setup asks | PracticeCardAnswers.swift:71; TablesSegments.swift:25; WhatWasSaid+Answer.swift:103; PracticeSetupAsksWording.swift:26-28 |
| Iʿrāb (row name) | T | Every screen that names the row | QuizTerms.swift:90,149,174 |
| Form (numeral or "Form II") | E | Practice pills, setup lines, Stats map, Results, Tables line, sheet | PracticeWording.swift:87-100; HistoryWording.swift:146-147; StatsWording+WeakSpots.swift:16 |
| Verb types: Sound, Hamzated, Doubled, Assimilated, Hollow, Defective | E | Setup lines, left-out line, Tables search row | HistoryWording.swift:150,204; TablesWording.swift:63 |
| Verb types: Lafīf | T | Setup line, Tables search row | HistoryWording.swift:150; TablesWording.swift:63 |
| Home drills: Sound, Weak, Mazīd fīhi | E, T | Home switch, session titles, Results score line | HomeQuickPracticeSection.swift:30; SessionKind+SetupName.swift:21 |
| Quiz types (Break down the word, ...) | E | Quiz heading, Results, History, Home | QuizTerms.swift:203; ResultsWording.swift:14; HistoryWording.swift:51 |
| Derived noun types | T or E | Quiz hint (T), Results and Stats sentences (E+T), setup asks (T) | QuizTerms.swift:240; WhatWasSaid+Answer.swift:100; PracticeSetupAsksWording.swift:52 |
| Person (1st, 2nd, 3rd), gender, number | E | Results sentences, Stats chart labels, Full table marks, tips | WhatWasSaid+Answer.swift:106-108; StatsWording.swift:112-126; QuizWording.swift:326-327 |
| Bāb vowels (fatḥa / ḍamma) | T | Beside the example verbs in the answer sheet; in 30 tips (fatḥa) | Terms.swift:281-286 |
| Ṣiyagh | T | Tables chart line "14 ṣiyagh" | TablesWording.swift:33 |
| Ṣarf | T | Practice line, app tagline | PracticeWording.swift:17; AppWording.swift:15 |
| Ḥaraka, ḥarakāt | T | Typed-answer hint, placeholder, guide step | QuizTerms.swift:246; QuizWording.swift:340; QuizGuideWording.swift:45 |
| Quote sources: Qurʾān, Ḥadīth, Athar | T | Home quote | HomeWording.swift:79-81 |
| Wazn (inside a tip) | E | One tip says "patterns" | DerivedFormTips.swift:60 |

### 3.2 Interface text

These are the plain English strings that carry no grammar word. The counts are approximate: they are the string literals in each screen's wording files, with short identifiers dropped. Counts of those that hold transliteration are in the last column. Arabic in these files is nearly absent.

| Screen | Wording files | String literals (approx.) | With transliteration | With Arabic | Examples |
|---|---|---|---|---|---|
| Home and tabs | HomeWording.swift, AppWording.swift, AppTab.swift | 19 | 3 | 0 | "Quick practice", "Pick a set of verbs, then press Start." HomeWording.swift:12-13; tab titles AppTab.swift:16-19 |
| Practice | PracticeWording.swift, PracticeSetupAsksWording.swift | 55 | 7 | 0 | "What kind of question", "Which verbs", "Which charts" PracticeWording.swift:26-28 |
| Quiz | QuizWording.swift, QuizGuideWording.swift | 87 | 3 | 6 | "End quiz", "Quit" QuizWording.swift:63,70 |
| Results | ResultsWording.swift, ResultsCopy.swift | 18 | 0 | 0 | "Done", "Same setup again" ResultsWording.swift:102-104; "By question" ResultsCopy.swift:26 |
| History | HistoryWording.swift, HistoryCopy.swift, HistorySessionModel+Wording.swift | 51 | 1 | 0 | "Session" HistoryCopy.swift:58 |
| Stats | StatsWording*.swift, StatsAndHistoryCopy.swift | 68 | 0 | 1 | "Who the doer is", "% right, by pronoun" StatsWording.swift:110-111 |
| Tables | TablesWording.swift, TablesCompareWording.swift | 49 | 8 | 1 | "Next form" TablesCompareWording.swift:130 |
| More | MoreWording.swift | 24 | 0 | 0 | "Study", "Full table", "About", "Your data" MoreWording.swift:78-82 |
| Welcome | WelcomeWording.swift | 8 | 0 | 0 | "You see a word" WelcomeWording.swift:9 |
| Settings | SettingsTable.swift, SettingValues.swift, FullTableSettingValues.swift | 31 | 2 | 0 | "Appearance", "Default quiz length" SettingsTable.swift:46,53; "Why? buttons" :82 |

The VoiceOver and accessibility strings were not read in full. Where I saw one it is cited in section 1 (for example ComparisonPronounCell.swift:5-6,31 drops the English hint at accessibility sizes).

## 4. Arabic with no English or transliteration (labels only, not quiz content)

| Place | What shows | File:line |
|---|---|---|
| Stats pronoun chart squares | The pronoun in Arabic only, with a percentage. The row label and column head beside it are English. | StatsWording+WeakSpots.swift:60; StatsWording.swift:112-114,122-126 |
| Full table peek cells | The pronoun in Arabic only, inside the cell | QuizPeekModel.swift:55 |
| Compare verb chip | A verb chosen from the lexicon shows only its Arabic word | TablesCompareLabels.swift:49 |
| Compare pronoun cell at large text sizes | The English hint is dropped at accessibility sizes, leaving the Arabic alone | ComparisonPronounCell.swift:5-6,31 |
| Full table person labels, language "Arabic" | "غَائِب" with no "3rd" | ParadigmGridLabelling.swift:29-30; FullTableSettingValues.swift:36 |
| Line under a mistake card | The pronoun slot in Arabic inside an English line | StatsWording.swift:215 |

## 5. How labels are held in code

### 5.1 Types that hold an English half and an Arabic half

| Type | Fields | Which are optional | File:line |
|---|---|---|---|
| Term | english, arabic | neither | Term.swift:12-14 |
| ChipLabel | numeral, english, arabic | all three | Chip.swift:15-21 |
| PillLabel | english, arabic | arabic | PillLabel.swift:11-15 |
| PromptFact | label, english, arabic | arabic | PromptFact.swift:12-18 |
| PromptPill | english, arabic | arabic | PromptCard.swift:15-17 |
| AnswerSheetFact | arabic, english | both | AnswerSheetFact.swift:10-12 |
| FeedbackFact (saved with history) | kind, arabic, english | both | FeedbackFact.swift:11-14 |
| Segment | english, arabic, spokenName | arabic, spokenName | SegmentedRow.swift:16-25 |
| ParadigmGridColumnHead, ParadigmGridPersonLabel | arabic, english | neither | ParadigmGridColumnHead.swift:12-14; ParadigmGridPersonLabel.swift:10-12 |
| ParadigmRow | english, arabic, word | neither | ParadigmList.swift:9-15 |
| ComparisonRow | pronoun (Arabic), pronounHint (English) | hint may be empty | ComparisonRow.swift:11-15 |
| ScreenTitle | title, arabic, line | arabic, line | ScreenTitle.swift:16,23 |

Notes on these types:

- `Term.english` holds transliteration for tenses, voices, iʿrāb, derived nouns, Lafīf and "Mazīd fīhi", and English for pronouns, quiz types, "Sound verbs" and the other verb types. The field name does not say which (Terms.swift:12-14,72-78,97-110; QuizTerms.swift:13-16,57-59).
- Three English-only helpers sit next to `Term`: `Tense.translation` (Terms.swift:30-35), `DerivedNounType.translation` (Terms.swift:263-268) and `VerbForm.name` (Terms.swift:202-213). A screen picks `term.english` or the helper, and that choice is where "māḍī" and "past" diverge.
- Arabic that is held and not drawn: the Arabic of the four quiz types outside Practice (QuizTerms.swift:13-16), of the three Home drills (QuizTerms.swift:57-59), and the `arabic:` slot of `ScreenTitle` (ScreenTitle.swift:16,23), which no screen under Features fills.
- The Full table language setting reaches only the grid's person labels, through `ParadigmGridLabelling.Language` (ParadigmGridLabelling.swift:24-31).
- Saved history keeps English and Arabic fact strings, readings and notes inside the encoded `Answer` (Feedback.swift:21,32,36; Answer.swift:17; SavedAnswer.swift:24). The chips and options in a saved question are drawn again from keys (QuizModel+AnswerArea.swift:118-155), so they follow a label change; the facts, readings and notes do not.

### 5.2 Labels held as one string

| What | Where | File:line |
|---|---|---|
| Row names (`ParseAxis.label`), verdict names (`JudgementCategory.label`, `shortLabel`) | Glossary | QuizTerms.swift:86-96,146-184 |
| Question asks and hints (`Question.ask`, `Question.hint`) | Glossary | QuizTerms.swift:200-250 |
| Quiz type one-line summary and short label. `shortLabel` ("Breakdown", "Write", "Derived", "Meaning") says Stats uses it; I found no call in the app | Glossary | QuizTerms.swift:26-45 |
| Home drill short label | Glossary | QuizTerms.swift:69-75 |
| Session kind names (`SessionKind.setupName`) | Shared | SessionKind+SetupName.swift:19-27 |
| Tip text and its Arabic example (`Tip.english`, `Tip.arabicExample`) | Tips | Tip.swift:20,23 |
| Setting labels and choice labels | Services/Settings | SettingsTable.swift:13-105; SettingValues.swift:14-66; FullTableSettingValues.swift:13-57 |
| Tab titles | App | AppTab.swift:14-20 |
| Static strings in one wording enum per screen | PracticeWording, QuizCopy (in QuizWording.swift), ResultsCopy, HistoryCopy, StatsWording, TablesWording, TablesCompareWording, MoreWording, HomeWording, WelcomeWording, AppWording | see section 3.2 |

### 5.3 Literals typed in views or wording files rather than read from the glossary

- "Iʿrāb" typed four times in production code: PracticeWording.swift:121, ChartPickersSection.swift:32, TablesCompareWording.swift:128, TablesCompareEditorSection.swift:38 (and once in preview data, QuizParseAnswers.swift:93), beside the glossary at QuizTerms.swift:90,149,174.
- "Form", "Tense", "Voice" typed in Tables and Compare: FormChipsSection.swift:14, ChartPickersSection.swift:19,23, TablesCompareWording.swift:127-129, TablesCompareEditorSection.swift:20,25,31; and in Practice: PracticeWording.swift:114,119,123.
- Full table column heads and person labels typed in QuizWording.swift:311-327.
- Stats chart labels "3rd m", "singular" typed in StatsWording.swift:112-126.
- The doer row name "Doer" typed in QuizWording.swift:107 beside "Who the doer can be" in the glossary (QuizTerms.swift:92). A comment at QuizWording.swift:102-103 says the shorter name is on purpose.

### 5.4 File paths

| Folder | Files named above |
|---|---|
| ios/Packages/SarfQuiz/Sources/SarfQuiz/Glossary/ | Term.swift, Terms.swift, QuizTerms.swift |
| ios/Packages/SarfQuiz/Sources/SarfQuiz/Builders/ | FeedbackFact+Terms.swift, ParseQuestion.swift |
| ios/Packages/SarfQuiz/Sources/SarfQuiz/Models/ | FeedbackFact.swift, Feedback.swift, Answer.swift, ParseAxis.swift |
| ios/Packages/SarfQuiz/Sources/SarfQuiz/Tips/ and Tips/Tables/ | Tip.swift and the tip files (FormTips, TenseTips, IrabTips, VoiceTips, DerivedFormTips, DerivedKindTips, DoerTips+..., FromMeaningTips, ProduceTips) |
| ios/Awzan/Features/Practice/ | PracticeWording, PracticeSetupAsksWording, PracticeCardAnswers, PracticeVerbTypeSection, PracticeFormSection, PracticeChartScopeSection, PracticeQuizTypeSection, PracticeSetupAsksSection |
| ios/Awzan/Features/Quiz/ | QuizWording, QuizSpecPrompt, QuizDerivedRequestPrompt, QuizModel+AnswerArea, QuizModel+SheetFacts, QuizPeekModel, QuizParseAnswers, Guide/QuizGuideWording |
| ios/Awzan/Features/Results/, History/, Stats/, StatsAndHistory/ | ResultsWording, ResultsCopy, ResultsByQuestionSection; HistoryWording, HistoryCopy; StatsWording, StatsWording+WeakSpots |
| ios/Awzan/Features/Tables/ and Tables/Compare/ | TablesWording, TablesSegments, FormChipsSection, ChartPickersSection, TablesModel+Chart; TablesCompareWording, TablesCompareLabels, TablesCompareEditorSection |
| ios/Awzan/Features/Home/, Welcome/, More/, Shared/ | HomeWording, HomeQuickPracticeSection; WelcomeWording, WelcomeExample; MoreWording; AppWording, WhatWasSaid+Answer, SessionKind+SetupName |
| ios/Awzan/Services/Settings/ and Models/ and App/ | SettingsTable, SettingValues, FullTableSettingValues; SavedAnswer; AppTab |
| ios/Awzan/DesignSystem/Components/ | Chip, PillLabel, PromptFact, PromptCard, AnswerSheetFact, SegmentedRow, ScreenTitle, ParadigmGrid*, ParadigmList, ComparisonRow, ComparisonPronounCell |

## 6. Counts per bucket

The unit is a concept row in section 1 (a row marked n=3 counts as three). A concept lands in a pure bucket only if it reads the same in every place it shows.

| Bucket | Concepts | Rows |
|---|---|---|
| E+A | 0 |  |
| T+A | 0 |  |
| E only | 20 | Which derivative it is; Which form it is from; Sound verbs drill (salim); Weak verbs drill (mutall); Form (the row name); Tense (the row name); Voice (the row name); Gender, Person, Number (the row names); Session kinds: Custom setup, Endless, Same setup again, Your misses again, Weak spot drill; Tab titles: Home, Practice, Tables, More; Full table language setting (the only place a language is chosen) |
| T only | 9 | Mazīd fīhi drill (mazeed); Ḥaraka, ḥarakāt (the short vowel marks); Ṣiyagh (the forms of one chart); Ṣarf (the subject); App name; Quote source kinds: Qurʾān, Ḥadīth, Athar, Said by |
| A only | 0 |  |
| mixed: word or language differs | 48 | 20 rows (see section 1) |
| mixed: Arabic present or absent | 17 | 9 rows (see section 1) |
| Total | 94 | |

Reading the table: no concept is E+A or T+A in every place. A concept that is E+A in Practice drops the Arabic on the pill, the setup line or Results, so it lands in "mixed: Arabic present or absent". "Mixed: word or language differs" means the English word, the language or the script changes between places (for example māḍī against past).

## Questions the owner will need to answer

1. Should one concept have one display shape everywhere (for example always T+A), or is it right that Practice chips differ from Results sentences? Section 2 rows 1 to 7 depend on this.
2. For tense, is the primary name "māḍī" (as Practice and Tables say) or "past" (as the quiz and Results say)? Both exist as separate fields (`term.english`, `translation`).
3. Is "doer noun" or "ism fāʿil" the name for the derived noun types, and is "derivative" or "derived noun" the word for the question kind? Four names are in use.
4. Which Arabic name belongs on a form chip, the pattern (فَعَّلَ) or the bāb name (بَابُ التَّفْعِيل)? Form I has three.
5. Should the Arabic name of a quiz type, and of the Home drills, be shown somewhere? It is in the data and no screen outside Practice reads it.
6. Should Hamzated be "Hamzated" or "Mahmūz"? Should Doubled be "Doubled" or "Muḍāʿaf"? Tips and the developer switch use the transliterated name; Practice uses the English one.
7. Should the "hide English" idea cover English-only interface text (tab titles, setting labels), or only the glossary terms? Section 3.2 lists about 400 strings with no Arabic form.
8. What should a hidden-English label show when the concept has no Arabic (Tables voice row, "Iʿrāb", the Form numeral)? Section 3.1 lists the domain terms where Arabic is missing.
9. Should the Full table language setting's three choices become the model for other screens, and should the "m" and "f" marks follow it? Today they stay English by design (QuizWording.swift:317-318).
10. Old saved history holds English fact strings and notes. If labels change, should old sessions be rewritten, left as they were, or drawn again from keys?
11. Should the "Iʿrāb", "Form", "Tense" and "Voice" literals typed in Tables and Compare be read from the glossary? Section 5.3 lists them.
12. The Stats line "Form I · muḍāriʿ · هِيَ" mixes three scripts. Is that intended?

## Not covered

- VoiceOver, spoken names and accessibility labels were read only where they appear in the lines cited. They were not audited.
- The wordmark image (AbwabWordmark.imageset) was not read.
- The Arabic text of the 196 tips was not checked for how much of it is script or transliteration; only their English text was counted.
- Quiz content (the words, the meanings, the quotes) is out of scope.
- Per-screen string counts in section 3.2 are approximate.
