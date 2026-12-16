 #!/bin/bash
 # Lumus OS - Build All Components
 # Builds kernel, lumus-settings, themes, and ISO
 
 set -euo pipefail
 
 REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
 
 echo "=== Lumus OS Full Build ==="
 echo "Repository: $REPO_ROOT"
 echo
 
 # Build order:
 # 1. Kernel (needed for ISO)
 # 2. lumus-settings (needed for ISO)
 # 3. Theme assets (copied to live-build)
 # 4. ISO (pulls everything)
 
 # 1. Kernel
 echo ">>> Building kernel..."
 cd "$REPO_ROOT/kernel"
 ./build.sh
 
 # 2. lumus-settings
 echo ">>> Building lumus-settings..."
 cd "$REPO_ROOT/lumus-settings"
 mkdir -p build
 cd build
 cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
 make -j$(nproc)
 # Create deb package
 cpack -G DEB
 
 # 3. Copy theme assets to live-build
 echo ">>> Copying theme assets..."
 cd "$REPO_ROOT"
 mkdir -p live-build/config/includes.chroot/usr/share/plasma/look-and-feel
 mkdir -p live-build/config/includes.chroot/usr/share/sddm/themes
 mkdir -p live-build/config/includes.chroot/usr/share/plymouth/themes
 mkdir -p live-build/config/includes.chroot/usr/share/color-schemes
 mkdir -p live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps
 mkdir -p live-build/config/includes.chroot/etc/sddm.conf.d
 mkdir -p live-build/config/includes.chroot/etc/plymouth
 
 # Copy Plasma theme
 cp -r theme/plasma/* live-build/config/includes.chroot/usr/share/plasma/look-and-feel/Lumus/
 
 # Copy SDDM theme
 cp -r theme/plasma/sddm live-build/config/includes.chroot/usr/share/sddm/themes/Lumus/
 
 # Copy Plymouth theme
 cp theme/plymouth/* live-build/config/includes.chroot/usr/share/plymouth/themes/lumus/
 
 # Copy color scheme
 cp theme/plasma/colors/Lumus.colors live-build/config/includes.chroot/usr/share/color-schemes/
 
 # Copy logos
 cp brand/logo.svg live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-logo.svg
 cp brand/logo-dark.svg live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-logo-dark.svg
 cp brand/favicon.svg live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-favicon.svg
 
 # Copy Calamares branding
 mkdir -p live-build/config/includes.chroot/usr/share/calamares/branding/lumus
 cp -r calamares/branding/* live-build/config/includes.chroot/usr/share/calamares/branding/lumus/
 
 # 4. Build ISO
 echo ">>> Building ISO..."
 cd "$REPO_ROOT/live-build"
 sudo ./lumus-build.sh
 
 echo
 echo "=== BUILD COMPLETE ==="
 echo "ISO: $REPO_ROOT/live-build/output/"
 ls -lh "$REPO_ROOT/live-build/output/"
