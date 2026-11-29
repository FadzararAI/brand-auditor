# UI/UX research notes — SnapBrand

Role: UI/UX Designer. Sources: Laws of UX, NN/g homepage & ecommerce listing guidance, FigCraft agent docs.

## FigCraft — how we should work (learned)

1. Prefer the kit page **Wireframes** (id `1`). Do **not** keep adding new pages.
2. Reuse **Components** page: Button, Input, Card, Navigation bar, Image, List item — via `instance.create`, not redrawn boxes.
3. Use paint/text styles (`Wire/Ink`, `Wire/Paper`, …) and auto layout (`layout`, `gap`, `padding`, `sizingH`/`sizingV` hug|fill|fixed).
4. Coordinates are relative to the parent. Verify with `document.inspect` / `node.get`; screenshot when MCP tools allow.
5. Attach live app: `figcraft --control 7979` + `figcraft-cli mcp --attach 7979`.

## UX laws that shape our IA

| Law | Application here |
|-----|------------------|
| **Jakob’s Law** | Familiar nav: Home, Products, About, Contact. Cart is a floating bottom-right icon on product flows (badge for count). Checkout strips marketing nav (Stripe pattern). |
| **Hick’s Law** | Six platform products max on listing; clear primary CTA per page (1–2 actions). |
| **Fitts’s Law** | Large primary buttons; cart and CTAs easy to hit. |
| **Miller / Chunking** | Homepage sections chunked: promise → what’s included → products teaser → how it works. |
| **Proximity / Common region** | Product cards share one grid region; corporate links (About, Contact) grouped. |
| **Aesthetic–Usability** | Wireframes stay greyscale; polish later with DESIGN.md tokens. |
| **Peak–End** | End of flow = clear Results / download (strong close). |
| **Goal-Gradient** | Progress page shows steps remaining during audit. |

## NN/g homepage principles (mapped)

1. State who we are and what we sell above the fold (Brand Writer headline).
2. Preview the PDF audit with an example performance finding and recommended next steps.
3. Primary action with information scent: “Browse products”, not “Learn more”.
4. Group About / Contact as company info — separate from shopping path.
5. Homepage teases products; full set lives on **Our Products**.

## Footer (marketing pages)

Compact multi-column footer (not a Stripe-style mega directory — site is small):

| Pattern | Source | Application |
|---------|--------|-------------|
| Utility links always in footer | [NN/g Footers 101](https://www.nngroup.com/articles/footers/) | Privacy, Terms, Contact in columns + utility row |
| Grouped columns with clear headings | NN/g + Smashing | Product · Company · Legal |
| Brand + short line | Notion compact footer | Left brand column, not a dump of every link |
| Quiet legal row | Linear | © year + Privacy · Terms · Contact under a divider |

Same footer on Home, About, Contact, Our Products.

## References

- [Laws of UX](https://lawsofux.com/)
- [NN/g Homepage principles](https://www.nngroup.com/articles/homepage-design-principles/)
- [NN/g Ecommerce homepages & listing pages](https://www.nngroup.com/articles/ecommerce-homepages-listing-pages/)
- [NN/g Web Page Footers 101](https://www.nngroup.com/articles/footers/)
- [NN/g Don’t force registration](https://www.nngroup.com/articles/optional-registration/)
- [NN/g Mobile checkout](https://www.nngroup.com/articles/mobile-checkout-ux/)
- [Stripe checkout screen best practices](https://stripe.com/resources/more/checkout-screen-best-practices)
- [Stripe payment HTML forms](https://stripe.com/resources/more/payment-html-forms)
- [web.dev payment & address forms](https://web.dev/articles/payment-and-address-form-best-practices)
- Notion / Linear — compact footers (vs Stripe directory density)
- Social Audit Pro / Pulzari — audit product “what’s included” + deliverable
- Stripe — focused checkout chrome (no marketing nav)

## Primary nav (Phase 1 marketing)

`Home` · `Our Products` · `About Us` · `Contact` (+ floating Cart FAB on product flows)

Purchase path (after Add to cart) stays secondary to this marketing IA for now.
