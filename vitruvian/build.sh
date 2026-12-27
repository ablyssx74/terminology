#!/bin/sh
# Terminology for Vitruvian, on efl-vitruvian (see that repository). Run from the source folder.
#   vitruvian/build.sh [DESTDIR]
set -e
P=/usr/lib/efl-vitruvian
export PKG_CONFIG_PATH=$P/lib/pkgconfig PATH=$P/bin:$PATH
export CFLAGS=-D__VOS__=1 CXXFLAGS="$(pkg-config --cflags vos)" LDFLAGS="-Wl,-rpath,$P/lib -lroot"
[ -f build/build.ninja ] || meson setup build --prefix=$P --libdir=lib --buildtype=release
ninja -C build
[ -z "${1:-}" ] || DESTDIR=$1 meson install -C build --no-rebuild
