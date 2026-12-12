# tips-content: the form matrix's tips

Every wrong pick on the Form row now gets a tip that tells those two forms apart. See them with
`node ios/Packages/SarfTips/Editor/serve.mjs`, the form matrix.

| | Pairs | Tips |
|---|---|---|
| Past | 36 | 85 |
| Present | 36 | 60 |
| Command | 36 | 59 |
| Voice matrix, ajwaf Forms III and VI in the past | | 2 |

All 206 are drafts for the owner. They are built from about 55 sentences: Form II's sign in the past is the same words
in every tip that has it, so a fix to one can be taken to the rest. Both directions of a pair share a tip. The 17 old
`form-*` tips nothing uses any more are gone.

## Which squares were split, and why

| Kind of word | The trouble | Pairs | Example |
|---|---|---|---|
| Muḍāʿaf | Other forms have a shadda too | Form II with all but V, and V with VI | مَدَّ · مَدَّدَ |
| Mithāl | Form VIII's ت takes in the first letter | VIII with every form | وَصَلَ · اِتَّصَلَ |
| Ajwaf | Other forms have an alif after the first letter | III with I, IV, VII, X (command: I, VII) | قَالَ · قَاوَلَ |
| Majhūl, past | The alif of III and VI is a wāw | III and VI with every form | قُطِعَ · قُوطِعَ |
| Ajwaf and majhūl, past | The root's own wāw looks the same | II and III, III and V, V and VI | قُوِّلَ · قُووِلَ |
| A root with a hamza | The hamza joins the letter beside it as آ | I, II, III and IV with each other, and V with VI | أَمَّنَ · آمَنَ |
| Majhūl, present | Forms I and IV are the same word | I and IV | يَقْطَعُ · يُقْطِعُ |

Nāqiṣ needed nothing of its own, except that أَدَّى against Form IV uses the hamza tip.

## Left with no tip

None is waiting to be written. Form IX and the lafīf verbs stay as boxes no word reaches. So does a mithāl verb that
starts with ي where VII meets VIII, and where VI meets VIII in the past majhūl.

## How it was checked

Each sign was read off every word of both lexicons (709,250): its own form's words all have it, and no word of the
other form does, apart from the hamza cases the tip itself explains. Forms I and IV in the present majhūl came out the
same in all 11,634 words where a verb has both. The editor's validator finds no problem, and the book loads in Swift
(`TipBookCheckTests`).

## Please look at these

- **"Added" does the work** where the root itself has the letter. كَتَبَ has a ت after its first letter, تَبِعَ opens on
  one and نَصَرَ opens on a ن. The tip is true, but only for a student who knows the root.
- **Form VIII against X**: "even where that letter is a س" is written for اِسْتَمَعَ. A Form X verb whose root starts with س,
  such as اِسْتَسْلَمَ, gets the same tip. It is true there (the root's س is the second one) but less quick to see.
- **Form VIII with أَنَا**, from a root that opens on a hamza: in آتَمِرُ the first root letter is inside the آ, so "a ت added
  after the first root letter" is harder to see.
- **"In آخُذُ, the آ is the prefix and the root's hamza."** Added to I against III, and I against IV, in the present, for
  roots with a hamza. It only helps with أَنَا.
- **Form I in a muḍāʿaf verb**, against II: the tip speaks of the shadda in مَدَّ. It does not mention مَدَدْتَ, which has none.
- **Form VII has no majhūl**, so a Form III or VI majhūl against it shows a maʿrūf beside a majhūl: قُوطِعَ · اِنْقَطَعَ.

## Found, not touched

`TipWalkTests` fails on 260 mistakes, none of them on the Form row: a typed word (192), nouns of Form IX (64) and four on
the Voice row. They land where the book says no word does. The four are Form VI nāqiṣ, root ending in و, with هُمْ in the
past majhūl: تُجُوفُوا. This unit changed none of those boxes.
