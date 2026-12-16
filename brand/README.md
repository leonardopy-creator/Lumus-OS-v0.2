 # Lumus OS — Brand Guidelines
 
 ## Logo Usage
 
 ### Clear Space
 Minimum clear space = **1× glyph height** (the vertical slit) on all sides.
 
 ### Minimum Size
 - Glyph only: **16×16 px** (favicon)
 - Horizontal lockup: **120×30 px**
 - Vertical lockup: **36×48 px**
 
 ### Approved Variants
 | File | Use Case |
 |------|----------|
 | `logo.svg` | Glyph only (app icons, favicons) |
 | `logo-wordmark.svg` | Horizontal (headers, footers, marketing) |
 | `logo-vertical.svg` | Vertical (avatars, square layouts) |
 | `logo-dark.svg` | Dark backgrounds (Obsidian `#0D0F11`) |
 | `logo-light.svg` | Light backgrounds (Soft White `#E8EBEF`) |
 
 ### Forbidden
 - ❌ Recoloring the glyph or wordmark
 - ❌ Adding drop shadows, glows, outlines
 - ❌ Rotating, stretching, or distorting
 - ❌ Placing on busy backgrounds without clear space
 - ❌ Using unapproved color combinations
 - ❌ Replacing Inter font with another typeface
 
 ## Color Usage
 
 ### Primary Palette
 - **Cobalt Deep `#003B5C`** — Primary actions, links, focus rings, active states
 - **Cobalt Mid `#005A8D`** — Hover states, borders, progress indicators
 - **Cobalt Light `#007BB5`** — Subtle accents, secondary icons
 
 ### Neutral Palette
 - **Obsidian `#0D0F11`** — Primary background (never pure `#000`)
 - **Obsidian Elevated `#161A1D`** — Cards, panels, sidebars
 - **Obsidian Border `#1F262B`** — Dividers, input borders, subtle outlines
 
 ### Text Palette
 - **Soft White `#E8EBEF`** — Primary text (never pure `#FFF`)
 - **Soft White Muted `#A8B0B8`** — Secondary text, descriptions
 - **Soft White Subtle `#6B7680`** — Disabled text, placeholders, hints
 
 ### Semantic Colors (Fixed)
 - Success: `#10B981`
 - Warning: `#F59E0B`
 - Error: `#EF4444`
 
 ## Typography
 
 ### Font Stack
 - **UI**: `Inter Variable` (preferred) → `Inter` → system UI fonts
 - **Mono**: `JetBrains Mono` → `Fira Code` → system mono
 
 ### Weights
 - Normal: 400
 - Medium: 500
 - Semibold: 600 (wordmark, headings)
 - Bold: 700 (emphasis only)
 
 ### Scale
 | Element | Size | Weight | Line Height |
 |---------|------|--------|-------------|
 | Display | 48px | 600 | 1.25 |
 | H1 | 32px | 600 | 1.25 |
 | H2 | 24px | 600 | 1.3 |
 | H3 | 20px | 600 | 1.4 |
 | Body Large | 16px | 400 | 1.5 |
 | Body | 14px | 400 | 1.5 |
 | Small | 12px | 400 | 1.5 |
 | Caption | 11px | 500 | 1.5 |
 
 ## Motion
 
 - **Easing**: `cubic-bezier(0.2, 0, 0, 1)` (Material "standard")
 - **Durations**: Fast 150ms, Normal 200ms, Slow 300ms
 - **Respect**: `prefers-reduced-motion: reduce` → disable non-essential animation
 
 ## Assets Generation
 
 ### PNG Favicons (from `favicon.svg`)
 ```bash
 # Requires: inkscape or rsvg-convert
 for size in 16 32 48 64 128 256 512; do
   inkscape -w $size -h $size favicon.svg -o favicon-${size}.png
 done
 # ICO for Windows
 convert favicon-16.png favicon-32.png favicon-48.png favicon.ico
 ```
 
 ### Plasma Theme Colors
 See `theme/plasma/colors/Lumus.colors` — generated from `palette.json`
 
 ### SDDM Theme
 See `theme/plasma/sddm/` — uses `logo-dark.svg` + palette
 
 ### Plymouth Theme
 See `theme/plymouth/` — uses `splash.svg` assets
 
 ## Implementation References
 
 - **CSS Custom Properties**: Map `palette.json` to `--lumus-*` variables
 - **Qt/QML**: Use `palette.json` semantic keys in Kirigami/QtQuick Controls
 - **GTK**: `theme/gtk/gtk.css` maps palette to `@define-color`
 - **KDE Plasma**: `theme/plasma/colors/Lumus.colors` (KColorScheme format)
 
 ## License
 
 Brand assets: **CC-BY-4.0** — Attribution required: "Lumus OS logo © Lumus OS Contributors"
 Code: **MIT**
 
 ---
 *Last updated: 2026-12-16*
