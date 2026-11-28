# Sitemap — brand-auditor website

**Phase 1** = solid path (guest → XLSX)  
**Phase 2** = stubs (account + PDF)

FigCraft document: [brand-auditor-wireframes.figcraft](./brand-auditor-wireframes.figcraft) (control port **7979**).  
Open with FigCraft; page **Brand Auditor IA** holds the frames below.

---

## 1. Tree

```text
/                       Landing
/packages               Packages / pricing (platform SKUs)
/cart                   Cart
/checkout               Guest checkout (email + pay)
/checkout/success       Payment success
/audit/links            Enter brand Profile URLs
/audit/progress         Audit in progress
/audit/results          Results — Download XLSX
                        └─ PDF report (Phase 2 stub)

Phase 2 stubs:
/login                  Login
/register               Register
/account/orders         Orders / account
```

---

## 2. Navigation map

```mermaid
flowchart TD
  Landing --> Packages
  Packages --> Cart
  Cart --> GuestCheckout
  GuestCheckout --> PaymentSuccess
  PaymentSuccess --> EnterLinks
  EnterLinks --> AuditProgress
  AuditProgress --> Results
  Results -->|Phase2| PdfStub[PDF_report_later]
  Landing -.-> Login
  Landing -.-> Register
  Login -.-> AccountOrders
  Register -.-> AccountOrders
```

---

## 3. Frame checklist (FigCraft)

| # | Frame name | Phase | Key wireframe content |
|---|------------|-------|------------------------|
| 0 | Sitemap | — | Boxes + arrows for all pages |
| 1 | Landing | 1 | Hero brand-auditor, CTA to Packages |
| 2 | Packages | 1 | Platform cards, Add to cart |
| 3 | Cart | 1 | Line items, totals, Checkout |
| 4 | GuestCheckout | 1 | Email, order summary, Pay; note Account optional Phase 2 |
| 5 | PaymentSuccess | 1 | Confirmation, Continue to links |
| 6 | EnterLinks | 1 | Dynamic URL fields per purchased platform |
| 7 | AuditProgress | 1 | Status per platform |
| 8 | Results | 1 | Download XLSX; secondary “PDF report — coming later” |
| 9 | Login | 2 | Stub |
| 10 | Register | 2 | Stub |
| 11 | AccountOrders | 2 | Stub |

Desktop width ~1280. Greyscale wireframe kit.
