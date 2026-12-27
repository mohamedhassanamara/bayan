#!/bin/zsh
# Real screenshots for landing/, from the app on an iOS simulator. The run installs the app and removes it
# at the end with its data, so use a simulator made for this: xcrun simctl create bayan-landing "iPhone 17 Pro"
#   tool/landing_media.sh <simulator id>
set -e
cd "${0:h}/.."
sim=$1; raw=build/landing; out=landing/public/media; mkdir -p $raw $out
clock() { xcrun simctl status_bar $sim override --time $1 --batteryState discharging --batteryLevel 90 --wifiBars 3 --cellularBars 4 }
clock 13:20
trap 'xcrun simctl status_bar $sim clear' EXIT
flutter test integration_test/tour_test.dart -d $sim 2>&1 | while read -r line; do
  case $line in
    *'TIME '*) clock ${line##*TIME } ;;
    *'SHOT '*) n=${line##*SHOT }; xcrun simctl io $sim screenshot $raw/$n.png >/dev/null 2>&1; cwebp -quiet -q 82 -resize 760 0 $raw/$n.png -o $out/$n.webp & echo $n ;;
    *'Exception'*|*'Failure'*|*'rror'*|*'passed'*|*'failed'*) echo $line ;;
  esac
done
wait
ls -la $out
