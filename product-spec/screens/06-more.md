# More

> **Job:** the few settings the app has, the way out of the data it keeps, and the legal rows a store requires.
> **Tab:** More · **Design:** ❌ **none.** The design system draws four tabs but not this one. Its only hint is that the generic row (*title, optional Arabic, one line of description, chevron — "the generic row used here and in More"*) is **an inset-grouped `List`**.
> Everything below is derived from the prototype's `more.js` and your decisions, and **needs a design pass** (❓ **Q-09**).

<table>
<tr>
<td align="center"><img src="../../design/midad/screenshots/01-home.png" width="150"><br><sub>the row style to reuse — Home's list</sub></td>
<td valign="top">

**No screenshot exists for this screen.** The tab bar's fourth item (`ellipsis.circle`, label **More**) is visible in screenshots 01, 11, 12, 13, 15, 17.

**Spec assumes** an inset-grouped list, **sentence-case section labels** (the design bans tracked capitals), one row per setting:
title on the left, current value or a one-line description beneath, chevron or control on the right.

</td>
</tr>
</table>

## Rows

| Section | Row | Control | Notes |
|---|---|---|---|
| **Study** | **Appearance** | System · Paper · Night | Default **System**. The app follows the system appearance; Paper = `midad`, Night = `midad-night` (D-58). |
| | **Default quiz length** | 5 · 10 · 20 · ∞ | Default **10**. Seeds Practice's length control; a choice made in Practice is per-session and does not write back. |
| | **Arabic text size** | *see Q-15* | Prototype default `large`, currently a read-only row. |
| | **Ask the doer by** 🔒 D-105 | Auto · Pronoun · Split | Default **Auto**: the full pronoun when a card asks three or more things, gender, person and number when it asks fewer. |
| | **Show what a setup asks** 🔒 D-102 · D-125 | on / off | Default **on**. Under its name, the line **"An ? beside Start on Practice that lists what the quiz will ask."** Shows the ? at the start of Practice's floating row. |
| | **Explain buttons** 🔒 D-85 · D-108 | on / off | Default **on** (Q-21). A student setting. Under its name, the line **"On a missed row, a button that explains the mistake."** When off, a checked parse card has no *Explain* buttons and its rows take no taps; the *Mistakes* tab still opens each card. It was the first setting row that carries a line under its name. |
| | **Compare the whole word** 🔒 D-155 | on / off | Default **on**. Under its name, the line **"Over your mistakes, the word your answer makes beside the right one."** Off, the answer sheet's *Mistakes* tab starts with its lines. |
| | **Show history** 🔒 D-91 | on / off | Default **on**. Whether the Stats page has its History segment, the list of past quizzes. Off, the page is Stats alone; answers are saved either way. |
| | **What you’ve covered** 🔒 D-142 | opens the list | Under the settings, above *Stats and history*. Subtitle **"The charts, verbs and forms you’re asked"**. Opens [the list of what is covered](08-starting-point.md#opened-from-the-app) over the tabs; its *Done* comes back to More. |
| | **Stats and history** 🔒 D-91 | opens the page | The last row of Study, under the settings. Subtitle **"Your mistakes, weak spots and every past quiz"**. With *Show history* off it reads **Stats**, **"Your mistakes, weak spots and accuracy"**. |
| **Full table** 🔒 D98 | **Person labels** | Right · Left · Off | Default **Right**. Where the Full table's person labels stand. |
| | **Label language** | Both · English · Arabic | Default **Both** (غَائِب over 3rd). |
| | **Gender** | m / f · Colour · Stripe · None | Default **m / f**. How each row's gender shows. |
| **Your data** | **Delete my history** | destructive row, its title in Midād's sign red (owner, 2026-11-11) | Subtitle: **"N answers stored on this device"**, or **"Nothing stored yet"**. |
| **About** | **How it works** 🔒 D-84 | opens the welcome screen | First row of About. Subtitle **"What a drill asks, in three steps"**. Reopens the [welcome screen](07-welcome.md) over the tabs; its *Start* then lands on Home at its root. |
| | **Report a problem** 🔒 D-124 | opens the report form | Subtitle **"A wrong answer, word, tip or typo"**. The form sends *From More* and the version, a category (*Wrong answer marked · Wrong word · Tip is wrong · Typo · Other*) and an optional note; nothing else. It posts to a Google Form whose answers land in a Sheet; until that form exists, Send is off and the form says so. The same form opens from the quiz bar, the opened answer sheet and under a Tables chart. |
| | **Privacy policy** | link | Required by the App Store. |
| | **Licences** | link | The bundled fonts are **SIL OFL** — the licence text has to ship with them (D-59). |
| | **Version** | value | |

**Not in v1, so not shown** (principle: never advertise what is off):

- **Subscription, Restore purchases, Manage subscription, Terms of Use** — arrive with monetization (`later-versions.md`).
- **Practice layout** — the prototype's `practiceFlow` toggle. Gone (D-69): there is one Practice screen.
- **The developer levers** — `audience: 'dev'` rows are **not rendered in Settings** (D-03). A debug-only screen lists them, so a feature can be turned on for a look without an edit-and-reload. Its last row, **Show the guides again**, forgets that the welcome and each quiz type's callouts were seen, and forgets what the student has covered: the welcome and the level question show at the next launch, the callouts at the next quiz of each type.

## Delete my history

🔒 **D-53** *We keep every answer for every user, so we owe them a way to be rid of it.* Storing a complete behavioural record and offering no way out is not defensible.

1. Tap → confirmation showing **the count** — *"Delete all 2,341 stored answers? This cannot be undone."* — with a destructive **Delete** and **Cancel** (an alert is state in SwiftUI).
2. Confirmed → **all sessions and answers are removed.** Home's *See my weak spots* row goes, as it does on a fresh install. What the welcome and the callouts remember, and what the student has covered, is stored beside the settings, not in history, so Delete leaves it alone.
3. **No export** at launch: history can be deleted, not extracted.
4. With nothing stored the row is inert (subtitle says so).

Deletion is **local**: nothing is synced in v1 (D-52), so there is no remote copy to reach. Settings themselves are **not** cleared by it.

## Settings mechanics

- One `Settings` object, one read path, **audience and section declared on each entry** (D-03, D98): *user* rows are what this screen renders; *dev* rows are levers. A read is audience-blind — `settings.compareCharts` is the same call either way.
- **`detailedStats` gates screens, never storage** — the history writer must not be able to read any flag (D-51). It is **on in every build** (D-91); turned off on the debug page, the Stats and history row, *Show history* and Home's weak spots row all go.
- The two **content** flags (`mahmuzVerbs`, `lafifVerbs`) feed **`availableTypes()`** — "is this verb type playable" has **one owner**; they are not a second check beside it.
- Persisted on device (`UserDefaults`); only values that differ from the default need be stored, and an id no longer in the spec must not linger as a phantom setting.

## Acceptance

- [ ] Every row is generated from the settings spec's `user` entries; adding a user setting is one entry, not a screen edit.
- [ ] No "SOON", "coming later" or off-flag row is visible in a release build.
- [ ] Delete shows the true count before confirming, removes every session and answer, and Home loses its *See my weak spots* row.
- [ ] *Explain buttons* is on on a fresh install; turning it off removes the buttons from a checked parse card.
- [ ] *Compare the whole word* is on on a fresh install; turning it off takes the pair of words off the top of the *Mistakes* tab.
- [ ] *How it works* is the first row of About and reopens the welcome screen.
- [ ] *What you’ve covered* opens the list filled with what is covered now, and *Done* saves it and comes back to More.
- [ ] Changing Appearance takes effect immediately, including while a quiz cover is up on return.
- [ ] Licence text for every bundled font is reachable from About.
