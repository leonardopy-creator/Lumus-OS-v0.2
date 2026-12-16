 # Lumus OS - Top-level Makefile
 
 .PHONY: all kernel settings theme iso test clean help
 
 REPO_ROOT := $(shell pwd)
 
 all: iso
 
 help:
 	@echo "Lumus OS Build System"
 	@echo ""
 	@echo "Targets:"
 	@echo "  make kernel     - Build custom kernel packages"
 	@echo "  make settings   - Build lumus-settings application"
 	@echo "  make theme      - Copy theme assets to live-build"
 	@echo "  make iso        - Build complete ISO (requires root)"
 	@echo "  make test       - Test ISO in VM"
 	@echo "  make clean      - Clean all build artifacts"
 	@echo "  make help       - Show this help"
 
 kernel:
 	cd $(REPO_ROOT)/kernel && ./build.sh
 
 settings:
 	cd $(REPO_ROOT)/lumus-settings && \
 	mkdir -p build && cd build && \
 	cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr && \
 	make -j$(shell nproc) && \
 	cpack -G DEB
 
 theme:
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plasma/look-and-feel
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/sddm/themes
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plymouth/themes
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/color-schemes
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps
 	mkdir -p $(REPO_ROOT)/live-build/config/includes.chroot/etc/sddm.conf.d
 	cp -r $(REPO_ROOT)/theme/plasma/* $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plasma/look-and-feel/Lumus/
 	cp -r $(REPO_ROOT)/theme/plasma/sddm $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/sddm/themes/Lumus/
 	cp $(REPO_ROOT)/theme/plymouth/* $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plymouth/themes/lumus/
 	cp $(REPO_ROOT)/theme/plasma/colors/Lumus.colors $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/color-schemes/
 	cp $(REPO_ROOT)/brand/logo.svg $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-logo.svg
 	cp $(REPO_ROOT)/brand/logo-dark.svg $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-logo-dark.svg
 	cp -r $(REPO_ROOT)/calamares/branding/* $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/calamares/branding/lumus/
 
 iso: kernel settings theme
 	cd $(REPO_ROOT)/live-build && sudo ./lumus-build.sh
 
 test:
 	@ISO=$$(ls -t $(REPO_ROOT)/live-build/output/*.iso 2>/dev/null | head -1); \
 	if [ -z "$$ISO" ]; then echo "No ISO found. Run 'make iso' first."; exit 1; fi; \
 	$(REPO_ROOT)/scripts/vm-test.sh "$$ISO"
 
 smoke-test:
 	@ISO=$$(ls -t $(REPO_ROOT)/live-build/output/*.iso 2>/dev/null | head -1); \
 	if [ -z "$$ISO" ]; then echo "No ISO found. Run 'make iso' first."; exit 1; fi; \
 	$(REPO_ROOT)/scripts/iso-smoke-test.sh "$$ISO"
 
 clean:
 	cd $(REPO_ROOT)/kernel && ./build.sh clean 2>/dev/null || true
 	rm -rf $(REPO_ROOT)/kernel/build $(REPO_ROOT)/kernel/output
 	rm -rf $(REPO_ROOT)/lumus-settings/build
 	rm -rf $(REPO_ROOT)/live-build/chroot $(REPO_ROOT)/live-build/binary $(REPO_ROOT)/live-build/config $(REPO_ROOT)/live-build/cache $(REPO_ROOT)/live-build/*.log $(REPO_ROOT)/live-build/*.iso $(REPO_ROOT)/live-build/*.sha256
 	rm -rf $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plasma/look-and-feel/Lumus
 	rm -rf $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/sddm/themes/Lumus
 	rm -rf $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/plymouth/themes/lumus
 	rm -f $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/color-schemes/Lumus.colors
 	rm -f $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/icons/hicolor/scalable/apps/lumus-*.svg
 	rm -rf $(REPO_ROOT)/live-build/config/includes.chroot/usr/share/calamares/branding/lumus
 
 # Development targets
 dev-kernel:
 	cd $(REPO_ROOT)/kernel && ./build.sh
 
 dev-settings:
 	cd $(REPO_ROOT)/lumus-settings && \
 	mkdir -p build && cd build && \
 	cmake .. -DCMAKE_BUILD_TYPE=Debug -DCMAKE_INSTALL_PREFIX=/usr && \
 	make -j$(shell nproc)
 
 dev-run-settings:
 	cd $(REPO_ROOT)/lumus-settings/build && ./lumus-settings
 
 # CI targets
 ci-kernel:
 	docker run --rm -v $(REPO_ROOT):/workspace -w /workspace/kernel debian:trixie-slim bash -c "apt update && apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc dwarves zstd pahole cpio rsync git debhelper devscripts lintian equivs && ./build.sh"
 
 ci-iso:
 	docker run --rm --privileged -v $(REPO_ROOT):/workspace -v /dev/kvm:/dev/kvm -w /workspace/live-build debian:trixie-slim bash -c "apt update && apt install -y live-build debootstrap cdebootstrap qemu-system-x86 qemu-utils ovmf squashfs-tools zstd dosfstools grub-efi-amd64-bin grub-efi-amd64-signed shim-signed && ./lumus-build.sh"
