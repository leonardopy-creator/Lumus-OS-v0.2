 # ADR 0001: Base Distribution — Debian 13 (Trixie)
 
 ## Status
 Accepted
 
 ## Context
 We need a stable, secure, well-maintained base distribution for Lumus OS with:
 - Long-term support (LTS)
 - Large package repository
 - systemd as init system
 - Regular security updates
 - Good hardware support
 - Established build tools (live-build, debootstrap)
 
 ## Decision
 Use **Debian 13 (Trixie)** as the base distribution.
 
 ## Consequences
 ### Positive
 - 5 years LTS support via Debian LTS team
 - 50,000+ packages in main repository
 - Excellent security track record
 - systemd-native (matches our boot/management choice)
 - live-build supports Debian natively
 - Large community, extensive documentation
 - Stable kernel (6.11+) with backports available
 
 ### Negative
 - Older packages in stable (mitigated by backports + Flatpak)
 - Slower release cycle (mitigated by our own repo for gaming packages)
 - Non-free firmware requires explicit opt-in (handled via non-free-firmware archive area)
 
 ## Alternatives Considered
 - **Ubuntu LTS**: More desktop-focused but Snap-centric, heavier, less transparent
 - **Fedora**: Newer packages but shorter support (13 months), RPM-based
 - **Arch**: Rolling, no LTS, requires more maintenance
 - **openSUSE**: Good but smaller community, different tooling
 - **NixOS**: Declarative but steep learning curve, not Debian-compatible
 
 ## References
 - Debian 13 Release Information: https://www.debian.org/releases/trixie/
 - Debian Live Build: https://live-team.pages.debian.net/live-manual/
