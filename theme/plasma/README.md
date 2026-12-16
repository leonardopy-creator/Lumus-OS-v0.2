 # Lumus Plasma Theme
 
 ## Structure
 ```
 plasma/
 ├── colors/
 │   └── Lumus.colors          # KDE color scheme
 ├── look-and-feel/
 │   └── Lumus/                # Plasma Look-and-Feel package
 │       ├── metadata.desktop
 │       ├── contents/
 │       │   ├── splash/       # Splash screen (optional)
 │       │   └── ...
 ├── sddm/
 │   └── Lumus/                # SDDM theme
 │       ├── Main.qml
 │       ├── theme.conf
 │       └── assets/
 ├── plasma/
 │   └── Lumus/                # Plasma desktop theme
 │       ├── metadata.desktop
 │       ├── widgets/
 │       └── ...
 ├── aurorae/
 │   └── Lumus/                # Window decorations
 └── cursors/
     └── Lumus/                # Cursor theme
 ```
 
 ## Installation
 
 ### System-wide
 ```bash
 sudo cp -r plasma/look-and-feel/Lumus /usr/share/plasma/look-and-feel/
 sudo cp -r plasma/desktoptheme/Lumus /usr/share/plasma/desktoptheme/
 sudo cp -r plasma/sddm/Lumus /usr/share/sddm/themes/
 sudo cp -r plasma/aurorae/Lumus /usr/share/aurorae/themes/
 sudo cp -r plasma/cursors/Lumus /usr/share/icons/
 sudo cp plasma/colors/Lumus.colors /usr/share/color-schemes/
 ```
 
 ### User
 ```bash
 cp -r plasma/look-and-feel/Lumus ~/.local/share/plasma/look-and-feel/
 cp -r plasma/desktoptheme/Lumus ~/.local/share/plasma/desktoptheme/
 cp -r plasma/aurorae/Lumus ~/.local/share/aurorae/themes/
 cp -r plasma/cursors/Lumus ~/.local/share/icons/
 cp plasma/colors/Lumus.colors ~/.local/share/color-schemes/
 ```
 
 ## Color Scheme (Lumus.colors)
 Generated from `brand/palette.json`:
 - Window/Background: `#0D0F11` (Obsidian)
 - View/Background: `#0D0F11`
 - Button/Background: `#161A1D` (Obsidian Elevated)
 - Selection/Background: `#003B5C` (Cobalt Deep)
 - Text/Foreground: `#E8EBEF` (Soft White)
 - Inactive Text: `#A8B0B8` (Soft White Muted)
 - Link/Highlight: `#007BB5` (Cobalt Light)
 
 ## SDDM Theme
 Minimal login screen:
 - Centered logo + wordmark
 - Username/password fields
 - Session selector (Plasma Wayland, Plasma X11)
 - Error messaging
 - Version info
 
 ## Cursor Theme
 Based on Breeze cursors:
 - Larger default size (28px)
 - Cobalt accent on resize/move cursors
 - Animated busy cursor (cobalt pulse)
 
 ## Development
 Edit source files in `theme/plasma/` then run:
 ```bash
 # Test Plasma theme
 plasmashell --replace &
 
 # Test SDDM theme (requires logout)
 sddm-greeter --test-mode --theme /usr/share/sddm/themes/Lumus
 ```
 
 ## Packaging
 The `lumus-theme` Debian package installs all components to `/usr/share/`.
