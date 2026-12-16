# The "Your pick: F, the Practice tour" section: the tour's steps with editable copy.
# Run inside build.py, which supplies w, esc, night, phone, title, pcard and LINES.

# Each step: key, what it lights, title, line, whether it is new this round. Copy is the owner's edit of 2026-12-16;
# s5 and s6 are new steps drafted from his notes.
COPY = [
    ('s1', 'Nothing: a box in the middle', 'Build your own quiz',
     'Each section allows you to change what you are tested on.', False),
    ('s2', 'The first card', 'What kind of question',
     'Select between multiple choice, writing out a word and others.', False),
    ('s3', 'The second card', 'Which verbs',
     'Then narrow down which type of verbs the quiz should include.', False),
    ('s4', 'The third card, closed', 'Which charts',
     'Now select which parts of a verb you want to test yourself on.', False),
    ('s5', 'The third card, opened', 'Tick more for a wider mix',
     'Each row narrows the quiz. The more you tick, the more kinds of words you’ll be asked about.', True),
    ('s6', 'The ⓘ button', 'What this setup asks',
     'Tap ⓘ to see which parts of the word you’ll be asked, and which stay fixed.', True),
    ('s7', 'The length and Start', 'Then press start',
     'Pick the quiz length and tap Start.', False),
]
DERIVED = ('Which derived nouns', 'Now select which derived nouns of a verb you want to test yourself on.')
TEXT = {k: (t, l) for k, _, t, l, _ in COPY}
COUNT = len(COPY)

def tour_card(key, n, cls='', pos=''):
    t, l = TEXT[key]
    return (f'<div class="pp-scrim blur"></div><div class="pp-callout {cls}" style="{pos}"><div class="pp-ch" data-copy="{key}-title">{t}</div>'
            f'<div class="pp-cl" data-copy="{key}-line">{l}</div><div class="pp-cb"><span>{n} of {COUNT}</span><span class="pp-skip">Skip</span>'
            f'<span class="pp-next">{"Done" if n == COUNT else "Next"}</span></div></div>')
def lit_only(k): return ''.join(pcard(c, cls='lit' if c == k else '') for c in 'qvc')

# The charts card as the tour opens it, scrolled up so it clears the bottom row. The other cards hide their line while one is open.
CHARTS_OPEN = ''.join(
    f'<div class="pp-sub">{row}</div><div class="pp-pills">' + ''.join(f'<span class="pp-chip{" on" if on else ""}">{c}</span>' for c, on in chips) + '</div>'
    for row, chips in [('Tense', [('māḍī', 1), ('muḍāriʿ', 1), ('amr', 0)]), ('Voice', [('maʿrūf', 1), ('majhūl', 0)]),
                       ('Iʿrāb', [('marfūʿ', 1), ('manṣūb', 0), ('majzūm', 0)])])
def lit_float(part):
    """The bottom row above the dim, with everything but `part` (i: the ⓘ; ls: the length and Start) dimmed."""
    def dim(cls, on): return f'class="{cls}{"" if on else " pp-dim"}"'
    return lambda html: (html.replace('class="pp-float"', 'class="pp-float lit"')
                         .replace('class="pp-i"', dim('pp-i', part == 'i'))
                         .replace('class="pp-len"', dim('pp-len', part == 'ls'))
                         .replace('class="pp-start"', dim('pp-start', part == 'ls')))

T = {
    's1': phone(title() + lit_only(None), tour_card('s1', 1, 'mid')),
    's2': phone(title() + lit_only('q'), tour_card('s2', 2, pos='top:214px')),
    's3': phone(title() + lit_only('v'), tour_card('s3', 3, pos='top:309px')),
    's4': phone(title() + lit_only('c'), tour_card('s4', 4, pos='top:auto;bottom:277px')),
    's5': phone(pcard('q', line=False) + pcard('v', line=False) + pcard('c', cls='lit', body=CHARTS_OPEN),
                tour_card('s5', 5, pos='top:auto;bottom:392px')),
    's6': lit_float('i')(phone(title() + lit_only(None), tour_card('s6', 6, pos='top:auto;bottom:104px'))),
    's7': lit_float('ls')(phone(title() + lit_only(None), tour_card('s7', 7, pos='top:auto;bottom:104px'))),
}

