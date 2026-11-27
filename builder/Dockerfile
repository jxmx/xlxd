ARG ARCH=amd64
ARG OS=trixie

FROM docker.io/$ARCH/debian:$OS

ARG ARCH
ARG OS

# Package build tools and the Build-Depends in debian/control (wget and
# ca-certificates download the FTDI D2XX library for ambed).
RUN DEBIAN_FRONTEND=noninteractive apt-get update && apt-get -y install \
	apt-utils build-essential devscripts fakeroot debhelper git lsb-release \
	libterm-readline-gnu-perl libdistro-info-perl ca-certificates wget \
	--no-install-recommends

COPY ./entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
