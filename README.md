# OTA Security Patch Level Fix

![](./assets/banner.webp)

A small root module for **Magisk / KernelSU / APatch** that makes the built-in OTA updater work again when an integrity module has spoofed the security patch level to an incorrect date.

> **MMRL:** Please use [MMRL v34016](https://github.com/MMRLApp/MMRL/releases/tag/v34016) with [ZAMR](https://github.com/zelect0r/zamr) (MMRL base URL: https://zelect0r.github.io/zamr/). Other MMRL versions are currently broken.

## What is it for?

Modules such as Integrity Box, Play Integrity Fix/Fork or Tricky add-ons set

```text
ro.build.version.security_patch
```

to an artificially new date at boot. The OTA updater (`update_engine`) compares this value with the `post-security-patch-level` of the OTA package. If the set value is **higher** than the one in the package, the update is aborted as an alleged downgrade - even though the ROM is actually up to date.

**The fix is not to guess a different desired date, but to restore the real SPL of the ROM.**

At boot this module sets:

| Property / file | Value | Why |
|---|---|---|
| `ro.build.version.security_patch` | Value from `/system/build.prop` | The OTA updater must never see a higher SPL than the ROM actually has |
| `ro.vendor.build.security_patch` | `max(ROM SPL, current month on the 5th)` | Kept spoofed for Play Integrity |
| `/data/adb/tricky_store/security_patch.txt` | `all=<same value>` | Keeps Tricky Store on the current date |

The module installs `/data/adb/service.d/ospl-fix.sh`. It corrects the spoofed system SPL without overwriting Integrity Box's `prop.sh`.

## How do I recognize the problem?

- The OTA updater aborts after downloading with a “downgrade” / `post-security-patch-level` error.
- `getprop ro.build.version.security_patch` shows a later date than `/system/build.prop`.
- An integrity module was updated recently and OTA updates have failed ever since.

## Requirements

- Root access via Magisk, KernelSU or APatch
- Android device with `/system/build.prop` containing `ro.build.version.security_patch`
- Optional: Tricky Store for the spoofed `all=` value

## Installation

1. Install `ospl-fix.zip` with your root module manager.
2. Reboot (the script is also applied once during installation).
3. Open the module in your root app → **WebUI** → **Check**.

## WebUI

- **Check** - shows the real ROM SPL, the running system SPL, the vendor SPL, the Tricky Store value and a verdict.
- **Apply fix** - runs the script immediately, without a reboot.
- **Show log** - displays `/data/adb/OtaSplFix/fix.log`.
- **🌐 language button** - switches the whole WebUI between English, German,
  French, Spanish, Russian, Polish, Chinese, Danish, Finnish, Greek, Italian,
  Japanese, Dutch, Czech, Hindi, Arabic, Brazilian Portuguese and Indonesian. It
  follows the system/WebView language by default and remembers a manual choice.
  **Auto (system)** restores automatic detection. The menu uses the shared
  `webroot/i18n.js` helper, each module keeps its own dictionary. Arabic switches
  the WebUI to right-to-left layout.

There is deliberately no free date field: the date the OTA updater expects is always the real SPL from `/system/build.prop`. An incorrect higher date is exactly the problem this module fixes.

An **Action button** in the root app also runs the fix and the check directly.

## Notes

- Safemode (`/data/adb/Box-Brain/safemode`) and the `skip` flag are respected.
- With `skip`, the vendor SPL is left untouched, the system SPL is still corrected.
- If the system clock is badly wrong, the ROM SPL is used as the target automatically.
- If another module runs after `ospl-fix.sh` and spoofs again, the execution order needs to be checked.
- This module does **not** replace Integrity Box / Tricky Store - it only adds the correct system SPL.

## Uninstallation

Disable or remove the module in your root manager. The `ospl-fix.sh` file in `service.d` is removed automatically.

## Build from source

```sh
./build.sh
```

This creates `ospl-fix.zip` containing `module.prop`, `customize.sh`, `uninstall.sh`, `action.sh`, `scripts/` and `webroot/`.

## Support

If you find ZAMR useful and would like to support its development and maintenance, you can support me on Ko-fi.

[☕️ Support zelect0r/ospl-fix on Ko-fi](https://ko-fi.com/zelect0r)

Your support helps me continue developing and maintaining. Thank you! ❤️

## License

Copyright (C) 2026 zelect0r

Licensed under the GNU General Public License v3.0 or later.
