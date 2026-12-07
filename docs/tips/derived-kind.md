# Which derivative it is: tips

The tip each derived noun of the lexicon gets when its type is missed, read from the grids in
`Tips/Tables/DerivedKindTips*.swift` and the engine. A noun counts once for every other type its
verb spells another way. The Pick the derivative row reads the same grids when another noun of
the same verb is picked. Written by `DerivedKindTipGridTests`; rewrite it with
`AWZAN_WRITE_TIPS=1 swift test --filter DerivedKindTip`.

## Tips

### derived-kind-form-i-participles

> In Form I an alif after the first letter means ism fāʿil, and a mīm added in front means ism mafʿūl.

Example: كَاتِب · مَكْتُوب

Nouns: 221

- participles mixed up · Form I · salim · كتب: كَاتِب
- participles mixed up · Form I · mahmuz · ءخذ: آخِذ
- participles mixed up · Form I · mudaaf · مدد: مَادّ

### derived-kind-kasra-or-fatha

> In Forms II to X a kasra before the last letter means ism fāʿil. A fatḥa means ism mafʿūl.

Example: مُكْرِم · مُكْرَم

Nouns: 623

- participles mixed up · Form II · salim · كتب: مُكَتِّب
- participles mixed up · Form III · salim · كتب: مُكَاتِب
- participles mixed up · Form IV · salim · كتب: مُكْتِب

### derived-kind-hollow-ya-or-alif

> In an ajwaf verb of Forms IV and X, a yāʾ before the last letter means ism fāʿil, and an alif means ism mafʿūl.

Example: مُقِيل · مُقَال

Nouns: 40

- participles mixed up · Form IV · ajwaf_waw · قول: مُقِيل
- participles mixed up · Form X · ajwaf_waw · قول: مُسْتَقِيل
- participles mixed up · Form IV · ajwaf_ya · بيع: مُبِيع

### derived-kind-form-i-masdar

> In Form I the participles are on فَاعِل and مَفْعُول. A word on neither is the maṣdar.

Example: نَاصِر · مَنْصُور · نَصْر

Nouns: 334

- maṣdar and a participle mixed up · Form I · salim · كتب: كَاتِب
- maṣdar and a participle mixed up · Form I · mahmuz · ءخذ: آخِذ
- maṣdar and a participle mixed up · Form I · mudaaf · مدد: مَادّ

### derived-kind-form-iii-masdar

> In Form III a tāʾ marbūṭa at the end means maṣdar. The participles have none.

Example: مُكَاتَبَة · مُكَاتِب

Nouns: 156

- maṣdar and a participle mixed up · Form III · salim · كتب: مُكَاتِب
- maṣdar and a participle mixed up · Form III · mahmuz · ءخذ: مُؤَاخِذ
- maṣdar and a participle mixed up · Form III · mudaaf · ردد: مُرَادّ

### derived-kind-participles-open-with-mu

> In Forms II and IV to X, مُـ in front means a participle. The maṣdar never opens with it.

Example: مُكَتِّب · تَكْتِيب

Nouns: 1390

- maṣdar and a participle mixed up · Form II · salim · كتب: مُكَتِّب
- maṣdar and a participle mixed up · Form IV · salim · كتب: مُكْتِب
- maṣdar and a participle mixed up · Form VI · salim · كتب: مُتَكَاتِب

## Cells written as none

| Cell | Nouns | Sample |
|---|---|---|
| participles mixed up · Form IX · salim | 2 | حمر · Form IX · ism fāʿil: مُحْمَرّ |
| maṣdar and a participle mixed up · Form IX · salim | 6 | حمر · Form IX · ism fāʿil: مُحْمَرّ |
| participles mixed up · Form VIII · mudaaf | 6 | مدد · Form VIII · ism fāʿil: مُمْتَدّ |
| participles mixed up · Form VII · mudaaf | 6 | قدد · Form VII · ism fāʿil: مُنْقَدّ |
| participles mixed up · Form VI · mudaaf | 1 | مسس · Form VI · ism fāʿil: مُتَمَاسّ |
| maṣdar and a participle mixed up · Form I · ajwaf_waw | 51 | قول · Form I · ism fāʿil: قَائِل |
| participles mixed up · Form VII · ajwaf_waw | 1 | قود · Form VII · ism fāʿil: مُنْقَاد |
| maṣdar and a participle mixed up · Form I · ajwaf_ya | 37 | سير · Form I · ism fāʿil: سَائِر |
| participles mixed up · Form VII · ajwaf_ya | 1 | بيع · Form VII · ism fāʿil: مُنْبَاع |
| maṣdar and a participle mixed up · Form I · naqis_waw | 40 | دعو · Form I · ism fāʿil: دَاعِي |
| maṣdar and a participle mixed up · Form I · naqis_ya | 51 | رمي · Form I · ism fāʿil: رَامِي |

