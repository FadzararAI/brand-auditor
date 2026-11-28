# Sitemap — brand-auditor website

**Phase 1** = solid path (guest → XLSX)  
**Phase 2** = stubs (account + PDF)  
**Visual system:** [DESIGN.md](../../DESIGN.md)

FigCraft: [brand-auditor-wireframes.figcraft](./brand-auditor-wireframes.figcraft) (control port **7979**).  
Page **UI Design** holds polished screens + color system. Older greyscale frames remain on **Brand Auditor IA**.

---

## 1. Tree

```text
/                       Landing
/packages               Packages / pricing
/cart                   Cart
/checkout               Guest checkout
/checkout/success       Payment success
/audit/links            Enter brand Profile URLs
/audit/progress         Audit in progress
/audit/results          Results — Download XLSX
/how-it-works           How it works
/faq                    FAQ
/support                Support

Phase 2:
/login                  Login
/register               Register
/account/orders         Orders / account
```

---

## 2. Navigation map

```mermaid
flowchart TD
  Landing --> Packages
  Landing --> HowItWorks
  Landing --> FAQ
  Landing --> Support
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

## 3. FigCraft frames (UI Design page)

| # | Frame | Phase |
|---|-------|-------|
| 00 | Color system | — |
| 01 | Landing | 1 |
| 02 | Packages | 1 |
| 03 | Cart | 1 |
| 04 | Guest checkout | 1 |
| 05 | Payment success | 1 |
| 06 | Enter brand links | 1 |
| 07 | Audit progress | 1 |
| 08 | Results | 1 |
| 09 | How it works | 1 |
| 10 | FAQ | 1 |
| 11 | Support | 1 |
| 12 | Login | 2 |
| 13 | Register | 2 |
| 14 | Account orders | 2 |

Desktop **1280×900**. Rebuild: `powershell -File scripts/figcraft_ui_design.ps1` with FigCraft `--control 7979`.
