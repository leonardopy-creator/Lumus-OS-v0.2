 # GRUB Theme Assets
 
 ## Required Files
 Place in `/boot/grub/themes/lumus/`:
 
 - `theme.txt` — Theme definition (already in repo)
 - `background.png` — 1920x1080 background
 - `logo.png` — 256x256 logo
 - `menu_selected_c.png` — Selected item center
 - `menu_selected_n.png` — Selected item north
 - `menu_selected_s.png` — Selected item south
 - `menu_selected_e.png` — Selected item east
 - `menu_selected_w.png` — Selected item west
 - `menu_selected_ne.png` — Selected item northeast
 - `menu_selected_nw.png` — Selected item northwest
 - `menu_selected_se.png` — Selected item southeast
 - `menu_selected_sw.png` — Selected item southwest
 
 ## Asset Generation
 
 ### Background
 - 1920x1080, Obsidian `#0D0F11`
 - Subtle vignette
 - Logo centered top
 - Version text bottom
 
 ### Selected Item (9-slice)
 Create a 64x64 base with 8px borders:
 - Center: Cobalt Deep `#003B5C`
 - Borders: Cobalt Mid `#005A8D`
 - Corners: Same
 
 Slice into 9 pieces using ImageMagick:
 ```bash
 convert menu_selected.png -crop 8x8+0+0 menu_selected_nw.png
 convert menu_selected.png -crop 48x8+8+0 menu_selected_n.png
 convert menu_selected.png -crop 8x8+56+0 menu_selected_ne.png
 convert menu_selected.png -crop 8x48+0+8 menu_selected_w.png
 convert menu_selected.png -crop 48x48+8+8 menu_selected_c.png
 convert menu_selected.png -crop 8x48+56+8 menu_selected_e.png
 convert menu_selected.png -crop 8x8+0+56 menu_selected_sw.png
 convert menu_selected.png -crop 48x8+8+56 menu_selected_s.png
 convert menu_selected.png -crop 8x8+56+56 menu_selected_se.png
 ```
 
 ## Colors
 - Background: `#0D0F11`
 - Item text: `#E8EBEF`
 - Selected text: `#E8EBEF`
 - Selected background: `#003B5C` (9-slice)
 - Progress bar bg: `#1F262B`
 - Progress bar fg: `#003B5C`
 - Progress text: `#E8EBEF`
 
 ## Font
 - Inter Regular 16 for items
 - Inter SemiBold 16 for selected
 - Inter Regular 12 for progress/help text
 
 ## Installation
 ```bash
 # Update grub config
 grub-mkconfig -o /boot/grub/grub.cfg
 ```
 
 ## Note
 Primary bootloader is systemd-boot. GRUB theme is fallback for systems
 where systemd-boot cannot be used.
