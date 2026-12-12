# Who the doer can be: tips

The tip each word of the lexicon gets when its doer row is missed, read from the tables in
`Tips/Tables/DoerTips*.swift` and the engine, on a card holding every chart. A word another tense
also spells gets the two-tense tip. Otherwise each word lands on the grid cell of its own pronoun,
which the doer row shows when that pronoun alone is right and Pick the verb from its meaning reads
for a wrong doer, and once more, where several pronouns are right, on the written-the-same cell the
doer row then shows. Samples list the pronouns marked right. Written by
`DoerTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter DoerTipGridTests`.

## Tips

### doer-two-tenses

> These letters also spell a word in another tense, so the row takes the doer of both readings.

Example: تَكَاتَبُوا

Words: 1300

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ, right 3ms 1s
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ, right 1s 3ms
- كتب · Form VI · māḍī maʿrūf · 3md: تَكَاتَبَا, right 3md 2md 2fd

### doer-same-hiya-anta

> In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. Both are right.

Example: تَكْتُبُ

Words: 5322

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs: تَكْتُبُ, right 3fs 2ms
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَتِّبُ, right 3fs 2ms
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَاتِبُ, right 3fs 2ms

### doer-same-huma-antuma

> In the muḍāriʿ, هُمَا (f) and أَنْتُمَا are written the same: the prefix تـ with the dual ending. All three are right.

Example: تَكْتُبَانِ

Words: 8217

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fd: تَكْتُبَانِ, right 3fd 2md 2fd
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَتِّبَانِ, right 3fd 2md 2fd
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَاتِبَانِ, right 3fd 2md 2fd

### doer-same-antuma

> أَنْتُمَا is one word for two men or two women. Both are right.

Example: كَتَبْتُمَا · اُكْتُبَا

Words: 2658

- كتب · Form I · māḍī maʿrūf · 2md: كَتَبْتُمَا, right 2md 2fd
- كتب · Form I · amr · 2md: اُكْتُبَا, right 2md 2fd
- كتب · Form II · māḍī maʿrūf · 2md: كَتَّبْتُمَا, right 2md 2fd

### doer-same-anti-antunna-yai

> In a nāqiṣ verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are written the same. Both are right.

Example: تَرْمِينَ

Words: 448

- رمي · Form I · muḍāriʿ maʿrūf marfūʿ · 2fs: تَرْمِينَ, right 2fs 2fp
- رمي · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fs: تَتَرَامَيْنَ, right 2fs 2fp
- رمي · Form VIII · muḍāriʿ maʿrūf marfūʿ · 2fs: تَرْتَمِينَ, right 2fs 2fp

### doer-same-anti-antunna

> Here أَنْتِ and أَنْتُنَّ are written the same: ـينَ is the أَنْتِ ending, and ي then ـنَ is the root's last letter with the أَنْتُنَّ ending. Both are right.

Example: تُدْعَيْنَ

Words: 304

- دعو · Form I · muḍāriʿ majhūl marfūʿ · 2fs: تُدْعَيْنَ, right 2fs 2fp
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fs: تَتَدَاعَيْنَ, right 2fs 2fp
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 2fs: تَسْتَدْعِينَ, right 2fs 2fp

### doer-same-antum-antunna

> Here أَنْتُمْ and أَنْتُنَّ are written the same: ـونَ is the أَنْتُمْ ending, and و then ـنَ is the root's last letter with the أَنْتُنَّ ending. Both are right.

Example: تَدْعُونَ

Words: 48

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَدْعُونَ, right 2mp 2fp
- بهو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَبْهُونَ, right 2mp 2fp
- سمو · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَسْمُونَ, right 2mp 2fp

### doer-same-hum-hunna

> Here هُمْ and هُنَّ are written the same: ـونَ is the هُمْ ending, and و then ـنَ is the root's last letter with the هُنَّ ending. Both are right.

Example: يَدْعُونَ

Words: 48

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَدْعُونَ, right 3mp 3fp
- بهو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَبْهُونَ, right 3mp 3fp
- سمو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَسْمُونَ, right 3mp 3fp

### irab-marfu-and-dropped-nun-alike

> Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn drops, so every one of them is right.

Example: تَرْمِي · لَنْ تَرْمِي

Words: 312

- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3fs: تَسْتَدْعِي, right 3fs 2ms 2fs
- بهو · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُبَاهِي, right 3fs 2ms 2fs
- سمو · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُسَمِّي, right 3fs 2ms 2fs

### doer-madi-huwa

> A māḍī with no ending is هُوَ.

Example: كَتَبَ

Words: 618

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ, right 3ms
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ, right 3ms
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ, right 3ms

### doer-madi-huwa-defective

> In a nāqiṣ verb, هُوَ has no ending. The ا, ى or ي on the end stands for the root's last letter.

Example: دَعَا · رَمَى

Words: 187

- دعو · Form I · māḍī maʿrūf · 3ms: دَعَا, right 3ms
- دعو · Form VI · māḍī maʿrūf · 3ms: تَدَاعَى, right 3ms
- دعو · Form X · māḍī maʿrūf · 3ms: اِسْتَدْعَى, right 3ms

### doer-madi-huma

> The ending ـَا is هُمَا.

Example: كَتَبَا

Words: 587

- كتب · Form I · māḍī maʿrūf · 3md: كَتَبَا, right 3md
- كتب · Form II · māḍī maʿrūf · 3md: كَتَّبَا, right 3md
- كتب · Form III · māḍī maʿrūf · 3md: كَاتَبَا, right 3md

### doer-madi-huma-defective

> In a nāqiṣ verb, هُمَا has a و or ي before the ending ـَا.

Example: دَعَوَا · دَعَا

Words: 169

- دعو · Form I · māḍī maʿrūf · 3md: دَعَوَا, right 3md
- دعو · Form X · māḍī maʿrūf · 3md: اِسْتَدْعَيَا, right 3md
- بهو · Form III · māḍī maʿrūf · 3md: بَاهَيَا, right 3md

### doer-madi-hum

> The ending ـوا is هُمْ.

Example: كَتَبُوا

Words: 756

- كتب · Form I · māḍī maʿrūf · 3mp: كَتَبُوا, right 3mp
- كتب · Form II · māḍī maʿrūf · 3mp: كَتَّبُوا, right 3mp
- كتب · Form III · māḍī maʿrūf · 3mp: كَاتَبُوا, right 3mp

### doer-madi-hiya

> The ending ـَتْ is هِيَ.

Example: كَتَبَتْ

Words: 913

- كتب · Form I · māḍī maʿrūf · 3fs: كَتَبَتْ, right 3fs
- كتب · Form II · māḍī maʿrūf · 3fs: كَتَّبَتْ, right 3fs
- كتب · Form III · māḍī maʿrūf · 3fs: كَاتَبَتْ, right 3fs

### doer-madi-huma-feminine

> The ending ـَتَا is هُمَا (f).

Example: كَتَبَتَا

Words: 913

- كتب · Form I · māḍī maʿrūf · 3fd: كَتَبَتَا, right 3fd
- كتب · Form II · māḍī maʿrūf · 3fd: كَتَّبَتَا, right 3fd
- كتب · Form III · māḍī maʿrūf · 3fd: كَاتَبَتَا, right 3fd

### doer-madi-hunna

> The ending ـنَ is هُنَّ.

Example: كَتَبْنَ

Words: 769

- كتب · Form I · māḍī maʿrūf · 3fp: كَتَبْنَ, right 3fp
- كتب · Form II · māḍī maʿrūf · 3fp: كَتَّبْنَ, right 3fp
- كتب · Form III · māḍī maʿrūf · 3fp: كَاتَبْنَ, right 3fp

### doer-madi-anta

> The ending ـتَ is أَنْتَ.

Example: كَتَبْتَ

Words: 913

- كتب · Form I · māḍī maʿrūf · 2ms: كَتَبْتَ, right 2ms
- كتب · Form II · māḍī maʿrūf · 2ms: كَتَّبْتَ, right 2ms
- كتب · Form III · māḍī maʿrūf · 2ms: كَاتَبْتَ, right 2ms

### doer-madi-antuma

> The ending ـتُمَا is أَنْتُمَا, for two men or two women.

Example: كَتَبْتُمَا

Words: 1826

- كتب · Form I · māḍī maʿrūf · 2md: كَتَبْتُمَا, right 2md 2fd
- كتب · Form II · māḍī maʿrūf · 2md: كَتَّبْتُمَا, right 2md 2fd
- كتب · Form III · māḍī maʿrūf · 2md: كَاتَبْتُمَا, right 2md 2fd

