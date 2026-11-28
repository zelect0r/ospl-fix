#!/system/bin/sh
# Runs when the module is installed.

MODPATH="${MODPATH:-/data/adb/modules/ospl-fix}"
BOOT="/data/adb/service.d"

mkdir -p "$BOOT"
cp "$MODPATH/scripts/fix.sh" "$BOOT/zz-ospl-fix.sh"
chown 0:0 "$BOOT/zz-ospl-fix.sh" 2>/dev/null
chmod 0755 "$BOOT/zz-ospl-fix.sh"

# Apply once during installation so no reboot is needed.
sh "$BOOT/zz-ospl-fix.sh" || true

if command -v ui_print >/dev/null 2>&1; then
    ui_print "- ospl-fix installed"
    ui_print "- service.d/zz-ospl-fix.sh created"
else
    echo "- ospl-fix installed"
fi
