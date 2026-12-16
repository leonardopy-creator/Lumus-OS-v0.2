 # ADR 0005: Graphics Stack — Mesa, NVIDIA, Flatpak Steam
 
 ## Status
 Accepted
 
 ## Context
 Need graphics stack that:
 - Supports AMD/Intel (open source) and NVIDIA (proprietary)
 - Provides latest Vulkan/OpenGL for gaming
 - Isolates Steam/Proton from system libraries
 - Works with anti-cheat (kernel-level)
 - Allows easy driver updates without system breakage
 
 ## Decision
 - **Mesa**: 24.3+ from trixie-backports (or custom build)
 - **NVIDIA**: Proprietary via DKMS (nvidia-dkms + nvidia-driver)
 - **Steam**: Flatpak only (com.valvesoftware.Steam)
 - **Proton**: Proton-GE via Flatpak + Steam Compatibility Tool interface
 - **Vulkan Layers**: dxvk, vkd3d, validation layers installed natively
 - **32-bit libs**: Multiarch i386 for Steam/Proton compatibility
 
 ## Consequences
 ### Positive
 - Flatpak Steam: Bundled runtime (steam-runtime), isolated from system glibc/mesa
 - Proton-GE: Latest fixes, custom patches, independent of system Wine
 - Mesa backports: Latest features (VK_EXT_shader_object, ray tracing) without rolling kernel
 - NVIDIA DKMS: Survives kernel updates automatically
 - 32-bit libs: Only what's needed, no full 32-bit userland
 - Anti-cheat: Works because Steam/Proton runs in Flatpak with kernel access
 
 ### Negative
 - Flatpak overhead: ~200-300MB extra RAM for Steam
 - Mesa backports: Must rebuild on Mesa updates
 - NVIDIA proprietary: Kernel taint, no Wayland GBM for older drivers (535+ OK)
 - Multiarch: Increases package count, potential conflicts (managed by pinning)
 
 ## Version Strategy
 | Component | Source | Update Policy |
 |-----------|--------|---------------|
 | Mesa | trixie-backports + custom | Monthly |
 | NVIDIA | Debian non-free + DKMS | On driver release |
 | Vulkan SDK | Debian + custom | Quarterly |
 | dxvk/vkd3d | Flatpak + native | With Proton-GE |
 | Proton-GE | Flatpak (SteamCompatTool) | With GE releases |
 
 ## Flatpak Permissions for Gaming
 ```
 flatpak override --filesystem=/run/udev:ro com.valvesoftware.Steam
 flatpak override --filesystem=host com.usebottles.bottles
 flatpak override --env=VK_ICD_FILENAMES=/var/lib/flatpak/exports/share/vulkan/icd.d/*.json com.valvesoftware.Steam
 ```
 
 ## Anti-Cheat Support
 - Easy Anti-Cheat: Works with Wine/Proton on kernel 6.6+
 - BattlEye: Works with Wine/Proton on kernel 6.10+
 - Both require: `CONFIG_SECURITY_LOCKDOWN_LSM=y` (enabled in our kernel)
 - No kernel module signing needed for user-space anti-cheat
 
 ## References
 - Flatpak Steam: https://flatpak.org/apps/com.valvesoftware.Steam
 - Proton-GE: https://github.com/GloriousEggroll/proton-ge-custom
 - Mesa: https://mesa3d.org/
 - NVIDIA Linux: https://www.nvidia.com/Download/index.aspx?lang=en-us
