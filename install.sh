#!/bin/sh
# Meson install script: copies the themes to <prefix>/<datadir>/icons, symlinks as symlinks (Meson's
# install_subdir() turns symlinks to directories into directories, breaking WhiteSur-light).
set -e
dest="${MESON_INSTALL_DESTDIR_PREFIX}/$1"
case "$1" in /*) dest="${DESTDIR}$1" ;; esac
mkdir -p "$dest"
for theme in WhiteSur WhiteSur-light; do
    rm -rf "${dest:?}/$theme"
    cp -RP --preserve=mode,timestamps "${MESON_SOURCE_ROOT}/icons/$theme" "$dest/"
done
