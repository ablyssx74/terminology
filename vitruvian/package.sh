#!/bin/sh
# Builds terminology-vitruvian_<version>_amd64.deb from what vitruvian/build.sh installed into DESTDIR.
#   vitruvian/package.sh DESTDIR [OUTDIR]
set -e
ver=1.14.0-2
P=usr/lib/efl-vitruvian
here=$(cd "$(dirname "$0")/.." && pwd)
out=${2:-.}
root=$(mktemp -d); chmod 755 "$root"
mkdir -p "$root/DEBIAN" "$root/$P/bin" "$root/system/apps" "$root/system/bin" "$root/usr/share/doc/terminology-vitruvian" \
	"$root/system/data/deskbar/menu/Applications"
cp -a "$1/$P/share" "$root/$P"/
cp -a "$1/$P"/bin/ty* "$root/$P/bin"/
app=$root/system/apps/Terminology
install -m 755 "$1/$P/bin/terminology" "$app"
strip --strip-unneeded "$app"
for f in "$root/$P"/bin/*; do
	strip --strip-unneeded "$f" 2>/dev/null || true
	ln -s "/$P/bin/$(basename "$f")" "$root/system/bin/$(basename "$f")"
done
# name, signature and icon
# (xres goes by the file name: the compiled resources have to end in .rsrc)
rsrc=$(mktemp --suffix=.rsrc)
(cd "$here/haiku/additional-files" && rc -o "$rsrc" terminology.rdef)
xres -o "$app" "$rsrc"; rm -f "$rsrc"
listres "$app" | grep -q BEOS:APP_SIG || { echo "no resources in the program" >&2; exit 1; }
ln -s /system/apps/Terminology "$root/system/bin/terminology"
ln -s /system/apps/Terminology "$root/system/data/deskbar/menu/Applications/Terminology"
cp "$here/COPYING" "$root/usr/share/doc/terminology-vitruvian/"
cat > "$root/DEBIAN/control" <<EOC
Package: terminology-vitruvian
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), efl-vitruvian (>= 1.28.99-2)
Section: x11
Priority: optional
Description: Terminology, the Enlightenment terminal emulator, for Vitruvian
 A terminal that shows pictures and video in its window, with tabs, splits, themes and backgrounds.
EOC
dpkg-deb --root-owner-group -Zxz --build "$root" "$out/terminology-vitruvian_${ver}_amd64.deb"
rm -rf "$root"
