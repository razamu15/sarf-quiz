# Writes index.html for the fifth user-testing review. Run: python3 build.py
import html, re
o = []
w = o.append
def esc(s): return html.escape(s, True)
def ar(s): return f'<span class="ar" lang="ar">{s}</span>'
def arabic(t): return re.sub('([؀-ۿ][؀-ۿً-ْ ]*[؀-ۿً-ْ]|[؀-ۿ])', lambda m: ar(m.group(1)), t)

UP = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M6 15l6-6 6 6"/></svg>'
GRIDI = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.5"/></svg>'
BULB = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.8.8 1 1.5 1 2.5h6c0-1 .2-1.7 1-2.5A6 6 0 0 0 12 3z"/></svg>'
FLAG = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 21V4M5 4h11l-2 4 2 4H5"/></svg>'
INFO = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/></svg>'
CHEV = '<svg class="m-svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M9 6l6 6-6 6"/></svg>'

def shot(f, cap): return f'<figure class="shot"><figcaption>{cap}</figcaption><a href="shots/{f}.png" target="_blank"><img src="shots/{f}.png" alt="{esc(re.sub("<[^>]+>","",cap))}" loading="lazy"></a></figure>'
def shots(*s): return '<div class="shots">' + ''.join(shot(*x) for x in s) + '</div>'
def opt(oid, title, mock, pros, cons, what='', rec=False, wide=False, drops=''):
    li = ''.join(f'<li class="pro">{p}</li>' for p in pros) + ''.join(f'<li class="con">{c}</li>' for c in cons)
    return (f'<div class="opt{" is-rec" if rec else ""}{" wide" if wide else ""}"><header><span class="oid">{oid}</span><h4>{title}</h4>'
            + ('<span class="rec">recommended</span>' if rec else '') + '</header>'
            + (f'<p class="what">{what}</p>' if what else '') + mock + f'<ul>{li}</ul>'
            + (f'<p class="what"><b>Drops:</b> {drops}</p>' if drops else '') + '</div>')
def opts(*x): return '<div class="opts">' + ''.join(x) + '</div>'
def pair(*cells): return '<div class="pair">' + ''.join(f'<div><span class="cap">{c}</span>{m}</div>' for c, m in cells) + '</div>'
def night(m): return f'<div data-theme="midad-night" style="display:contents">{m}</div>'

def ask(key, q, choices, ph='Anything to add'):
    """Radio form; the first choice is the recommended one and starts checked."""
    r = ''.join(f'<label><input type="radio" name="{key}" value="{esc(v)}"{" checked" if i == 0 else ""}><span>{l}{" <span class=rec>recommended</span>" if i == 0 else ""}</span></label>' for i, (v, l) in enumerate(choices))
    qj = esc(q.replace("'", "’"))
    js = (f"event.preventDefault();const f=event.currentTarget,d=new FormData(f),c=d.get('{key}'),n=(d.get('note')||'').trim();"
          f"if(!window.lavish){{f.querySelector('.state').textContent='Open this page with lavish to queue answers';return}}"
          f"window.lavish.queuePrompt('{qj} → '+c+(n?'. Note: '+n:''),{{tag:'choice',text:'{qj}: '+c,element:f,queueKey:'{key}',data:{{question:'{key}',answer:c,note:n}}}});f.querySelector('.state').textContent='Queued: '+c;")
    return f'<form class="ask" data-lavish-question="{key}" onsubmit="{js}"><h4>{q}</h4>{r}<textarea name="note" aria-label="Note" placeholder="{ph}"></textarea><button type="submit">Queue this answer</button><span class="state" role="status"></span></form>'

# ---------- mock-up parts ----------
def phone(inner, cls='', stat=True): return f'<div class="ph {cls}">' + ('<div class="stat">9:41</div>' if stat else '') + f'<div class="scr">{inner}</div></div>'
def crop(inner, extra=''): return f'<div class="ph crop" style="{extra}">{inner}</div>'
def actions(primary='Continue', dis=False): return f'<div class="m-actions"><span class="m-btn{" dis" if dis else ""}">Quit</span><span class="m-primary{" dis" if dis else ""}">{primary}</span></div>'
def head(miss=True, extra='', dis=False):
    v = '<div><div class="m-verdict miss">✕ Not quite</div><div class="m-count">1 mistake</div></div>' if miss else '<div><div class="m-verdict right">✓ Correct</div></div>'
    return f'<div class="m-head">{v}<span style="display:flex;gap:6px">{extra}<span class="m-btn{" dis" if dis else ""}">{GRIDI}Full table</span></span></div>'
def sheet(inner, top=''): return f'<div class="m-sheet">{top}{inner}</div>'
CONTEXT_MISS = '<div style="padding:10px 14px 18px" class="m-dim"><div class="m-row"><div class="l">Form</div><div class="m-chips"><span class="m-chip wrong">II ' + ar('فَعَّلَ') + ' ✕</span><span class="m-chip missed">I ' + ar('مُجَرَّد') + ' <em>· missed</em></span></div></div></div>'
CONTEXT_RIGHT = '<div style="padding:10px 14px 18px" class="m-dim"><div class="m-row"><div class="l">Form</div><div class="m-chips"><span class="m-chip right">X ' + ar('اِسْتَفْعَلَ') + ' ✓</span></div></div></div>'
def ctx(miss): return CONTEXT_MISS if miss else CONTEXT_RIGHT

# The paradigm of تَصْخَبَانِ, marfūʿ, as the app showed it. Rows: 3rd m, 3rd f, 2nd m, 2nd f, 1st.
SAKHABA = [('هُوَ', 'يَصْخَبُ', 'هُمَا', 'يَصْخَبَانِ', 'هُمْ', 'يَصْخَبُونَ', '3m'),
           ('هِيَ', 'تَصْخَبُ', 'هُمَا', 'تَصْخَبَانِ', 'هُنَّ', 'يَصْخَبْنَ', '3f'),
           ('أَنْتَ', 'تَصْخَبُ', 'أَنْتُمَا', 'تَصْخَبَانِ', 'أَنْتُمْ', 'تَصْخَبُونَ', '2m'),
           ('أَنْتِ', 'تَصْخَبِينَ', 'أَنْتُمَا', 'تَصْخَبَانِ', 'أَنْتُنَّ', 'تَصْخَبْنَ', '2f')]
def grid(marks):
    """marks: {(row, col): (class, label)} with col 0 = one, 1 = two, 2 = three+."""
    c = '<div class="h"></div><div class="h">one</div><div class="h">two</div><div class="h">3+</div>'
    for ri, r in enumerate(SAKHABA):
        c += f'<div class="h">{r[6]}</div>'
        for ci in range(3):
            cls, mk = marks.get((ri, ci), ('', ''))
            c += f'<div class="{cls}"><span class="p">{r[ci*2]}</span><span class="w">{r[ci*2+1]}</span>' + (f'<span class="mk">{mk}</span>' if mk else '') + '</div>'
    c += '<div class="h">1</div><div><span class="p">أَنَا</span><span class="w">أَصْخَبُ</span></div><div style="grid-column:span 2"><span class="p">نَحْنُ</span><span class="w">نَصْخَبُ</span></div>'
    return f'<div class="m-grid">{c}</div>'
