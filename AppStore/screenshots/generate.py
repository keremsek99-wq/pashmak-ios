#!/usr/bin/env python3
"""Store screenshots (1320x2868, the 6.9-inch slot) in English, German, Turkish, Russian, Spanish and French.

Takes the simulator captures that scripts/screenshots.sh writes to shots/store/ (branch shots/latest),
frames each one under a headline and writes AppStore/screenshots/<lang>/<n>-<screen>.png.
Each language uses the app's own captures in that language (shots/store/<lang>-<screen>.png).
Renders SVG with rsvg-convert; needs Pashmak/Fonts/*.ttf in ~/.fonts and the Lora font for Cyrillic.
Usage: python3 AppStore/screenshots/generate.py <folder with <lang>-*.png for every language below>
"""
import base64, os, subprocess, sys
from PIL import ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 1320, 2868
KAOLIN, INK, INK2, LAPIS, LAPIS2, SAFFRON = "#F2F0EA", "#13254A", "#4A5470", "#1E3A6E", "#DCD6C6", "#E0A526"

SCREENS = ["firstword", "build", "card", "meet", "home", "line", "namecard"]
HEAD = {
 "en": ["Read your first|Persian word in a minute", "Join the letters,|tile by tile", "Written and spoken,|side by side",
        "Every letter|in all its forms", "No streaks. Tiles fade,|then shine again", "Finish each unit|with a real sentence",
        "Your name in Persian,|ready to share"],
 "de": ["Dein erstes persisches|Wort in einer Minute", "Buchstaben verbinden,|Kachel für Kachel", "Schrift und Alltag|nebeneinander",
        "Jeder Buchstabe|in allen Formen", "Keine Serien. Kacheln|verblassen, glänzen wieder", "Jede Lektion endet|mit einem echten Satz",
        "Dein Name auf Persisch,|bereit zum Teilen"],
 "tr": ["İlk Farsça kelimeni|bir dakikada oku", "Harfleri karo karo|birleştir", "Yazı ve konuşma|yan yana",
        "Her harf,|bütün biçimleriyle", "Seri yok. Karolar solar,|sonra yine parlar", "Her ünite gerçek|bir cümleyle biter",
        "Adın Farsça,|paylaşmaya hazır"],
 "ru": ["Первое персидское|слово за минуту", "Соединяйте буквы|плитка за плиткой", "Письменный и разговорный|рядом",
        "Каждая буква|во всех формах", "Без серий: плитки тускнеют|и снова блестят", "Каждый раздел —|настоящая фраза",
        "Ваше имя по-персидски,|чтобы поделиться"],
 "es": ["Tu primera palabra|persa en un minuto", "Une las letras,|azulejo a azulejo", "Escrito y hablado,|lado a lado",
        "Cada letra|en todas sus formas", "Sin rachas. Los azulejos|pierden brillo y vuelven", "Cada unidad termina|con una frase real",
        "Tu nombre en persa,|listo para compartir"],
 "fr": ["Ton premier mot persan|en une minute", "Assemble les lettres,|carreau par carreau", "L'écrit et l'oral,|côte à côte",
        "Chaque lettre|sous toutes ses formes", "Aucune série. Les carreaux|pâlissent, puis brillent", "Chaque unité finit|sur une vraie phrase",
        "Ton prénom en persan,|prêt à partager"],
}
CAPTURE_LANG = {lang: lang for lang in HEAD}

def esc(t):
    return t.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def pattern():
    out = []
    for y in range(0, 620, 110):
        for x in range(0, W + 110, 110):
            cx = x + (55 if (y // 110) % 2 else 0)
            out.append(f'<path d="M{cx} {y-20} L{cx+20} {y} L{cx} {y+20} L{cx-20} {y} Z" fill="none" stroke="{LAPIS2}" stroke-width="2.5"/>')
    return "".join(out)

ROOT = os.path.dirname(os.path.dirname(HERE))
MAX_LINE = 1180

def font_file(lang):
    if lang == "ru":
        return subprocess.run(["fc-match", "-f", "%{file}", "Lora:bold"], capture_output=True, text=True).stdout.strip()
    return os.path.join(ROOT, "Pashmak", "Fonts", "DMSerifDisplay-Regular.ttf")

def fitted_size(lines, lang, start):
    """Largest size up to `start` at which every line fits the canvas width."""
    path = font_file(lang)
    size = start
    while size > 60:
        face = ImageFont.truetype(path, size)
        if lang == "ru":
            face.set_variation_by_axes([700])
        if max(face.getlength(l) for l in lines) <= MAX_LINE:
            return size
        size -= 2
    return size

def frame(png, headline, lang):
    data = base64.b64encode(open(png, "rb").read()).decode()
    font = "Lora" if lang == "ru" else "DM Serif Display"
    weight = "700" if lang == "ru" else "400"
    lines = headline.split("|")
    size = fitted_size(lines, lang, 104 if lang == "ru" else 112)
    text = "".join(f'<tspan x="{W/2}" dy="{0 if i == 0 else size * 1.12}">{esc(l)}</tspan>' for i, l in enumerate(lines))
    sw, sh = 960, int(960 * 2622 / 1206)
    x, y = (W - sw) / 2, 640
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
            f'<rect width="{W}" height="{H}" fill="{KAOLIN}"/>{pattern()}'
            f'<rect x="{W/2-60}" y="150" width="120" height="10" rx="5" fill="{SAFFRON}"/>'
            f'<text x="{W/2}" y="330" font-family="{font}" font-weight="{weight}" font-size="{size}" fill="{INK}" text-anchor="middle">{text}</text>'
            f'<defs><clipPath id="c"><rect x="{x}" y="{y}" width="{sw}" height="{sh}" rx="86"/></clipPath></defs>'
            f'<rect x="{x-16}" y="{y-16}" width="{sw+32}" height="{sh+32}" rx="100" fill="{LAPIS}"/>'
            f'<image x="{x}" y="{y}" width="{sw}" height="{sh}" clip-path="url(#c)" xlink:href="data:image/png;base64,{data}"/>'
            f'</svg>')

def main():
    src = sys.argv[1]
    for lang, heads in HEAD.items():
        out = os.path.join(HERE, lang)
        os.makedirs(out, exist_ok=True)
        for i, (screen, head) in enumerate(zip(SCREENS, heads), 1):
            png = os.path.join(src, f"{CAPTURE_LANG[lang]}-{screen}.png")
            svg = os.path.join(out, "tmp.svg")
            open(svg, "w", encoding="utf-8").write(frame(png, head, lang))
            target = os.path.join(out, f"{i}-{screen}.png")
            subprocess.run(["rsvg-convert", svg, "-o", target], check=True)
            os.remove(svg)
        print(lang, len(heads))

main()
