 #!/bin/bash
 # Lumus OS ISO Build Wrapper
 # Builds the Lumus OS ISO using live-build
 
 set -euo pipefail
 
 SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
 REPO_ROOT="$(dirname "$SCRIPT_DIR")"
 BUILD_DIR="${SCRIPT_DIR}"
 OUTPUT_DIR="${SCRIPT_DIR}/output"
 
 # Colors
 RED='\033[0;31m'
 GREEN='\033[0;32m'
 YELLOW='\033[1;33m'
 BLUE='\033[0;34m'
 CYAN='\033[0;36m'
 NC='\033[0m'
 
 log_info() { echo -e "${BLUE}[INFO]${NC} $*"; }
 log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
 log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
 log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
 log_step() { echo -e "${CYAN}[STEP]${NC} $*"; }
 
 # Version info
 VERSION="1.0.0"
 CODENAME="lumen"
 DATE_STAMP=$(date +%Y%m%d-%H%M)
 ISO_NAME="lumus-os-${VERSION}-${CODENAME}-${DATE_STAMP}-amd64.iso"
 
 check_root() {
     if [ "$EUID" -ne 0 ]; then
         log_error "live-build must be run as root"
         log_info "Run with: sudo ./lumus-build.sh"
         exit 1
     fi
 }
 
 check_dependencies() {
     log_step "Checking build dependencies..."
     local deps=(live-build debootstrap cdebootstrap squashfs-tools zstd dosfstools grub-efi-amd64-bin grub-efi-amd64-signed shim-signed)
     local missing=()
     
     for dep in "${deps[@]}"; do
         if ! dpkg -l | grep -q "^ii  $dep "; then
             missing+=("$dep")
         fi
     done
     
     if [ ${#missing[@]} -gt 0 ]; then
         log_warn "Missing dependencies: ${missing[*]}"
         log_info "Installing..."
         apt update && apt install -y "${missing[@]}"
     else
         log_success "All dependencies satisfied"
     fi
 }
 
 prepare_build() {
     log_step "Preparing build environment..."
     cd "$BUILD_DIR"
     mkdir -p "$OUTPUT_DIR"
     
     # Clean previous build
     if [ -d "chroot" ] || [ -d "binary" ] || [ -f "config" ]; then
         log_info "Cleaning previous build..."
         lb clean --purge 2>/dev/null || true
         rm -rf chroot binary config cache *.log *.iso *.iso.sha256 2>/dev/null || true
     fi
     
     # Run auto/config
     log_info "Running live-build configuration..."
     ./auto/config
     
     # Copy includes
     log_info "Copying overlay files..."
     # This is handled by live-build automatically from config/includes.*
 }
 
 build_iso() {
     log_step "Building ISO (this will take 15-30 minutes)..."
     cd "$BUILD_DIR"
     
     # Build
     lb build 2>&1 | tee "${OUTPUT_DIR}/build-${DATE_STAMP}.log"
     
     # Find the generated ISO
     local iso_file=$(find . -maxdepth 1 -name "*.iso" -type f | head -1)
     if [ -z "$iso_file" ]; then
         log_error "ISO not found after build!"
         exit 1
     fi
     
     # Rename to our versioned name
     mkdir -p "$OUTPUT_DIR"
     mv "$iso_file" "${OUTPUT_DIR}/${ISO_NAME}"
     
     # Generate checksum
     cd "$OUTPUT_DIR"
     sha256sum "${ISO_NAME}" > "${ISO_NAME}.sha256"
     
     log_success "ISO built successfully!"
     log_info "File: ${OUTPUT_DIR}/${ISO_NAME}"
     log_info "Size: $(du -h "${OUTPUT_DIR}/${ISO_NAME}" | cut -f1)"
     log_info "SHA256: $(cat "${OUTPUT_DIR}/${ISO_NAME}.sha256")"
 }
 
 test_iso() {
     log_step "Testing ISO in QEMU (optional)..."
     if [ -n "${CI:-}" ] || [ ! -t 0 ]; then
         log_info "Non-interactive environment, skipping VM test"
         return
     fi

     if command -v qemu-system-x86_64 &> /dev/null; then
         read -p "Test ISO in VM? (y/N) " -n 1 -r
         echo
         if [[ $REPLY =~ ^[Yy]$ ]]; then
             qemu-system-x86_64 \
                 -enable-kvm \
                 -m 4G \
                 -cpu host \
                 -smp 4 \
                 -cdrom "${OUTPUT_DIR}/${ISO_NAME}" \
                 -boot d \
                 -device virtio-net-pci,netdev=net0 \
                 -netdev user,id=net0 \
                 -display gtk,gl=on \
                 -device virtio-gpu-pci \
                 -machine q35,accel=kvm
         fi
     else
         log_warn "QEMU not installed, skipping VM test"
     fi
 }
 
 main() {
     echo "╔══════════════════════════════════════════════════════════════╗"
     echo "║                    Lumus OS ISO Builder                       ║"
     echo "║                        Version ${VERSION}                        ║"
     echo "╚══════════════════════════════════════════════════════════════╝"
     echo
     
     check_root
     check_dependencies
     prepare_build
     build_iso
     
     echo
     log_success "Build complete!"
     log_info "ISO: ${OUTPUT_DIR}/${ISO_NAME}"
     log_info "Log: ${OUTPUT_DIR}/build-${DATE_STAMP}.log"
     
     # Offer VM test
     test_iso
 }
 
 # Handle arguments
 case "${1:-}" in
     clean)
         log_info "Cleaning build directory..."
         cd "$BUILD_DIR"
         lb clean --purge 2>/dev/null || true
         rm -rf chroot binary config cache *.log *.iso *.iso.sha256 output 2>/dev/null || true
         log_success "Clean complete"
         ;;
     config)
         check_root
         prepare_build
         log_success "Configuration complete"
         ;;
     *)
         main
         ;;
 esac
