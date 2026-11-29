# System flow — SnapBrand (Phase 1)

**Role:** Developer  
**Scrapers:** socfeed (profile + recent posts), socmeta (enrich + comments)  
**Metrics:** [METRICS_JUSTIFICATION.md](../requirements/METRICS_JUSTIFICATION.md)

---

## 1. Components

| Component | Responsibility |
|-----------|----------------|
| Website | UI: packages, cart, checkout (email + profile URLs), payment states |
| BrandAuditorAPI | Orders, line items, jobs, artifact URLs; pre-pay public URL check |
| PaymentProvider | **Midtrans** (Snap: QRIS, card, e-wallet, bank) + webhook |
| Audit worker | Collects public data, calculates metrics, assesses performance, and creates the PDF audit and supporting XLSX |
| socfeed / socmeta | Public scrape libraries |
| Object storage / disk | Store each report and its supporting workbook |
| Email | Send a receipt after payment, then one email with the PDF and supporting XLSX for each successful platform |

---

## 2. Flow — order to audit report

```mermaid
flowchart TD
  A[Website pre-pay URL check] --> B{Public and reachable?}
  B -->|no| B1[Block continue]
  B -->|yes| C[Create Midtrans Snap session]
  C --> D[Webhook payment paid]
  D --> E[Persist Order paid]
  E --> F[Send receipt email]
  E --> G[Enqueue AuditJob per platform]
  G --> H[socfeed profile_posts limit 20]
  H --> I[For each post: socmeta extract and comments]
  I --> J[Derived metrics]
  J --> K[Assess and build PDF plus XLSX]
  K --> L[Save files to local disk]
  L --> M{All platforms finished?}
  M -->|no| H
  M -->|yes| N[Send report-ready email with attachments]
```

---

## 3. Job steps (worker)

1. Load Order + line items + submitted Profile URLs.  
2. For each platform:  
   - `socfeed.profile_posts(url, limit=20)`  
   - For each post URL: `socmeta.extract` (+ optional enrich already in extract)  
   - `socmeta.extract_comments` (limit TBD; capture date, username, text, post URL)  
3. Apply derived metrics from REQUIREMENTS §4.  
4. Assess performance and tie each growth recommendation to a finding from the collected evidence.
5. Generate the PDF audit and a supporting workbook with `Profile`, `Posts`, and `Comments` for each successful platform.
6. Persist both files. When all platforms finish, attach the completed PDFs and workbooks to one report-ready email.

---

## 4. Failure model

| Failure | System behavior |
|---------|-----------------|
| Payment webhook missing | No job; checkout retry |
| One platform audit fails | Continue with the other platforms. Explain the unsuccessful audit in the report-ready email. |
| Comments empty | Assess the available profile and post data. Record the gap in the PDF. The workbook can have an empty Comments sheet. |
| No views + no followers | `impressions_method=unavailable` per justification |

Bulk scrapes must not abort the whole Order on a single post failure.

---

## 5. Data contract reminder

Posts rows must include `impressions_method`, `reach_method`, `estimate_note`.  
Never label estimates as native Insights in UI or sheet headers without method columns.
