# Design System: The Laundry Directory (v1.0)

## Overview
This design system is optimized for a programmatic SEO (pSEO) directory targeting B2B sponsors (distributors, technicians) and local consumers. It prioritizes **Trust & Authority** while maintaining a modern, SaaS-like aesthetic.

## 1. Design Pattern: Marketplace / Directory
- **Name:** Marketplace / Directory
- **Conversion Focus:** Map hover pins & primary search intent.
- **CTA Placement:** Hero Search Bar + Navbar "List Your Facility".
- **Color Strategy:** High-contrast search. Visual icons for categories. Trust-building Blue/Green accents.
- **Page Structure:**
  1. **Hero:** Search-focused with hyper-local context.
  2. **Categories:** Amenities (Wash/Dry, Dry Clean, Commercial).
  3. **Featured Listings:** Premium sponsor placements.
  4. **Trust/Safety:** Verified reviews & verified owner badges.
  5. **CTA:** "Claim Your Listing" for facility owners.

## 2. Visual Style: Trust & Authority
- **Keywords:** Professional, expert credentials, metric-driven, secure, industry recognition.
- **Vibe:** "The Bloomberg of Laundromats" — reliable, data-rich, but accessible.
- **Performance:** ⚡ Excellent (Optimized for Core Web Vitals).
- **Accessibility:** ✓ WCAG AAA (Targeting maximum inclusivity).

## 3. Color Palette
| Role | Hex | Tailwind Class | Usage |
|------|-----|----------------|-------|
| Primary | `#0F172A` | `bg-slate-900` | Navigation, Headings, Footers |
| Secondary | `#334155` | `bg-slate-700` | Muted text, secondary buttons |
| CTA | `#0369A1` | `bg-sky-700` | Primary buttons, active state |
| Background | `#F8FAFC` | `bg-slate-50` | Main window background |
| Text | `#020617` | `text-slate-950` | Primary body copy |

*Notes: Professional deep blues and neutral slates to convey reliability.*

## 4. Typography
- **Heading & Body:** [Plus Jakarta Sans](https://fonts.google.com/share?selection.family=Plus+Jakarta+Sans:wght@300;400;500;600;700)
- **Mood:** Friendly, modern, clean, approachable, professional.
- **CSS Import:**
```css
@import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700&display=swap');
```

## 5. Key Effects & Micro-animations
- **Badge Hover:** Subtle scale and glow for "Verified" badges.
- **Metric Pulse:** Gentle pulse for "Live Capacity" or "Open Now" indicators.
- **Listing Reveal:** Smooth fade-in and slide-up as cards enter viewport.
- **Hover States:** All interactive cards use `transition-all duration-300` with subtle shadow elevation.

## 6. Anti-Patterns (Avoid)
- ❌ **No Playful Design:** Avoid rounded, "bubble" aesthetics.
- ❌ **No Hidden Credentials:** Keep owner verification front and center.
- ❌ **No AI Gradients:** Avoid trendy purple/pink gradients; stick to brand slates and blues.
- ❌ **No Layout Shifts:** Always define fixed dimensions for ad banners and images.

## 7. Pre-Implementation Checklist
- [ ] **Icons:** Use Lucide or Heroicons (SVG only). No Emojis in UI.
- [ ] **Interaction:** Add `cursor-pointer` to all hoverable cards.
- [ ] **Contrast:** Ensure all light mode text hits 4.5:1 contrast.
- [ ] **Accessibility:** Implement focus rings for keyboard navigation.
- [ ] **Responsive:** Test 375px (Mobile) and 1440px (Desktop) as priority breakpoints.
