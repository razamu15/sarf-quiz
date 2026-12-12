# Iʿrāb tips

The tip each word of the lexicon gets when its Iʿrāb row is missed, read from the grids in
`Tips/Tables/IrabTips*.swift` and the engine. A word another tense also spells gets the two-tense
tip. A muḍāriʿ whose letters are a marfūʿ pronoun and هُنَّ or أَنْتُنَّ alike gets the tip that says so,
and so does one whose letters are the marfūʿ هِيَ and أَنْتَ and أَنْتِ without its nūn.
A māḍī or amr answered as a state gets one tip, and a muḍāriʿ of هُنَّ or أَنْتُنَّ reads its
grid. A muḍāriʿ that takes iʿrāb is counted once under mabnī said for it, once under each pair of
states its ending tells apart, and once under several right where it is more than one state, so
a tip's word count counts a word once for each grid it lands in. Samples show the muḍāriʿ's
marfūʿ · manṣūb · majzūm. Written by `IrabTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter IrabTipGridTests`.

## Tips

### irab-two-tenses

> These letters also spell a word in another tense, so the row takes the iʿrāb of both readings.

Example: أُكْتِبَ · لَنْ أُكْتِبَ

Words: 161

- كتب · Form IV · māḍī majhūl · 3ms: أُكْتِبَ, also muḍāriʿ maʿrūf manṣūb · 1s
- كتب · Form IV · muḍāriʿ maʿrūf manṣūb · 1s: أُكْتِبَ, also māḍī majhūl · 3ms
- ءذن · Form IV · māḍī majhūl · 3ms: أُوذِنَ, also muḍāriʿ maʿrūf manṣūb · 1s

### irab-marfu-and-mabni-alike

> Here the nūn can be the marfūʿ ending or the nūn of هُنَّ and أَنْتُنَّ, so marfūʿ and mabnī are both right.

Example: يَدْعُونَ · تَرْمِينَ

Words: 848

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3mp: يَدْعُونَ
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 2fs: تَتَدَاعَيْنَ
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 2fs: تَسْتَدْعِينَ

### irab-marfu-and-dropped-nun-alike

> Here the yāʾ can end هِيَ or أَنْتَ in marfūʿ, or أَنْتِ in manṣūb and majzūm once its nūn drops, so every one of them is right.

Example: تَرْمِي · لَنْ تَرْمِي

Words: 312

- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3fs: تَسْتَدْعِي
- بهو · Form III · muḍāriʿ maʿrūf marfūʿ · 3fs: تُبَاهِي
- سمو · Form II · muḍāriʿ maʿrūf marfūʿ · 3fs: تُسَمِّي

### irab-past-and-command-mabni

> A māḍī or an amr is always mabnī. Only a muḍāriʿ is marfūʿ, manṣūb or majzūm.

Example: نَصَرَ · اُنْصُرْ

Words: 16146

- كتب · Form I · māḍī maʿrūf · 3ms: كَتَبَ
- كتب · Form I · amr · 2ms: اُكْتُبْ
- كتب · Form II · māḍī maʿrūf · 3ms: كَتَّبَ

### irab-nun-al-niswa-mabni

> The nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. Its ending stays the same after لَنْ and لَمْ.

Example: يَكْتُبْنَ · لَمْ يَكْتُبْنَ

Words: 4842

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fp: يَكْتُبْنَ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَتِّبْنَ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3fp: يُكَاتِبْنَ

### irab-mudari-takes-irab

> Only the nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. Any other muḍāriʿ is marfūʿ, manṣūb or majzūm.

Example: يَكْتُبْنَ · يَكْتُبُ

Words: 32257

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ · يَكْتُبَ · يَكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ · يُكَتِّبَ · يُكَتِّبْ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ · يُكَاتِبَ · يُكَاتِبْ

### irab-damma-or-fatha

> A ḍamma on the last letter is marfūʿ. A fatḥa is manṣūb.

