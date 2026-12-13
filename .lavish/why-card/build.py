import html
def ar(s): return f'<span class="ar" lang="ar">{s}</span>'
SVG='<svg width="{0}" height="{0}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.8.8 1 1.5 1 2.5h6c0-1 .2-1.7 1-2.5A6 6 0 0 0 12 3z"/></svg>'
bulb=SVG.format(17)
def tip(t): return f'<div class="tip">{bulb}<div>{t}</div></div>'
def why(title,body,sub='',btn='<div class="go">Got it</div>'):
    return f'<div class="stage"><div class="why"><h5>{title}</h5>'+(f'<p class="sub">{sub}</p>' if sub else '')+body+btn+'</div></div>'
def box(head,chips,word='',cls='',note=''):
    return f'<div class="box {cls}"><div class="h">{head}</div>'+''.join(f'<div class="c">{c}</div>' for c in chips)+(f'<div class="w" lang="ar">{word}</div>' if word else '')+(f'<div class="n">{note}</div>' if note else '')+'</div>'
def two(a,b): return f'<div class="two">{a}{b}</div>'
def a1(nm,st,w,cls=''): return f'<div class="a1 {cls}"><div><div class="nm">{nm}</div><div class="st">{st}</div></div><div class="w" lang="ar">{w}</div></div>'
def ans(*r): return '<div class="ans">'+''.join(r)+'</div>'
def col(cap,b,pros=()): return f'<div class="col"><p class="cap">{cap}</p>{b}<ul class="pros">'+''.join(f'<li>{p}</li>' for p in pros)+'</ul></div>'
def cols(*c): return '<div class="cols">'+''.join(c)+'</div>'
def ask(key,q,opts,ph='Anything to add'):
    r=''.join(f'<label><input type="radio" name="{key}" value="{html.escape(v,True)}"{" checked" if i==0 else ""}>{l}{"<span class=rec>recommended</span>" if i==0 else ""}</label>' for i,(v,l) in enumerate(opts))
    qj=html.escape(q.replace("'","’"),True)
    js=(f"event.preventDefault();const f=event.currentTarget,d=new FormData(f),c=d.get('{key}'),n=(d.get('note')||'').trim();"
        f"window.lavish.queuePrompt('{qj} → '+c+(n?'. Note: '+n:''),{{tag:'choice',text:'{qj}: '+c,element:f,queueKey:'{key}',data:{{question:'{key}',answer:c,note:n}}}});f.querySelector('.state').textContent='Queued: '+c;")
    return f'<form class="ask" data-lavish-question="{key}" onsubmit="{js}"><h4>{q}</h4>{r}<textarea name="note" aria-label="Note" placeholder="{ph}"></textarea><button type="submit">Queue this answer</button><span class="state" role="status"></span></form>'
DECIDED={
 'table':'B · always the marfūʿ table for هُنَّ and أَنْتُنَّ, no switch, with one line that looks a little different and says the word is the same in all three.',
 'label':'Explain',
 'halfright':'A · one list, each right answer with its word.',
 'form':'A · build the word, dashed and labelled.',
 'tablecard':'B · both at once, stacked. On a phone too short for both, such as an iPhone SE, it falls back to one at a time.',
 'tablewhen':'the pronoun rows: Pronoun, Gender, Person, Number.',
 'present':'always marfūʿ.',
 'noword':'say why, in the box.'}
_ask=ask
def ask(key,q,opts,ph='Anything to add'):
    if key not in DECIDED: return _ask(key,q,opts,ph)
    import re
    t=re.sub('([\u0600-\u06ff]+)',lambda m:ar(m.group(1)),DECIDED[key])
    return f'<div class="finding"><b>Decided: {q}</b>{t}</div>'
def shot(n,cap,top,h):
    # a crop of one of his pictures: top and height as a share of its 2000px
    return f'<figure class="yours"><figcaption>{cap}</figcaption><div class="crop" style="aspect-ratio:921/{h}"><img src="shots/{n}.jpg" alt="{html.escape(cap)}" style="margin-top:{-top/921*100:.2f}%"></div></figure>'

