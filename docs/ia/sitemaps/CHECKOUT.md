# Sitemap — Checkout & Payment

**Goal:** Collect email + profile URLs for each ordered platform, pay, then wait for the report by email.  
**UX refs:** [NN/g optional registration](https://www.nngroup.com/articles/optional-registration/) · [Stripe checkout screens](https://stripe.com/resources/more/checkout-screen-best-practices) · [Stripe payment forms](https://stripe.com/resources/more/payment-html-forms) · [web.dev payment forms](https://web.dev/articles/payment-and-address-form-best-practices)

## Patterns we follow

| Pattern | Application |
|---------|-------------|
| Focused chrome | Minimal bar (logo + “Secure payment”) — no marketing nav |
| Progress scent | Cart → Checkout → Payment |
| Links match order | One profile URL field per purchased platform (six SKUs available) |
| Pre-pay URL check | Block private or unreachable profiles. Show a general warning about limited public activity and allow checkout to continue. |
| Pay provider | Midtrans Snap |
| Same SKU price | All platforms share one list price |
| Two emails | Receipt after payment. One report-ready email after all audits finish, with completed PDF and Excel attachments and any failure notes. |
| Cart | localStorage; clear after successful pay |
| Support mail | from + reply-to support@… (SnapBrand) |
| Legal pages | Footer links only for now (no wireframed Terms/Privacy pages) |
| Contact | Marketing + general support; delivery issues via email reply-to |
| Viewport | Desktop + Mobile (390) wireframes |
| Buy vs Cart | Buy → checkout that SKU only; Cart → multi-SKU |
| Live pay UI | Midtrans Snap after Checkout (chip/QR frames = IA reference) |
| Refund (Phase 1) | No refund after scrape starts; failed/unpaid = no charge |
| Visible order summary | Line items + total beside the form |
| Lean payment fields | Name on card · Card number · Expiry · CVV (+ method chips) |
| Explicit pay CTA | **Pay Rp xxx.xxx** |
| Success → home | No post-pay link form; wait for email report |

```text
Checkout /checkout
├── Minimal bar
├── Progress: Cart → Checkout → Payment
├── Main
│   ├── Checkout
│   ├── Supporting (email and public links; PDF audit and supporting Excel data arrive by email)
│   ├── Email address
│   ├── Confirm email address
│   ├── Instagram profile URL   ← if Instagram in order
│   ├── TikTok profile URL      ← if TikTok in order
│   ├── Note: Share public profile links so we can check them before payment
│   ├── [ Continue to payment ]
│   ├── Legal: Terms · Privacy · refund policy
│   └── Back to cart
└── Order summary
    ├── Instagram audit · Rp xxx.xxx
    ├── TikTok audit · Rp xxx.xxx
    └── Total

Payment /payment  (Card selected)
├── Minimal bar
├── Method chips: Card · E-wallet · Bank transfer · QRIS
├── Card fields + [ Pay Rp xxx.xxx ]
└── Order summary (+ guest email)

Payment · QRIS /payment?method=qris
├── Method chips with QRIS selected
├── QR placeholder + Amount + expiry timer
├── Waiting for payment confirmation…
└── Order summary

Payment · Failed
├── Payment failed (no charge)
├── [ Try payment again ]
└── Back to checkout

Payment · QRIS · Expired
├── Expired QR + [ Generate new QRIS ]
└── Choose another payment method

Payment success /payment/success
├── Payment successful
├── PDF audit and supporting Excel data will arrive by email when ready
├── [ Back to homepage ]
└── Check inbox note
```

**FigCraft frames:** `Desktop · Checkout` · `Desktop · Payment` · `Desktop · Payment · QRIS` · `Desktop · Payment · Failed` · `Desktop · Payment · QRIS · Expired` · `Desktop · Payment · Success`
