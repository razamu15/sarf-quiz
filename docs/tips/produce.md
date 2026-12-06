# Write the word: tips

The tip each word of the lexicon gets when it is typed wrongly, read from the grids in
`Tips/Tables/ProduceTips*.swift` and the engine. Each word counts three times: once in the ending
grid for its tense and mood, once in the vowel grid for its tense and voice, once in the letters
grid. Written by `ProduceTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter ProduceTip`.

## Tips

### produce-raf-damma

> A marfūʿ muḍāriʿ ends in a ḍamma.

Example: يَكْتُبُ

Words: 3565

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ

### produce-raf-naqis-bare

> In a defective verb the marfūʿ ends in a bare wāw, yāʾ or alif, with no vowel on it.

Example: يَدْعُو · يَرْمِي · يَنْسَى

Words: 1000

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَدْعُو
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَدَاعَى
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَدْعِي

### produce-nun-kept

> Marfūʿ keeps the nūn at the end, with a kasra after the alif of two and a fatḥa elsewhere.

Example: يَكْتُبَانِ · يَكْتُبُونَ

Words: 6391

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3md: يَكْتُبَانِ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَتِّبَانِ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَاتِبَانِ

### produce-nun-al-niswa

> The nūn of هُنَّ and أَنْتُنَّ ends the muḍāriʿ in every mood, with a fatḥa.

Example: يَكْتُبْنَ · لَنْ يَكْتُبْنَ

Words: 5478

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fp: يَكْتُبْنَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَتِّبْنَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَاتِبْنَ

### produce-nasb-fatha

> A manṣūb muḍāriʿ ends in a fatḥa.

Example: لَنْ يَكْتُبَ

Words: 3565

- كتب · Form I · muḍāriʿ maʿrūf manṣūb · 3ms: يَكْتُبَ
- كتب · Form II · muḍāriʿ maʿrūf manṣūb · 3ms: يُكَتِّبَ
- كتب · Form III · muḍāriʿ maʿrūf manṣūb · 3ms: يُكَاتِبَ

### produce-nasb-naqis

> In a defective verb, manṣūb puts a fatḥa on a last wāw or yāʾ. A last alif takes none.

Example: لَنْ يَرْمِيَ · لَنْ يَنْسَى

Words: 1000

- دعو · Form I · muḍāriʿ maʿrūf manṣūb · 3ms: يَدْعُوَ
- دعو · Form VI · muḍāriʿ maʿrūf manṣūb · 3ms: يَتَدَاعَى
- دعو · Form X · muḍāriʿ maʿrūf manṣūb · 3ms: يَسْتَدْعِيَ

### produce-nun-dropped

> Manṣūb and majzūm drop the nūn of two, of the masculine plural and of أَنْتِ. A plural wāw then takes an alif after it.

Example: يَكْتُبُونَ · لَنْ يَكْتُبُوا

Words: 12782

- كتب · Form I · muḍāriʿ maʿrūf manṣūb · 3md: يَكْتُبَا
- كتب · Form II · muḍāriʿ maʿrūf manṣūb · 3md: يُكَتِّبَا
- كتب · Form III · muḍāriʿ maʿrūf manṣūb · 3md: يُكَاتِبَا

### produce-jazm-sukun

> A majzūm muḍāriʿ ends in a sukūn.

Example: لَمْ يَكْتُبْ

Words: 2060

- كتب · Form I · muḍāriʿ maʿrūf majzūm · 3ms: يَكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf majzūm · 3ms: يُكَتِّبْ
- كتب · Form III · muḍāriʿ maʿrūf majzūm · 3ms: يُكَاتِبْ

### produce-jazm-hollow

> Majzūm puts a sukūn on the last letter. In a hollow verb, a long vowel before it drops.

Example: يَقُولُ · لَمْ يَقُلْ

Words: 700

- قول · Form I · muḍāriʿ maʿrūf majzūm · 3ms: يَقُلْ
- قول · Form II · muḍāriʿ maʿrūf majzūm · 3ms: يُقَوِّلْ
- قول · Form III · muḍāriʿ maʿrūf majzūm · 3ms: يُقَاوِلْ

### produce-jazm-doubled

> In a doubled verb whose last letter has a shadda, majzūm puts a fatḥa on it. Without the shadda it takes a sukūn.

Example: لَمْ يَمُدَّ · لَمْ يُمَدِّدْ

Words: 805

- مدد · Form I · muḍāriʿ maʿrūf majzūm · 3ms: يَمُدَّ
- مدد · Form II · muḍāriʿ maʿrūf majzūm · 3ms: يُمَدِّدْ
- مدد · Form IV · muḍāriʿ maʿrūf majzūm · 3ms: يُمِدَّ

### produce-jazm-naqis-drops

> In a defective verb, majzūm drops the last wāw, yāʾ or alif.

Example: لَمْ يَدْعُ · لَمْ يَرْمِ · لَمْ يَنْسَ

Words: 1000

- دعو · Form I · muḍāriʿ maʿrūf majzūm · 3ms: يَدْعُ
- دعو · Form VI · muḍāriʿ maʿrūf majzūm · 3ms: يَتَدَاعَ
- دعو · Form X · muḍāriʿ maʿrūf majzūm · 3ms: يَسْتَدْعِ

### produce-madi-ta

> In the māḍī, ـتُ is أَنَا, ـتَ is أَنْتَ and ـتِ is أَنْتِ.

Example: كَتَبْتُ · كَتَبْتَ · كَتَبْتِ

Words: 2739

- كتب · Form I · māḍī maʿrūf · 2ms: كَتَبْتَ
- كتب · Form II · māḍī maʿrūf · 2ms: كَتَّبْتَ
- كتب · Form III · māḍī maʿrūf · 2ms: كَاتَبْتَ

