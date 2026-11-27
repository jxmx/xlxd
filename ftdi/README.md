# FTDI D2XX driver cache for building ambed

The `ambed` package includes FTDI's proprietary `libftd2xx.so`. The build
(`debian/ftdi.sh`) takes FTDI's Linux D2XX archive from this directory, or
downloads it here first, and checks it against `debian/ftdi.sha256`.

ftdichip.com refuses some automated downloads. If the build says the
download failed, save the archive here by hand from
https://ftdichip.com/drivers/d2xx-drivers/:

    libftd2xx-linux-x86_64-1.4.33.tgz     amd64
    libftd2xx-linux-arm-v8-1.4.33.tgz     arm64
    libftd2xx-linux-arm-v7-hf-1.4.33.tgz  armhf

The archives are gitignored. To move to a new FTDI release, change
`FTDI_VER` (and `FTDI_URL` if needed) in `debian/ftdi.sh` and add the new
checksums to `debian/ftdi.sha256`; the build prints them.

`make deb NOAMBED=1` builds only the xlxd package, without FTDI's library.
