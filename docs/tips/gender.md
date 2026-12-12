# Gender: tips

The tip each word of the lexicon gets when its Gender row is missed, read from
`Tips/Tables/GenderTips.swift` and the engine, on a card holding every chart. A word another tense
also spells, whose row takes more than one value, gets the two-tense tip. Otherwise each word lands
once: on the both-were-right cell where its row marks both genders, and on the it-was cell of its
one gender otherwise. Written by `GenderTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter GenderTipGridTests`.

## Tips

### doer-two-tenses

> These letters also spell a word in another tense, so the row takes the doer of both readings.

Example: تَكَاتَبُوا

Words: 632

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ
- كتب · Form VI · māḍī maʿrūf · 3md: تَكَاتَبَا

### gender-masculine-madi

> A māḍī with no ending is masculine, and so is one ending in ـَا, ـوا, ـتَ or ـتُم.

Example: كَتَبَ · كَتَبْتَ

Words: 4334

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ

### gender-feminine-madi

> The endings ـَتْ, ـَتَا, ـنَ, ـتِ and ـتُنَّ are feminine.

Example: كَتَبَتْ · كَتَبْتِ

Words: 4565

- كتب · Form I · māḍī maʿrūf · 3fs: كَتَبَتْ
- كتب · Form II · māḍī maʿrūf · 3fs: كَتَّبَتْ
- كتب · Form III · māḍī maʿrūf · 3fs: كَاتَبَتْ

### gender-antuma-both

> أَنْتُمَا is said to two men or two women, so both genders are right.

Example: كَتَبْتُمَا

Words: 2658

- كتب · Form I · māḍī maʿrūf · 2md: كَتَبْتُمَا
- كتب · Form I · amr · 2md: اُكْتُبَا
- كتب · Form II · māḍī maʿrūf · 2md: كَتَّبْتُمَا

### gender-first-person-both

> أَنَا and نَحْنُ are said by a man or a woman, so both genders are right.

Example: كَتَبْتُ · نَكْتُبُ

Words: 7217

- كتب · Form I · māḍī maʿrūf · 1s: كَتَبْتُ
- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 1s: أَكْتُبُ
- كتب · Form II · māḍī maʿrūf · 1s: كَتَّبْتُ

### gender-hiya-anta-both

> The prefix تـ with no ending is هِيَ or أَنْتَ, so both genders are right.

Example: تَكْتُبُ

Words: 5478

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs: تَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَاتِبُ

### gender-huma-antuma-both

> The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا, so both genders are right.

Example: تَكْتُبَانِ

Words: 8217

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fd: تَكْتُبَانِ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَتِّبَانِ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَاتِبَانِ

### gender-prefix-ya-masculine

> The prefix يـ is masculine, unless the word ends in ـْنَ for هُنَّ.

Example: يَكْتُبُونَ · يَكْتُبْنَ

Words: 8205

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ

### gender-antum-masculine

> The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is masculine: أَنْتُمْ.

Example: تَكْتُبُونَ

Words: 2727

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَكْتُبُونَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 2mp: تُكَتِّبُونَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 2mp: تُكَاتِبُونَ

### gender-feminine-mudari

> The endings ـينَ, or ـي once the nūn drops, and ـْنَ are feminine.

Example: تَكْتُبِينَ · يَكْتُبْنَ

Words: 7989

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fp: يَكْتُبْنَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَتِّبْنَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَاتِبْنَ

### doer-same-hum-hunna

> Here هُمْ and هُنَّ are written the same: ـونَ is the هُمْ ending, and و then ـنَ is the root's last letter with the هُنَّ ending. Both are right.

Example: يَدْعُونَ

Words: 48

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَدْعُونَ
- بهو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَبْهُونَ
- سمو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَسْمُونَ

### doer-same-antum-antunna

> Here أَنْتُمْ and أَنْتُنَّ are written the same: ـونَ is the أَنْتُمْ ending, and و then ـنَ is the root's last letter with the أَنْتُنَّ ending. Both are right.

