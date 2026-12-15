# OTA Security Patch Level Fix

![](https://raw.githubusercontent.com/zelect0r/zamr/main/assets/zelect0r-banner.png)

A small root module for **Magisk / KernelSU / APatch** that makes the built-in OTA updater work again when an integrity module has spoofed the security patch level to an incorrect date.

> **MMRL:** Please use [MMRL v34016](https://github.com/MMRLApp/MMRL/releases/tag/v34016) with [ZAMR](https://github.com/zelect0r/zamr) (MMRL base URL: https://zelect0r.github.io/zamr/). Other MMRL versions are currently broken.

<details>
<summary>Changelog: changes since v1.2</summary>

### v2.1: Fix SPL patching on KernelSU / APatch

- Fixed "Error" when applying the fix on KernelSU or APatch: `resetprop` is
  now located on all root solutions (APatch `/data/adb/ap/bin`, Magisk
  `/data/adb/magisk`, KernelSU `/data/adb/ksu/bin`), matching the lookup used
  by the rdes project.
- The boot fix now also runs through the module's `service.sh` hook, which
  Magisk, KernelSU and APatch execute; the legacy `/data/adb/service.d` copy
  is kept for older Magisk setups, and the WebUI accepts both.
- Errors are now printed to stderr, so the WebUI shows the real cause instead
  of a generic "Error", and a failed system SPL write no longer reports
  success.

### v2.0: WebUI overhaul - themes and 23 languages

- Added a complete Material 3 theme system to the WebUI: **Dark**
  (default), **Light** and **AMOLED** modes plus 16 accent colors (blue,
  green, red, purple, orange, cyan, pink, yellow, teal, indigo, slate,
  lime, brown, magenta, mint, crimson). They tint buttons, menus,
  highlights and scrollbars; the mode and accent choices are remembered.
- Extended the WebUI language list to 23 languages (added Korean, Turkish,
  Swedish, Norwegian and Ukrainian). Every label, message and verdict is
  translated, including the new theme and accent menus.

</details>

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

At boot the module fix runs through the module's `service.sh` hook (Magisk,
KernelSU and APatch). Installing additionally places a legacy copy at
`/data/adb/service.d/ospl-fix.sh` for older Magisk setups; running the fix
twice is harmless because it is idempotent. It corrects the spoofed system
SPL without overwriting Integrity Box's `prop.sh`.

## How do I recognize the problem?

- The OTA updater aborts after downloading with a “downgrade” / `post-security-patch-level` error.
- `getprop ro.build.version.security_patch` shows a later date than `/system/build.prop`.
- An integrity module was updated recently and OTA updates have failed ever since.

## Requirements

- Root access via Magisk, KernelSU or APatch
- Android device with `/system/build.prop` containing `ro.build.version.security_patch`
- Optional: Tricky Store for the spoofed `all=` value

## Installation

1. Download the module ZIP from the latest release (for example `ospl-fix-v2.1.zip`) and install it with your root module manager.
2. Reboot (the script is also applied once during installation).
3. Open the module in your root app → **WebUI** → **Check**.

## WebUI

- **Check** - shows the real ROM SPL, the running system SPL, the vendor SPL, the Tricky Store value and a verdict.
- **Apply fix** - runs the script immediately, without a reboot.
- **Show log** - displays `/data/adb/OtaSplFix/fix.log`.
- **🌐 language button** - switches the whole WebUI between 23 languages:
  English, German, French, Spanish, Russian, Polish, Chinese, Danish, Finnish,
  Greek, Italian, Japanese, Dutch, Czech, Hindi, Arabic, Brazilian Portuguese,
  Indonesian, Korean, Turkish, Swedish, Norwegian and Ukrainian. It follows the
  system/WebView language by default and remembers a manual choice.
  **Auto (system)** restores automatic detection. The menu uses the shared
  `webroot/i18n.js` helper, each module keeps its own dictionary. Arabic switches
  the WebUI to right-to-left layout.
- **🌙 theme button** - switches between **Dark** (default), **Light** and
  **AMOLED** modes. The choice is remembered.
- **🎨 accent button** - picks one of 16 accent colors (blue, green, red,
  purple, orange, cyan, pink, yellow, teal, indigo, slate, lime, brown,
  magenta, mint, crimson) that tint buttons, menus and highlights. The choice
  is remembered.

There is deliberately no free date field: the date the OTA updater expects is always the real SPL from `/system/build.prop`. An incorrect higher date is exactly the problem this module fixes.

An **Action button** in the root app also runs the fix and the check directly.

## Notes

- Safemode (`/data/adb/Box-Brain/safemode`) and the `skip` flag are respected.
- With `skip`, the vendor SPL is left untouched, the system SPL is still corrected.
- If the system clock is badly wrong, the ROM SPL is used as the target automatically.
- If another module runs after the ospl-fix boot hook (`service.sh` / `service.d`) and spoofs again, the execution order needs to be checked.
- This module does **not** replace Integrity Box / Tricky Store - it only adds the correct system SPL.

## Uninstallation

Disable or remove the module in your root manager. The `ospl-fix.sh` file in `service.d` is removed automatically, and the module's `service.sh` is removed together with the module.

## Build from source

```sh
./build.sh
```

This creates `ospl-fix.zip` containing `module.prop`, `customize.sh`, `uninstall.sh`, `action.sh`, `service.sh`, `scripts/` and `webroot/`. Releases are published as versioned copies, e.g. `ospl-fix-v2.1.zip`.

## Support

If you find this module useful and would like to support its development and maintenance, you can support me on Ko-fi.

[☕️ Support zelect0r/ospl-fix on Ko-fi](https://ko-fi.com/zelect0r)

Your support helps me continue developing and maintaining. Thank you! ❤️

## License

Copyright (C) 2026 zelect0r

Licensed under the GNU General Public License v3.0 or later.
