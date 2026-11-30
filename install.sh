#!/bin/sh
# Meson install script: copies the themes to <prefix>/<datadir>/icons, symlinks as symlinks (Meson's
# install_subdir() turns symlinks to directories into directories, breaking WhiteSur-light), then
# indexes the icon themes with XDGKit's indexer if it's there.
#
# $1: the icons/ folder, $2: where to install them (datadir/icons), $3: bindir, $4: libdir (relative
# to the prefix, or absolute)
set -e
src="$1"

under_prefix() {
    case "$1" in
        /*) echo "${DESTDIR}$1" ;;
        *) echo "${MESON_INSTALL_DESTDIR_PREFIX}/$1" ;;
    esac
}

dest="$(under_prefix "$2")"
mkdir -p "$dest"
for theme in WhiteSur WhiteSur-light; do
    rm -rf "${dest:?}/$theme"
    cp -RP --preserve=mode,timestamps "$src/$theme" "$dest/"
done

# Index the themes, so Cuarzo's apps find their icons quickly. Not when staging (DESTDIR, e.g. a
# distro package: its triggers run the indexer when installed), and only as root (it writes the
# system cache). The indexer may have been installed in this same run (e.g. Cuarzo's build, in
# /usr/local, which isn't always in root's PATH or the linker's paths).
[ -n "$DESTDIR" ] && exit 0

indexer="$(under_prefix "$3")/cz-xdgkit-icon-theme-indexer"
[ -x "$indexer" ] || indexer="$(command -v cz-xdgkit-icon-theme-indexer || true)"

if [ -z "$indexer" ]; then
    echo "cz-icon-theme: XDGKit's indexer isn't installed, icon themes not indexed"
elif [ "$(id -u)" != 0 ]; then
    echo "cz-icon-theme: run 'sudo cz-xdgkit-icon-theme-indexer' to index the icon themes"
else
    echo "cz-icon-theme: indexing the icon themes ($indexer)"
    LD_LIBRARY_PATH="$(under_prefix "$4")${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$indexer" > /dev/null ||
        echo "cz-icon-theme: indexing failed, run 'sudo cz-xdgkit-icon-theme-indexer'"
fi