### doer-madi-antum

> The ending ـتُم is أَنْتُمْ.

Example: كَتَبْتُم

Words: 913

- كتب · Form I · māḍī maʿrūf · 2mp: كَتَبْتُم, right 2mp
- كتب · Form II · māḍī maʿrūf · 2mp: كَتَّبْتُم, right 2mp
- كتب · Form III · māḍī maʿrūf · 2mp: كَاتَبْتُم, right 2mp

### doer-madi-anti

> The ending ـتِ is أَنْتِ.

Example: كَتَبْتِ

Words: 913

- كتب · Form I · māḍī maʿrūf · 2fs: كَتَبْتِ, right 2fs
- كتب · Form II · māḍī maʿrūf · 2fs: كَتَّبْتِ, right 2fs
- كتب · Form III · māḍī maʿrūf · 2fs: كَاتَبْتِ, right 2fs

### doer-madi-antunna

> The ending ـتُنَّ is أَنْتُنَّ.

Example: كَتَبْتُنَّ

Words: 913

- كتب · Form I · māḍī maʿrūf · 2fp: كَتَبْتُنَّ, right 2fp
- كتب · Form II · māḍī maʿrūf · 2fp: كَتَّبْتُنَّ, right 2fp
- كتب · Form III · māḍī maʿrūf · 2fp: كَاتَبْتُنَّ, right 2fp

### doer-madi-ana

> The ending ـتُ is أَنَا.

Example: كَتَبْتُ

Words: 913

- كتب · Form I · māḍī maʿrūf · 1s: كَتَبْتُ, right 1s
- كتب · Form II · māḍī maʿrūf · 1s: كَتَّبْتُ, right 1s
- كتب · Form III · māḍī maʿrūf · 1s: كَاتَبْتُ, right 1s

### doer-madi-nahnu

> The ending ـنَا is نَحْنُ.

Example: كَتَبْنَا

Words: 913

- كتب · Form I · māḍī maʿrūf · 1p: كَتَبْنَا, right 1p
- كتب · Form II · māḍī maʿrūf · 1p: كَتَّبْنَا, right 1p
- كتب · Form III · māḍī maʿrūf · 1p: كَاتَبْنَا, right 1p

### doer-mudari-huwa

> The prefix يـ with no ending is هُوَ.

Example: يَكْتُبُ

Words: 2139

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ, right 3ms
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ, right 3ms
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ, right 3ms

### doer-mudari-huwa-defective

> In a nāqiṣ verb, the prefix يـ with no ending is هُوَ. A و, ي or ى on the end stands for the root's last letter.

Example: يَدْعُو · يَرْمِي

Words: 600

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَدْعُو, right 3ms
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَدَاعَى, right 3ms
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَدْعِي, right 3ms

### doer-mudari-huma

> The prefix يـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا.

Example: يَكْتُبَانِ · لَنْ يَكْتُبَا

Words: 2139

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3md: يَكْتُبَانِ, right 3md
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَتِّبَانِ, right 3md
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَاتِبَانِ, right 3md

### doer-mudari-huma-defective

> In a nāqiṣ verb, the prefix يـ with a و or ي before the ending ـَانِ, or ـَا once the nūn drops, is هُمَا. The و or ي has a fatḥa.

Example: لَنْ يَدْعُوَا · لَنْ يَدْعُوا

Words: 600

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3md: يَدْعُوَانِ, right 3md
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3md: يَتَدَاعَيَانِ, right 3md
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3md: يَسْتَدْعِيَانِ, right 3md

### doer-mudari-hum

> The prefix يـ with the ending ـونَ, or ـوا once the nūn drops, is هُمْ.

Example: يَكْتُبُونَ · لَنْ يَكْتُبُوا

Words: 2739

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَكْتُبُونَ, right 3mp
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3mp: يُكَتِّبُونَ, right 3mp
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3mp: يُكَاتِبُونَ, right 3mp

### doer-mudari-hiya-or-anta

> The prefix تـ with no ending is هِيَ or أَنْتَ.

Example: تَكْتُبُ

Words: 4278

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs: تَكْتُبُ, right 3fs 2ms
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَتِّبُ, right 3fs 2ms
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُكَاتِبُ, right 3fs 2ms