def fields(key, t, l, extra=''):
    return (f'<div class="copyf"><label>Title</label><input name="{key}-title" data-for="{key}-title" value="{esc(t)}">'
            f'<label>Line</label><textarea name="{key}-line" data-for="{key}-line">{esc(l)}</textarea>{extra}</div>')
derived_fields = ('<div class="variant"><label>Derived nouns version · title</label>'
                  f'<input name="s4d-title" value="{esc(DERIVED[0])}"><label>Line</label><textarea name="s4d-line">{esc(DERIVED[1])}</textarea>'
                  '<p class="small muted" style="margin:2px 0 0">With Derived nouns there is no step 5: the tour goes from here to the ⓘ.</p></div>')

copy_js = ("event.preventDefault();const f=event.currentTarget,d=Object.fromEntries(new FormData(f));"
           "if(!window.lavish){f.querySelector('.state').textContent='Open this page with lavish to queue answers';return}"
           "window.lavish.queuePrompt('Practice tour copy, round 2:\\n'+JSON.stringify(d,null,1),{tag:'copy',text:'Practice tour copy, round 2',element:f,queueKey:'copy',data:d});"
           "f.querySelector('.state').textContent='Queued';")
live_js = ("<script>document.addEventListener('input',e=>{const k=e.target.dataset&&e.target.dataset.for;if(!k)return;"
           "document.querySelectorAll('[data-copy=\"'+k+'\"]').forEach(n=>n.textContent=e.target.value)});</script>")

w('''<h2 id="f"><span class="num">F</span>Your pick: F, the Practice tour</h2>
<p class="picked"><b>Round 2, from your copy and notes.</b> The third card now has two steps: closed, then opened by the tour with the “tick more” line. The bottom row has two: the ⓘ on its own, then the length and Start. That makes <b>seven steps</b> for most quiz types and <b>six</b> for Derived nouns. Your wording is in every box; steps 5 and 6 are new, and I drafted their copy. Everything is still editable, and the phone updates as you type. Nothing is built yet.</p>
<p class="picked" style="background:var(--fill);border-color:var(--line)"><b>Round 3:</b> on this tour only, everything but the box and the lit part is blurred as well as dimmed, by the pop-ups’ blur (<code>popUpBlur</code>, 4pt). The quiz’s callouts stay dim only.</p>
<p class="slips">Two small fixes to your text, undo them if you meant it: “type of verbs&nbsp;&nbsp;the” lost a double space, and step 7’s “Pick the quiz length questions” became “Pick the quiz length”, since the ⓘ sentence moved to step 6.</p>''')
w(f'<form class="ask" data-lavish-question="copy" onsubmit="{copy_js}" style="max-width:none"><h4>The seven steps</h4><div class="steps3">')
for i, (key, what, t, l, new) in enumerate(COPY):
    w(f'<div><span class="cap"><b>{i + 1} of {COUNT}</b> · {what}{"<span class=newstep>new</span>" if new else ""}</span>{T[key]}'
      f'{fields(key, t, l, derived_fields if key == "s4" else "")}</div>')
w(f'<div><span class="cap"><b>1 of {COUNT}</b> · Night</span>{night(T["s1"])}</div>')
w(f'<div><span class="cap"><b>5 of {COUNT}</b> · Night</span>{night(T["s5"])}</div>')
w('</div><div class="copyf" style="margin-top:14px"><label>Anything else about the steps</label>'
  '<textarea name="notes" placeholder="Order, a step to add or drop, where a box sits, or an answer to the questions below"></textarea></div>'
  '<button type="submit">Queue the copy</button><span class="state" role="status"></span></form>' + live_js)