MARKS = {(1, 1): ('c-pick', '✓ you picked'), (2, 1): ('c-miss', '✓ also right'), (3, 1): ('c-miss', '✓ also right'), (0, 0): ('c-wrong', '✕ you picked')}
TODAY_MARKS = {(1, 1): ('c-hi', ''), (2, 1): ('c-hi', ''), (3, 1): ('c-hi', '')}
TABLE_HEAD = '<div style="font:12px/16px var(--font-sans);color:var(--ink-muted)">' + ar('صَخِبَ يَصْخَبُ') + ' · Form I · muḍāriʿ · marfūʿ</div>'

# ======================================================================
w('''<!doctype html>
<html lang="en" data-theme="midad" data-lavish-annotate="on"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>User testing, round 5: designs to pick</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Scheherazade+New:wght@400;500&family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,600;1,6..72,400&display=swap">
<link rel="stylesheet" href="page.css"></head><body>
<h1>User testing, round 5: designs to pick</h1>
<p class="lede">Your notes from testing on the phone. Each section has your words, today’s screen from the simulator (Debug build of <code>main</code>, iPhone 17 Pro), the options drawn in Midād, and my pick. Queue an answer under each; a question you leave untouched keeps my pick. Nothing here is built.</p>
<div class="tablewrap"><table class="sum"><tr><th>Item</th><th>My pick</th></tr>
<tr><td><a href="#s1">1 · Walkthrough copy</a></td><td>Edit any string in place and queue it</td></tr>
<tr><td><a href="#s2">2 · The pull-up on the answer sheet</a></td><td>A labelled grab bar that is part of the sheet, on every answer</td></tr>
<tr><td><a href="#s3">3 · Practice’s “This setup asks”</a></td><td>A tray on the floating Start row that names what is asked</td></tr>
<tr><td><a href="#s4">4 · Explain + Full table, several right pronouns</a></td><td>No strip: the table marks the cells, with one line on top</td></tr>
<tr><td><a href="#s5">5 · Dimming behind the Explain card</a></td><td>A scrim token: Paper 25 %, Night 55 % black</td></tr>
<tr><td><a href="#s6">6 · Report an error</a></td><td>A flag in the sheet’s head, a row in More; Google Forms behind it</td></tr>
<tr><td><a href="#s7">7 · Results, and quitting midway</a></td><td>Mistakes first, as cards you can reopen</td></tr></table></div>

<h2 id="fixing"><span class="num">✓</span>Being fixed now, no choice needed</h2>
<ul><li>No scroll bar in the answer sheet’s tips.</li>
<li>A lightbulb beside every tip heading.</li>
<li>The chevron that lags behind the sheet as it animates.</li>
<li>Quit, then the summary: the <i>Quit this quiz?</i> alert stays; then Results for the answered questions with a line such as <i>You stopped after 3 of 5</i>; nothing answered, it just leaves (as today).</li>
<li>Tips switching to <span class="ar">فعل</span> for plain-verb tips.</li></ul>
<div class="note"><b>Waiting on you.</b> Two of your photos are in your Photos app, which I couldn’t open: <i>the pronoun with one right and one wrong</i>, and <i>Voice has no tip</i>. Drop them into <code>.lavish/user-testing-5/yours/</code> and I’ll add them here. (Item 4 uses a pronoun row with one right and one wrong pick I made on the simulator, so it doesn’t wait on them.)</div>
''')

# ======================================================================
# 1 · Walkthrough copy
w('''<h2 id="s1"><span class="num">1</span>Walkthrough copy</h2>
<blockquote class="said">Show me each of the guided walkthrough screens and allow me to edit the copy.</blockquote>
<p>Every callout of the first quiz (<i>Break down the word</i> and <i>Write the word</i>; the other two quiz types have none), and the welcome screen. Change a field and press <b>Queue edit</b>; an unchanged field queues nothing. Labels are where the string lives in <code>QuizGuideWording.swift</code>, <code>WelcomeWording.swift</code> or <code>AppWording.swift</code>.</p>''')

def ce(key, text, where=''):
    return (f'<div class="ce"><label>{esc(key)}</label>' + (f'<span class="where">{where}</span>' if where else '')
            + f'<textarea data-key="{esc(key)}" data-orig="{esc(text)}" rows="2">{esc(text)}</textarea>'
            + '<button type="button" onclick="qe(this)">Queue edit</button><span class="state" role="status"></span></div>')
def copyrow(shotf, cap, fields):
    s = shot(shotf, cap) if shotf else '<figure class="shot"><figcaption><b>No screenshot</b></figcaption><p class="small muted">See the note in the field.</p></figure>'
    return f'<div class="copyrow">{s}<div class="copyfields">{"".join(ce(*f) for f in fields)}</div></div>'

I = 'QuizGuideWording.plan(.identify)'
P = 'QuizGuideWording.plan(.produce)'
w('<h3>Break down the word (identify)</h3>')
w(copyrow('g-identify-1', '<b>Step 1</b> · on the first row', [(f'{I} step 1 · title', 'Answer every row'), (f'{I} step 1 · line', 'Each row is one fact about the word. Some take more than one answer.')]))
w(copyrow('g-identify-2', '<b>Step 2</b> · on Check', [(f'{I} step 2 · title', 'Then tap Check'), (f'{I} step 2 · line', 'You can change your picks until you do.')]))
w(copyrow('g-identify-3-right', '<b>Step 3, right answer</b> · on the card', [(f'{I} step 3 · right · title', 'The card sums it up'), (f'{I} step 3 · right · line', 'Tap Full table to see the word in its chart.')]))
w(copyrow('g-identify-3-explain', '<b>Step 3, a miss</b> · on the first Explain', [(f'{I} step 3 · missedWithWhyButtons · title', 'Tap Explain to see the mistake'), (f'{I} step 3 · missedWithWhyButtons · line', 'It puts what you picked beside what it is.')]))
w(copyrow(None, '', [(f'{I} step 3 · missed · title', 'The card counts your mistakes', 'Shows only when the Explain buttons setting is off, so not shot.'), (f'{I} step 3 · missed · line', 'Each missed row has a tip inside.')]))
w(copyrow('g-identify-4-right', '<b>Step 4, right answer</b>', [(f'{I} step 4 · right · title', 'Swipe the card up'), (f'{I} step 4 · right · line', "It shows the word's root and its facts.")]))
w(copyrow('g-identify-4-missed', '<b>Step 4, a miss</b>', [(f'{I} step 4 · missed · title', 'Swipe the card up'), (f'{I} step 4 · missed · line', "It shows the word's root, its facts and a tip for what you missed.")]))
w('<h3>Write the word (produce)</h3>')
w(copyrow('g-produce-1', '<b>Step 1</b> · on the prompt card', [(f'{P} step 1 · title', 'These facts describe one word'), (f'{P} step 1 · line', 'Your answer must match all of them.')]))
w(copyrow('g-produce-2', '<b>Step 2</b> · on the field', [(f'{P} step 2 · title', 'Type it with every ḥaraka'), (f'{P} step 2 · line', 'Then tap Check.')]))
w(copyrow('g-produce-3-missed', '<b>Step 3, a miss</b>', [(f'{P} step 3 · missed · title', 'See where it went wrong'), (f'{P} step 3 · missed · line', 'The card marks the letters that differ.')]))
w(copyrow(None, '', [(f'{P} step 3 · right · title', 'The card sums it up', 'Same words as identify’s step 3 on a right answer (shot above); written twice in the code, so it can differ.'), (f'{P} step 3 · right · line', 'Tap Full table to see the word in its chart.'),
                     (f'{P} step 4 · right/missed · title', 'Swipe the card up', 'Step 4 is word for word identify’s step 4 (both shot above).'), (f'{P} step 4 · right · line', "It shows the word's root and its facts."), (f'{P} step 4 · missed · line', "It shows the word's root, its facts and a tip for what you missed.")]))
