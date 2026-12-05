# SynTime Mobile UI Redesign — Glassmorphism & Liquid Glass Design Brief

**Project:** SynTime (Smart Employee Attendance App)  
**Target Aesthetic:** *"Rame tapi clean dan rapi"* — Modern Liquid Glass / Frosted Glassmorphism over a soft emerald-teal mesh canvas, strictly preserving SynTime's **emerald green brand identity** (`#10B981` → `#065F46`).  
**Scope:** UI layer only (zero changes to business logic, API contracts, repositories, state management, or routing).

---

## 1. Researched 2025–2026 Mobile Glassmorphism & Liquid Glass References (12 References)

> Note: Per research rules, where external portals apply anti-bot/login gates or colors differ from green, only structural patterns, glass optical parameters, layout hierarchy, and icon treatments are extracted and adapted to SynTime's green brand palette.

| # | Source & Reference Pattern | Glass Style (Blur, Opacity, Border, Shadow) | Backdrop Behind Glass | Card Layout | Icon Style | Typography | Adaptation to SynTime Emerald Brand |
|---|---|---|---|---|---|---|---|
| 1 | **Apple HIG — Liquid Glass (iOS 26 Floating Tab Bar & Toolbars)** | Blur `22–26px`; light frosted fill `78–84%` white; specular 1px top-left rim (`90%` white); ambient shadow `10–12%` opacity; no glass-on-glass stacking; Reduce Transparency high-contrast awareness | Dynamic pastel/translucent mesh content scrolling underneath floating bars | Floating pill dock (`extendBody: true`) separated from scrolling body content with generous clearance | Crisp vector icons with clear active vs inactive contrast and tactile pill indicator | Clean geometric sans-serif with tight display tracking & tabular digits | Floating `AppBottomNav` frosted pill dock over emerald-teal mesh (`#E8F8F1 -> #E6F5F3`), emerald gradient center `Fingerprint` action orb (`#10B981 -> #065F46`) consistent on all tabs |
| 2 | **Material Design 3 Expressive (2025–2026)** | Contextual translucent glass strictly for floating nav & hero containers; crisp tonal solid cards for dense forms/lists (`20–26dp` rounded corners); WCAG 2.2 AA contrast (`>= 4.5:1` text) | Soft tinted tonal canvas (`#F4FBF8`) | Expressive modular cards with generous breathing room (`16–20px` padding), clear section headers | Unified rounded duotone vector icons inside soft tonal containers (`IconChip`) | Expressive hierarchy (`Display 38–42`, `Title 18–22`, `Body 14`, `Caption 11–12`) with `FontFeature.tabularFigures()` | Dense lists (Attendance Log, Payslip Breakdown, Request Form, Settings menus) stay crisp solid `#FFFFFF` `AppCard`s while nav/hero/login frames use frosted `GlassCard` |
| 3 | **Dribbble — Frosted Glass Mobile Analytics Bento Dashboard (2025)** | Blur `20px`; diagonal linear gradient fill (`white 80% -> 62%` on light canvas); 1.2px diagonal specular rim stroke | Soft gradient mesh with subtle radial glow blobs (`8–12%` opacity) | Bento KPI tiles (2x2 or 4-column compact tiles) + primary summary card + custom progress ring | Semantic duotone icons inside colored pill/squircle badges | Heavy tabular KPI numerals paired with muted 11px captions | Home Monthly Overview combines animated radial on-time progress arc + 4 semantic `StatTile`s (Present=Green, Late=Amber, Leave=Blue, Absent=Red) |
| 4 | **Behance — Liquid Glass Fintech Wallet & Balance Hero (2025–2026)** | Blur `16–20px` inner glass over rich brand gradient (`white 18% -> 10%`), 1px `white 28%` border, deep brand glow shadow (`0 12px 30px @ 28%`) | Rich deep brand linear gradient hero container with subtle circular ambient highlights | Rounded hero header featuring large tabular figure, live status pill, and quick-action pill row directly below | Monochrome crisp white icons inside hero + vivid duotone category icons in action tiles | Tightly tracked hero numbers (`30–40sp`, W800) with crisp hierarchy | Home curved hero, Payslip hero, Profile header, Security banner, and Today Shift hero keep `#10B981 -> #065F46` emerald gradient with translucent `emeraldHero` inner glass chips |
| 5 | **Mobbin — Revolut / Monzo / Apple Wallet Floating Translucent Nav & Summary Cards** | Blur `24px`, milky translucent capsule (`82%` white), soft green-tinted shadow (`blur 28`, `Y: 10`) | Soft cool light gradient with subtle color washes | Clean grouped list rows with dividers indented cleanly to align with text rather than icons | Minimalist semantic icons per category inside 36–40px rounded containers | `Plus Jakarta Sans` / geometric neo-grotesque for clear legibility at small mobile sizes | Profile Settings, Personal Information, Notification Settings, and Payslip History align list dividers and wrap every leading icon in semantic `IconChip`s |
| 6 | **Figma Community — Liquid Glass iOS UI Kit (Diagonal Light-Source Fill & Specular Stroke)** | Blur `22px`, diagonal top-left (`0.82`) to bottom-right (`0.64`) white gradient + 1.2px white specular border gradient (`0.95 -> 0.45`) | Multi-stop pastel mesh (`#E7F8F0 -> #F4FBF8 -> #E5F4F1`) | Elevated frosted login/auth card anchored cleanly above legal footer without overlap | Label icons + input prefix icons for instant scannability | Bold 26sp welcome title + clear 13–14sp input values | Login card & Auth Recovery cards (`Forgot Password`, `OTP`, `Create New Password`) render inside frosted `GlassCard` over emerald-teal mesh, with inline validation/error banner inside card so bottom Terms/Privacy is never covered |
| 7 | **Dribbble — Modern HR & Attendance Mobile Bento UI (2025–2026)** | Blur `18–22px` hero status card floating cleanly below header info (never overlapping via negative `Positioned` offsets) | Soft mint/emerald curved top backdrop fading into pale mesh | Sequential hero layout: Greeting + Bell → Live Clock & Location → Shift & In/Out/Total Glass Card → Primary CTA → Quick Actions | Distinct semantic colors per HR category (Green=Attendance, Blue=Leave/Request, Amber=Late/Pending, Purple=Overtime/Payslip) | Clear greeting without punctuation artifacts; compact pill tags | Eliminated `Positioned(bottom: -116)` overlap on Home; replaced duplicate `Clock` quick action with `Schedule` while keeping `Clock In Now` primary CTA inside the hero card |
| 8 | **UI8 / Dribbble — Biometric Pulse Clock-In & Geofence Attendance App** | Frosted outer stage (`blur 20px`) holding concentric glowing emerald halo around central circular Clock button | Light frosted surface framing the circular biometric CTA + interactive OpenStreetMap geofence map | 2-step Readiness Checklist (`1. Location` + `2. Selfie`) directly under circular CTA + segmented `GPS Location | Selfie Photo` switcher | `Fingerprint` biometric center CTA icon + radar/location + camera viewfinder icons | Large `32–36sp` tabular live clock + single concise distance format (`34 m`, `1.5 km`, `157 km`) | Consolidated duplicate "outside radius" alerts into ONE clear status location indicator + smart `m`/`km` distance formatter |
| 9 | **Behance — Spatial UI Glass Card System (Layered Ambient Shadows)** | Dual shadow system: broad ambient brand shadow (`#064E3B @ 8%`, blur `28`, `Y: 10`) + tight contact border (`1.2px` crisp rim) | Soft radial orb light blooms behind primary cards | Max 2 nested surface levels (`Mesh -> Glass/Solid Card -> Soft Inner Tile`) so cards never feel heavy or nested 4-deep | Rounded 12–14px `IconChip` (`36–42px`) with uniform stroke weight | `W700–W800` labels with subtle muted captions (`#5E6B65`) | Standardized `AppShadows.glass` & `AppShadows.card` across every feature module, eliminating ad-hoc shadow styling |
| 10 | **Pinterest / Dribbble — Time Tracking Frosted Bento Grid & Duotone Iconography** | Translucent filter/month selector bar (`blur 20px`) above solid high-contrast activity timeline cards | Subtle teal-emerald mesh | Date-badge square (`52x58`) paired with `In` / `Out` / `Total` micro-metrics + right-aligned `StatusChip` | **Strict single icon pack**: **Phosphor Duotone** (`phosphoricons_flutter`) across every screen, removing ambiguous symbols (replaced beach umbrella on Leave with calendar leave icon) | Pluralization-aware labels (`1 record` vs `2 records`) and numeric zero fallbacks (`0` instead of `-`) | Attendance Log, Request Form/History, and Schedule Detail use 100% `PhosphorIconsDuotone` icons with proper calendar icon for Leave and purple (`#7C3AED`) for Overtime/Payslip |
| 11 | **Awwwards — Mesh-Gradient Mobile Hero & Tactile Spring Motion** | Soft translucent surface refraction paired with tactile `0.975` press scale (`120ms` ease-out) and subtle `180ms` tab crossfade | Multi-point radial emerald/teal gradient mesh canvas | Full-bleed background extending behind floating nav with `136px+` scroll clearance | Animated status/loading indicators paired with crisp icon badges | Expressive bold display typography paired with airy line height (`1.45–1.6`) | `PrimaryButton` includes subtle `AnimatedScale` press feedback; `MainShellPage` uses smooth fade transition on tab switch while keeping `IndexedStack` state alive |
| 12 | **Figma Community — Fractal / Frosted UI Components (Frame vs. Content Rule)** | **Frame vs. Content Separation**: use real `BackdropFilter` glass ONLY for Hero frames, Auth card, Bottom Nav, and Month/Filter bars; keep dense multi-row lists, forms, and dialogs opaque white (`#FFFFFF`) | Consistent `#F4FBF8` emerald-tinted mesh base | Clear visual rhythm alternating one hero/glass focal point with structured white content cards | Consistent category `IconChip` palette (Green, Blue, Amber, Purple, Red, Neutral) | Forced `ThemeMode.light` lock so translucent glass fills never break against dark-mode OS overrides | Enforced globally via `themeMode: ThemeMode.light` in `SynTimeApp` and shared `AppDesignSystem` + `app_design_widgets.dart` |