P=['هُوَ','هُمَا','هُمْ','هِيَ','هُمَا','هُنَّ','أَنْتَ','أَنْتُمَا','أَنْتُمْ','أَنْتِ','أَنْتُمَا','أَنْتُنَّ','أَنَا',None,'نَحْنُ']
H={'raf':'يُحَلَّى يُحَلَّيَانِ يُحَلَّوْنَ تُحَلَّى تُحَلَّيَانِ يُحَلَّيْنَ تُحَلَّى تُحَلَّيَانِ تُحَلَّوْنَ تُحَلَّيْنَ تُحَلَّيَانِ تُحَلَّيْنَ أُحَلَّى - نُحَلَّى'.split(),
 'nasb':'يُحَلَّى يُحَلَّيَا يُحَلَّوْا تُحَلَّى تُحَلَّيَا يُحَلَّيْنَ تُحَلَّى تُحَلَّيَا تُحَلَّوْا تُحَلَّيْ تُحَلَّيَا تُحَلَّيْنَ أُحَلَّى - نُحَلَّى'.split(),
 'jazm':'يُحَلَّ يُحَلَّيَا يُحَلَّوْا تُحَلَّ تُحَلَّيَا يُحَلَّيْنَ تُحَلَّ تُحَلَّيَا تُحَلَّوْا تُحَلَّيْ تُحَلَّيَا تُحَلَّيْنَ أُحَلَّ - نُحَلَّ'.split()}
N='يَنْصُرُ يَنْصُرَانِ يَنْصُرُونَ تَنْصُرُ تَنْصُرَانِ يَنْصُرْنَ تَنْصُرُ تَنْصُرَانِ تَنْصُرُونَ تَنْصُرِينَ تَنْصُرَانِ تَنْصُرْنَ أَنْصُرُ - نَنْصُرُ'.split()
def grid(words,hit):
    rows=''
    for r in range(5):
        side=['3rd m','3rd f','2nd m','2nd f','1st'][r]
        tds=''.join('<td></td>' if P[r*3+c] is None else f'<td class="{"hit" if words[r*3+c]==hit else ""}"><span class="p">{P[r*3+c]}</span><span class="v">{words[r*3+c]}</span></td>' for c in range(3))
        rows+=f'<tr><td class="side" dir="ltr">{side}</td>{tds}</tr>'
    return f'<div class="grid"><table lang="ar"><colgroup><col style="width:38px"><col><col><col></colgroup><tr><th class="side"></th><th>مُفْرَد</th><th>مُثَنًّى</th><th>جَمْع</th></tr>{rows}</table></div>'

o=[]
w=o.append
w('''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>The Why? card: findings and options</title><link rel="stylesheet" href="page.css"></head><body>
<h1>The Why? card: what I found, and options</h1>
<p class="lede">Your six notes, traced in the code and replayed on your four words with the app’s own engine and word list (687 roots). No app code has changed. Every Arabic word in the mock-ups came from the engine.</p>'''.replace('687','2,719'))
w(f'''<table class="t"><tr><th>Your note</th><th>Short answer</th><th></th></tr>
<tr><td><a href="#n1">1 · Mabnī word, majzūm table</a></td><td>The table opens on the chart the word was picked from, and a mabnī word is the same in all three. <b>The same picture also shows a grading bug: your “marfūʿ” was right and was marked wrong.</b></td><td><span class="tag bug">bug</span></td></tr>
<tr><td><a href="#n2">2 · The “Why?” label</a></td><td>Five labels drawn at real size. I’d pick <b>Explain</b>.</td><td><span class="tag ask">your call</span></td></tr>
<tr><td><a href="#n3">3 · Two right answers, one picked</a></td><td>The card never says “both”, and in this case it <b>never</b> shows a word, on any row.</td><td><span class="tag ask">your call</span></td></tr>
<tr><td><a href="#n4">4 · Wrong form picked</a></td><td><b>Confirmed.</b> Both words show when the verb is listed in both forms. Otherwise (about 2 in 3 wrong picks) there is no word, and the card doesn’t say why.</td><td><span class="tag ask">your call</span></td></tr>
<tr><td><a href="#n5">5 · Table from the card, several pronouns</a></td><td>Both versions are drawn as a phone you can tap. Stacking leaves the card about 130pt on an iPhone 17 Pro and nothing on an SE.</td><td><span class="tag ask">your call</span></td></tr>
<tr><td><a href="#n6">6 · No māḍī against muḍāriʿ</a></td><td>A known gap: a present needs an iʿrāb and a past has none, so the app shows nothing. It happens <b>every time</b> present is picked for a past.</td><td><span class="tag bug">gap</span></td></tr></table>
<p class="small muted">Your phone has a build from before round 3 (its sheet still says “Drag up to see why”). I checked the latest code: all six are still there.</p>''')

