#!/system/bin/sh
# Runs when the module is installed.

MODPATH="${MODPATH:-/data/adb/modules/ospl-fix}"
BOOT="/data/adb/service.d"

# The module service.sh is the boot hook for Magisk, KernelSU and APatch.
# Keep the legacy service.d copy for older Magisk setups that only honour
# /data/adb/service.d.
mkdir -p "$BOOT"
cp "$MODPATH/scripts/fix.sh" "$BOOT/ospl-fix.sh"
chown 0:0 "$BOOT/ospl-fix.sh" 2>/dev/null
chmod 0755 "$BOOT/ospl-fix.sh" "$MODPATH/service.sh" "$MODPATH/scripts/fix.sh" 2>/dev/null

# Apply once during installation so no reboot is needed.
sh "$BOOT/ospl-fix.sh" || true

if command -v ui_print >/dev/null 2>&1; then
    ui_print "- ospl-fix installed"
    ui_print "- service.d/ospl-fix.sh created"
else
    echo "- ospl-fix installed"
fi