## Cells written as none that no noun reaches

- participles mixed up · Form I · lafif_mafruq
- participles mixed up · Form I · lafif_maqrun
- participles mixed up · Form II · lafif_mafruq
- participles mixed up · Form II · lafif_maqrun
- participles mixed up · Form III · mudaaf
- participles mixed up · Form III · lafif_mafruq
- participles mixed up · Form III · lafif_maqrun
- participles mixed up · Form IV · lafif_mafruq
- participles mixed up · Form IV · lafif_maqrun
- participles mixed up · Form V · lafif_mafruq
- participles mixed up · Form V · lafif_maqrun
- participles mixed up · Form VI · lafif_mafruq
- participles mixed up · Form VI · lafif_maqrun
- participles mixed up · Form VII · mahmuz
- participles mixed up · Form VII · mithal_waw
- participles mixed up · Form VII · mithal_ya
- participles mixed up · Form VII · lafif_mafruq
- participles mixed up · Form VII · lafif_maqrun
- participles mixed up · Form VIII · mithal_ya
- participles mixed up · Form VIII · ajwaf_waw
- participles mixed up · Form VIII · ajwaf_ya
- participles mixed up · Form VIII · lafif_mafruq
- participles mixed up · Form VIII · lafif_maqrun
- participles mixed up · Form IX · mahmuz
- participles mixed up · Form IX · mudaaf
- participles mixed up · Form IX · mithal_waw
- participles mixed up · Form IX · mithal_ya
- participles mixed up · Form IX · ajwaf_waw
- participles mixed up · Form IX · ajwaf_ya
- participles mixed up · Form IX · naqis_waw
- participles mixed up · Form IX · naqis_ya
- participles mixed up · Form IX · lafif_mafruq
- participles mixed up · Form IX · lafif_maqrun
- participles mixed up · Form X · lafif_mafruq
- participles mixed up · Form X · lafif_maqrun
- maṣdar and a participle mixed up · Form I · lafif_mafruq
- maṣdar and a participle mixed up · Form I · lafif_maqrun
- maṣdar and a participle mixed up · Form II · lafif_mafruq
- maṣdar and a participle mixed up · Form II · lafif_maqrun
- maṣdar and a participle mixed up · Form III · lafif_mafruq
- maṣdar and a participle mixed up · Form III · lafif_maqrun
- maṣdar and a participle mixed up · Form IV · lafif_mafruq
- maṣdar and a participle mixed up · Form IV · lafif_maqrun
- maṣdar and a participle mixed up · Form V · lafif_mafruq
- maṣdar and a participle mixed up · Form V · lafif_maqrun
- maṣdar and a participle mixed up · Form VI · lafif_mafruq
- maṣdar and a participle mixed up · Form VI · lafif_maqrun
- maṣdar and a participle mixed up · Form VII · mahmuz
- maṣdar and a participle mixed up · Form VII · mithal_waw
- maṣdar and a participle mixed up · Form VII · mithal_ya
- maṣdar and a participle mixed up · Form VII · lafif_mafruq
- maṣdar and a participle mixed up · Form VII · lafif_maqrun
- maṣdar and a participle mixed up · Form VIII · mithal_ya
- maṣdar and a participle mixed up · Form VIII · ajwaf_waw
- maṣdar and a participle mixed up · Form VIII · lafif_mafruq
- maṣdar and a participle mixed up · Form VIII · lafif_maqrun
- maṣdar and a participle mixed up · Form IX · mahmuz
- maṣdar and a participle mixed up · Form IX · mudaaf
- maṣdar and a participle mixed up · Form IX · mithal_waw
- maṣdar and a participle mixed up · Form IX · mithal_ya
- maṣdar and a participle mixed up · Form IX · ajwaf_waw
- maṣdar and a participle mixed up · Form IX · ajwaf_ya
- maṣdar and a participle mixed up · Form IX · naqis_waw
- maṣdar and a participle mixed up · Form IX · naqis_ya
- maṣdar and a participle mixed up · Form IX · lafif_mafruq
- maṣdar and a participle mixed up · Form IX · lafif_maqrun
- maṣdar and a participle mixed up · Form X · lafif_mafruq
- maṣdar and a participle mixed up · Form X · lafif_maqrun
