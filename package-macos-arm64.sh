#!/usr/bin/env bash
# Build an unsigned macOS arm64 DMG candidate from the development jar.
# This is validation tooling, not a supported or notarized release path.
set -euo pipefail

case "$(uname -s)/$(uname -m)" in
    Darwin/arm64) ;;
    *)
        echo "package-macos-arm64.sh must run on macOS arm64; found $(uname -s)/$(uname -m)" >&2
        exit 1
        ;;
esac

command -v jpackage >/dev/null || {
    echo "jpackage is required; install a JDK that includes it" >&2
    exit 1
}
JPACKAGE="$(command -v jpackage)"
file -Lb "$JPACKAGE" | grep -q 'arm64' || {
    echo "jpackage must come from an arm64 JDK" >&2
    exit 1
}

"$(dirname "$0")/build.sh"

ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/dist/macos-arm64"
rm -rf "$OUT"
mkdir -p "$OUT"

"$JPACKAGE" --type dmg --name OpenSuite \
    --input "$ROOT/dist" \
    --main-jar opensuite.jar \
    --main-class opensuite.ui.Main \
    --dest "$OUT" \
    --mac-package-identifier org.opensuite.app \
    --vendor "Open Suite"

echo "Built unsigned installer candidate: $OUT/OpenSuite-*.dmg"
