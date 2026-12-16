---
name: KINI Landing Design System — Variation D3
description: Balanced Light & Dark Editorial-Interactive Hybrid for KINI public landing pages.
colors:
  deep-navy: "#071A2B"
  brand-navy: "#133B5D"
  elevated-navy: "#0F2E49"
  primary-amber: "#F39924"
  amber-text-light: "#B6630F"
  warm-porcelain: "#FAF9F6"
  white-surface: "#FFFFFF"
  primary-ink: "#0F172A"
  muted-ink: "#475569"
  border-light: "#E2E8F0"
typography:
  display:
    fontFamily: "Sora, sans-serif"
    fontWeight: 700
  body:
    fontFamily: "Geist Variable, Geist, Inter, sans-serif"
  mono:
    fontFamily: "JetBrains Mono, monospace"
rounded:
  md: "12px"
  pill: "9999px"
components:
  button-primary:
    backgroundColor: "{colors.primary-amber}"
    textColor: "{colors.deep-navy}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
  button-secondary-dark:
    backgroundColor: "rgba(7, 26, 43, 0.65)"
    textColor: "{colors.white-surface}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
  card-light:
    backgroundColor: "{colors.white-surface}"
    textColor: "{colors.primary-ink}"
    rounded: "{rounded.md}"
  card-dark:
    backgroundColor: "{colors.elevated-navy}"
    textColor: "{colors.white-surface}"
    rounded: "{rounded.md}"
---

# KINI Landing Design System — Variation D3 (Balanced Light & Dark Editorial-Interactive Hybrid)

## Mode & Visual Direction
- **Mode:** `Persuade` — High-craft editorial clarity paired with selective asymmetric bento layouts and purposeful interactive moments.
- **Visual Rhythm:** Authoritative deep-navy hero & showcase bands (`#071A2B`) alternating with warm porcelain editorial body sections (`#FAF9F6`) and crisp white card surfaces (`#FFFFFF`).

## Approved Color Tokens (Scoped to `body.kini-landing`)
- **Deep Navy:** `#071A2B` (hero, showcase, footer canvas)
- **Brand Navy:** `#133B5D` (headings on light, brand ink)
- **Elevated Navy:** `#0F2E49` (cards/surfaces on dark)
- **Primary Amber:** `#F39924` (primary CTAs, active indicators; pair with `#071A2B` dark text for >=4.5:1 contrast)
- **Text-Safe Amber (Light):** `#B6630F` (amber text/labels on `#FAF9F6`/`#FFFFFF`)
- **Warm Porcelain:** `#FAF9F6` (editorial light canvas)
- **White Surface:** `#FFFFFF` (cards on light)
- **Primary Ink:** `#0F172A`
- **Muted Ink:** `#475569`
- **Border:** `#E2E8F0`

## Typography
- **Display:** `Sora` (headings, `text-wrap: balance`, capped at weight 700, no italics)
- **Body & UI:** `Geist Variable` / `Geist` (`Inter` fallback)
- **Metadata & Tags:** `JetBrains Mono` (tabular numerals, durations, step tags)

## Motion & Accessibility
- **Easing:** `cubic-bezier(0.22, 1, 0.36, 1)`
- **Scroll Reveals:** `viewport={{ once: true, amount: 0.12 }}` — never re-hide content on scroll-up.
- **Reduced Motion:** Full `prefers-reduced-motion` support (`useReducedMotion()` + CSS media query).
- **Portal Isolation:** All landing tokens and overrides are strictly scoped under `body.kini-landing` so authenticated portals remain unaffected.