### produce-madi-huwa-fatha

> The māḍī of هُوَ ends in a fatḥa.

Example: كَتَبَ

Words: 713

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ

### produce-madi-hiya-sukun

> The māḍī of هِيَ ends in a tāʾ with a sukūn.

Example: كَتَبَتْ

Words: 913

- كتب · Form I · māḍī maʿrūf · 3fs: كَتَبَتْ
- كتب · Form II · māḍī maʿrūf · 3fs: كَتَّبَتْ
- كتب · Form III · māḍī maʿrūf · 3fs: كَاتَبَتْ

### produce-madi-hum-waw-alif

> The māḍī of هُمْ ends in a wāw with an alif written after it.

Example: كَتَبُوا

Words: 913

- كتب · Form I · māḍī maʿrūf · 3mp: كَتَبُوا
- كتب · Form II · māḍī maʿrūf · 3mp: كَتَّبُوا
- كتب · Form III · māḍī maʿrūf · 3mp: كَاتَبُوا

### produce-amr-ends-as-majzum

> The amr ends as the majzūm muḍāriʿ does.

Example: لَمْ تَكْتُبْ · اُكْتُبْ

Words: 3438

- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · amr · 2ms: كَتِّبْ
- كتب · Form III · amr · 2ms: كَاتِبْ

### produce-mudari-form-i-vowels

> In Form I the prefix takes a fatḥa, and the vowel before the last root letter comes with the verb.

Example: يَكْتُبُ · يَضْرِبُ · يَفْتَحُ

Words: 2016

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- وجب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَجِبُ
- يءس · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَيْأَسُ

### produce-mudari-forms-ii-to-iv-vowels

> In Forms II, III and IV the prefix takes a ḍamma and the letter before the last root letter a kasra.

Example: يُكَتِّبُ · يُكْرِمُ

Words: 6132

- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ
- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ

### produce-mudari-forms-v-and-vi-vowels

> In Forms V and VI the prefix and the letter before the last root letter both take a fatḥa.

Example: يَتَكَتَّبُ · يَتَكَاتَبُ

Words: 3486

- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ
- خرج · Form V · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَخَرَّجُ
- ءمر · Form V · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَأَمَّرُ

### produce-mudari-forms-vii-to-x-vowels

> In Forms VII, VIII and X the prefix takes a fatḥa and the letter before the last root letter a kasra.

Example: يَنْكَسِرُ · يَسْتَخْرِجُ

Words: 2184

- كتب · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتَتِبُ
- كتب · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَكْتِبُ
- كسر · Form VII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَنْكَسِرُ

### produce-mudari-majhul-vowels

> A majhūl muḍāriʿ takes a ḍamma on the prefix and a fatḥa before the last root letter.

Example: يُكْتَبُ · يُسْتَخْرَجُ

Words: 8358

- كتب · Form I · muḍāriʿ majhūl marfūʿ · 3ms: يُكْتَبُ
- كتب · Form II · muḍāriʿ majhūl marfūʿ · 3ms: يُكَتَّبُ
- كتب · Form III · muḍāriʿ majhūl marfūʿ · 3ms: يُكَاتَبُ

### produce-mudari-prefix-vowel

> The muḍāriʿ prefix takes a ḍamma in Forms II, III and IV and in the majhūl, and a fatḥa otherwise.

Example: يُكْرِمُ · يُكْتَبُ · يَكْتُبُ

Words: 15540

- ءخذ · Form I · muḍāriʿ majhūl marfūʿ · 3ms: يُؤْخَذُ
- ءكل · Form II · muḍāriʿ majhūl marfūʿ · 3ms: يُؤَكَّلُ
- ءذن · Form IV · muḍāriʿ majhūl marfūʿ · 3ms: يُؤْذَنُ

### produce-madi-form-i-vowels

> In Form I the māḍī opens on a fatḥa, and the vowel before the last root letter comes with the verb.

Example: كَتَبَ · شَرِبَ · كَرُمَ

Words: 1092

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- مدد · Form I · māḍī maʿrūf · 3ms: مَدَّ
- وجب · Form I · māḍī maʿrūf · 3ms: وَجَبَ

### produce-madi-forms-ii-to-vi-vowels

> In Forms II to VI the maʿrūf māḍī opens on a fatḥa and has a fatḥa before the last root letter.

Example: كَتَّبَ · تَكَاتَبَ

Words: 3024

- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ
- كتب · Form IV · māḍī maʿrūf · 3ms: أَكْتَبَ

### produce-madi-forms-vii-to-x-vowels

> In Forms VII, VIII and X the maʿrūf māḍī opens on a kasra and has a fatḥa before the last root letter.

Example: اِنْكَسَرَ · اِسْتَخْرَجَ

Words: 882

- كتب · Form VIII · māḍī maʿrūf · 3ms: اِكْتَتَبَ
- كتب · Form X · māḍī maʿrūf · 3ms: اِسْتَكْتَبَ
- كسر · Form VII · māḍī maʿrūf · 3ms: اِنْكَسَرَ

### produce-madi-majhul-vowels

> A majhūl māḍī opens on a ḍamma and has a kasra before the last root letter.

Example: كُتِبَ · اُسْتُخْرِجَ

Words: 3094

- كتب · Form I · māḍī majhūl · 3ms: كُتِبَ
- كتب · Form II · māḍī majhūl · 3ms: كُتِّبَ
- كتب · Form III · māḍī majhūl · 3ms: كُوتِبَ

### produce-madi-first-vowel

> The māḍī opens on a ḍamma in the majhūl. In the maʿrūf it opens on a fatḥa in Forms I to VI and a kasra in Forms VII to X.

Example: كُتِبَ · كَتَبَ · اِنْكَسَرَ

Words: 4074

