 # ADR 0006: Package Management — apt + Flatpak + Lumus Repository
 
 ## Status
 Accepted
 
 ## Context
 Need package management strategy that:
 - Uses Debian's apt for base system (stability, security)
 - Uses Flatpak for user applications (isolation, newer versions)
 - Provides custom Lumus packages (kernel, theme, settings, installer config)
 - Supports atomic updates with rollback
 - Enables third-party repos (Steam, Heroic, Lutris via Flatpak)
 
 ## Decision
 Three-layer package management:
 1. **apt (Debian Trixie + Backports)**: Base system, kernel, drivers, system libraries
 2. **Flatpak (Flathub)**: User apps — Steam, Heroic, Bottles, Discord, browsers, etc.
 3. **Lumus Repository (GitHub Packages / OBS)**: Custom packages — kernel, theme, lumus-settings, calamares-config
 
 ## Consequences
 ### Positive
 - apt: Rock-solid, security updates, huge repo, Debian-native tooling
 - Flatpak: Sandboxed, bundled runtimes, cross-distro, easy rollback per-app
 - Lumus Repo: Versioned custom packages, signed, integrated with apt
 - Clear separation: System vs User vs Custom
 - Atomic updates: apt + btrfs snapshots = safe upgrades
 
 ### Negative
 - Three sources to manage
 - Flatpak duplication: Some libs duplicated (mitigated by shared runtimes)
 - Lumus Repo: Requires hosting (GitHub Packages free for public, OBS free)
 - Dependency conflicts: apt vs Flatpak (mitigated by strict separation)
 
 ## Lumus Repository Structure
 ```
 https://apt.lumus-os.org/
 ├── trixie/
 │   ├── main/
 │   │   ├── binary-amd64/
 │   │   │   ├── Packages.gz
 │   │   │   └── Release
 │   │   └── source/
 │   │       └── Sources.gz
 │   └── Release.gpg
 ```
 
 ## Package Categories
 | Package | Source | Purpose |
 |---------|--------|---------|
 | linux-image-*-lumus | Lumus Repo | Custom gaming kernel |
 | linux-headers-*-lumus | Lumus Repo | Kernel headers for DKMS |
 | lumus-theme | Lumus Repo | Plasma/SDDM/Plymouth/GRUB theme |
 | lumus-settings | Lumus Repo | System settings application |
 | lumus-installer-config | Lumus Repo | Calamares branding/modules |
 | lumus-kernel-tweaks | Lumus Repo | Sysctl, modprobe, udev rules |
 | lumus-meta | Lumus Repo | Metapackages (desktop, gaming, handheld) |
 
 ## Build & Publish Pipeline
 1. **Kernel**: GitHub Actions → builds .deb → uploads to Lumus Repo
 2. **Theme/Settings**: GitHub Actions → builds .deb → uploads to Lumus Repo
 3. **ISO**: live-build pulls from Lumus Repo + Debian + Flatpak
 4. **Updates**: Users get Lumus packages via apt, Flatpak via Flathub
 
 ## Signing
 - All .deb packages signed with GPG key
 - Repository signed with same key
 - Key distributed via ISO and `lumus-archive-keyring` package
 - Secure Boot: Kernel modules signed with MOK key
 
 ## Hosting Options
 1. **GitHub Packages (apt)**: Free for public, 50GB limit, native GitHub integration
 2. **Open Build Service (OBS)**: Free for open source, powerful build farm, Debian-native
 3. **Self-hosted + CloudFlare R2**: Full control, costs ~$5/month
 
 Recommendation: Start with **GitHub Packages**, migrate to **OBS** if needed.
 
 ## References
 - Debian Repository Format: https://www.debian.org/doc/manuals/debian-reference/ch02.en.html
 - GitHub Packages apt: https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apt-registry
 - OBS: https://openbuildservice.org/
