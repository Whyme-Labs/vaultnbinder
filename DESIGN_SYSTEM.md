# VaultNBinder Design System
## "Heritage Archive" — Award-Winning Design Direction

---

## Design Philosophy

**VaultNBinder is not a cold corporate vault. It's your personal archive — a treasured collection of life's records, memories, and important moments.**

The design draws inspiration from:
- **Archival libraries** — warm wood, brass fixtures, aged paper
- **Premium stationery** — tactile quality, crafted details
- **Japanese minimalism** — purposeful negative space, harmony
- **Mid-century modern** — timeless, not trendy

### Core Principles
1. **Warm Security** — Feel protected without feeling clinical
2. **Tactile Digital** — Textures and depth that invite interaction
3. **Quiet Confidence** — Premium without being pretentious
4. **Living Archive** — Grows with you, tells your story

---

## Color Palette

### Primary Palette — "Archive Warm"

| Name | Hex | Usage |
|------|-----|-------|
| **Vault Black** | `#1A1814` | Primary text, headers, key UI |
| **Archive Cream** | `#FAF7F2` | Primary background (light) |
| **Parchment** | `#F5F0E8` | Card backgrounds, elevated surfaces |
| **Aged Paper** | `#EDE6D9` | Secondary backgrounds, dividers |

### Accent Palette — "Brass & Ink"

| Name | Hex | Usage |
|------|-----|-------|
| **Brass** | `#C9A227` | Primary accent, CTAs, key actions |
| **Tarnished Brass** | `#9E7B1B` | Hover/pressed states |
| **Ink Blue** | `#2C3E50` | Links, secondary accent |
| **Archive Red** | `#8B3A3A` | Destructive actions, alerts |

### Semantic Colors — Record Types

| Record Type | Primary | Background |
|-------------|---------|------------|
| **Asset** | `#4A7C59` | `#E8F0EA` | Moss green — growth, wealth |
| **Liability** | `#8B4D57` | `#F2E8EA` | Muted burgundy — attention without alarm |
| **Coverage** | `#4A6B8A` | `#E8EDF2` | Slate blue — protection |
| **Contact** | `#7A6B5A` | `#F0EDE8` | Warm taupe — human connection |
| **Medical** | `#6B5A7A` | `#EDE8F0` | Dusty lavender — care |
| **Credential** | `#8A6B4A` | `#F2EDE8` | Amber — value, access |
| **Document** | `#5A6B6B` | `#E8EDED` | Sage — neutral storage |

### Life Log Mood Colors

| Mood | Color | Feeling |
|------|-------|---------|
| **Joyful** | `#D4A84B` | Warm gold |
| **Peaceful** | `#7A9E7A` | Soft sage |
| **Reflective** | `#8A7A6B` | Warm grey |
| **Energetic** | `#C97B5A` | Terracotta |
| **Grateful** | `#B8A07A` | Champagne |
| **Anxious** | `#8A8A9E` | Cool grey |
| **Sad** | `#6B7A8A` | Slate |

### Dark Mode Palette

| Name | Hex | Usage |
|------|-----|-------|
| **Deep Archive** | `#0F0D0A` | Primary background |
| **Night Parchment** | `#1A1814` | Card backgrounds |
| **Worn Leather** | `#2A2520` | Elevated surfaces |
| **Aged Brass** | `#D4B84B` | Primary accent (brighter for contrast) |
| **Cream Text** | `#F5F0E8` | Primary text |
| **Faded Text** | `#9A938A` | Secondary text |

---

## Typography

### Font Stack

**Headlines & Titles:**
```
font-family: 'Source Serif 4', 'Libre Baskerville', Georgia, serif;
```
- Weight: 600 (semibold) for headlines
- Elegant, editorial feel without being stuffy
- *Alternative: 'Fraunces' for more personality*

**Body & UI:**
```
font-family: 'DM Sans', 'Manrope', system-ui, sans-serif;
```
- Weight: 400 (regular), 500 (medium), 600 (semibold)
- Geometric but warm, excellent legibility
- Distinctive enough to avoid "generic app" feel

**Monospace (credentials, codes):**
```
font-family: 'JetBrains Mono', 'Fira Code', monospace;
```