w(copyrow(None, '', [('QuizGuideWording.next', 'Next', 'The callout’s buttons and count, on every step.'), ('QuizGuideWording.done', 'Done'), ('QuizGuideWording.skip', 'Skip'), ('QuizGuideWording.stepCount', '1 of 4', 'Write the pattern with N and M if you change it: “N of M”.')]))
w('<h3>Welcome</h3>')
w(copyrow('welcome-1', '<b>Welcome</b> · first launch', [('AppWording.tagline', 'The easiest way to learn ṣarf', 'Also Home’s line under the logo.'), ('WelcomeWording.readAVerb', 'Read an Arabic verb'), ('WelcomeWording.breakItDown', 'Break it down'), ('WelcomeWording.breakItDownLine', 'Pick its tense, iʿrāb and pronoun.')]))
w(copyrow('welcome-2', '<b>Welcome</b> · scrolled', [('WelcomeWording.learnFromEveryMistake', 'Learn from every mistake'), ('WelcomeWording.learnFromEveryMistakeLine', 'Compare side by side to see what’s wrong.'), ('WelcomeWording.start', 'Start')]))
w(copyrow('more-about', '<b>More</b> · the row that reopens it', [('WelcomeWording.howItWorksRow', 'How it works'), ('WelcomeWording.howItWorksSubtitle', 'What a drill asks, in three steps')]))
w('<p class="small muted">The tip in the welcome’s step 3 (<i>The nūn at the end means marfūʿ…</i>) is the Iʿrāb tip from the tips file; edit it in the tip editor (<code>preview_start tip-editor</code>), so it changes in the quiz too.</p>')

# ======================================================================
# 2 · The pull-up
w('''<h2 id="s2"><span class="num">2</span>The pull-up on the answer sheet</h2>
<blockquote class="said">I still don’t like the See why button for pulling the card up… and it only shows on a mistake. It should be on every answer, consistent.</blockquote>
<p>Today: a gold <i>See why</i> tab on a miss, only the grey handle on a right answer. Already offered and declined (D-96), so not here again: a gold button inside the sheet; the handle alone; <i>Swipe up to see why</i>; red on each missed row. The chevron that trails the sheet is being fixed either way.</p>''')
w(shots(('sheet-short-miss', '<b>Today, a miss</b> · the tab'), ('sheet-short-right', '<b>Today, right</b> · the handle only'), ('sheet-tall-miss', '<b>Opened</b> · a miss'), ('sheet-tall-right', '<b>Opened</b> · right')))
def s2(top_miss, top_right, inner_miss=None, inner_right=None, extra_miss='', extra_right='', foot_miss='', foot_right=''):
    m = crop(ctx(True) + sheet(head(True, extra_miss) + (inner_miss or '') + actions() + foot_miss, top_miss))
    r = crop(ctx(False) + sheet(head(False, extra_right) + (inner_right or '') + actions() + foot_right, top_right))
    return pair(('A miss', m), ('Right', r))
GB = lambda t: f'<div class="m-grabbar"><div class="m-grab"></div><span style="display:flex;gap:3px;align-items:center">{UP}{t}</span></div>'
PEEK = '<div class="m-peek"><div style="display:flex;justify-content:space-between;align-items:center"><span class="m-tiles"><span>ش</span><span>ج</span><span>ع</span></span><span class="ar" style="font-size:24px">تَشْجُعْنَ</span></div></div>'
PEEK_R = '<div class="m-peek"><div style="display:flex;justify-content:space-between;align-items:center"><span class="m-tiles"><span>ص</span><span>غ</span><span>ر</span></span><span class="ar" style="font-size:24px">يَسْتَصْغِرَانِ</span></div></div>'
w(opts(
 opt('A', 'A labelled grab bar, part of the sheet', s2(GB('See why'), GB('See the word')),
     ['It is the sheet’s own top edge, so it moves with the sheet and cannot lag.', 'Reads as “pull this”, on both verdicts, with the label saying what you get.'],
     ['A tinted band takes about 26pt of height on every answer.', 'Less eye-catching than today’s gold tab on a miss.'], rec=True, wide=True),
 opt('B', 'A row at the sheet’s foot', s2('<div class="m-grab"></div>', '<div class="m-grab"></div>', foot_miss=f'<div class="m-footrow">{UP} Root, facts and the tip</div>', foot_right=f'<div class="m-footrow">{UP} Root and facts</div>'),
     ['Says exactly what is inside.', 'Out of the way of the verdict and Full table.'],
     ['Below Quit and Continue, near the home bar: easy to miss and to mis-tap.', 'A row that opens upward is an odd gesture.'], wide=True),
 opt('C', 'A peek of what is inside', s2('<div class="m-grab"></div>', '<div class="m-grab"></div>', inner_miss=PEEK, inner_right=PEEK_R),
     ['Shows, rather than says, that there is more: the root tiles and the word, fading.', 'No label to word for each verdict.'],
     ['A taller short sheet covers more of the rows.', 'Content cut in half can look like a layout bug.'], wide=True),
 opt('D', 'Today’s tab, on every answer, label by verdict', s2('<span class="m-tab">' + UP + 'See why</span><div class="m-grab" style="visibility:hidden"></div>', '<span class="m-tab">' + UP + 'See the word</span><div class="m-grab" style="visibility:hidden"></div>'),
     ['Smallest change from what is built; consistent on every answer.'],
     ['It is the button you said you don’t like.', 'Sits off the sheet’s edge, so it can still look detached as it animates.'], wide=True),
 opt('E', 'An icon button beside Full table', s2('<div class="m-grab"></div>', '<div class="m-grab"></div>', extra_miss=f'<span class="m-btn sq" aria-label="Open the card">{UP}</span>', extra_right=f'<span class="m-btn sq" aria-label="Open the card">{UP}</span>'),
     ['Same button family as Full table; no new kind of control.', 'Identical on every answer.'],
     ['An unlabelled chevron says little; VoiceOver needs a label.', 'Crowds the head, which may also get a report flag (item 6).'], wide=True),
))
w(ask('pullup', '2a · How should the sheet show it opens?', [('A: a labelled grab bar, part of the sheet', '<b>A</b> · a labelled grab bar, part of the sheet'), ('B: a row at the sheet’s foot', '<b>B</b> · a row at the foot'), ('C: a peek of what is inside', '<b>C</b> · a peek'), ('D: today’s tab on every answer', '<b>D</b> · today’s tab, on every answer'), ('E: an icon button beside Full table', '<b>E</b> · an icon beside Full table')]))
w(ask('pullup-right', '2b · Its words on a right answer (a miss keeps “See why”)', [('See the word', '<b>See the word</b> · pairs with See why'), ('Root and facts', '<b>Root and facts</b> · says what is inside'), ('About this word', '<b>About this word</b>'), ('Details', '<b>Details</b> · shortest, vaguest')]))