# 1
w(f'''<h2 id="n1"><span class="num">1</span>The word is mabnī but the table says majzūm</h2>
<div class="split">{shot(4,'Your picture: marfūʿ crossed out, table majzūm',540,850)}<div class="grow">
<div class="finding"><b>Why the table says majzūm</b>The quiz picked {ar('تُحَلَّيْنَ')} as {ar('أَنْتُنَّ')} out of the majzūm chart, and <i>Full table</i> opens the chart the word was picked from. For {ar('هُنَّ')} and {ar('أَنْتُنَّ')} the word is identical in marfūʿ, manṣūb and majzūm, so which chart it came from is chance. Two times out of three the heading contradicts “mabnī”.</div>
<div class="finding bug"><b>The bigger problem: your answer was right</b>{ar('تُحَلَّيْنَ')} is also {ar('أَنْتِ')}, marfūʿ. You can’t tell the two apart from the card, yet you were marked wrong. The row only looks at the chart the word was picked from, and in the majzūm chart {ar('أَنْتِ')} is {ar('تُحَلَّيْ')}. <b>The same letters drawn from the marfūʿ chart accept both answers</b>, which is what happened in your {ar('تُحَاجَيْنَ')} picture. It also explains the missing Why? button there: the card had nothing true to say.</div>
</div></div>
<h3>How far the grading bug reaches</h3>
<table class="t"><tr><th>What collides</th><th>Example</th><th>Accepted today</th><th>Should be</th></tr>
<tr><td>{ar('أَنْتُنَّ')} / {ar('هُنَّ')} against a marfūʿ word</td><td>{ar('تُحَلَّيْنَ')}, {ar('يَدْعُونَ')}</td><td>mabnī only, if drawn from manṣūb or majzūm</td><td>marfūʿ + mabnī</td></tr>
<tr><td>{ar('أَنْتِ')} against {ar('هِيَ')} / {ar('أَنْتَ')}</td><td>{ar('تُسَامِي')}</td><td>marfūʿ only, <i>or</i> manṣūb + majzūm, depending on the draw</td><td>all three, and all three pronouns</td></tr></table>
<p>Only nāqiṣ verbs are affected: about <b>9 in 100</b> of their muḍāriʿ words (3,712 in all), and none of any other verb type. The Pronoun, Gender, Person and Number rows miss the same readings. The first kind was already noted in the code as a future fix; the second was not.</p>''')

