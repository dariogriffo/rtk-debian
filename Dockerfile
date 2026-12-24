FROM debian:trixie

ARG rtk_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG RTK_RELEASE

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/rtk-oss
RUN mkdir -p /output/DEBIAN

COPY ${RTK_RELEASE}/rtk /output/usr/bin/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/rtk-oss/
COPY output/changelog.Debian /output/usr/share/doc/rtk-oss/
COPY output/README.md /output/usr/share/doc/rtk-oss/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/rtk-oss/changelog.Debian
RUN sed -i "s/rtk_VERSION/$rtk_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# COPY keeps the host's file modes (a 002 umask leaks group-write): normalise.
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/rtk /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /rtk-oss_${FULL_VERSION}.deb