Example: يَكْتُبُ · لَنْ يَكْتُبَ

Words: 7641

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ · يَكْتُبَ · يَكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ · يُكَتِّبَ · يُكَتِّبْ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ · يُكَاتِبَ · يُكَاتِبْ

### irab-damma-or-sukun

> A ḍamma on the last letter is marfūʿ. A sukūn is majzūm.

Example: يَكْتُبُ · لَمْ يَكْتُبْ

Words: 5520

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَكْتُبُ · يَكْتُبَ · يَكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَتِّبُ · يُكَتِّبَ · يُكَتِّبْ
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُكَاتِبُ · يُكَاتِبَ · يُكَاتِبْ

### irab-fatha-or-sukun

> A fatḥa on the last letter is manṣūb. A sukūn is majzūm.

Example: لَنْ يَكْتُبَ · لَمْ يَكْتُبْ

Words: 5472

- كتب · Form I · muḍāriʿ maʿrūf manṣūb · 3ms: يَكْتُبُ · يَكْتُبَ · يَكْتُبْ
- كتب · Form II · muḍāriʿ maʿrūf manṣūb · 3ms: يُكَتِّبُ · يُكَتِّبَ · يُكَتِّبْ
- كتب · Form III · muḍāriʿ maʿrūf manṣūb · 3ms: يُكَاتِبُ · يُكَاتِبَ · يُكَاتِبْ

### irab-nun-kept-or-dropped

> The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.

Example: يَكْتُبُونَ · لَنْ يَكْتُبُوا

Words: 37610

- كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3md: يَكْتُبَانِ · يَكْتُبَا · يَكْتُبَا
- كتب · Form II · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَتِّبَانِ · يُكَتِّبَا · يُكَتِّبَا
- كتب · Form III · muḍāriʿ maʿrūf marfūʿ · 3md: يُكَاتِبَانِ · يُكَاتِبَا · يُكَاتِبَا

### irab-nun-dropped-in-both

> Without its nūn the word is manṣūb and majzūm alike, so both are right.

Example: لَنْ يَكْتُبُوا · لَمْ يَكْتُبُوا

Words: 12626

- كتب · Form I · muḍāriʿ maʿrūf manṣūb · 3md: يَكْتُبَانِ · يَكْتُبَا · يَكْتُبَا
- كتب · Form II · muḍāriʿ maʿrūf manṣūb · 3md: يُكَتِّبَانِ · يُكَتِّبَا · يُكَتِّبَا
- كتب · Form III · muḍāriʿ maʿrūf manṣūb · 3md: يُكَاتِبَانِ · يُكَاتِبَا · يُكَاتِبَا

### irab-naqis-jazm-drops

> In a nāqiṣ verb, a dropped last letter means majzūm.

Example: يَدْعُو · لَمْ يَدْعُ

Words: 4931

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَدْعُو · يَدْعُوَ · يَدْعُ
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَدَاعَى · يَتَدَاعَى · يَتَدَاعَ
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَدْعِي · يَسْتَدْعِيَ · يَسْتَدْعِ

### irab-naqis-fatha

> In a nāqiṣ verb, a fatḥa on the last wāw or yāʾ means manṣūb. With no vowel on it, the word is marfūʿ.

Example: يَرْمِي · لَنْ يَرْمِيَ

Words: 731

- دعو · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَدْعُو · يَدْعُوَ · يَدْعُ
- دعو · Form X · muḍāriʿ maʿrūf marfūʿ · 3ms: يَسْتَدْعِي · يَسْتَدْعِيَ · يَسْتَدْعِ
- بهو · Form III · muḍāriʿ maʿrūf marfūʿ · 3ms: يُبَاهِي · يُبَاهِيَ · يُبَاهِ

### irab-naqis-alif

> In a nāqiṣ verb ending in alif, the alif takes no fatḥa, so marfūʿ and manṣūb are written the same. Both are right.

Example: يَنْسَى · لَنْ يَنْسَى

