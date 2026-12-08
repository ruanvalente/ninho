---
name: Serene Nest
colors:
  surface: "#eff4fd"
  surface-dim: "#d3e1f8"
  surface-bright: "#f7f9ff"
  surface-container-lowest: "#ffffff"
  surface-container-low: "#edf3ff"
  surface-container: "#e5eeff"
  surface-container-high: "#dde6f3"
  surface-container-highest: "#cddcf7"
  on-surface: "#142441"
  on-surface-variant: "#435d88"
  inverse-surface: "#203355"
  inverse-on-surface: "#eff5ff"
  outline: "#667c9f"
  outline-variant: "#b3c5e4"
  surface-tint: "#285cda"
  primary: "#285cda"
  on-primary: "#ffffff"
  primary-container: "#285cda"
  on-primary-container: "#ffffff"
  inverse-primary: "#aec6e6"
  secondary: "#395cb4"
  on-secondary: "#ffffff"
  secondary-container: "#dde6f3"
  on-secondary-container: "#243e77"
  tertiary: "#4964bb"
  on-tertiary: "#ffffff"
  tertiary-container: "#dee7ff"
  on-tertiary-container: "#243e77"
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
  background: "#eff4fd"
  on-background: "#142441"
  surface-variant: "#dde6f3"
typography:
  headline-xl:
    fontFamily: Poppins
    fontSize: 36px
    fontWeight: "600"
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-xl-mobile:
    fontFamily: Poppins
    fontSize: 28px
    fontWeight: "600"
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Poppins
    fontSize: 28px
    fontWeight: "600"
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Poppins
    fontSize: 22px
    fontWeight: "600"
    lineHeight: 32px
    letterSpacing: "0"
  headline-md:
    fontFamily: Poppins
    fontSize: 20px
    fontWeight: "600"
    lineHeight: 28px
  body-lg:
    fontFamily: Poppins
    fontSize: 18px
    fontWeight: "400"
    lineHeight: 28px
  body-md:
    fontFamily: Poppins
    fontSize: 16px
    fontWeight: "400"
    lineHeight: 26px
  body-sm:
    fontFamily: Poppins
    fontSize: 14px
    fontWeight: "400"
    lineHeight: 22px
  label-lg:
    fontFamily: Poppins
    fontSize: 16px
    fontWeight: "600"
    lineHeight: 24px
  label-md:
    fontFamily: Poppins
    fontSize: 14px
    fontWeight: "600"
    lineHeight: 20px
  label-sm:
    fontFamily: Poppins
    fontSize: 12px
    fontWeight: "600"
    lineHeight: 16px
    letterSpacing: 0.02em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1.25rem
  xl: 1.75rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-desktop: 1.5rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2.5rem
  space-xs: 0.5rem
  space-sm: 0.75rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## v2 rollout (issue #92)

The first slice applies the shared theme and the approved visual composition for Welcome and Sign in. The first Welcome step and Sign in share the original Ninho illustration, prepared as a compressed local WebP. Home, Activities and the native navigation validation follow separately. The iOS 26+ native tab bar stays in place for Liquid Glass, and Android keeps the fixed bar. The stronger system high-contrast palette is retained. Existing navigation destinations and authentication rules are preserved; the existing sign-in shortcut is visible on the first public onboarding step.

The guardian Home groups the active child profile, participation today, recent activity and shortcuts in a single reading order. The visual baseline uses a rounded white header, borderless cards and two columns for shortcuts only when space and text scaling allow. The day summary keeps saved routine progress even without activity sessions; the recent-activity empty state offers the existing catalog shortcut. Counts describe participation, not performance. High-contrast mode retains card outlines. The existing Android and iOS navigation bars are not changed.

### Profile and child-profile editor

Profile selection presents the two available roles with equal visual weight and opens the existing setup directly when chosen. The professional option remains disabled with an explicit “Em breve” label. The setup begins with identity and groups avatar, approximate age and favorites in readable panels; choices show text, a check and a visible selected outline. Narrow layouts with enlarged text stack role details and keep finish and defer actions inside the scroll area. Preserve account boundaries, the saved profile and the existing destinations for each entry point.

