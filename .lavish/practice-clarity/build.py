# Writes index.html: options for making Practice's three cards read as one quiz. Run: python3 build.py
# Borrows the helpers of the fifth user-testing page (esc, ar, opt, opts, pair, night, shot, shots).
src = open('../user-testing-5/build.py', encoding='utf-8').read()
exec(src[:src.index("# ---------- mock-up parts")])
o = []
w = o.append

INFO = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/></svg>'
CHEV = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M6 9l6 6 6-6"/></svg>'
CHEVUP = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M6 15l6-6 6 6"/></svg>'

# ---------- the Practice mock-up ----------
QTYPE = [('Break down the word', 'تَحْلِيل صَرْفِي')]
VERBS = [('Sound', 'سَالِم'), ('Forms I, II, X', '')]
CHARTS = [('māḍī', ''), ('muḍāriʿ', ''), ('maʿrūf', ''), ('marfūʿ', '')]
LINES = {'q': 'Pick how each word is asked.', 'v': 'Tick one or more verb types and forms.', 'c': 'Choose which tenses, voices and iʿrāb to include.'}
TODAY_TITLES = {'q': 'What kind of question', 'v': 'Which verbs', 'c': 'Which charts'}
FILTER_TITLES = {'q': 'Ask me to…', 'v': 'Only these verbs', 'c': 'Only these charts'}
PILLS = {'q': QTYPE, 'v': VERBS, 'c': CHARTS}
SUB = 'Build a quiz on exactly the ṣarf you want to practise.'

def pills(ps): return '<div class="pp-pills">' + ''.join(f'<span class="pp-pill">{t}' + (f' {ar(a)}' if a else '') + '</span>' for t, a in ps) + '</div>'
def pcard(k, titles=TODAY_TITLES, line=True, badge='', cls='', body=None):
    head = f'<div class="pp-h">{badge}<b>{titles[k]}</b><span class="pp-chev">{CHEVUP if body else CHEV}</span></div>'
    inner = head + (f'<div class="pp-line">{LINES[k]}</div>' if line and not body else '') + (body if body else pills(PILLS[k]))
    return f'<div class="pp-card {cls}{" open" if body else ""}">{inner}</div>'
VERBS_OPEN = ('<div class="pp-sub">Verb type</div><div class="pp-pills">'
              + ''.join(f'<span class="pp-chip{" on" if i == 0 else ""}">{t} {ar(a)}</span>' for i, (t, a) in enumerate([('Sound', 'سَالِم'), ('Doubled', 'مُضَاعَف'), ('Assimilated', 'مِثَال'), ('Hollow', 'أَجْوَف')]))
              + '</div><div class="pp-sub">Form</div><div class="pp-pills">'
              + ''.join(f'<span class="pp-chip{" on" if f in ("I", "II", "X") else ""}">{f}</span>' for f in ['I', 'II', 'III', 'IV', 'V', 'VI', 'X']) + '</div>')
FLOAT = f'<div class="pp-float"><span class="pp-i">{INFO}</span><span class="pp-len"><span>5</span><span class="on">15</span><span>∞</span></span><span class="pp-start">Start</span></div>'
TAB = '<div class="pp-tab"><span>Home</span><b>Practice</b><span>Tables</span><span>More</span></div>'
def phone(body, extra=''):
    return f'<div class="pp"><div class="pp-stat">9:41</div><div class="pp-scr">{body}</div>{extra}{FLOAT}{TAB}</div>'
def title(sub=SUB): return '<div class="pp-title">Practice</div>' + (f'<div class="pp-subtitle">{sub}</div>' if sub else '')
def both(m): return pair(('Paper', m), ('Night', night(m)))

