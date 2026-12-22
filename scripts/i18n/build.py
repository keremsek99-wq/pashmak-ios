"""Build PashmakKit's translation tables and check that every text has all languages.

    python3 scripts/i18n/build.py          # extract, check, write Resources/i18n/*.json
    python3 scripts/i18n/build.py --check  # fail if anything is missing or the JSON is stale

Fixed texts are translated in scripts/i18n/tx/*.py as English -> (de, ru, es, fr).
Texts with values in them live in tx/ui_interp.py and are written into the Swift calls
by apply_interpolated.py.
"""
import glob
import importlib.util
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
OUT = os.path.join(ROOT, 'PashmakKit', 'Sources', 'PashmakKit', 'Resources', 'i18n')
LANGS = ['de', 'ru', 'es', 'fr']
ARABIC_RUN = re.compile(r'[\u0600-\u06FF\u200c]+')
# Russian writes these Persian words in Cyrillic on purpose.
CYRILLIC_OK = {('ru', 'Nowruz mobārak')}
TRANSLIT = re.compile(r"[A-Za-z’'-]*[āēīōūĀ][A-Za-z’'āēīōū-]*")


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, 'tx', name + '.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.T


def main():
    check_only = '--check' in sys.argv
    subprocess.run([sys.executable, os.path.join(HERE, 'extract.py')], check=True, stdout=subprocess.DEVNULL)
    source = json.load(open(os.path.join(HERE, 'source.json'), encoding='utf-8'))
    needed = sorted({p['en'] for p in source if not p['interpolated']})
    interp = sorted({p['en'] for p in source if p['interpolated']})

    table, origin, problems = {}, {}, []
    for path in sorted(glob.glob(os.path.join(HERE, 'tx', '*.py'))):
        name = os.path.splitext(os.path.basename(path))[0]
        if name == 'ui_interp':
            continue
        for en, values in load(name).items():
            if len(values) != len(LANGS):
                problems.append('%s: %r has %d languages' % (name, en, len(values)))
                continue
            if en in table and table[en] != tuple(values):
                problems.append('%r differs in %s and %s' % (en, origin[en], name))
            table[en] = tuple(values)
            origin[en] = name

    for en in needed:
        if en not in table:
            problems.append('no translation: %r' % en)
            continue
        for lang, text in zip(LANGS, table[en]):
            if not text.strip():
                problems.append('%s empty for %r' % (lang, en))
            for run in ARABIC_RUN.findall(en):
                if run not in text:
                    problems.append('%s drops Persian %r in %r' % (lang, run, en))
            for word in TRANSLIT.findall(en):
                if (lang, en) in CYRILLIC_OK:
                    continue
                if word.strip("’'-") and word.strip("’'-").lower() not in text.lower():
                    problems.append('%s drops %r in %r' % (lang, word, en))
            if re.findall(r'\d+', en) and sorted(re.findall(r'\d+', en)) != sorted(re.findall(r'\d+', text)):
                problems.append('%s numbers differ in %r -> %r' % (lang, en, text))

    interp_table = load('ui_interp')
    for en in interp:
        if en not in interp_table:
            problems.append('no translation for interpolated %r' % en)

    unused = sorted(set(table) - set(needed))
    if unused:
        print('note: %d translations no longer used, e.g. %r' % (len(unused), unused[:3]))

    if problems:
        print('\n'.join(problems))
        sys.exit(1)

    os.makedirs(OUT, exist_ok=True)
    stale = []
    for i, lang in enumerate(LANGS):
        data = {en: table[en][i] for en in needed}
        text = json.dumps(data, ensure_ascii=False, indent=1, sort_keys=True) + '\n'
        path = os.path.join(OUT, lang + '.json')
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        if old != text:
            stale.append(lang)
            if not check_only:
                open(path, 'w', encoding='utf-8').write(text)
    if check_only and stale:
        print('translation tables are stale: %s. Run python3 scripts/i18n/build.py' % ', '.join(stale))
        sys.exit(1)
    print('%d texts in %s%s' % (len(needed), ', '.join(LANGS), ' (written: %s)' % ', '.join(stale) if stale and not check_only else ''))


if __name__ == '__main__':
    main()
