# Writes round2.html: the second round of designs for user testing 5 (Practice tray, Report placement). Run: python3 round2.py
# Reuses the mock-up parts at the top of build.py (everything before the page starts).
src = open('build.py', encoding='utf-8').read()
exec(src[:src.index('# ======')])
CARD = '<div class="m-pcard"><h6>Which charts <span>⌄</span></h6><div class="m-chips"><span class="m-pill">muḍāriʿ</span><span class="m-pill">maʿrūf</span><span class="m-pill">marfūʿ</span></div></div>'
TAB = '<div class="m-tabbar"><span>Home</span><b>Practice</b><span>Tables</span><span>More</span></div>'
FLOAT = '<div class="m-float"><span class="m-len"><span class="on">5</span><span>15</span><span>∞</span></span><span class="m-start">Start</span></div>'
def pr(bottom, above=''):
    return crop('<div class="scr" style="padding:12px 14px 10px">' + '<div class="m-title" style="font-size:19px">Practice</div>' + CARD + above + bottom + '</div>' + TAB)
QBAR = lambda extra='': f'<div class="m-bar"><span class="x">✕</span><i class="on"></i><i class="on"></i><i></i><i></i><i></i><span>3 of 5</span>{extra}</div>'
PROMPT = '<div class="m-prompt"><div class="w">تُسَمِّجِينَ</div><div class="g">“to make ugly or loath-some”</div></div>'
MENU = '<div class="m-menu"><div>Report a problem ' + FLAG + '</div><div style="color:var(--ink-muted)">How it works</div></div>'
o = []
w = o.append

w('''<!doctype html>
<html lang="en" data-theme="midad" data-lavish-annotate="on"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>User testing 5, round 2: Practice tray and Report</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Scheherazade+New:wght@400;500&family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,600;1,6..72,400&display=swap">
<link rel="stylesheet" href="page.css">
<style>
.m-lenchip{display:inline-flex;align-items:center;gap:3px;height:26px;padding:0 9px;border-radius:99px;border:1px solid var(--line-strong);font:600 12px/16px var(--font-sans);color:var(--ink);background:var(--raised)}
.m-lenmini{display:inline-flex;gap:2px;font:500 12px/16px var(--font-sans)} .m-lenmini span{padding:2px 8px;border-radius:99px;color:var(--ink-muted)} .m-lenmini span.on{background:var(--fill);color:var(--ink);font-weight:600}
.m-split{flex:none;display:flex;height:42px;border-radius:99px;background:var(--action);color:var(--on-action);font:600 14px/18px var(--font-sans);overflow:hidden}
.m-split span{display:flex;align-items:center;justify-content:center} .m-split span:first-child{flex:1} .m-split span:last-child{padding:0 14px;border-left:1px solid #fff4;font-weight:500;font-size:13px}
.m-panel{background:var(--raised);border:1px solid var(--line);border-radius:22px;padding:10px 12px;display:flex;flex-direction:column;gap:8px;box-shadow:0 6px 18px -8px #0004;font:12px/16px var(--font-sans);color:var(--ink-muted)}
.m-panel b{color:var(--ink);font-weight:600} .m-panel .row{display:flex;justify-content:space-between;align-items:center;gap:8px}
.faint{color:var(--ink-faint)}
.m-footlink{text-align:center;font:12px/16px var(--font-sans);color:var(--ink-faint);padding:6px 0 2px} .m-footlink u{color:var(--ink-muted)}
</style></head><body>
<h1>User testing 5, round 2: the Practice tray and Report</h1>
<p class="lede">Two things you sent back for more designs. Everything else you picked is being built now. Queue an answer under each; a question you leave untouched keeps my pick. Nothing here is built.</p>''')