# ---------- the six options ----------
M_A = phone(title('Three choices make one quiz. Each one narrows what you’re asked.') + ''.join(pcard(k, FILTER_TITLES) for k in 'qvc'))
def badge(n): return f'<span class="pp-num">{n}</span>'
M_B = phone(title('Three steps, then Start.') + ''.join(pcard(k, badge=badge(i + 1)) for i, k in enumerate('qvc')))
def grouped(open_k=None):
    rows = ''
    for k in 'qvc':
        body = VERBS_OPEN if k == open_k else None
        rows += f'<div class="pp-row{" open" if body else ""}"><div class="pp-h"><b>{TODAY_TITLES[k]}</b><span class="pp-chev">{CHEVUP if body else CHEV}</span></div>' + (body if body else pills(PILLS[k])) + '</div>'
    return f'<div class="pp-group"><div class="pp-grouphead">Your quiz</div>{rows}</div>'
M_C = phone(title() + grouped())
M_C_OPEN = phone(title() + grouped('v'))
M_D = phone(title() + '<div class="pp-spine">' + ''.join(f'<div class="pp-node"><span class="pp-dot">{i + 1}</span>{pcard(k, line=False)}</div>' for i, k in enumerate('qvc'))
            + '<div class="pp-node end"><span class="pp-dot">▶</span><span class="pp-endtext">One quiz, built from all three</span></div></div>')
SENTENCE = ('<div class="pp-quiz"><div class="pp-quizhead">Your quiz</div><p>Break down <u>15 words</u> from <u>sound</u> verbs in <u>Forms I, II, X</u>, '
            'drawn from the <u>māḍī</u> and <u>muḍāriʿ</u>, <u>maʿrūf</u>, <u>marfūʿ</u>.</p></div>')
M_E = phone(title(None) + SENTENCE + ''.join(pcard(k, line=False) for k in 'qvc'))
GUIDE = ('<div class="pp-scrim"></div><div class="pp-callout"><div class="pp-ch">These three cards build one quiz</div>'
         '<div class="pp-cl">Each one narrows what you’re asked. Start runs them together.</div>'
         '<div class="pp-cb"><span>1 of 2</span><span class="pp-skip">Skip</span><span class="pp-next">Next</span></div></div>')
M_F = phone(title() + ''.join(pcard(k, cls='lit' if True else '') for k in 'qvc'), GUIDE)
M_REC = phone(title(None) + SENTENCE + ''.join(pcard(k, FILTER_TITLES, line=False) for k in 'qvc'))
M_REC_OPEN = phone(title(None) + SENTENCE.replace('<u>sound</u>', '<u class="live">sound and hollow</u>') + pcard('q', FILTER_TITLES, line=False)
                   + pcard('v', FILTER_TITLES, body=VERBS_OPEN.replace('pp-chip">Hollow', 'pp-chip on">Hollow')))

