 # ADR 0003: Filesystem & Boot — btrfs + systemd-boot
 
 ## Status
 Accepted
 
 ## Context
 Need filesystem and bootloader that provide:
 - Atomic updates with instant rollback
 - Snapshots for system recovery
 - Compression for space efficiency
 - UEFI-only modern boot
 - Secure Boot support
 - Fast boot times
 
 ## Decision
 - **Filesystem**: btrfs with zstd:3 compression, subvolumes (@, @home, @snapshots, @var_log, @tmp)
 - **Bootloader**: systemd-boot (UEFI only)
 - **Secure Boot**: Supported via shim + MOK
 - **Snapshots**: snapper for automatic timeline + pre/post snapshots
 
 ## Consequences
 ### Positive
 - Instant rollback: `snapper undochange` + reboot = 5 second recovery
 - zstd:3: Good compression ratio (30-50%) with fast decompression
 - Subvolumes: Isolate system, home, logs, tmp — independent snapshots
 - systemd-boot: Simple, fast, no GRUB complexity, native kernel-install integration
 - Secure Boot: Works with Microsoft-signed shim, MOK enrollment
 - No initrd regeneration needed for kernel changes (kernel-install handles it)
 
 ### Negative
 - UEFI only (no legacy BIOS) — acceptable for 2024+ hardware
 - btrfs not default in Debian installer (handled by Calamares module)
 - Secure Boot requires MOK enrollment on first boot (automated in OOBE)
 - swapfile on btrfs needs no_COW (chattr +C) — handled in installer
 
 ## Alternatives Considered
 - **ext4 + GRUB + timeshift**: No native snapshots, slower rollback, GRUB complexity
 - **ZFS + GRUB**: Licensing (CDDL), higher RAM usage, more complex
 - **btrfs + GRUB**: GRUB btrfs support historically buggy
 - **ext4 + systemd-boot**: No snapshots, no atomic updates
 - **LUKS2 + ext4**: Encryption but no snapshots/rollback
 
 ## Subvolume Layout
 ```
 / (btrfs root)
 ├── @           → mounted at /          (system, snapshots managed by snapper)
 ├── @home       → mounted at /home      (user data, separate snapshots)
 ├── @snapshots  → mounted at /.snapshots (snapper storage)
 ├── @var_log    → mounted at /var/log   (logs, separate rotation)
 ├── @tmp        → mounted at /tmp       (tmp, noexec/nosuid, auto-clean)
 └── @swap       → (optional) swapfile   (no_COW, chattr +C)
 ```
 
 ## References
 - btrfs Wiki: https://btrfs.readthedocs.io/
 - systemd-boot: https://systemd.io/BOOT_LOADER_SPEC/
 - snapper: https://github.com/openSUSE/snapper
