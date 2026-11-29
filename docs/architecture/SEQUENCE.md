# SnapBrand — backend sequence diagrams (Phase 1 draft)

**Status:** Aligned with [ADR 0001](../adr/0001-phase1-backend-stack.md).  
**Related:** [ERD.md](./ERD.md) · [../flows/SYSTEM_FLOW.md](../flows/SYSTEM_FLOW.md)

Legend: **Website** = frontend; **API** = SnapBrand backend; **Worker** = async audit process that imports **socfeed** / **socmeta**.

---

## 1. Checkout → pay → enqueue (happy path)

```mermaid
sequenceDiagram
  actor Guest
  participant Web as Website
  participant API as SnapBrand API
  participant Pay as Midtrans Snap
  participant DB as SQLite
  participant Mail as Resend
  participant Worker as Worker (poll DB)

  Guest->>Web: Checkout (email + profile URLs)
  Web->>API: POST /checkout/validate-urls
  API->>API: Public/reachable check (HTTP)
  API-->>Web: ok or field errors

  Guest->>Web: Continue to payment
  Web->>API: POST /orders (draft + items + URLs)
  API->>DB: Insert Order pending_payment + OrderItems
  API->>Pay: Create Snap transaction
  Pay-->>API: snap_token / redirect_url
  API-->>Web: token
  Web->>Pay: Open Snap UI
  Guest->>Pay: Pay (QRIS / card / …)
  Pay-->>API: Webhook settlement
  API->>DB: Payment settlement; Order paid
  API->>DB: Insert AuditJobs status=queued
  API->>Mail: Send receipt email (Resend)
  API->>DB: Order processing
  Pay-->>Web: Success redirect
  Web-->>Guest: Success → home (wait for email)
  Worker->>DB: Claim next queued job
```

---

## 2. Audit job — scrape → report → artifacts

```mermaid
sequenceDiagram
  participant Worker as Audit worker
  participant Feed as socfeed
  participant Meta as socmeta
  participant DB as SQLite
  participant Store as Local disk ./data
  participant Mail as Resend

  Worker->>DB: Claim AuditJob (queued → running)
  Worker->>Feed: profile_posts(url, limit=20)
  Feed-->>Worker: profile + post URLs
  loop each post URL
    Worker->>Meta: extract(post_url)
    Meta-->>Worker: metrics
    Worker->>Meta: extract_comments(post_url)
    Meta-->>Worker: comments
  end
  Worker->>Store: Write raw scrape JSON (14d TTL)
  Worker->>Worker: Derived metrics (METRICS_JUSTIFICATION)
  Worker->>Worker: Assess + HTML→PDF + XLSX
  Worker->>Store: Write report.pdf + data.xlsx
  Worker->>DB: Insert Artifacts; item succeeded|failed
  Worker->>DB: If all items terminal → Order ready|partial_failed
  alt all items terminal
    Worker->>Store: Read artifact files
    Worker->>Mail: Send report-ready (PDF+XLSX attachments)
    Worker->>DB: EmailEvent report_ready sent
  end
```

---

## 3. Failure paths (compressed)

```mermaid
sequenceDiagram
  participant Pay as Midtrans
  participant API as SnapBrand API
  participant Worker as Audit worker
  participant DB as SQLite
  participant Mail as Resend

  alt Payment deny / expire
    Pay-->>API: Webhook deny|expire
    API->>DB: Payment failed; Order stays unpaid / failed
    Note over API: No jobs, no receipt report
  else One platform scrape/audit fails
    Worker->>DB: Item failed + reason
    Worker->>DB: Continue other items
    Note over Mail: Report email still sends; failed platforms listed in body
  else Resend fails
    API->>DB: EmailEvent failed
    Note over API: Retry with backoff (implementation detail)
  end
```

---

## 4. How scraping works *as a website* (intent)

| Layer | Role |
|-------|------|
| Browser / Website | Never runs socfeed/socmeta. Only collects email + URLs and opens Midtrans. |
| API | Validates URLs, creates orders, verifies Midtrans webhooks, triggers emails. |
| Worker process | Server-side Python (or equivalent) that **imports** socfeed + socmeta, same as CLI usage today. |
| Network | Worker egress to social platforms; needs stable IP / proxy strategy if platforms rate-limit (TBD). |

Pre-pay “public check” is a **lightweight HTTP** probe (not a full socfeed scrape), so checkout stays fast and cheap.

---

## 5. Locked for Phase 1 launch ([ADR 0001](../adr/0001-phase1-backend-stack.md))

| Concern | Choice |
|---------|--------|
| Relational DB | **SQLite WAL** (Postgres later if needed) |
| File storage | **Local disk** `./data/artifacts` |
| Raw scrape JSON | Local `./data/scrapes`, **14-day TTL** |
| Email | **Resend** |
| PDF | HTML → PDF (WeasyPrint / Playwright fallback) |
| Worker | Same VPS; **DB-polled** job rows (no Redis v1) |
| Proxy | Later, if blocked |

---

## 6. Suggested API surface (sketch, not final)

| Method | Path | Purpose |
|--------|------|---------|
| POST | `/api/checkout/validate-urls` | Pre-pay public check |
| POST | `/api/orders` | Create pending order + Snap token |
| POST | `/api/payments/midtrans/webhook` | Settlement / deny / expire |
| GET | `/api/health` | Liveness |

No Phase-1 “download report” authenticated API — delivery is email attachment only.
