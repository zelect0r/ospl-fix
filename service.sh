#!/system/bin/sh
# Module service.sh boot hook. Run by Magisk, KernelSU and APatch at boot.
# (Magisk additionally keeps the legacy /data/adb/service.d copy installed by
# customize.sh; running the fix twice is harmless because it is idempotent.)
# The script itself handles the disable/safemode flags.

sh /data/adb/modules/ospl-fix/scripts/fix.sh
exit 0
