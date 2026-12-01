#!/bin/bash
# Adds the kotlin-ls package (the Kotlin language server of fwcd) to a termux-packages checkout.
# Usage: overlay/kotlin-ls.sh <termux-packages-dir>
set -euo pipefail

TARGET="${1:?usage: kotlin-ls.sh <termux-packages-dir>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$TARGET/packages/kotlin-ls"

[ -d "$TARGET/packages" ] || { echo "missing $TARGET/packages" >&2; exit 1; }
if [ -e "$DEST" ]; then
	echo "error: $DEST already exists upstream; review this overlay" >&2
	exit 1
fi

mkdir -p "$DEST"
cp "$HERE/kotlin-ls/build.sh" "$HERE/kotlin-ls/kotlin-ls.in" "$HERE/kotlin-ls/kls-classpath.in" "$DEST/"
bash -n "$DEST/build.sh" || { echo "error: kotlin-ls build script does not parse" >&2; exit 1; }
echo "kotlin-ls: package added"