# ---------------------------------------------------------------- Practice
w('''<h2 id="p"><span class="num">3</span>Practice: the tray, with the length folded in</h2>
<blockquote class="said">I like C but I think the quiz length selector and the i icon in the top right go together. Maybe we can collapse the length control or something. Explore this further with more designs.</blockquote>
<p>Your pick last round was C: a tray on the Start row saying what the setup asks, with an ⓘ for the full pop-up. These four keep the tray and put the length beside the ⓘ, so the tray holds <i>what</i> and <i>how many</i> and Start stands alone. The <i>Show what a setup asks</i> setting would hide the “Asks …” words and the ⓘ, never the length.</p>''')
w(shots(('practice', '<b>Today</b> · the ? beside the title'), ('practice-open', '<b>Today</b> · the Start row over a card')))
w('<p class="small muted">Last round’s C, for comparison:</p>')
w(opts(opt('C', 'Last round: tray above the length and Start', pr(f'<div class="m-tray"><div class="top"><span>Asks <b>Form · Pronoun</b></span>{INFO}</div>{FLOAT}</div>'), [], ['The length sits with Start, apart from the ⓘ.'])))
LEN_MENU = '<div class="m-menu" style="right:24px;top:auto;bottom:118px;min-width:110px"><div><b>5</b> questions</div><div style="font-weight:600">15 questions ✓</div><div>Endless ∞</div></div>'
w(opts(
 opt('C1', 'A length chip beside the ⓘ',
     '<div style="position:relative">' + pr(f'<div class="m-tray"><div class="top"><span>Asks <b>Form · Pronoun</b></span><span style="display:flex;gap:8px;align-items:center"><span class="m-lenchip">15 ⌄</span>{INFO}</span></div><span class="m-start" style="flex:none">Start</span></div>') + '</div>',
     ['The length and the ⓘ sit together, top right, as you asked.', 'Start gets the full width.', 'The chip opens a three-item menu: 5, 15, Endless.'],
     ['Changing the length is two taps instead of one.'], rec=True),
 opt('C2', 'A small segmented length in the tray',
     pr(f'<div class="m-tray"><div class="top"><span>Asks <b>Form · Pronoun</b></span>{INFO}</div><div class="top"><span>Questions</span><span class="m-lenmini"><span>5</span><span class="on">15</span><span>∞</span></span></div><span class="m-start" style="flex:none">Start</span></div>'),
     ['Still one tap to change the length.', 'Each line of the tray says one thing.'],
     ['The tallest tray: about 30pt more over the cards than C1.']),
 opt('C3', 'Start names the length',
     pr(f'<div class="m-tray"><div class="top"><span>Asks <b>Form · Pronoun</b></span>{INFO}</div><div class="m-split"><span>Start</span><span>15 ⌄</span></div></div>'),
     ['The shortest tray; the length reads as part of what you start.', 'A familiar split button.'],
     ['The length is away from the ⓘ again.', 'Two targets inside one button: a mis-tap starts the quiz.']),
 opt('C4', 'One summary line; tap it to open the setup',
     pr(f'<div class="m-tray"><div class="top"><span><b>Form · Pronoun</b> · 15 questions</span><span class="faint">⌃</span></div><span class="m-start" style="flex:none">Start</span></div>'),
     ['The least on screen: one line says what and how many.', 'Tapping the line opens a panel with the full <i>This setup asks</i> and the length picker together.'],
     ['The length is hidden behind a tap; a first-time student may not find it.', 'No ⓘ: the line itself is the button.']),
))
w('<p class="small muted">C4, opened: the panel rises out of the tray.</p>')
w(opts(opt('C4', 'C4 opened', pr(f'<div class="m-panel"><div class="row"><b>This setup asks</b><span class="faint">⌄</span></div><div>Form · Pronoun, for each word.</div><div class="row"><span>Questions</span><span class="m-lenmini"><span>5</span><span class="on">15</span><span>∞</span></span></div></div><span class="m-start" style="flex:none;margin-top:6px">Start</span>'), [], [])))
w(ask('setup-tray', '3 · The tray: where does the length go?', [
  ('C1: a length chip beside the ⓘ, Start full width', '<b>C1</b> · a length chip beside the ⓘ'),
  ('C2: a small segmented length in the tray', '<b>C2</b> · a small segmented length in the tray'),
  ('C3: Start names the length (split button)', '<b>C3</b> · Start names the length'),
  ('C4: one summary line that opens the setup', '<b>C4</b> · one summary line that opens'),
  ('C as last round', '<b>C</b> · as last round')]))

# ---------------------------------------------------------------- Report in a quiz
w('''<h2 id="r"><span class="num">6</span>Report an error: quieter places</h2>
<blockquote class="said">I don’t like A and C, too intrusive. D, no one is gonna even know to do that. Give me more options like B where it’s not too conspicuous but someone would still be able to find it.</blockquote>
<p>B was a ⋯ menu in the quiz bar. Below: B again, and three more at the same volume. All open the same form; from a question it fills itself in. The pull-up is drawn as the grab bar you picked.</p>
<h3>In a quiz</h3>''')
BAR_SEE = '<div style="display:flex;justify-content:center;align-items:center;gap:6px;padding:6px 0 4px;margin:-12px -14px 8px;border-radius:22px 22px 0 0;background:var(--fill);font:600 12px/16px var(--font-sans);color:var(--ink)">' + UP + 'See why</div>'
def quizR(top_extra='', menu='', bar=BAR_SEE, after=''):
    body = QBAR(top_extra) + PROMPT + '<div class="m-row"><div class="l">Pronoun</div><div class="m-chips"><span class="m-chip wrong"><s>they two (m)</s> ' + ar('هُمَا') + '</span><span class="m-chip missed">you (f) ' + ar('أَنْتِ') + ' <em>· missed</em></span></div></div>'
    return f'<div class="ph crop" style="position:relative">{menu}<div class="scr" style="padding-bottom:6px">{body}</div>' + f'<div class="m-sheet">{bar}{head(True)}{actions()}{after}</div></div>'