- ءخذ · Form I · māḍī maʿrūf · 3ms: أَخَذَ
- ءكل · Form II · māḍī maʿrūf · 3ms: أَكَّلَ
- بدء · Form VIII · māḍī maʿrūf · 3ms: اِبْتَدَأَ

### produce-amr-form-i-vowels

> The amr's opening alif takes a ḍamma when the vowel before the last root letter is a ḍamma, and a kasra otherwise.

Example: اُكْتُبْ · اِضْرِبْ

Words: 186

- كتب · Form I · amr · 2ms: اُكْتُبْ
- يءس · Form I · amr · 2ms: اِيئَسْ
- نصر · Form I · amr · 2ms: اُنْصُرْ

### produce-amr-drops-the-prefix

> The amr is the majzūm muḍāriʿ without its prefix.

Example: تُكَتِّبْ · كَتِّبْ

Words: 1350

- كتب · Form II · amr · 2ms: كَتِّبْ
- كتب · Form III · amr · 2ms: كَاتِبْ
- كتب · Form VI · amr · 2ms: تَكَاتَبْ

### produce-amr-form-iv-vowels

> In Form IV the amr opens on a hamza with a fatḥa, then follows the majzūm muḍāriʿ.

Example: تُكْرِمْ · أَكْرِمْ

Words: 342

- كتب · Form IV · amr · 2ms: أَكْتِبْ
- مدد · Form IV · amr · 2ms: أَمِدَّ
- قول · Form IV · amr · 2ms: أَقِلْ

### produce-amr-forms-vii-to-x-vowels

> In Forms VII, VIII and X the amr opens on an alif with a kasra, then follows the majzūm muḍāriʿ.

Example: تَسْتَخْرِجْ · اِسْتَخْرِجْ

Words: 606

- كتب · Form VIII · amr · 2ms: اِكْتَتِبْ
- كتب · Form X · amr · 2ms: اِسْتَكْتِبْ
- كسر · Form VII · amr · 2ms: اِنْكَسِرْ

### produce-form-ii-letters

> Form II doubles the middle root letter.

Example: كَتَّبَ · يُكَتِّبُ

Words: 10334

- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- كتب · Form II · amr · 2ms: كَتِّبْ

### produce-form-iii-letters

> Form III puts an alif after the first root letter, or a wāw in the majhūl māḍī.

Example: كَاتَبَ · كُوتِبَ

Words: 4602

- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ
- كتب · Form III · amr · 2ms: كَاتِبْ

### produce-form-iv-letters

> Form IV adds a hamza before the root in the māḍī and the amr. The muḍāriʿ has none.

Example: أَكْرَمَ · أَكْرِمْ · يُكْرِمُ

Words: 8514

- كتب · Form IV · māḍī maʿrūf · 3ms: أَكْتَبَ
- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ
- كتب · Form IV · amr · 2ms: أَكْتِبْ

### produce-form-v-letters

> Form V adds a tāʾ before the root and doubles the middle root letter.

Example: تَكَتَّبَ · يَتَكَتَّبُ

Words: 5224

- خرج · Form V · māḍī maʿrūf · 3ms: تَخَرَّجَ
- خرج · Form V · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَخَرَّجُ
- خرج · Form V · amr · 2ms: تَخَرَّجْ

### produce-form-vi-letters

> Form VI adds a tāʾ before the root and an alif after the first root letter, or a wāw in the majhūl māḍī.

Example: تَكَاتَبَ · تُكُوتِبَ

Words: 3206

- كتب · Form VI · māḍī maʿrūf · 3ms: تَكَاتَبَ
- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ
- كتب · Form VI · amr · 2ms: تَكَاتَبْ

### produce-form-vii-letters

> Form VII adds نْ before the root.

Example: اِنْكَسَرَ · يَنْكَسِرُ

Words: 806

- كسر · Form VII · māḍī maʿrūf · 3ms: اِنْكَسَرَ
- كسر · Form VII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَنْكَسِرُ
- كسر · Form VII · amr · 2ms: اِنْكَسِرْ

### produce-form-viii-letters

> Form VIII adds a tāʾ after the first root letter.

Example: اِكْتَتَبَ · يَكْتَتِبُ

Words: 2538

- كتب · Form VIII · māḍī maʿrūf · 3ms: اِكْتَتَبَ
- كتب · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتَتِبُ
- كتب · Form VIII · amr · 2ms: اِكْتَتِبْ

### produce-form-x-letters

> Form X adds سْت before the root.

Example: اِسْتَخْرَجَ · يَسْتَخْرِجُ

Words: 4836