CSS = '''
.pp{position:relative;width:270px;height:572px;flex:none;background:var(--ground);color:var(--ink);border:1px solid var(--line-strong);border-radius:36px;overflow:hidden;font-family:var(--font-sans)}
.pp-stat{height:30px;padding:10px 26px 0;font:600 12px/14px var(--font-sans)}
.pp-scr{padding:10px 14px 140px;display:flex;flex-direction:column;gap:10px}
.pp-title{font:600 26px/30px var(--font-serif)}
.pp-subtitle{font:12px/16px var(--font-sans);color:var(--ink-muted);margin-top:-6px}
.pp-card{background:var(--raised);border:1px solid var(--line-strong);border-radius:18px;padding:9px 12px 10px;display:flex;flex-direction:column;gap:5px}
.pp-card.open{border-color:var(--select-line)}
.pp-h{display:flex;align-items:center;gap:7px}
.pp-h b{flex:1;font:600 14px/18px var(--font-sans)}
.pp-chev svg,.pp-i svg{width:14px;height:14px;display:block;color:var(--ink-muted)}
.pp-line{font:10.5px/14px var(--font-sans);color:var(--ink-muted)}
.pp-pills{display:flex;flex-wrap:wrap;gap:5px}
.pp-pill{display:inline-flex;align-items:center;gap:4px;height:22px;padding:0 9px;border-radius:99px;background:var(--fill);font:600 10.5px/14px var(--font-sans);white-space:nowrap}
.pp-pill .ar,.pp-chip .ar{font-size:14px;font-weight:400;line-height:1}
.pp-sub{font:600 12px/16px var(--font-sans);margin-top:4px}
.pp-chip{display:inline-flex;align-items:center;gap:4px;height:26px;padding:0 8px;border-radius:9px;border:1px solid var(--line-strong);background:var(--raised);font:600 10.5px/14px var(--font-sans);white-space:nowrap}
.pp-chip.on{background:var(--select);border-color:var(--select-line);color:#1d1a16}
.pp-float{position:absolute;left:12px;right:12px;bottom:52px;display:flex;gap:7px;align-items:center;z-index:2}
.pp-float::before{content:"";position:absolute;inset:-22px -12px -10px;background:linear-gradient(transparent,var(--ground) 45%);z-index:-1}
.pp-i{width:38px;height:38px;border-radius:99px;border:1px solid var(--line-strong);background:var(--raised);display:grid;place-items:center;flex:none}
.pp-i svg{width:18px;height:18px;color:var(--ink)}
.pp-len{display:flex;align-items:center;height:38px;padding:0 3px;border-radius:99px;border:1px solid var(--line);background:var(--raised);font:500 12px/16px var(--font-sans)}
.pp-len span{width:30px;text-align:center} .pp-len span.on{height:32px;line-height:30px;border:1px solid var(--line-strong);border-radius:99px}
.pp-start{flex:1;height:38px;border-radius:99px;background:var(--action);color:var(--on-action);display:grid;place-items:center;font:600 14px/18px var(--font-sans)}
.pp-tab{position:absolute;left:0;right:0;bottom:0;height:46px;display:flex;justify-content:space-around;align-items:flex-start;padding-top:8px;border-top:1px solid var(--line);background:var(--raised);font:500 9.5px/12px var(--font-sans);color:var(--ink-faint);z-index:3}
.pp-tab b{color:var(--ink);font-weight:600}
/* B: step numbers */
.pp-num{flex:none;width:20px;height:20px;border-radius:99px;background:var(--ink);color:var(--ground);display:grid;place-items:center;font:700 11px/1 var(--font-sans)}
/* C: one grouped card */
.pp-group{background:var(--raised);border:1px solid var(--line-strong);border-radius:18px;overflow:hidden}
.pp-grouphead{padding:9px 12px 7px;font:600 10.5px/14px var(--font-sans);letter-spacing:.06em;text-transform:uppercase;color:var(--ink-muted);background:var(--fill)}
.pp-row{padding:9px 12px 10px;border-top:1px solid var(--line);display:flex;flex-direction:column;gap:5px}
.pp-row.open{background:var(--select-soft)}
/* D: a spine */
.pp-spine{position:relative;display:flex;flex-direction:column;gap:10px}
.pp-spine::before{content:"";position:absolute;left:10px;top:14px;bottom:12px;width:2px;background:var(--select-line);opacity:.55}
.pp-node{position:relative;padding-left:28px}
.pp-dot{position:absolute;left:0;top:10px;width:22px;height:22px;border-radius:99px;background:var(--select);color:#1d1a16;display:grid;place-items:center;font:700 10px/1 var(--font-sans);z-index:1}
.pp-node.end .pp-dot{top:0}
.pp-endtext{display:block;font:600 11px/22px var(--font-sans);color:var(--select-line)}
/* E: the quiz sentence */
.pp-quiz{background:var(--select-soft);border:1px solid var(--select-line);border-radius:16px;padding:9px 12px 10px}
.pp-quizhead{font:600 10.5px/14px var(--font-sans);letter-spacing:.06em;text-transform:uppercase;color:var(--select-line)}
.pp-quiz p{margin:3px 0 0;font:500 14px/20px var(--font-serif)}
.pp-quiz u{text-decoration:none;font-weight:600;border-bottom:1.5px dotted var(--select-line)}
.pp-quiz u.live{background:var(--select);color:#1d1a16;border-radius:4px;padding:0 2px}
/* F: a first-visit callout */
.pp-scrim{position:absolute;inset:0;background:var(--scrim);z-index:4}
.pp-card.lit{position:relative;z-index:5}
.pp-callout{position:absolute;left:14px;right:14px;top:30px;z-index:6;background:var(--raised);border-radius:16px;padding:11px 12px;box-shadow:0 12px 30px -10px #0008}
.pp-ch{font:700 13.5px/18px var(--font-sans)} .pp-cl{font:12px/16px var(--font-sans);color:var(--ink-muted);margin-top:2px}
.pp-cb{display:flex;gap:10px;align-items:center;margin-top:8px;font:600 11px/14px var(--font-sans);color:var(--ink-muted)}
.pp-cb .pp-skip{margin-left:auto} .pp-cb .pp-next{background:var(--action);color:var(--on-action);border-radius:99px;padding:5px 12px}
.pp-float.lit{z-index:5} .pp-float.lit::before{display:none}
.picked{background:var(--select-soft);border:1px solid var(--select-line);border-radius:14px;padding:10px 14px;margin:14px 0}
.steps3{display:flex;flex-wrap:wrap;gap:22px} .steps3>div{display:flex;flex-direction:column;gap:8px;width:270px}
.pp-callout.mid{top:50%;transform:translateY(-50%);padding:16px 16px 12px} .pp-callout.mid .pp-ch{font:600 19px/24px var(--font-serif)}
.copyf{display:flex;flex-direction:column;gap:4px} .copyf label{font:600 11px/14px var(--font-sans);color:var(--ink-muted);text-transform:uppercase;letter-spacing:.05em;margin-top:4px}
.copyf input,.copyf textarea{font:14px/1.4 var(--font-sans);padding:6px 8px;border:1px solid var(--line-strong);border-radius:8px;background:var(--raised);color:var(--ink);width:100%;box-sizing:border-box}
.copyf textarea{min-height:64px;resize:vertical}
.pp-dim{position:relative}.pp-dim::after{content:"";position:absolute;inset:-1px;border-radius:99px;background:var(--scrim);backdrop-filter:blur(var(--pop-up-blur));-webkit-backdrop-filter:blur(var(--pop-up-blur))}
.pp-scrim.blur{backdrop-filter:blur(var(--pop-up-blur));-webkit-backdrop-filter:blur(var(--pop-up-blur))}
.newstep{display:inline-block;font:700 9.5px/15px var(--font-sans);letter-spacing:.05em;text-transform:uppercase;background:var(--select);color:#1d1a16;border-radius:99px;padding:0 7px;margin-left:4px}
.slips{font-size:13px;color:var(--ink-muted)} .copyf .variant{border-top:1px dashed var(--line);margin-top:6px;padding-top:4px}
form.ask h5{margin:12px 0 4px;font:600 13px/18px var(--font-sans)}
/* page bits */
.facts{display:grid;grid-template-columns:auto 1fr;gap:4px 10px;margin:0;font-size:13.5px}
.facts dt{font-weight:600;color:var(--ink-muted)} .facts dd{margin:0}
.reads{font:italic 14px/1.45 var(--font-serif);background:var(--fill);border-radius:10px;padding:8px 10px;margin:0}
.reads::before{content:"How the tester reads it";display:block;font:600 10.5px/14px var(--font-sans);font-style:normal;letter-spacing:.05em;text-transform:uppercase;color:var(--ink-muted)}
.cost{display:inline-block;font:600 11px/18px var(--font-sans);border-radius:99px;padding:0 9px;background:var(--fill);color:var(--ink)}
.diag{counter-reset:d;list-style:none;padding:0;display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:12px}
.diag li{max-width:none;background:var(--raised);border:1px solid var(--line);border-radius:14px;padding:10px 14px;font-size:14.5px}
.diag li b{display:block;font-size:15px;margin-bottom:2px}
table.sum td .ar{font-size:1.2em}
form.ask textarea.other{min-height:38px}
.opts{grid-template-columns:repeat(auto-fill,minmax(min(100%,560px),1fr))}
@media (min-width:720px){.opt.wide{grid-column:auto}}
'''

