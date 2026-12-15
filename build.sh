#!/bin/sh
# Builds the flashable module ZIP.

set -e
cd "$(dirname "$0")"

OUT="ospl-fix.zip"
rm -f "$OUT"

python3 - <<'PY'
import os, zipfile

out = "ospl-fix.zip"
include = [
    "module.prop",
    "customize.sh",
    "uninstall.sh",
    "action.sh",
    "service.sh",
    "README.md",
    "scripts",
    "webroot",
]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for entry in include:
        if os.path.isfile(entry):
            z.write(entry, entry)
        elif os.path.isdir(entry):
            for root, dirs, files in os.walk(entry):
                dirs[:] = [d for d in dirs if d != "__pycache__"]
                for name in files:
                    path = os.path.join(root, name)
                    z.write(path, os.path.relpath(path, "."))
print("built:", out)
PY
