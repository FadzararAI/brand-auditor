# System flow — brand-auditor (Phase 1)

**Role:** Developer  
**Scrapers:** socfeed (profile + recent posts), socmeta (enrich + comments)  
**Metrics:** [METRICS_JUSTIFICATION.md](../requirements/METRICS_JUSTIFICATION.md)

---

## 1. Components

| Component | Responsibility |
|-----------|----------------|
| Website | UI: packages, cart, guest checkout, link intake, progress, download |
| BrandAuditorAPI | Orders, line items, jobs, artifact URLs |
| PaymentProvider | Checkout session + webhook (provider TBD) |
| ScrapeWorker | Runs profile → posts → comments → derived metrics → XLSX |
| socfeed / socmeta | Public scrape libraries |
| Object storage / disk | Store XLSX artifact |
| Email | Notify guest when ready |

---

## 2. Sequence — order to XLSX

```mermaid
sequenceDiagram
  participant Web as Website
  participant Pay as PaymentProvider
  participant API as BrandAuditorAPI
  participant Jobs as ScrapeWorker
  participant Feed as socfeed
  participant Meta as socmeta
  participant Store as ArtifactStore
  participant Mail as Email

  Web->>Pay: Create checkout session
  Pay-->>API: Webhook payment paid
  API->>API: Persist Order status paid
  Web->>API: Submit Profile URLs
  API->>API: Validate URLs match line platforms
  API->>Jobs: Enqueue AuditJob
  loop each platform
    Jobs->>Feed: profile_posts limit 20
    Feed-->>Jobs: Profile plus post URLs
    loop each post
      Jobs->>Meta: extract post metrics
      Jobs->>Meta: extract_comments
    end
    Jobs->>Jobs: total_engagement
    Jobs->>Jobs: impressions and reach per justification
  end
  Jobs->>Jobs: Build XLSX Profile Posts Comments
  Jobs->>Store: Save artifact
  Jobs->>API: Mark Order ready
  API->>Mail: Send download link
  Web->>Store: Guest downloads XLSX
```

---

## 3. Job steps (worker)

1. Load Order + line items + submitted Profile URLs.  
2. For each platform:  
   - `socfeed.profile_posts(url, limit=20)`  
   - For each post URL: `socmeta.extract` (+ optional enrich already in extract)  
   - `socmeta.extract_comments` (limit TBD; capture date, username, text, post URL)  
3. Apply derived metrics from REQUIREMENTS §4.  
4. Write workbook: `Profile`, `Posts`, `Comments`.  
5. Persist path/URL; set order `ready`; email guest.

---

## 4. Failure model

| Failure | System behavior |
|---------|-----------------|
| Payment webhook missing | No job; checkout retry |
| One platform scrape fails | Other platforms continue; row `scrape_status=fail` + error |
| Comments empty | Posts still written; Comments sheet may be empty for that post |
| No views + no followers | `impressions_method=unavailable` per justification |

Bulk scrapes must not abort the whole Order on a single post failure.

---

## 5. Data contract reminder

Posts rows must include `impressions_method`, `reach_method`, `estimate_note`.  
Never label estimates as native Insights in UI or sheet headers without method columns.