### doer-mudari-hiya-or-anta-defective

> In a nāqiṣ verb, the prefix تـ with no ending is هِيَ or أَنْتَ. A و, ي or ى on the end stands for the root's last letter.

Example: تَدْعُو · تَرْمِي

Words: 1200

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs: تَدْعُو, right 3fs 2ms
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3fs: تَتَدَاعَى, right 3fs 2ms
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3fs: تَسْتَدْعِي, right 3fs 2ms 2fs

### doer-mudari-huma-feminine-or-antuma

> The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا.

Example: تَكْتُبَانِ · لَنْ تَكْتُبَا

Words: 6417

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fd: تَكْتُبَانِ, right 3fd 2md 2fd
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَتِّبَانِ, right 3fd 2md 2fd
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fd: تُكَاتِبَانِ, right 3fd 2md 2fd

### doer-mudari-huma-feminine-or-antuma-defective

> In a nāqiṣ verb, the prefix تـ with a و or ي before the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا. The و or ي has a fatḥa.

Example: لَنْ تَدْعُوَا · لَنْ تَدْعُوا

Words: 1800

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3fd: تَدْعُوَانِ, right 3fd 2md 2fd
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3fd: تَتَدَاعَيَانِ, right 3fd 2md 2fd
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3fd: تَسْتَدْعِيَانِ, right 3fd 2md 2fd

### doer-mudari-hunna

> The prefix يـ with the ending ـْنَ is هُنَّ.

Example: يَكْتُبْنَ

Words: 2139

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fp: يَكْتُبْنَ, right 3fp
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَتِّبْنَ, right 3fp
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَاتِبْنَ, right 3fp

### doer-mudari-hunna-defective

> In a nāqiṣ verb, هُنَّ is the prefix يـ, then the root's last letter as و or ي, then ـنَ.

Example: يَدْعُونَ · يَرْمِينَ

Words: 600

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3fp: يَدْعُونَ, right 3mp 3fp
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3fp: يَتَدَاعَيْنَ, right 3fp
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3fp: يَسْتَدْعِينَ, right 3fp

### doer-mudari-antum

> The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is أَنْتُمْ.

Example: تَكْتُبُونَ · لَنْ تَكْتُبُوا

Words: 2739

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 2mp: تَكْتُبُونَ, right 2mp
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 2mp: تُكَتِّبُونَ, right 2mp
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 2mp: تُكَاتِبُونَ, right 2mp

### doer-mudari-anti

> The prefix تـ with the ending ـينَ, or ـي once the nūn drops, is أَنْتِ.

Example: تَكْتُبِينَ · لَنْ تَكْتُبِي

Words: 2403

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 2fs: تَكْتُبِينَ, right 2fs
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 2fs: تُكَتِّبِينَ, right 2fs
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 2fs: تُكَاتِبِينَ, right 2fs

### doer-mudari-anti-defective-yai

> In a nāqiṣ verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are both the prefix تـ with ـينَ. Once the nūn drops, ـي alone is أَنْتِ.

Example: تَرْمِينَ · لَنْ تَرْمِي

Words: 336

- رمي · Form I · muḍāriʿ maʿrūf marfūʿ · 2fs: تَرْمِينَ, right 2fs 2fp
- رمي · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fs: تَتَرَامَيْنَ, right 2fs 2fp
- رمي · Form VIII · muḍāriʿ maʿrūf marfūʿ · 2fs: تَرْتَمِينَ, right 2fs 2fp

### doer-mudari-antunna

> The prefix تـ with the ending ـْنَ is أَنْتُنَّ.

Example: تَكْتُبْنَ

Words: 2139

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 2fp: تَكْتُبْنَ, right 2fp
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 2fp: تُكَتِّبْنَ, right 2fp
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 2fp: تُكَاتِبْنَ, right 2fp

### doer-mudari-antunna-defective

> In a nāqiṣ verb, أَنْتُنَّ is the prefix تـ, then the root's last letter as و or ي, then ـنَ.

Example: تَدْعُونَ · تُدْعَيْنَ

Words: 264

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 2fp: تَدْعُونَ, right 2mp 2fp
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fp: تَتَدَاعَيْنَ, right 2fs 2fp
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 2fp: تَسْتَدْعِينَ, right 2fs 2fp

