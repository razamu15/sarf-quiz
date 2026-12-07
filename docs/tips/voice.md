# Voice tips

The tip each word of the lexicon gets when its Voice row is missed, read from the grids in
`Tips/Tables/VoiceTips*.swift` and the engine. A word another tense also spells gets the two-tense
tip, and a word both voices spell gets the written-the-same tip; every other word reads its cell of
the grid for its tense. Samples show the cell's maʿrūf · majhūl. Written by `TipGridTests`; rewrite it
with `AWZAN_WRITE_TIPS=1 swift test --filter TipGridTests`.

## Tips

### voice-two-tenses

> These letters also spell a word in another tense, so the row takes both readings.

Example: أُكْتِبَ · لَنْ أُكْتِبَ

Words: 275

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ, also muḍāriʿ maʿrūf manṣūb · 1s
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ, also māḍī majhūl · 3ms
- ءذن · Form IV · māḍī majhūl · 3ms: أُوذِنَ, also muḍāriʿ maʿrūf manṣūb · 1s

### voice-written-the-same

> This word is written the same in both voices. Both are right.

Example: بِعْتُ

Words: 302

- ردد · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُرَادُّ
- خوف · Form I · māḍī maʿrūf · 3fp: خِفْنَ
- بيع · Form I · māḍī maʿrūf · 2ms: بِعْتَ

### voice-before-the-last-letter

> In Forms II, III and IV the prefix has a ḍamma in both voices. Look at the ʿayn kalima: kasra is maʿrūf, fatḥa is majhūl.

Example: يُكْتِبُ · يُكْتَبُ

Words: 16311

- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ · يُكَتَّبُ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ · يُكَاتَبُ
- كتب · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكْتِبُ · يُكْتَبُ

### voice-prefix-damma

> A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.

Example: يُكْتَبُ · يَكْتُبُ

Words: 21210

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ · يُكْتَبُ
- كتب · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَكَاتَبُ · none
- كتب · Form VIII · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتَتِبُ · none

### voice-hollow-first-vowel

> In a Form I ajwaf verb that keeps its long vowel, a kasra on the first letter means majhūl. A fatḥa means maʿrūf.

Example: قِيلَ · قَالَ

Words: 176

- قول · Form I · māḍī maʿrūf · 3ms: قَالَ · قِيلَ
- سير · Form I · māḍī maʿrūf · 3ms: سَارَ · none
- نوم · Form I · māḍī maʿrūf · 3ms: نَامَ · none

### voice-doubled-damma

> In a Form I muḍāʿaf verb written with a shadda, a ḍamma on the first letter means majhūl. The kasra is lost in the shadda.

Example: مُدَّ · مَدَّ

Words: 198

- مدد · Form I · māḍī maʿrūf · 3ms: مَدَّ · مُدَّ
- ردد · Form I · māḍī maʿrūf · 3ms: رَدَّ · رُدَّ
- حبب · Form I · māḍī maʿrūf · 3ms: حَبَّ · حُبَّ

### voice-damma-then-kasra

> A ḍamma on the first letter and a kasra before the last root letter means majhūl. Anything else is maʿrūf.

Example: كُتِبَ · كَتَبَ