Words: 1100

- دعو · Form I · muḍāriʿ majhūl marfūʿ · 3ms: يُدْعَى · يُدْعَى · يُدْعَ
- دعو · Form VI · muḍāriʿ maʿrūf marfūʿ · 3ms: يَتَدَاعَى · يَتَدَاعَى · يَتَدَاعَ
- دعو · Form X · muḍāriʿ majhūl marfūʿ · 3ms: يُسْتَدْعَى · يُسْتَدْعَى · يُسْتَدْعَ

### irab-doubled-jazm

> In a muḍāʿaf verb whose last letter has a shadda, majzūm takes a fatḥa, as manṣūb does. Without the shadda it takes a sukūn.

Example: لَمْ يَمُدَّ · لَمْ يُمَدِّدْ

Words: 3753

- مدد · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms: يَمُدُّ · يَمُدَّ · يَمُدَّ
- مدد · Form II · muḍāriʿ maʿrūf marfūʿ · 3ms: يُمَدِّدُ · يُمَدِّدَ · يُمَدِّدْ
- مدد · Form IV · muḍāriʿ maʿrūf marfūʿ · 3ms: يُمِدُّ · يُمِدَّ · يُمِدَّ

## Cells written as none

| Cell | Words | Sample |
|---|---|---|

## Cells written as none that no word reaches

