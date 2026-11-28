# Sitemap — brand-auditor website

**Phase 1** = guest → XLSX  
**Phase 2** = account + PDF stubs  
**Visual polish (color):** page `UI Design` + [DESIGN.md](../../DESIGN.md)  
**Structure (greyscale wireframes):** page `Wireframes Complete` ← use this for IA review

FigCraft file: [brand-auditor-wireframes.figcraft](./brand-auditor-wireframes.figcraft) (port **7979**)

**Wireframe references used**

- [Social Audit Pro](https://socialauditpro.com/brands) / [Pulzari](https://pulzari-audit-demo.vercel.app/) — product what’s-included, deliverable preview  
- [Stripe checkout guidance](https://stripe.com/resources/more/checkout-flow-design-strategies-that-can-help-boost-conversion-and-customer-retention) — focused checkout chrome  
- SaaS multi-SKU cart (New Relic-style catalogue + cart) — add multiple platform products  

Rebuild greyscale wireframes: `powershell -File scripts/figcraft_wireframes.ps1`

---

## 1. Tree

```text
/                       Front page
/products               Products catalogue (platform SKUs)
/products/:platform     Product detail + Add to cart
/cart                   Cart (also empty state)
/checkout               Guest checkout (email + pay)
/checkout/success       Payment success
/audit/links            Enter brand Profile URLs
/audit/progress         Audit in progress
/audit/results          Results — Download XLSX
/how-it-works           How it works
/faq                    FAQ
/support                Support

Phase 2:
/login  /register  /account/orders
```

---

## 2. Navigation map

```mermaid
flowchart TD
  FrontPage --> Products
  Products --> ProductDetail
  ProductDetail -->|Add_to_cart| Cart
  Products -->|Add_to_cart| Cart
  Cart --> GuestCheckout
  CartEmpty --> Products
  GuestCheckout --> PaymentSuccess
  PaymentSuccess --> EnterLinks
  EnterLinks --> AuditProgress
  AuditProgress --> Results
  FrontPage --> HowItWorks
  FrontPage --> FAQ
  FrontPage --> Support
  Results -->|Phase2| PdfStub[PDF_later]
  FrontPage -.-> Login
  Login -.-> AccountOrders
```

---

## 3. Wireframes Complete frames

| # | Frame | Notes |
|---|-------|--------|
| 00 | Sitemap | Full IA + refs |
| 01 | Front page | Hero, what’s included, sample XLSX, platforms, footer |
| 02 | Products catalogue | 6 platform SKUs, Add to cart + Details |
| 03 | Product detail | Includes list + buy box |
| 04 | Cart | Line items, qty/remove, summary |
| 05 | Cart empty | Empty state |
| 06 | Guest checkout | Focused nav, email, payment placeholder |
| 07 | Payment success | Next → links |
| 08 | Enter brand links | Dynamic fields |
| 09 | Audit progress | Per-platform status |
| 10 | Results | XLSX download + PDF stub |
| 11 | How it works | 5 steps |
| 12 | FAQ | Accordion-style blocks |
| 13 | Support | Form |
| 14–16 | Login / Register / Orders | Phase 2 stubs |

Greyscale only (`#222` / `#666` / `#CCC` / `#EEE` / `#FFF`). Colored marketing UI stays on page **UI Design**.
