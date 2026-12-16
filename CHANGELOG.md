 # Lumus OS Changelog
 
 All notable changes to this project will be documented in this file.
 
 The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
 and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
 
 ## [Unreleased]
 
 ### Added
 - Initial repository structure
 - Brand identity (palette, logos, splash)
 - Kernel configuration (PREEMPT_DYNAMIC, SCHED_EXT, HZ=1000, gaming tuned)
 - live-build configuration for Debian 13 (Trixie) ISO
 - KDE Plasma 6 Wayland desktop package list
 - Gaming package list (Steam, Proton-GE, Heroic, Lutris, Bottles, Vulkan stack)
 - btrfs subvolume layout with snapper snapshots
 - systemd-boot with Secure Boot support
 - Lumus theme (Plasma, SDDM, Plymouth, GRUB, GTK)
 - Calamares installer branding and custom modules
 - lumus-settings application (Kirigami/Qt6)
 - GitHub Actions CI/CD workflows
 - Architecture Decision Records (ADRs)
 
 ### Changed
 - N/A (initial release)
 
 ### Deprecated
 - N/A
 
 ### Removed
 - N/A
 
 ### Fixed
 - N/A
 
 ### Security
 - N/A
 
 ---
 
 ## [1.0.0] - 2026-12-16 (Planned: "lumen")
 
 ### Added
 - First stable release of Lumus OS
 - Debian 13 (Trixie) base
 - KDE Plasma 6.2 on Wayland
 - Custom gaming kernel 6.11+
 - btrfs + systemd-boot + Secure Boot
 - Flatpak Steam + Proton-GE + Heroic + Lutris + Bottles
 - GameMode, MangoHud, vkBasalt integration
 - Lumus Settings control center
 - Calamares installer with GPU detection
 - btrfs snapshots with rollback
 - OOBE (Out of Box Experience)
 
 ### Performance Targets
 - Idle RAM: < 650 MB (Plasma 6 Wayland)
 - Boot time: < 10 seconds (NVMe)
 - Game launch latency: < 2 seconds (Steam Flatpak)
 - Frame pacing: < 1ms jitter (sched-ext)
 
 ---
 
 ## Version History
 
 | Version | Codename | Base | Release Date | Notes |
 |---------|----------|------|--------------|-------|
 | 1.0.0 | lumen | Debian 13 (Trixie) | 2026-Q2 (Planned) | Initial stable |
 
 ---
 
 *For detailed technical decisions, see [Architecture Decision Records](docs/adr/).*
