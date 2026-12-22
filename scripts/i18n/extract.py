"""List every English/Turkish text pair that the app shows, so it can be translated.

UI strings come from L.t("en", "tr") calls in Pashmak/. Course content comes from
PashmakKit initializers that carry an English text and its Turkish twin
(`tr:` after the English argument, or `xTR:` after `x:`).
Writes scripts/i18n/source.json.
"""
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from swiftlit import ARABIC, call_args, literal_value, read_literal  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))


def line_of(s, i):
    return s.count('\n', 0, i) + 1


def strip_comments(s):
    # keep offsets: replace comment text with spaces, leave string literals alone
    out = list(s)
    i = 0
    while i < len(s):
        if s[i] == '"':
            try:
                _, j = read_literal(s, i)
            except ValueError:
                j = i + 1
            i = j
            continue
        if s.startswith('//', i):
            j = s.find('\n', i)
            j = len(s) if j < 0 else j
            for k in range(i, j):
                out[k] = ' '
            i = j
            continue
        if s.startswith('/*', i):
            j = s.find('*/', i) + 2
            for k in range(i, j):
                if out[k] != '\n':
                    out[k] = ' '
            i = j
            continue
        i += 1
    return ''.join(out)


def ui_pairs():
    pairs, problems = [], []
    for path in sorted(glob.glob(os.path.join(ROOT, 'Pashmak', '**', '*.swift'), recursive=True)):
        s = strip_comments(open(path, encoding='utf-8').read())
        for m in re.finditer(r'\bL\.t\(', s):
            i = m.end() - 1
            args, _ = call_args(s, i)
            rel = os.path.relpath(path, ROOT)
            vals = [literal_value(a) for _, a in args]
            if len(args) != 2 or None in vals or any(lbl for lbl, _ in args):
                problems.append('%s:%d %r' % (rel, line_of(s, i), [a for _, a in args]))
                continue
            pairs.append({'en': vals[0], 'tr': vals[1], 'kind': 'ui',
                          'interpolated': '\\(' in vals[0], 'at': '%s:%d' % (rel, line_of(s, i))})
    return pairs, problems


def content_pairs():
    pairs = []
    for path in sorted(glob.glob(os.path.join(ROOT, 'PashmakKit', 'Sources', 'PashmakKit', '*.swift'))):
        s = strip_comments(open(path, encoding='utf-8').read())
        rel = os.path.relpath(path, ROOT)
        for m in re.finditer(r'[A-Za-z_.]\(', s):
            i = m.end() - 1
            try:
                args, _ = call_args(s, i)
            except (ValueError, IndexError):
                continue
            lits = [(lbl, literal_value(a)) for lbl, a in args]
            found = []
            for k, (lbl, val) in enumerate(lits):
                if val is None or lbl is None:
                    continue
                if lbl.endswith('TR') and len(lbl) > 2:
                    base = lbl[:-2]
                    for lbl2, val2 in lits[:k]:
                        if lbl2 == base and val2 is not None:
                            found.append((val2, val))
                elif lbl == 'tr':
                    for lbl2, val2 in reversed(lits[:k]):
                        if lbl2 is None and val2 is not None and not ARABIC.search(val2):
                            found.append((val2, val))
                            break
            unl = [v for lbl, v in lits if lbl is None]
            if (os.path.basename(path) == 'PracticePhrases.swift' and len(lits) == 4
                    and all(lbl is None and v is not None for lbl, v in lits)):
                found.append((unl[2], unl[3]))
            for en, tr in found:
                pairs.append({'en': en, 'tr': tr, 'kind': 'content', 'interpolated': '\\(' in en,
                              'at': '%s:%d' % (rel, line_of(s, i))})
        # Ternaries such as `turkish ? "Çay daveti" : "An invitation to tea"`.
        for m in re.finditer(r'\bturkish\s*\?\s*"', s):
            i = m.end() - 1
            tr, j = read_literal(s, i)
            k = s.index(':', j)
            k2 = s.index('"', k)
            en, _ = read_literal(s, k2)
            pairs.append({'en': en, 'tr': tr, 'kind': 'content', 'interpolated': '\\(' in en,
                          'at': '%s:%d' % (rel, line_of(s, i))})
    return pairs


def main():
    ui, problems = ui_pairs()
    content = content_pairs()
    if problems:
        print('L.t calls that are not two plain literals:')
        for p in problems:
            print('  ' + p)
    seen = {}
    for p in ui + content:
        key = p['en']
        if key in seen and seen[key]['tr'] != p['tr']:
            print('same English, different Turkish: %r -> %r / %r (%s, %s)' % (
                key, seen[key]['tr'], p['tr'], seen[key]['at'], p['at']))
        seen.setdefault(key, p)
    out = os.path.join(os.path.dirname(__file__), 'source.json')
    with open(out, 'w', encoding='utf-8') as f:
        json.dump(ui + content, f, ensure_ascii=False, indent=1)
    words = sum(len(p['en'].split()) for p in seen.values())
    print('ui %d (%d interpolated), content %d, unique English %d, ~%d words' % (
        len(ui), sum(p['interpolated'] for p in ui), len(content), len(seen), words))


if __name__ == '__main__':
    main()
