#!/system/bin/sh
# Diagnostics output for the WebUI. Lines in KEY=value format.

REAL=""
for file in /system/build.prop /system/system/build.prop; do
    [ -r "$file" ] || continue
    REAL="$(grep -m1 '^ro.build.version.security_patch=' "$file" 2>/dev/null | cut -d= -f2)"
    [ -n "$REAL" ] && break
done
[ -n "$REAL" ] || REAL="$(getprop ro.system.build.version.security_patch 2>/dev/null)"
[ -n "$REAL" ] || REAL="unknown"

SYSTEM="$(getprop ro.build.version.security_patch 2>/dev/null)"
VENDOR="$(getprop ro.vendor.build.security_patch 2>/dev/null)"
TRICKY="$(cat /data/adb/tricky_store/security_patch.txt 2>/dev/null | head -n 1)"
[ -n "$TRICKY" ] || TRICKY="not set"

if [ -f /data/adb/service.d/ospl-fix.sh ] || [ -f /data/adb/modules/ospl-fix/service.sh ]; then
    SERVICE=present
else
    SERVICE=missing
fi

if [ -f /data/adb/Box-Brain/safemode ]; then SAFEMODE=yes; else SAFEMODE=no; fi
if [ -f /data/adb/Box-Brain/skip ]; then SKIP=yes; else SKIP=no; fi

if [ "$SYSTEM" = "$REAL" ]; then
    STATUS=ok
    TEXT="System SPL matches the ROM SPL - OTA should work."
else
    STATUS=blocked
    TEXT="System SPL differs from the ROM SPL - OTA may be rejected as a downgrade."
fi

printf 'REAL=%s\n' "$REAL"
printf 'SYSTEM=%s\n' "${SYSTEM:-not set}"
printf 'VENDOR=%s\n' "${VENDOR:-not set}"
printf 'TRICKY=%s\n' "$TRICKY"
printf 'SERVICE=%s\n' "$SERVICE"
printf 'SAFEMODE=%s\n' "$SAFEMODE"
printf 'SKIP=%s\n' "$SKIP"
printf 'STATUS=%s\n' "$STATUS"
printf 'TEXT=%s\n' "$TEXT"