Profile settings group family and accessibility, privacy documents, informational items and account actions in borderless panels in the standard theme. High contrast keeps visible panel outlines. “Em breve” is text, not an action; account deletion stays visually distinct and keeps the existing confirmations. Child-profile consultation pairs the avatar and identity with a separate favorites panel. Editing shows identity first, then avatar and favorites with explicit selection marks. Keep the save action reachable above the navigation bar; move it into the scroll flow in short viewports or when enlarged text reduces space. Preserve the existing setup, routes, local storage and navigation on both platforms.

### Sensory preferences

Group sound, movement, feedback, contrast and text in separate, borderless panels in the standard theme. Use a visible check and an accessible single-choice label for selection. Keep quiet colors and no animated or audio previews. Choices apply immediately and save locally; show the failure and retry next to the affected group without claiming the change was saved. In profile editing, keep the finish action reachable in regular viewports and use the scroll flow when space or text scaling requires it. Preserve the onboarding destinations and the option to defer. System contrast and motion settings remain effective.

## Brand & Style

The design system is engineered specifically for individuals on the Autism Spectrum (ASD), their caregivers, and multidisciplinary therapy teams. It prioritizes sensory calmness, spatial predictability, psychological safety, and cognitive ease.

### Target Audience & Emotional Intent

- **Emotional Palette:** Safe, grounded, unhurried, reassuring, and dignified.
- **Sensory Ergonomics:** Zero high-frequency visual noise. No jarring transitions, blinking alerts, chaotic drop shadows, or abrasive high-saturation fills. Interactions operate with clear cause-and-effect predictability.
- **Aesthetic Direction:** Soft Tactile Minimalism. The interface relies on generous white space, large touch surfaces with deliberate feedback, clear spatial boundaries, and organic rounded contours that eliminate harsh geometric tension.

## Colors

The v2 base uses pale blue surfaces and deep ink text. The strong blue is reserved for actions and focus. Contrast is tested for core text and actions; this does not certify every screen.

### Application Hierarchy

- **Canvas & Backgrounds:** The base app background uses quiet, ultra-soft cool tints (`#F8FAFC` to `#F1F5F9`). Pure white (`#FFFFFF`) is reserved strictly for interactive foreground tiles and elevated content cards to demarcate readable zones clearly.
- **Primary Blue (`#285CDA`):** Marks actions, focus and active items. The softer illustrative blue (`#5086F6`) belongs to decorative panels, not small light text.
- **Secondary Mist (`#DDE6F3` / `#243E77`):** Quiet secondary surfaces and labels. Positive or negative feedback must also use text and an icon.
- **Functional & Emotional Accents:**
  - **Positive Milestones & Rewards:** Soft Amber (`#FBBF24`) provides a warm, non-strobe celebratory cue.
  - **Gentle Caution:** Calibrated warm amber-orange (`#F97316`) for alerts requiring deliberate user attention without triggering anxiety.
  - **Compassionate Alerts:** Subdued empathetic crimson (`#EF4444`) paired with background tint `#FEE2E2`. Never use flashing or full-bleed saturated red states.
- **Typography & Structure:** Primary copy leverages deep slate (`#1E293B`) to avoid the blinding optical glare of absolute black (`#000000`). Secondary guidance and metadata leverage `#64748B`. Structural borders rely on a stable, reassuring tone (`#E2E8F0`).

## Typography

