---
name: ObrasCheck 2.0 System
colors:
  surface: '#101419'
  surface-dim: '#101419'
  surface-bright: '#36393f'
  surface-container-lowest: '#0b0e13'
  surface-container-low: '#191c21'
  surface-container: '#1d2025'
  surface-container-high: '#272a30'
  surface-container-highest: '#32353b'
  on-surface: '#e0e2ea'
  on-surface-variant: '#c1c7d3'
  inverse-surface: '#e0e2ea'
  inverse-on-surface: '#2d3036'
  outline: '#8b919d'
  outline-variant: '#414752'
  surface-tint: '#a3c9ff'
  primary: '#a3c9ff'
  on-primary: '#00315d'
  primary-container: '#0b6ec2'
  on-primary-container: '#e8efff'
  inverse-primary: '#0060ab'
  secondary: '#afc8ee'
  on-secondary: '#173150'
  secondary-container: '#324a6b'
  on-secondary-container: '#a1bae0'
  tertiary: '#ffb787'
  on-tertiary: '#512400'
  tertiary-container: '#ac5400'
  on-tertiary-container: '#ffece1'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#d3e3ff'
  primary-fixed-dim: '#a3c9ff'
  on-primary-fixed: '#001c39'
  on-primary-fixed-variant: '#004883'
  secondary-fixed: '#d3e3ff'
  secondary-fixed-dim: '#afc8ee'
  on-secondary-fixed: '#001c39'
  on-secondary-fixed-variant: '#304868'
  tertiary-fixed: '#ffdcc7'
  tertiary-fixed-dim: '#ffb787'
  on-tertiary-fixed: '#311300'
  on-tertiary-fixed-variant: '#733600'
  background: '#101419'
  on-background: '#e0e2ea'
  surface-variant: '#32353b'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-md:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  code:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  base: 4px
  unit-1: 0.25rem
  unit-2: 0.5rem
  unit-4: 1rem
  unit-6: 1.5rem
  unit-8: 2rem
  unit-12: 3rem
  container-max: 1280px
  gutter: 24px
---

## Brand & Style
The design system is built upon a philosophy of **Functional Minimalism**. It is designed for high-stakes environments where clarity and speed of information processing are paramount. The aesthetic is "Skeletal Architectural"—stripping away all decorative artifice to leave only the structure and the data.

The system targets professional project managers and engineers who require a "heads-up display" feel. By utilizing a pure black foundation and high-precision typography, it evokes a sense of technical authority and modern efficiency. The emotional response is one of calm control amidst complex data.

## Colors
The palette is strictly functional. The background is a **Pure Dark (#0e0e0e)** to maximize contrast and reduce eye strain in varying light conditions. 

- **Primary Blue (#0b6ec2):** Reserved exclusively for high-intent Actions and Primary CTAs. It should never be used for decorative elements or secondary navigation.
- **Surface Logic:** Instead of shadows, we use a slight tonal shift to `#161616` for cards or modals to distinguish them from the base canvas.
- **Borders:** The `#2a2a2a` border is the primary tool for layout containment, maintaining a "blueprint" aesthetic.

## Typography
We utilize **Inter** for its exceptional legibility and neutral character. Hierarchy is created through extreme weight variance rather than color.

- **Scanning Priority:** Use `headline-md` for section titles to allow users to anchor their eyes while scrolling.
- **Labels:** Small, uppercase, semi-bold labels are used for metadata and table headers to differentiate data from descriptors.
- **Tracking:** Headlines use slight negative letter-spacing for a more compact, "engineered" look.

## Layout & Spacing
The layout follows a **Rigid Fixed Grid** on desktop and a **Fluid Fluid Grid** on mobile.

- **Breathing Room:** Despite being a data-heavy system, we use generous margins (`unit-8` or `unit-12`) at the edges of the screen to focus the user's attention on the central content block.
- **The 4px Rhythm:** All spacing between elements must be a multiple of 4px. Use `unit-4` (16px) as the standard padding for components like cards and input fields.
- **Density Management:** For lists and tables, use `unit-2` (8px) vertical padding to maintain high information density while ensuring click targets remain accessible.

## Elevation & Depth
This design system intentionally eschews shadows to maintain a flat, "digital paper" feel. 

- **Level 0 (Base):** `#0e0e0e` - The main background.
- **Level 1 (Surface):** `#161616` - Used for cards, sidebars, and header bars. 
- **Containment:** Differentiation is achieved through the `#2a2a2a` border. Every interactive element or container must have this 1px solid border.
- **Active State:** When an element is focused or active, the border color may transition to the primary blue or a lighter grey (`#444444`).

## Shapes
We use a **Soft (4px)** radius for most UI elements. This subtle rounding softens the clinical nature of the dark mode without making the interface feel "friendly" or "consumer-grade."

- **Containers:** All cards, buttons, and inputs use the standard 4px radius.
- **Icons:** Should be stroke-based (linear) with a 1.5px or 2px weight to match the refined lines of the typography and borders.

## Components

### Buttons
- **Primary:** Solid `#0b6ec2` background with white text. No gradient. 
- **Secondary:** Transparent background with `#2a2a2a` border. Text is `#f5f5f5`.
- **Tertiary/Ghost:** No border or background. Used for low-priority actions like "Cancel."

### Input Fields
- **Default State:** 1px border (`#2a2a2a`), background `#0e0e0e`.
- **Focus State:** 1px border (`#0b6ec2`), no shadow.
- **Labels:** Always placed above the input using `label-sm`.

### Cards
- Cards are flat containers with a 1px `#2a2a2a` border. 
- Background is slightly elevated to `#161616` if placed on the base background.

### Data Tables
- Header row uses `label-sm` with a bottom border only.
- Row hover state uses a subtle background color shift to `#1f1f1f`.
- No vertical dividers; use horizontal lines only to facilitate horizontal scanning.

### Chips & Status Indicators
- Statuses (Pending, Complete, Delayed) should use a small 8px dot of color (Yellow, Green, Red) next to `body-md` text rather than filling the entire chip with color. This maintains the minimalist integrity.