Example: تَدْعُونَ

Words: 48

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَدْعُونَ
- بهو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَبْهُونَ
- سمو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَسْمُونَ

### irab-marfu-and-dropped-nun-alike

> Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn drops, so every one of them is right.

Example: تَرْمِي · لَنْ تَرْمِي

Words: 156

- دعو · Form X · muḍāriʿ maʿrūf manṣūb · 2fs: تَسْتَدْعِي
- بهو · Form III · muḍāriʿ maʿrūf manṣūb · 2fs: تُبَاهِي
- سمو · Form II · muḍāriʿ maʿrūf manṣūb · 2fs: تُسَمِّي

### gender-masculine-amr

> An amr with no ending is masculine, and so is one ending in ـوا.

Example: اُكْتُبْ · اُكْتُبُوا

Words: 1146

- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · amr · 2ms: كَتِّبْ
- كتب · Form III · amr · 2ms: كَاتِبْ

### gender-feminine-amr

> The endings ـي and ـْنَ are feminine.

Example: اُكْتُبِي · اُكْتُبْنَ

Words: 1146

- كتب · Form I · amr · 2fs: اُكْتُبِي
- كتب · Form II · amr · 2fs: كَتِّبِي
- كتب · Form III · amr · 2fs: كَاتِبِي

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- māḍī · both were right · 3ms
- māḍī · both were right · 3md
- māḍī · both were right · 3mp
- māḍī · both were right · 3fs
- māḍī · both were right · 3fd
- māḍī · both were right · 3fp
- māḍī · both were right · 2ms
- māḍī · both were right · 2mp
- māḍī · both were right · 2fs
- māḍī · both were right · 2fp
- māḍī · it was masculine · 3fs
- māḍī · it was masculine · 3fd
- māḍī · it was masculine · 3fp
- māḍī · it was masculine · 2md
- māḍī · it was masculine · 2fs
- māḍī · it was masculine · 2fd
- māḍī · it was masculine · 2fp
- māḍī · it was masculine · 1s
- māḍī · it was masculine · 1p
- māḍī · it was feminine · 3ms
- māḍī · it was feminine · 3md
- māḍī · it was feminine · 3mp
- māḍī · it was feminine · 2ms
- māḍī · it was feminine · 2md
- māḍī · it was feminine · 2mp
- māḍī · it was feminine · 2fd
- māḍī · it was feminine · 1s
- māḍī · it was feminine · 1p
- muḍāriʿ · both were right · 3ms
- muḍāriʿ · both were right · 3md
- muḍāriʿ · it was masculine · 3fs
- muḍāriʿ · it was masculine · 3fd
- muḍāriʿ · it was masculine · 3fp
- muḍāriʿ · it was masculine · 2ms
- muḍāriʿ · it was masculine · 2md
- muḍāriʿ · it was masculine · 2fs
- muḍāriʿ · it was masculine · 2fd
- muḍāriʿ · it was masculine · 2fp
- muḍāriʿ · it was masculine · 1s
- muḍāriʿ · it was masculine · 1p
- muḍāriʿ · it was feminine · 3ms
- muḍāriʿ · it was feminine · 3md
- muḍāriʿ · it was feminine · 3mp
- muḍāriʿ · it was feminine · 3fs
- muḍāriʿ · it was feminine · 3fd
- muḍāriʿ · it was feminine · 2ms
- muḍāriʿ · it was feminine · 2md
- muḍāriʿ · it was feminine · 2mp
- muḍāriʿ · it was feminine · 2fd
- muḍāriʿ · it was feminine · 1s
- muḍāriʿ · it was feminine · 1p
- amr · both were right · 2ms
- amr · both were right · 2mp
- amr · both were right · 2fs
- amr · both were right · 2fp
- amr · it was masculine · 2md
- amr · it was masculine · 2fs
- amr · it was masculine · 2fd
- amr · it was masculine · 2fp
- amr · it was feminine · 2ms
- amr · it was feminine · 2md
- amr · it was feminine · 2mp
- amr · it was feminine · 2fd