w('''<h3>Which steps a student gets</h3>
<div class="tablewrap"><table class="sum" style="font-size:13.5px">
<tr><th>Setup when the tour starts</th><th>Steps</th><th>Count</th></tr>
<tr><td>Break down the word, Write the word, Match the meaning</td><td>1 · 2 · 3 · 4 · 5 · 6 · 7</td><td>7</td></tr>
<tr><td>Derived nouns</td><td>1 · 2 · 3 · 4 (derived nouns version) · 6 · 7</td><td>6</td></tr>
<tr><td>More’s <i>Show what a setup asks</i> off (no ⓘ on the row)</td><td>step 6 is left out</td><td>6, or 5 with Derived nouns</td></tr>
</table></div>
<h3>Three things the new steps raise</h3>
<ul>
<li><b>Step 5 opens a card, so what happens after it?</b> <i>My default:</i> leaving step 5 (Next or Skip) closes the card again, so the screen is as it was before the tour. <i>The other way:</i> leave it open, so the student can start ticking straight away, but steps 6 and 7 then sit over a tall open card.</li>
<li><b>Can the student tap the screen during the tour?</b> The quiz’s callouts let taps through the dim. Here a tap could change the quiz type halfway through, and the tour would jump from 7 steps to 6. <i>My default:</i> on Practice the dim takes taps and only the box answers them, so the steps are fixed when the tour starts. <i>The other way:</i> let taps through and work the steps out again after each one, at the cost of a count that can change mid-tour.</li>
<li><b>Step 5 at large text sizes.</b> The open charts card is tall. The box goes on whichever side has more room and scrolls if it doesn’t fit, as the quiz’s does. At the largest sizes the card may need scrolling into view first, which the quiz guide already logs as a future fix.</li>
</ul>
<h3>How it behaves</h3>
<div class="tablewrap"><table class="sum" style="font-size:13.5px">
<tr><td><b>Shows</b></td><td>The first time Practice opens, once the welcome screen has been left. The same debug launch switch that holds back the quiz callouts holds this back too.</td></tr>
<tr><td><b>Ends</b></td><td>At <i>Done</i> on the last step, or at <i>Skip</i> on any step. It’s saved and never shows again.</td></tr>
<tr><td><b>Saved as</b></td><td>A new stored name, <code>guides.practice</code>, next to <code>guides.welcome</code> and <code>guides.quiz.*</code> in <code>GuidesSeen</code>. The debug row <i>Show the guides again</i> forgets it with the rest.</td></tr>
<tr><td><b>Rules it keeps</b></td><td>It reads only the quiz type and the ⓘ setting, never calls <code>draftPlan()</code> (D-34), and only opens and closes a card, which isn’t part of the draft. Still one screen (D-69). The bottom row is unchanged (D-125). No count anywhere (D-102).</td></tr>
</table></div>
<h3>How it gets built (your pick: shared drawing, Practice’s own model)</h3>
<p>The dim, the outline and the box move from <code>Features/Quiz/Guide</code> to <code>DesignSystem/Components/Guide/</code>. The quiz guide’s model and tests stay as they are. Practice gets a small model of its own, where each kind of step is spelled out rather than inferred:</p>
<pre class="small">PracticeGuideStep
  .centered(title, line)                           step 1: the box in the middle
  .pointsAt(PracticeGuideTarget, title, line)      steps 2, 3, 4, 6, 7
  .opens(PracticeCard, title, line)                step 5: opens the card, lights it, closes it after
PracticeGuideTarget = .card(PracticeCard) · .infoButton · .lengthAndStart
PracticeGuideWording.steps(thirdCard: charts | derivedNouns, infoButtonShown: Bool)   → 7, 6 or 5 steps</pre>
<p><b>The blur.</b> The app’s pop-ups blur the whole screen behind them (<code>blurredBehindPopUp</code>), but the tour has to keep one part sharp. So the shared layer draws the Practice screen twice: sharp underneath, and blurred on top with a hole cut where the lit part is. Which guide blurs is said outright, as a setting of each guide: <code>GuideBackdrop.dim</code> for the quiz, <code>.dimAndBlur</code> for Practice. Drawing the screen twice is cheap for a page this size, and since the tour takes the taps (the default above), the top copy never needs to answer a touch.</p>
<p class="small muted">A step that points at nothing has its own case: the quiz layer shows nothing when a step’s target isn’t on screen, and “no target” must not quietly turn into a centred box.</p>
<p><b>Order of work, once the copy is settled:</b> (1) move the drawing to the shared home, with the quiz screen unchanged and its tests passing; (2) <code>PracticeGuide</code>, its wording and their tests, one per row of the table above; (3) anchors, the overlay and the card opening on the Practice screen, plus the stored name; (4) a decision record (D-127) and the Practice screen spec. Cost <span class="cost">Medium</span>.</p>''')
