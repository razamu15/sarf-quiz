# Form tips

The tip each word of the lexicon gets when its Form row is missed, read from the grids in
`Tips/Tables/FormTips*.swift` and the engine. A word another form of its root also spells gets
the tip for several forms; every other word reads its cell of the grid for its tense, by the form
it was and its verb type. The tip is the same whichever form was said. Written by
`FormTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter FormTipGridTests`.

## Tips

### form-i-adds-nothing

> No letter added to the root means Form I.

Example: كَتَبَ · كُتِبَ

Words: 1918

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- ءخذ · Form I · māḍī maʿrūf · 3ms: أَخَذَ
- وجب · Form I · māḍī maʿrūf · 3ms: وَجَبَ

### form-i-hollow

> In an ajwaf verb, an alif or yāʾ in the middle is the root's own wāw or yāʾ, not an added letter. With nothing added, the word is Form I.

Example: قَالَ · قِيلَ

Words: 504

- قول · Form I · māḍī maʿrūf · 3ms: قَالَ
- سير · Form I · māḍī maʿrūf · 3ms: سَارَ
- نوم · Form I · māḍī maʿrūf · 3ms: نَامَ

### form-doubled-shadda

> In a muḍāʿaf verb, a shadda that only joins the two same root letters is no sign of Form II. Form II doubles the middle letter and keeps the last one after it.

Example: مَدَّ · مَدَّدَ

Words: 5260

- مدد · Form I · māḍī maʿrūf · 3ms: مَدَّ
- مدد · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَمُدُّ
- مدد · Form I · amr · 2ms: مُدَّ

### form-i-in-amr

> No letter added to the root means Form I. An alif in front of its amr is a hamzat al-waṣl, there because the first root letter has a sukūn.

Example: اُكْتُبْ · قُلْ

Words: 696

- كتب · Form I · amr · 2ms: اُكْتُبْ
- ءخذ · Form I · amr · 2ms: خُذْ
- وجب · Form I · amr · 2ms: جِبْ

### form-i-or-iv-in-mudari

> With no letter added to the root, a fatḥa on the prefix means Form I and a ḍamma means Form IV. In the majhūl both take a ḍamma, so the two are written alike.

Example: يَكْتُبُ · يُكْتِبُ

Words: 13272

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ
- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ
- ءخذ · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَأْخُذُ

### form-ii-or-v

> A shadda on the middle root letter means Form II. With a ت in front, it is Form V.

Example: عَلَّمَ · تَعَلَّمَ

Words: 4052

- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ
- كتب · Form II · amr · 2ms: كَتِّبْ
- خرج · Form V · māḍī maʿrūf · 3ms: تَخَرَّجَ

### form-ii-or-v-in-mudari

> A shadda on the middle root letter means Form II. With a ت after the prefix, it is Form V.

Example: يُعَلِّمُ · يَتَعَلَّمُ

Words: 9618

- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ
- خرج · Form V · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَخَرَّجُ
- ءكل · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُؤَكِّلُ

### form-iii-or-vi

> An alif after the first root letter means Form III. With a ت in front, it is Form VI. In the majhūl māḍī the alif becomes a wāw.

Example: كَاتَبَ · كُوتِبَ

Words: 1910

- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ
- كتب · Form III · amr · 2ms: كَاتِبْ
- كتب · Form VI · māḍī maʿrūf · 3ms: تَكَاتَبَ

### form-iii-or-vi-in-mudari

> An alif after the first root letter means Form III. With a ت after the prefix, it is Form VI.

Example: يُكَاتِبُ · يَتَكَاتَبُ

Words: 4620

- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ
- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ
- ءخذ · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُؤَاخِذُ

### form-iii-or-vi-hollow

> In an ajwaf verb, the root's wāw or yāʾ written out after a long vowel means Form III. With a ت in front, it is Form VI.

Example: قَاوَلَ · قُووِلَ

Words: 370

