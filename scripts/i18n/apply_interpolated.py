"""Write the four extra languages into every L.t call that has values in it.

L.t("en \\(x)", "tr \\(x)") becomes L.t("en \\(x)", "tr \\(x)", de: "...", ru: "...", es: "...", fr: "...").
Calls that already carry the languages are rewritten from the table, so this is safe to rerun.
"""
import glob
import os
import re
import sys

HERE = os.path.dirname(__file__)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'tx'))
from swiftlit import call_args, literal_value  # noqa: E402
from ui_interp import T  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
LANGS = ['de', 'ru', 'es', 'fr']


def main():
    changed, missing = 0, []
    for path in sorted(glob.glob(os.path.join(ROOT, 'Pashmak', '**', '*.swift'), recursive=True)):
        s = open(path, encoding='utf-8').read()
        out, pos = [], 0
        for m in re.finditer(r'\bL\.t\(', s):
            i = m.end() - 1
            if i < pos:
                continue
            args, end = call_args(s, i)
            en = literal_value(args[0][1]) if args else None
            if en is None or '\\(' not in en:
                continue
            if en not in T:
                missing.append(en)
                continue
            tr_src = args[1][1]
            line_start = s.rfind('\n', 0, m.start()) + 1
            indent = re.match(r'\s*', s[line_start:]).group(0) + '    '
            extra = ''.join(',\n%s%s: "%s"' % (indent, lang, T[en][lang]) for lang in LANGS)
            call = 'L.t("%s", %s%s)' % (en, tr_src.strip(), extra)
            out.append(s[pos:m.start()])
            out.append(call)
            pos = end
            changed += 1
        if out:
            out.append(s[pos:])
            open(path, 'w', encoding='utf-8').write(''.join(out))
    print('rewrote %d calls' % changed)
    if missing:
        print('no translation for:')
        for en in missing:
            print('  ' + en)
        sys.exit(1)


if __name__ == '__main__':
    main()