# ======================================================================
# 3 · Practice ?
w('''<h2 id="s3"><span class="num">3</span>Practice: what a setup asks</h2>
<blockquote class="said">The button should be at the bottom. Explore designs for this.</blockquote>
<p>Today the <b>?</b> sits beside the title and opens <i>This setup asks</i> (D-102, behind the <i>Show what a setup asks</i> setting). The bottom already holds the floating row (length and Start), which floats over the cards and sits on the tab bar, so whatever goes there adds to what covers the cards.</p>''')
w(shots(('practice', '<b>Today</b> · the ? beside the title'), ('practice-asks', '<b>Today</b> · the pop-up'), ('practice-open', '<b>Today</b> · the Start row floats over a card')))
CARD = '<div class="m-pcard"><h6>Which charts <span>⌄</span></h6><div class="m-chips"><span class="m-pill">muḍāriʿ</span><span class="m-pill">maʿrūf</span><span class="m-pill">marfūʿ</span></div></div>'
TAB = '<div class="m-tabbar"><span>Home</span><b>Practice</b><span>Tables</span><span>More</span></div>'
FLOAT = '<div class="m-float"><span class="m-len"><span class="on">5</span><span>15</span><span>∞</span></span><span class="m-start">Start</span></div>'
def pr(bottom, above=''):
    return crop('<div class="scr" style="padding:12px 14px 10px">' + '<div class="m-title" style="font-size:19px">Practice</div>' + CARD + above + bottom + '</div>' + TAB)
w(opts(
 opt('A', 'A line above Start', pr(f'<div class="m-caption">Asks Form · Pronoun {INFO}</div>' + FLOAT),
     ['Names what is asked without a tap; the ⓘ opens the full pop-up.', 'Smallest thing on the floating row.'],
     ['Plain text floating over the cards can be hard to read over busy content.']),
 opt('B', 'A ? button beside Start', pr('<div class="m-float"><span class="m-len"><span class="on">5</span><span>15</span><span>∞</span></span><span class="m-btn sq" style="height:42px;width:42px;border-radius:99px">?</span><span class="m-start">Start</span></div>'),
     ['Exactly today’s button, moved; the pop-up is unchanged.'],
     ['Three controls in one row, Start gets narrower.', 'A ? says nothing until tapped.']),
 opt('C', 'A tray on the Start row', pr(f'<div class="m-tray"><div class="top"><span>Asks <b>Form · Pronoun</b></span>{INFO}</div>{FLOAT}</div>'),
     ['What you are about to start, said right above Start; tap the tray for the pop-up.', 'One raised object, so it reads as part of Start, not a stray line.'],
     ['The floating stack grows by about 28pt.', 'The line must stay short: it lists only what is asked.'], rec=True),
 opt('D', 'A link under the last card', pr(FLOAT, f'<div class="m-link"><span>What this setup asks</span>{CHEV}</div>'),
     ['Nothing added to the floating row.'],
     ['Below the fold once a card is open; you scroll to find it.', 'Sits under the floating row at the end of the scroll.']),
))
w('<p class="small muted">In every option the ? leaves the title. The setting <i>Show what a setup asks</i> would hide whichever is picked.</p>')
w(ask('setup-asks', '3 · Where does “This setup asks” go?', [('C: a tray on the Start row', '<b>C</b> · a tray on the Start row'), ('A: a line above Start', '<b>A</b> · a line above Start'), ('B: a ? button beside Start', '<b>B</b> · a ? beside Start'), ('D: a link under the last card', '<b>D</b> · a link under the last card')]))

# ======================================================================
# 4 · Explain + Full table
w('''<h2 id="s4"><span class="num">4</span>Explain card + Full table, when several pronouns are right</h2>
<blockquote class="said">The pronoun modal gets compressed above it. This is fine, but explore other avenues: maybe make the compressed one more readable, it feels squished; or inject something into the full table card when triggered from the explain modal.</blockquote>
<p>Shot on the simulator: ''' + ar('تَصْخَبَانِ') + ''' is ''' + ar('هُمَا') + ''' (f) and ''' + ar('أَنْتُمَا') + ''' (m and f). I picked ''' + ar('هُمَا') + ''' (f), which is right, and ''' + ar('هُوَ') + ''', which is wrong. Today (D-113) the card shrinks to a strip over the table.</p>''')
w(shots(('multi-rows', '<b>The row</b> after Check'), ('explain-multi', '<b>Explain</b> on Pronoun'), ('explain-table-multi', '<b>See the full table</b> · the strip on top'), ('explain-table-one', '<b>One right answer</b> · the strip on one line')))
w('<div class="note bug"><b>Noticed while shooting.</b> In the Explain card above, <i>You picked</i> lists ' + ar('هُمَا') + ' (f), a right pick, beside ' + ar('هُوَ') + ', and shows only ' + ar('يَصْخَبُ') + '. The strip doesn’t say which of the three right ones you picked, and the table outlines the three right cells but not your wrong one (' + ar('يَصْخَبُ') + '). Option B below covers the last two.</div>')
def s4(top, body=''):
    return phone(top + body, '', stat=True)
STRIP2 = ('<div class="m-strip" style="font-size:12px;line-height:18px"><div style="display:flex;justify-content:space-between"><b>Pronoun</b><span style="color:var(--ink-muted)">1 wrong</span></div>'
          '<div>You picked: <span style="color:var(--correct)">✓</span> they two (f) ' + ar('هُمَا') + ' · <span>✕</span> <s>he</s> ' + ar('هُوَ') + '</div>'
          '<div>Also right: you two (m, f) ' + ar('أَنْتُمَا') + '</div></div>')
