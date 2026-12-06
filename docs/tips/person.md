# Person: tips

The tip each word of the lexicon gets when its Person row is missed, read from
`Tips/Tables/PersonTips.swift` and the engine, on a card holding every chart. A word another tense
also spells, whose row takes more than one value, gets the two-tense tip. Otherwise each word lands
once for each value its row marks right. Written by `PersonTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter PersonTipGridTests`.

## Tips

### doer-two-tenses

> These letters also spell a word in another tense, so the row takes the doer of both readings.

Example: تَكَاتَبُوا

Words: 1300

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ
- كتب · Form VI · māḍī maʿrūf · 3md: تَكَاتَبَا

### person-first-madi

> The endings ـتُ and ـنَا are 1st person.

Example: كَتَبْتُ · كَتَبْنَا

Words: 1826

- كتب · Form I · māḍī maʿrūf · 1s: كَتَبْتُ
- كتب · Form II · māḍī maʿrūf · 1s: كَتَّبْتُ
- كتب · Form III · māḍī maʿrūf · 1s: كَاتَبْتُ

### person-second-madi

> The endings ـتَ, ـتِ, ـتُمَا, ـتُم and ـتُنَّ are 2nd person.

Example: كَتَبْتَ · كَتَبْتُم

Words: 5478

- كتب · Form I · māḍī maʿrūf · 2ms: كَتَبْتَ
- كتب · Form II · māḍī maʿrūf · 2ms: كَتَّبْتَ
- كتب · Form III · māḍī maʿrūf · 2ms: كَاتَبْتَ

### person-third-madi

> A māḍī with no ending is 3rd person, and so is one ending in ـَا, ـوا, ـَتْ, ـَتَا or ـنَ.

Example: كَتَبَ · كَتَبَتْ

Words: 4912

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ

### person-first-mudari

> The prefixes أ and نـ are 1st person. Before the root's hamza, أ is written آ.

Example: أَكْتُبُ · نَكْتُبُ

Words: 5391

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 1s: أَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 1s: أُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 1s: أُكَاتِبُ

### person-second-mudari

> The prefix تـ is 2nd person. It also opens هِيَ and هُمَا (f).

Example: تَكْتُبُونَ · تَكْتُبُ

Words: 21912

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs: تَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَاتِبُ

### person-third-mudari

> The prefix يـ is 3rd person, and so is تـ in هِيَ and هُمَا (f).

Example: يَكْتُبُ · تَكْتُبُ

Words: 24651

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ

### person-second-amr

> An amr is always 2nd person.

Example: اُكْتُبْ

Words: 2791

- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · amr · 2ms: كَتِّبْ
- كتب · Form III · amr · 2ms: كَاتِبْ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- amr · it was first
- amr · it was third
