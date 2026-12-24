#!/bin/bash
set -euo pipefail

rtk_VERSION=$1
BUILD_VERSION=$2

if [ -z "$rtk_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <rtk_version> <build_version>"
    echo "Example: $0 1.4.0 1"
    exit 1
fi

PACKAGE_NAME="rtk-oss"
ORIG_TARBALL="${PACKAGE_NAME}_${rtk_VERSION}.orig.tar.gz"
BUILD_DIR="${PACKAGE_NAME}-${rtk_VERSION}"

echo "Creating the source package for rtk-oss ${rtk_VERSION}-${BUILD_VERSION}..."

# A rebuild of an upstream version already released here (a +N build bump)
# must ship the very same orig tarball: the pool holds one per upstream
# version and reprepro refuses a different one, and nothing guarantees the
# archive download is byte-identical next time. Reuse the earlier release's copy.
if [ ! -f "$ORIG_TARBALL" ]; then
    for ((b = BUILD_VERSION - 1; b >= 1; b--)); do
        if wget -q "https://github.com/dariogriffo/rtk-debian/releases/download/${rtk_VERSION}%2B${b}/${ORIG_TARBALL}" -O "$ORIG_TARBALL"; then
            echo "  Reusing $ORIG_TARBALL from release ${rtk_VERSION}+${b}"
            break
        fi
        rm -f "$ORIG_TARBALL"
    done
fi

# Upstream source at the tag, without its BUSL-1.1 parts. engine/ (rtk-engine),
# proxy/ (rtk-proxy) and plugin/ are source-available, not open source, and
# none of them is in the rtk-oss binary this package ships, so the orig
# tarball carries only the Apache-2.0 tree.
if [ ! -f "$ORIG_TARBALL" ]; then
    echo "Downloading upstream source from GitHub..."
    work=$(mktemp -d)
    wget -q "https://github.com/rtk-ai/rtk/archive/refs/tags/v${rtk_VERSION}.tar.gz" -O "$work/upstream.tar.gz"
    tar -xf "$work/upstream.tar.gz" -C "$work"
    [ -d "$work/rtk-${rtk_VERSION}/src" ] || { echo "Unexpected source layout: rtk-${rtk_VERSION}/src not found"; exit 1; }
    # The archive's mtime (the tag's commit time), read before anything is
    # removed from the tree, so the repack is reproducible.
    mtime=$(stat -c %Y "$work/rtk-${rtk_VERSION}")
    rm -rf "$work/rtk-${rtk_VERSION}/engine" "$work/rtk-${rtk_VERSION}/proxy" "$work/rtk-${rtk_VERSION}/plugin"
    if grep -rlI 'Business Source License' "$work/rtk-${rtk_VERSION}" | grep -q .; then
        echo "BUSL-licensed files remain outside engine/, proxy/ and plugin/:"
        grep -rlI 'Business Source License' "$work/rtk-${rtk_VERSION}"
        exit 1
    fi
    mv "$work/rtk-${rtk_VERSION}" "$work/${BUILD_DIR}"
    tar --sort=name --mtime="@${mtime}" --owner=0 --group=0 --numeric-owner --mode=go-w \
        -C "$work" -cf - "${BUILD_DIR}" | gzip -9n > "$ORIG_TARBALL"
    rm -rf "$work"
    echo "  Created $ORIG_TARBALL (BUSL-1.1 directories removed)"
else
    echo "  Using existing $ORIG_TARBALL"
fi

build_source_package() {
    local FULL_VERSION="${rtk_VERSION}-${BUILD_VERSION}~griffo"

    echo "  Building source package ${FULL_VERSION}..."

    # Clean and recreate build directory from orig tarball
    rm -rf "$BUILD_DIR"
    tar -xf "$ORIG_TARBALL"

    # Copy Debian packaging directory
    cp -r debian "$BUILD_DIR/"

    # Generate the changelog (overwrites placeholder)
    cat > "$BUILD_DIR/debian/changelog" << EOF2
rtk-oss (${FULL_VERSION}) stable; urgency=medium

  * New upstream release ${rtk_VERSION}.

 -- Dario Griffo <dariogriffo@gmail.com>  $(date -R)
EOF2

    # Build source package (.dsc + .debian.tar.xz); reuses existing .orig.tar.gz
    dpkg-source -b "$BUILD_DIR"

    rm -rf "$BUILD_DIR"
    echo "    ${FULL_VERSION}"
}

echo ""
# One source package for every suite, as with the binaries (see build_debian.sh).
build_source_package

echo ""
echo "Source packages created successfully!"
echo ""
echo "Generated files:"
ls -la "${PACKAGE_NAME}_"*.dsc "${PACKAGE_NAME}_"*.orig.tar.gz "${PACKAGE_NAME}_"*.debian.tar.xz 2>/dev/null || true
