# Stage Light prototype

Standalone HTML/CSS/JS prototype for the MiniOke redesign direction. It does
**not** touch the Flutter app.

Open `index.html` in any browser (no build step, no network, no external assets).

## What it demonstrates

- Semantic design tokens as CSS variables, dark and light themes.
- Responsive layout: bottom navigation on phones, side navigation from 900 px.
- Screens: Discover, Library, Singing, Results, Rank, Profile and a component
  state gallery.
- Component states: buttons (primary/secondary/ghost/danger/disabled/loading,
  three sizes), fields (default/error/read-only/disabled), chips, badges,
  banners, skeletons, empty and error states, sheet, dialog and toast.
- Keyboard operation (native controls, Escape closes overlays, focus is
  trapped inside overlays and returned to the trigger).
- Reduced motion: follows `prefers-reduced-motion`, with an in-app toggle on
  the Profile screen.
- Visible focus rings, skip link, landmarks, labels on icon-only controls,
  `aria-pressed`/`aria-current`/`aria-live` where they matter.

## Deliberate choices

- The singing stage stays dark in both themes (a venue metaphor); everything
  else switches.
- No external fonts, images or icons: system font stack and inline SVG only, so
  nothing is unlicensed and nothing loads from the network.
- Text over the stage uses solid surface tokens, never gradients.

## Files

| File | Purpose |
| --- | --- |
| `index.html` | All screens and the SVG icon sprite |
| `styles.css` | Tokens, components, responsive rules, reduced motion |
| `app.js` | Navigation, themes, overlays, demo pitch meter and timer |

## Not in this prototype

Real audio, a real pitch engine, backend calls, and the full per-screen spec.
Those belong to later gates once this direction is approved.