W1='تُحَلَّيْنَ'; W2='تُحَلَّيْ'
def cell(x,cls): return f'<td class="{cls}"><span class="ar">{x}</span></td>'
w(f'''<h3 id="how">What the code change is (your question)</h3>
<p>Today, to decide the right answers for a word, the app asks “who else is spelled like this?” in <b>the one table it was picked from</b>. It also checks the tables of <i>other tenses</i>, which is how {ar('تَكَاتَبُوا')} counts as both past and command. What it skips is <b>the same tense in another iʿrāb</b>. The fix is to check those too.</p>
<div class="split"><div class="grow"><p class="cap"><b>Today</b> · {ar(W1)} picked from the majzūm table</p><table class="t look"><tr><th></th><th>marfūʿ</th><th>manṣūb</th><th>majzūm</th></tr>
<tr><td>{ar('أَنْتِ')}</td>{cell(W1,'skip')}{cell(W2,'skip')}{cell(W2,'seen')}</tr><tr><td>{ar('أَنْتُنَّ')}</td>{cell(W1,'skip')}{cell(W1,'skip')}{cell(W1,'seen match')}</tr></table><p class="small muted">One match. Right: mabnī.</p></div>
<div class="grow"><p class="cap"><b>After</b> · every iʿrāb in the quiz is checked</p><table class="t look"><tr><th></th><th>marfūʿ</th><th>manṣūb</th><th>majzūm</th></tr>
<tr><td>{ar('أَنْتِ')}</td>{cell(W1,'seen match')}{cell(W2,'seen')}{cell(W2,'seen')}</tr><tr><td>{ar('أَنْتُنَّ')}</td>{cell(W1,'seen match')}{cell(W1,'seen match')}{cell(W1,'seen match')}</tr></table><p class="small muted">Two pronouns match. Right: marfūʿ + mabnī.</p></div></div>
<table class="t"><tr><th>Part of the app</th><th>What changes</th></tr>
<tr><td><b>Finding a word’s readings</b><br><code>ParseAxisRule+Row.swift</code></td><td>The real change, in one file. Each row now works out its matches in its own way. I’d have them all read <b>one shared list</b>: every (iʿrāb, voice, pronoun) that spells this word. The rows then can’t disagree with each other.</td></tr>
<tr><td><b>Grading</b> · <code>grade()</code></td><td>Nothing. It compares your picks with the right chips, and it gets the corrected chips.</td></tr>
<tr><td><b>The meanings on the answer card</b></td><td>Nothing. They are built from the right chips, so the missing meaning appears by itself.</td></tr>
<tr><td><b>The half-right card you chose</b> (3)</td><td>Uses the same list: it needs each right answer with its pronoun and word. So this is mostly work that card needs anyway.</td></tr>
<tr><td><b>Full table</b></td><td>{ar(W1)}: nothing more, since your marfūʿ table lights {ar('أَنْتِ')} and {ar('أَنْتُنَّ')} together. {ar('تُسَامِي')}: one table can’t show all three pronouns, so it gets the same kind of line: “{ar('أَنْتِ')} is {ar('تُسَامِي')} in manṣūb and majzūm.”</td></tr>
<tr><td><b>Tips</b></td><td>One new tip, for {ar('تُسَامِي')}. {ar(W1)} already has one.</td></tr>
<tr><td><b>Saved answers, the engine, how words are picked</b></td><td>Nothing. Past answers keep their old marks.</td></tr>
<tr><td><b>Tests</b></td><td>A check over all 459,900 muḍāriʿ words that only the 3,712 affected ones change. The comparison with the web prototype records the difference as known.</td></tr></table>
<p><b>Size:</b> small, and low risk. <b>What a student notices:</b> these words ask for more. {ar('تُسَامِي')} needs three iʿrābs <i>and</i> three pronouns to be fully right. Only the iʿrābs ticked for that quiz count, as today.</p>
<p><b>How the other two compare:</b> <i>Stop asking these words</i> needs the same search, then a filter on which words are picked and how many the quiz says it has, so it is more work. <i>Fix marfūʿ with mabnī only</i> is the same code with a limit added, so it saves nothing. I still recommend the first.</p>''')
w(ask('grading','1a · How should a word with readings in several charts be graded?',[
 ('Every reading is right and all must be picked',f'<b>Every reading, all picked.</b> {ar("تُحَلَّيْنَ")} wants marfūʿ + mabnī; {ar("تُسَامِي")} wants marfūʿ, manṣūb and majzūm. This is already your rule for {ar("تَنْصُرُ")} (she and you).'),
 ('Stop drawing these words','<b>Stop asking these words.</b> The quiz never shows them when the row is asked. Simpler for students, but they never learn that the two look alike.'),
 ('Fix only marfūʿ with mabnī',f'<b>Fix marfūʿ with mabnī only.</b> {ar("تُحَلَّيْنَ")} is fixed; {ar("تُسَامِي")} stays as it is, so a right answer there can still be marked wrong.')]))