### doer-mudari-antunna-defective-yai

> In a nāqiṣ verb whose root ends in ي, أَنْتُنَّ is the prefix تـ, the root's ي, then ـنَ. The marfūʿ أَنْتِ is written the same.

Example: تَرْمِينَ

Words: 336

- رمي · Form I · muḍāriʿ maʿrūf marfūʿ · 2fp: تَرْمِينَ, right 2fs 2fp
- رمي · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fp: تَتَرَامَيْنَ, right 2fs 2fp
- رمي · Form VIII · muḍāriʿ maʿrūf marfūʿ · 2fp: تَرْتَمِينَ, right 2fs 2fp

### doer-mudari-ana

> The prefix أ is أَنَا.

Example: أَكْتُبُ

Words: 2477

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 1s: أَكْتُبُ, right 1s
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 1s: أُكَتِّبُ, right 1s
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 1s: أُكَاتِبُ, right 1s

### doer-mudari-ana-hamzated

> The prefix أ is أَنَا. Before the root's hamza it is written آ.

Example: آخُذُ · أَكْتُبُ

Words: 175

- ءخذ · Form I · muḍāriʿ maʿrūf marfūʿ · 1s: آخُذُ, right 1s
- ءخذ · Form III · muḍāriʿ maʿrūf marfūʿ · 1s: أُؤَاخِذُ, right 1s
- ءكل · Form II · muḍāriʿ maʿrūf marfūʿ · 1s: أُؤَكِّلُ, right 1s

### doer-mudari-nahnu

> The prefix نـ is نَحْنُ.

Example: نَكْتُبُ

Words: 2739

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 1p: نَكْتُبُ, right 1p
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 1p: نُكَتِّبُ, right 1p
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 1p: نُكَاتِبُ, right 1p

### doer-amr-anta

> An amr with no ending is أَنْتَ.

Example: اُكْتُبْ

Words: 539

- كتب · Form I · amr · 2ms: اُكْتُبْ, right 2ms
- كتب · Form II · amr · 2ms: كَتِّبْ, right 2ms
- كتب · Form III · amr · 2ms: كَاتِبْ, right 2ms

### doer-amr-antuma

> The ending ـَا is أَنْتُمَا, for two men or two women.

Example: اُكْتُبَا

Words: 636

- كتب · Form I · amr · 2md: اُكْتُبَا, right 2md 2fd
- كتب · Form II · amr · 2md: كَتِّبَا, right 2md 2fd
- كتب · Form III · amr · 2md: كَاتِبَا, right 2md 2fd

### doer-amr-antuma-defective

> In a nāqiṣ verb, أَنْتُمَا has a و or ي with a fatḥa before the ending ـَا.

Example: اُدْعُوَا · اُدْعُوا

Words: 196

- دعو · Form I · amr · 2md: اُدْعُوَا, right 2md 2fd
- دعو · Form X · amr · 2md: اِسْتَدْعِيَا, right 2md 2fd
- بهو · Form III · amr · 2md: بَاهِيَا, right 2md 2fd

### doer-amr-antum

> The ending ـوا is أَنْتُمْ.

Example: اُكْتُبُوا

Words: 416

- كتب · Form I · amr · 2mp: اُكْتُبُوا, right 2mp
- كتب · Form II · amr · 2mp: كَتِّبُوا, right 2mp
- كتب · Form III · amr · 2mp: كَاتِبُوا, right 2mp

### doer-amr-anti

> The ending ـي is أَنْتِ.

Example: اُكْتُبِي

Words: 573

- كتب · Form I · amr · 2fs: اُكْتُبِي, right 2fs
- كتب · Form II · amr · 2fs: كَتِّبِي, right 2fs
- كتب · Form III · amr · 2fs: كَاتِبِي, right 2fs

### doer-amr-antunna

> The ending ـْنَ is أَنْتُنَّ.

Example: اُكْتُبْنَ

Words: 333

- كتب · Form I · amr · 2fp: اُكْتُبْنَ, right 2fp
- كتب · Form II · amr · 2fp: كَتِّبْنَ, right 2fp
- كتب · Form III · amr · 2fp: كَاتِبْنَ, right 2fp

### doer-amr-antunna-defective

> In a nāqiṣ verb, أَنْتُنَّ ends in the root's last letter as و or ي, then ـنَ.

