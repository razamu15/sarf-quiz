# Writes round3.html: user testing 5, round 3 (Practice controls, the report icon and line). Run: python3 round3.py
r2 = open('round2.py', encoding='utf-8').read()
# Everything round2 sets up before its page starts: build.py's parts and the shared extras.
exec(r2[:r2.index("o = []")])
o = []
w = o.append
head_html = r2[r2.index("w('''<!doctype html>") + 4: r2.index("</style></head><body>")]
style = head_html[head_html.index('<style>'):]
w('''<!doctype html>
<html lang="en" data-theme="midad" data-lavish-annotate="on"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>User testing 5, round 3: Practice controls and the report icon</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Scheherazade+New:wght@400;500&family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,600;1,6..72,400&display=swap">
<link rel="stylesheet" href="page.css">''' + style + '''
.m-info{flex:none;width:42px;height:42px;border-radius:99px;border:1px solid var(--line-strong);background:var(--raised);display:flex;align-items:center;justify-content:center;color:var(--ink)}
.m-info .m-svg{width:20px;height:20px}
.m-lenbig{display:inline-flex;align-items:center;gap:4px;height:42px;padding:0 14px;border-radius:99px;border:1px solid var(--line-strong);background:var(--raised);font:600 14px/18px var(--font-sans);color:var(--ink)}
.m-len.fill{flex:1;justify-content:space-around} .m-len.fill span{flex:1}
.icons{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:12px;margin:12px 0}
.icons figure{margin:0;background:var(--raised);border:1px solid var(--line);border-radius:14px;padding:10px;text-align:center;font:12px/16px var(--font-sans);color:var(--ink-muted)}
.icons .bar{display:flex;align-items:center;gap:6px;font:600 11px/14px var(--font-sans);color:var(--ink-muted);margin-bottom:8px}
.icons .bar i{flex:1;height:4px;border-radius:9px;background:var(--fill)} .icons .bar i.on{background:var(--ink)}
.icons img{width:18px;height:18px;opacity:.45} .icons .big{width:40px;height:40px;opacity:.85;display:block;margin:6px auto}
.m-reportbtn{display:flex;align-items:center;justify-content:center;gap:6px;height:36px;border-radius:12px;border:1px solid var(--line-strong);font:600 13px/16px var(--font-sans);color:var(--ink);margin-top:4px}
.m-reportrow{display:flex;align-items:center;justify-content:space-between;padding:10px 2px 2px;border-top:1px solid var(--line);font:600 13px/16px var(--font-sans);color:var(--ink);margin-top:4px}
</style></head><body>
<h1>User testing 5, round 3: the Practice controls and the report icon</h1>
<p class="lede">Your round-2 notes, drawn again. Being built already: the report row in More, and the faint line under a Tables chart, set in the space already below the chart so it adds no height. Queue an answer under each.</p>''')

# ---------------------------------------------------------------- Practice
w('''<h2 id="p"><span class="num">3</span>Practice: bigger controls, no words until you ask</h2>
<blockquote class="said">This is better, but now I think both the quiz length and the info button controls are too small. Also I don’t want the asks text outside; I want it only showing up once you click the button. Iterate more.</blockquote>
<p>All four drop the “Asks …” line: the ⓘ opens <i>This setup asks</i>, as today’s ? does. The length and the ⓘ are full-size (42pt, the size of Start), next to each other.</p>''')
INFOB = f'<span class="m-info" aria-label="What this setup asks">{INFO}</span>'
LENF = '<span class="m-len"><span>5</span><span class="on">15</span><span>∞</span></span>'
def tray(row, start=True):
    return pr(f'<div class="m-tray"><div style="display:flex;gap:8px;align-items:center">{row}</div>' + ('<span class="m-start" style="flex:none">Start</span>' if start else '') + '</div>')
w(opts(
 opt('R1', 'Length and ⓘ in the tray, Start below', tray(LENF + '<span style="flex:1"></span>' + INFOB),
     ['Today’s length control, full size, beside a full-size ⓘ.', 'Start keeps the full width.', 'One tap to change the length.'],
     ['The tray is two rows tall, about 50pt more over the cards than today.'], rec=True),
 opt('R2', 'One row, no tray', pr(f'<div class="m-float">{INFOB}{LENF}<span class="m-start">Start</span></div>'),
     ['No added height: the same row as today, with the ⓘ at its start.'],
     ['Three controls in one row; Start gets narrower.', 'The ⓘ sits apart from the length, at the far edge.']),
 opt('R3', 'The length fills the tray’s row', tray(LENF.replace('class="m-len"', 'class="m-len fill"') + INFOB),
     ['The biggest targets for 5, 15 and ∞.', 'Reads as one strip: how many, and what it asks.'],
     ['As tall as R1.']),
 opt('R4', 'A full-size length button and the ⓘ', tray('<span class="m-lenbig">15 questions ⌄</span><span style="flex:1"></span>' + INFOB),
     ['Says what the number is.', 'Full-size targets.'],
     ['Two taps to change the length (a menu: 5, 15, Endless).']),
))
w(ask('setup-tray-3', '3 · The Practice controls', [
  ('R1: length and ⓘ in the tray, Start below', '<b>R1</b> · length and ⓘ in the tray, Start below'),
  ('R2: one row, no tray', '<b>R2</b> · one row, no tray'),
  ('R3: the length fills the tray’s row', '<b>R3</b> · the length fills the row'),
  ('R4: a full-size length button and the ⓘ', '<b>R4</b> · a full-size length button')]))

