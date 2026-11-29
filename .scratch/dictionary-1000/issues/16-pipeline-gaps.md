# 16 — Пробелы конвейера, авторство фраз, знаки препинания в ответе

**Status:** ready-for-agent
**Blocked by:** 14

Из отчёта отбора (задача 14, `dictionary/curated/SELECTION.md`, раздел «Спорные случаи» и «Нужны правки»).

## Твои файлы

`tool/dictionary/**`, `dictionary/curated/words.tsv` (только **дописывать строки в конец**, существующие строки не менять — параллельно четыре агента переводят строки по номерам), `dictionary/curated/translations-part5.tsv`, `dictionary/curated/examples-part5.tsv`, `lib/domain/script/answer_checker.dart` и соседние файлы проверки ответа, `test/unit/script/**`, экран «Источники» (`lib/features/settings/sources_screen.dart`) и тест к нему.

## Что сделать

1. **`extract.py`:** статьи Викисловаря вида «imperfective form of …» / «perfective form of …» (`davati`, `vraćati`, `sećati se`, `primati`, `izvoleti`) — это самостоятельные глаголы, их нельзя пропускать как `form-of`; заодно найди, почему не попали `beo`, `deda`, `sever`, `dvesta`, `loše`, `grejanje`, `mobilni`, `lična karta`, `uplatnica`, `stepenice`, и почини извлечение (если это ошибка конвейера). Пересобери lexicon и candidates.
2. **Дописать слова** в конец `words.tsv` (в том же формате, с категориями по `categories.tsv` и видовыми парами): белый (`beo`) — в «Цвета»; недостающие глаголы видовых пар для уже отобранных глаголов, если они частотны; остальные из списка выше — если нашлись. Пары — взаимные (если партнёр уже есть в `words.tsv`, ему пара проставится при сборке — проверь, как `build.py` это делает, и при необходимости научи его не требовать правки чужой строки, а брать пару из новой строки).
3. Для дописанных слов — перевод и примеры в `translations-part5.tsv` и `examples-part5.tsv` по правилам задачи 15 (`.scratch/dictionary-1000/issues/15-translations-and-examples.md`).
4. **`build.py`:**
   - режим `--check-selection` (проверка состава без требования переводов);
   - чтение `translations*.tsv` и `examples*.tsv` (части от разных агентов) с проверкой, что id не повторяются;
   - `text_source` фразы и источники примеров (Tatoeba #id, автор) переносить в `sources` слова в ассете (лицензия Tatoeba CC BY 2.0 FR требует указывать авторов).
5. **«Источники»:** у Tatoeba — ссылка на то, что авторы предложений указаны у каждого примера в данных словаря (сам экран список авторов не перечисляет, если он длинный — достаточно правильной формулировки; посмотри текущий текст и лицензию CC BY 2.0 FR).
6. **Проверка ответа (`answer_checker.dart`):** знаки препинания (`. , ! ? ; : …` и кавычки) при сравнении не учитываются ни в сербском ответе, ни в переводе; внутренние пробелы — схлопываются (уже так). Тесты.

## Готово, когда

`python3 -m unittest discover -s tool/dictionary/tests` зелёный, `python3 tool/dictionary/build.py --check-selection` без ошибок, `make lint`, `make test-unit` зелёные, коммит в ветку worktree. Отчёт: какие слова дописаны, что было с извлечением, изменения `build.py`.
