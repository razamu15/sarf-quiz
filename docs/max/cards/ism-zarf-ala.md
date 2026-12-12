# ism-zarf-ala: ism ẓarf and ism āla

Both are derived nouns of Form I. See them in Practice: Derived nouns, then the third card.

## The ism ẓarf rule, by verb type

| Verb type | Rule | Example |
|---|---|---|
| Sālim, mahmūz | kasra when the present has one, otherwise fatḥa | يَجْلِسُ مَجْلِس · يَكْتُبُ مَكْتَب · يَأْخُذُ مَأْخَذ |
| Muḍāʿaf | the same, with the vowel moved back | يَحِلُّ مَحِلّ · يَمُرُّ مَمَرّ |
| Mithāl with wāw | always kasra | يَعِدُ مَوْعِد · يَضَعُ مَوْضِع |
| Mithāl with yāʾ | as sālim | يَيْتُمُ مَيْتَم |
| Ajwaf | yāʾ when the present has one, otherwise alif | يَبِيتُ مَبِيت · يَكُونُ مَكَان |
| Nāqiṣ | always ـَى, with no tanwīn, as the other nouns | يَجْرِي مَجْرَى · يَدْعُو مَدْعَى |

Each type has its own rule in its own grammar file. The 22 exceptions are in
`web-prototype/tools/lexicon-import/nouns/place-noun-exceptions.json`.

## The tool nouns

`web-prototype/tools/lexicon-import/nouns/tool-nouns.json`: 173 verbs, 215 words. They were read one by one from 303
dictionary words on the pattern. Left out: people (مِقْدَام "bold"), places (مِرْحَاض), and words of another verb. The quiz
asks a verb's first word and never offers its others as wrong answers.

To change either list, edit the file and run `node tools/lexicon-import/export-app-lexicon.mjs` in `web-prototype`.

## Please look at these

- **The rule makes an ism ẓarf for every Form I verb**, including ones nobody uses: مَفْحَص from فَحَصَ "to scratch up".
- **Old or rare tools**: مِقْوَل "gramophone", مِخْذَفَة "slingshot", مِيطَدَة "rammer", مِصْوَات "microphone".
- **Exceptions taken from the dictionary's fatḥa** where the rule gives a kasra: مَخْبَز, مَدْفَن, مَقْصَد, مَفَرّ. Some also have
  the rule's form, such as مَقْصِد and مَفِرّ, which is never offered beside them.
- **The new tips are drafts**: `derived-kind-zarf-*` and `derived-kind-ala` in the tip editor, under the other tables.
  Reworded: `derived-kind-form-i-participles` and `derived-kind-form-i-masdar`.
- **One gap with no tip**: ism ẓarf against ism mafʿūl in an ajwaf yāʾī verb, where the two are usually one word.

## Not done

- The tip editor shows no example words for these tables. Its words come from the web prototype, which has neither noun.
- Lafīf verbs have no engine, so no nouns. Two have tool nouns stored for when they do: مِلْوَى and مِكْوَاة.