# ---------------------------------------------------------------- icon
w('''<h2 id="i"><span class="num">6</span>Report: the icon in the quiz bar</h2>
<blockquote class="said">For B1, see if there is a better icon that we can use.</blockquote>
<p>Apple’s own symbols (SF Symbols), as the app would draw them, first at the quiz bar’s size and faintness, then large. I left out ⓘ and ? since Practice uses them for something else.</p>''')
ICONS = [('exclamationmark.bubble', 'A speech bubble with !', 'says “tell us something is wrong”', True),
         ('flag', 'A flag', 'last round’s; reads as “flag this”', False),
         ('exclamationmark.circle', 'A circle with !', 'clear, but reads as a warning about the question', False),
         ('text.bubble', 'A speech bubble with lines', 'feedback in general', False),
         ('ladybug', 'A ladybug', 'Apple’s “report a bug”; playful, says bug not mistake', False),
         ('hand.raised', 'A raised hand', '“I have a question / objection”', False),
         ('exclamationmark.triangle', 'A triangle with !', 'reads as an alert; loudest', False)]
cells = ''
for n, t, why, rec in ICONS:
    cells += (f'<figure><div class="bar">✕<i class="on"></i><i class="on"></i><i></i><i></i>3 of 5 <img src="icons/{n}.png" alt=""></div>'
              f'<img class="big" src="icons/{n}.png" alt="{t}"><b style="color:var(--ink)">{t}</b>{" <span class=rec>recommended</span>" if rec else ""}<br>{why}</figure>')
w(f'<div class="icons">{cells}</div>')
w(ask('report-icon', '6a · The icon in the quiz bar', [(f'{n}: {t}', f'<b>{t}</b>') for n, t, _, _ in ICONS]))

# ---------------------------------------------------------------- the line in the opened card
w('''<h2 id="l"><span class="num">6</span>Report: the line at the end of the opened card</h2>
<blockquote class="said">For B2, make the text a little bit shorter and make it noticeable. Because it’s at the bottom of the card it’s fine to make it more noticeable.</blockquote>''')
def tall(foot):
    return ('<div class="ph crop"><div class="m-sheet" style="border-radius:18px;gap:8px">'
            '<div style="font:12px/16px var(--font-sans);color:var(--ink-muted)">Root ' + ar('س م ج') + ' · Form II · muḍāriʿ</div>'
            '<div style="font:600 13px/18px var(--font-sans)">' + BULB + ' Pronoun</div><div style="font:12.5px/18px var(--font-sans)">' + arabic('The ending ـِينَ with تـ is أَنْتِ, you (f).') + '</div>'
            + foot + '</div></div>')
w(opts(
 opt('L1', 'A small outlined button', tall(f'<span class="m-reportbtn">{FLAG.replace("m-svg", "m-svg")} Report a problem</span>'),
     ['Clearly a button; the same family as Full table.', 'Three words.'], ['The most weight of the three.'], rec=True),
 opt('L2', 'A row with a chevron', tall('<div class="m-reportrow"><span>Report a problem</span>' + CHEV + '</div>'),
     ['Reads like a list row: tap to go somewhere.', 'A rule above sets it apart from the tips.'], ['Looks like part of the content at a glance.']),
 opt('L3', 'A shorter line, darker', tall('<div class="m-footlink" style="color:var(--ink);font-weight:600">Wrong? <u>Report it</u></div>'),
     ['Two words and a link.', 'Darker ink than last round.'], ['Still a line of text; the easiest to miss of the three.']),
))
w(ask('report-line', '6a · The line at the end of the opened card', [
  ('L1: a small outlined button, “Report a problem”', '<b>L1</b> · a small outlined button'),
  ('L2: a row with a chevron', '<b>L2</b> · a row with a chevron'),
  ('L3: a shorter, darker line', '<b>L3</b> · a shorter, darker line')]))
w('<p class="muted small">Built by <code>round3.py</code>. Icons rendered from SF Symbols into <code>icons/</code>.</p></body></html>')
open('round3.html', 'w', encoding='utf-8').write('\n'.join(o))
print('round3.html', sum(len(x) for x in o), 'bytes')