Words: 11724

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ · كُتِبَ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ · كُتِّبَ
- كتب · Form III · māḍī maʿrūf · 3ms: كَاتَبَ · كُوتِبَ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|
| amr: one voice | 3374 | كتب · Form I · amr · 2ms: اُكْتُبْ · none |
| māḍī · Form VIII · mudaaf · 3ms | 8 | مدد · Form VIII · māḍī maʿrūf · 3ms: اِمْتَدَّ · none |
| māḍī · Form VIII · mudaaf · 3md | 8 | مدد · Form VIII · māḍī maʿrūf · 3md: اِمْتَدَّا · none |
| māḍī · Form VIII · mudaaf · 3mp | 8 | مدد · Form VIII · māḍī maʿrūf · 3mp: اِمْتَدُّوا · none |
| māḍī · Form VIII · mudaaf · 3fs | 8 | مدد · Form VIII · māḍī maʿrūf · 3fs: اِمْتَدَّتْ · none |
| māḍī · Form VIII · mudaaf · 3fd | 8 | مدد · Form VIII · māḍī maʿrūf · 3fd: اِمْتَدَّتَا · none |
| māḍī · Form I · ajwaf_waw · 3fp | 19 | قول · Form I · māḍī maʿrūf · 3fp: قُلْنَ · قِلْنَ |
| māḍī · Form I · ajwaf_waw · 2ms | 19 | قول · Form I · māḍī maʿrūf · 2ms: قُلْتَ · قِلْتَ |
| māḍī · Form I · ajwaf_waw · 2md | 19 | قول · Form I · māḍī maʿrūf · 2md: قُلْتُمَا · قِلْتُمَا |
| māḍī · Form I · ajwaf_waw · 2mp | 19 | قول · Form I · māḍī maʿrūf · 2mp: قُلْتُم · قِلْتُم |
| māḍī · Form I · ajwaf_waw · 2fs | 19 | قول · Form I · māḍī maʿrūf · 2fs: قُلْتِ · قِلْتِ |
| māḍī · Form I · ajwaf_waw · 2fd | 19 | قول · Form I · māḍī maʿrūf · 2fd: قُلْتُمَا · قِلْتُمَا |
| māḍī · Form I · ajwaf_waw · 2fp | 19 | قول · Form I · māḍī maʿrūf · 2fp: قُلْتُنَّ · قِلْتُنَّ |
| māḍī · Form I · ajwaf_waw · 1s | 19 | قول · Form I · māḍī maʿrūf · 1s: قُلْتُ · قِلْتُ |
| māḍī · Form I · ajwaf_waw · 1p | 19 | قول · Form I · māḍī maʿrūf · 1p: قُلْنَا · قِلْنَا |
| māḍī · Form I · ajwaf_ya · 3fp | 7 | سير · Form I · māḍī maʿrūf · 3fp: سِرْنَ · none |
| māḍī · Form I · ajwaf_ya · 2ms | 7 | سير · Form I · māḍī maʿrūf · 2ms: سِرْتَ · none |
| māḍī · Form I · ajwaf_ya · 2md | 7 | سير · Form I · māḍī maʿrūf · 2md: سِرْتُمَا · none |
| māḍī · Form I · ajwaf_ya · 2mp | 7 | سير · Form I · māḍī maʿrūf · 2mp: سِرْتُم · none |
| māḍī · Form I · ajwaf_ya · 2fs | 7 | سير · Form I · māḍī maʿrūf · 2fs: سِرْتِ · none |
| māḍī · Form I · ajwaf_ya · 2fd | 7 | سير · Form I · māḍī maʿrūf · 2fd: سِرْتُمَا · none |
| māḍī · Form I · ajwaf_ya · 2fp | 7 | سير · Form I · māḍī maʿrūf · 2fp: سِرْتُنَّ · none |
| māḍī · Form I · ajwaf_ya · 1s | 7 | سير · Form I · māḍī maʿrūf · 1s: سِرْتُ · none |
| māḍī · Form I · ajwaf_ya · 1p | 7 | سير · Form I · māḍī maʿrūf · 1p: سِرْنَا · none |
| māḍī · Form I · naqis_waw · 3mp | 16 | دعو · Form I · māḍī maʿrūf · 3mp: دَعَوْا · دُعُوا |
| māḍī · Form VI · naqis_waw · 3mp | 5 | دعو · Form VI · māḍī maʿrūf · 3mp: تَدَاعَوْا · none |
| māḍī · Form X · naqis_waw · 3mp | 7 | دعو · Form X · māḍī maʿrūf · 3mp: اِسْتَدْعَوْا · اُسْتُدْعُوا |
| māḍī · Form III · naqis_waw · 3mp | 8 | بهو · Form III · māḍī maʿrūf · 3mp: بَاهَوْا · بُوهُوا |
| muḍāriʿ · Form III · naqis_waw · 3mp | 24 | بهو · Form III · muḍāriʿ maʿrūf marfūʿ · 3mp: يُبَاهُونَ · يُبَاهَوْنَ |
| muḍāriʿ · Form III · naqis_waw · 2mp | 24 | بهو · Form III · muḍāriʿ maʿrūf marfūʿ · 2mp: تُبَاهُونَ · تُبَاهَوْنَ |
| māḍī · Form II · naqis_waw · 3mp | 21 | سمو · Form II · māḍī maʿrūf · 3mp: سَمَّوْا · سُمُّوا |
| muḍāriʿ · Form II · naqis_waw · 3mp | 63 | سمو · Form II · muḍāriʿ maʿrūf marfūʿ · 3mp: يُسَمُّونَ · يُسَمَّوْنَ |
| muḍāriʿ · Form II · naqis_waw · 2mp | 63 | سمو · Form II · muḍāriʿ maʿrūf marfūʿ · 2mp: تُسَمُّونَ · تُسَمَّوْنَ |
| māḍī · Form IV · naqis_waw · 3mp | 13 | سمو · Form IV · māḍī maʿrūf · 3mp: أَسْمَوْا · أُسْمُوا |
| muḍāriʿ · Form IV · naqis_waw · 3mp | 39 | سمو · Form IV · muḍāriʿ maʿrūf marfūʿ · 3mp: يُسْمُونَ · يُسْمَوْنَ |
| muḍāriʿ · Form IV · naqis_waw · 2mp | 39 | سمو · Form IV · muḍāriʿ maʿrūf marfūʿ · 2mp: تُسْمُونَ · تُسْمَوْنَ |
| māḍī · Form V · naqis_waw · 3mp | 12 | سمو · Form V · māḍī maʿrūf · 3mp: تَسَمَّوْا · none |
| māḍī · Form VIII · naqis_waw · 3mp | 5 | غذو · Form VIII · māḍī maʿrūf · 3mp: اِغْتَذَوْا · none |
| māḍī · Form VII · naqis_waw · 3mp | 1 | عدو · Form VII · māḍī maʿrūf · 3mp: اِنْعَدَوْا · none |
| māḍī · Form I · naqis_ya · 3mp | 21 | رمي · Form I · māḍī maʿrūf · 3mp: رَمَوْا · رُمُوا |
| māḍī · Form VI · naqis_ya · 3mp | 7 | رمي · Form VI · māḍī maʿrūf · 3mp: تَرَامَوْا · none |
| māḍī · Form VIII · naqis_ya · 3mp | 11 | رمي · Form VIII · māḍī maʿrūf · 3mp: اِرْتَمَوْا · none |
| māḍī · Form II · naqis_ya · 3mp | 26 | قضي · Form II · māḍī maʿrūf · 3mp: قَضَّوْا · قُضُّوا |
| muḍāriʿ · Form II · naqis_ya · 3mp | 78 | قضي · Form II · muḍāriʿ maʿrūf marfūʿ · 3mp: يُقَضُّونَ · يُقَضَّوْنَ |
| muḍāriʿ · Form II · naqis_ya · 2mp | 78 | قضي · Form II · muḍāriʿ maʿrūf marfūʿ · 2mp: تُقَضُّونَ · تُقَضَّوْنَ |
| māḍī · Form III · naqis_ya · 3mp | 4 | قضي · Form III · māḍī maʿrūf · 3mp: قَاضَوْا · قُوضُوا |
| muḍāriʿ · Form III · naqis_ya · 3mp | 12 | قضي · Form III · muḍāriʿ maʿrūf marfūʿ · 3mp: يُقَاضُونَ · يُقَاضَوْنَ |
| muḍāriʿ · Form III · naqis_ya · 2mp | 12 | قضي · Form III · muḍāriʿ maʿrūf marfūʿ · 2mp: تُقَاضُونَ · تُقَاضَوْنَ |
| māḍī · Form VII · naqis_ya · 3mp | 2 | قضي · Form VII · māḍī maʿrūf · 3mp: اِنْقَضَوْا · none |
| māḍī · Form X · naqis_ya · 3mp | 12 | قضي · Form X · māḍī maʿrūf · 3mp: اِسْتَقْضَوْا · اُسْتُقْضُوا |
| māḍī · Form IV · naqis_ya · 3mp | 15 | رضي · Form IV · māḍī maʿrūf · 3mp: أَرْضَوْا · أُرْضُوا |
| muḍāriʿ · Form IV · naqis_ya · 3mp | 45 | رضي · Form IV · muḍāriʿ maʿrūf marfūʿ · 3mp: يُرْضُونَ · يُرْضَوْنَ |
| muḍāriʿ · Form IV · naqis_ya · 2mp | 45 | رضي · Form IV · muḍāriʿ maʿrūf marfūʿ · 2mp: تُرْضُونَ · تُرْضَوْنَ |
| māḍī · Form V · naqis_ya · 3mp | 14 | رضي · Form V · māḍī maʿrūf · 3mp: تَرَضَّوْا · تُرُضُّوا |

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
- muḍāriʿ · Form III · mudaaf · 3ms
- muḍāriʿ · Form III · mudaaf · 3md
- muḍāriʿ · Form III · mudaaf · 3mp
- muḍāriʿ · Form III · mudaaf · 3fs
- muḍāriʿ · Form III · mudaaf · 3fd
- muḍāriʿ · Form III · mudaaf · 2ms
- muḍāriʿ · Form III · mudaaf · 2md
- muḍāriʿ · Form III · mudaaf · 2mp
- muḍāriʿ · Form III · mudaaf · 2fs
- muḍāriʿ · Form III · mudaaf · 2fd
- muḍāriʿ · Form III · mudaaf · 1s
- muḍāriʿ · Form III · mudaaf · 1p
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
