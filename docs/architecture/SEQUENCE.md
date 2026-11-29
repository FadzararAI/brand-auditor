# SnapBrand — backend flows (Phase 1)

**Status:** Aligned with [ADR 0001](../adr/0001-phase1-backend-stack.md).  
**Related:** [ERD.md](./ERD.md) · [ARCHITECTURE.md](./ARCHITECTURE.md) · [../flows/SYSTEM_FLOW.md](../flows/SYSTEM_FLOW.md)

GitHub renders these as **flowcharts** (more reliable than `sequenceDiagram` in some Mermaid builds).

Legend: **Website** = frontend · **API** = FastAPI · **Worker** = process that imports **socfeed** / **socmeta**.

---

## 1. Checkout → pay → enqueue (happy path)

```mermaid
flowchart TD
  A[Guest opens Checkout] --> B[Website POST validate-urls]
  B --> C[API public or reachable HTTP check]
  C -->|fail| C1[Show field errors]
  C -->|ok| D[Guest continues to payment]
  D --> E[API create Order pending_payment plus items]
  E --> F[API create Midtrans Snap transaction]
  F --> G[Website opens Snap UI]
  G --> H[Guest pays]
  H --> I[Midtrans webhook settlement]
  I --> J[API mark Payment settled Order paid]
  J --> K[API insert AuditJobs queued]
  J --> L[Resend receipt email]
  J --> M[Order status processing]
  I --> N[Success redirect to Website]
  N --> O[Guest sees wait for email]
  K --> P[Worker claims next queued job]
```

**Actors in order:** Guest → Website → API → SQLite → Midtrans → Resend → Worker.

---

## 2. Audit job — scrape → report → artifacts

```mermaid
flowchart TD
  A[Worker claims AuditJob queued to running] --> B[socfeed profile_posts limit 20]
  B --> C[For each post URL]
  C --> D[socmeta extract]
  C --> E[socmeta extract_comments]
  D --> F[Write scrape JSON to disk 14d TTL]
  E --> F
  F --> G[Derived metrics METRICS_JUSTIFICATION]
  G --> H[Assess plus HTML to PDF and XLSX]
  H --> I[Write report.pdf and data.xlsx under data/artifacts]
  I --> J[DB Artifacts plus item succeeded or failed]
  J --> K{All order items terminal?}
  K -->|no| L[Wait for sibling jobs]
  K -->|yes| M[Set Order ready or partial_failed]
  M --> N[Read artifact files]
  N --> O[Resend report-ready with PDF and XLSX]
  O --> P[EmailEvent report_ready sent]
```

---

## 3. Failure paths

```mermaid
flowchart TD
  Start([Failure]) --> T{Type}

  T -->|Payment deny or expire| P1[Midtrans webhook deny or expire]
  P1 --> P2[API mark Payment failed]
  P2 --> P3[Order stays unpaid or failed]
  P3 --> P4[No jobs No report email]

  T -->|One platform audit fails| S1[Worker marks item failed plus reason]
  S1 --> S2[Other items continue]
  S2 --> S3[Report email still sends]
  S3 --> S4[Failed platforms listed in body]

  T -->|Resend fails| E1[EmailEvent status failed]
  E1 --> E2[Retry with backoff]
```

---

## 4. How scraping works as a website

```mermaid
flowchart LR
  subgraph Browser
    Web[Website collects email and URLs]
    Snap[Opens Midtrans Snap only]
  end

  subgraph VPS
    API[API validates URLs and webhooks]
    Worker[Worker imports socfeed and socmeta]
    Disk[Local data folder]
  end

  subgraph External
    Social[Social platforms]
    Mail[Resend]
  end

  Web --> API
  Snap --> API
  API --> Worker
  Worker --> Social
  Worker --> Disk
  API --> Mail
  Worker --> Mail
```

| Layer | Role |
|-------|------|
| Browser / Website | Never runs socfeed/socmeta. Collects email + URLs and opens Midtrans. |
| API | Validates URLs, creates orders, verifies Midtrans webhooks, sends receipt. |
| Worker | Server-side Python that imports socfeed + socmeta. |
| Network | Worker egress to social platforms; proxy later if blocked. |

Pre-pay public check is a **lightweight HTTP** probe (not a full socfeed scrape).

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

No Phase-1 download-report API — delivery is email attachment only.