HEADLINE = ('<div style="font:12.5px/18px var(--font-sans)"><b>It is</b> ' + ar('هُمَا') + ' (f) or ' + ar('أَنْتُمَا') + ' (m, f). <span style="color:var(--ink-muted)">You picked ' + ar('هُمَا') + ' ✓ and ' + ar('هُوَ') + ' ✕.</span></div>')
BACK = '<span class="m-primary" style="flex:none">Back to the mistake</span>'
w(opts(
 opt('A', 'A roomier strip', s4(STRIP2, '<div class="m-sheet" style="border-radius:16px;gap:8px;padding:10px">' + TABLE_HEAD + grid(TODAY_MARKS) + BACK + '</div>'),
     ['Smallest change; the card’s facts stay above the table.', 'Groups your picks apart from the ones you missed, so the strip reads as a sentence.'],
     ['About 30pt more off the table; on a shorter phone it falls back to one at a time sooner.', 'Still two layers to read.']),
 opt('B', 'No strip: the table marks the cells', s4('<div class="m-sheet" style="border-radius:16px;gap:8px;padding:10px;margin-top:4px">' + HEADLINE + TABLE_HEAD + grid(MARKS) + BACK + '</div>'),
     ['The table does the explaining: your right pick filled, the ones you missed hatched, your wrong pick ✕.', 'Nothing squished; one line on top says the answer.', 'The same marks work from Results’ <i>See the table</i>.'],
     ['The table learns three cell states it doesn’t have.', 'Drops D-113’s stacked layout; the card is one tap back.'], rec=True),
 opt('C', 'Card and table as two tabs', s4('<div class="m-sheet" style="border-radius:16px;gap:8px;padding:10px;margin-top:4px"><div class="m-seg"><span>Mistake</span><span class="on">Full table</span></div>' + TABLE_HEAD + grid(TODAY_MARKS) + BACK + '</div>'),
     ['Each gets the full height; one control to switch.'],
     ['Never both at once, which D-113 chose to have.', 'A segmented switch inside a pop-up is one more thing to learn.']),
 opt('D', 'Table first, the card as a drawer', s4('<div class="m-sheet" style="border-radius:16px;gap:8px;padding:10px;margin-top:4px">' + TABLE_HEAD + grid(MARKS) + '</div>', '<div class="m-sheet" style="margin:0 -14px -14px;padding:8px 14px 12px"><div class="m-grab"></div><div style="display:flex;justify-content:space-between;font:600 13px/18px var(--font-sans)"><span>Pronoun · 1 wrong</span><span style="color:var(--select-line)">' + UP + '</span></div></div>'),
     ['The table is the main thing, the card’s answer one pull away.'],
     ['A sheet inside a pop-up over a sheet: three layers.', 'Back to the mistake moves into the drawer.']),
))
w(ask('table-from-card', '4 · The Full table opened from an Explain card', [('B: no strip, the table marks the cells', '<b>B</b> · no strip; the table marks the cells, one line on top'), ('A: a roomier strip', '<b>A</b> · a roomier strip'), ('C: card and table as two tabs', '<b>C</b> · two tabs'), ('D: table first, card as a drawer', '<b>D</b> · table first, card as a drawer')]))

# ======================================================================
# 5 · Dimming
w('''<h2 id="s5"><span class="num">5</span>Dimming behind the Explain card</h2>
<blockquote class="said">The background is not clickable, which is correct, but in dark mode it doesn’t look it: the buttons pop out so much the bottom card seems clickable. Maybe in light mode as well, show me options.</blockquote>
<p>Today the dim is <code>Color.black.opacity(0.14)</code> in <code>WhyCard.swift</code>, in both themes (the code already has a FUTURE FIX for a scrim token). In Night the gold Continue barely changes. Each option below is drawn in Paper and Night with the values named; the mock-ups composite like the app does, so the contrast is real.</p>''')
w(shots(('explain-paper', '<b>Paper</b> · today'), ('explain-night', '<b>Night</b> · today, Continue still bright'), ('explain-night-tall', '<b>Night</b> · a long word: the card covers the sheet')))
def scene(scrim, blur=0, dis=False):
    card = ('<div class="m-card"><h5>Form</h5><div class="m-boxes"><div class="m-box"><span>You picked</span><b>I ' + ar('مُجَرَّد') + '</b><span style="font-weight:400">not a form we list</span></div>'
            '<div class="m-box r"><span>It is</span><b>X ' + ar('اِسْتَفْعَلَ') + '</b><span class="w">تَسْتَكْنِهَانِ</span></div></div><span class="m-primary">Got it</span></div>')
    sh = sheet(head(True, dis=dis) + actions(dis=dis), '<span class="m-tab" style="' + ('opacity:.5' if dis else '') + '">' + UP + 'See why</span>')
    st = f'background:rgba(0,0,0,{scrim});' + (f'backdrop-filter:blur({blur}px);-webkit-backdrop-filter:blur({blur}px);' if blur else '')
    return f'<div class="scene">{sh}<div class="scrim" style="{st}"></div>{card}</div>'
def s5(p, n, pb=0, nb=0, dis=False):
    return pair((f'Paper · {int(p*100)} %' + (f' + blur {pb}' if pb else ''), scene(p, pb, dis)), (f'Night · {int(n*100)} %' + (f' + blur {nb}' if nb else ''), night(scene(n, nb, dis))))
w(opts(
 opt('Today', 'One dim for both: 14 % black', s5(.14, .14), [], ['In Night the dim is nearly invisible.'], wide=True),
 opt('A', 'A scrim token, stronger, set per theme', s5(.25, .55),
     ['One new token (<code>Midad.scrim</code>), Paper 0.25 and Night 0.55; the Full table peek takes it too, closing its FUTURE FIX.', 'The sheet still shows through, so you know where you are.'],
     ['Paper gets a little heavier than today.'], rec=True, wide=True),
 opt('B', 'Scrim and blur', s5(.18, .45, 4, 4),
     ['Blur makes the background plainly “behind glass”.', 'Works with a lighter tint.'],
     ['Blurred Arabic behind the card looks smudged.', 'A material costs more to draw on older phones.'], wide=True),
 opt('C', 'Scrim, and the buttons under it drawn disabled', s5(.20, .40, dis=True),
     ['The buttons themselves say “not now”: Continue turns grey while the card is open.', 'Clearest of the four.'],
     ['The sheet has to know the card is open: more state to keep right.', 'Buttons changing colour under a card can read as a glitch.'], wide=True),
 opt('D', 'Night only stronger', s5(.14, .55),
     ['Paper is untouched; you only flagged Night for sure.'],
     ['Two values to keep in mind for one job.', 'Paper’s gold Continue still pops a little.'], wide=True),
))
w(ask('scrim', '5 · How should the background dim?', [('A: scrim token, Paper 0.25, Night 0.55', '<b>A</b> · a scrim token: Paper 25 %, Night 55 %'), ('B: scrim and blur', '<b>B</b> · scrim and blur'), ('C: scrim and the buttons drawn disabled', '<b>C</b> · scrim, buttons drawn disabled'), ('D: Night only stronger', '<b>D</b> · Night only')], 'Other values? e.g. “A, but Paper 0.20”'))