def option(oid, name, mock, what, pros, cons, cost, decisions, reads, rec=False, extra=''):
    facts = f'<dl class="facts"><dt>Changes</dt><dd>{what}</dd><dt>Cost</dt><dd>{cost}</dd><dt>Decisions</dt><dd>{decisions}</dd></dl>'
    return opt(oid, name, mock + extra + facts + f'<p class="reads">{reads}</p>', pros, cons, rec=rec, wide=True).replace('<div class="opt', f'<div id="o{oid}" class="opt', 1)

# ======================================================================
w('''<!doctype html>
<html lang="en" data-theme="midad" data-lavish-annotate="on"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Practice: making the cards read as one quiz</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Scheherazade+New:wght@400;500&family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,500;0,6..72,600;1,6..72,400&display=swap">
<link rel="stylesheet" href="page.css"><style>''' + CSS + '''</style></head><body>
<h1>Practice: making the three cards read as one quiz</h1>
<p class="lede">A tester read each card on Practice as a different test, and only saw that the cards combine into one quiz after you explained it. Below: today’s screen, why it reads that way, six options drawn in Midād (Paper and Night), and my pick. Nothing here is built. Pick one at the bottom (or combine) and add notes.</p>
<div class="tablewrap"><table class="sum"><tr><th>Option</th><th>In one line</th><th>Cost</th></tr>
<tr><td><a href="#oA">A · Filter wording</a></td><td>Headings read as limits (“Ask me to…”, “Only these verbs”), and a new line under the title</td><td>Words only</td></tr>
<tr><td><a href="#oB">B · Numbered steps</a></td><td>1 · 2 · 3 badges on the cards, “Three steps, then Start.”</td><td>Small</td></tr>
<tr><td><a href="#oC">C · One “Your quiz” card</a></td><td>The three cards become three rows of one card</td><td>Medium</td></tr>
<tr><td><a href="#oD">D · A spine into Start</a></td><td>A line with numbered dots joins the cards and ends at “One quiz”</td><td>Medium</td></tr>
<tr><td><a href="#oE">E · The quiz as a sentence</a></td><td>A live “Your quiz” sentence at the top that every card and the length change</td><td>Medium</td></tr>
<tr><td><a href="#f"><b>F · A first-visit guide</b></a> <span class="rec">your pick</span></td><td>One callout on the first visit, like the first quiz’s guide</td><td>Medium to large</td></tr>
<tr><td><a href="#rec">Recommended earlier · A + E</a></td><td>Filter headings, plus the sentence in place of today’s line</td><td>Small to medium</td></tr></table></div>''')
exec(open('f_worked_out.py', encoding='utf-8').read())
w('''<h2 id="today"><span class="num">0</span>Today</h2>
<p>Debug build of <code>main</code> on the iPhone 17 Pro simulator, cards closed. The run that drew this page could not tap the simulator, so the open card is the newest capture under <code>.lavish/user-testing-5/</code> (15 Dec, before the ⓘ moved to the floating row by D-125; the cards are unchanged).</p>''')
w(shots(('today-paper', '<b>Today, Paper</b> · cards closed'), ('today-night', '<b>Today, Night</b> · cards closed'), ('earlier-open-paper', '<b>15 Dec, Paper</b> · Which charts open (old ? by the title)')))

