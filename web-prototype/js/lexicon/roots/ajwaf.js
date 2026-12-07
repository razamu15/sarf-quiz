// Ajwaf — the ʿAYN is weak (قَالَ, سَارَ). Engine-conjugated by
// AjwafConjugator, which reads the weak letter off the root rather than off the
// type name, so one engine serves both variants.
//
// TWO TYPES LIVE HERE, ajwaf_waw and ajwaf_ya, split by which letter is weak
// because that is what decides the iʿlāl. The student sees one chip, أَجْوَف.
//
// Record shape, engine routing and the trans/bab/masdar conventions are
// documented once in the barrel, ../roots.js — read that first.

export const AJWAF_ROOTS = [
  // --- Ajwaf wāw · و as middle radical ---------------------------------------
  {
    root: ['ق', 'و', 'ل'], type: 'ajwaf_waw',
    forms: {
      I: {
        bab: 'au', meanings: ['to say'], masdar: 'قَوْل', trans: true,
        en: { past: 'said', pp: 'said', pres3: 'says', ing: 'saying' },
        manualTables: {
          madi_malum: {
            '3ms': 'قَالَ', '3md': 'قَالَا', '3mp': 'قَالُوا',
            '3fs': 'قَالَتْ', '3fd': 'قَالَتَا', '3fp': 'قُلْنَ',
            '2ms': 'قُلْتَ', '2md': 'قُلْتُمَا', '2mp': 'قُلْتُمْ',
            '2fs': 'قُلْتِ', '2fd': 'قُلْتُمَا', '2fp': 'قُلْتُنَّ',
            '1s': 'قُلْتُ', '1p': 'قُلْنَا',
          },
          madi_majhul: {
            '3ms': 'قِيلَ', '3md': 'قِيلَا', '3mp': 'قِيلُوا',
            '3fs': 'قِيلَتْ', '3fd': 'قِيلَتَا', '3fp': 'قِلْنَ',
            '2ms': 'قِلْتَ', '2md': 'قِلْتُمَا', '2mp': 'قِلْتُمْ',
            '2fs': 'قِلْتِ', '2fd': 'قِلْتُمَا', '2fp': 'قِلْتُنَّ',
            '1s': 'قِلْتُ', '1p': 'قِلْنَا',
          },
          mudari_malum_raf: {
            '3ms': 'يَقُولُ', '3md': 'يَقُولَانِ', '3mp': 'يَقُولُونَ',
            '3fs': 'تَقُولُ', '3fd': 'تَقُولَانِ', '3fp': 'يَقُلْنَ',
            '2ms': 'تَقُولُ', '2md': 'تَقُولَانِ', '2mp': 'تَقُولُونَ',
            '2fs': 'تَقُولِينَ', '2fd': 'تَقُولَانِ', '2fp': 'تَقُلْنَ',
            '1s': 'أَقُولُ', '1p': 'نَقُولُ',
          },
          mudari_majhul_raf: {
            '3ms': 'يُقَالُ', '3md': 'يُقَالَانِ', '3mp': 'يُقَالُونَ',
            '3fs': 'تُقَالُ', '3fd': 'تُقَالَانِ', '3fp': 'يُقَلْنَ',
            '2ms': 'تُقَالُ', '2md': 'تُقَالَانِ', '2mp': 'تُقَالُونَ',
            '2fs': 'تُقَالِينَ', '2fd': 'تُقَالَانِ', '2fp': 'تُقَلْنَ',
            '1s': 'أُقَالُ', '1p': 'نُقَالُ',
          },
          mudari_malum_nasb: {
            '3ms': 'يَقُولَ', '3md': 'يَقُولَا', '3mp': 'يَقُولُوا',
            '3fs': 'تَقُولَ', '3fd': 'تَقُولَا', '3fp': 'يَقُلْنَ',
            '2ms': 'تَقُولَ', '2md': 'تَقُولَا', '2mp': 'تَقُولُوا',
            '2fs': 'تَقُولِي', '2fd': 'تَقُولَا', '2fp': 'تَقُلْنَ',
            '1s': 'أَقُولَ', '1p': 'نَقُولَ',
          },
          mudari_malum_jazm: {
            '3ms': 'يَقُلْ', '3md': 'يَقُولَا', '3mp': 'يَقُولُوا',
            '3fs': 'تَقُلْ', '3fd': 'تَقُولَا', '3fp': 'يَقُلْنَ',
            '2ms': 'تَقُلْ', '2md': 'تَقُولَا', '2mp': 'تَقُولُوا',
            '2fs': 'تَقُولِي', '2fd': 'تَقُولَا', '2fp': 'تَقُلْنَ',
            '1s': 'أَقُلْ', '1p': 'نَقُلْ',
          },
          amr_malum: {
            '2ms': 'قُلْ', '2md': 'قُولَا', '2mp': 'قُولُوا',
            '2fs': 'قُولِي', '2fd': 'قُولَا', '2fp': 'قُلْنَ',
          },
        },
        reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%82%D9%8E%D8%A7%D9%84%D9%8E.html',
      },
      // The mazīd forms carry no fixtures and never did: manualTables were only
      // ever a stand-in for a missing ENGINE, and the ajwaf engine has been
      // authoring III–X for as long as it has existed. These go through it.
      II: { meanings: ['to make (someone) say'], trans: true,
            en: { past: 'made say', pp: 'made to say', pres3: 'makes say', ing: 'making say' } },
      III: { meanings: ['to negotiate with'], trans: true,
             en: { past: 'negotiated with', pp: 'negotiated with', pres3: 'negotiates with', ing: 'negotiating with' } },
      IV: { meanings: ['to release from a contract'], trans: true,
            en: { past: 'released', pp: 'released', pres3: 'releases', ing: 'releasing' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D9%82%D9%8E%D8%A7%D9%84%D9%8E.html' },
      V: { meanings: ['to fabricate a saying against'], trans: true,
           en: { past: 'fabricated against', pp: 'fabricated against', pres3: 'fabricates against', ing: 'fabricating against' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D9%82%D9%8E%D9%88%D9%91%D9%8E%D9%84%D9%8E.html' },
      VI: { meanings: ['to converse with one another'], trans: false,
            en: { past: 'conversed with one another', pres3: 'converse with one another', ing: 'conversing with one another' } },
      X: { meanings: ['to resign'], trans: false,
           en: { past: 'resigned', pres3: 'resigns', ing: 'resigning' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A7%D9%90%D8%B3%D9%92%D8%AA%D9%8E%D9%82%D9%8E%D8%A7%D9%84%D9%8E.html' },
    },
  },
  {
    root: ['ن', 'و', 'م'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'aa', meanings: ['to sleep'], masdar: 'نَوْم', trans: false,
           en: { past: 'slept', pres3: 'sleeps', ing: 'sleeping' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%86%D9%8E%D8%A7%D9%85%D9%8E.html' },
      II: { meanings: ['to put to sleep'], trans: true,
            en: { past: 'put to sleep', pp: 'put to sleep', pres3: 'puts to sleep', ing: 'putting to sleep' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%86%D9%8E%D9%88%D9%91%D9%8E%D9%85%D9%8E.html' },
      IV: { meanings: ['to lay down / put to sleep'], trans: true,
            en: { past: 'laid down', pp: 'laid down', pres3: 'lays down', ing: 'laying down' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D9%86%D9%8E%D8%A7%D9%85%D9%8E.html' },
      VI: { meanings: ['to pretend to sleep'], trans: false,
            en: { past: 'pretended to sleep', pres3: 'pretends to sleep', ing: 'pretending to sleep' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D9%86%D9%8E%D8%A7%D9%88%D9%8E%D9%85%D9%8E.html' },
      X: { meanings: ['to feel at ease'], trans: false,
           en: { past: 'felt at ease', pres3: 'feels at ease', ing: 'feeling at ease' } },
    },
  },
  {
    root: ['خ', 'و', 'ف'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'aa', meanings: ['to fear'], masdar: 'خَوْف', trans: true,
           en: { past: 'feared', pp: 'feared', pres3: 'fears', ing: 'fearing' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AE%D9%8E%D8%A7%D9%81%D9%8E.html' },
      II: { meanings: ['to frighten / intimidate'], trans: true,
            en: { past: 'frightened', pp: 'frightened', pres3: 'frightens', ing: 'frightening' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AE%D9%8E%D9%88%D9%91%D9%8E%D9%81%D9%8E.html' },
      IV: { meanings: ['to scare'], trans: true,
            en: { past: 'scared', pp: 'scared', pres3: 'scares', ing: 'scaring' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D8%AE%D9%8E%D8%A7%D9%81%D9%8E.html' },
      V: { meanings: ['to be apprehensive'], trans: false,
           en: { past: 'was apprehensive', pres3: 'is apprehensive', ing: 'being apprehensive' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%AE%D9%8E%D9%88%D9%91%D9%8E%D9%81%D9%8E.html' },
    },
  },
  {
  root: ['ف', 'و', 'ت'], type: 'ajwaf_waw',
  forms: {
    I: { bab: 'au', meanings: ['to pass / escape'], masdar: 'فَوْت', trans: false,
         en: { past: 'passed', pres3: 'passes', ing: 'passing' } },
    III: { meanings: ['to distinguish between'], trans: true,
           en: { past: 'distinguished between', pp: 'distinguished between',
                 pres3: 'distinguishes between', ing: 'distinguishing between' } },
    VI: { meanings: ['to differ / vary'], trans: false,
          en: { past: 'differed', pres3: 'differs', ing: 'differing' },
          reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D9%81%D9%8E%D8%A7%D9%88%D9%8E%D8%AA%D9%8E.html' },
  },
},
  {
    root: ['م', 'و', 'ت'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to die'], masdar: 'مَوْت', trans: false,
           en: { past: 'died', pres3: 'dies', ing: 'dying' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%85%D9%8E%D8%A7%D8%AA%D9%8E.html' },
      II: { meanings: ['to die off in numbers'], trans: false,
            en: { past: 'died off', pres3: 'dies off', ing: 'dying off' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%85%D9%8E%D9%88%D9%8E%D9%91%D8%AA%D9%8E.html' },
      IV: { meanings: ['to cause to die'], trans: true,
            en: { past: 'put to death', pp: 'put to death', pres3: 'puts to death', ing: 'putting to death' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D9%85%D9%8E%D8%A7%D8%AA%D9%8E.html' },
      V: { meanings: ['to feign death'], trans: false,
           en: { past: 'feigned death', pres3: 'feigns death', ing: 'feigning death' } },
      VI: { meanings: ['to pretend to be dead'], trans: false,
            en: { past: 'played dead', pres3: 'plays dead', ing: 'playing dead' } },
      X: { meanings: ['to fight to the death'], trans: false,
           en: { past: 'fought to the death', pres3: 'fights to the death', ing: 'fighting to the death' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A7%D9%90%D8%B3%D9%92%D8%AA%D9%8E%D9%85%D9%8E%D8%A7%D8%AA%D9%8E.html' },
    },
  },
  {
    root: ['ز', 'و', 'ر'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to visit'], masdar: 'زِيَارَة', trans: true,
           en: { past: 'visited', pp: 'visited', pres3: 'visits', ing: 'visiting' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B2%D9%8E%D8%A7%D8%B1%D9%8E.html' },
      II: { meanings: ['to forge / falsify'], trans: true,
            en: { past: 'forged', pp: 'forged', pres3: 'forges', ing: 'forging' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B2%D9%8E%D9%88%D9%91%D9%8E%D8%B1%D9%8E.html' },
      VI: { meanings: ['to visit one another'], trans: false,
            en: { past: 'visited one another', pres3: 'visit one another', ing: 'visiting one another' } },
      X: { meanings: ['to ask (someone) for a visit'], trans: true,
           en: { past: 'asked for a visit', pp: 'asked for a visit', pres3: 'asks for a visit', ing: 'asking for a visit' } },
    },
  },
  {
    root: ['ص', 'و', 'م'], type: 'ajwaf_waw',
    forms: {
      // Form I only, and that is a finding rather than a gap: صَوَّمَ and أَصَامَ
      // are both in the dictionaries but neither is in live use, and a mazīd
      // form nobody says is a distractor a quiz would offer as a real word.
      // صِيَام is the commoner NOUN; صَوْم is the maṣdar proper.
      I: { bab: 'au', meanings: ['to fast'], masdar: 'صَوْم', trans: false,
           en: { past: 'fasted', pres3: 'fasts', ing: 'fasting' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B5%D9%8E%D8%A7%D9%85%D9%8E.html' },
    },
  },
  {
    root: ['ق', 'و', 'م'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to stand / rise'], masdar: 'قِيَام', trans: false,
           en: { past: 'stood', pres3: 'stands', ing: 'standing' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%82%D9%8E%D8%A7%D9%85%D9%8E.html' },
      II: { meanings: ['to straighten / evaluate'], trans: true,
            en: { past: 'evaluated', pp: 'evaluated', pres3: 'evaluates', ing: 'evaluating' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%82%D9%8E%D9%88%D9%91%D9%8E%D9%85%D9%8E.html' },
      III: { meanings: ['to resist / withstand'], trans: true,
             en: { past: 'resisted', pp: 'resisted', pres3: 'resists', ing: 'resisting' },
             reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%82%D9%8E%D8%A7%D9%88%D9%8E%D9%85%D9%8E.html' },
      IV: { meanings: ['to establish / perform'], trans: true,
            en: { past: 'established', pp: 'established', pres3: 'establishes', ing: 'establishing' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D9%82%D9%8E%D8%A7%D9%85%D9%8E.html' },
      X: { meanings: ['to be upright / straight'], trans: false,
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A7%D9%90%D8%B3%D9%92%D8%AA%D9%8E%D9%82%D9%8E%D8%A7%D9%85%D9%8E.html' },
    },
  },
  {
    root: ['ع', 'و', 'د'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to return / to come back'], masdar: 'عَوْدَة', trans: false,
           en: { past: 'returned', pres3: 'returns', ing: 'returning' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B9%D9%8E%D8%A7%D8%AF%D9%8E.html' },
      II: { meanings: ['to accustom'], trans: true,
            en: { past: 'accustomed', pp: 'accustomed', pres3: 'accustoms', ing: 'accustoming' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B9%D9%8E%D9%88%D9%8E%D9%91%D8%AF%D9%8E.html' },
      IV: { meanings: ['to repeat / to give back'], trans: true,
            en: { past: 'repeated', pp: 'repeated', pres3: 'repeats', ing: 'repeating' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D8%B9%D9%8E%D8%A7%D8%AF%D9%8E.html' },
      V: { meanings: ['to get used to'], trans: true,
           en: { past: 'got used to', pp: 'got used to', pres3: 'gets used to', ing: 'getting used to' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%B9%D9%8E%D9%88%D9%8E%D9%91%D8%AF%D9%8E.html' },
      X: { meanings: ['to recover / to regain'], trans: true,
           en: { past: 'recovered', pp: 'recovered', pres3: 'recovers', ing: 'recovering' } },
    },
  },
  {
    root: ['ق', 'و', 'د'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to lead / to drive'], masdar: 'قِيَادَة', trans: true,
           en: { past: 'led', pp: 'led', pres3: 'leads', ing: 'leading' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%82%D9%8E%D8%A7%D8%AF%D9%8E.html' },
      VII: { meanings: ['to submit / to be led'], trans: false,
             en: { past: 'submitted', pres3: 'submits', ing: 'submitting' },
             reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A7%D9%90%D9%86%D9%92%D9%82%D9%8E%D8%A7%D8%AF%D9%8E.html' },
    },
  },
  {
    root: ['ط', 'و', 'ف'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to go around / to circumambulate'], masdar: 'طَوَاف', trans: false,
           en: { past: 'went around', pres3: 'goes around', ing: 'going around' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B7%D9%8E%D8%A7%D9%81%D9%8E.html' },
      II: { meanings: ['to take (someone) around'], trans: true,
            en: { past: 'took around', pp: 'taken around', pres3: 'takes around', ing: 'taking around' } },
    },
  },
  {
    root: ['ف', 'و', 'ز'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to win / to triumph'], masdar: 'فَوْز', trans: false,
           en: { past: 'won', pres3: 'wins', ing: 'winning' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%81%D9%8E%D8%A7%D8%B2%D9%8E.html' },
    },
  },
  {
    root: ['ذ', 'و', 'ق'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to taste'], masdar: 'ذَوْق', trans: true,
           en: { past: 'tasted', pp: 'tasted', pres3: 'tastes', ing: 'tasting' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B0%D9%8E%D8%A7%D9%82%D9%8E.html' },
      IV: { meanings: ['to make (someone) taste'], trans: true,
            en: { past: 'made taste', pp: 'made to taste', pres3: 'makes taste', ing: 'making taste' } },
      V: { meanings: ['to savour'], trans: true,
           en: { past: 'savoured', pp: 'savoured', pres3: 'savours', ing: 'savouring' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%B0%D9%8E%D9%88%D9%8E%D9%91%D9%82%D9%8E.html' },
    },
  },
  {
    root: ['ط', 'و', 'ل'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to be long'], masdar: 'طُول', trans: false,
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B7%D9%8E%D8%A7%D9%84%D9%8E.html' },
      II: { meanings: ['to lengthen'], trans: true,
            en: { past: 'lengthened', pp: 'lengthened', pres3: 'lengthens', ing: 'lengthening' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B7%D9%8E%D9%88%D9%8E%D9%91%D9%84%D9%8E.html' },
      IV: { meanings: ['to prolong'], trans: true,
            en: { past: 'prolonged', pp: 'prolonged', pres3: 'prolongs', ing: 'prolonging' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D8%B7%D9%8E%D8%A7%D9%84%D9%8E.html' },
      VI: { meanings: ['to act arrogantly'], trans: false,
            en: { past: 'acted arrogantly', pres3: 'acts arrogantly', ing: 'acting arrogantly' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%B7%D9%8E%D8%A7%D9%88%D9%8E%D9%84%D9%8E.html' },
    },
  },
  {
    root: ['ل', 'و', 'م'], type: 'ajwaf_waw',
    forms: {
      I: { bab: 'au', meanings: ['to blame'], masdar: 'لَوْم', trans: true,
           en: { past: 'blamed', pp: 'blamed', pres3: 'blames', ing: 'blaming' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%84%D9%8E%D8%A7%D9%85%D9%8E.html' },
      VI: { meanings: ['to blame one another'], trans: false,
            en: { past: 'blamed one another', pres3: 'blame one another', ing: 'blaming one another' } },
    },
  },
  // --- Ajwaf yāʾ · ي as middle radical ---------------------------------------
  {
    root: ['س', 'ي', 'ر'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to travel / journey'], masdar: 'سَيْر', trans: false,
           en: { past: 'travelled', pres3: 'travels', ing: 'travelling' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B3%D9%8E%D8%A7%D8%B1%D9%8E.html' },
      II: { meanings: ['to set in motion'], trans: true,
            en: { past: 'set in motion', pp: 'set in motion', pres3: 'sets in motion', ing: 'setting in motion' } },
      III: { meanings: ['to keep pace with'], trans: true,
             en: { past: 'kept pace with', pp: 'kept pace with', pres3: 'keeps pace with', ing: 'keeping pace with' } },
    },
  },
  {
    root: ['ب', 'ي', 'ع'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to sell'], masdar: 'بَيْع', trans: true,
           en: { past: 'sold', pp: 'sold', pres3: 'sells', ing: 'selling' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A8%D9%8E%D8%A7%D8%B9%D9%8E.html' },
      III: { meanings: ['to pledge allegiance to'], trans: true,
             en: { past: 'pledged allegiance to', pp: 'pledged allegiance to', pres3: 'pledges allegiance to', ing: 'pledging allegiance to' } },
      IV: { meanings: ['to offer for sale'], trans: true,
            en: { past: 'offered for sale', pp: 'offered for sale', pres3: 'offers for sale', ing: 'offering for sale' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D8%A8%D9%8E%D8%A7%D8%B9%D9%8E.html' },
      VI: { meanings: ['to trade with each other'], trans: false,
            en: { past: 'traded with each other', pres3: 'trade with each other', ing: 'trading with each other' } },
      // اِنْبَاعَ — passive/reflexive of بَاعَ: became sold, marketable. Also
      // used of water flowing, a snake coiling to strike, or a price
      // dropping, but "was sold" is the sense that pairs with this root's
      // other forms here.
      VII: { meanings: ['to be sold / to become marketable'], trans: false,
             en: { past: 'was sold', pres3: 'is sold', ing: 'being sold' } },
      VIII: { meanings: ['to buy / purchase'], trans: true,
              en: { past: 'bought', pp: 'bought', pres3: 'buys', ing: 'buying' },
              reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A7%D9%90%D8%A8%D9%92%D8%AA%D9%8E%D8%A7%D8%B9%D9%8E.html' },
    },
  },
  {
    root: ['ن', 'ي', 'ل'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'aa', meanings: ['to obtain / attain'], masdar: 'نَيْل', trans: true,
           en: { past: 'obtained', pp: 'obtained', pres3: 'obtains', ing: 'obtaining' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D9%86%D9%8E%D8%A7%D9%84%D9%8E.html' },
      IV: { meanings: ['to grant'], trans: true,
            en: { past: 'granted', pp: 'granted', pres3: 'grants', ing: 'granting' } },
    },
  },
  {
    root: ['ه', 'ي', 'ب'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'aa', meanings: ['to hold in awe'], masdar: 'هَيْبَة', trans: true,
           en: { past: 'held in awe', pp: 'held in awe', pres3: 'holds in awe', ing: 'holding in awe' } },
      V: { meanings: ['to dread'], trans: true,
           en: { past: 'dreaded', pp: 'dreaded', pres3: 'dreads', ing: 'dreading' } },
    },
  },
  {
    root: ['ب', 'ي', 'ت'], type: 'ajwaf_ya',
    forms: {
      // The lām is تاء, which is what the 1s and 2nd-person endings open with —
      // so the mutaḥarrik slots merge across the join (بِتُّ, not بِتْتُ), the
      // one place joinEnding()'s idghām fires for a non-muḍāʿaf root.
      I: { bab: 'ai', meanings: ['to spend the night'], masdar: 'بَيْتُوتَة', trans: false,
           en: { past: 'spent the night', pres3: 'spends the night', ing: 'spending the night' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A8%D9%8E%D8%A7%D8%AA%D9%8E.html' },
      II: { meanings: ['to plot by night'], trans: true,
            en: { past: 'plotted by night', pp: 'plotted by night', pres3: 'plots by night', ing: 'plotting by night' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A8%D9%8E%D9%8A%D9%91%D9%8E%D8%AA%D9%8E.html' },
      IV: { meanings: ['to lodge for the night'], trans: true,
            en: { past: 'lodged', pp: 'lodged', pres3: 'lodges', ing: 'lodging' } },
    },
  },
  {
    root: ['ع', 'ي', 'ش'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to live'], masdar: 'عَيْش', trans: false,
           en: { past: 'lived', pres3: 'lives', ing: 'living' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B9%D9%8E%D8%A7%D8%B4%D9%8E.html' },
      IV: { meanings: ['to provide a living for'], trans: true,
            en: { past: 'provided for', pp: 'provided for', pres3: 'provides for', ing: 'providing for' } },
      VI: { meanings: ['to coexist'], trans: false,
            en: { past: 'coexisted', pres3: 'coexists', ing: 'coexisting' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%B9%D9%8E%D8%A7%D9%8A%D9%8E%D8%B4%D9%8E.html' },
    },
  },
  {
    root: ['ز', 'ي', 'د'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to increase / to grow'], masdar: 'زِيَادَة', trans: true,
           en: { past: 'increased', pp: 'increased', pres3: 'increases', ing: 'increasing' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B2%D9%8E%D8%A7%D8%AF%D9%8E.html' },
      VI: { meanings: ['to increase steadily'], trans: false,
            en: { past: 'increased steadily', pres3: 'increases steadily', ing: 'increasing steadily' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%B2%D9%8E%D8%A7%D9%8A%D9%8E%D8%AF%D9%8E.html' },
      X: { meanings: ['to ask for more'], trans: true,
           en: { past: 'asked for more', pp: 'asked for more', pres3: 'asks for more', ing: 'asking for more' } },
    },
  },
  {
    root: ['س', 'ي', 'ل'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to flow'], masdar: 'سَيَلَان', trans: false,
           en: { past: 'flowed', pres3: 'flows', ing: 'flowing' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B3%D9%8E%D8%A7%D9%84%D9%8E.html' },
      IV: { meanings: ['to make flow'], trans: true,
            en: { past: 'made flow', pp: 'made to flow', pres3: 'makes flow', ing: 'making flow' } },
    },
  },
  {
    root: ['ض', 'ي', 'ع'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to be lost / wasted'], masdar: 'ضَيَاع', trans: false,
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B6%D9%8E%D8%A7%D8%B9%D9%8E.html' },
      II: { meanings: ['to waste / to squander'], trans: true,
            en: { past: 'wasted', pp: 'wasted', pres3: 'wastes', ing: 'wasting' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B6%D9%8E%D9%8A%D9%8E%D9%91%D8%B9%D9%8E.html' },
      IV: { meanings: ['to lose'], trans: true,
            en: { past: 'lost', pp: 'lost', pres3: 'loses', ing: 'losing' },
            reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%A3%D9%8E%D8%B6%D9%8E%D8%A7%D8%B9%D9%8E.html' },
    },
  },
  {
    root: ['ط', 'ي', 'ر'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to fly'], masdar: 'طَيَرَان', trans: false,
           en: { past: 'flew', pres3: 'flies', ing: 'flying' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%B7%D9%8E%D8%A7%D8%B1%D9%8E.html' },
      II: { meanings: ['to make fly'], trans: true,
            en: { past: 'made fly', pp: 'made to fly', pres3: 'makes fly', ing: 'making fly' } },
      IV: { meanings: ['to blow away'], trans: true,
            en: { past: 'blew away', pp: 'blown away', pres3: 'blows away', ing: 'blowing away' } },
      V: { meanings: ['to take as a bad omen'], trans: true,
           en: { past: 'took as a bad omen', pp: 'taken as a bad omen', pres3: 'takes as a bad omen', ing: 'taking as a bad omen' } },
    },
  },
  {
    root: ['غ', 'ي', 'ب'], type: 'ajwaf_ya',
    forms: {
      I: { bab: 'ai', meanings: ['to be absent'], masdar: 'غِيَاب', trans: false,
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%BA%D9%8E%D8%A7%D8%A8%D9%8E.html' },
      II: { meanings: ['to conceal / to make absent'], trans: true,
            en: { past: 'concealed', pp: 'concealed', pres3: 'conceals', ing: 'concealing' } },
      V: { meanings: ['to stay away'], trans: false,
           en: { past: 'stayed away', pres3: 'stays away', ing: 'staying away' },
           reverso: 'https://conjugator.reverso.net/conjugation-arabic-verb-%D8%AA%D9%8E%D8%BA%D9%8E%D9%8A%D9%8E%D9%91%D8%A8%D9%8E.html' },
    },
  },
];