- قول · Form III · māḍī maʿrūf · 3ms: قَاوَلَ
- قول · Form III · amr · 2ms: قَاوِلْ
- قول · Form VI · māḍī maʿrūf · 3ms: تَقَاوَلَ

### form-iii-or-vi-hollow-in-mudari

> In an ajwaf verb, the root's wāw or yāʾ written out after a long ā means Form III. With a ت after the prefix, it is Form VI.

Example: يُقَاوِلُ · يَتَقَاوَلُ

Words: 840

- قول · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُقَاوِلُ
- قول · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَقَاوَلُ
- سير · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُسَايِرُ

### form-iii-or-iv-hamza-first

> In a root that opens on a hamza, Forms III and IV are written alike in the māḍī and the amr. The muḍāriʿ tells them apart: يُؤَاخِذُ is Form III, يُؤْمِنُ is Form IV.

Example: آخَذَ · آمَنَ

Words: 68

- ءخذ · Form III · māḍī maʿrūf · 3ms: آخَذَ
- ءخذ · Form III · amr · 2ms: آخِذْ
- ءمر · Form III · māḍī maʿrūf · 3ms: آمَرَ

### form-iv-hamza-in-front

> A hamza added in front of the root means Form IV.

Example: أَكْتَبَ · أُكْتِبَ

Words: 2656

- كتب · Form IV · māḍī maʿrūf · 3ms: أَكْتَبَ
- كتب · Form IV · amr · 2ms: أَكْتِبْ
- ءذن · Form IV · māḍī maʿrūf · 3ms: آذَنَ

### form-vii

> A ن added in front of the root means Form VII.

Example: كَسَرَ · اِنْكَسَرَ

Words: 260

- كسر · Form VII · māḍī maʿrūf · 3ms: اِنْكَسَرَ
- كسر · Form VII · amr · 2ms: اِنْكَسِرْ
- قدد · Form VII · māḍī maʿrūf · 3ms: اِنْقَدَّ

### form-vii-in-mudari

> A ن added between the prefix and the root means Form VII.

Example: يَكْسِرُ · يَنْكَسِرُ

Words: 546

- كسر · Form VII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَنْكَسِرُ
- قدد · Form VII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَنْقَدُّ
- قود · Form VII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَنْقَادُ

### form-viii

> A ت added after the first root letter means Form VIII, even when the word opens like Form VII or X.

Example: اِنْتَصَرَ · يَسْتَمِعُ

Words: 2656

- كتب · Form VIII · māḍī maʿrūf · 3ms: اِكْتَتَبَ
- كتب · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتَتِبُ
- كتب · Form VIII · amr · 2ms: اِكْتَتِبْ

### form-viii-assimilated

> In a mithāl verb, the root's first letter turns into Form VIII's ت, which then carries a shadda.

Example: اِتَّصَلَ · يَتَّصِلُ

Words: 484

- وصل · Form VIII · māḍī maʿrūf · 3ms: اِتَّصَلَ
- وصل · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَّصِلُ
- وصل · Form VIII · amr · 2ms: اِتَّصِلْ

### form-x

> A س and a ت added in front of the root mean Form X.

Example: اِسْتَكْتَبَ · يَسْتَكْتِبُ

Words: 4836