w(f'''<h3>What the table should show for a mabnī word</h3>
<div class="cols"><div class="col" style="flex-basis:380px"><p class="cap"><b>A · A switch for the iʿrāb</b> · tap it: most cells change, the green one for {ar('أَنْتُنَّ')} doesn’t. That is what mabnī means.</p>
<div class="stage"><div class="panel" id="moodpanel"><div class="grabber"></div><div class="hd">{ar('حَلَّى يُحَلِّي')} · Form II · muḍāriʿ · majhūl</div>
<div class="seg" role="group" aria-label="Iʿrāb"><button type="button" data-m="raf" aria-pressed="true">marfūʿ</button><button type="button" data-m="nasb" aria-pressed="false">manṣūb</button><button type="button" data-m="jazm" aria-pressed="false">majzūm</button></div>
{''.join(f'<div data-g="{m}"{"" if m=="raf" else " hidden"}>{grid(H[m],"تُحَلَّيْنَ")}</div>' for m in H)}</div></div>
<ul class="pros"><li>In marfūʿ it also lights {ar('أَنْتِ')}, so it shows why both answers are right.</li><li>Useful for every muḍāriʿ. A muʿrab word opens on its own iʿrāb; a mabnī one opens on marfūʿ.</li><li>The bigger change of the two: the table peek is shared with Results and History.</li></ul></div>
<div class="col"><p class="cap"><b>B · Always the marfūʿ table, with a line</b></p><div class="stage"><div class="panel"><div class="grabber"></div><div class="hd">{ar('حَلَّى يُحَلِّي')} · Form II · muḍāriʿ · majhūl</div><div class="hd">{ar('أَنْتُنَّ')} is mabnī: {ar('تُحَلَّيْنَ')} in marfūʿ, manṣūb and majzūm.</div>{grid(H['raf'],'تُحَلَّيْنَ')}</div></div><ul class="pros"><li>Small change, and true.</li><li>Tells, where A shows.</li></ul></div></div>''')
w(ask('table','1b · What should Full table show for a mabnī word?',[('A: a switch for the iʿrāb','<b>A</b> · a marfūʿ / manṣūb / majzūm switch'),('B: the marfūʿ table with a line','<b>B</b> · the marfūʿ table and one line')]))

# 2
def chip(t,note): return f'<div class="chipcase"><div class="ln"><span class="rowname">Tense</span><span class="gold">{SVG.format(14)} {t}</span><span class="x">✕</span></div>{note}</div>'
w('''<h2 id="n2"><span class="num">2</span>The “Why?” label</h2>
<p>The button opens a card that compares your answer with the right one and gives a rule. The current build also has a gold <b>See why</b> tab on the bottom sheet, so a missed card now has two “why” buttons that open different things. That is a good reason to rename this one.</p>'''
 '<div class="chiprow">'+chip('Explain','one word, says what it does')+chip('My mistake','closest to your idea')+chip('Compare','doesn’t fit a half-right row')+chip('What’s wrong?','clear, the longest')+chip('Why?','today')+'</div>'
 '<p class="small muted">“My mistake” is also how people say sorry in English, so it can read oddly on a button. All five fit beside the row name. The setting <i>Why? buttons</i> and the first-quiz guide’s “Tap Why? to see the mistake” would change with it.</p>')
w(ask('label','2 · What should the button say?',[(x,x) for x in ['Explain','My mistake','Compare','What’s wrong?','Why? (no change)']],'Or your own words'))

# 3
w(f'''<h2 id="n3"><span class="num">3</span>Two answers are right and you picked one</h2>
<div class="split">{shot(2,'Your picture: marfūʿ on both sides',600,860)}{shot(3,'Your picture: manṣūb on both sides',600,860)}<div class="grow"><div class="finding"><b>Why it reads as a contradiction</b>The card has one layout, “You picked” against “It is”, built for a wrong pick. With a right pick it prints your answer on both sides and leaves you to spot the extra line. “Both are right” is only inside the tip.</div>
<div class="finding"><b>Why there is no verb</b>The card draws the word your <i>wrong</i> pick would have made. Here nothing you picked was wrong, so there is no word to draw. I tested about 7,000 half-right answers, on every row that can have two: <b>none</b> showed a word. For iʿrāb there is a second reason: the two words are spelled the same, so drawing them bare would show twins.</div></div></div>
<h3>A · One list of the right answers, each with the word where it belongs</h3>
<p>Two identical words need something beside them to tell them apart. For marfūʿ and manṣūb that is the particle in front. For marfūʿ and mabnī it is the pronoun.</p>''')
t3='In a nāqiṣ verb ending in alif, the alif takes no fatḥa, so marfūʿ and manṣūb are written the same.'
ro=lambda p,x:f'<span class="p">{p}</span> {x}'
w(cols(
 col('<b>Your picture 3</b>, redrawn',why('Iʿrāb',ans(a1('marfūʿ','＋ you missed this','يُدَلَّى','missed'),a1('manṣūb','✓ you picked this',ro('لَنْ','يُدَلَّى')))+tip(t3),'Both are right. You found one of the two.'),['The line under the title answers “I picked a right one, why is it wrong?”','Nothing is called a wrong pick.']),
 col('<b>Your picture 2</b>, redrawn',why('Iʿrāb',ans(a1('marfūʿ','✓ you picked this',ro('أَنْتِ','تُحَاجَيْنَ')),a1('mabnī','＋ you missed this',ro('أَنْتُنَّ','تُحَاجَيْنَ'),'missed'))+tip(f'The nūn can be the marfūʿ ending of {ar("أَنْتِ")} or the nūn of {ar("أَنْتُنَّ")}. After {ar("لَنْ")} they part: {ar("لَنْ تُحَاجَيْ")} and {ar("لَنْ تُحَاجَيْنَ")}.'),'Both are right. You found one of the two.'),['The pronoun shows there are two words here.','The rewritten tip shows why one is mabnī.']),
 col('<b>The same list on Pronoun</b>',why('Pronoun',ans(a1('she','✓ you picked this',ro('هِيَ','تَنْصُرُ')),a1('you (m)','＋ you missed this',ro('أَنْتَ','تَنْصُرُ'),'missed')),'Both are right. You found one of the two.'),['One layout for every row that takes more than one answer.','With three right: “All three are right. You found two.”'])))