# ======================================================================
# 6 · Report an error
w('''<h2 id="s6"><span class="num">6</span>Report an error</h2>
<blockquote class="said">We need a report error button, both inside a quiz and somewhere in the app.</blockquote>
<p>Decided: an in-app form that posts to a web service (none exists yet). Four things to pick: where it sits in a quiz, where in the app, the form, and the service.</p>''')
w(shots(('sheet-short-miss', '<b>The sheet’s head</b> today'), ('explain-pronoun-one', '<b>The Explain card</b> today'), ('more-about', '<b>More</b> · About today')))
w('<h3>6a · In a quiz</h3>')
QBAR = lambda extra='': f'<div class="m-bar"><span class="x">✕</span><i class="on"></i><i class="on"></i><i></i><i></i><i></i><span>3 of 5</span>{extra}</div>'
PROMPT = '<div class="m-prompt"><div class="w">تُسَمِّجِينَ</div><div class="g">“to make ugly or loath-some”</div></div>'
def quiz6(top_extra='', sheet_extra='', menu='', card=''):
    body = QBAR(top_extra) + PROMPT + '<div class="m-row"><div class="l">Pronoun <span class="m-explain">' + BULB + 'Explain</span></div><div class="m-chips"><span class="m-chip wrong"><s>they two (m)</s> ' + ar('هُمَا') + '</span><span class="m-chip missed">you (f) ' + ar('أَنْتِ') + ' <em>· missed</em></span></div></div>'
    return f'<div class="ph crop" style="position:relative">{menu}<div class="scr" style="padding-bottom:6px">{body}</div>{card}' + sheet(head(True, sheet_extra) + actions(), '<span class="m-tab">' + UP + 'See why</span>') + '</div>'
MENU = '<div class="m-menu"><div>Report a problem ' + FLAG + '</div><div style="color:var(--ink-muted)">How it works</div></div>'
CARD6 = ('<div style="padding:0 12px 10px"><div class="m-card" style="box-shadow:none;border:1px solid var(--line)"><h5>Pronoun</h5><div class="m-boxes"><div class="m-box"><span>You picked</span><b>they two (m)</b><span class="w"><span class="s">يُ</span>سَمِّ<span class="s">جَانِ</span></span></div><div class="m-box r"><span>It is</span><b>you (f)</b><span class="w"><span class="g">تُ</span>سَمِّ<span class="g">جِينَ</span></span></div></div>'
         '<span class="m-primary">Got it</span><div style="text-align:center;font:12px/16px var(--font-sans);color:var(--ink-muted)">Something wrong here? <u>Report it</u></div></div></div>')
w(opts(
 opt('A', 'A flag in the sheet’s head', quiz6(sheet_extra=f'<span class="m-btn sq" aria-label="Report a problem">{FLAG}</span>'),
     ['Right where you see what the app said, the moment you’d disagree.', 'Knows the word, your pick and the answer, so the form fills itself.'],
     ['Only after Check: a typo in the prompt can’t be reported before.', 'One more icon in the head.'], rec=True),
 opt('B', 'A ⋯ menu in the quiz bar', quiz6(top_extra='<span style="font-size:16px;color:var(--ink)">⋯</span>', menu=MENU),
     ['Works before and after Check.', 'Room for more later (How it works, settings).'],
     ['Hidden: few people open a ⋯ menu.', 'Before Check there is no answer to attach.']),
 opt('C', 'A line at the foot of the Explain card', quiz6(card=CARD6),
     ['Quiet, and placed where an explanation might be wrong.'],
     ['Only on a miss with Explain buttons on; a right answer can be wrong too.']),
 opt('D', 'Long-press on the word', quiz6(menu='<div class="m-menu" style="top:96px;left:50%;right:auto;transform:translateX(-50%)"><div>Report this word ' + FLAG + '</div><div style="color:var(--ink-muted)">Copy</div></div>'),
     ['Nothing on screen at all.'],
     ['Nobody finds a long-press without being told.', 'VoiceOver needs a separate action.']),
))
w(ask('report-quiz', '6a · Where in a quiz?', [('A: a flag in the answer sheet’s head', '<b>A</b> · a flag in the sheet’s head'), ('B: a ⋯ menu in the quiz bar', '<b>B</b> · a ⋯ menu in the quiz bar'), ('C: a line at the foot of the Explain card', '<b>C</b> · a line on the Explain card'), ('D: long-press on the word', '<b>D</b> · long-press on the word'), ('A and C', '<b>A and C</b> · both')]))
w('<h3>6b · Elsewhere in the app</h3>')
MORE6 = crop('<div class="scr"><div class="m-sec">About</div><div class="m-list"><div><span>How it works<small>What a drill asks, in three steps</small></span>' + CHEV + '</div><div class="new"><span>Report a problem<small>A wrong answer, word, tip or typo</small></span>' + CHEV + '</div><div><span>Licences<small>Scheherazade New · Newsreader</small></span>' + CHEV + '</div><div><span>Version</span><span style="font-weight:400">0.1 (1)</span></div></div></div>' + TAB.replace('<b>Practice</b><span>Tables</span><span>More</span>', '<span>Practice</span><span>Tables</span><b>More</b>'))
TABLES6 = crop('<div class="scr"><div style="display:flex;justify-content:space-between;align-items:center">' + TABLE_HEAD + f'<span class="m-btn sq">{FLAG}</span></div>' + grid({}) + '</div>')
w(opts(
 opt('A', 'A row in More, under About', MORE6, ['Where people look for “contact” in any app.', 'Opens the same form, with nothing filled in but the version.'], ['Out of sight while studying.'], rec=True),
 opt('B', 'A flag on a Tables chart, too', TABLES6, ['A wrong cell in a chart is found in Tables, not in a quiz.', 'Fills in the verb and the chart.'], ['One more icon on a busy header.'], what='In addition to A.'),
))
w(ask('report-app', '6b · Where else in the app?', [('A and B: More, and a flag on Tables charts', '<b>More and Tables</b>'), ('A only: a row in More', '<b>More only</b>')]))
w('<h3>6c · The form</h3>')
FORM = phone('<div style="display:flex;justify-content:space-between;align-items:center"><span class="m-title" style="font-size:19px">Report a problem</span><span style="font:600 13px var(--font-sans);color:var(--ink-muted)">Cancel</span></div>'
    '<div class="m-field"><b>Sent with your report</b><br>Word ' + ar('تُسَمِّجِينَ') + ' · root ' + ar('س م ج') + ' · Form II<br>You picked: they two (m) ' + ar('هُمَا') + '<br>The app said: you (f) ' + ar('أَنْتِ') + '<br>Break down the word · Pronoun · app 0.1 (1)</div>'
    '<div class="m-sec">What is wrong?</div><div class="m-cat"><span class="on">Wrong answer marked</span><span>Wrong word</span><span>Tip is wrong</span><span>Typo</span><span>Other</span></div>'
    '<div class="m-text">Tell us more (optional)</div><div class="small muted" style="font-size:11px;line-height:15px">Nothing else is sent: no name, no device id.</div><div style="flex:1"></div><span class="m-primary">Send</span>', 'tall')
