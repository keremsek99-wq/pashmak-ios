# Interpolated interface strings. Keys are the English Swift source exactly as in L.t("...").
# Values keep the same \( ... ) expressions. French uses a no-break space before : ; ? ! and %.
NB = "\u00a0"
T = {
r'Step \(min(done + 1, total)) of \(total)': dict(
    de=r'Schritt \(min(done + 1, total)) von \(total)',
    ru=r'Шаг \(min(done + 1, total)) из \(total)',
    es=r'Paso \(min(done + 1, total)) de \(total)',
    fr=r'Étape \(min(done + 1, total)) sur \(total)'),
r'Reading \(reading.session) / 3': dict(
    de=r'Lesetext \(reading.session) / 3', ru=r'Текст \(reading.session) / 3',
    es=r'Lectura \(reading.session) / 3', fr=r'Lecture \(reading.session) / 3'),
r'Extra \(reading.session - 3) / 4': dict(
    de=r'Zusatz \(reading.session - 3) / 4', ru=r'Дополнительно \(reading.session - 3) / 4',
    es=r'Extra \(reading.session - 3) / 4', fr=r'Bonus \(reading.session - 3) / 4'),
r'Set \(passage.set)': dict(
    de=r'Set \(passage.set)', ru=r'Набор \(passage.set)', es=r'Serie \(passage.set)', fr=r'Série \(passage.set)'),
r'All \(ReadingCatalog.setCount) sets complete.': dict(
    de=r'Alle \(ReadingCatalog.setCount) Sets geschafft.', ru=r'Все наборы пройдены: \(ReadingCatalog.setCount).',
    es=r'Las \(ReadingCatalog.setCount) series, completas.', fr=r'Les \(ReadingCatalog.setCount) séries sont terminées.'),
r'Short reading · Set \(extra.set)': dict(
    de=r'Kurzer Lesetext · Set \(extra.set)', ru=r'Короткий текст · Набор \(extra.set)',
    es=r'Lectura breve · Serie \(extra.set)', fr=r'Lecture courte · Série \(extra.set)'),
r'This week \(count)/3': dict(
    de=r'Diese Woche \(count)/3', ru=r'На этой неделе \(count)/3', es=r'Esta semana \(count)/3', fr=r'Cette semaine \(count)/3'),
r'\(model.progress.learnedLetterCount) of \(Script.alphabetSize) letters set': dict(
    de=r'\(model.progress.learnedLetterCount) von \(Script.alphabetSize) Buchstaben sitzen',
    ru=r'Выучено букв: \(model.progress.learnedLetterCount) из \(Script.alphabetSize)',
    es=r'\(model.progress.learnedLetterCount) de \(Script.alphabetSize) letras aprendidas',
    fr=r'\(model.progress.learnedLetterCount) lettres sur \(Script.alphabetSize) acquises'),
r'\(name), not learned yet': dict(
    de=r'\(name), noch nicht gelernt', ru=r'\(name), ещё не выучена', es=r'\(name), aún sin aprender', fr=r'\(name), pas encore apprise'),
r'\(name), fading': dict(
    de=r'\(name), verblasst', ru=r'\(name), тускнеет', es=r'\(name), perdiendo brillo', fr=r'\(name), en train de pâlir'),
r'\(due) tiles to re-glaze': dict(
    de=r'Zum Nachglasieren: \(due)', ru=r'К повтору: \(Localized.russianCount(due, "плитка", "плитки", "плиток"))',
    es=r'Azulejos por reesmaltar: \(due)', fr='Carreaux à réémailler' + NB + r': \(due)'),
r'Unit \(next.unit) · session \(next.index + 1) of 3': dict(
    de=r'Lektion \(next.unit) · Einheit \(next.index + 1) von 3', ru=r'Раздел \(next.unit) · занятие \(next.index + 1) из 3',
    es=r'Unidad \(next.unit) · sesión \(next.index + 1) de 3', fr=r'Unité \(next.unit) · séance \(next.index + 1) sur 3'),
r'This week \(min(model.progress.sessionsThisWeek(), 3))/3': dict(
    de=r'Diese Woche \(min(model.progress.sessionsThisWeek(), 3))/3',
    ru=r'На этой неделе \(min(model.progress.sessionsThisWeek(), 3))/3',
    es=r'Esta semana \(min(model.progress.sessionsThisWeek(), 3))/3',
    fr=r'Cette semaine \(min(model.progress.sessionsThisWeek(), 3))/3'),
r'First choice · \(hits)/\(choices.count)': dict(
    de=r'Erste Wahl · \(hits)/\(choices.count)', ru=r'С первой попытки · \(hits)/\(choices.count)',
    es=r'Primera elección · \(hits)/\(choices.count)', fr=r'Premier choix · \(hits)/\(choices.count)'),
r'After 7+ days, you recognized \(delayed.correct) of \(delayed.total) words on your first choice.': dict(
    de=r'Nach mindestens 7 Tagen hast du \(delayed.correct) von \(delayed.total) Wörtern beim ersten Versuch erkannt.',
    ru=r'Спустя 7 и более дней вы узнали с первой попытки \(delayed.correct) из \(delayed.total) слов.',
    es=r'Después de 7 días o más, reconociste \(delayed.correct) de \(delayed.total) palabras a la primera.',
    fr=r'Après 7 jours ou plus, tu as reconnu \(delayed.correct) mots sur \(delayed.total) du premier coup.'),
r'\(letterCount) letters, read right to left': dict(
    de=r'\(letterCount) Buchstaben, von rechts nach links gelesen', ru=r'\(Localized.russianCount(letterCount, "буква", "буквы", "букв")), читается справа налево',
    es=r'\(letterCount) letras, se lee de derecha a izquierda', fr=r'\(letterCount) lettres, à lire de droite à gauche'),
r'From unit \(first) · ': dict(
    de=r'Ab Lektion \(first) · ', ru=r'С раздела \(first) · ', es=r'Desde la unidad \(first) · ', fr=r'Dès l’unité \(first) · '),
r'The first \(Access.freeSessionCount) sessions are free. Close to start.': dict(
    de=r'Die ersten \(Access.freeSessionCount) Einheiten sind kostenlos. Schließen und loslegen.',
    ru=r'Первые \(Localized.russianCount(Access.freeSessionCount, "занятие", "занятия", "занятий")) бесплатны. Закройте, чтобы начать.',
    es=r'Las primeras \(Access.freeSessionCount) sesiones son gratis. Cierra para empezar.',
    fr=r'Les \(Access.freeSessionCount) premières séances sont gratuites. Ferme pour commencer.'),
r'Units 3 to 8: \(paidLetters) more letters, \(paidWords) words. Then \(readingCount) short readings.': dict(
    de=r'Lektion 3 bis 8: \(paidLetters) weitere Buchstaben, \(paidWords) Wörter. Danach \(readingCount) kurze Lesetexte.',
    ru=r'Разделы 3–8: ещё \(Localized.russianCount(paidLetters, "буква", "буквы", "букв")) и \(Localized.russianCount(paidWords, "слово", "слова", "слов")). Затем \(Localized.russianCount(readingCount, "короткий текст", "коротких текста", "коротких текстов")).',
    es=r'Unidades 3 a 8: \(paidLetters) letras más y \(paidWords) palabras. Luego, \(readingCount) lecturas breves.',
    fr=r'Unités 3 à 8' + NB + r': \(paidLetters) lettres de plus, \(paidWords) mots. Puis \(readingCount) lectures courtes.'),
r'7 days free, then \(yearly) a year. Renews automatically unless you cancel in Settings at least 24 hours before.': dict(
    de=r'7 Tage kostenlos, danach \(yearly) pro Jahr. Verlängert sich automatisch, wenn du nicht spätestens 24 Stunden vorher in den Einstellungen kündigst.',
    ru=r'7 дней бесплатно, затем \(yearly) в год. Продлевается автоматически, если не отменить в Настройках не позднее чем за 24 часа.',
    es=r'7 días gratis y luego \(yearly) al año. Se renueva automáticamente salvo que canceles en Ajustes al menos 24 horas antes.',
    fr=r'7 jours gratuits, puis \(yearly) par an. Renouvellement automatique sauf résiliation dans Réglages au moins 24 heures avant.'),
r'Plus stays on until \(date)': dict(
    de=r'Plus bleibt bis zum \(date) aktiv',
    ru=r'Plus работает до \(date)',
    es=r'Plus sigue activo hasta el \(date)',
    fr=r'Plus reste actif jusqu’au \(date)'),
r'\(letters) of 32 letters set so far. Your yearly plan starts on day 7 at \(price).': dict(
    de=r'Schon \(letters) von 32 Buchstaben sitzen. Dein Jahresplan beginnt an Tag 7 für \(price).',
    ru=r'Выучено букв: \(letters) из 32. Годовой план начнётся на 7-й день, цена — \(price).',
    es=r'Ya tienes \(letters) de 32 letras. Tu plan anual empieza el día 7 por \(price).',
    fr=r'Déjà \(letters) lettres sur 32 acquises. Ton forfait annuel commence le 7e jour pour \(price).'),
r'\(yearly) a year. Renews automatically until you cancel in Settings.': dict(
    de=r'\(yearly) pro Jahr. Verlängert sich automatisch, bis du in den Einstellungen kündigst.',
    ru=r'\(yearly) в год. Продлевается автоматически, пока вы не отмените в Настройках.',
    es=r'\(yearly) al año. Se renueva automáticamente hasta que canceles en Ajustes.',
    fr=r'\(yearly) par an. Se renouvelle automatiquement jusqu’à résiliation dans Réglages.'),
r'\(monthly) a month. Renews automatically until you cancel in Settings.': dict(
    de=r'\(monthly) pro Monat. Verlängert sich automatisch, bis du in den Einstellungen kündigst.',
    ru=r'\(monthly) в месяц. Продлевается автоматически, пока вы не отмените в Настройках.',
    es=r'\(monthly) al mes. Se renueva automáticamente hasta que canceles en Ajustes.',
    fr=r'\(monthly) par mois. Se renouvelle automatiquement jusqu’à résiliation dans Réglages.'),
r'\(perMonth) a month': dict(
    de=r'\(perMonth) pro Monat', ru=r'\(perMonth) в месяц', es=r'\(perMonth) al mes', fr=r'\(perMonth) par mois'),
r'SAVE \(saving)%': dict(
    de='\\(saving)' + NB + '% SPAREN', ru=r'СКИДКА \(saving)%', es='AHORRA UN \\(saving)' + NB + '%', fr='ÉCONOMISE \\(saving)' + NB + '%'),
r'Unit \(plan.unit) · \(plan.index + 1)/3': dict(
    de=r'Lektion \(plan.unit) · \(plan.index + 1)/3', ru=r'Раздел \(plan.unit) · \(plan.index + 1)/3',
    es=r'Unidad \(plan.unit) · \(plan.index + 1)/3', fr=r'Unité \(plan.unit) · \(plan.index + 1)/3'),
r'Unit \(plan.unit) is set.': dict(
    de=r'Lektion \(plan.unit) sitzt.', ru=r'Раздел \(plan.unit) пройден.', es=r'Unidad \(plan.unit) completada.', fr=r'Unité \(plan.unit) acquise.'),
r'You now know the letters in \(unit.readableWords.formatted()) of the 20,000 most common Persian words.': dict(
    de=r'Du kennst jetzt die Buchstaben von \(unit.readableWords.formatted()) der 20.000 häufigsten persischen Wörter.',
    ru=r'Теперь вы знаете все буквы в \(unit.readableWords.formatted()) из 20' + NB + r'000 самых частых персидских слов.',
    es=r'Ya conoces las letras de \(unit.readableWords.formatted()) de las 20.000 palabras persas más comunes.',
    fr=r'Tu connais maintenant les lettres de \(unit.readableWords.formatted()) des 20' + NB + r'000 mots persans les plus courants.'),
r'This week: \(min(model.progress.sessionsThisWeek(), 3)) of 3 sessions. Missed a day? Nothing breaks.': dict(
    de=r'Diese Woche: \(min(model.progress.sessionsThisWeek(), 3)) von 3 Einheiten. Einen Tag verpasst? Nichts geht kaputt.',
    ru=r'На этой неделе: \(min(model.progress.sessionsThisWeek(), 3)) из 3 занятий. Пропустили день? Ничего страшного.',
    es=r'Esta semana: \(min(model.progress.sessionsThisWeek(), 3)) de 3 sesiones. ¿Te saltaste un día? No pasa nada.',
    fr='Séances cette semaine' + NB + r': \(min(model.progress.sessionsThisWeek(), 3)) sur 3. Un jour manqué' + NB + '? Rien ne casse.'),
r'Sounds like “\(letter?.sound ?? "")”': dict(
    de=r'Klingt wie „\(letter?.sound ?? "")“', ru=r'Звучит как «\(letter?.sound ?? "")»',
    es=r'Suena como «\(letter?.sound ?? "")»', fr='Se prononce «' + NB + r'\(letter?.sound ?? "")' + NB + '»'),
r'Same shape as \(others); only the dots tell them apart.': dict(
    de=r'Gleiche Form wie \(others); nur die Punkte unterscheiden sie.',
    ru=r'Та же форма, что у \(others); различаются только точками.',
    es=r'Misma forma que \(others); solo los puntos las distinguen.',
    fr=r'Même forme que \(others)' + NB + '; seuls les points les distinguent.'),
r'Arabic has no \(char).': dict(
    de=r'Im Arabischen gibt es kein \(char).', ru=r'В арабском нет \(char).', es=r'El árabe no tiene \(char).', fr=r'L’arabe n’a pas de \(char).'),
r'In Persian it sounds the same as \(same).': dict(
    de=r'Im Persischen klingt es genau wie \(same).', ru=r'В персидском звучит так же, как \(same).',
    es=r'En persa suena igual que \(same).', fr=r'En persan, il se prononce comme \(same).'),
r'Find \(Script.letter(target)?.name ?? "")': dict(
    de=r'Finde \(Script.letter(target)?.name ?? "")', ru=r'Найдите \(Script.letter(target)?.name ?? "")',
    es=r'Encuentra \(Script.letter(target)?.name ?? "")', fr=r'Trouve \(Script.letter(target)?.name ?? "")'),
r'The sound “\(Script.letter(target)?.sound ?? "")”': dict(
    de=r'Der Laut „\(Script.letter(target)?.sound ?? "")“', ru=r'Звук «\(Script.letter(target)?.sound ?? "")»',
    es=r'El sonido «\(Script.letter(target)?.sound ?? "")»', fr='Le son «' + NB + r'\(Script.letter(target)?.sound ?? "")' + NB + '»'),
r'Word \(position.0) of \(position.1)': dict(
    de=r'Wort \(position.0) von \(position.1)', ru=r'Слово \(position.0) из \(position.1)',
    es=r'Palabra \(position.0) de \(position.1)', fr=r'Mot \(position.0) sur \(position.1)'),
r'Books write \(word.text); in Tehran people say \(spoken).': dict(
    de=r'In Büchern steht \(word.text); in Teheran sagt man \(spoken).',
    ru=r'В книгах пишут \(word.text); в Тегеране говорят \(spoken).',
    es=r'Los libros escriben \(word.text); en Teherán se dice \(spoken).',
    fr=r'Les livres écrivent \(word.text)' + NB + r'; à Téhéran, on dit \(spoken).'),
}
