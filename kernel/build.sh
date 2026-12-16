 #!/bin/bash
 # Lumus OS Kernel Build Script
 # Builds custom kernel .deb packages for Lumus repository
 
 set -euo pipefail
 
 SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
 REPO_ROOT="$(dirname "$SCRIPT_DIR")"
 
 # Configuration
 KERNEL_VERSION="6.11"
 KERNEL_ABI="6.11.0"
 LUMUS_REVISION="1"
 DEBIAN_RELEASE="trixie"
 ARCH="amd64"
 
 # Directories
 BUILD_DIR="${SCRIPT_DIR}/build"
 SOURCE_DIR="${BUILD_DIR}/linux-${KERNEL_VERSION}"
 OUTPUT_DIR="${SCRIPT_DIR}/output"
 
 # Colors
 RED='\033[0;31m'
 GREEN='\033[0;32m'
 YELLOW='\033[1;33m'
 BLUE='\033[0;34m'
 NC='\033[0m'
 
 log_info() { echo -e "${BLUE}[INFO]${NC} $*"; }
 log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
 log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
 log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
 
 cleanup() {
     log_info "Cleaning up build directory..."
     rm -rf "$BUILD_DIR"
 }
 
 trap cleanup EXIT
 
 main() {
     log_info "Starting Lumus kernel build for ${KERNEL_VERSION}-${LUMUS_REVISION}"
     
     # Install build dependencies
     log_info "Installing build dependencies..."
     sudo apt update
     sudo apt install -y \
         build-essential \
         libncurses-dev \
         bison \
         flex \
         libssl-dev \
         libelf-dev \
         bc \
         dwarves \
         zstd \
         pahole \
         cpio \
         rsync \
         git \
         debhelper \
         devscripts \
         lintian \
         equivs
     
     # Create build directories
     mkdir -p "$BUILD_DIR" "$OUTPUT_DIR"
     
     # Download kernel source from Debian
     log_info "Fetching kernel source from Debian..."
     cd "$BUILD_DIR"
     
     # Get the exact Debian kernel version
     DEBIAN_KERNEL_VER=$(apt-cache show linux-source-${KERNEL_VERSION} 2>/dev/null | grep '^Version:' | head -1 | cut -d' ' -f2)
     if [ -z "$DEBIAN_KERNEL_VER" ]; then
         # Fallback: use latest 6.11 from trixie
         DEBIAN_KERNEL_VER="6.11.0-1"
     fi
     log_info "Debian kernel version: ${DEBIAN_KERNEL_VER}"
     
     # Download source package
     apt source "linux-source-${KERNEL_VERSION}=${DEBIAN_KERNEL_VER}" 2>/dev/null || \
         apt source "linux-source-${KERNEL_VERSION}"
     
     # Find extracted source
     SOURCE_DIR=$(find "$BUILD_DIR" -maxdepth 1 -type d -name "linux-*" | head -1)
     if [ -z "$SOURCE_DIR" ]; then
         log_error "Failed to find extracted kernel source"
         exit 1
     fi
     log_info "Source directory: $SOURCE_DIR"
     
     cd "$SOURCE_DIR"
     
     # Apply Lumus config
     log_info "Applying Lumus kernel configuration..."
     cp "${SCRIPT_DIR}/config-lumus" .config
     
     # Update version string
     sed -i "s/^CONFIG_LOCALVERSION=.*/CONFIG_LOCALVERSION=\"-lumus\"/" .config
     sed -i "s/^CONFIG_LOCALVERSION_AUTO=.*/CONFIG_LOCALVERSION_AUTO=y/" .config
     
     # Run olddefconfig to fill in any new options
     make olddefconfig
     
     # Create debian packaging directory
     log_info "Setting up Debian packaging..."
     if [ ! -d "debian" ]; then
         # Copy from Debian kernel packaging
         cp -r /usr/share/kernel-package/debian . 2>/dev/null || {
             log_warn "kernel-package not available, creating minimal debian/"
             mkdir -p debian
             cat > debian/changelog <<EOF
 linux (${KERNEL_ABI}-${LUMUS_REVISION}~lumus1) trixie; urgency=medium
 
   * Lumus OS custom kernel build
   * Based on Debian ${DEBIAN_KERNEL_VER}
   * Config: PREEMPT_DYNAMIC, SCHED_EXT, HZ=1000, zram, gaming tuned
 
  -- Lumus OS Build <build@lumus-os.org>  $(date -R)
 EOF
             
             cat > debian/control <<EOF
 Source: linux
 Section: kernel
 Priority: optional
 Maintainer: Lumus OS Build <build@lumus-os.org>
 Build-Depends: debhelper (>= 13), libssl-dev, libelf-dev, bc, dwarves, zstd, pahole, cpio, rsync, gcc-14
 Standards-Version: 4.7.0
 Homepage: https://github.com/lumus-os/lumus-os
 
 Package: linux-image-${KERNEL_ABI}-lumus
 Architecture: amd64
 Depends: \${misc:Depends}, \${shlibs:Depends}, kmod, initramfs-tools, linux-base
 Provides: linux-image-${KERNEL_ABI}
 Description: Lumus OS custom kernel
  This kernel is optimized for gaming with PREEMPT_DYNAMIC, SCHED_EXT,
  HZ=1000, zram/zswap tuning, and AMD P-State active mode.
 
 Package: linux-headers-${KERNEL_ABI}-lumus
 Architecture: amd64
 Depends: \${misc:Depends}, libssl-dev
 Provides: linux-headers-${KERNEL_ABI}
 Description: Lumus OS kernel headers
  Header files for the Lumus OS custom kernel.
 
 Package: linux-libc-dev-lumus
 Architecture: amd64
 Section: libdevel
 Depends: \${misc:Depends}
 Provides: linux-libc-dev
 Description: Lumus OS kernel libc headers
  Kernel headers for userspace development.
 EOF
             
             cat > debian/rules <<'EOF'
 #!/usr/bin/make -f
 %:
 	dh $@
 
 override_dh_auto_configure:
 	cp .config debian/config/defconfig
 	dh_auto_configure
 
 override_dh_auto_build:
 	$(MAKE) -j$(nproc) bindeb-pkg LOCALVERSION=-lumus KDEB_PKGVERSION=$(KERNEL_ABI)-$(LUMUS_REVISION)~lumus1
 EOF
             
             chmod +x debian/rules
         }
     fi
     
     # Build kernel packages
     log_info "Building kernel packages (this will take a while)..."
     make -j"$(nproc)" bindeb-pkg \
         LOCALVERSION=-lumus \
         KDEB_PKGVERSION="${KERNEL_ABI}-${LUMUS_REVISION}~lumus1" \
         KDEB_SOURCENAME=linux-lumus \
         2>&1 | tee "${OUTPUT_DIR}/build.log"
     
     # Move .deb files to output
     log_info "Collecting built packages..."
     cd "$BUILD_DIR"
     find . -name "*.deb" -exec cp {} "$OUTPUT_DIR/" \;
     
     # Verify packages
     log_info "Verifying packages..."
     for deb in "$OUTPUT_DIR"/*.deb; do
         if [ -f "$deb" ]; then
             dpkg-deb -I "$deb"
             lintian "$deb" || true
         fi
     done
     
     log_success "Kernel build complete!"
     log_info "Packages in: $OUTPUT_DIR"
     ls -lh "$OUTPUT_DIR"/*.deb
 }
 
 # Check if running as root (not recommended)
 if [ "$EUID" -eq 0 ]; then
     log_warn "Running as root is not recommended for building packages"
     read -p "Continue anyway? (y/N) " -n 1 -r
     echo
     if [[ ! $REPLY =~ ^[Yy]$ ]]; then
         exit 1
     fi
 fi
 
 main "$@"
