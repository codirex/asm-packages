#!/bin/bash
# Moves the aapt package (aapt, aapt2, aidl, zipalign) to android-17.0.0_r1.
# Termux builds it from the 16.0.0.4 tag of termux/android-build-tools (aapt2 2.20). The project
# follows AOSP and its master branch is already on android-17.0.0_r1 (commit ee7f70b), but no tag
# has been made yet, so the source is taken from master. The build prints the commit it used.
# Usage: overlay/aapt17.sh <termux-packages-dir>
set -euo pipefail

TARGET="${1:?usage: aapt17.sh <termux-packages-dir>}"
FILE="$TARGET/packages/aapt/build.sh"

[ -f "$FILE" ] || { echo "error: $FILE is missing" >&2; exit 1; }
if ! grep -qE '^TERMUX_PKG_VERSION="16\.' "$FILE"; then
	echo "aapt: upstream is no longer 16.x, so this overlay is not needed or must be reviewed"
	grep -n 'TERMUX_PKG_VERSION' "$FILE" || true
	exit 0
fi

sed -i -E 's|^TERMUX_PKG_VERSION=.*|TERMUX_PKG_VERSION="17.0.0.1"|' "$FILE"
sed -i -E '/^TERMUX_PKG_REVISION=/d' "$FILE"
sed -i -E 's|^TERMUX_PKG_GIT_BRANCH=.*|TERMUX_PKG_GIT_BRANCH=master|' "$FILE"

cat >> "$FILE" <<'EOF'

termux_step_post_get_source() {
	echo "aapt source commit: $(git -C "$TERMUX_PKG_SRCDIR" rev-parse HEAD 2>/dev/null || echo unknown) (expected ee7f70b4499fcea5569f0428a538f18671d71840 or newer)"
}

# The Termux patches were written for 16.0.0_r4. The upstream project ships its own patches for
# 17 (applied by cmake), so each Termux patch is tried on its own: a patch that no longer applies
# is reported and skipped, and the build shows whether the rest is enough.
termux_step_patch_package() {
	cd "$TERMUX_PKG_SRCDIR"
	local failed="" applied="" patch
	for patch in $(find "$TERMUX_PKG_BUILDER_DIR" -mindepth 1 -maxdepth 1 -name '*.patch' | sort); do
		if sed \
			-e "s%\@TERMUX_PREFIX\@%${TERMUX_PREFIX}%g" \
			-e "s%\@TERMUX_HOME\@%${TERMUX_ANDROID_HOME}%g" \
			-e "s%\@TERMUX_APP_PACKAGE\@%${TERMUX_APP_PACKAGE}%g" \
			"$patch" | patch --silent --forward -p1 --no-backup-if-mismatch; then
			applied+=" $(basename "$patch")"
		else
			failed+=" $(basename "$patch")"
			echo "PATCH SKIPPED: $(basename "$patch")"
			find . -name '*.rej' -print -delete
		fi
	done
	echo "aapt patches applied:$applied"
	echo "aapt patches skipped:$failed"
}
EOF

bash -n "$FILE" || { echo "error: the aapt build script no longer parses" >&2; exit 1; }
grep -n 'TERMUX_PKG_VERSION\|TERMUX_PKG_GIT_BRANCH' "$FILE"
echo "aapt: now built from android-build-tools master (android-17.0.0_r1)"
