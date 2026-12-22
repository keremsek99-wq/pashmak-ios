#!/bin/bash
# Screenshots every screen on an iOS simulator with the app's debug-only demo mode (-demoScreen).
# Usage: scripts/screenshots.sh <path to Pashmak.app> <output folder>
set -euo pipefail
APP="$1"
OUT="$2"
BUNDLE=com.keremsekerci.pashmak
mkdir -p "$OUT"

DEVICE_TYPE=$(xcrun simctl list devicetypes | grep -E "iPhone 1[6-9] Pro \(" | head -1 | sed -E 's/.*\((com\.apple[^)]*)\).*/\1/')
RUNTIME=$(xcrun simctl list runtimes | grep -E "^iOS" | tail -1 | sed -E 's/.* - (com\.apple[^ ]*).*/\1/')
echo "device type $DEVICE_TYPE, runtime $RUNTIME"
UDID=$(xcrun simctl create shots "$DEVICE_TYPE" "$RUNTIME")
xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl install "$UDID" "$APP"

shoot() {
  local lang="$1" screen="$2" sessions="$3" name="$4" days="${5:-6}"
  local locale=en_US
  case "$lang" in
    tr) locale=tr_TR ;; de) locale=de_DE ;; ru) locale=ru_RU ;; es) locale=es_ES ;; fr) locale=fr_FR ;;
  esac
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  xcrun simctl launch "$UDID" "$BUNDLE" \
    -AppleLanguages "($lang)" -AppleLocale "$locale" \
    -demoScreen "$screen" -demoSessions "$sessions" -demoName "Sara" -demoDaysAgo "$days" -demoNowruz NO -demoPlus "${PLUS:-NO}" >/dev/null
  sleep 5
  xcrun simctl io "$UDID" screenshot "$OUT/${name}.png" >/dev/null
  echo "$name"
}

for LANG in ${LANGS:-en tr de ru es fr}; do
  for SCREEN in start firstword why paywall meet pick build read card line finish namecard settings session; do
    shoot "$LANG" "$SCREEN" 0 "${LANG}-${SCREEN}"
  done
  shoot "$LANG" home 4 "${LANG}-home-free"
  shoot "$LANG" home 11 "${LANG}-home-unit4"
done

# Store screenshots: bright tiles (sessions done today), light mode.
mkdir -p "$OUT/store"
for LANG in ${STORE_LANGS:-en tr de ru es fr}; do
  for SCREEN in firstword card build meet line namecard nowruz; do
    shoot "$LANG" "$SCREEN" 7 "store/${LANG}-${SCREEN}" 0
  done
  PLUS=YES shoot "$LANG" home 11 "store/${LANG}-home" 0
done

xcrun simctl ui "$UDID" appearance dark
for SCREEN in start card paywall; do
  shoot en "$SCREEN" 0 "dark-${SCREEN}"
done
shoot en home 11 "dark-home-unit4"
xcrun simctl shutdown "$UDID" || true
