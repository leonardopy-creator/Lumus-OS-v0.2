 # Lumus Settings Assets
 
 ## Required Files
 Place in `lumus-settings/assets/`:
 
 - `logo.svg` — Main logo (from brand/)
 - `lumus-icon.svg` — App icon (simplified logo for taskbar/dock)
 
 ## Copy from Brand
 ```bash
 cp ../../brand/logo.svg assets/logo.svg
 cp ../../brand/logo.svg assets/lumus-icon.svg
 # Or create a simplified version for small sizes
 ```
 
 ## Icon Guidelines
 - App icon: 256x256, scalable SVG
 - Simplified for small sizes (16x16, 24x24)
 - Cobalt slit on obsidian background
 - No text in icon (text in desktop file)
 
 ## Installation
 CMake installs to:
 - `/usr/share/icons/hicolor/scalable/apps/org.lumus.settings.svg`
 - `/usr/share/applications/org.lumus.settings.desktop`
 - `/usr/share/metainfo/org.lumus.settings.metainfo.xml`
 - `/usr/share/dbus-1/services/org.lumus.settings.service`
 - `/usr/share/polkit-1/actions/org.lumus.settings.policy`
 
 ## Screenshots (for AppStream)
 Place in `assets/screenshots/`:
 - `main.png` — Main window (900x650)
 - `drivers.png` — GPU Drivers page
 - `gamemode.png` — Game Mode page
 - `snapshots.png` — Snapshots page
 - `kernel.png` — Kernel page
 - `updates.png` — Updates page
 
 Format: PNG, 16:9 aspect, minimal UI chrome.