w(opts(opt('Form', 'Details shown read-only, a category, a note, Send', FORM,
     ['You see exactly what is sent; nothing hidden.', 'Category chips make reports sortable in the sheet.', 'From More, the details box shows only the version.'],
     ['Five categories is a guess; Other catches the rest.'], rec=True, what='From a question every detail is filled in; you only pick a category.')))
w(ask('report-form', '6c · The form', [('As drawn', '<b>As drawn</b>'), ('As drawn, without the category chips', '<b>Without the chips</b> · just the note'), ('As drawn, plus an optional email for a reply', '<b>Plus an optional email</b> · lets you reply; it is then personal data on the privacy label')]))
w('<h3>6d · Which service receives it</h3>')
w('''<div class="tablewrap"><table class="sum"><tr><th></th><th>Google Forms <span class="rec">recommended</span></th><th>Formspree</th><th>Own endpoint (e.g. Cloudflare Worker)</th></tr>
<tr><td><b>How the app sends</b></td><td>A form POST to the form’s <code>formResponse</code> URL, one <code>entry.NNN</code> field per detail (ids read once from the form)</td><td>A JSON POST to <code>formspree.io/f/&lt;id&gt;</code></td><td>A JSON POST to your own URL</td></tr>
<tr><td><b>Where it lands</b></td><td>A Google Sheet, one row per report</td><td>Email, plus Formspree’s dashboard</td><td>Wherever the code writes: a Sheet, email, a database</td></tr>
<tr><td><b>Cost</b></td><td>Free</td><td>Free tier capped (about 50 a month), then paid</td><td>Free tier is ample; your time to write and keep it</td></tr>
<tr><td><b>Spam / abuse</b></td><td>No control beyond Google’s</td><td>Built-in filtering</td><td>Yours: rate limits, a shared secret</td></tr>
<tr><td><b>Risk</b></td><td>Posting to a form isn’t an official API; a renamed field breaks it silently</td><td>A third party holds the reports</td><td>Something to run and secure</td></tr></table></div>
<p><b>Why Google Forms first:</b> free, no server, reports land in a Sheet you can sort and share, and the app knows only one URL and a few field ids, so moving to a Worker later is a change of where it posts, not of the form. A test that posts a dummy report catches a renamed field.</p>
<div class="note"><b>Privacy label.</b> The report carries only what the form shows (the question, your pick, the app’s answer, the app version, your note): no name, no device id, nothing that links it to you. On App Store Connect that is likely <i>User Content → Other User Content</i> (or <i>Customer Support</i>), “not linked to you”, “not used for tracking”. An optional email (6c) would add <i>Contact Info</i>.</div>''')
w(ask('report-service', '6d · Which service?', [('Google Forms, into a Sheet', '<b>Google Forms</b>, into a Sheet'), ('Formspree', '<b>Formspree</b>'), ('Own endpoint (Cloudflare Worker)', '<b>Own endpoint</b> (Cloudflare Worker)')]))

# ======================================================================
# 7 · Results
w('''<h2 id="s7"><span class="num">7</span>The summary screen, and quitting midway</h2>
<blockquote class="said">We gotta rehaul the summary screen. Show me design options. … If they quit midway, we should still show them a summary page.</blockquote>
<p>Today, after a 5-question <i>Break down the word</i> quiz (2 right). Decided in the spec: the score is a fraction with the setup beside it, <b>no ring, no percentage</b> (D-49); one card per miss with only the rows that went wrong; <i>By question</i>; vocabulary; the streak line; <i>Same setup again</i> and <i>Done</i>, no <i>Drill these again</i> (D-50). Each direction below says what it drops. Quit midway: same screen for the answered questions, with <i>You stopped after 3 of 5</i>.</p>''')
w(shots(('results-1', '<b>Today</b> · top'), ('results-2', '<b>Today</b> · scrolled; content runs under the clock'), ('results-3', '<b>Today</b> · the end'), ('quit-alert', '<b>Quit</b> · the alert that stays')))
w('<div class="note bug"><b>Noticed.</b> Results scrolls under the status bar: the text runs into the clock (second and third shots). Worth fixing in any option.</div>')
BTNS = '<div style="flex:1"></div><span class="m-primary">Same setup again</span><span class="m-btn" style="height:40px">Done</span>'
STOP = '<div class="m-stopped">You stopped after 3 of 5</div>'
M1 = ('<div class="m-miss"><div class="top">' + ar('يَضْمَنَانِ') + '<i>“they two (m) are or become responsible”</i></div><div>Form — you said <b>Form II</b>; it is <b>Form I</b>.</div></div>')
M2 = ('<div class="m-miss"><div class="top">' + ar('تُسَمِّجِينَ') + '<i>“you (f) make ugly”</i></div><div>Pronoun — you said <b>they two (m)</b>; it is <b>you (f)</b>.</div></div>')
M3 = ('<div class="m-miss"><div class="top">' + ar('تَصْخَبَانِ') + '<i>“they two (f) shout”</i></div><div>Pronoun — you said <b>he</b>; it is also <b>you two (m, f)</b>.</div></div>')
def meters(rows): return ''.join(f'<div class="m-meter{" ok" if a == b else ""}" style="--v:{a/b*100:.0f}%"><span>{n}</span><i></i><span>{a}/{b}</span></div>' for n, a, b in rows)
def resA(quit):
    s, t = ('1 / 3', 33) if quit else ('2 / 5', 40)
    rows = [('Pronoun', 2, 3), ('Form', 2, 3)] if quit else [('Pronoun', 3, 5), ('Form', 4, 5)]
    misses = (M1 + M2) if quit else (M1 + M2 + M3)
    return phone(('' if not quit else STOP) + f'<div style="display:flex;gap:14px;align-items:center"><div class="m-ring" style="--v:{t}%"><span>{s}</span></div><div><div class="m-title">{"Stopped" if quit else "Done"}</div><div class="m-count">Custom setup · Break down the word</div></div></div>'
                 + '<div class="m-h">By question</div>' + meters(rows) + f'<div class="m-h">{"Two" if quit else "Three"} to look at again</div>' + misses + BTNS, 'tall')
def bcard(word, gloss, row, said, saidw, it, itw):
    return ('<div class="m-miss"><div class="top">' + ar(word) + f'<i>{gloss}</i></div>'
            f'<div class="m-boxes"><div class="m-box"><span>{row} · you said</span><b>{said}</b><span class="w" style="font-size:20px;line-height:30px">{saidw}</span></div><div class="m-box r"><span>It is</span><b>{it}</b><span class="w" style="font-size:20px;line-height:30px">{itw}</span></div></div>'
            f'<div style="display:flex;justify-content:space-between;font:600 11.5px/16px var(--font-sans)"><span>{BULB} Read the tip</span><u>See the table</u></div></div>')