- كتب · Form X · māḍī maʿrūf · 3ms: اِسْتَكْتَبَ
- كتب · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَكْتِبُ
- كتب · Form X · amr · 2ms: اِسْتَكْتِبْ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- māḍī · Form I · lafif_mafruq
- māḍī · Form I · lafif_maqrun
- māḍī · Form II · lafif_mafruq
- māḍī · Form II · lafif_maqrun
- māḍī · Form III · lafif_mafruq
- māḍī · Form III · lafif_maqrun
- māḍī · Form IV · lafif_mafruq
- māḍī · Form IV · lafif_maqrun
- māḍī · Form V · lafif_mafruq
- māḍī · Form V · lafif_maqrun
- māḍī · Form VI · lafif_mafruq
- māḍī · Form VI · lafif_maqrun
- māḍī · Form VII · lafif_mafruq
- māḍī · Form VII · lafif_maqrun
- māḍī · Form VIII · lafif_mafruq
- māḍī · Form VIII · lafif_maqrun
- māḍī · Form IX · salim
- māḍī · Form IX · mahmuz
- māḍī · Form IX · mudaaf
- māḍī · Form IX · mithal_waw
- māḍī · Form IX · mithal_ya
- māḍī · Form IX · ajwaf_waw
- māḍī · Form IX · ajwaf_ya
- māḍī · Form IX · naqis_waw
- māḍī · Form IX · naqis_ya
- māḍī · Form IX · lafif_mafruq
- māḍī · Form IX · lafif_maqrun
- māḍī · Form X · lafif_mafruq
- māḍī · Form X · lafif_maqrun
- muḍāriʿ · Form I · lafif_mafruq
- muḍāriʿ · Form I · lafif_maqrun
- muḍāriʿ · Form II · lafif_mafruq
- muḍāriʿ · Form II · lafif_maqrun
- muḍāriʿ · Form III · lafif_mafruq
- muḍāriʿ · Form III · lafif_maqrun
- muḍāriʿ · Form IV · lafif_mafruq
- muḍāriʿ · Form IV · lafif_maqrun
- muḍāriʿ · Form V · lafif_mafruq
- muḍāriʿ · Form V · lafif_maqrun
- muḍāriʿ · Form VI · lafif_mafruq
- muḍāriʿ · Form VI · lafif_maqrun
- muḍāriʿ · Form VII · lafif_mafruq
- muḍāriʿ · Form VII · lafif_maqrun
- muḍāriʿ · Form VIII · lafif_mafruq
- muḍāriʿ · Form VIII · lafif_maqrun
- muḍāriʿ · Form IX · salim
- muḍāriʿ · Form IX · mahmuz
- muḍāriʿ · Form IX · mudaaf
- muḍāriʿ · Form IX · mithal_waw
- muḍāriʿ · Form IX · mithal_ya
- muḍāriʿ · Form IX · ajwaf_waw
- muḍāriʿ · Form IX · ajwaf_ya
- muḍāriʿ · Form IX · naqis_waw
- muḍāriʿ · Form IX · naqis_ya
- muḍāriʿ · Form IX · lafif_mafruq
- muḍāriʿ · Form IX · lafif_maqrun
- muḍāriʿ · Form X · lafif_mafruq
- muḍāriʿ · Form X · lafif_maqrun
- amr · Form I · lafif_mafruq
- amr · Form I · lafif_maqrun
- amr · Form II · lafif_mafruq
- amr · Form II · lafif_maqrun
- amr · Form III · lafif_mafruq
- amr · Form III · lafif_maqrun
- amr · Form IV · lafif_mafruq
- amr · Form IV · lafif_maqrun
- amr · Form V · lafif_mafruq
- amr · Form V · lafif_maqrun
- amr · Form VI · lafif_mafruq
- amr · Form VI · lafif_maqrun
- amr · Form VII · lafif_mafruq
- amr · Form VII · lafif_maqrun
- amr · Form VIII · lafif_mafruq
- amr · Form VIII · lafif_maqrun
- amr · Form IX · salim
- amr · Form IX · mahmuz
- amr · Form IX · mudaaf
- amr · Form IX · mithal_waw
- amr · Form IX · mithal_ya
- amr · Form IX · ajwaf_waw
- amr · Form IX · ajwaf_ya
- amr · Form IX · naqis_waw
- amr · Form IX · naqis_ya
- amr · Form IX · lafif_mafruq
- amr · Form IX · lafif_maqrun
- amr · Form X · lafif_mafruq
- amr · Form X · lafif_maqrun
