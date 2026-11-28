#!/system/bin/sh
# Magisk/KernelSU action button: apply the fix and show the result.

MODPATH="${MODPATH:-/data/adb/modules/ospl-fix}"
sh "$MODPATH/scripts/fix.sh"
echo ""
sh "$MODPATH/webroot/check.sh"
