rtk_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$rtk_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <rtk_version> <build_version> [architecture]"
    echo "Example: $0 1.4.0 1 arm64"
    echo "Example: $0 1.4.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, all"
    exit 1
fi

# The package is upstream's Apache-2.0 edition, rtk-oss: the default `rtk`
# download links the BUSL-1.1 rtk-engine, which is not open source and whose
# grant excludes offering it as part of a paid product, so it is never used here.
# The musl builds are fully static, so the package has no runtime dependencies.
get_rtk_release() {
    local arch=$1
    case "$arch" in
        "amd64")
            echo "rtk-oss-x86_64-unknown-linux-musl"
            ;;
        "arm64")
            echo "rtk-oss-aarch64-unknown-linux-musl"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local rtk_release

    rtk_release=$(get_rtk_release "$build_arch")
    if [ -z "$rtk_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64"
        return 1
    fi

    echo "Building for architecture: $build_arch using $rtk_release"

    # Clean up any previous builds for this architecture
    rm -rf "$rtk_release" || true
    rm -f "${rtk_release}.tar.gz" checksums.txt || true

    # Download the rtk-oss binary and upstream's checksums for this release
    if ! wget -q "https://github.com/rtk-ai/rtk/releases/download/v${rtk_VERSION}/${rtk_release}.tar.gz" \
        || ! wget -q "https://github.com/rtk-ai/rtk/releases/download/v${rtk_VERSION}/checksums.txt"; then
        echo "❌ Failed to download rtk-oss binary for $build_arch"
        return 1
    fi

    if ! grep -E "  ${rtk_release}\.tar\.gz$" checksums.txt | sha256sum -c -; then
        echo "❌ Checksum mismatch for ${rtk_release}.tar.gz"
        return 1
    fi
    rm -f checksums.txt

    # rtk-oss tarballs are flat (rtk, LICENSE), extract into a per-release directory
    mkdir -p "$rtk_release"
    if ! tar -xf "${rtk_release}.tar.gz" -C "$rtk_release"; then
        echo "❌ Failed to extract rtk-oss binary for $build_arch"
        return 1
    fi

    rm -f "${rtk_release}.tar.gz"

    if [ ! -f "$rtk_release/rtk" ]; then
        echo "❌ Unexpected tarball layout: $rtk_release/rtk not found"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$rtk_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "rtk-oss-$build_arch" \
        --build-arg rtk_VERSION="$rtk_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg RTK_RELEASE="$rtk_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "rtk-oss-$build_arch")"
    if ! docker cp "$id:/rtk-oss_$FULL_VERSION.deb" - > "./rtk-oss_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" > /dev/null || true

    if ! tar -xf "./rtk-oss_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$rtk_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building rtk-oss $rtk_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures (upstream publishes x86_64 and aarch64 only)
    ARCHITECTURES=("amd64" "arm64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la rtk-oss_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