w('''<h2 id="why"><span class="num">?</span>Why the cards read as separate tests</h2>
<ol class="diag">
<li><b>Three equal boxes, far apart.</b> Same size, same border, same chevron, with roomy gaps between them (the code’s <code>space5</code>, wider than the design’s 12pt at your request). Boxes like that read as a list of things to choose <i>between</i>, like a menu.</li>
<li><b>The first card shows a quiz name.</b> Its pill says <i>Break down the word</i>, which sounds like the name of a test. Under it, “Which verbs: Sound” and “Which charts: māḍī …” read like two more tests.</li>
<li><b>The headings are questions, not limits.</b> “What kind of question”, “Which verbs”, “Which charts” don’t say that each one narrows the same pool. Nothing says “and”.</li>
<li><b>Nothing joins the cards to Start.</b> Start floats on its own above the tab bar. No count or summary sits beside it (D-102, D-125), so nothing on screen shows that all three cards feed the one button.</li>
<li><b>The one sentence that says it is easy to skip.</b> “Build a quiz on exactly the ṣarf you want to practise” is small, muted, and says <i>build</i> without saying the cards are the parts.</li>
<li><b>One card opens at a time.</b> The accordion hides the other two cards’ hints while one is open (D106), so each card feels like its own page.</li>
</ol>''')

