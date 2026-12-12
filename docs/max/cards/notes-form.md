# notes-form: the form matrix's tips, explained the owner's way

Every tip on the Form row is rewritten: what each form adds, then why the word looks like that. See them with
`node ios/Packages/SarfTips/Editor/serve.mjs`, the form matrix.

| | Pairs | Tips before | Tips now |
|---|---|---|---|
| Past | 36 | 85 | 93 |
| Present | 36 | 60 | 71 |
| Command | 36 | 59 | 64 |
| Voice matrix, ajwaf Forms III and VI in the past | | 2 | 2 |
| A word that is two forms at once (يُقْطَعُ, آخَذَ) | | 2 | 2 |

All are drafts for the owner, so none is marked as checked. No tip went away, and both directions of a pair still
share one.

## How they explain now

- **By comparing.** Form V is Form II with an extra ت, and Form VI is Form III with one. Forms IV, VII and X only add at
  the front, so after that they act like Form I.
- **With the reason, where there is one.** Where there is none, the tip is one or two plain sentences.
- **With the root in view.** A tip names a real verb where the letter is the root's own: تَبِعَ, نَصَرَ, كَتَبَ, سَتَرَ, نَزَّلَ,
  أَنْزَلَ, اِسْتَمَعَ.

## The 24 new boxes, and why

| Kind of verb | Pairs | What it does there | Example |
|---|---|---|---|
| Ajwaf | I and II, II and IV (all tenses), I and IV (past, present) | II shows the real wāw or yāʾ. I and IV match the ḥaraka before it, or drop it | خَوَّفَ · أَخَافَ |
| Ajwaf | I and VI (past, present) | Form I has an alif in the middle too, and تَابَ even has a ت | قَالَ · تَقَاوَلَ |
| Muḍāʿaf | I and IV (past), I and V (all tenses) | The shadda at the end separates, and the one in the middle doesn't | أَحَبَّ · أَحْبَبْتَ |
| Muḍāʿaf | II and III (past majhūl) | Form III has no shadda left in any ṣīghah | رُدِّدَ · رُودِدَ |
| Mithāl wāw | I and II (present, command), I and IV (present) | Form I usually drops the wāw, and II and IV keep it | يَعِدُ · يُوعِدُ |
| Mithāl yāʾ | I and IV, II and IV (present) | The yāʾ turns into a wāw in Form IV | يَيْقَنُ · يُوقِنُ |
| Nāqiṣ | II and V, III and VI (present maʿrūf) | V and VI end in an alif, II and III in a yāʾ | يُقَضِّي · يَتَقَضَّى |
| Nāqiṣ yāʾ | II and IV (past, command) | أَدَّى starts with its root's hamza. These boxes used to hold the mahmūz tip | غَنَّى · أَغْنَى |

A mithāl verb that starts with a yāʾ now gets the plain tip against Form VIII. No such verb has a Form VIII, so the
wāw turning into a ت says nothing about it.

## How it was checked

On every word of both lexicons (709,250):

- **Signs:** each form's own words have the sign its tip names, and the other form's words don't, apart from the
  hamza cases the tip itself explains.
- **Reasons:** 35 facts, such as "Form IV keeps the wāw" or "the shadda at the end separates", each tested on every word
  of every box whose tip says it. None failed.
- **"Usually":** 91 of the 104 Form I mithāl wāw verbs drop it in the maʿrūf present, counting a verb twice if both lexicons
  have it. The other 13 have a ḍamma on the ع (يَوْجُهُ), or are يَوْجَلُ and يَوْجَعُ.
- **Words:** every Arabic word a tip quotes is the engine's, and every form after *not* is one the engine never writes.

Every tip is 45 words or fewer and three sentences or fewer. The package's tests and the editor's tests pass. Three new
tests cover the mithāl, nāqiṣ and muḍāʿaf boxes.

## Please look at these

- **Reasons that aren't in the notes:** two hamzas in a row are hard to say (آمَنَ), a wāw right before Form VIII's ت is hard
  to say (اِتَّصَلَ), and an alif in front is only there because a word can't start on a sukūn (the command, and Forms VIII
  and X).
- **"Mithāl verbs don't come in Form VII"** is from the notes. No verb in either lexicon breaks it.
- **يَوْجَلُ and يَوْجَعُ** keep their wāw although the ع has a fatḥa, so the notes' rule has these two exceptions. The tips say
  *usually*.
- **The nāqiṣ tips name هُوَ.** The alif and the yāʾ at the end are only there in some ṣīghahs.
- **Length:** the average is 35 words, where the old tips had 29. Five of these on one card is a lot to read.
