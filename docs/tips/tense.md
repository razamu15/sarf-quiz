# Tense tips

The tip each word of the lexicon gets when its Tense row is missed, read from the grids in
`Tips/Tables/TenseTips*.swift` and the engine. A word another tense also spells gets the tip for
its two tenses. Every other word is counted once under each grid that pairs its tense with another,
keyed on its form, so a tip's word count counts a word once for each grid it lands in. Written by
`TenseTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter TenseTipGridTests`.

## Tips

### tense-madi-and-amr-alike

> These letters spell a māḍī and an amr alike, so either is right.

Example: تَعَلَّمُوا

Words: 1139

- كتب · Form VI · māḍī maʿrūf · 3md: تَكَاتَبَا
- كتب · Form VI · amr · 2md: تَكَاتَبَا
- خرج · Form V · māḍī maʿrūf · 3md: تَخَرَّجَا

### tense-madi-and-mudari-alike

> These letters spell a māḍī and a muḍāriʿ alike, so either is right.

Example: أُكْتِبَ

Words: 161

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ
- ءذن · Form IV · māḍī majhūl · 3ms: أُوذِنَ

### tense-prefix-in-front

> In Forms I, II and III, one of أ ن ي ت in front of the root means a muḍāriʿ. A māḍī puts nothing there.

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

### tense-helper-alif

> In Forms VII, VIII and X a māḍī opens on a helper alif. A muḍāriʿ has its prefix there instead.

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

- māḍī and muḍāriʿ mixed up · Form IX
- māḍī and amr mixed up · Form IX
- muḍāriʿ and amr mixed up · Form IX
