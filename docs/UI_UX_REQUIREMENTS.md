# UI/UX Requirements: The Laundry Directory (v1.0)

# Filename: UI_UX_REQUIREMENTS.md
# Project: The Laundry Directory
# Vision: B2B/B2C Programmatic SEO Hub

---

## 1. Vision & Core Value Proposition
The Laundry Directory is a high-authority B2B and hyper-local B2C directory. The UI/UX must bridge the gap between a **utility-first search engine** for laundromat users and a **premium marketing platform** for B2B sponsors.

### Key UX Pillars:
- **Speed to Solution:** Users must find the nearest "open now" laundromat with specific amenities (card pay, dog wash) in < 3 clicks.
- **Data Moat Visibility:** Amenities like "Dog Wash" and "Water Vending" should be visually prioritized.
- **B2B Trust:** Sponsors must perceive the site as a premium platform to justify $500+/mo listing fees.

---

## 2. Target Personas

| Persona | Goal | UX Requirement |
|---|---|---|
| **The Weekend Warrior** | Clean large king-size comforter. | Large-capacity washer tags. |
| **The Digital Nomad** | Fast Wi-Fi and power outlets. | "Remote Work Friendly" badges. |
| **The Pet Owner** | Self-service dog wash. | Map filters for "Dog Wash Stations". |
| **The B2B Sponsor** | Leads and brand visibility. | Premium "Sponsor Callout" slots. |

---

## 3. Visual Identity (Design Tokens)

- **Primary Colors:** 
  - `Laundry Blue (#2563EB)`: Main brand.
  - `Ocean Deep (#0F172A)`: Dark mode surfaces.
  - `Soap Bubble Accent (#F97316)`: CTA visibility.
- **Typography:**
  - **Headings:** `Outfit` (Modern).
  - **Body:** `Inter` (Readable).
- **Aesthetics:** 
  - **Glassmorphism**: Subtle transparent backgrounds.
  - **Rounded Edges**: 12px - 16px corner radii.

---

## 4. Key Page Specifications

### A. Homepage (The Search Hub)
- **Hero Section:** Centered search bar with auto-suggest.
- **Quick Links:** Icon-based grid for popular filters.
- **Featured Sponsors:** A "Premium Partners" carousel.

### B. City/State Directory Pages (pSEO Engine)
- **Map vs. List Toggle:** Performance Leaflet/Google Map vs. structured list.
- **Dynamic Headers:** "Best 10 Laundromats in [City], [State]".
- **Breadcrumbs:** Crucial for SEO (Home > [State] > [City]).

### C. Laundromat Listing Details (The "Money" Page)
- **Amenity Table:** Icon-rich table of features.
- **B2B Sidebar:** "Need new equipment? Contact [Sponsor Name]" CTA.
- **Status Badges:** "Open Now", "24/7", "Card Only".

---

## 5. Interaction Design & Micro-animations
- **Hover States:** Cards lifting and border-glow on hover.
- **Skeleton Loads:** Smooth transitions while data fetches.
- **Filter Feedback:** Instant refreshing of results.

---

## 6. Mobile-First Optimization
- **Sticky Search:** Search bar visible on scroll.
- **Thumb-Friendly Filters:** Horizontal scrolling filter pills.
- **One-Tap Directions:** Prominent button to open native maps.
