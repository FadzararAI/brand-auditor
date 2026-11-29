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

## 2. Sequence — order to audit report

```mermaid
sequenceDiagram
  participant Web as Website
  participant Pay as PaymentProvider
  participant API as BrandAuditorAPI
  participant Jobs as Audit worker
  participant Feed as socfeed
  participant Meta as socmeta
  participant Store as ArtifactStore
  participant Mail as Email

  Web->>API: Pre-pay check Profile URLs (public / reachable)
  API-->>Web: OK or block (private/unreachable)
  Web->>Pay: Create Midtrans Snap session
  Pay-->>API: Webhook payment paid
  API->>API: Persist Order status paid (URLs already on order)
  API->>Mail: Send order receipt email
  API->>Jobs: Enqueue AuditJob per platform line item
  loop each platform
    Jobs->>Feed: profile_posts limit 20
    Feed-->>Jobs: Profile plus post URLs
    loop each post
      Jobs->>Meta: extract post metrics
      Jobs->>Meta: extract_comments
    end
    Jobs->>Jobs: total_engagement
    Jobs->>Jobs: impressions and reach per justification
    Jobs->>Jobs: Assess profile, recent content, engagement, and audience feedback
    Jobs->>Jobs: Create PDF findings and growth recommendations, plus supporting XLSX
    Jobs->>Store: Save per-platform PDF and XLSX
  end
  Jobs->>API: Mark line items; Order ready only when all platforms finished (ok or fail)
  API->>Mail: Send one email with successful PDF and XLSX pairs and note any failed audits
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
