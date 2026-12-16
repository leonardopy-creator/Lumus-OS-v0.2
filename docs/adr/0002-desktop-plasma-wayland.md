 # ADR 0002: Desktop Environment — KDE Plasma 6 on Wayland
 
 ## Status
 Accepted
 
 ## Context
 Need a desktop environment that is:
 - Lightweight (< 600MB RAM idle)
 - Wayland-native for modern graphics stack
 - Excellent gaming support (VRR, HDR, low latency)
 - Highly customizable for our branding
 - Qt6-based for modern development
 - Actively maintained
 
 ## Decision
 Use **KDE Plasma 6** with **KWin Wayland** compositor.
 
 ## Consequences
 ### Positive
 - Plasma 6 on Wayland: ~500MB RAM idle (vs GNOME ~800MB, Windows ~2.5GB)
 - KWin: Best VRR/HDR/latency support on Linux
 - Qt6: Modern, performant, our settings app uses Kirigami/Qt6
 - Breeze theme engine: Easy to customize with our Lumus colors
 - Plasmoids: Extensible panel/widgets
 - Activities: Powerful workspace management
 - KDE Connect: Phone integration
 - Excellent NVIDIA/AMD/Intel support
 
 ### Negative
 - Qt dependency adds ~100MB base
 - More complex than tiling WMs
 - Some GTK apps need theming (solved with Breeze-GTK + xdg-desktop-portal-gtk)
 
 ## Alternatives Considered
 - **GNOME 47**: Heavier (JS shell), less customizable, extension breakage
 - **Hyprland**: Tiling only, not mainstream gamer-friendly, wlroots maintenance burden
 - **Cosmic DE (Rust/iced)**: Promising but alpha, incomplete ecosystem
 - **Sway**: Tiling, minimal, no built-in panels/widgets
 - **XFCE/MATE**: X11-focused, no native Wayland, aging stack
 
 ## References
 - Plasma 6 Announcement: https://kde.org/announcements/plasma/6/
 - KWin Wayland Gaming: https://blog.martin-graesslin.com/blog/
