#!/bin/zsh
# Real screenshots and recordings for landing/, from the app on an iOS simulator.
#   tool/landing_media.sh <simulator id>
set -e
cd "${0:h}/.."
sim=$1; raw=build/landing; out=landing/public/media; mkdir -p $raw $out
xcrun simctl status_bar $sim override --time 13:20 --batteryState discharging --batteryLevel 90 --wifiBars 3 --cellularBars 4
trap 'xcrun simctl status_bar $sim clear' EXIT
rec=
flutter test integration_test/tour_test.dart -d $sim 2>&1 | while read -r line; do
  case $line in
    *'SHOT '*) n=${line##*SHOT }; xcrun simctl io $sim screenshot $raw/$n.png >/dev/null 2>&1; cwebp -quiet -q 84 $raw/$n.png -o $out/$n.webp; echo $n ;;
    *'REC '*) n=${line##*REC }; rm -f $raw/$n.mov; xcrun simctl io $sim recordVideo --codec h264 --force $raw/$n.mov >/dev/null 2>&1 & rec=$! ;;
    *'CUT '*) n=${line##*CUT }; kill -INT $rec; wait $rec || true; echo $n.mov ;;
    *'Exception'*|*'Failure'*|*'passed'*|*'failed'*) echo $line ;;
  esac
done
for l in en ar; do
  avconvert --source $raw/lesson-$l.mov --output $out/lesson-$l.mp4 --preset Preset960x540 --replace
  qlmanage -t -s 1311 -o $raw $raw/lesson-$l.mov >/dev/null 2>&1 && cwebp -quiet -q 84 $raw/lesson-$l.mov.png -o $out/lesson-$l.webp
done
ls -la $out