**Poppins** regular (400) and semibold (600) are bundled locally under the [SIL Open Font License](assets/fonts/poppins/OFL.txt), from [Google Fonts](https://github.com/google/fonts/tree/main/ofl/poppins). Flutter uses platform fallback for missing glyphs. The visual system preserves the user’s text scaling settings.

Na tela Entrar, o botão **Entrar com Google** tem fundo branco e o G colorido do [kit oficial do Google](https://developers.google.com/identity/branding-guidelines?hl=pt-BR). O botão mantém rótulo textual, contorno e foco do tema; o logotipo é decorativo para o leitor de tela.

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

- **Base Components:** Inputs use a rounded outline; primary and secondary buttons use pill shapes.
- **Surface Units (Standard Content Cards, Dialogs):** `rounded-lg` (1rem / 16px).
- **Dominant Containers (Primary Hero Modules, Sensory Modals, Bottom Sheets):** `rounded-xl` (1.75rem / 28px).
- **Selection Chips & Status Indicators:** Fully rounded capsule/pill contours (`9999px`) to emphasize touch-friendliness and clear segmentation.

## Components

All components are optimized for accessibility, predictable motor interactions, and low sensory load.

### Buttons & Interactive Hit Areas

- **Dimensions:** Primary and secondary actions require a strict minimum touch height of `52px` (optimal `56px`), with horizontal padding of `space-lg`.
- **Primary Action:** Solid background `#285CDA`, text `#FFFFFF`, pill radius. State overlays give visual feedback without moving the control.
- **Secondary Action:** Mist surface `#DDE6F3`, text and outline `#243E77`.
- **Tertiary/Ghost Action:** Transparent background, text `#285CDA`, 1px solid border `#CBD5E1`.
- **Icon Pairing:** Any icon inside a button must sit adjacent to an explicit, easy-to-read text label. Standalone icon buttons must have a persistent tooltip and accessibility label.

### Content Cards

- Constructed with `#FFFFFF` background, bounded by a 1 dp outline, `rounded-xl` (28px) corners, and internal padding of `space-lg` (24px).
- Complex cards must be segmented with subtle background fills (such as an internal panel using `#F8FAFC`) rather than dividing lines, keeping visual clutter to a minimum.

### Form Inputs & Selectors

- **Form fields:** Minimum height `52px`, white fill (`#FFFFFF`), a visible outline (`#667C9F` in the standard theme) and 16 dp of horizontal padding. Use this for authentication, profile and routine editors.
- **Catalog search:** Keep the approved pale-blue search pill (`#EDF3FF` in the standard theme). It is not a form field.
- **Focus State:** 2px solid `#285CDA` with an outer soft halo (`0 0 0 3px rgba(40, 92, 218, 0.2)`).
- **Validation Messages:** Never rely on color alone. Pair text in `#B91C1C` with a persistent supportive icon, accompanied by descriptive instruction on how to resolve the issue.

### Checkboxes, Radios & Switches

- **Hit Area:** The interactive tap zone spans at least `48px x 48px`, even if the visual element is `24px x 24px`.
- **Selection States:** Clear, filled glyphs (`#285CDA` active fill with high-contrast white inner indicators). Radios feature a distinct nested circular dot with high contrast.

### Tags, Chips & Filters

- Set at a `40px` height with pill radius (`9999px`). Default unselected chips feature `#F1F5F9` background with `#475569` text. Selected chips use `#DDE6F3` with `#243E77` text and a visible checkmark icon.

### Progress & Routine Trackers

- Continuous progress bars use a generous height of `12px` to `16px` with pill-shaped caps.
- Background track is `#E2E8F0`, while active progress fills with `#285CDA`. Progress bars animate smoothly without sudden jumps or pulsing strobes.

### Account consent and legal documents

The v2 consent page separates document links, the unchecked consent control and the primary action from signing out. The terms and privacy documents use a quiet editorial panel with a scrollable body, clear breaks between sections, the existing version and date, and the existing draft notice. Standard panels have no outline; the high-contrast theme retains outlines. Text scales without hiding the checkbox, links or actions. The existing account guard, consent rules, legal text and document versions remain unchanged.

### Account confirmations and pending cleanup

Account dialogs use a rounded, borderless panel in the standard theme and keep a visible outline in high contrast. A short title and description come before vertically separated actions. Logout is neutral; actions that remove local child data or the entire account use the theme's error and on-error colors and retain their distinct labels and consequences. The safe option receives initial focus. Failures pair the existing recovery text with an icon and alert semantics. After remote account deletion, pending local cleanup shows a scrollable, borderless card and only the neutral retry action; account guards, action callbacks and focus restoration are unchanged.
