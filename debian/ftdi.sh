#!/bin/sh
#
# Get FTDI's proprietary D2XX library, libftd2xx.so, for ambed: it is
# linked against at build time and shipped in the ambed package in
# /usr/lib/ambed.
#
#   debian/ftdi.sh <ftdi platform: x86_64|arm-v8|arm-v7-hf> <dir>
#
# The archive is taken from ftdi/ at the top of the source tree, or
# downloaded from FTDI into ftdi/ first. It must match its SHA-256 in
# debian/ftdi.sha256. ftdichip.com refuses some automated downloads; if
# the download fails, save the archive into ftdi/ by hand from
# https://ftdichip.com/drivers/d2xx-drivers/.

set -e

FTDI_VER=1.4.33
FTDI_URL=https://ftdichip.com/wp-content/uploads/2025/03

PLAT=$1
DEST=$2
TGZ=libftd2xx-linux-$PLAT-$FTDI_VER.tgz

mkdir -p ftdi
if [ ! -f "ftdi/$TGZ" ]; then
	echo "ftdi: downloading $FTDI_URL/$TGZ"
	if ! wget -q -O "ftdi/$TGZ.part" "$FTDI_URL/$TGZ"; then
		rm -f "ftdi/$TGZ.part"
		echo "ftdi: download of $TGZ failed." >&2
		echo "  Save it into ftdi/ from https://ftdichip.com/drivers/d2xx-drivers/," >&2
		echo "  or build without ambed: make deb NOAMBED=1" >&2
		exit 1
	fi
	mv "ftdi/$TGZ.part" "ftdi/$TGZ"
fi

SUM=$(sha256sum "ftdi/$TGZ" | cut -d' ' -f1)
WANT=$(awk -v f="$TGZ" '$2 == f {print $1}' debian/ftdi.sha256)
if [ -z "$WANT" ]; then
	echo "ftdi: no checksum for $TGZ in debian/ftdi.sha256. If this is the" >&2
	echo "  genuine FTDI archive, add this line and rebuild:" >&2
	echo "  $SUM  $TGZ" >&2
	exit 1
fi
if [ "$SUM" != "$WANT" ]; then
	echo "ftdi: ftdi/$TGZ doesn't match debian/ftdi.sha256" >&2
	exit 1
fi

rm -rf "$DEST"
mkdir -p "$DEST"
TMP=$(mktemp -d)
tar -xzf "ftdi/$TGZ" -C "$TMP"
# The real file is libftd2xx.so in some releases, libftd2xx.so.<version>
# in others, with a symlink for the other name.
SO=$(find "$TMP" -maxdepth 2 -name 'libftd2xx.so*' | head -n 1)
if [ -z "$SO" ]; then
	echo "ftdi: no libftd2xx.so in $TGZ" >&2
	rm -rf "$TMP"
	exit 1
fi
cp -L "$SO" "$DEST/libftd2xx.so"
rm -rf "$TMP"
echo "ftdi: using $TGZ"
