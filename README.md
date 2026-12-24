![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/rtk-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/rtk-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/rtk-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/rtk-debian)

<h1>
   <p align="center">
     <a href="https://www.rtk-ai.app"><img src="https://github.com/dariogriffo/rtk-debian/blob/main/rtk-logo.png" alt="rtk Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/rtk-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>rtk for Debian
   </p>
</h1>
<p align="center">
 rtk (Rust Token Killer): filters and compresses command output before it reaches your AI coding agent, saving 60-90% of the tokens.
</p>

# rtk for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [rtk](https://github.com/rtk-ai/rtk) hosted at [deb.griffo.io](https://deb.griffo.io)

**The package is called `rtk-oss` and the command is `rtk`.** It is upstream's
Apache-2.0 edition: every hook and command filter, without the BUSL-1.1
pipeline engine (`rtk pipeline` is not available). Upstream's default `rtk`
download links that engine, which is source-available rather than open
source, so it is not packaged here. Hooks, scripts and agent config work the
same with both editions.

The package conflicts with and replaces upstream's own `rtk` .deb (the full
edition), which installs the same `/usr/bin/rtk`. An existing install of
upstream's `rtk-oss` .deb is the same package and upgrades in place from the
next release on.

Currently supported distros are:
- Debian: Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu: Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64)
- arm64 (aarch64)

Upstream only publishes Linux binaries for these two architectures, so there
are no i386, armhf, armel or riscv64 packages.

The package contains the statically linked `rtk` binary (musl build, no
runtime dependencies), verified against upstream's `checksums.txt`. There is no
self-updater: updates come through apt. Telemetry is off unless you opt in.
The optional `rtk-proxy` daemon (BUSL-1.1) is not included; `rtk init -g`
offers to download it into your home directory.

This is an unofficial community project to provide a package that's easy to
install on Debian and Ubuntu. If you're looking for the rtk source code, see
[rtk](https://github.com/rtk-ai/rtk).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-rtk-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-rtk-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/rtk-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y rtk-oss
```

Then set it up for your agents with `rtk init -g`.

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/rtk-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo dpkg -i <filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <rtk_version> <build_version> <architecture>
# Example: ./build.sh 1.4.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <rtk_version> <build_version> all
# Example: ./build.sh 1.4.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to rtk. This repo is only for _unofficial_ Debian packaging.
