---
name: Serene Nest
colors:
  surface: "#f8f9ff"
  surface-dim: "#cbdbf5"
  surface-bright: "#f8f9ff"
  surface-container-lowest: "#ffffff"
  surface-container-low: "#eff4ff"
  surface-container: "#e5eeff"
  surface-container-high: "#dce9ff"
  surface-container-highest: "#d3e4fe"
  on-surface: "#0b1c30"
  on-surface-variant: "#3e4947"
  inverse-surface: "#213145"
  inverse-on-surface: "#eaf1ff"
  outline: "#6e7977"
  outline-variant: "#bdc9c6"
  surface-tint: "#006a63"
  primary: "#005c55"
  on-primary: "#ffffff"
  primary-container: "#0f766e"
  on-primary-container: "#a3faef"
  inverse-primary: "#80d5cb"
  secondary: "#006c49"
  on-secondary: "#ffffff"
  secondary-container: "#6cf8bb"
  on-secondary-container: "#00714d"
  tertiary: "#694d00"
  on-tertiary: "#ffffff"
  tertiary-container: "#876400"
  on-tertiary-container: "#ffe8be"
  error: "#ba1a1a"
  on-error: "#ffffff"
  error-container: "#ffdad6"
  on-error-container: "#93000a"
  primary-fixed: "#9cf2e8"
  primary-fixed-dim: "#80d5cb"
  on-primary-fixed: "#00201d"
  on-primary-fixed-variant: "#00504a"
  secondary-fixed: "#6ffbbe"
  secondary-fixed-dim: "#4edea3"
  on-secondary-fixed: "#002113"
  on-secondary-fixed-variant: "#005236"
  tertiary-fixed: "#ffdf9f"
  tertiary-fixed-dim: "#f9bd22"
  on-tertiary-fixed: "#261a00"
  on-tertiary-fixed-variant: "#5c4300"
  background: "#f8f9ff"
  on-background: "#0b1c30"
  surface-variant: "#d3e4fe"
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: "700"
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-xl-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: "700"
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: "600"
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: "600"
    lineHeight: 32px
    letterSpacing: "0"
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: "600"
    lineHeight: 28px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: "400"
    lineHeight: 28px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: "400"
    lineHeight: 26px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: "400"
    lineHeight: 22px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: "600"
    lineHeight: 24px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: "600"
    lineHeight: 20px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: "600"
    lineHeight: 16px
    letterSpacing: 0.02em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-desktop: 1.5rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2.5rem
  space-xs: 0.375rem
  space-sm: 0.75rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system is engineered specifically for individuals on the Autism Spectrum (ASD), their caregivers, and multidisciplinary therapy teams. It prioritizes sensory calmness, spatial predictability, psychological safety, and cognitive ease.

### Target Audience & Emotional Intent

- **Emotional Palette:** Safe, grounded, unhurried, reassuring, and dignified.
- **Sensory Ergonomics:** Zero high-frequency visual noise. No jarring transitions, blinking alerts, chaotic drop shadows, or abrasive high-saturation fills. Interactions operate with clear cause-and-effect predictability.
- **Aesthetic Direction:** Soft Tactile Minimalism. The interface relies on generous white space, large touch surfaces with deliberate feedback, clear spatial boundaries, and organic rounded contours that eliminate harsh geometric tension.

## Colors

The palette uses calming, biophilic teals and soft botanical greens against quiet slate backgrounds to regulate visual stimulation and maintain accessible contrast ratios (exceeding WCAG 2.1 AA and AAA standards for core readable surfaces).

### Application Hierarchy

- **Canvas & Backgrounds:** The base app background uses quiet, ultra-soft cool tints (`#F8FAFC` to `#F1F5F9`). Pure white (`#FFFFFF`) is reserved strictly for interactive foreground tiles and elevated content cards to demarcate readable zones clearly.
- **Primary Teal (`#0F766E`):** Represents structure, navigation anchors, key interactive states, and active items. Deep teal tones (`#115E59`) anchor high-emphasis interactive states without harsh contrast shocks.
- **Secondary Mint (`#10B981` / `#D1FAE5`):** Reserved for validation, completion states, calm confirmations, and tranquil supportive indicators.
- **Functional & Emotional Accents:**
  - **Positive Milestones & Rewards:** Soft Amber (`#FBBF24`) provides a warm, non-strobe celebratory cue.
  - **Gentle Caution:** Calibrated warm amber-orange (`#F97316`) for alerts requiring deliberate user attention without triggering anxiety.
  - **Compassionate Alerts:** Subdued empathetic crimson (`#EF4444`) paired with background tint `#FEE2E2`. Never use flashing or full-bleed saturated red states.
- **Typography & Structure:** Primary copy leverages deep slate (`#1E293B`) to avoid the blinding optical glare of absolute black (`#000000`). Secondary guidance and metadata leverage `#64748B`. Structural borders rely on a stable, reassuring tone (`#E2E8F0`).

## Typography

The design system relies entirely on **Plus Jakarta Sans** for its clear geometry, open counters, rounded terminal stroke behavior, and high legibility under varying neurodiverse cognitive loads.

### Typesetting Principles

- **Generous Line Height:** Body text maintains a minimum line height ratio of 1.6x to prevent visual crowd-tracking failure during reading.
- **Predictable Weight System:** Restrict weights strictly to `400` (Regular) for flowing text and descriptive passages, `600` (Semi-Bold) for structural labels and interactive cues, and `700` (Bold) for main landmarks and page headlines. Avoid thin or hairline weights entirely.
- **Tracking & Alignment:** Do not use all-caps transformations for sentences or lengthy labels. Avoid justified alignment to prevent rivers of white space that disrupt scanning.