TALL = ('<div class="ph crop"><div class="m-sheet" style="border-radius:18px;gap:8px">' + BAR_SEE.replace('See why', 'Close').replace(UP, '') +
        '<div style="font:12px/16px var(--font-sans);color:var(--ink-muted)">Root ' + ar('س م ج') + ' · Form II · muḍāriʿ</div>'
        '<div style="font:600 13px/18px var(--font-sans)">' + BULB + ' Pronoun</div><div style="font:12.5px/18px var(--font-sans)">' + arabic('The ending ـِينَ with تـ is أَنْتِ, you (f).') + '</div>'
        '<div class="m-footlink">Something wrong with this question? <u>Report it</u></div></div></div>')
w(opts(
 opt('B', 'A ⋯ menu in the quiz bar (last round)', quizR(top_extra='<span style="font-size:16px;color:var(--ink)">⋯</span>', menu=MENU),
     ['Works before and after Check.', 'Room for more later.'], ['Few people open a ⋯ menu.']),
 opt('B1', 'A faint flag in the quiz bar', quizR(top_extra=f'<span class="faint" aria-label="Report a problem">{FLAG}</span>'),
     ['Always in the same place, before and after Check.', 'A flag says “report” without a menu; one tap to the form.', 'Drawn in the faintest ink, like the ✕ beside it.'],
     ['Sits near the progress bar, where it can be tapped by mistake (the form has Cancel).'], rec=True),
 opt('B2', 'The last line of the opened card', TALL,
     ['Only seen by someone who opened the card to read the explanation, which is when they’d disagree.', 'Nothing added to the quiz screen at all.'],
     ['Only after Check, and only after a pull-up.']),
 opt('B3', 'A faint flag on the grab bar', quizR(bar=BAR_SEE.replace('See why</div>', f'See why<span class="faint" style="position:absolute;right:14px">{FLAG}</span></div>').replace('display:flex;justify-content:center', 'position:relative;display:flex;justify-content:center')),
     ['Rides on the bar you picked; on every answer.', 'Next to what the app said.'],
     ['Only after Check.', 'A second target on the bar you drag: could catch a drag.']),
))
w(ask('report-quiz-2', '6a · Where in a quiz?', [
  ('B1: a faint flag in the quiz bar', '<b>B1</b> · a faint flag in the quiz bar'),
  ('B: a ⋯ menu in the quiz bar', '<b>B</b> · a ⋯ menu (last round)'),
  ('B2: the last line of the opened card', '<b>B2</b> · the last line of the opened card'),
  ('B3: a faint flag on the grab bar', '<b>B3</b> · a faint flag on the grab bar'),
  ('B1 and B2: the flag, and the line in the opened card', '<b>B1 and B2</b> · both')]))

# ---------------------------------------------------------------- Report in Tables
w('''<h3>On a Tables chart</h3>
<blockquote class="said">It’s a good idea to have it on the tables chart as well, but again, it’s way too in your face. Needs to be more inconspicuous.</blockquote>
<p>The row in More is settled (you picked it). These are quieter ways onto a chart.</p>''')
def chart(top_right='', foot=''):
    return crop('<div class="scr"><div style="display:flex;justify-content:space-between;align-items:center">' + TABLE_HEAD + top_right + '</div>' + grid({}) + foot + '</div>')
w(opts(
 opt('T0', 'Last round: a flag button in the header', chart(f'<span class="m-btn sq">{FLAG}</span>'), [], ['Too loud, you said.']),
 opt('T1', 'A faint line under the chart', chart(foot='<div class="m-footlink">Something wrong in this chart? <u>Report it</u></div>'),
     ['Read only by someone looking at the whole chart.', 'Words, not an icon: says exactly what it does.'],
     ['On a long chart, below the fold.'], rec=True),
 opt('T2', 'A faint flag in the header', chart(f'<span class="faint">{FLAG}</span>'),
     ['Same flag as in a quiz, so one learnt meaning.', 'No button chrome: an icon in the faintest ink.'],
     ['Still an icon on a busy header.']),
 opt('T3', 'Long-press a cell, plus the line', chart(foot='<div class="m-footlink">Something wrong in this chart? <u>Report it</u></div>').replace('<span class="w">تَصْخَبَانِ</span></div>', '<span class="w">تَصْخَبَانِ</span><span class="mk">Report this cell</span></div>', 1),
     ['A long-press fills in the exact cell; the line is there for everyone else.'],
     ['Two ways to learn; the long-press stays hidden.']),
))
w(ask('report-tables', '6b · On a Tables chart', [
  ('T1: a faint line under the chart', '<b>T1</b> · a faint line under the chart'),
  ('T2: a faint flag in the header', '<b>T2</b> · a faint flag in the header'),
  ('T3: long-press a cell, plus the line', '<b>T3</b> · long-press, plus the line'),
  ('None on Tables: More only', '<b>None</b> · More only')]))
w('<p class="muted small">Built by <code>round2.py</code>, from the parts in <code>build.py</code>.</p></body></html>')
open('round2.html', 'w', encoding='utf-8').write('\n'.join(o))
print('round2.html', sum(len(x) for x in o), 'bytes')
