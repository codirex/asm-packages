TERMUX_PKG_HOMEPAGE=https://github.com/fwcd/kotlin-language-server
TERMUX_PKG_DESCRIPTION="Kotlin language server (LSP) by fwcd"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@codirex"
TERMUX_PKG_VERSION="1.3.13"
TERMUX_PKG_SRCURL="https://github.com/fwcd/kotlin-language-server/releases/download/${TERMUX_PKG_VERSION}/server.zip"
TERMUX_PKG_SHA256=4fe7d71d087b307c7869036171bd9d8c6a4284cd7c25b89098b0a24eb2d9b6d2
# The source is a ready zip of jars and a start script: nothing to extract or compile.
TERMUX_PKG_SKIP_SRC_EXTRACT=true
# Plain jars (no native code); they run on the JDK 17 of the userland.
TERMUX_PKG_DEPENDS="openjdk-17"
TERMUX_PKG_PLATFORM_INDEPENDENT=true

termux_step_make_install() {
	local zip="$TERMUX_PKG_CACHEDIR/kotlin-language-server-${TERMUX_PKG_VERSION}.zip"
	termux_download "$TERMUX_PKG_SRCURL" "$zip" "$TERMUX_PKG_SHA256"

	local tmp="$TERMUX_PKG_TMPDIR/kls"
	rm -rf "$tmp"
	mkdir -p "$tmp"
	unzip -q "$zip" -d "$tmp"

	mkdir -p "$TERMUX_PREFIX/opt"
	rm -rf "$TERMUX_PREFIX/opt/kotlin-ls"
	cp -r "$tmp/server" "$TERMUX_PREFIX/opt/kotlin-ls"
	rm -f "$TERMUX_PREFIX/opt/kotlin-ls/licenseReport.html"
	# The start script of Gradle names /bin/sh, which does not exist here.
	sed -i "1s|.*|#!$TERMUX_PREFIX/bin/sh|" "$TERMUX_PREFIX/opt/kotlin-ls/bin/kotlin-language-server"
	chmod 700 "$TERMUX_PREFIX/opt/kotlin-ls/bin/kotlin-language-server"

	mkdir -p "$TERMUX_PREFIX/bin"
	sed -e "s|@TERMUX_PREFIX@|$TERMUX_PREFIX|g" "$TERMUX_PKG_BUILDER_DIR/kotlin-ls.in" > "$TERMUX_PREFIX/bin/kotlin-ls"
	chmod 700 "$TERMUX_PREFIX/bin/kotlin-ls"
	sed -e "s|@TERMUX_PREFIX@|$TERMUX_PREFIX|g" "$TERMUX_PKG_BUILDER_DIR/kls-classpath.in" > "$TERMUX_PREFIX/bin/kls-classpath"
	chmod 700 "$TERMUX_PREFIX/bin/kls-classpath"
}
