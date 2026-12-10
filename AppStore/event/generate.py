#!/usr/bin/env python3
"""Nowruz In-App Event media: event card 1920x1080 and details page 1080x1920, in the Kāshi palette.

Renders SVG with rsvg-convert (Pango shapes the Persian). Needs the app's fonts installed for fontconfig
(copy Pashmak/Fonts/*.ttf to ~/.fonts). Usage: python3 AppStore/event/generate.py
"""
import os, subprocess
HERE = os.path.dirname(os.path.abspath(__file__))
LAPIS, LAPIS2, TURQ, SAFFRON, CREAM, KAOLIN, INK = "#1E3A6E", "#2B4C8C", "#176B6B", "#E0A526", "#F3E6CF", "#F2F0EA", "#13254A"
WORDS = ["سبزه", "سمنو", "سنجد", "سیر", "سیب", "سماق", "سرکه"]

def pattern(w, h, step=120):
    out = []
    for y in range(0, h + step, step):
        for x in range(0, w + step, step):
            cx, cy = x + (step // 2 if (y // step) % 2 else 0), y
            out.append(f'<path d="M{cx} {cy-26} L{cx+26} {cy} L{cx} {cy+26} L{cx-26} {cy} Z" fill="none" stroke="{LAPIS2}" stroke-width="3"/>')
    return "".join(out)

def tile(x, y, s, word, fill=TURQ, size=None):
    size = size or int(s * 0.34)
    return (f'<rect x="{x}" y="{y}" width="{s}" height="{s}" rx="{s*0.2}" fill="{fill}"/>'
            f'<rect x="{x}" y="{y+s-12}" width="{s}" height="12" rx="6" fill="{SAFFRON}"/>'
            f'<text x="{x+s/2}" y="{y+s*0.58}" font-family="Noto Naskh Arabic" font-weight="700" font-size="{size}" '
            f'fill="{CREAM}" text-anchor="middle" direction="rtl">{word}</text>')

def cat(cx, cy, r):
    return (f'<path d="M{cx-r*0.86} {cy-r*0.3} L{cx-r*0.95} {cy-r*1.35} L{cx-r*0.2} {cy-r*0.82} Z" fill="{CREAM}"/>'
            f'<path d="M{cx+r*0.86} {cy-r*0.3} L{cx+r*0.95} {cy-r*1.35} L{cx+r*0.2} {cy-r*0.82} Z" fill="{CREAM}"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{CREAM}"/>'
            f'<path d="M{cx-r*0.45} {cy-r*0.05} q{r*0.14} {-r*0.16} {r*0.28} 0 M{cx+r*0.17} {cy-r*0.05} q{r*0.14} {-r*0.16} {r*0.28} 0" '
            f'fill="none" stroke="{INK}" stroke-width="{r*0.09}" stroke-linecap="round"/>'
            f'<path d="M{cx-r*0.1} {cy+r*0.3} l{r*0.1} {r*0.1} l{r*0.1} {-r*0.1}" fill="none" stroke="#B3342B" stroke-width="{r*0.08}" stroke-linecap="round" stroke-linejoin="round"/>')

def card():
    w, h = 1920, 1080
    s = 170; gap = 26; total = 7 * s + 6 * gap; x0 = (w - total) / 2
    tiles = "".join(tile(x0 + i * (s + gap), 560, s, word) for i, word in enumerate(reversed(WORDS)))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<rect width="{w}" height="{h}" fill="{LAPIS}"/>{pattern(w, h)}'
            f'<text x="{w/2}" y="430" font-family="Noto Naskh Arabic" font-weight="700" font-size="190" fill="{CREAM}" '
            f'text-anchor="middle" direction="rtl">نوروز مبارک</text>'
            f'{tiles}{cat(1700, 210, 80)}</svg>')

def details():
    w, h = 1080, 1920
    s = 200; gap = 30
    rows = [WORDS[:3], WORDS[3:5], WORDS[5:]]
    out = []
    y = 640
    for row in rows:
        total = len(row) * s + (len(row) - 1) * gap; x0 = (w - total) / 2
        out += [tile(x0 + i * (s + gap), y, s, word) for i, word in enumerate(reversed(row))]
        y += s + gap
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<rect width="{w}" height="{h}" fill="{LAPIS}"/>{pattern(w, h)}'
            f'{cat(w/2, 250, 110)}'
            f'<text x="{w/2}" y="540" font-family="Noto Naskh Arabic" font-weight="700" font-size="150" fill="{CREAM}" '
            f'text-anchor="middle" direction="rtl">نوروز مبارک</text>'
            f'{"".join(out)}</svg>')

for name, svg in (("nowruz-card-1920x1080", card()), ("nowruz-details-1080x1920", details())):
    src = os.path.join(HERE, name + ".svg")
    open(src, "w", encoding="utf-8").write(svg)
    subprocess.run(["rsvg-convert", src, "-o", os.path.join(HERE, name + ".png")], check=True)
    os.remove(src)
    print(name)
