# Number: tips

The tip each word of the lexicon gets when its Number row is missed, read from
`Tips/Tables/NumberTips.swift` and the engine, on a card holding every chart. A word another tense
also spells, whose row takes more than one value, gets the two-tense tip. A word that is singular
and plural at once gets the tip that says so. Otherwise each word lands on the cell of its one
number. Written by `NumberTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter NumberTipGridTests`.

## Tips

### number-anti-antunna-both

> Here أَنْتِ and أَنْتُنَّ are written the same, so singular and plural are both right.

Example: تَرْمِينَ

Words: 376

- دعو · Form I · muḍāriʿ majhūl marfūʿ · 2fs: تُدْعَيْنَ
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fs: تَتَدَاعَيْنَ
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 2fs: تَسْتَدْعِينَ

### number-singular-madi

> A māḍī with no ending is singular, and so is one ending in ـَتْ, ـتَ, ـتِ or ـتُ.

Example: كَتَبَ · كَتَبَتْ

Words: 4565

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ

### number-dual-madi

> The endings ـَا, ـَتَا and ـتُمَا are dual.

Example: كَتَبَا · كَتَبْتُمَا

Words: 3652

- كتب · Form I · māḍī maʿrūf · 3md: كَتَبَا
- كتب · Form II · māḍī maʿrūf · 3md: كَتَّبَا
- كتب · Form III · māḍī maʿrūf · 3md: كَاتَبَا

### number-plural-madi

> The endings ـوا, ـنَ, ـتُم, ـتُنَّ and ـنَا are plural.

Example: كَتَبُوا · كَتَبْنَا

Words: 4565

- كتب · Form I · māḍī maʿrūf · 3mp: كَتَبُوا
- كتب · Form II · māḍī maʿrūf · 3mp: كَتَّبُوا
- كتب · Form III · māḍī maʿrūf · 3mp: كَاتَبُوا

### number-singular-mudari

> A muḍāriʿ with no ending is singular, and so is one ending in ـينَ, or ـي once the nūn drops.

Example: تَكْتُبُ · تَكْتُبِينَ

Words: 13507

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ

### number-dual-mudari

> The ending ـَانِ, or ـَا once the nūn drops, is dual.

Example: يَكْتُبَانِ · لَنْ يَكْتُبَا

Words: 10956

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3md: يَكْتُبَانِ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَتِّبَانِ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَاتِبَانِ

### number-plural-mudari

> The endings ـونَ, or ـوا once the nūn drops, and ـْنَ are plural, and so is the prefix نـ.

Example: يَكْتُبُونَ · نَكْتُبُ

Words: 13507

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَكْتُبُونَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3mp: يُكَتِّبُونَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3mp: يُكَاتِبُونَ

### number-singular-amr

> An amr with no ending is singular, and so is one ending in ـي.

Example: اُكْتُبْ · اُكْتُبِي

Words: 1146

- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · amr · 2ms: كَتِّبْ
- كتب · Form III · amr · 2ms: كَاتِبْ

### number-dual-amr

> The ending ـَا is dual.

Example: اُكْتُبَا

Words: 1146

- كتب · Form I · amr · 2md: اُكْتُبَا
- كتب · Form II · amr · 2md: كَتِّبَا
- كتب · Form III · amr · 2md: كَاتِبَا

### number-plural-amr

> The endings ـوا and ـْنَ are plural.

Example: اُكْتُبُوا · اُكْتُبْنَ

Words: 1146

- كتب · Form I · amr · 2mp: اُكْتُبُوا
- كتب · Form II · amr · 2mp: كَتِّبُوا
- كتب · Form III · amr · 2mp: كَاتِبُوا

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