w('<h2 id="options"><span class="num">6</span>Options, light to structural</h2><p class="muted small">Every option keeps the rule that Practice only edits the draft and makes one <code>draftPlan()</code> call. None of them builds a plan or shows a count (D-34, D-102).</p>')
w(opts(
 option('A', 'Filter wording', both(M_A),
   'Card titles become limits: <b>Ask me to…</b> · <b>Only these verbs</b> · <b>Only these charts</b> (<i>Only these derived nouns</i> for Derived nouns). The line under the title becomes “Three choices make one quiz. Each one narrows what you’re asked.”',
   ['Goes straight at the cause: no heading reads like a quiz’s name any more.', '“Ask me to… Break down the word” reads as one sentence, so the pill reads as a setting, not a test.', 'Nothing moves on the screen.'],
   ['Wording alone may not be enough; the three boxes still look separate.', '“Ask me to…” is chattier than the other titles in the app.'],
   '<span class="cost">Words only</span> <code>PracticeWording.title(of:for:)</code> and <code>screenLine</code>, plus their tests. About an hour.',
   'D-69 and D-125 untouched. <b>Amends D105</b> (the line under the title, which you set word for word). No walkthrough today covers Practice, so nothing there changes.',
   '“Ask me to break down the word, only sound verbs in Forms I, II, X, only māḍī and muḍāriʿ… OK, so these are settings for one quiz.”'),
 option('B', 'Numbered steps', both(M_B),
   'A small 1, 2, 3 badge before each card title. The line under the title becomes “Three steps, then Start.”',
   ['Everyone reads numbered steps as one path to one result.', 'Small: one badge in the card header.'],
   ['Suggests you <i>must</i> visit each card in order, though every card already has a value set. People may open all three every time.', 'Looks like the five-page wizard you turned down in D-69, now on one page.'],
   '<span class="cost">Small</span> an optional leading badge on <code>DisclosureCard</code> (used by Practice and the design gallery), and the new line.',
   'D-69: allowed (still one screen), but leans toward the wizard. D-125 untouched. Amends D105.',
   '“Step 1, step 2, step 3, then Start. Do I have to change all three?”'),
 option('C', 'One “Your quiz” card', both(M_C),
   'The three cards become three rows inside one raised card headed <b>YOUR QUIZ</b>, with hairlines between them. A row opens inside the card.',
   ['The strongest grouping: one box reads as one thing.', 'Like iOS’s grouped settings lists, so the rows read as settings.'],
   ['Gives up the roomy gaps between cards you asked for.', 'An open row makes one very tall card, and nesting the quiz-type cards inside a card is a box in a box.', 'Needs a grouped variant of <code>DisclosureCard</code>.'],
   '<span class="cost">Medium</span> a grouped layout for the three disclosures, one open at a time as today; the card rules (D106) carry over.',
   'D-69 untouched (still one screen). D-125 untouched. Reverses the spacing you asked for.',
   '“Your quiz: question type, verbs, charts. One quiz, three settings.”',
   extra='<div class="pair">' + f'<div><span class="cap">Paper · Which verbs open</span>{M_C_OPEN}</div></div>'),
 option('D', 'A spine into Start', both(M_D),
   'A gold line with numbered dots runs down the left of the cards and ends on “One quiz, built from all three”, just above the floating Start.',
   ['Shows that the cards flow into one thing, and points at Start.', 'Keeps today’s cards and gaps.'],
   ['Ornamental; costs about 28pt of card width on every card.', 'The floating row isn’t part of the scrolling page, so the line can’t really reach Start; it stops above it.', 'Numbers again suggest an order.'],
   '<span class="cost">Medium</span> a background layer that tracks each card’s height as cards open and close.',
   'D-69 and D-125 untouched. Amends D105 only if the line changes.',
   '“Three things joined in a line ending in ‘one quiz’, then Start.”'),
 option('E', 'The quiz as a sentence', both(M_E),
   'Today’s line under the title becomes a live <b>Your quiz</b> sentence built from the draft and the length: “Break down <u>15 words</u> from <u>sound</u> verbs in <u>Forms I, II, X</u>, drawn from the <u>māḍī</u> and <u>muḍāriʿ</u>, <u>maʿrūf</u>, <u>marfūʿ</u>.” Each tap on a card or on 5 · 15 · ∞ rewrites it. Tapping a dotted phrase opens its card.',
   ['Says it outright: there is one quiz, and this is it.', 'Every change on any card visibly edits the same sentence, which is what shows the cards combine.', 'Sits at the top, not on the floating row, so it adds nothing to what covers the cards.'],
   ['Repeats what the pills say.', 'Gets long for a wide setup, so it needs shortening rules (“all five verb types”, “every form”).', 'Scrolls away while a long card is open.', 'Close to the “Asks …” line you turned down in D-125. The difference: it says what you <i>picked</i>, not what will be <i>asked</i>, and it isn’t on the floating row.'],
   '<span class="cost">Medium</span> one pure sentence builder per question kind in <code>PracticeWording</code>, with tests, and one view in place of <code>ScreenTitle</code>’s line. No count.',
   'D-69 untouched. D-125 untouched in letter (the floating row is unchanged). <b>Replaces D105’s line.</b> An empty row shows its gap in the sentence (“from <i>no verb type ticked</i>”), never a guess.',
   '“Your quiz: break down 15 words from sound verbs… I tick Hollow and the sentence changes. So the cards are parts of this one quiz.”',
   extra='''<table class="sum" style="font-size:13px"><tr><th>Setup</th><th>The sentence</th></tr>
<tr><td>Write the word, 5</td><td>Write <u>5 words</u> from sound verbs in Forms I, II, X, drawn from the māḍī and muḍāriʿ, maʿrūf, marfūʿ.</td></tr>
<tr><td>Derived nouns, ∞</td><td>Find derived nouns <u>without end</u> from sound verbs in Forms I, II, X: ism fāʿil, ism mafʿūl and maṣdar.</td></tr>
<tr><td>Match the meaning, wide</td><td>Match <u>15 meanings</u> from all five verb types in every form, drawn from every tense, both voices and all three iʿrāb.</td></tr>
<tr><td>Nothing ticked in Tense</td><td>Break down 15 words from sound verbs in Forms I, II, X, drawn from <i>no tense ticked</i>.</td></tr></table>'''),
 option('F', 'A first-visit guide', both(M_F),
   'The first time Practice opens, a callout in the first quiz’s style: “These three cards build one quiz. Each one narrows what you’re asked. Start runs them together.” Step 2 points at Start. Hidden by the same guides setting.',
   ['No lasting change to the screen.', 'Looks like the guide students already meet in their first quiz.'],
   ['It is an explanation, which is what you wanted to avoid needing.', 'Many people tap Skip; anyone who skips it is where the tester was.', 'The guide lives under <code>Features/Quiz/Guide</code> and knows only quiz steps; Practice would need it moved to a shared home first.'],
   '<span class="cost">Medium to large</span> move the guide layer to a shared owner, add a Practice guide plan and its wording, and save that it was seen.',
   'D-69 and D-125 untouched. Adds a Practice step to the walkthrough. A one-off, so it fits beside any other option.',
   '“OK, I get it.” (After reading. Without reading: same as today.)'),
))

