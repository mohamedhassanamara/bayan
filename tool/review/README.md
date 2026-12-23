# Writing and reviewing in batches

One batch is about 150 to 200 ayahs. Writer, reviewer and editor are always different, fresh agents.

1. `dart run tool/content.dart passages U > tool/cache/p_SS_rub_RR.txt` for each unit, and add the surah folder to `pubspec.yaml`.
2. Writers follow `writer.md` (25 to 75 ayahs each).
3. `dart run tool/content.dart packet U`, reviewers follow `reviewer.md`.
4. `record U`, then `python3 tool/review/fix.py show U` (read it: some fixes are wrong) and `fix.py apply U`.
5. `python3 tool/review/dump.py S`, an editor follows `editor.md` over `tool/cache/whole/SSS.txt`; `fix.py edits FILE.json` applies the edits you agree with. `names.py S` unifies English names first.
6. `packet U` again: only changed fields are open. A fresh reviewer, `record`, fix. A field turned down three times is dropped.
7. `zsh tool/review/ship.sh S` finishes and commits a surah. After a batch: `dart run tool/build_pack.dart --bump`, `cd landing && node build.mjs`, `flutter test`.
