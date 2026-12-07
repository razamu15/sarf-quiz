# Puts the mock-up fragments in parts/ into index.src.html and writes index.html.
import re, pathlib
here = pathlib.Path(__file__).parent
TABS = [("home", "Home", '<path d="M4 11.2L12 4.5l8 6.7M6.5 9.5V19.5h4v-5h3v5h4V9.5"/>'),
        ("practice", "Practice", '<path d="M4 7.5h9M17 7.5h3M4 16.5h3M11 16.5h9"/><circle cx="15" cy="7.5" r="2"/><circle cx="9" cy="16.5" r="2"/>'),
        ("tables", "Tables", '<rect x="3.5" y="4.5" width="17" height="15" rx="2.5"/><path d="M3.5 9.5h17M3.5 14.5h17M9.5 9.5v10M14.5 9.5v10"/>'),
        ("more", "More", '<circle cx="12" cy="12" r="8.5"/><path d="M8.2 12h.01M12 12h.01M15.8 12h.01" stroke-width="2.6"/>')]
def tabbar(match):
    on = match.group(1)
    tabs = "".join('<a class="sq-tab"%s><svg class="sq-icon" viewBox="0 0 24 24" aria-hidden="true">%s</svg>%s</a>'
                   % (' aria-current="page"' if key == on else "", icon, name) for key, name, icon in TABS)
    return '<div class="sq-dock"><nav class="sq-tabbar">%s</nav></div>' % tabs
def part(match):
    path = here / "parts" / (match.group(1) + ".html")
    if not path.exists():
        return '<p class="muted small">(%s is not built yet)</p>' % match.group(1)
    return re.sub(r"<!--tabbar:(\w+)-->", tabbar, path.read_text())
page = re.sub(r"<!--part:([\w-]+)-->", part, (here / "index.src.html").read_text())
(here / "index.html").write_text(page)
print("index.html", len(page), "bytes;", "missing parts:", re.findall(r"\((\S+) is not built yet\)", page))
