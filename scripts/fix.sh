#!/system/bin/sh
# OTA SPL Fix - runs at boot from the module service.sh (Magisk/KernelSU/
# APatch) or the legacy /data/adb/service.d/ospl-fix.sh, and can also be
# called manually from the WebUI or the action button.

LOG_DIR="/data/adb/OtaSplFix"
LOG_FILE="$LOG_DIR/fix.log"
MODULE="/data/adb/modules/ospl-fix"
FAIL=0

mkdir -p "$LOG_DIR" 2>/dev/null

log() {
    printf '%s | %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$LOG_FILE" 2>/dev/null
}

# Report a fatal error on the log AND on stderr, so the WebUI shows the real
# reason instead of a generic "Error".
fatal() {
    log "ERROR: $1"
    echo "ERROR: $1" >&2
    exit 1
}

log "--- Start ---"

# Module disabled or safemode -> do not change anything
[ -f "$MODULE/disable" ] && { log "Module disabled, skipping"; exit 0; }
[ -f /data/adb/Box-Brain/safemode ] && { log "Safemode active, skipping"; exit 0; }

# Locate resetprop. It lives in different places depending on the root
# solution: Magisk (/data/adb/magisk), KernelSU (/data/adb/ksu/bin) and
# APatch (/data/adb/ap/bin). Same search order as the rdes project.
RESETPROP=""
for _R in "$(command -v resetprop 2>/dev/null)" \
          /data/adb/ap/bin/resetprop /data/adb/magisk/resetprop \
          /data/adb/ksu/bin/resetprop; do
    [ -n "$_R" ] && [ -x "$_R" ] && { RESETPROP="$_R"; break; }
done
[ -n "$RESETPROP" ] || fatal "resetprop not found (Magisk/KernelSU/APatch)"

# Read the real SPL from the ROM file, not from getprop (which may be spoofed)
REAL=""
for file in /system/build.prop /system/system/build.prop; do
    [ -r "$file" ] || continue
    REAL="$(grep -m1 '^ro.build.version.security_patch=' "$file" 2>/dev/null | cut -d= -f2)"
    [ -n "$REAL" ] && break
done
[ -n "$REAL" ] || REAL="$(getprop ro.system.build.version.security_patch 2>/dev/null)"
[ -n "$REAL" ] || fatal "no real SPL found"

# Target for vendor SPL / Tricky Store: max(ROM SPL, current month on the 5th)
MONTH="$(date +%Y-%m)-05"
TARGET="$(printf '%s\n%s\n' "$REAL" "$MONTH" | sort -r | head -n 1)"
[ -n "$TARGET" ] || TARGET="$REAL"

log "ROM SPL=$REAL target=$TARGET"

# The system SPL is ALWAYS reset to the real value - this is the OTA fix
CURRENT="$(getprop ro.build.version.security_patch 2>/dev/null)"
if [ "$CURRENT" = "$REAL" ]; then
    log "System SPL already correct: $REAL"
elif "$RESETPROP" ro.build.version.security_patch "$REAL" 2>/dev/null; then
    log "System SPL corrected: $CURRENT -> $REAL"
else
    log "ERROR: could not set system SPL (current: $CURRENT)"
    echo "ERROR: could not set system SPL (current: $CURRENT)" >&2
    FAIL=1
fi

# Vendor SPL and Tricky Store stay spoofed (for Play Integrity only)
mkdir -p /data/adb/tricky_store 2>/dev/null
printf 'all=%s\n' "$TARGET" > /data/adb/tricky_store/security_patch.txt 2>/dev/null \
    && log "Tricky Store: all=$TARGET" \
    || log "ERROR: Tricky Store file not writable"

if [ -f /data/adb/Box-Brain/skip ]; then
    log "skip flag active, vendor SPL untouched"
else
    VENDOR="$(getprop ro.vendor.build.security_patch 2>/dev/null)"
    if [ "$VENDOR" = "$TARGET" ]; then
        log "Vendor SPL already correct: $TARGET"
    elif "$RESETPROP" ro.vendor.build.security_patch "$TARGET" 2>/dev/null; then
        log "Vendor SPL set: $VENDOR -> $TARGET"
    else
        log "ERROR: could not set vendor SPL (current: $VENDOR)"
    fi
fi

log "--- End ---"
exit "$FAIL"
