# ship.sh surah...  finishes and commits accepted surahs
cd "$(dirname "$0")/../.."
for s in "$@"; do n=$(printf %03d $s); u=$(ls tool/content/${n}_*.json | sed -E 's#.*/0*##; s#\.json##; s#_#/#')
 dart run tool/content.dart finish ${=u}; git add assets/commentary/$n tool/content/${n}_* tool/content/reviews/${n}_* docs/content/${n}_* tool/content_ledger.json pubspec.yaml; git commit -qm "Content: surah $s" -m "${CO_AUTHOR:-}"; done; git log --oneline -$#