---

## 2. Concrete SynTime Visual & Glassmorphism Tokens

### A. Brand & Semantic Palette
- **Primary Emerald Gradient:** `#10B981` (`primaryBright`) → `#059669` (`primary`) → `#065F46` (`primaryDark`)
- **Primary Soft Tint:** `#E6F7F0` (`primaryLight`)
- **Canvas Mesh Stops:** `#E7F8F0` (top) → `#F4FBF8` (mid) → `#E5F4F1` (bottom) with soft radial glow orbs (`#10B981 @ 11%`, `#14B8A6 @ 9%`, `#34D399 @ 7%`)
- **Text Hierarchy (WCAG AA+ contrast):**
  - `textDark`: `#0F1F1A` (primary headings & values)
  - `textSoft`: `#52645D` (subtitles & metadata)
  - `textMuted`: `#83958E` (hints & subtle captions)
- **Secondary Semantic Accents (ONLY for icons, `IconChip`, and `StatusChip` — never large backgrounds):**
  - **Green / Emerald:** Present, Approved, Published, Active Clock/Shift (`#065F46` / `#E6F7F0`)
  - **Amber / Yellow:** Late, Pending, Important (`#D97706` / `#FEF3C7`)
  - **Blue:** Leave, Permission, Request actions (`#2563EB` / `#DBEAFE`)
  - **Purple:** Overtime, Payslip, Payroll (`#7C3AED` / `#EDE9FE`)
  - **Red:** Absent, Rejected, Urgent, Error, Logout (`#DC2626` / `#FEE2E2`)
  - **Neutral Slate:** Off Day, Holiday, Completed/Archived (`#64748B` / `#F1F5F9`)

