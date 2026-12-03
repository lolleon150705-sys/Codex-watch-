#!/usr/bin/env bash
set -euo pipefail

apk=${1:?Usage: ./scripts/smoke-test-android.sh APK}
test -r "$apk"
serial=${ANDROID_SERIAL:-emulator-5554}
if [[ "$serial" != emulator-* ]]; then
    echo 'Select an Android emulator for this smoke test.' >&2
    exit 1
fi
adb=("${ANDROID_HOME:+$ANDROID_HOME/platform-tools/}adb" -s "$serial")
package=nodomain.freeyourgadget.gadgetbridge.watch6

foreground() {
    local package_name=$1
    local focus
    for _ in {1..20}; do
        focus=$(timeout 8 "${adb[@]}" shell dumpsys window | grep '^ *mCurrentFocus=' || true)
        if [[ "$focus" == *"$package_name/"* ]]; then
            printf '%s\n' "$focus"
            return 0
        fi
        if [[ "$focus" == *'Application Not Responding: com.android.systemui'* ]]; then
            printf 'Android System UI is unresponsive: %s\n' "$focus" >&2
            return 1
        fi
        sleep 3
    done
    printf 'Expected %s in the foreground. Last focus: %s\n' "$package_name" "$focus" >&2
    return 1
}

[[ $("${adb[@]}" shell getprop sys.boot_completed | tr -d '\r') == 1 ]]
"${adb[@]}" shell input keyevent KEYCODE_WAKEUP
"${adb[@]}" shell wm dismiss-keyguard
if ! (timeout 90 "${adb[@]}" shell am start -W -a android.settings.SETTINGS && foreground com.android.settings); then
    echo 'Android emulator failed its Settings check before APK installation.' >&2
    exit 1
fi

"${adb[@]}" install -r -g "$apk"
installed_path=$("${adb[@]}" shell pm path "$package" | tr -d '\r')
[[ "$installed_path" == package:* && "$installed_path" != *$'\n'* ]]
expected_digest=$(sha256sum "$apk" | cut -d ' ' -f 1)
installed_digest=$("${adb[@]}" shell sha256sum "${installed_path#package:}" | cut -d ' ' -f 1)
if [[ "$installed_digest" != "$expected_digest" ]]; then
    echo 'The installed Watch 6 package does not match the supplied APK.' >&2
    exit 1
fi
printf '%s\n' "$installed_path"
launcher=$("${adb[@]}" shell cmd package resolve-activity --brief -a android.intent.action.MAIN \
    -c android.intent.category.LAUNCHER "$package" | tr -d '\r' | tail -1)
[[ "$launcher" == "$package/"* ]]
launch=$(timeout 90 "${adb[@]}" shell am start -W -n "$launcher")
printf '%s\n' "$launch"
grep -q '^Status: ok' <<< "$launch"
foreground "$package"
sleep 3
foreground "$package"
printf 'APK installed and reached the foreground on Android %s.\n' \
    "$("${adb[@]}" shell getprop ro.build.version.release | tr -d '\r')"
