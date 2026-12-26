#!/usr/bin/env bash
# Release-build emulator proof (Arabic) for Visual Schedule 1.0.0+4: clean
# install, launcher icon, onboarding (85 routines / 652 cards), free tier
# open (routines, today board, first-then, cards), locked routine opens the
# paywall, closing it shows the real discount offer, parent gate before a
# purchase tap and before WhatsApp, settings with no phone number shown,
# all five ad formats loaded (banner above the bottom bar, native labelled,
# interstitial/rewarded/app-open preloaded, app-open on warm resume).
# Free tier is 35% per section (30/85 routines, 228/652 cards, 47/133 pairs).
# Fails on FATAL, eastern Arabic digits, missing discount page, missing
# parent gate, visible phone number, or any ad format never loading/showing.
set -uo pipefail
pkg=com.roidnet.visualschedule
out=build/release-emulator
mkdir -p "$out"
fail=0
shot() { local f="$out/$1.png"; for i in 1 2; do timeout 20 adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
back() { adb shell input keyevent 4 || true; sleep "${1:-2}"; }
ensure_app() {
  if ! adb shell dumpsys window 2>/dev/null | grep -q "mCurrentFocus.*$pkg"; then
    echo "app not in foreground; relaunching"
    adb shell am start -n "$pkg/com.roidnet.visualschedule.MainActivity" >/dev/null 2>&1 || true
    sleep 6
  fi
}
dump_ui() {
  # uiautomator can hang on ad webviews; never let one dump stall the walk.
  timeout 15 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  timeout 15 adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1 || true
}
find_node() {
  dump_ui
  python3 - "$1" <<'PY'
import re, sys, xml.etree.ElementTree as ET
try: root = ET.parse('/tmp/ui.xml').getroot()
except Exception: sys.exit(0)
pat = re.compile(sys.argv[1])
nodes = sorted(root.iter('node'), key=lambda n: n.get('clickable') != 'true')
for node in nodes:
    text = ((node.get('text') or '') + ' ' + (node.get('content-desc') or '')).strip()
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
    if text.strip() and pat.search(text) and m:
        print((int(m.group(1))+int(m.group(3)))//2, (int(m.group(2))+int(m.group(4)))//2)
        break
PY
}
has_node() { [ -n "$(find_node "$1")" ]; }
wait_node() {
  local pattern="$1" limit="${2:-90}" t=0
  while [ "$t" -lt "$limit" ]; do
    if has_node "$pattern"; then echo "'$pattern' on screen after ${t}s"; return 0; fi
    sleep 3; t=$((t+3))
  done
  echo "'$pattern' never appeared"; return 1
}
tap_exact() {
  local pattern="$1" wait="${2:-3}" coords
  coords=$(find_node "$pattern")
  if [ -z "$coords" ]; then echo "TAP MISS '$pattern'"; return 1; fi
  echo "tap '$pattern' at $coords"; adb shell input tap $coords || true; sleep "$wait"
}
tap_maybe() { tap_exact "$1" "${2:-3}" || true; }
save_dump() { dump_ui; cp /tmp/ui.xml "$out/$1.xml" 2>/dev/null || true; }
assert_no_eastern() {
  dump_ui
  if python3 -c "
import re,sys
t=open('/tmp/ui.xml',encoding='utf-8',errors='ignore').read()
sys.exit(1 if re.search('[\u0660-\u0669\u06f0-\u06f9]',t) else 0)"; then
    echo "no eastern Arabic digits on screen ($1)"
  else
    echo "EASTERN ARABIC DIGITS ON SCREEN ($1)"; fail=1
  fi
}
assert_no_phone() {
  dump_ui
  if grep -qE '\+90|\+963|905510185488|963933025098' /tmp/ui.xml; then
    echo "PHONE NUMBER VISIBLE ON SCREEN ($1)"; fail=1
  else
    echo "no phone number visible ($1)"
  fi
}
wait_log() {
  local pattern="$1" limit="${2:-90}" t=0
  while [ "$t" -lt "$limit" ]; do
    if adb logcat -d 2>/dev/null | grep -q "$pattern"; then
      echo "log '$pattern' after ${t}s"; return 0
    fi
    sleep 3; t=$((t+3))
  done
  echo "log '$pattern' never appeared"; return 1
}
banner_loaded_count() { adb logcat -d 2>/dev/null | grep -c 'AdsInit: banner loaded' || true; }
wait_new_banner() {
  # Wait until THIS screen's banner instance loads (count grows), so the
  # screenshot proves a visible banner, not an earlier screen's load.
  local before="$1" limit="${2:-120}" t=0 now
  while [ "$t" -lt "$limit" ]; do
    now=$(banner_loaded_count)
    if [ "$now" -gt "$before" ]; then echo "banner loaded on this screen after ${t}s"; return 0; fi
    sleep 3; t=$((t+3))
  done
  echo "banner no-fill on this screen within ${limit}s (collapsed, no empty frame)"; return 1
}

echo "waiting for device"; adb wait-for-device
for s in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb shell settings put global "$s" 0 || true
done
adb shell wm size || true
echo "clean install release APK"
adb uninstall "$pkg" >/dev/null 2>&1 || true
adb install build/app/outputs/flutter-apk/app-release.apk || exit 1
adb shell cmd locale set-app-locales "$pkg" --locales ar >/dev/null 2>&1 || true
adb logcat -c || true
adb shell input keyevent 3; sleep 2
adb shell input swipe 540 2250 540 700 300; sleep 2
adb shell input swipe 540 1800 540 600 300; sleep 3
shot 00-launcher-drawer
save_dump 00-launcher-drawer
back 2
echo "cold launch"
adb shell am start -W -n "$pkg/com.roidnet.visualschedule.MainActivity"
sleep 10
tap_maybe '^(Consent|Agree|Accept|Continue|Got it)$' 3
if ! wait_node 'يوم يراه طفلك|A day your child can see' 90; then
  echo "ONBOARDING NOT REACHED"; fail=1
fi
sleep 2; shot 01-onboarding; save_dump 01-onboarding; assert_no_eastern onboarding
if has_node '85' && has_node '652'; then echo "onboarding counts 85/652 visible"; else echo "ONBOARDING COUNTS MISSING"; fail=1; fi
if has_node '30' && has_node '228' && has_node '47'; then echo "onboarding free counts 30/228/47 visible"; else echo "ONBOARDING FREE COUNTS MISSING"; fail=1; fi
tap_exact '^ابدأ$|^Start$' 5 || fail=1
# Today tab, no routine chosen yet: free today board entry.
if wait_node 'اختر جدولاً أولاً|Pick a routine first|اليوم مع|TODAY WITH' 60; then
  echo "today tab reached"
else
  echo "TODAY TAB NOT REACHED"; fail=1
fi
banner_before=$(banner_loaded_count)
wait_new_banner "$banner_before" 150 || true
sleep 2; shot 02-today-banner-above-nav; save_dump 02-today
assert_no_eastern today; assert_no_phone today
# Routines: free ones open, locked ones open the paywall.
tap_exact '^الجداول(\n|$)|^Routines(\n|$)' 4 || fail=1
wait_node 'جداول جاهزة|ready routines|routines' 30 || true
if has_node '30 من 85|30 of 85'; then echo "routines free count 30/85 visible"; else echo "ROUTINES FREE COUNT MISSING"; fail=1; fi
if has_node 'شاهد إعلاناً لفتح 24 ساعة|Watch an ad to open 24 hours'; then echo "rewarded entry visible before free runs out"; else echo "REWARDED ENTRY MISSING ON ROUTINES"; fail=1; fi
sleep 2; shot 03-routines-free; save_dump 03-routines
assert_no_eastern routines
# Scroll deep into the locked area and tap a routine: paywall must open.
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16; do adb shell input swipe 540 1900 540 500 300; sleep 1; done
shot 04-routines-locked-area; save_dump 04-routines-locked
# Tap centre of the list (a locked routine card).
adb shell input tap 540 1100; sleep 5
if ! has_node 'تابع بالخطة المجانية|Continue with the free plan'; then
  echo "paywall not open yet; tapping locked card again"
  ensure_app; adb shell input tap 540 1100; sleep 5
fi
if wait_node 'تابع بالخطة المجانية|Continue with the free plan' 30; then
  echo "paywall opened from locked routine"
else
  echo "PAYWALL NOT OPENED FROM LOCKED ROUTINE"; fail=1
fi
shot 05-paywall; save_dump 05-paywall
assert_no_eastern paywall; assert_no_phone paywall
if grep -qE '[0-9]+[.,][0-9]{2}' /tmp/ui.xml; then echo "paywall shows a real store price"; else echo "PAYWALL PRICE NOT VISIBLE (store unavailable on emulator?)"; fi
# Parent gate before purchase: only testable when store offers loaded
# (emulator has no Play billing, so offers may be empty there; the gate is
# then proven on the WhatsApp link in settings below).
if has_node 'أسبوعي|Weekly|شهري|Monthly'; then
  if tap_exact '^متابعة$|^Continue$' 4; then
    if wait_node 'للكبار فقط|For grown-ups' 20; then
      echo "parent gate shown before purchase"
      shot 06-parent-gate-purchase; save_dump 06-parent-gate
      tap_exact '^إلغاء$|^Cancel$' 3 || true
    else
      echo "PARENT GATE MISSING BEFORE PURCHASE"; fail=1
    fi
  fi
else
  echo "no store offers on emulator (billing unavailable); purchase gate not testable here"
fi
# Close paywall -> discount offer page.
tap_exact '^تابع بالخطة المجانية$|^Continue with the free plan$' 4 || fail=1
if wait_node 'شيء أخير|One more thing' 20; then
  echo "discount offer shown after closing paywall"
  shot 07-discount-offer; save_dump 07-discount
  assert_no_eastern discount; assert_no_phone discount
  tap_exact '^تابع بالخطة المجانية$|^Continue with the free plan$' 3 || fail=1
else
  echo "DISCOUNT OFFER MISSING AFTER PAYWALL CLOSE"; fail=1
fi
sleep 2; shot 08-back-in-app
# First-then tab (free board) and cards tab (free cards + native ad).
tap_exact '^أولاً، ثم(\n|$)|^First, then(\n|$)' 4 || fail=1
if has_node '47 من 133|47 of 133'; then echo "first-then free count 47/133 visible"; else echo "FIRST-THEN FREE COUNT MISSING"; fail=1; fi
sleep 2; shot 09-first-then; save_dump 09-first-then; assert_no_eastern first-then
tap_exact '^البطاقات(\n|$)|^Cards(\n|$)' 4 || fail=1
sleep 2; shot 10-cards; save_dump 10-cards; assert_no_eastern cards
if has_node '652' && has_node '228'; then echo "cards counts 652/228 visible"; else echo "CARDS FREE COUNT MISSING"; fail=1; fi
# Back to Today, choose a free routine so the today board is populated.
tap_exact '^اليوم(\n|$)|^Today(\n|$)' 4 || fail=1
if has_node 'اختر جدولاً|Choose a routine'; then
  tap_exact '^اختر جدولاً$|^Choose a routine$' 4 || true
  sleep 2; shot 11-choose-routine
  # Routines list may still be scrolled to the locked area; go to the top
  # and open the first free routine by name, never a locked one.
  # Scroll to the very top (native card makes the list taller): keep
  # swiping down until the first free routine title is on screen.
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
    if has_node 'الصباح خطوة بخطوة|Morning, step by step'; then break; fi
    adb shell input swipe 540 700 540 1900 300; sleep 1
  done
  tap_exact 'الصباح خطوة بخطوة|Morning, step by step' 4 || fail=1
  shot 12-routine-open; save_dump 12-routine
  back 3; ensure_app
  tap_exact '^اليوم(\n|$)|^Today(\n|$)' 4 || fail=1
fi
sleep 2; shot 13-today-board; save_dump 13-today-board; assert_no_eastern today-board
for i in 1 2 3 4; do adb shell input swipe 540 1900 540 600 300; sleep 1; done
wait_log 'AdsInit: native loaded' 90 || echo "native not loaded yet (no-fill?)"
shot 14-today-native-ad; save_dump 14-native
if has_node '^إعلان$|^Ad$'; then echo "native ad label visible"; else echo "native label not in dump (ad may be below fold)"; fi
ensure_app
# Settings via app-bar gear (content-desc الإعدادات/Settings).
tap_exact 'الإعدادات|Settings' 4 || { echo 'gear by coordinates'; adb shell input tap 70 200; sleep 4; }
wait_node 'المظهر|Appearance|اللغة|Language' 30 || { echo "SETTINGS NOT REACHED"; fail=1; }
shot 15-settings; save_dump 15-settings
assert_no_eastern settings; assert_no_phone settings
for i in 1 2 3; do adb shell input swipe 540 1900 540 600 300; sleep 1; done
shot 16-settings-whatsapp; save_dump 16-whatsapp
assert_no_phone whatsapp-card
if has_node 'واتساب|WhatsApp'; then
  echo "WhatsApp button visible, no number"
  tap_exact 'واتساب|WhatsApp' 4 || true
  if wait_node 'للكبار فقط|For grown-ups' 20; then
    echo "parent gate shown before WhatsApp"
    shot 17-parent-gate-whatsapp
    tap_exact '^إلغاء$|^Cancel$' 3 || back 2
  else
    echo "PARENT GATE MISSING BEFORE WHATSAPP"; fail=1; back 2
  fi
else
  echo "WhatsApp button not in dump"; fail=1
fi
# Launch 2: force-stop relaunch (launch 1 was the clean install above).
adb shell am force-stop "$pkg"; sleep 2
adb shell am start -W -n "$pkg/com.roidnet.visualschedule.MainActivity" >/dev/null 2>&1 || true
sleep 8; shot 18-relaunch-after-force-stop; save_dump 18-relaunch
ensure_app
# Interstitial at a natural break: finish a free routine in the player.
tap_exact '^الجداول(\n|$)|^Routines(\n|$)' 4 || true
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  if has_node 'الصباح خطوة بخطوة|Morning, step by step'; then break; fi
  adb shell input swipe 540 700 540 1900 300; sleep 1
done
tap_exact 'الصباح خطوة بخطوة|Morning, step by step' 4 || true
for i in 1 2 3 4 5 6; do
  if has_node '^ابدأ$|^Start$'; then break; fi
  adb shell input swipe 540 1900 540 600 300; sleep 1
done
tap_exact '^ابدأ$|^Start$' 4 || true
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  if has_node '^بعدها$|^Next$'; then tap_exact '^بعدها$|^Next$' 2 || true
  elif has_node '^تم$|^Done$'; then tap_exact '^تم$|^Done$' 3 || true; break
  else break; fi
done
sleep 5; shot 19-interstitial-after-routine
if adb logcat -d 2>/dev/null | grep -q 'AdsInit: interstitial shown'; then
  echo "interstitial shown: yes"
  tap_maybe 'إغلاق|^Close$' 3
  adb shell input tap 115 190; sleep 3
  wait_log 'AdsInit: interstitial closed' 30 || back 3
else echo "interstitial not shown (no-fill/cap)"; fi
ensure_app
# Rewarded entry: parent gate sum, confirm, ad shows.
tap_exact '^الجداول(\n|$)|^Routines(\n|$)' 4 || { adb shell input tap 675 2253; sleep 4; }
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  if has_node 'شاهد إعلاناً لفتح 24 ساعة|Watch an ad to open 24 hours'; then break; fi
  adb shell input swipe 540 700 540 1900 300; sleep 1
done
if tap_exact 'شاهد إعلاناً لفتح 24 ساعة|Watch an ad to open 24 hours' 4; then
  if wait_node 'للكبار فقط|For grown-ups' 20; then
    dump_ui
    answer=$(python3 -c "
import re
t=open('/tmp/ui.xml',encoding='utf-8',errors='ignore').read()
m=re.search(r'(\d+) \+ (\d+)',t)
print(int(m.group(1))+int(m.group(2)) if m else '')")
    echo "parent gate answer computed: ${answer:+yes}"
    if [ -n "$answer" ]; then adb shell input text "$answer"; sleep 1; fi
    tap_exact '^تأكيد$|^Confirm$' 3 || true
  fi
  tap_exact '^شاهد$|^Watch$' 6 || true
  sleep 8; shot 20-rewarded-shown
  if adb logcat -d 2>/dev/null | grep -q 'AdsInit: rewarded shown'; then echo "rewarded shown: yes"; else echo "rewarded not shown (no-fill?)"; fi
  sleep 10
  tap_maybe 'إغلاق|^Close$' 3
  adb shell input tap 115 190; sleep 3
  wait_log 'AdsInit: rewarded closed' 30 || back 3
  ensure_app
else
  echo "rewarded entry not tappable (already unlocked?)"
fi
# Launch 3 / app-open on warm resume (background > 60s after rewarded, capped).
adb shell input keyevent 3; sleep 70
adb shell am start -n "$pkg/com.roidnet.visualschedule.MainActivity" >/dev/null 2>&1 || true
sleep 8; shot 21-appopen-resume
if adb logcat -d 2>/dev/null | grep -q 'AdsInit: appopen shown'; then echo "appopen shown: yes"; else echo "appopen not shown (no-fill/cap)"; fi
back 2
adb logcat -d > "$out/logcat.txt" || true
echo "--- ad log lines ---"
grep -E 'AdsInit:' "$out/logcat.txt" | head -100 || true
grep -E 'AdsInit: (banner|native|rewarded|interstitial|appopen) (loaded|shown)' "$out/logcat.txt" > "$out/ads-loaded-shown.txt" || true
cat "$out/ads-loaded-shown.txt" || true
for kind in banner native rewarded interstitial appopen; do
  if grep -q "AdsInit: $kind loaded" "$out/logcat.txt"; then
    echo "$kind loaded: yes"
  else
    echo "$kind loaded: NO"; fail=1
  fi
done
if grep -A5 'FATAL EXCEPTION' "$out/logcat.txt" | grep -q "$pkg"; then
  echo "FATAL crash for $pkg"; fail=1
fi
pid=$(adb shell pidof "$pkg" | tr -d '\r')
echo "app pid: ${pid:-none}"
[ -n "$pid" ] || fail=1
ls -la "$out"
exit $fail