w('<h3>Two other ways</h3>')
w(cols(
 col('<b>B · Keep the two columns, change the headings</b>',why('Iʿrāb',two(box('You picked 1 of 2',['manṣūb'+ar('مَنْصُوب')],ro('<span class="s">لَنْ</span>','يُدَلَّى')),box('Both are right',['marfūʿ'+ar('مَرْفُوع'),'manṣūb'+ar('مَنْصُوب')],'','r'))+tip(t3)),['Smallest change.','The right-hand box has room for one word, not two, and your answer still appears twice.']),
 col('<b>C · A, plus the iʿrāb that isn’t right</b>',why('Iʿrāb',ans(a1('marfūʿ','＋ you missed this','يُدَلَّى','missed'),a1('manṣūb','✓ you picked this',ro('لَنْ','يُدَلَّى')),a1('majzūm','this one does change',ro('لَمْ','يُدَلَّ'),'off'))+tip(t3),'Both are right. You found one of the two.'),['Shows the contrast: majzūm drops the alif.','Teaches the most, but a third row can read as a third answer.'])))
w(ask('halfright','3 · Which card for a half-right answer?',[('A: one list, each answer with its word','<b>A</b> · one list, each right answer with its word'),('C: A plus the iʿrāb that is not right','<b>C</b> · A, plus the contrasting iʿrāb'),('B: two columns with new headings','<b>B</b> · two columns, new headings')]))
w(f'<p class="small muted">A wrong pick keeps today’s two columns and gains the particle: “You picked manṣūb {ar("لَنْ يَكْتُبَ")}, it is marfūʿ {ar("يَكْتُبُ")}”. The particles {ar("لَنْ")} and {ar("لَمْ")} are already in the app, used by <i>Match the meaning</i>.</p>')

# 4
w(f'''<h2 id="n4"><span class="num">4</span>The wrong form picked</h2>
<div class="finding"><b>Your statement is right</b>When the verb is in the app’s list in both forms, the card shows both words. In your first picture Form III was picked for {ar('نَوَّلْنَ')}. {ar('نول')} has a Form III, so that row’s own Why? would show {ar('نَاوَلْنَ')} beside it. When the verb isn’t listed in the other form, the card shows the two form names and the tip, with no word and no reason. Across the word list that is <b>67 in 100</b> wrong picks.</div>
<p>One caution on the wording: the app knows which forms are in <i>its list</i>. That isn’t proof the verb never takes the form, so the card shouldn’t claim that.</p>''')
iii='III'+ar('فَاعَلَ'); ii='II'+ar('فَعَّلَ')
ft=tip('A shadda on the middle root letter means Form II. An alif after the first root letter means Form III.')
w(cols(
 col('<b>Today, verb listed in both</b>',why('Form',two(box('You picked',[iii],'نَ<span class="s">اوَ</span>لْنَ'),box('It is',[ii],'نَ<span class="g">وَّ</span>لْنَ','r'))+ft),['No change here.']),
 col(f'<b>A · Build the word anyway, marked</b> · {ar("دلو")} has no Form III in the list',why('Form',two(box('It would be',[iii],'يُدَ<span class="s">الَ</span>ى','ghost','not a form we list for this verb'),box('It is',[ii],'يُدَ<span class="g">لَّ</span>ى','r'))+ft),['You see what the form does to <i>this</i> verb.','Dashed and labelled, so it doesn’t pass for a real verb.','The engine can build 96 in 100. For the rest, and for Form I (whose vowels can’t be guessed), it falls back to C.']),
 col('<b>B · Show both patterns instead</b>',why('Form',two(box('You picked',[iii],'يُفَ<span class="s">اعَ</span>لُ','','the pattern'),box('It is',[ii],'يُفَ<span class="g">عَّ</span>لُ','r','the pattern'))+tip('This verb has no Form III in our list, so here are the two patterns.')),['Never shows an invented word.','Loses the verb on the card, and a weak verb looks unlike its pattern.']),
 col('<b>C · Only say it</b>',why('Form',two(box('You picked',[iii],'','','not a form we list for this verb'),box('It is',[ii],'يُدَلَّى','r'))+ft),['Smallest change, always true.','Nothing to compare.'])))