## Layout & Spacing

The layout model enforces a calm, single-focus visual cadence designed to eliminate cognitive clutter and motor hesitation.

### Grid & Form Factors

- **Mobile (Base, 360px – 599px):** 4-column layout, `1rem` outer canvas margin, `1rem` column gutters. Content blocks prefer a single-column stacked hierarchy to eliminate decision fatigue.
- **Tablet (600px – 1023px):** 8-column layout, `1.5rem` outer margins, `1rem` column gutters. Two-pane layouts place context on the left and detail on the right with clear spatial separation.
- **Desktop (1024px+):** 12-column layout maxed at 1120px container width to avoid long, exhausting reading spans; `2.5rem` outer canvas margins and `1.5rem` gutters.

### Rhythm & Proximity

- Use large inter-block spacing (`space-lg` to `space-xl`) between independent conceptual tasks to clearly signal boundaries.
- Form fields, buttons, and actionable items must maintain a minimum target distance of `space-sm` (12px) to prevent accidental taps.

## Elevation & Depth

Visual depth is communicated primarily through **tonal separation and soft architectural borders**, rather than heavy or stark drop shadows that can distort spatial perception.

### Depth Mechanics

- **Base Level (Canvas):** Tone `#F8FAFC`. Completely flat.
- **Interactive Container (Cards & Panels):** Solid `#FFFFFF` fill resting over the base, structurally bounded by a crisp 1px border of `#E2E8F0`.
- **Subtle Elevation Layer:** Where floating layers are necessary (such as active navigation drawers or non-intrusive bottom sheets), use a soft, ambient, low-contrast shadow tinted with neutral slate:
  - `box-shadow: 0 4px 20px -2px rgba(100, 116, 139, 0.08), 0 2px 6px -1px rgba(100, 116, 139, 0.04)`
- **Interactive State Lift:** Elements do not radically jump or pop when focused. State transitions rely on background tone shifts (e.g., `#F8FAFC` to `#F1F5F9`) and a persistent 2px outer outline in `#14B8A6` with a 2px offset.

## Shapes

The interface embraces an organic, approachable silhouette. Sharp 90-degree corners are eliminated to evoke safety, friendliness, and tactile comfort.

### Radius System

- **Base Components (Inputs, Buttons, Badges):** 0.5rem (8px) to 0.75rem (12px).
- **Surface Units (Standard Content Cards, Dialogs):** `rounded-lg` (1rem / 16px).
- **Dominant Containers (Primary Hero Modules, Sensory Modals, Bottom Sheets):** `rounded-xl` (1.5rem / 24px).
- **Selection Chips & Status Indicators:** Fully rounded capsule/pill contours (`9999px`) to emphasize touch-friendliness and clear segmentation.

## Components

All components are optimized for accessibility, predictable motor interactions, and low sensory load.

### Buttons & Interactive Hit Areas

- **Dimensions:** Primary and secondary actions require a strict minimum touch height of `52px` (optimal `56px`), with horizontal padding of `space-lg`.
- **Primary Action:** Solid background `#0F766E`, text `#FFFFFF`, radius `12px`. Hover/Active state shifts smoothly to `#115E59`.
- **Secondary Action:** Mint surface `#D1FAE5`, text `#065F46`, 1px border `#A7F3D0`.
- **Tertiary/Ghost Action:** Transparent background, text `#0F766E`, 1px solid border `#CBD5E1`.
- **Icon Pairing:** Any icon inside a button must sit adjacent to an explicit, easy-to-read text label. Standalone icon buttons must have a persistent tooltip and accessibility label.

### Content Cards

- Constructed with `#FFFFFF` background, bounded by a uniform 1px `#E2E8F0` border, `rounded-xl` (24px) corners, and internal padding of `space-lg` (24px).
- Complex cards must be segmented with subtle background fills (such as an internal panel using `#F8FAFC`) rather than dividing lines, keeping visual clutter to a minimum.

### Form Inputs & Selectors

- **Input Fields:** Minimum height `52px`, background `#FFFFFF`, border `1.5px solid #CBD5E1`, internal padding `0 16px`.
- **Focus State:** 2px solid `#0F766E` with an outer soft halo (`0 0 0 3px rgba(20, 184, 166, 0.2)`).
- **Validation Messages:** Never rely on color alone. Pair text in `#B91C1C` with a persistent supportive icon, accompanied by descriptive instruction on how to resolve the issue.

### Checkboxes, Radios & Switches

- **Hit Area:** The interactive tap zone spans at least `48px x 48px`, even if the visual element is `24px x 24px`.
- **Selection States:** Clear, filled glyphs (`#0F766E` active fill with high-contrast white inner indicators). Radios feature a distinct nested circular dot with high contrast.

### Tags, Chips & Filters

- Set at a `40px` height with pill radius (`9999px`). Default unselected chips feature `#F1F5F9` background with `#475569` text. Selected chips transition to `#D1FAE5` with `#065F46` text and a visible checkmark icon.

### Progress & Routine Trackers

- Continuous progress bars use a generous height of `12px` to `16px` with pill-shaped caps.
- Background track is `#E2E8F0`, while active progress fills with soothing `#10B981` or `#0F766E`. Progress bars animate smoothly without sudden jumps or pulsing strobes.