B1 = bcard('يَضْمَنَانِ', '“they two (m) are or become responsible”', 'Form', 'Form II', '', 'Form I', 'يَضْمَنَانِ')
B2 = bcard('تُسَمِّجِينَ', '“you (f) make ugly”', 'Pronoun', 'they two (m)', '<span class="s">يُ</span>سَمِّ<span class="s">جَانِ</span>', 'you (f)', '<span class="g">تُ</span>سَمِّ<span class="g">جِينَ</span>')
def resB(quit):
    head_ = (STOP if quit else '') + f'<div class="m-title">{"Stopped" if quit else "Done"}</div><div class="m-score"><b>{"1 / 3" if quit else "2 / 5"}</b><span>Custom setup · Break down the word</span></div>'
    rest = f'<div class="m-h">{"Two" if quit else "Three"} to look at again</div>' + B1 + B2 + ('' if quit else '<div class="m-h" style="opacity:.6">+ 1 more below</div>')
    return phone(head_ + rest + f'<div class="m-link"><span>By question · {"2 rows" if quit else "Pronoun 3/5 · Form 4/5"}</span>{CHEV}</div><div class="m-link"><span>{"3" if quit else "5"} words from this quiz</span>{CHEV}</div>' + BTNS, 'tall')
def resC(quit):
    good = 'Form: 2 of 3 right.' if quit else 'Form: 4 of 5 right. ' + ar('يَسْتَصْغِرَانِ') + ' and ' + ar('أُنَزِّعُ') + ' all right.'
    drill = ('Pronoun, 2 misses: the dual ending ' + ar('ـَانِ') + ' and the ' + ar('تـ') + ' prefix.') if not quit else 'Pronoun, 1 miss: ' + ar('تُسَمِّجِينَ') + ' is ' + ar('أَنْتِ') + '.'
    words = ['يَضْمَنَانِ', 'تُسَمِّجِينَ'] + ([] if quit else ['تَصْخَبَانِ'])
    return phone((STOP if quit else '') + f'<div class="m-title">{"1 of 3 right" if quit else "2 of 5 right"}</div><div class="m-count">Custom setup · Break down the word</div>'
                 + f'<div class="m-story"><h6>What went well</h6><div>{good}</div></div><div class="m-story"><h6>What to look at</h6><div>{drill}</div><div class="m-wordrow">' + ''.join(f'<span>{x}</span>' for x in words) + '</div><div style="font:11px/14px var(--font-sans);color:var(--ink-muted)">Tap a word to see your answer and the tip.</div></div>'
                 + '<div class="m-count" style="text-align:center">Added to your streak — one day.</div><div style="flex:1"></div><span class="m-primary">Same setup again</span><div style="text-align:center;font:600 13px/18px var(--font-sans)">Done</div>', 'tall')
w(opts(
 opt('A', 'Score first: a ring and a bar per row', pair(('Finished', resA(False)), ('Quit midway', resA(True))),
     ['The outcome at a glance; the bars show which row to work on.', 'Misses stay, as short cards under the bars.'],
     ['Goes against D-49 (no ring, misses lead); a ring is a trophy, and a bad score is the first thing you see.'], wide=True, drops='the vocabulary list and the tip text on each miss. <span class="tag change">changes D-49</span>'),
 opt('B', 'Mistakes first, as cards to reopen', pair(('Finished', resB(False)), ('Quit midway', resB(True))),
     ['Each miss looks like the Explain card you just learnt: what you said against what it is, as words.', 'The tip and the table are one tap away; the screen stays short.', 'Keeps D-49: the score is a line, the misses lead.'],
     ['By question and the vocabulary move behind a row each.', 'A miss on two rows needs two boxes or a swipe.'], rec=True, wide=True, drops='the tip printed in full on each card (behind <i>Read the tip</i>); By question and vocabulary as lists (behind a row each); the streak line moves under the rows.'),
 opt('C', 'A short story, one button', pair(('Finished', resC(False)), ('Quit midway', resC(True))),
     ['Reads in five seconds: what went well, what to look at.', 'One clear next step.'],
     ['The sentences have to be written well for every mix of rows, or they sound canned.', 'Misses become chips; the details are a tap away.'], wide=True, drops='the per-miss cards, By question as numbers, and the vocabulary list. <span class="tag change">changes the spec’s layout</span>'),
))
w(ask('results', '7 · Which direction for Results?', [('B: mistakes first, as cards to reopen', '<b>B</b> · mistakes first, as cards to reopen'), ('A: score first, ring and bars', '<b>A</b> · score first (changes D-49)'), ('C: a short story, one button', '<b>C</b> · a short story'), ('Keep today’s layout, only fix the scroll and add the quit line', '<b>Keep today’s</b>, fixed')]))
w(ask('results-quit-title', '7b · The title when you quit midway', [('Stopped, with the line “You stopped after 3 of 5”', '<b>Stopped</b>, with <i>You stopped after 3 of 5</i>'), ('Done, with the same line', '<b>Done</b>, with the same line'), ('No title change, only the line', '<b>Only the line</b>')]))

w('''<h2 id="also"><span class="num">+</span>Also noticed while shooting</h2>
<ul><li><b>Tips with Arabic inside an English sentence wrap out of order</b>: the Pronoun tip on <i>Explain</i> reads ''' + '“…with ـَانِ or ـَا is هُمَا, and تـ with…”' + ''' scrambled across lines (see the item 6 screenshot). Likely the line-breaking of mixed directions.</li>
<li><b>A long word stacks the Explain card’s two boxes</b>, and then the card covers the whole sheet (item 5, third shot).</li>
<li>On the simulator, flipping the system to dark while a quiz was open didn’t repaint the quiz; the app’s own Night setting does. Could be the simulator; worth one check on the phone.</li></ul>
<p class="muted small">Pictures: <code>shots/</code>, all from the agents’ simulator. Built by <code>build.py</code>.</p>
<script>
// Queues one copy edit; an unchanged field queues nothing.
function qe(b){const box=b.parentElement,t=box.querySelector('textarea'),s=box.querySelector('.state'),v=t.value.trim(),k=t.dataset.key;
 if(v===t.dataset.orig){s.textContent='Unchanged';return}
 if(!window.lavish){s.textContent='Open this page with lavish to queue edits';return}
 window.lavish.queuePrompt('Copy edit '+k+': "'+v+'"',{tag:'copy',text:k+': "'+v+'"',element:box,queueKey:'copy:'+k,data:{key:k,from:t.dataset.orig,to:v}});
 s.textContent='Queued'}
</script></body></html>''')
open('index.html', 'w', encoding='utf-8').write('\n'.join(o))
print('index.html', sum(len(x) for x in o), 'bytes')
