# SnapBrand design system

Visual world for the website (FigCraft + future frontend). Mode mix: **Persuade** on marketing surfaces, **Operate** on checkout and audit flows.

## Direction

Quiet precision. The product is an audit instrument, not a hype SaaS dashboard. One accent color for action and signal; everything else is ink, paper, and fog. Large calm type, few borders, almost no cards in the hero.

## Color

| Token | Hex | Use |
|-------|-----|-----|
| `ink` | `#121A1F` | Primary text, logo wordmark, filled primary buttons |
| `paper` | `#F6F7F4` | Page background (cool near-white, not cream) |
| `fog` | `#E4E8E3` | Subtle bands, input fills, dividers |
| `white` | `#FFFFFF` | Elevated panels, nav bar |
| `mute` | `#5C676F` | Secondary text, captions, helper copy |
| `signal` | `#0F6E62` | Primary CTA fill/text link, focus, success accent |
| `signal-soft` | `#D5EBE6` | Soft chips, selected platform tint, progress track |
| `danger` | `#A33B3B` | Errors and destructive notes only |

Do not introduce purple gradients, terracotta, or neon lime. Dark mode is out of scope for Phase 1.

## Typography

| Role | Face | Notes |
|------|------|-------|
| Display / H1 | **Fraunces** (soft optical serif) or FigCraft closest serif | Brand name and landing headline only |
| UI / body | **DM Sans** (or FigCraft geometric sans) | Nav, forms, tables, buttons |
| Data | Same UI face, tabular figures when available | Metrics in results/progress |

Scale (desktop): H1 48–56 / H2 28–32 / H3 20 / body 16 / caption 13. Tracking on display ≤ −0.02em. Sentence case everywhere; no ALL-CAPS eyebrows.

## Layout

- Desktop canvas **1440** wide content, **1280** frame for FigCraft screens.
- Marketing: left-aligned copy, generous top margin, one CTA group.
- Operate screens: top nav + single column form (max ~560px) or split summary | form.
- Radius: controls **8px**, panels **12px**. No pill buttons except tiny filter chips.
- Elevation: prefer 1px `fog` border over soft stacked shadows. One soft shadow only under floating nav if needed.

## Components

- **Primary button:** `ink` fill, white label; hover darken slightly. Alternate primary on marketing can use `signal`.
- **Secondary button:** transparent, `ink` text, 1px `fog` border.
- **Input:** `fog` fill, no heavy border until focus (`signal` ring).
- **Platform chip:** name + price; selected = `signal-soft` fill + `signal` text.
- **Status:** queued mute, running signal, done ink check, fail danger.

## Copy voice

Plain, active, specific. Buttons name the next action (“Add TikTok”, “Pay now”, “Download report”). Describe the PDF assessment and its growth recommendations before mentioning the supporting Excel data. Label estimates as estimated.

## Principles

1. Brand name is the hero signal on Landing — not a dashboard of stats.
2. One job per screen after Packages.
3. Color is scarce; `signal` appears for action and truth highlights only.
4. Cards are for choices (platforms) and line items — not decoration.
