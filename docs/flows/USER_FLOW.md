# User flow — SnapBrand (Phase 1)

**Role:** Developer (from Strategist REQUIREMENTS)  
**Checkout:** Guest + email + profile URLs  
**Pay:** Midtrans (QRIS / card / e-wallet / bank)  
**Pricing:** Same list price per platform SKU  
**Deliverable:** a PDF performance assessment with growth recommendations and its supporting Excel workbook for each successful platform.  
**Buy:** Checkout with that single SKU · **Add to Cart:** multi-SKU checkout  
**Pay UI:** Midtrans Snap after Checkout (method wireframes = reference only)  
**Cart:** browser localStorage; clear after successful pay  
**Email:** A receipt after payment and one email with the audit reports and supporting data once all jobs finish.  
**From / reply-to:** support@… (SnapBrand domain)

---

## 1. Journey (happy path)

1. Guest opens Landing.  
2. Opens Packages; adds one or more platform SKUs to Cart.  
3. Checkout: email + one Profile URL field per purchased platform (e.g. Instagram + TikTok).  
4. Payment succeeds.  
5. The confirmation screen tells the customer where the reports will be sent.
6. The audit assesses the brand’s social media performance and recommends practical next steps.
7. When all audits finish, one email delivers each completed PDF report and Excel workbook and notes any failed audits.

Phase 2 (stubs only in IA): Login, Register, Orders/account; optional flip to mandatory account before checkout.

---

## 2. Customer flow

```mermaid
flowchart TD
  A[Guest views Landing and Packages] --> B[Add platforms to Cart]
  B --> C[Checkout email plus profile URLs]
  C --> D[API pre-pay public URL check]
  D -->|fail| D1[Fix URLs]
  D1 --> C
  D -->|ok| E[Midtrans Snap payment]
  E -->|fail| E1[Stay on payment retry]
  E -->|paid| F[API create paid Order with links]
  F --> G[Resend receipt email]
  F --> H[Success screen wait for email]
  F --> I[Audits run in background]
  I --> J[Resend report-ready PDF and XLSX]
```

---

## 3. Alternate paths

| Case | Behavior |
|------|----------|
| Payment fails | Stay on / return to payment; no Order; retry or change method |
| QRIS expired | Show expired state; regenerate QRIS or choose another method |
| Profile not public / unreachable | Pre-pay check (HTTP/cURL) fails; block Continue until fixed |
| Limited public activity | Allow checkout. Explain that the audit may have fewer findings. |
| Partial audit failure | The email includes PDFs and supporting Excel workbooks for completed audits and notes any failed platforms. |
| Refund | No refund after a successful scrape starts; failed/unpaid = no charge |
| Guest closes tab | Email still delivers when job finishes |
| Phase 2 account required | Redirect to Register/Login before checkout (not Phase 1) |

---

## 4. Screens (map to sitemap)

Landing → Packages → Cart → Checkout (email + links) → Payment → PaymentSuccess → Home (email report)  
Phase 2 stubs: Login, Register, AccountOrders
