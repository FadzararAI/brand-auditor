# SnapBrand — full architecture (Phase 1)

**Stack:** [ADR 0001](../adr/0001-phase1-backend-stack.md)  
**Data model:** [ERD.md](./ERD.md)  
**Sequences:** [SEQUENCE.md](./SEQUENCE.md)

---

## 1. System context

Who talks to SnapBrand and what they exchange.

```mermaid
flowchart LR
  Guest([Guest / UMKM])
  Web[SnapBrand Website]
  API[SnapBrand API]
  Midtrans[Midtrans Snap]
  Platforms[Social platforms]
  Resend[Resend]
  Inbox([Guest inbox])

  Guest -->|Browse, cart, checkout| Web
  Web -->|REST| API
  Guest -->|Pay in Snap UI| Midtrans
  Midtrans -->|Webhooks| API
  API -->|Receipt + report emails| Resend
  Resend --> Inbox
  API -.->|Worker uses socfeed/socmeta| Platforms
```

---

## 2. Container view (one VPS)

Everything that runs on the launch box, plus external services.

```mermaid
flowchart TB
  subgraph Internet
    Guest([Guest])
    Midtrans[Midtrans]
    Social[YouTube / TikTok / Threads / X / FB / IG]
    Resend[Resend]
  end

  subgraph VPS["Single VPS"]
    subgraph Edge
      Proxy[Caddy / nginx<br/>TLS + reverse proxy]
      Static[Static frontend<br/>HTML/JS]
    end

    subgraph App
      API[snapbrand-api<br/>FastAPI / uvicorn :8000]
      Worker[snapbrand-worker<br/>polls audit_jobs]
    end

    subgraph Data["./data (local disk)"]
      DB[(SQLite WAL<br/>snapbrand.db)]
      Artifacts[artifacts/<br/>PDF + XLSX]
      Scrapes[scrapes/<br/>JSON TTL 14d]
    end

    Libs[socfeed + socmeta<br/>Python libs]
  end

  Guest --> Proxy
  Proxy --> Static
  Proxy -->|/api| API
  Guest --> Midtrans
  Midtrans -->|webhook| API
  API --> DB
  Worker --> DB
  Worker --> Libs
  Libs --> Social
  Worker --> Artifacts
  Worker --> Scrapes
  API --> Resend
  Worker --> Resend
  Worker --> Artifacts
```

---

## 3. Component view (inside the app)

```mermaid
flowchart TB
  subgraph Frontend
    Pages[Marketing + Products + Cart]
    Checkout[Checkout form]
    SnapUI[Midtrans Snap embed / redirect]
  end

  subgraph API["FastAPI"]
    Validate[URL validate]
    Orders[Orders create]
    Webhook[Midtrans webhook]
    Health[Health]
  end

  subgraph Worker
    Claim[Claim queued job]
    Scrape[Scrape pipeline]
    Metrics[Derived metrics]
    Assess[Assess + recommend]
    Render[HTML → PDF + XLSX]
    Notify[Report-ready email]
    Cleanup[Scrape TTL cleanup]
  end

  Pages --> Checkout
  Checkout --> Validate
  Checkout --> Orders
  Orders --> SnapUI
  SnapUI --> Webhook
  Webhook --> Claim
  Claim --> Scrape
  Scrape --> Metrics
  Metrics --> Assess
  Assess --> Render
  Render --> Notify
```

---

## 4. Scrape pipeline (worker detail)

Browser never scrapes. Only the worker imports the libraries.

```mermaid
flowchart LR
  Job[AuditJob queued] --> Claim[Claim → running]
  Claim --> Feed[socfeed.profile_posts<br/>limit 20]
  Feed --> Loop[For each post URL]
  Loop --> Ext[socmeta.extract]
  Loop --> Cmt[socmeta.extract_comments]
  Ext --> Raw[Write scrape JSON]
  Cmt --> Raw
  Raw --> Deriv[total_engagement<br/>impressions / reach]
  Deriv --> PDF[HTML template → PDF]
  Deriv --> XLSX[openpyxl / xlsxwriter]
  PDF --> Disk[./data/artifacts]
  XLSX --> Disk
  Disk --> Done[Item succeeded]
  Done --> Gate{All items<br/>terminal?}
  Gate -->|yes| Mail[Resend: PDF + XLSX attachments]
  Gate -->|no| Wait[Wait for siblings]
```

---

## 5. End-to-end data flow

```mermaid
flowchart TB
  A[Guest: email + profile URLs] --> B[API: validate public URL]
  B --> C[API: Order pending_payment + items]
  C --> D[Midtrans Snap pay]
  D --> E[Webhook settlement]
  E --> F[Order paid]
  E --> G[Receipt email]
  E --> H[AuditJobs queued]
  H --> I[Worker scrape + audit]
  I --> J[Artifacts on disk]
  I --> K{All items done?}
  K -->|yes| L[Report-ready email]
  K -->|no| I
```

---

## 6. Deployment topology

```mermaid
flowchart LR
  subgraph VPS
    direction TB
    Caddy[Caddy :443]
    API[API :8000]
    W[Worker]
    Disk[(./data)]
    Caddy --> API
    API --- Disk
    W --- Disk
  end

  DNS[Domain DNS] --> Caddy
  Midtrans -.->|HTTPS webhook| Caddy
  Guest([Guest]) --> DNS
  Guest --> Midtrans
```

**Processes (suggested):**

| Process | Command (sketch) | Restart |
|---------|------------------|---------|
| Reverse proxy | `caddy run` / nginx | systemd |
| API | `uvicorn snapbrand.api:app` | systemd |
| Worker | `python -m snapbrand.worker` | systemd |
| Cleanup | daily cron: delete scrapes older than 14d | cron |

---

## 7. Trust & boundaries

```mermaid
flowchart TB
  subgraph Trusted["SnapBrand VPS (trusted)"]
    API
    Worker
    DB[(SQLite)]
    Files[Local files]
  end

  subgraph Untrusted["Untrusted / external"]
    Browser[Guest browser]
    Midtrans
    Social[Social sites]
    Resend
  end

  Browser -->|HTTPS only| API
  Midtrans -->|Signed webhook| API
  Worker -->|Egress scrape| Social
  API -->|API key| Resend
  Worker -->|API key| Resend
```

| Boundary rule | Phase 1 |
|---------------|---------|
| socfeed / socmeta in browser | **Never** |
| Secrets (Midtrans, Resend) | Env on VPS only |
| Artifact download portal | **No** — email attachments only |
| Proxy for scrape egress | Later |

---

## 8. Later upgrades (not Phase 1)

```mermaid
flowchart LR
  Now[Phase 1<br/>SQLite + local disk<br/>DB-polled worker] --> Later[Later]
  Later --> PG[Postgres]
  Later --> R2[R2 / S3]
  Later --> Redis[Redis + RQ/arq]
  Later --> Proxy[Scrape proxy]
  Later --> Multi[Second worker host]
```

---

## 9. Doc map

| Diagram need | Doc |
|--------------|-----|
| This overview | `ARCHITECTURE.md` (here) |
| Tables / FKs | [ERD.md](./ERD.md) |
| Time-ordered interactions | [SEQUENCE.md](./SEQUENCE.md) |
| Stack decision | [ADR 0001](../adr/0001-phase1-backend-stack.md) |
| Product scrape contract | [REQUIREMENTS.md](../requirements/REQUIREMENTS.md) |
