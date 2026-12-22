# Interface and course languages

Pashmak teaches Persian in English, Turkish, German, Russian, Spanish and French.

- English and Turkish sit next to each other in the Swift source: `L.t("English", "Türkçe")` for interface text and `meaning` / `meaningTR` style pairs in PashmakKit.
- German, Russian, Spanish and French are looked up by the English text in `PashmakKit/Sources/PashmakKit/Resources/i18n/{de,ru,es,fr}.json`. Those files are generated; edit the tables in `tx/*.py` instead (English -> (de, ru, es, fr)).
- Interface text with values in it, such as `"Unit \(n)"`, cannot be looked up, so the four extra languages are written into the call: `L.t(en, tr, de:, ru:, es:, fr:)`. Their source is `tx/ui_interp.py`; `apply_interpolated.py` writes them into the Swift files.
- The language is the first of the person's preferred languages that the app has, else English (`AppLanguage.detect`).

After changing or adding any English or Turkish text:

    python3 scripts/i18n/extract.py            # lists every English text the app shows
    python3 scripts/i18n/build.py              # checks coverage and writes the JSON tables
    python3 scripts/i18n/apply_interpolated.py # only if a text with values changed

CI runs `python3 scripts/i18n/build.py --check` and fails if a text has no translation, drops a Persian word or number, or the tables are stale. `LanguageTests` checks the same from Swift.

Style: German and French use du / tu, Russian uses вы, Spanish uses tú. French puts a no-break space before : ; ? ! and inside « ».
Fixed terms: tile Kachel / плитка / azulejo / carreau; courtyard Innenhof / дворик / patio / cour; re-glaze nachglasieren / подновить / reesmaltar / réémailler; unit Lektion / раздел / unidad / unité; session Einheit / занятие / sesión / séance.