w('''<h2 id="rec"><span class="num">★</span>Recommended: A + E</h2>
<p><b>Filter headings, and the quiz as a sentence in place of today’s line.</b> A goes straight at what misled the tester: headings that read like test names. E then shows the cards combining. Tick Hollow and the one sentence changes, which nothing on the screen does today. Together they cost one sentence builder and some wording. The cards, their spacing, the one-open rule and the floating row all stay as they are, so D-69 and D-125 hold. They read well together: the headings say “only these”, and the sentence lists what those “only these” add up to.</p>
<p class="small muted">Why not the others: C groups the cards most strongly but undoes the spacing you asked for and makes a very tall open card. B and D suggest an order that doesn’t exist. F explains rather than shows. A alone is the cheap fallback: ship it first and try it on the next tester before building E.</p>''')
w('<div class="opts">' + opt('A+E', 'Filter headings + the quiz sentence', both(M_REC) + f'<div class="pair"><div><span class="cap">Paper · ticking Hollow, the sentence updates</span>{M_REC_OPEN}</div></div>',
    ['The sentence answers “what am I about to do?”; the headings answer “what does this card do?”', 'Fits the screen as it is; no layout change.'],
    ['Needs the sentence’s shortening rules agreed (in the table under E).', 'Changes D105’s line, which you set word for word.'], rec=True, wide=True) + '</div>')