- كتب · Form X · māḍī maʿrūf · 3ms: اِسْتَكْتَبَ
- كتب · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَكْتِبُ
- كتب · Form X · amr · 2ms: اِسْتَكْتِبْ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|
| letters · Form I · salim | 2378 | كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ |
| ending · māḍī · 3md · salim | 187 | كتب · Form I · māḍī maʿrūf · 3md: كَتَبَا |
| ending · māḍī · 3fd · salim | 187 | كتب · Form I · māḍī maʿrūf · 3fd: كَتَبَتَا |
| ending · māḍī · 3fp · salim | 187 | كتب · Form I · māḍī maʿrūf · 3fp: كَتَبْنَ |
| ending · māḍī · 2md · salim | 187 | كتب · Form I · māḍī maʿrūf · 2md: كَتَبْتُمَا |
| ending · māḍī · 2mp · salim | 187 | كتب · Form I · māḍī maʿrūf · 2mp: كَتَبْتُم |
| ending · māḍī · 2fd · salim | 187 | كتب · Form I · māḍī maʿrūf · 2fd: كَتَبْتُمَا |
| ending · māḍī · 2fp · salim | 187 | كتب · Form I · māḍī maʿrūf · 2fp: كَتَبْتُنَّ |
| ending · māḍī · 1p · salim | 187 | كتب · Form I · māḍī maʿrūf · 1p: كَتَبْنَا |
| letters · Form I · mahmuz | 1378 | ءخذ · Form I · māḍī maʿrūf · 3ms: أَخَذَ |
| ending · māḍī · 3md · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 3md: أَخَذَا |
| ending · māḍī · 3fd · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 3fd: أَخَذَتَا |
| ending · māḍī · 3fp · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 3fp: أَخَذْنَ |
| ending · māḍī · 2md · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 2md: أَخَذْتُمَا |
| ending · māḍī · 2mp · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 2mp: أَخَذْتُم |
| ending · māḍī · 2fd · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 2fd: أَخَذْتُمَا |
| ending · māḍī · 2fp · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 2fp: أَخَذْتُنَّ |
| ending · māḍī · 1p · mahmuz | 60 | ءخذ · Form I · māḍī maʿrūf · 1p: أَخَذْنَا |
| vowels · muḍāriʿ maʿrūf · Form I · mahmuz | 630 | ءخذ · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَأْخُذُ |
| vowels · amr · Form I · mahmuz | 90 | ءخذ · Form I · amr · 2ms: خُذْ |
| vowels · māḍī maʿrūf · Form III · mahmuz | 28 | ءخذ · Form III · māḍī maʿrūf · 3ms: آخَذَ |
| vowels · amr · Form III · mahmuz | 12 | ءخذ · Form III · amr · 2ms: آخِذْ |
| vowels · amr · Form II · mahmuz | 30 | ءكل · Form II · amr · 2ms: أَكِّلْ |
| vowels · māḍī maʿrūf · Form IV · mahmuz | 84 | ءذن · Form IV · māḍī maʿrūf · 3ms: آذَنَ |
| letters · Form IV · mahmuz | 652 | ءذن · Form IV · māḍī maʿrūf · 3ms: آذَنَ |
| vowels · amr · Form IV · mahmuz | 36 | ءذن · Form IV · amr · 2ms: آذِنْ |
| letters · Form I · mudaaf | 2868 | مدد · Form I · māḍī maʿrūf · 3ms: مَدَّ |
| ending · māḍī · 3md · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 3md: مَدَّا |
| ending · māḍī · 3fd · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 3fd: مَدَّتَا |
| ending · māḍī · 3fp · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 3fp: مَدَدْنَ |
| ending · māḍī · 2md · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 2md: مَدَدْتُمَا |
| ending · māḍī · 2mp · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 2mp: مَدَدْتُم |
| ending · māḍī · 2fd · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 2fd: مَدَدْتُمَا |
| ending · māḍī · 2fp · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 2fp: مَدَدْتُنَّ |
| ending · māḍī · 1p · mudaaf | 161 | مدد · Form I · māḍī maʿrūf · 1p: مَدَدْنَا |
| vowels · amr · Form I · mudaaf | 180 | مدد · Form I · amr · 2ms: مُدَّ |
| letters · Form I · mithal_waw | 1670 | وجب · Form I · māḍī maʿrūf · 3ms: وَجَبَ |
| ending · māḍī · 3md · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 3md: وَجَبَا |
| ending · māḍī · 3fd · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 3fd: وَجَبَتَا |
| ending · māḍī · 3fp · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 3fp: وَجَبْنَ |
| ending · māḍī · 2md · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 2md: وَجَبْتُمَا |
| ending · māḍī · 2mp · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 2mp: وَجَبْتُم |
| ending · māḍī · 2fd · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 2fd: وَجَبْتُمَا |
| ending · māḍī · 2fp · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 2fp: وَجَبْتُنَّ |
| ending · māḍī · 1p · mithal_waw | 115 | وجب · Form I · māḍī maʿrūf · 1p: وَجَبْنَا |
| vowels · amr · Form I · mithal_waw | 102 | وجب · Form I · amr · 2ms: جِبْ |
| vowels · amr · Form IV · mithal_waw | 66 | وجب · Form IV · amr · 2ms: أَوْجِبْ |
| letters · Form VIII · mithal_waw | 484 | وصل · Form VIII · māḍī maʿrūf · 3ms: اِتَّصَلَ |
| letters · Form I · mithal_ya | 552 | يءس · Form I · māḍī maʿrūf · 3ms: يَئِسَ |
| ending · māḍī · 3md · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 3md: يَئِسَا |
| ending · māḍī · 3fd · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 3fd: يَئِسَتَا |
| ending · māḍī · 3fp · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 3fp: يَئِسْنَ |
| ending · māḍī · 2md · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 2md: يَئِسْتُمَا |
| ending · māḍī · 2mp · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 2mp: يَئِسْتُم |
| ending · māḍī · 2fd · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 2fd: يَئِسْتُمَا |
| ending · māḍī · 2fp · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 2fp: يَئِسْتُنَّ |
| ending · māḍī · 1p · mithal_ya | 50 | يءس · Form I · māḍī maʿrūf · 1p: يَئِسْنَا |
| vowels · amr · Form IV · mithal_ya | 42 | يءس · Form IV · amr · 2ms: أَيْئِسْ |
| vowels · māḍī maʿrūf · Form I · ajwaf_waw | 210 | قول · Form I · māḍī maʿrūf · 3ms: قَالَ |
| letters · Form I · ajwaf_waw | 1266 | قول · Form I · māḍī maʿrūf · 3ms: قَالَ |
| ending · māḍī · 3md · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 3md: قَالَا |
| ending · māḍī · 3fd · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 3fd: قَالَتَا |
| ending · māḍī · 3fp · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 3fp: قُلْنَ |
| ending · māḍī · 2md · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 2md: قُلْتُمَا |
| ending · māḍī · 2mp · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 2mp: قُلْتُم |
| ending · māḍī · 2fd · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 2fd: قُلْتُمَا |
| ending · māḍī · 2fp · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 2fp: قُلْتُنَّ |
| ending · māḍī · 1p · ajwaf_waw | 84 | قول · Form I · māḍī maʿrūf · 1p: قُلْنَا |
| vowels · māḍī majhūl · Form I · ajwaf_waw | 84 | قول · Form I · māḍī majhūl · 3ms: قِيلَ |
| vowels · amr · Form I · ajwaf_waw | 90 | قول · Form I · amr · 2ms: قُلْ |
| vowels · māḍī maʿrūf · Form I · ajwaf_ya | 154 | سير · Form I · māḍī maʿrūf · 3ms: سَارَ |
| letters · Form I · ajwaf_ya | 906 | سير · Form I · māḍī maʿrūf · 3ms: سَارَ |
| ending · māḍī · 3md · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 3md: سَارَا |
| ending · māḍī · 3fd · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 3fd: سَارَتَا |
| ending · māḍī · 3fp · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 3fp: سِرْنَ |
| ending · māḍī · 2md · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 2md: سِرْتُمَا |
| ending · māḍī · 2mp · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 2mp: سِرْتُم |
| ending · māḍī · 2fd · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 2fd: سِرْتُمَا |
| ending · māḍī · 2fp · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 2fp: سِرْتُنَّ |
| ending · māḍī · 1p · ajwaf_ya | 56 | سير · Form I · māḍī maʿrūf · 1p: سِرْنَا |
| vowels · amr · Form I · ajwaf_ya | 66 | سير · Form I · amr · 2ms: سِرْ |
| vowels · māḍī majhūl · Form I · ajwaf_ya | 56 | بيع · Form I · māḍī majhūl · 3ms: بِيعَ |
| letters · Form VIII · ajwaf_ya | 118 | بيع · Form VIII · māḍī maʿrūf · 3ms: اِبْتَاعَ |
| ending · māḍī · 3ms · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 3ms: دَعَا |
| letters · Form I · naqis_waw | 968 | دعو · Form I · māḍī maʿrūf · 3ms: دَعَا |
| ending · māḍī · 3md · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 3md: دَعَوَا |
| ending · māḍī · 3fd · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 3fd: دَعَتَا |
| ending · māḍī · 3fp · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 3fp: دَعَوْنَ |
| ending · māḍī · 2md · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 2md: دَعَوْتُمَا |
| ending · māḍī · 2mp · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 2mp: دَعَوْتُم |
| ending · māḍī · 2fd · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 2fd: دَعَوْتُمَا |
| ending · māḍī · 2fp · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 2fp: دَعَوْتُنَّ |
| ending · māḍī · 1p · naqis_waw | 88 | دعو · Form I · māḍī maʿrūf · 1p: دَعَوْنَا |
| vowels · amr · Form I · naqis_waw | 72 | دعو · Form I · amr · 2ms: اُدْعُ |
| ending · māḍī · 3ms · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 3ms: رَمَى |
| letters · Form I · naqis_ya | 1266 | رمي · Form I · māḍī maʿrūf · 3ms: رَمَى |
| ending · māḍī · 3md · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 3md: رَمَيَا |
| ending · māḍī · 3fd · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 3fd: رَمَتَا |
| ending · māḍī · 3fp · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 3fp: رَمَيْنَ |
| ending · māḍī · 2md · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 2md: رَمَيْتُمَا |
| ending · māḍī · 2mp · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 2mp: رَمَيْتُم |
| ending · māḍī · 2fd · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 2fd: رَمَيْتُمَا |
| ending · māḍī · 2fp · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 2fp: رَمَيْتُنَّ |
| ending · māḍī · 1p · naqis_ya | 112 | رمي · Form I · māḍī maʿrūf · 1p: رَمَيْنَا |
| vowels · amr · Form I · naqis_ya | 90 | رمي · Form I · amr · 2ms: اِرْمِ |
| vowels · amr · Form II · naqis_ya | 78 | قضي · Form II · amr · 2ms: قَضِّ |

