# VaultNBinder Screenshots Guide

Screenshots to capture for DevPost submission and promotional materials.

---

## Required Screenshots (8 minimum)

### 1. Vault Unlock Screen
**File:** `screenshots/01_vault_unlock.png`
**What to show:** The passcode entry screen with the VaultNBinder branding
**Why:** First impression - shows security-first approach
**Tips:**
- Clean state, no error messages
- Show the warm "Heritage Archive" color scheme

### 2. Canvas View - Overview
**File:** `screenshots/02_canvas_overview.png`
**What to show:** 5-8 cards scattered on the canvas, zoomed out slightly
**Why:** Demonstrates the freeform capture concept
**Tips:**
- Include variety: text cards, a checklist, maybe a photo card
- Show cards at different positions (not aligned in a grid)
- Demonstrate the "creative mess" that Canvas enables

### 3. Quick Capture Sheet
**File:** `screenshots/03_quick_capture.png`
**What to show:** The bottom sheet that appears when tapping +
**Why:** Shows how easy it is to capture anything
**Tips:**
- Show all capture options visible
- Partially visible canvas behind (context)

### 4. Binder View - Categories
**File:** `screenshots/04_binder_categories.png`
**What to show:** Binder screen with category chips and record list
**Why:** Demonstrates structured organization
**Tips:**
- Show multiple categories with counts
- Have 3-5 records visible in the list
- Show the semantic colors for different record types

### 5. Record Detail View
**File:** `screenshots/05_record_detail.png`
**What to show:** A specific record (e.g., Insurance Policy) with its fields
**Why:** Shows type-specific smart fields
**Tips:**
- Choose a record type with rich data (Coverage or Asset)
- Show linked cards if any
- Demonstrate the detail and organization possible

### 6. Life Log - Calendar View
**File:** `screenshots/06_life_log.png`
**What to show:** Life Log with calendar and entry list
**Why:** Shows the timeline/diary feature
**Tips:**
- Pick a month with several entries
- Show mood indicators on entries
- Calendar should have dots on days with entries

### 7. AI Assistant Chat
**File:** `screenshots/07_ai_assistant.png`
**What to show:** AI chat with a question and response
**Why:** Demonstrates private AI capability
**Tips:**
- Ask something relevant: "What insurance policies do I have?"
- Show the AI giving a helpful, context-aware response
- Make sure "On-device" or local indicator is visible if present

### 8. Settings / Security
**File:** `screenshots/08_settings.png`
**What to show:** Settings screen with security options
**Why:** Reinforces security-first messaging
**Tips:**
- Show auto-lock, biometrics options
- Theme switcher visible
- Clean, organized settings UI

---

## Optional Screenshots (Nice to Have)

### 9. Card Editor
**File:** `screenshots/09_card_editor.png`
**What to show:** Editing a card with type selector visible
**Why:** Shows card versatility

### 10. Link Cards to Records
**File:** `screenshots/10_link_cards.png`
**What to show:** Multi-select UI for linking cards to a record
**Why:** Shows the connection between Canvas and Binder

### 11. AI Tag Suggestions
**File:** `screenshots/11_ai_tags.png`
**What to show:** AI suggesting tags for a card
**Why:** Shows practical AI utility

### 12. Export / Just-in-Case Pack
**File:** `screenshots/12_export.png`
**What to show:** Export options screen
**Why:** Shows emergency preparedness feature

### 13. Onboarding
**File:** `screenshots/13_onboarding.png`
**What to show:** One of the onboarding pages
**Why:** Shows polish and first-run experience

---

## Architecture Diagram

Create a simple visual showing:

```
┌─────────────────────────────────────────────────────────────┐
│                     VaultNBinder Architecture                │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   ┌─────────────┐     Encrypted      ┌─────────────────┐   │
│   │   Flutter   │────────────────────│   Serverpod     │   │
│   │     App     │      Blobs         │     Cloud       │   │
│   └─────────────┘                    └─────────────────┘   │
│         │                                    │              │
│         │ VRK                               │              │
│         ▼                            Zero-Knowledge        │
│   ┌─────────────┐                    (Can't decrypt)       │
│   │  SQLCipher  │                                          │
│   │  (Local DB) │                                          │
│   └─────────────┘                                          │
│         │                                                   │
│         ▼                                                   │
│   ┌─────────────┐                                          │
│   │   Gemma AI  │  100% On-Device                          │
│   │   (Local)   │                                          │
│   └─────────────┘                                          │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

**File:** `screenshots/architecture.png`
- Create in Figma, Excalidraw, or similar
- Use Heritage Archive colors (cream background, brass accents)
- Keep it simple and readable

---

## Screenshot Capture Tips

### Device Setup
- **Preferred:** iPhone 15 Pro Simulator (clean, modern bezels)
- **Alternative:** Real device with demo data
- **Resolution:** Native resolution, don't scale down

### Demo Data Prep
Before capturing, populate the app with realistic but fake data:

**Cards (for Canvas):**
- "Call dentist about appointment"
- "Ideas for weekend trip"
- "Grocery list" (checklist type)
- "Recipe screenshot" (photo type)
- "Meeting notes from Tuesday"

**Records (for Binder):**
- Asset: "Vanguard Investment Account"
- Coverage: "Blue Cross Health Insurance"
- Contact: "Dr. Sarah Chen - Family Doctor"
- Credential: "Home WiFi Network"
- Medical: "Annual Checkup 2025"

**Life Log Entries:**
- "Started the new project" (milestone)
- "Great coffee at the new cafe" (memory, happy mood)
- "Reflection on the week" (diary)

### Color/Theme
- Use **Light Mode** for screenshots (better visibility)
- Heritage Archive cream background photographs well
- Ensure brass accents are visible

### Clean State
- Clear any error banners
- Close keyboard if not relevant
- Remove debug indicators
- Full battery, clean status bar

---

## File Organization

Create this folder structure:

```
vaultnbinder/
├── screenshots/
│   ├── 01_vault_unlock.png
│   ├── 02_canvas_overview.png
│   ├── 03_quick_capture.png
│   ├── 04_binder_categories.png
│   ├── 05_record_detail.png
│   ├── 06_life_log.png
│   ├── 07_ai_assistant.png
│   ├── 08_settings.png
│   ├── architecture.png
│   └── thumbnail.png (1280x720 for DevPost)
```

---

## DevPost Thumbnail

Create a **1280x720** hero image:
- App icon prominently featured
- "VaultNBinder" text
- Tagline: "Your Encrypted Life Butler"
- Heritage Archive color scheme
- Maybe show phone mockup with canvas view

---

## Checklist

- [ ] Capture 8 required screenshots
- [ ] Create architecture diagram
- [ ] Create DevPost thumbnail (1280x720)
- [ ] Add screenshots folder to repo
- [ ] Upload to DevPost gallery
- [ ] Set thumbnail as cover image