- nūn al-niswa answered as a state · 3fp · lafif_mafruq
- nūn al-niswa answered as a state · 3fp · lafif_maqrun
- nūn al-niswa answered as a state · 2fp · lafif_mafruq
- nūn al-niswa answered as a state · 2fp · lafif_maqrun
- mabnī said for a state · 3ms · lafif_mafruq
- mabnī said for a state · 3ms · lafif_maqrun
- mabnī said for a state · 3md · lafif_mafruq
- mabnī said for a state · 3md · lafif_maqrun
- mabnī said for a state · 3mp · lafif_mafruq
- mabnī said for a state · 3mp · lafif_maqrun
- mabnī said for a state · 3fs · lafif_mafruq
- mabnī said for a state · 3fs · lafif_maqrun
- mabnī said for a state · 3fd · lafif_mafruq
- mabnī said for a state · 3fd · lafif_maqrun
- mabnī said for a state · 2ms · lafif_mafruq
- mabnī said for a state · 2ms · lafif_maqrun
- mabnī said for a state · 2md · lafif_mafruq
- mabnī said for a state · 2md · lafif_maqrun
- mabnī said for a state · 2mp · lafif_mafruq
- mabnī said for a state · 2mp · lafif_maqrun
- mabnī said for a state · 2fs · lafif_mafruq
- mabnī said for a state · 2fs · lafif_maqrun
- mabnī said for a state · 2fd · lafif_mafruq
- mabnī said for a state · 2fd · lafif_maqrun
- mabnī said for a state · 1s · lafif_mafruq
- mabnī said for a state · 1s · lafif_maqrun
- mabnī said for a state · 1p · lafif_mafruq
- mabnī said for a state · 1p · lafif_maqrun
- marfūʿ and manṣūb mixed up · 3ms · lafif_mafruq
- marfūʿ and manṣūb mixed up · 3ms · lafif_maqrun
- marfūʿ and manṣūb mixed up · 3md · lafif_mafruq
- marfūʿ and manṣūb mixed up · 3md · lafif_maqrun
- marfūʿ and manṣūb mixed up · 3mp · lafif_mafruq
- marfūʿ and manṣūb mixed up · 3mp · lafif_maqrun
- marfūʿ and manṣūb mixed up · 3fs · lafif_mafruq
- marfūʿ and manṣūb mixed up · 3fs · lafif_maqrun
- marfūʿ and manṣūb mixed up · 3fd · lafif_mafruq
- marfūʿ and manṣūb mixed up · 3fd · lafif_maqrun
- marfūʿ and manṣūb mixed up · 2ms · lafif_mafruq
- marfūʿ and manṣūb mixed up · 2ms · lafif_maqrun
- marfūʿ and manṣūb mixed up · 2md · lafif_mafruq
- marfūʿ and manṣūb mixed up · 2md · lafif_maqrun
- marfūʿ and manṣūb mixed up · 2mp · lafif_mafruq
- marfūʿ and manṣūb mixed up · 2mp · lafif_maqrun
- marfūʿ and manṣūb mixed up · 2fs · lafif_mafruq
- marfūʿ and manṣūb mixed up · 2fs · lafif_maqrun
- marfūʿ and manṣūb mixed up · 2fd · lafif_mafruq
- marfūʿ and manṣūb mixed up · 2fd · lafif_maqrun
- marfūʿ and manṣūb mixed up · 1s · lafif_mafruq
- marfūʿ and manṣūb mixed up · 1s · lafif_maqrun
- marfūʿ and manṣūb mixed up · 1p · lafif_mafruq
- marfūʿ and manṣūb mixed up · 1p · lafif_maqrun
- marfūʿ and majzūm mixed up · 3ms · lafif_mafruq
- marfūʿ and majzūm mixed up · 3ms · lafif_maqrun
- marfūʿ and majzūm mixed up · 3md · lafif_mafruq
- marfūʿ and majzūm mixed up · 3md · lafif_maqrun
- marfūʿ and majzūm mixed up · 3mp · lafif_mafruq
- marfūʿ and majzūm mixed up · 3mp · lafif_maqrun
- marfūʿ and majzūm mixed up · 3fs · lafif_mafruq
- marfūʿ and majzūm mixed up · 3fs · lafif_maqrun
- marfūʿ and majzūm mixed up · 3fd · lafif_mafruq
- marfūʿ and majzūm mixed up · 3fd · lafif_maqrun
- marfūʿ and majzūm mixed up · 2ms · lafif_mafruq
- marfūʿ and majzūm mixed up · 2ms · lafif_maqrun
- marfūʿ and majzūm mixed up · 2md · lafif_mafruq
- marfūʿ and majzūm mixed up · 2md · lafif_maqrun
- marfūʿ and majzūm mixed up · 2mp · lafif_mafruq
- marfūʿ and majzūm mixed up · 2mp · lafif_maqrun
- marfūʿ and majzūm mixed up · 2fs · lafif_mafruq
- marfūʿ and majzūm mixed up · 2fs · lafif_maqrun
- marfūʿ and majzūm mixed up · 2fd · lafif_mafruq
- marfūʿ and majzūm mixed up · 2fd · lafif_maqrun
- marfūʿ and majzūm mixed up · 1s · lafif_mafruq
- marfūʿ and majzūm mixed up · 1s · lafif_maqrun
- marfūʿ and majzūm mixed up · 1p · lafif_mafruq
- marfūʿ and majzūm mixed up · 1p · lafif_maqrun
- manṣūb and majzūm mixed up · 3ms · lafif_mafruq
- manṣūb and majzūm mixed up · 3ms · lafif_maqrun
- manṣūb and majzūm mixed up · 3md · salim
- manṣūb and majzūm mixed up · 3md · mahmuz
- manṣūb and majzūm mixed up · 3md · mudaaf
- manṣūb and majzūm mixed up · 3md · mithal_waw
- manṣūb and majzūm mixed up · 3md · mithal_ya
- manṣūb and majzūm mixed up · 3md · ajwaf_waw
- manṣūb and majzūm mixed up · 3md · ajwaf_ya
- manṣūb and majzūm mixed up · 3md · naqis_waw
- manṣūb and majzūm mixed up · 3md · naqis_ya
- manṣūb and majzūm mixed up · 3md · lafif_mafruq
- manṣūb and majzūm mixed up · 3md · lafif_maqrun
- manṣūb and majzūm mixed up · 3mp · salim
- manṣūb and majzūm mixed up · 3mp · mahmuz
- manṣūb and majzūm mixed up · 3mp · mudaaf
- manṣūb and majzūm mixed up · 3mp · mithal_waw
- manṣūb and majzūm mixed up · 3mp · mithal_ya
- manṣūb and majzūm mixed up · 3mp · ajwaf_waw
- manṣūb and majzūm mixed up · 3mp · ajwaf_ya
- manṣūb and majzūm mixed up · 3mp · naqis_waw
- manṣūb and majzūm mixed up · 3mp · naqis_ya
- manṣūb and majzūm mixed up · 3mp · lafif_mafruq
- manṣūb and majzūm mixed up · 3mp · lafif_maqrun
- manṣūb and majzūm mixed up · 3fs · lafif_mafruq
- manṣūb and majzūm mixed up · 3fs · lafif_maqrun
- manṣūb and majzūm mixed up · 3fd · salim
- manṣūb and majzūm mixed up · 3fd · mahmuz
- manṣūb and majzūm mixed up · 3fd · mudaaf
- manṣūb and majzūm mixed up · 3fd · mithal_waw
- manṣūb and majzūm mixed up · 3fd · mithal_ya
- manṣūb and majzūm mixed up · 3fd · ajwaf_waw
- manṣūb and majzūm mixed up · 3fd · ajwaf_ya
- manṣūb and majzūm mixed up · 3fd · naqis_waw
- manṣūb and majzūm mixed up · 3fd · naqis_ya
- manṣūb and majzūm mixed up · 3fd · lafif_mafruq
- manṣūb and majzūm mixed up · 3fd · lafif_maqrun
- manṣūb and majzūm mixed up · 2ms · lafif_mafruq
- manṣūb and majzūm mixed up · 2ms · lafif_maqrun
- manṣūb and majzūm mixed up · 2md · salim
- manṣūb and majzūm mixed up · 2md · mahmuz
- manṣūb and majzūm mixed up · 2md · mudaaf
- manṣūb and majzūm mixed up · 2md · mithal_waw
- manṣūb and majzūm mixed up · 2md · mithal_ya
- manṣūb and majzūm mixed up · 2md · ajwaf_waw
- manṣūb and majzūm mixed up · 2md · ajwaf_ya
- manṣūb and majzūm mixed up · 2md · naqis_waw
- manṣūb and majzūm mixed up · 2md · naqis_ya
- manṣūb and majzūm mixed up · 2md · lafif_mafruq
- manṣūb and majzūm mixed up · 2md · lafif_maqrun
- manṣūb and majzūm mixed up · 2mp · salim
- manṣūb and majzūm mixed up · 2mp · mahmuz
- manṣūb and majzūm mixed up · 2mp · mudaaf
- manṣūb and majzūm mixed up · 2mp · mithal_waw
- manṣūb and majzūm mixed up · 2mp · mithal_ya
- manṣūb and majzūm mixed up · 2mp · ajwaf_waw
- manṣūb and majzūm mixed up · 2mp · ajwaf_ya
- manṣūb and majzūm mixed up · 2mp · naqis_waw
- manṣūb and majzūm mixed up · 2mp · naqis_ya
- manṣūb and majzūm mixed up · 2mp · lafif_mafruq
- manṣūb and majzūm mixed up · 2mp · lafif_maqrun
- manṣūb and majzūm mixed up · 2fs · salim
- manṣūb and majzūm mixed up · 2fs · mahmuz
- manṣūb and majzūm mixed up · 2fs · mudaaf
- manṣūb and majzūm mixed up · 2fs · mithal_waw
- manṣūb and majzūm mixed up · 2fs · mithal_ya
- manṣūb and majzūm mixed up · 2fs · ajwaf_waw
- manṣūb and majzūm mixed up · 2fs · ajwaf_ya
- manṣūb and majzūm mixed up · 2fs · naqis_waw
- manṣūb and majzūm mixed up · 2fs · naqis_ya
- manṣūb and majzūm mixed up · 2fs · lafif_mafruq
- manṣūb and majzūm mixed up · 2fs · lafif_maqrun
- manṣūb and majzūm mixed up · 2fd · salim
- manṣūb and majzūm mixed up · 2fd · mahmuz
- manṣūb and majzūm mixed up · 2fd · mudaaf
- manṣūb and majzūm mixed up · 2fd · mithal_waw
- manṣūb and majzūm mixed up · 2fd · mithal_ya
- manṣūb and majzūm mixed up · 2fd · ajwaf_waw
- manṣūb and majzūm mixed up · 2fd · ajwaf_ya
- manṣūb and majzūm mixed up · 2fd · naqis_waw
- manṣūb and majzūm mixed up · 2fd · naqis_ya
- manṣūb and majzūm mixed up · 2fd · lafif_mafruq
- manṣūb and majzūm mixed up · 2fd · lafif_maqrun
- manṣūb and majzūm mixed up · 1s · lafif_mafruq
- manṣūb and majzūm mixed up · 1s · lafif_maqrun
- manṣūb and majzūm mixed up · 1p · lafif_mafruq
- manṣūb and majzūm mixed up · 1p · lafif_maqrun
- several right on one ending · 3ms · salim
- several right on one ending · 3ms · mahmuz
- several right on one ending · 3ms · mithal_waw
- several right on one ending · 3ms · mithal_ya
- several right on one ending · 3ms · ajwaf_waw
- several right on one ending · 3ms · ajwaf_ya
- several right on one ending · 3ms · lafif_mafruq
- several right on one ending · 3ms · lafif_maqrun
- several right on one ending · 3md · lafif_mafruq
- several right on one ending · 3md · lafif_maqrun
- several right on one ending · 3mp · lafif_mafruq
- several right on one ending · 3mp · lafif_maqrun
- several right on one ending · 3fs · salim
- several right on one ending · 3fs · mahmuz
- several right on one ending · 3fs · mithal_waw
- several right on one ending · 3fs · mithal_ya
- several right on one ending · 3fs · ajwaf_waw
- several right on one ending · 3fs · ajwaf_ya
- several right on one ending · 3fs · lafif_mafruq
- several right on one ending · 3fs · lafif_maqrun
- several right on one ending · 3fd · lafif_mafruq
- several right on one ending · 3fd · lafif_maqrun
- several right on one ending · 2ms · salim
- several right on one ending · 2ms · mahmuz
- several right on one ending · 2ms · mithal_waw
- several right on one ending · 2ms · mithal_ya
- several right on one ending · 2ms · ajwaf_waw
- several right on one ending · 2ms · ajwaf_ya
- several right on one ending · 2ms · lafif_mafruq
- several right on one ending · 2ms · lafif_maqrun
- several right on one ending · 2md · lafif_mafruq
- several right on one ending · 2md · lafif_maqrun
- several right on one ending · 2mp · lafif_mafruq
- several right on one ending · 2mp · lafif_maqrun
- several right on one ending · 2fs · lafif_mafruq
- several right on one ending · 2fs · lafif_maqrun
- several right on one ending · 2fd · lafif_mafruq
- several right on one ending · 2fd · lafif_maqrun
- several right on one ending · 1s · salim
- several right on one ending · 1s · mahmuz
- several right on one ending · 1s · mithal_waw
- several right on one ending · 1s · mithal_ya
- several right on one ending · 1s · ajwaf_waw
- several right on one ending · 1s · ajwaf_ya
- several right on one ending · 1s · lafif_mafruq
- several right on one ending · 1s · lafif_maqrun
- several right on one ending · 1p · salim
- several right on one ending · 1p · mahmuz
- several right on one ending · 1p · mithal_waw
- several right on one ending · 1p · mithal_ya
- several right on one ending · 1p · ajwaf_waw
- several right on one ending · 1p · ajwaf_ya
- several right on one ending · 1p · lafif_mafruq
- several right on one ending · 1p · lafif_maqrun
