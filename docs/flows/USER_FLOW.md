# User flow — brand-auditor (Phase 1)

**Role:** Developer (from Strategist REQUIREMENTS)  
**Checkout:** Guest + email  
**Deliverable:** XLSX (PDF later)

---

## 1. Journey (happy path)

1. Guest opens Landing.  
2. Opens Packages; adds one or more platform SKUs to Cart.  
3. Guest Checkout: email + pay.  
4. Payment succeeds.  
5. Enter Brand Links: one Profile URL field per purchased platform.  
6. Audit runs (progress screen).  
7. Results: download XLSX (3 sheets). PDF stub shown as coming later.  
8. Email with download link (same artifact).

Phase 2 (stubs only in IA): Login, Register, Orders/account; optional flip to mandatory account before checkout.

---

## 2. Sequence — customer

```mermaid
sequenceDiagram
  actor Guest
  participant Web as Website
  participant Pay as PaymentProvider
  participant API as BrandAuditorAPI
  participant Mail as Email

  Guest->>Web: View Landing and Packages
  Guest->>Web: Add platforms to Cart
  Guest->>Web: Guest checkout with email
  Web->>Pay: Start payment
  Pay-->>Guest: Complete payment
  Pay-->>Web: Payment confirmed
  Web->>API: Create paid Order
  API-->>Guest: Enter Profile URLs form
  Guest->>API: Submit links for purchased platforms
  API-->>Guest: Show Audit in progress
  API-->>Guest: Results ready
  Guest->>Web: Download XLSX
  API->>Mail: Send download link to guest email
```

---

## 3. Alternate paths

| Case | Behavior |
|------|----------|
| Payment fails | Stay on checkout; no Order; no link form |
| Invalid Profile URL | Field error; do not start job until valid per platform |
| Scrape partial fail | Order completes with `scrape_status` per platform; XLSX includes failed rows/notes |
| Guest closes tab | Email still delivers when job finishes |
| Phase 2 account required | Redirect to Register/Login before checkout (not Phase 1) |

---

## 4. Screens (map to sitemap)

Landing → Packages → Cart → GuestCheckout → PaymentSuccess → EnterLinks → AuditProgress → Results  
Phase 2 stubs: Login, Register, AccountOrders
