#!/bin/sh
# Meson install script: copies the themes to <prefix>/<datadir>/icons, symlinks as symlinks (Meson's
# install_subdir() turns symlinks to directories into directories, breaking WhiteSur-light).
set -e
# $1: the icons/ folder, $2: where to install them (datadir/icons, relative to the prefix or absolute)
src="$1"
dest="${MESON_INSTALL_DESTDIR_PREFIX}/$2"
case "$2" in /*) dest="${DESTDIR}$2" ;; esac
mkdir -p "$dest"
for theme in WhiteSur WhiteSur-light; do
    rm -rf "${dest:?}/$theme"
    cp -RP --preserve=mode,timestamps "$src/$theme" "$dest/"
done