# ---------- the questions ----------
CHOICES = [('A+E: filter headings and the quiz sentence', '<b>A + E</b> · filter headings and the quiz sentence'),
           ('A: filter wording only', '<b>A</b> · filter wording only'), ('B: numbered steps', '<b>B</b> · numbered steps'),
           ('C: one Your quiz card', '<b>C</b> · one “Your quiz” card'), ('D: a spine into Start', '<b>D</b> · a spine into Start'),
           ('E: the quiz as a sentence only', '<b>E</b> · the quiz as a sentence only'), ('F: a first-visit guide', '<b>F</b> · a first-visit guide'),
           ('Other or a combination', '<b>Other, or a combination</b> · say which below')]
radios = ''.join(f'<label><input type="radio" name="pick" value="{esc(v)}"{" checked" if i == 0 else ""}><span>{l}{" <span class=rec>recommended</span>" if i == 0 else ""}</span></label>' for i, (v, l) in enumerate(CHOICES))
pick_js = ("event.preventDefault();const f=event.currentTarget,d=new FormData(f),c=d.get('pick'),n=(d.get('other')||'').trim();"
           "if(!window.lavish){f.querySelector('.state').textContent='Open this page with lavish to queue answers';return}"
           "window.lavish.queuePrompt('Practice clarity: build '+c+(n?'. Other / combine: '+n:''),{tag:'choice',text:'Practice clarity: '+c,element:f,queueKey:'pick',data:{question:'pick',answer:c,other:n}});"
           "f.querySelector('.state').textContent='Queued: '+c;")
notes_js = ("event.preventDefault();const f=event.currentTarget,n=(new FormData(f).get('notes')||'').trim();"
            "if(!n){f.querySelector('.state').textContent='Write something first';return}"
            "if(!window.lavish){f.querySelector('.state').textContent='Open this page with lavish to queue answers';return}"
            "window.lavish.queuePrompt('Practice clarity notes: '+n,{tag:'notes',text:'Notes',element:f,queueKey:'notes',data:{question:'notes',answer:n}});"
            "f.querySelector('.state').textContent='Queued';")
w('<h2 id="ask"><span class="num">✎</span>Your pick</h2>')
w(f'<form class="ask" data-lavish-question="pick" onsubmit="{pick_js}"><h4>Which should Practice get?</h4>{radios}'
  '<textarea class="other" name="other" aria-label="Other or combine" placeholder="Other, or a combination (for example: C + E, or A now and E after the next tester)"></textarea>'
  '<button type="submit">Queue this answer</button><span class="state" role="status"></span></form>')
w(f'<form class="ask" data-lavish-question="notes" onsubmit="{notes_js}"><h4>Notes</h4>'
  '<textarea name="notes" aria-label="Notes" placeholder="Wording you’d change, a heading you’d rather, anything else" style="min-height:80px"></textarea>'
  '<button type="submit">Queue notes</button><span class="state" role="status"></span></form>')
w('<p class="small muted" style="margin-top:28px">Built by <code>.lavish/practice-clarity/build.py</code>. Mock-ups use <code>design/midad/tokens.css</code>; today’s shots are from the simulator, 2026-12-16.</p></body></html>')
open('index.html', 'w', encoding='utf-8').write('\n'.join(o))
print('wrote index.html')
