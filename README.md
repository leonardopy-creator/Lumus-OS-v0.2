 # Lumus OS
 
 A lightweight, beautiful, and high-performance Linux distribution based on Debian 13 (Trixie), optimized for Steam gaming.
 
 ## Design Philosophy
 
 - **Clean Aesthetics**: Professional, minimalist design with a deep cobalt accent on obsidian backgrounds
 - **Performance First**: Kernel tuned for gaming (PREEMPT_DYNAMIC, sched-ext, zram), minimal memory footprint
 - **Debian Foundation**: Rock-solid stability with access to vast repositories
 - **Gaming Ready**: Steam (Flatpak), Proton-GE, Heroic, Lutris pre-configured
 - **Secure**: AppArmor, Secure Boot support, Flatpak sandboxing, btrfs snapshots with rollback
 
 ## Quick Start
 
 ### Build the ISO
 
 ```bash
 # Install build dependencies (Debian/Ubuntu host)
 sudo apt update && sudo apt install -y live-build debootstrap cdebootstrap qemu-system-x86 qemu-utils ovmf git curl jq
 
 # Clone and build
 git clone https://github.com/lumus-os/lumus-os.git
 cd lumus-os
 ./live-build/lumus-build.sh
 ```
 
 The resulting ISO will be in `live-build/output/`.
 
 ### Test in VM
 
 ```bash
 # Quick VM test (UEFI)
 ./scripts/vm-test.sh live-build/output/lumus-os-*.iso
 ```
 
 ## Repository Structure
 
 ```
 lumus-os/
 ├── .github/workflows/          # CI/CD pipelines
 ├── brand/                      # Visual identity (palette, logos, splash)
 ├── kernel/                     # Custom kernel config + build scripts
 ├── live-build/                 # ISO builder (Debian live-build)
 ├── packaging/                  # OBS/GitHub Actions repo publishing
 ├── theme/                      # Plasma, Plymouth, GTK themes
 ├── calamares/                  # Installer branding & modules
 ├── lumus-settings/             # System settings app (Kirigami/Qt6)
 ├── docs/adr/                   # Architecture Decision Records
 ├── scripts/                    # Helper scripts (VM test, etc.)
 └── README.md
 ```
 
 ## Key Components
 
 ### Desktop Environment
 - **KDE Plasma 6** on Wayland — optimal VRR/HDR/latency for gaming
 - Custom **Lumus theme** (Breeze-based, dark-first, cobalt accent)
 
 ### Kernel
 - Debian 6.11+ base with Lumus config:
   - `PREEMPT_DYNAMIC`, `SCHED_EXT` (scx_rustland)
   - `HZ=1000`, zram (zstd), `amd-pstate=active`
   - Gaming-tuned sysctl, IRQ affinity
 
 ### Filesystem & Boot
 - **btrfs** (zstd:3) with subvolumes: `@`, `@home`, `@snapshots`, `@var_log`, `@tmp`
 - **systemd-boot** (UEFI) with Secure Boot support
 - Snapper for automatic snapshots + rollback
 
 ### Gaming Stack
 - Flatpak Steam (isolated, stable runtime)
 - Proton-GE, Heroic Games Launcher, Lutris, Bottles
 - Mesa 24.3+ (backported), NVIDIA DKMS
 - Vulkan: dxvk, vkd3d, validation layers
 
 ### Package Management
 - **apt** (Debian Trixie + Trixie-backports)
 - **Flatpak** (Flathub)
 - **Lumus Repository** (OBS/GitHub Actions) for custom packages
 
 ## Color Palette
 
 | Role | Hex | Usage |
 |------|-----|-------|
 | Cobalt Deep | `#003B5C` | Primary accent, active states |
 | Cobalt Mid | `#005A8D` | Hover, borders, progress |
 | Cobalt Light | `#007BB5` | Subtle accents |
 | Obsidian | `#0D0F11` | Main background |
 | Obsidian Elevated | `#161A1D` | Cards, panels |
 | Obsidian Border | `#1F262B` | Dividers, input borders |
 | Soft White | `#E8EBEF` | Primary text |
 | Soft White Muted | `#A8B0B8` | Secondary text |
 | Soft White Subtle | `#6B7680` | Disabled, hints |
 
 ## Development
 
 ### Adding Packages to Lumus Repo
 
 ```bash
 # Package structure in packaging/debian/<package>/
 # Build via OBS or GitHub Actions
 ```
 
 ### Kernel Development
 
 ```bash
 cd kernel
 ./build.sh  # Builds .deb packages for Lumus repo
 ```
 
 ### Theme Development
 
 ```bash
 # Plasma theme in theme/plasma/
 # Test: plasmashell --replace (in Plasma session)
 ```
 
 ## License
 
 - Code: MIT OR GPL-3.0 (see individual files)
 - Assets: CC-BY-4.0
 - Debian packages: Respect upstream licenses
 
 ## Links
 
 - [Architecture Decisions](docs/adr/)
 - [Issue Tracker](https://github.com/lumus-os/lumus-os/issues)
 - [Discussions](https://github.com/lumus-os/lumus-os/discussions)
 
 ---