Example: اُدْعُونَ · اِرْمِينَ

Words: 98

- دعو · Form I · amr · 2fp: اُدْعُونَ, right 2fp
- دعو · Form X · amr · 2fp: اِسْتَدْعِينَ, right 2fp
- بهو · Form III · amr · 2fp: بَاهِينَ, right 2fp

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- māḍī · it was 3ms · lafif_mafruq
- māḍī · it was 3ms · lafif_maqrun
- māḍī · it was 3md · lafif_mafruq
- māḍī · it was 3md · lafif_maqrun
- māḍī · it was 3mp · lafif_mafruq
- māḍī · it was 3mp · lafif_maqrun
- māḍī · it was 3fs · lafif_mafruq
- māḍī · it was 3fs · lafif_maqrun
- māḍī · it was 3fd · lafif_mafruq
- māḍī · it was 3fd · lafif_maqrun
- māḍī · it was 3fp · lafif_mafruq
- māḍī · it was 3fp · lafif_maqrun
- māḍī · it was 2ms · lafif_mafruq
- māḍī · it was 2ms · lafif_maqrun
- māḍī · it was 2md · lafif_mafruq
- māḍī · it was 2md · lafif_maqrun
- māḍī · it was 2mp · lafif_mafruq
- māḍī · it was 2mp · lafif_maqrun
- māḍī · it was 2fs · lafif_mafruq
- māḍī · it was 2fs · lafif_maqrun
- māḍī · it was 2fd · lafif_mafruq
- māḍī · it was 2fd · lafif_maqrun
- māḍī · it was 2fp · lafif_mafruq
- māḍī · it was 2fp · lafif_maqrun
- māḍī · it was 1s · lafif_mafruq
- māḍī · it was 1s · lafif_maqrun
- māḍī · it was 1p · lafif_mafruq
- māḍī · it was 1p · lafif_maqrun
- muḍāriʿ · it was 3ms · lafif_mafruq
- muḍāriʿ · it was 3ms · lafif_maqrun
- muḍāriʿ · it was 3md · lafif_mafruq
- muḍāriʿ · it was 3md · lafif_maqrun
- muḍāriʿ · it was 3mp · lafif_mafruq
- muḍāriʿ · it was 3mp · lafif_maqrun
- muḍāriʿ · it was 3fs · lafif_mafruq
- muḍāriʿ · it was 3fs · lafif_maqrun
- muḍāriʿ · it was 3fd · lafif_mafruq
- muḍāriʿ · it was 3fd · lafif_maqrun
- muḍāriʿ · it was 3fp · lafif_mafruq
- muḍāriʿ · it was 3fp · lafif_maqrun
- muḍāriʿ · it was 2ms · lafif_mafruq
- muḍāriʿ · it was 2ms · lafif_maqrun
- muḍāriʿ · it was 2md · lafif_mafruq
- muḍāriʿ · it was 2md · lafif_maqrun
- muḍāriʿ · it was 2mp · lafif_mafruq
- muḍāriʿ · it was 2mp · lafif_maqrun
- muḍāriʿ · it was 2fs · lafif_mafruq
- muḍāriʿ · it was 2fs · lafif_maqrun
- muḍāriʿ · it was 2fd · lafif_mafruq
- muḍāriʿ · it was 2fd · lafif_maqrun
- muḍāriʿ · it was 2fp · lafif_mafruq
- muḍāriʿ · it was 2fp · lafif_maqrun
- muḍāriʿ · it was 1s · lafif_mafruq
- muḍāriʿ · it was 1s · lafif_maqrun
- muḍāriʿ · it was 1p · lafif_mafruq
- muḍāriʿ · it was 1p · lafif_maqrun
- amr · it was 2ms · lafif_mafruq
- amr · it was 2ms · lafif_maqrun
- amr · it was 2md · lafif_mafruq
- amr · it was 2md · lafif_maqrun
- amr · it was 2mp · lafif_mafruq
- amr · it was 2mp · lafif_maqrun
- amr · it was 2fs · lafif_mafruq
- amr · it was 2fs · lafif_maqrun
- amr · it was 2fd · lafif_mafruq
- amr · it was 2fd · lafif_maqrun
- amr · it was 2fp · lafif_mafruq
- amr · it was 2fp · lafif_maqrun