## Cells written as none that no word reaches

- ending · māḍī · 3ms · lafif_mafruq
- ending · māḍī · 3ms · lafif_maqrun
- ending · māḍī · 3md · lafif_mafruq
- ending · māḍī · 3md · lafif_maqrun
- ending · māḍī · 3mp · lafif_mafruq
- ending · māḍī · 3mp · lafif_maqrun
- ending · māḍī · 3fs · lafif_mafruq
- ending · māḍī · 3fs · lafif_maqrun
- ending · māḍī · 3fd · lafif_mafruq
- ending · māḍī · 3fd · lafif_maqrun
- ending · māḍī · 3fp · lafif_mafruq
- ending · māḍī · 3fp · lafif_maqrun
- ending · māḍī · 2ms · lafif_mafruq
- ending · māḍī · 2ms · lafif_maqrun
- ending · māḍī · 2md · lafif_mafruq
- ending · māḍī · 2md · lafif_maqrun
- ending · māḍī · 2mp · lafif_mafruq
- ending · māḍī · 2mp · lafif_maqrun
- ending · māḍī · 2fs · lafif_mafruq
- ending · māḍī · 2fs · lafif_maqrun
- ending · māḍī · 2fd · lafif_mafruq
- ending · māḍī · 2fd · lafif_maqrun
- ending · māḍī · 2fp · lafif_mafruq
- ending · māḍī · 2fp · lafif_maqrun
- ending · māḍī · 1s · lafif_mafruq
- ending · māḍī · 1s · lafif_maqrun
- ending · māḍī · 1p · lafif_mafruq
- ending · māḍī · 1p · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3ms · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3ms · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3md · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3md · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3mp · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3mp · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3fs · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3fs · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3fd · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3fd · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 3fp · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 3fp · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2ms · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2ms · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2md · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2md · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2mp · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2mp · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2fs · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2fs · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2fd · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2fd · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 2fp · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 2fp · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 1s · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 1s · lafif_maqrun
- ending · muḍāriʿ marfūʿ · 1p · lafif_mafruq
- ending · muḍāriʿ marfūʿ · 1p · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3ms · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3ms · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3md · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3md · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3mp · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3mp · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3fs · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3fs · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3fd · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3fd · lafif_maqrun
- ending · muḍāriʿ manṣūb · 3fp · lafif_mafruq
- ending · muḍāriʿ manṣūb · 3fp · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2ms · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2ms · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2md · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2md · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2mp · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2mp · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2fs · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2fs · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2fd · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2fd · lafif_maqrun
- ending · muḍāriʿ manṣūb · 2fp · lafif_mafruq
- ending · muḍāriʿ manṣūb · 2fp · lafif_maqrun
- ending · muḍāriʿ manṣūb · 1s · lafif_mafruq
- ending · muḍāriʿ manṣūb · 1s · lafif_maqrun
- ending · muḍāriʿ manṣūb · 1p · lafif_mafruq
- ending · muḍāriʿ manṣūb · 1p · lafif_maqrun
- ending · muḍāriʿ majzūm · 3ms · lafif_mafruq
- ending · muḍāriʿ majzūm · 3ms · lafif_maqrun
- ending · muḍāriʿ majzūm · 3md · lafif_mafruq
- ending · muḍāriʿ majzūm · 3md · lafif_maqrun
- ending · muḍāriʿ majzūm · 3mp · lafif_mafruq
- ending · muḍāriʿ majzūm · 3mp · lafif_maqrun
- ending · muḍāriʿ majzūm · 3fs · lafif_mafruq
- ending · muḍāriʿ majzūm · 3fs · lafif_maqrun
- ending · muḍāriʿ majzūm · 3fd · lafif_mafruq
- ending · muḍāriʿ majzūm · 3fd · lafif_maqrun
- ending · muḍāriʿ majzūm · 3fp · lafif_mafruq
- ending · muḍāriʿ majzūm · 3fp · lafif_maqrun
- ending · muḍāriʿ majzūm · 2ms · lafif_mafruq
- ending · muḍāriʿ majzūm · 2ms · lafif_maqrun
- ending · muḍāriʿ majzūm · 2md · lafif_mafruq
- ending · muḍāriʿ majzūm · 2md · lafif_maqrun
- ending · muḍāriʿ majzūm · 2mp · lafif_mafruq
- ending · muḍāriʿ majzūm · 2mp · lafif_maqrun
- ending · muḍāriʿ majzūm · 2fs · lafif_mafruq
- ending · muḍāriʿ majzūm · 2fs · lafif_maqrun
- ending · muḍāriʿ majzūm · 2fd · lafif_mafruq
- ending · muḍāriʿ majzūm · 2fd · lafif_maqrun
- ending · muḍāriʿ majzūm · 2fp · lafif_mafruq
- ending · muḍāriʿ majzūm · 2fp · lafif_maqrun
- ending · muḍāriʿ majzūm · 1s · lafif_mafruq
- ending · muḍāriʿ majzūm · 1s · lafif_maqrun
- ending · muḍāriʿ majzūm · 1p · lafif_mafruq
- ending · muḍāriʿ majzūm · 1p · lafif_maqrun
- ending · amr · 2ms · lafif_mafruq
- ending · amr · 2ms · lafif_maqrun
- ending · amr · 2md · lafif_mafruq
- ending · amr · 2md · lafif_maqrun
- ending · amr · 2mp · lafif_mafruq
- ending · amr · 2mp · lafif_maqrun
- ending · amr · 2fs · lafif_mafruq
- ending · amr · 2fs · lafif_maqrun
- ending · amr · 2fd · lafif_mafruq
- ending · amr · 2fd · lafif_maqrun
- ending · amr · 2fp · lafif_mafruq
- ending · amr · 2fp · lafif_maqrun
- vowels · māḍī maʿrūf · Form I · lafif_mafruq
- vowels · māḍī maʿrūf · Form I · lafif_maqrun
- vowels · māḍī maʿrūf · Form II · lafif_mafruq
- vowels · māḍī maʿrūf · Form II · lafif_maqrun
- vowels · māḍī maʿrūf · Form III · lafif_mafruq
- vowels · māḍī maʿrūf · Form III · lafif_maqrun
- vowels · māḍī maʿrūf · Form IV · lafif_mafruq
- vowels · māḍī maʿrūf · Form IV · lafif_maqrun
- vowels · māḍī maʿrūf · Form V · lafif_mafruq
- vowels · māḍī maʿrūf · Form V · lafif_maqrun
- vowels · māḍī maʿrūf · Form VI · lafif_mafruq
- vowels · māḍī maʿrūf · Form VI · lafif_maqrun
- vowels · māḍī maʿrūf · Form VII · mahmuz
- vowels · māḍī maʿrūf · Form VII · mithal_waw
- vowels · māḍī maʿrūf · Form VII · mithal_ya
- vowels · māḍī maʿrūf · Form VII · lafif_mafruq
- vowels · māḍī maʿrūf · Form VII · lafif_maqrun
- vowels · māḍī maʿrūf · Form VIII · mithal_ya
- vowels · māḍī maʿrūf · Form VIII · ajwaf_waw
- vowels · māḍī maʿrūf · Form VIII · lafif_mafruq
- vowels · māḍī maʿrūf · Form VIII · lafif_maqrun
- vowels · māḍī maʿrūf · Form IX · salim
- vowels · māḍī maʿrūf · Form IX · mahmuz
- vowels · māḍī maʿrūf · Form IX · mudaaf
- vowels · māḍī maʿrūf · Form IX · mithal_waw
- vowels · māḍī maʿrūf · Form IX · mithal_ya
- vowels · māḍī maʿrūf · Form IX · ajwaf_waw
- vowels · māḍī maʿrūf · Form IX · ajwaf_ya
- vowels · māḍī maʿrūf · Form IX · naqis_waw
- vowels · māḍī maʿrūf · Form IX · naqis_ya
- vowels · māḍī maʿrūf · Form IX · lafif_mafruq
- vowels · māḍī maʿrūf · Form IX · lafif_maqrun
- vowels · māḍī maʿrūf · Form X · lafif_mafruq
- vowels · māḍī maʿrūf · Form X · lafif_maqrun
- vowels · māḍī majhūl · Form I · lafif_mafruq
- vowels · māḍī majhūl · Form I · lafif_maqrun
- vowels · māḍī majhūl · Form II · lafif_mafruq
- vowels · māḍī majhūl · Form II · lafif_maqrun
- vowels · māḍī majhūl · Form III · lafif_mafruq
- vowels · māḍī majhūl · Form III · lafif_maqrun
- vowels · māḍī majhūl · Form IV · lafif_mafruq
- vowels · māḍī majhūl · Form IV · lafif_maqrun
- vowels · māḍī majhūl · Form V · mithal_ya
- vowels · māḍī majhūl · Form V · lafif_mafruq
- vowels · māḍī majhūl · Form V · lafif_maqrun
- vowels · māḍī majhūl · Form VI · salim
- vowels · māḍī majhūl · Form VI · mahmuz
- vowels · māḍī majhūl · Form VI · mithal_waw
- vowels · māḍī majhūl · Form VI · mithal_ya
- vowels · māḍī majhūl · Form VI · ajwaf_waw
- vowels · māḍī majhūl · Form VI · ajwaf_ya
- vowels · māḍī majhūl · Form VI · naqis_waw
- vowels · māḍī majhūl · Form VI · lafif_mafruq
- vowels · māḍī majhūl · Form VI · lafif_maqrun
- vowels · māḍī majhūl · Form VII · salim
- vowels · māḍī majhūl · Form VII · mahmuz
- vowels · māḍī majhūl · Form VII · mudaaf
- vowels · māḍī majhūl · Form VII · mithal_waw
- vowels · māḍī majhūl · Form VII · mithal_ya
- vowels · māḍī majhūl · Form VII · ajwaf_waw
- vowels · māḍī majhūl · Form VII · ajwaf_ya
- vowels · māḍī majhūl · Form VII · naqis_waw
- vowels · māḍī majhūl · Form VII · naqis_ya
- vowels · māḍī majhūl · Form VII · lafif_mafruq
- vowels · māḍī majhūl · Form VII · lafif_maqrun
- vowels · māḍī majhūl · Form VIII · mithal_ya
- vowels · māḍī majhūl · Form VIII · ajwaf_waw
- vowels · māḍī majhūl · Form VIII · lafif_mafruq
- vowels · māḍī majhūl · Form VIII · lafif_maqrun
- vowels · māḍī majhūl · Form IX · salim
- vowels · māḍī majhūl · Form IX · mahmuz
- vowels · māḍī majhūl · Form IX · mudaaf
- vowels · māḍī majhūl · Form IX · mithal_waw
- vowels · māḍī majhūl · Form IX · mithal_ya
- vowels · māḍī majhūl · Form IX · ajwaf_waw
- vowels · māḍī majhūl · Form IX · ajwaf_ya
- vowels · māḍī majhūl · Form IX · naqis_waw
- vowels · māḍī majhūl · Form IX · naqis_ya
- vowels · māḍī majhūl · Form IX · lafif_mafruq
- vowels · māḍī majhūl · Form IX · lafif_maqrun
- vowels · māḍī majhūl · Form X · lafif_mafruq
- vowels · māḍī majhūl · Form X · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form I · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form I · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form II · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form II · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form III · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form III · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form IV · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form IV · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form V · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form V · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form VI · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form VI · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form VII · mahmuz
- vowels · muḍāriʿ maʿrūf · Form VII · mithal_waw
- vowels · muḍāriʿ maʿrūf · Form VII · mithal_ya
- vowels · muḍāriʿ maʿrūf · Form VII · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form VII · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form VIII · mithal_ya
- vowels · muḍāriʿ maʿrūf · Form VIII · ajwaf_waw
- vowels · muḍāriʿ maʿrūf · Form VIII · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form VIII · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form IX · salim
- vowels · muḍāriʿ maʿrūf · Form IX · mahmuz
- vowels · muḍāriʿ maʿrūf · Form IX · mudaaf
- vowels · muḍāriʿ maʿrūf · Form IX · mithal_waw
- vowels · muḍāriʿ maʿrūf · Form IX · mithal_ya
- vowels · muḍāriʿ maʿrūf · Form IX · ajwaf_waw
- vowels · muḍāriʿ maʿrūf · Form IX · ajwaf_ya
- vowels · muḍāriʿ maʿrūf · Form IX · naqis_waw
- vowels · muḍāriʿ maʿrūf · Form IX · naqis_ya
- vowels · muḍāriʿ maʿrūf · Form IX · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form IX · lafif_maqrun
- vowels · muḍāriʿ maʿrūf · Form X · lafif_mafruq
- vowels · muḍāriʿ maʿrūf · Form X · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form I · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form I · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form II · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form II · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form III · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form III · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form IV · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form IV · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form V · mithal_ya
- vowels · muḍāriʿ majhūl · Form V · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form V · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form VI · salim
- vowels · muḍāriʿ majhūl · Form VI · mahmuz
- vowels · muḍāriʿ majhūl · Form VI · mithal_waw
- vowels · muḍāriʿ majhūl · Form VI · mithal_ya
- vowels · muḍāriʿ majhūl · Form VI · ajwaf_waw
- vowels · muḍāriʿ majhūl · Form VI · ajwaf_ya
- vowels · muḍāriʿ majhūl · Form VI · naqis_waw
- vowels · muḍāriʿ majhūl · Form VI · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form VI · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form VII · salim
- vowels · muḍāriʿ majhūl · Form VII · mahmuz
- vowels · muḍāriʿ majhūl · Form VII · mudaaf
- vowels · muḍāriʿ majhūl · Form VII · mithal_waw
- vowels · muḍāriʿ majhūl · Form VII · mithal_ya
- vowels · muḍāriʿ majhūl · Form VII · ajwaf_waw
- vowels · muḍāriʿ majhūl · Form VII · ajwaf_ya
- vowels · muḍāriʿ majhūl · Form VII · naqis_waw
- vowels · muḍāriʿ majhūl · Form VII · naqis_ya
- vowels · muḍāriʿ majhūl · Form VII · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form VII · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form VIII · mithal_ya
- vowels · muḍāriʿ majhūl · Form VIII · ajwaf_waw
- vowels · muḍāriʿ majhūl · Form VIII · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form VIII · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form IX · salim
- vowels · muḍāriʿ majhūl · Form IX · mahmuz
- vowels · muḍāriʿ majhūl · Form IX · mudaaf
- vowels · muḍāriʿ majhūl · Form IX · mithal_waw
- vowels · muḍāriʿ majhūl · Form IX · mithal_ya
- vowels · muḍāriʿ majhūl · Form IX · ajwaf_waw
- vowels · muḍāriʿ majhūl · Form IX · ajwaf_ya
- vowels · muḍāriʿ majhūl · Form IX · naqis_waw
- vowels · muḍāriʿ majhūl · Form IX · naqis_ya
- vowels · muḍāriʿ majhūl · Form IX · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form IX · lafif_maqrun
- vowels · muḍāriʿ majhūl · Form X · lafif_mafruq
- vowels · muḍāriʿ majhūl · Form X · lafif_maqrun
- vowels · amr · Form I · lafif_mafruq
- vowels · amr · Form I · lafif_maqrun
- vowels · amr · Form II · lafif_mafruq
- vowels · amr · Form II · lafif_maqrun
- vowels · amr · Form III · lafif_mafruq
- vowels · amr · Form III · lafif_maqrun
- vowels · amr · Form IV · lafif_mafruq
- vowels · amr · Form IV · lafif_maqrun
- vowels · amr · Form V · lafif_mafruq
- vowels · amr · Form V · lafif_maqrun
- vowels · amr · Form VI · lafif_mafruq
- vowels · amr · Form VI · lafif_maqrun
- vowels · amr · Form VII · mahmuz
- vowels · amr · Form VII · mithal_waw
- vowels · amr · Form VII · mithal_ya
- vowels · amr · Form VII · lafif_mafruq
- vowels · amr · Form VII · lafif_maqrun
- vowels · amr · Form VIII · mithal_ya
- vowels · amr · Form VIII · ajwaf_waw
- vowels · amr · Form VIII · lafif_mafruq
- vowels · amr · Form VIII · lafif_maqrun
- vowels · amr · Form IX · salim
- vowels · amr · Form IX · mahmuz
- vowels · amr · Form IX · mudaaf
- vowels · amr · Form IX · mithal_waw
- vowels · amr · Form IX · mithal_ya
- vowels · amr · Form IX · ajwaf_waw
- vowels · amr · Form IX · ajwaf_ya
- vowels · amr · Form IX · naqis_waw
- vowels · amr · Form IX · naqis_ya
- vowels · amr · Form IX · lafif_mafruq
- vowels · amr · Form IX · lafif_maqrun
- vowels · amr · Form X · lafif_mafruq
- vowels · amr · Form X · lafif_maqrun
- letters · Form I · lafif_mafruq
- letters · Form I · lafif_maqrun
- letters · Form II · lafif_mafruq
- letters · Form II · lafif_maqrun
- letters · Form III · lafif_mafruq
- letters · Form III · lafif_maqrun
- letters · Form IV · lafif_mafruq
- letters · Form IV · lafif_maqrun
- letters · Form V · lafif_mafruq
- letters · Form V · lafif_maqrun
- letters · Form VI · lafif_mafruq
- letters · Form VI · lafif_maqrun
- letters · Form VII · mahmuz
- letters · Form VII · mithal_waw
- letters · Form VII · mithal_ya
- letters · Form VII · lafif_mafruq
- letters · Form VII · lafif_maqrun
- letters · Form VIII · mithal_ya
- letters · Form VIII · ajwaf_waw
- letters · Form VIII · lafif_mafruq
- letters · Form VIII · lafif_maqrun
- letters · Form IX · salim
- letters · Form IX · mahmuz
- letters · Form IX · mudaaf
- letters · Form IX · mithal_waw
- letters · Form IX · mithal_ya
- letters · Form IX · ajwaf_waw
- letters · Form IX · ajwaf_ya
- letters · Form IX · naqis_waw
- letters · Form IX · naqis_ya
- letters · Form IX · lafif_mafruq
- letters · Form IX · lafif_maqrun
- letters · Form X · lafif_mafruq
- letters · Form X · lafif_maqrun