### B. Concrete Glassmorphism Values
1. **`GlassCardVariant.light`** (Login Auth card, Home Shift hero card, Clock action stage, Month selector pill):
   - Blur: `ImageFilter.blur(sigmaX: 22, sigmaY: 22)`
   - Fill: `LinearGradient` top-left `Colors.white.withValues(alpha: 0.82)` → bottom-right `Colors.white.withValues(alpha: 0.66)`
   - Specular Border: `1.2px` `Colors.white.withValues(alpha: 0.88)`
   - Shadow: `Color(0xFF064E3B).withValues(alpha: 0.08)`, `blurRadius: 28`, `offset: (0, 10)`
2. **`GlassCardVariant.emeraldHero`** (Status pills & timeline strips inside `#10B981 -> #065F46` gradient headers):
   - Blur: `ImageFilter.blur(sigmaX: 16, sigmaY: 16)`
   - Fill: `LinearGradient` top-left `Colors.white.withValues(alpha: 0.22)` → bottom-right `Colors.white.withValues(alpha: 0.12)`
   - Specular Border: `1.0px` `Colors.white.withValues(alpha: 0.30)`
3. **`GlassCardVariant.navPill`** (`AppBottomNav` floating dock):
   - Blur: `ImageFilter.blur(sigmaX: 24, sigmaY: 24)`
   - Fill: `Colors.white.withValues(alpha: 0.84)`
   - Specular Border: `1.2px` `Colors.white.withValues(alpha: 0.92)`
   - Shadow: `Color(0xFF064E3B).withValues(alpha: 0.12)`, `blurRadius: 30`, `offset: (0, 12)`
4. **`AppCard`** (Solid cards for lists, forms, breakdowns, settings):
   - Fill: `#FFFFFF`
   - Border: `1.0px` `#DCEAE3`
   - Shadow: `Color(0xFF064E3B).withValues(alpha: 0.05)`, `blurRadius: 20`, `offset: (0, 8)`

### C. Typography & Iconography
- **Font Family:** `Plus Jakarta Sans` (`google_fonts`) across all text themes (`display`, `titleLarge`, `titleMedium`, `body`, `caption`), with `FontFeature.tabularFigures()` on live clocks, dates, metrics, and payslip amounts.
- **Single Icon Library:** **Phosphor Duotone** (`phosphoricons_flutter` — `PhosphorIcon(PhosphorIconsDuotone.*)`) exclusively across 100% of screens, wrapped inside `IconChip` containers for uniform visual weight and scannability.
- **Ambiguity & Bug Fixes Included:**
  - Light theme locked (`ThemeMode.light`).
  - Double comma `"Good Morning,,"` stripped before concatenation.
  - Home overlap eliminated via clean vertical flex layout (no negative `Positioned`).
  - Duplicate `Clock` quick action on Home replaced with `Schedule`.
  - Distance cleanly formatted (`34 m`, `1.5 km`, `157 km`) and duplicate "outside radius" warnings consolidated into 1 indicator.
  - Singular/plural record count (`1 record` vs `2 records`).
  - Leave Left falls back cleanly to `0` instead of `-`.
  - Profile ID badge explicitly labeled (`ID • ...`), Announcement badge (`1 notice` vs bare `1`), bottom nav center Clock icon consistent across all screens, and Login error rendered as an inline banner inside the form card instead of covering `Terms & Privacy Policy`.
