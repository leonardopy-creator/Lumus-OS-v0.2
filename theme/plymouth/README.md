 # Plymouth Boot Splash Assets
 
 ## Required Files
 Place in `/usr/share/plymouth/themes/lumus/`:
 
 - `lumus.plymouth` — Theme definition (already in repo)
 - `lumus.script` — Animation script (already in repo)
 - `logo.png` — 256x256 PNG, cobalt slit on transparent
 - `progress_box.png` — Progress bar background
 - `progress_bar.png` — Progress bar fill
 
 ## Asset Generation
 
 ### From SVG
 ```bash
 # Logo
 inkscape -w 256 -h 256 ../brand/logo.svg -o logo.png
 
 # Progress box (400x8, rounded corners, obsidian with border)
 # Progress bar (396x4, cobalt deep)
 ```
 
 ### Colors
 - Background: `#0D0F11` (Obsidian)
 - Progress box: `#161A1D` (Obsidian Elevated) with `#1F262B` border
 - Progress bar: `#003B5C` (Cobalt Deep)
 - Logo: `#003B5C` slit with `#005A8D` highlights
 
 ## Animation
 The script implements:
 - Pulsing logo glow (0.7 → 1.0 opacity)
 - Progress bar fill based on boot progress
 - Status text updates
 - Version text in bottom-right
 
 ## Testing
 ```bash
 # Test in VM
 plymouthd --debug --debug-file=/tmp/plymouth.log --attach-to-session
 plymouth --show-splash
 sleep 5
 plymouth --quit
 ```
 
 ## Fallback
 If Plymouth fails, systemd-boot will show text mode with kernel cmdline.
