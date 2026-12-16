#!/usr/bin/env bash
# Retakes the README screenshots on an Android emulator, with demo data only.
#
# - Builds the debug APK (the demo-data button only exists in debug builds).
# - Wipes the app data on the emulator (`pm clear`), creates the demo password
#   and loads the fictional data from lib/data/dados_ficticios.dart.
# - Turns on Android demo mode (clock 12:00, full battery, no notifications).
# - Opens each screen and saves docs/screenshots/NN-name.png.
#
# Usage: start an emulator (e.g. `emulator -avd lastro_test`), then run
#   docs/screenshots/capture.sh
# It refuses to run against a physical phone, so real data is never touched.
set -euo pipefail

PKG=com.bernardopatriarca.lastro
PASS=demo1234
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/docs/screenshots"
UI=$(mktemp)
export PATH="$HOME/development/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"

SERIAL=$(adb devices | awk '/^emulator-[0-9]+\tdevice/{print $1; exit}')
[ -n "$SERIAL" ] || { echo "No emulator running." >&2; exit 1; }
export ANDROID_SERIAL=$SERIAL

dump() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb shell cat /sdcard/ui.xml > "$UI"; }

# tap "text" [n]: taps the n-th element whose text/content-desc contains "text".
tap() {
  dump
  local xy
  xy=$(python3 - "$UI" "$1" "${2:-1}" <<'PY'
import re, sys, html
ui, target, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
hits = []
for m in re.finditer(r'<node [^>]*>', open(ui).read()):
    t = m.group(0)
    label = html.unescape(' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"', t)))
    if target in label:
        b = list(map(int, re.findall(r'\d+', re.search(r'bounds="([^"]*)"', t).group(1))))
        hits.append(f"{(b[0] + b[2]) // 2} {(b[1] + b[3]) // 2}")
print(hits[n - 1] if len(hits) >= n else '')
PY
)
  [ -n "$xy" ] || return 1
  adb shell input tap $xy
}

# type_in n text: types into the n-th text field.
type_in() {
  dump
  local xy
  xy=$(python3 - "$UI" "$1" <<'PY'
import re, sys
f = re.findall(r'class="android.widget.EditText"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', open(sys.argv[1]).read())[int(sys.argv[2]) - 1]
print((int(f[0]) + int(f[2])) // 2, (int(f[1]) + int(f[3])) // 2)
PY
)
  adb shell input tap $xy; sleep 0.6
  adb shell input text "$2"; sleep 0.4
}

# scroll_to "text": swipes up until "text" is on screen.
scroll_to() {
  for _ in $(seq 1 10); do
    dump; grep -qF "$1" "$UI" && return 0
    adb shell input swipe 540 1600 540 1000 400; sleep 1
  done
  return 1
}

swipe_up() { adb shell input swipe 540 "${2:-1700}" 540 "$((${2:-1700} - $1))" 600; sleep 1.5; }
tab() { tap "$1"; sleep 2; }
shot() { sleep 1.5; adb exec-out screencap -p > "$OUT/$1.png"; echo "saved $1.png"; }

echo "Building and installing the debug APK..."
(cd "$ROOT" && flutter build apk --debug >/dev/null)
adb install -r "$ROOT/build/app/outputs/flutter-apk/app-debug.apk" >/dev/null
adb shell pm clear $PKG >/dev/null

echo "Demo mode on the status bar..."
adb shell settings put global sysui_demo_allowed 1
adb shell am broadcast -a com.android.systemui.demo -e command enter >/dev/null
adb shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 1200 >/dev/null
adb shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false >/dev/null
adb shell am broadcast -a com.android.systemui.demo -e command network -e wifi show -e level 4 -e fully true >/dev/null
adb shell am broadcast -a com.android.systemui.demo -e command network -e mobile hide >/dev/null
adb shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false >/dev/null

echo "Creating the demo password and loading demo data..."
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 12
type_in 1 $PASS; type_in 2 $PASS
adb shell input keyevent KEYCODE_BACK; sleep 1
tap "Começar"; sleep 5
tab "Mais"; tap "Configurações"; sleep 2
scroll_to "Carregar dados fictícios"; tap "Carregar dados fictícios"; sleep 8
adb shell input keyevent KEYCODE_BACK; sleep 1

echo "Taking screenshots..."
tab "Início"; shot 01-home

tab "Lançamentos"; shot 02-transactions

tap "Lançamento rápido"; sleep 2
adb shell input text "45000"; sleep 0.5
adb shell input keyevent KEYCODE_BACK; sleep 1
tap "Compras"; sleep 0.8
tap "Crédito"; sleep 1.5
scroll_to "Mais uma parcela"
tap "Mais uma parcela"; sleep 0.6; tap "Mais uma parcela"; sleep 0.6
scroll_to "Depois dessa compra"; swipe_up 300
shot 03-quick-entry-credit
adb shell input keyevent KEYCODE_BACK; sleep 1
tap "Descartar" || true; sleep 1.5

tab "Cartões"; tap "Cartão Aurora"; sleep 2.5; shot 04-card-bill
adb shell input keyevent KEYCODE_BACK; sleep 1

tab "Investimentos"; shot 05-investments

tab "Mais"; tap "Compromissos"; sleep 2.5; shot 06-commitments
adb shell input keyevent KEYCODE_BACK; sleep 1

tab "Mais"; tap "Relatórios"; sleep 5; shot 07-reports
adb shell input keyevent KEYCODE_BACK; sleep 1

adb shell am broadcast -a com.android.systemui.demo -e command exit >/dev/null
rm -f "$UI"
echo "Done."