w(ask('form','4 · When the verb isn’t listed in the form you picked?',[('A: build the word and mark it','<b>A</b> · build the word, dashed and labelled'),('B: show both patterns','<b>B</b> · show the two patterns'),('C: only say it','<b>C</b> · only say it isn’t listed')]))

# 5
def phone(cls,label):
    return f'''<div class="col" style="flex-basis:340px"><p class="cap">{label}</p><div class="ph {cls}"><div class="bar">9:41</div><div class="qcard" lang="ar">تَنْصُرُ</div>
<div class="why"><h5 class="full">Pronoun</h5><p class="sub full">Both are right. You found one of the two.</p><div class="full">{ans(a1('she','✓ you picked this',ro('هِيَ','تَنْصُرُ')),a1('you (m)','＋ you missed this',ro('أَنْتَ','تَنْصُرُ'),'missed'))}</div>
<button type="button" class="ghostbtn full" data-open>See the full table</button><button type="button" class="go full">Got it</button>
<div class="compact"><span>Pronoun</span><span class="g">✓ she {ar('هِيَ')}</span><span class="g">＋ you (m) {ar('أَنْتَ')}</span></div></div>
<div class="panel"><div class="grabber"></div><div class="hd">{ar('نَصَرَ يَنْصُرُ')} · Form I · muḍāriʿ · maʿrūf · marfūʿ</div>{grid(N,'تَنْصُرُ')}<button type="button" class="go" data-close>Back</button></div></div>'''
w('''<h2 id="n5"><span class="num">5</span>The full table, from the card</h2>
<p>Tap <b>See the full table</b> in each phone, then <b>Back</b>. Both are drawn at the size of an iPhone 17 Pro, with the table at the size it has in the app.</p><div class="cols">'''
 +phone('one','<b>A · One at a time</b> · the table takes the card’s place; Back or a drag down returns to the card')+'<ul class="pros"><li>Works on every phone size.</li><li>Little is lost: the card already lists both answers with their words, and the table lights both cells.</li></ul></div>'
 +phone('stack','<b>B · Both at once</b> · the card shrinks to a strip above the table')+'<ul class="pros"><li>The answers stay in view over the table.</li><li>Only a strip fits: about 130pt on this phone. On an iPhone SE the table alone fills the screen, so it would have to fall back to A.</li><li>Two layers to close, and a second layout of the card to build and keep.</li></ul></div></div>')
w(ask('tablecard','5a · How should the table open from the card?',[('A: one at a time','<b>A</b> · one at a time'),('B: both at once, stacked','<b>B</b> · stacked'),('No table button on the card','<b>Neither</b> · the sheet’s own <i>Full table</i> is enough')]))
w(ask('tablewhen','5b · Which cards get the table button?',[('When a pronoun was missed (Pronoun, Gender, Person, Number)','<b>The rows about the pronoun</b>: Pronoun, Gender, Person, Number. The table answers those.'),('Every explanation card','<b>Every card</b>. Consistent, but for Tense or Form the table doesn’t hold your wrong pick.')]))

