# Sitemap — Our Products (`/products`)

**Goal:** Browse platform audits as a product listing; Buy now or Add to Cart.  
**UX:** NN/g listing pages; Hick (6 clear SKUs); Similarity (same card structure); cart as floating control (not top-nav).

```text
Our Products /products
├── Nav (Home · Our Products · About Us · Contact — Cart control removed from nav sitewide)
├── Page header
│   ├── Title: Our Products
│   └── Intro (one PDF performance assessment with growth recommendations and supporting Excel data per platform)
├── Listing grid (same card anatomy)
│   ├── YouTube audit
│   ├── TikTok audit
│   ├── Threads audit
│   ├── X audit
│   ├── Facebook audit
│   └── Instagram audit
│   Each card:
│   ├── Platform name
│   ├── One-line blurb
│   ├── Price
│   ├── [ Buy ]
│   ├── [ Add to Cart ]
│   └── (state) “1 in cart” chip when that SKU is in the cart
├── Note
├── Footer
└── Cart FAB (bottom-right) — `docs/ia/icons/shopping-cart.png` only on Our Products
    └── Badge (red circle + count) when cart has items
```

## Wireframe states (FigCraft)

| Frame | State |
|-------|--------|
| `Desktop · Our Products` | Empty cart — FAB icon only |
| `Desktop · Our Products · 2 in cart` | Instagram + TikTok each show **1 in cart**; FAB badge **2** |
| `Desktop · Cart open · Empty` | Cart panel open; empty message + Browse products; close via X icon |
| `Desktop · Cart open · 2 items` | Cart panel with Instagram + TikTok lines, total, Checkout; close via X icon |

Icons: [docs/ia/icons](../icons/) (`shopping-cart.png`, `close.png`).

**Buy:** guest checkout for that platform audit.  
**Add to Cart:** updates FAB badge + card chip; open cart from FAB.  
**Cart open:** slide-over panel from the right over dimmed products (no Continue shopping link).