### Type Scale

| Style | Size | Weight | Line Height | Letter Spacing |
|-------|------|--------|-------------|----------------|
| Display | 32px | 600 | 1.2 | -0.02em |
| Headline | 24px | 600 | 1.3 | -0.01em |
| Title Large | 20px | 600 | 1.3 | -0.01em |
| Title Medium | 18px | 500 | 1.4 | 0 |
| Body Large | 16px | 400 | 1.5 | 0.01em |
| Body Medium | 14px | 400 | 1.5 | 0.01em |
| Label | 12px | 500 | 1.4 | 0.02em |
| Caption | 11px | 400 | 1.3 | 0.03em |

### Typography Rules

1. **Headlines use serif, body uses sans-serif** — creates visual rhythm
2. **Never pure black text** — use Vault Black (#1A1814) for warmth
3. **Generous line height** — 1.5 for body text, readability first
4. **Tight letter-spacing on headlines** — creates premium feel
5. **Looser letter-spacing on small text** — improves legibility

---

## Spacing & Layout

### Spacing Scale (8pt grid with intentional variations)

```
4px   — hairline (dividers, micro gaps)
8px   — compact (icon padding, tight groups)
12px  — tight (related content)
16px  — base (standard padding)
24px  — comfortable (section gaps)
32px  — spacious (major sections)
48px  — dramatic (hero spacing)
64px  — statement (screen-level breathing room)
```

### Layout Principles

1. **Generous margins** — 20px minimum screen edge padding
2. **Asymmetric whitespace** — more space above headers than below
3. **Content-first hierarchy** — less chrome, more content
4. **Breathing room** — when in doubt, add more space

---

## Components

### Cards — "Archive Cards"

**Philosophy:** Cards should feel like physical index cards or journal pages.

```
Light Mode Card:
- Background: #FAF7F2 (Archive Cream)
- Border: 1px solid #E5DED1 (subtle warm border)
- Border Radius: 8px (softer than typical 12px)
- Shadow: 0 2px 8px rgba(26, 24, 20, 0.06)
- Hover Shadow: 0 4px 16px rgba(26, 24, 20, 0.10)

Dark Mode Card:
- Background: #1A1814 (Night Parchment)
- Border: 1px solid #2A2520
- Shadow: 0 2px 8px rgba(0, 0, 0, 0.20)
```

**Card Anatomy:**
```
┌─────────────────────────────────┐
│ [Type Badge]          [Actions] │  ← 12px top padding
│                                 │
│ Title Text                      │  ← Serif, 18px, semibold
│ Subtitle or metadata            │  ← Sans, 14px, muted
│                                 │
│ Body content preview...         │  ← Sans, 14px, 2-3 lines max
│                                 │
│ #tag1  #tag2  #tag3             │  ← 12px, brass accent
└─────────────────────────────────┘
    ↑ 16px horizontal padding
```

### Buttons

**Primary Button — "Brass Action"**
```
Background: linear-gradient(180deg, #C9A227 0%, #B8921F 100%)
Text: #1A1814 (dark on brass)
Border Radius: 6px
Padding: 14px 24px
Font: DM Sans, 500, 14px
Shadow: 0 2px 4px rgba(201, 162, 39, 0.3)

Hover: Slight lift + stronger shadow
Active: Darker gradient, inset shadow feel
```

**Secondary Button — "Archive Outline"**
```
Background: transparent
Border: 1.5px solid #C9A227
Text: #C9A227
Border Radius: 6px

Hover: Background #C9A227 at 10% opacity
```

**Text Button — "Quiet Action"**
```
No background or border
Text: #2C3E50 (Ink Blue)
Underline on hover (optional)
```

### Navigation

**Bottom Navigation — "Archive Tabs"**

```
┌────────────────────────────────────────┐
│                                        │
│   ◇        ◇        ⊕        ◇        ◇│
│ Canvas  Binder   [FAB]  Life   Filing │
│                         Log    Tray    │
└────────────────────────────────────────┘

Background: #FAF7F2 with subtle top border
Active Icon: Filled, Brass colored
Inactive Icon: Outlined, Vault Black at 60%
Labels: 11px, Letter-spaced, ALL CAPS optional
```

**Floating Action Button — "Archive Seal"**
```
Background: #1A1814 (Vault Black)
Icon: #C9A227 (Brass)
Size: 56px
Border Radius: 16px (squircle, not circle)
Shadow: 0 4px 12px rgba(26, 24, 20, 0.25)

Pressed: Scale down to 0.95, brass glow
```

### Input Fields

**Text Field — "Parchment Input"**
```
Background: #F5F0E8 (Parchment)
Border: none (borderless until focus)
Border Radius: 8px
Padding: 16px
Font: DM Sans, 16px

Focus State:
- Border: 2px solid #C9A227
- Background: #FAF7F2 (slightly lighter)
- Subtle brass glow: 0 0 0 3px rgba(201, 162, 39, 0.15)

Error State:
- Border: 2px solid #8B3A3A
- Icon: Archive Red
```

### Empty States

**Philosophy:** Empty states should feel like the start of something meaningful, not a void.

```
┌─────────────────────────────────┐
│                                 │
│        📖                       │  ← Custom illustration, not icon
│   (Open book illustration)      │
│                                 │
│   "Your story begins here"      │  ← Serif, 20px, centered
│                                 │
│   Add your first entry to       │  ← Sans, 14px, muted
│   start building your archive   │
│                                 │
│      [ + New Entry ]            │  ← Primary button
│                                 │
└─────────────────────────────────┘
```

### Type Badges

**Record Type Badge:**
```
Background: Type color at 15% opacity
Border: 1px solid type color at 30% opacity
Border Radius: 4px
Padding: 4px 8px
Icon: 14px, type color
Text: 11px, type color, medium weight, uppercase
```

### Lists & Dividers

**List Dividers:**
```
Height: 1px
Color: #E5DED1 (light) / #2A2520 (dark)
Margin: 0 20px (inset from edges)
```

**Section Dividers:**
```
Height: 8px
Background: #F5F0E8 (light) / #0F0D0A (dark)
Full width, creates visual "chapters"
```

---

## Iconography

### Style Guidelines

1. **Line weight:** 1.5px stroke (thinner than typical)
2. **Corner radius:** 2px on corners (softer feel)
3. **Style:** Outlined by default, filled for active states
4. **Size grid:** 20px, 24px, 28px, 32px

### Custom Icon Recommendations

Instead of generic Material icons, consider:
- **Phosphor Icons** — Flexible, warm, extensive
- **Tabler Icons** — Clean, consistent stroke
- **Custom illustrated icons** for key concepts (vault, binder, life log)

### Navigation Icons

| View | Inactive | Active |
|------|----------|--------|
| Canvas | Grid outline | Grid filled |
| Binder | Book outline | Book filled |
| Life Log | Timeline outline | Timeline filled |
| Filing Tray | Inbox outline | Inbox filled |

---

## Motion & Animation

### Timing Functions

```dart
// Smooth, natural easing
const easeOutExpo = Curves.easeOutExpo;      // Primary exits
const easeInOutCubic = Curves.easeInOutCubic;  // Transitions
const easeOutBack = Curves.easeOutBack;      // Playful bounces (sparingly)
```

### Duration Scale

```
Instant: 100ms  — Micro-interactions (button press)
Quick: 200ms    — Standard transitions
Normal: 300ms   — Page transitions, modals
Slow: 400ms     — Complex animations
Dramatic: 600ms — Hero animations (sparingly)
```

### Key Animations

**Card Hover/Select:**
```dart
// Subtle lift with shadow increase
transform: translateY(-2px)
shadow: 0 4px 16px rgba(26, 24, 20, 0.10)
duration: 200ms
curve: easeOutExpo
```

**FAB Press:**
```dart
// Scale + glow
transform: scale(0.95)
boxShadow: 0 0 0 4px rgba(201, 162, 39, 0.2)
duration: 100ms
```

**Page Transitions:**
```dart
// Fade + subtle slide
opacity: 0 → 1
transform: translateY(8px) → translateY(0)
duration: 300ms
curve: easeOutExpo
```

**Bottom Sheet:**
```dart
// Slide up from bottom
transform: translateY(100%) → translateY(0)
duration: 300ms
curve: easeOutExpo
// Backdrop: opacity 0 → 0.4
```

---

## Textures & Details (Premium Touches)

### Subtle Noise Texture

Add a very subtle paper texture to backgrounds:
```
Background image: noise.png at 3-5% opacity
Blend mode: multiply (light) / screen (dark)
```

### Card Paper Edge

Optional: subtle "paper edge" effect on cards:
```
box-shadow:
  0 2px 8px rgba(26, 24, 20, 0.06),
  inset 0 1px 0 rgba(255, 255, 255, 0.5);  /* top highlight */
```

### Brass Shimmer (CTAs)

Subtle gradient movement on primary buttons:
```dart
// Shimmer animation on hover
ShaderMask with moving gradient
Very subtle, only on hover state
```

---

## Screen-Specific Designs

### Vault Unlock Screen

```
┌─────────────────────────────────┐
│                                 │
│                                 │
│          ┌─────────┐            │
│          │  🔒     │            │  ← Brass lock icon on dark seal
│          │         │            │
│          └─────────┘            │
│                                 │
│      VaultNBinder               │  ← Serif, Display size
│                                 │
│   "Your secure archive awaits"  │  ← Sans, muted
│                                 │
│   ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐     │  ← Passcode dots
│   └─┘ └─┘ └─┘ └─┘ └─┘ └─┘     │
│                                 │
│        [ Use Biometrics ]       │  ← Text button
│                                 │
└─────────────────────────────────┘

Background: Deep gradient from #1A1814 to #0F0D0A
Brass accents on lock and active dots
```

### Canvas Screen

```
Background: Subtle dot grid pattern (#E5DED1 dots on #FAF7F2)
Cards: Archive Cards with drag handles
Selection: Brass border glow
Zoom controls: Brass-accented, top-right cluster
```

### Binder Screen

```
Category chips: Pill-shaped, type-colored borders
Cards: Larger, with visible type badge
Section headers: Serif, with "chapter" dividers
```

### Life Log Screen

```
Timeline: Vertical line (#E5DED1) on left
Entry cards: Date badge in brass
Calendar: Minimal, brass accent on selected day
Mood indicators: Subtle colored dots
```

---

## Implementation Checklist

### Phase 1: Foundation
- [ ] Add Google Fonts package (Source Serif 4, DM Sans)
- [ ] Create new color constants file
- [ ] Update app_theme.dart with new palette
- [ ] Create spacing constants

### Phase 2: Core Components
- [ ] Redesign Card component
- [ ] Redesign Button variants
- [ ] Redesign TextField
- [ ] Update Bottom Navigation
- [ ] Redesign FAB

### Phase 3: Screens
- [ ] Vault Unlock screen redesign
- [ ] Canvas screen with dot grid
- [ ] Binder screen with new cards
- [ ] Life Log with timeline
- [ ] Filing Tray refinement

### Phase 4: Polish
- [ ] Add subtle animations
- [ ] Implement empty state illustrations
- [ ] Add paper texture (optional)
- [ ] Fine-tune dark mode
- [ ] Accessibility audit

---

## Design Rationale

### Why "Heritage Archive"?

1. **Differentiation:** No other vault/notes app uses warm, archival aesthetics
2. **Emotional resonance:** Personal data feels more valuable in this treatment
3. **Timelessness:** Avoids trends (glassmorphism, neumorphism, gradients)
4. **Trust:** Warm ≠ weak; libraries and vaults have always looked this way
5. **Storytelling:** The "binder" metaphor comes alive visually

### Why Not...

- **Dark/techy:** Too cold for personal life data
- **Playful/colorful:** Undermines security perception
- **Minimalist white:** Every AI app looks like this
- **Purple/blue:** Every fintech/security app looks like this

---

## Inspiration References

- **Bear App** — Warm, editorial typography
- **Things 3** — Quiet confidence, generous spacing
- **Craft** — Premium feel without excess
- **Paper by WeTransfer** — Tactile digital experience
- **Field Notes** — Physical product inspiration
- **Apple Journal** — Warm, personal, modern

---

*This design system transforms VaultNBinder from a generic vault app into a distinctive, premium personal archive that users will be proud to use.*
