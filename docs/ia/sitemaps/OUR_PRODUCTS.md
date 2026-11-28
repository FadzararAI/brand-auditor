# Sitemap — Our Products (`/products`)

**Goal:** Browse platform audits as a product listing; Add to cart or open detail.  
**UX:** NN/g listing pages; Hick (6 clear SKUs); Similarity (same card structure); Jakob (cart top-right).

```text
Our Products /products
├── Nav
├── Page header
│   ├── Title: Our Products
│   └── Intro (Brand Writer)
├── Listing grid (same card anatomy)
│   ├── YouTube audit → /products/youtube
│   ├── TikTok audit → /products/tiktok
│   ├── Threads audit → /products/threads
│   ├── X audit → /products/x
│   ├── Facebook audit → /products/facebook
│   └── Instagram audit → /products/instagram
│   Each card:
│   ├── Platform name
│   ├── One-line blurb
│   ├── Price
│   ├── [ Add to cart ]
│   └── [ Details ]
├── (Optional) What’s in every audit — shared includes
└── Footer
```

**Child (later wireframe):** Product detail `/products/:platform`  
**Cart path:** Add to cart → `/cart` (out of this sitemap’s marketing tree but linked)