# 6
w(f'''<h2 id="n6"><span class="num">6</span>No māḍī against muḍāriʿ</h2>
<div class="split">{shot(1,'Your picture: no words under the labels',640,780)}<div class="grow"><div class="finding"><b>Why</b>The card changes only the thing you got wrong. Turning a past into a present also needs an iʿrāb, a past has none, and nobody had decided which to use. So it draws nothing, <b>every time</b> present is picked for a past. The other way round (past picked for a present) always works.</div>
<div class="finding"><b>Your word didn’t even need the choice</b>{ar('نَوَّلْنَ')} is {ar('هُنَّ')}, and its present is {ar('يُنَوِّلْنَ')} in all three.</div></div></div>''')
w(cols(
 col('<b>Your picture</b>, with the word',why('Tense',two(box('You picked',['present'+ar('مُضَارِع')],'<span class="s">يُ</span>نَ<span class="s">وِّ</span>لْنَ'),box('It is',['past'+ar('مَاضٍ')],'نَ<span class="g">وَّ</span>لْنَ','r'))+tip(f'If one of {ar("أ ن ي ت")} is in front of the root, the verb is a muḍāriʿ.<br>{ar("نَصَرَ · يَنْصُرُ")}')),['The prefix the tip talks about is now on screen, in red.','The example sits on its own line. Today it can break in two, as in your picture.']),
 col('<b>Where no word can exist</b>, say so',why('Tense',two(box('You picked',['command'+ar('أَمْر')],'','','there is no command for '+ar('هُنَّ')),box('It is',['past'+ar('مَاضٍ')],'نَوَّلْنَ','r'))+tip('A command is only for “you”.')),['Today this is blank too, for about 8 in 10 “command” picks.','Same for an iʿrāb picked on a past (“a past has no iʿrāb”) and mabnī picked on a muʿrab word.'])))
w(ask('present','6a · Which present should the card show?',[('Always marfūʿ',f'<b>Always marfūʿ</b>: {ar("يَكْتُبُ")}. It is how the app already names every verb ({ar("كَتَبَ يَكْتُبُ")}).'),('The iʿrāb picked in the same card, else marfūʿ',f'<b>The iʿrāb you picked on the same card</b>: picked majzūm, see {ar("لَمْ يَكْتُبْ")}. Closer to what you were thinking, but it mixes two mistakes in one card.')]))
w(ask('noword','6b · When your pick can’t make a word?',[('Say why, in the box','<b>Say why</b>, in one short line in the box'),('Leave it blank as today','<b>Leave it blank</b>, as today')]))

w(f'''<h2 id="also"><span class="num">+</span>Also noticed</h2>
<ul><li><b>The Form tip doesn’t answer the pick.</b> For Form III picked on {ar('نَوَّلْنَ')} it explains Form II against Form V. The tip goes by the word, not by what you picked. The mock-ups above use a reworded one; a full set of form tips would be its own piece of work.</li>
<li><b>The web prototype has the same grading bug.</b> I’d fix it in iOS and record the difference, since the prototype is no longer what ships.</li>
<li><b>Old answers stay as they were graded.</b> A fix changes new answers only, so stats keep a few wrong misses.</li></ul>
<h2 id="order"><span class="num">→</span>If you take the recommendations, I’d build in this order</h2>
<ol><li><b>The grading fix</b> (1a), first and on its own: it marks right answers wrong today.</li><li><b>Words in the card</b> (6a, 6b, 4): every pick gives a word or a reason, never a blank.</li><li><b>The half-right card</b> (3) and <b>the label</b> (2).</li><li><b>The iʿrāb switch</b> (1b), then <b>the table from the card</b> (5), which uses it.</li></ol>
<p class="muted">Only 1a is left. Queue it, then press Send. You can also click anything on the page to comment on it.</p>
<script>
document.querySelectorAll('#moodpanel .seg button').forEach(b=>b.onclick=()=>{{const p=b.closest('.panel');p.querySelectorAll('.seg button').forEach(x=>x.setAttribute('aria-pressed',x===b));p.querySelectorAll('[data-g]').forEach(g=>g.hidden=g.dataset.g!==b.dataset.m)}});
document.querySelectorAll('[data-open]').forEach(b=>b.onclick=()=>b.closest('.ph').classList.add('open'));
document.querySelectorAll('[data-close]').forEach(b=>b.onclick=()=>b.closest('.ph').classList.remove('open'));
</script></body></html>''')
open('index.html','w',encoding='utf-8').write('\n'.join(o))
