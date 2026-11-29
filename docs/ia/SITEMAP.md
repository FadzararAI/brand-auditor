# Site information architecture

Marketing nav (Phase 1): **Home · Our Products · About Us · Contact**  
Cart: floating icon on **Our Products** only (not in top nav).

FigCraft: page **Wireframes** — see [FIGCRAFT.md](./FIGCRAFT.md).  
File: [brand-auditor-wireframes.figcraft](./brand-auditor-wireframes.figcraft)

## Sitemap docs

| Page | Doc |
|------|-----|
| Home | [sitemaps/HOME.md](./sitemaps/HOME.md) |
| About Us | [sitemaps/ABOUT_US.md](./sitemaps/ABOUT_US.md) |
| Contact | [sitemaps/CONTACT.md](./sitemaps/CONTACT.md) |
| Our Products | [sitemaps/OUR_PRODUCTS.md](./sitemaps/OUR_PRODUCTS.md) |
| Checkout & Payment | [sitemaps/CHECKOUT.md](./sitemaps/CHECKOUT.md) |

## Research & copy

- [UX_RESEARCH.md](./UX_RESEARCH.md) — UX laws + references + FigCraft lessons  
- [../brand/COPY.md](../brand/COPY.md) — Brand Writer copy (EN + ID)

## FigCraft — Phase 1 wireframes

| Frame | Route |
|-------|--------|
| `Sitemap · Overview` | IA map (not a route) |
| `Desktop · Home page` | `/` |
| `Desktop · About Us` | `/about` |
| `Desktop · Contact` | `/contact` |
| `Desktop · Our Products` | `/products` (empty cart; six SKUs) |
| `Desktop · Our Products · 2 in cart` | `/products` — Instagram + TikTok in cart |
| `Desktop · Cart open · Empty` | Cart panel open, empty |
| `Desktop · Cart open · 2 items` | Cart panel open — Instagram + TikTok |
| `Desktop · Checkout` | `/checkout` — email + profile URLs per ordered platform |
| `Desktop · Payment` | `/payment` — card / methods reference (live: Midtrans Snap) |
| `Desktop · Payment · QRIS` | QRIS selected; QR + waiting |
| `Desktop · Payment · Failed` | payment declined / incomplete |
| `Desktop · Payment · QRIS · Expired` | regenerate QRIS |
| `Desktop · Payment · Success` | `/payment/success` → back home; report by email |

## FigCraft — Mobile wireframes (390 wide)

| Frame | Notes |
|-------|--------|
| `Mobile · Home` | Brand hero + outcomes + how it works |
| `Mobile · About Us` | Compact about |
| `Mobile · Contact` | Email / confirm / subject / comments |
| `Mobile · Our Products` | Six SKUs stacked; cart FAB |
| `Mobile · Our Products · 2 in cart` | IG + TikTok chips; FAB badge **2** |
| `Mobile · Cart open · Empty` | Bottom sheet style panel |
| `Mobile · Cart open · 2 items` | Lines + Checkout |
| `Mobile · Checkout` | Email + profile URLs + summary stacked |
| `Mobile · Payment` | Method chips + card fields (Snap reference) |
| `Mobile · Payment · QRIS` | QR + waiting |
| `Mobile · Payment · Failed` | Retry |
| `Mobile · Payment · QRIS · Expired` | Regenerate |
| `Mobile · Payment · Success` | Back to homepage and confirm delivery of the PDF audit and supporting Excel data by email |

Mobile nav: logo + menu (≡). Cart FAB only on Products.

## FigCraft — Phase 2 stubs (dashed / labeled)

| Frame | Route | Note |
|-------|--------|------|
| `Desktop · Login · Phase 2` | `/login` | Stub — mandatory account optional flip later |
| `Desktop · Register · Phase 2` | `/register` | Stub |
| `Desktop · Orders · Phase 2` | `/orders` | Order history and access to previous reports |

Cart control: floating bottom-right icon (not top nav). Badge shows count.

Kit leftovers: `Phone · List`, `Desktop · Home` (template samples).  
Per-page sitemaps stay in markdown under `sitemaps/`.

## Purchase path (Phase 1)

Cart FAB → Cart panel → Checkout (email and public profile URLs) → Midtrans Snap → Success → PDF audit and supporting Excel data by email.

## Phase 2 (IA only)

Login, registration, and order history.
