# Tense tips

The tip each word of the lexicon gets when its Tense row is missed, read from the grids in
`Tips/Tables/TenseTips*.swift` and the engine. A word another tense also spells reads the grid for
its two tenses, keyed on its form. Every other word is counted once under each grid that pairs its tense with another,
keyed on its form, so a tip's word count counts a word once for each grid it lands in. Written by
`TenseTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter TenseTipGridTests`.

## Tips

### tense-madi-and-amr-alike

> These letters spell a māḍī and an amr alike, so either is right. A muḍāriʿ would open on its prefix.

Example: قُلْنَ · يَقُلْنَ

Words: 314

- مدد · Form I · māḍī majhūl · 3ms: مُدَّ
- مدد · Form I · amr · 2ms: مُدَّ
- مدد · Form VIII · māḍī maʿrūf · 3ms: اِمْتَدَّ

### tense-madi-and-amr-alike-form-v-or-vi

> These letters spell a māḍī and an amr alike, so either is right. The ت in front is the form's own, and a muḍāriʿ puts its prefix before it.

Example: تَعَلَّمُوا · يَتَعَلَّمُونَ

Words: 825

- كتب · Form VI · māḍī maʿrūf · 3md: تَكَاتَبَا
- كتب · Form VI · amr · 2md: تَكَاتَبَا
- خرج · Form V · māḍī maʿrūf · 3md: تَخَرَّجَا

### tense-madi-and-mudari-alike

> These letters spell a māḍī and a muḍāriʿ alike, so either is right. A Form IV amr opens on أَ with a fatḥa.

Example: أُكْتِبَ · أَكْتِبْ

Words: 161

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ
- ءذن · Form IV · māḍī majhūl · 3ms: أُوذِنَ

### tense-prefix-in-front

> If there is one of the ʿalāmat al-muḍāriʿ أ ن ي ت in front of the root it means the verb is a muḍāriʿ.

Example: نَصَرَ · يَنْصُرُ

Words: 26454

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ

### tense-form-iv-hamza

> In Form IV the hamza in front of a māḍī is the form's own. A muḍāriʿ drops it for its prefix, which takes a ḍamma.

Example: أَكْتَبَ · يُكْتِبُ

Words: 8519

- كتب · Form IV · māḍī maʿrūf · 3ms: أَكْتَبَ
- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ
- ءذن · Form IV · māḍī maʿrūf · 3ms: آذَنَ

### tense-form-v-or-vi-ta

> In Forms V and VI the ت in front of a māḍī is the form's own. A muḍāriʿ puts its prefix before it.

Example: تَعَلَّمَ · يَتَعَلَّمُ

Words: 7374

- كتب · Form VI · māḍī maʿrūf · 3ms: تَكَاتَبَ
- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ
- خرج · Form V · māḍī maʿrūf · 3ms: تَخَرَّجَ

### tense-hamzat-al-wasl

> In Forms VII, VIII and X a māḍī opens on a hamzat al-waṣl. A muḍāriʿ has its prefix there instead.

Example: اِنْكَسَرَ · يَنْكَسِرُ

Words: 8128

- كتب · Form VIII · māḍī maʿrūf · 3ms: اِكْتَتَبَ
- كتب · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتَتِبُ
- كتب · Form X · māḍī maʿrūf · 3ms: اِسْتَكْتَبَ

### tense-amr-keeps-majzum-vowels

> An amr keeps the vowels of its majzūm muḍāriʿ, with the prefix taken off.

Example: تَكْتُبْ · اُكْتُبْ

Words: 13198

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ

### tense-form-v-or-vi-ending

> In Forms V and VI the amr and the māḍī differ only at the end. The amr ends as its majzūm muḍāriʿ does.

Example: تَعَلَّمْ · تَعَلَّمَ

Words: 1809

- كتب · Form VI · māḍī maʿrūf · 3ms: تَكَاتَبَ
- كتب · Form VI · amr · 2ms: تَكَاتَبْ
- خرج · Form V · māḍī maʿrūf · 3ms: تَخَرَّجَ

### tense-prefix-kept-in-jazm

> A muḍāriʿ keeps its prefix when it is majzūm. An amr has none.

Example: تَكْتُبْ · اُكْتُبْ

Words: 28114

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ

### tense-form-iv-amr

> In Form IV the amr opens on أَ with a fatḥa. A muḍāriʿ's prefix takes a ḍamma, even when it is majzūm.

Example: أَكْتِبْ · أُكْتِبْ

Words: 6909

- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ
- كتب · Form IV · amr · 2ms: أَكْتِبْ
- ءذن · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُؤْذِنُ

### tense-form-v-or-vi-amr

> In Forms V and VI the ت in front of an amr is the form's own. A muḍāriʿ puts its prefix before it, even when it is majzūm.

Example: تَعَلَّمْ · تَتَعَلَّمْ

Words: 6027

- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ
- كتب · Form VI · amr · 2ms: تَكَاتَبْ
- خرج · Form V · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَخَرَّجُ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- two tenses: māḍī and amr · Form IX
- two tenses: māḍī and muḍāriʿ · Form I
- two tenses: māḍī and muḍāriʿ · Form II
- two tenses: māḍī and muḍāriʿ · Form III
- two tenses: māḍī and muḍāriʿ · Form V
- two tenses: māḍī and muḍāriʿ · Form VI
- two tenses: māḍī and muḍāriʿ · Form VII
- two tenses: māḍī and muḍāriʿ · Form VIII
- two tenses: māḍī and muḍāriʿ · Form IX
- two tenses: māḍī and muḍāriʿ · Form X
- māḍī and muḍāriʿ mixed up · Form IX
- māḍī and amr mixed up · Form IX
- muḍāriʿ and amr mixed up · Form IX
