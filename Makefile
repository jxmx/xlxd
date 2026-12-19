#
# Debian packaging helpers. The daemons themselves are built by the
# upstream makefiles in src/ and ambed/; debian/rules drives them.
#
PKGNAME = xlxd
# The version comes from VERSION_MAJOR/MINOR/REVISION in src/main.h.
RELVER := $(shell awk '/define VERSION_(MAJOR|MINOR|REVISION)/ {v = v s $$3; s = "."} END {print v}' src/main.h)
DEBVER = 3~jxmx1
RELPLAT ?= deb$(shell lsb_release -rs 2> /dev/null)
CLVER := $(shell dpkg-parsechangelog -S Version 2> /dev/null)

# make deb NOAMBED=1 builds only the xlxd package (no FTDI library needed).
ifdef NOAMBED
PROFILES = --build-profiles=pkg.xlxd.noambed
endif

.PHONY: default deb debclean podman-deb

default:
	@echo This does nothing, use 'make podman-deb' or 'make deb'

# Builds the binary packages in the current environment (the builder image
# runs this). debian/changelog must already have a $(RELVER)-$(DEBVER)
# entry; an autobuild entry for this platform is added for the build and
# then removed, whether or not the build succeeds.
deb:	debclean
	@if [ "$(CLVER)" != "$(RELVER)-$(DEBVER)" ]; then \
		echo "debian/changelog is at $(CLVER), src/main.h and DEBVER say $(RELVER)-$(DEBVER)."; \
		echo "Add an entry with: debchange -v $(RELVER)-$(DEBVER)"; \
		exit 1; \
	fi
	cp debian/changelog debian/changelog.save
	debchange --distribution stable --package $(PKGNAME) \
		--newversion $(RELVER)-$(DEBVER).$(RELPLAT) \
		"Autobuild of $(RELVER)-$(DEBVER) for $(RELPLAT)"
	dpkg-buildpackage -b --no-sign $(PROFILES); rc=$$?; mv debian/changelog.save debian/changelog; exit $$rc

debclean:
	rm -f ../xlxd_$(RELVER)* ../xlxd-dbgsym_$(RELVER)*
	rm -f ../ambed_$(RELVER)* ../ambed-dbgsym_$(RELVER)*
	rm -rf debian/xlxd debian/ambed debian/tmp debian/.debhelper debian/ftdi-lib
	rm -f debian/files debian/debhelper-build-stamp
	rm -f debian/*.substvars debian/*.debhelper debian/*.debhelper.log

# Build the packages locally in the builder image with Podman (no publishing).
podman-deb:
	./builder/localbuild.sh $(if $(NOAMBED),-n)
