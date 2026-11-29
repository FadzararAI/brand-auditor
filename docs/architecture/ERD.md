# SnapBrand — ERD (Phase 1 draft)

**Status:** Draft aligned with [ADR 0001](../adr/0001-phase1-backend-stack.md) (FastAPI + SQLite + local disk + Resend + table-polled worker).  
**Related:** [SEQUENCE.md](./SEQUENCE.md) · [../flows/SYSTEM_FLOW.md](../flows/SYSTEM_FLOW.md) · [../requirements/REQUIREMENTS.md](../requirements/REQUIREMENTS.md)

Guest checkout Phase 1: no `User` / account tables required. Guest identity is **email on Order**.

---

## 1. Entity-relationship diagram

```mermaid
erDiagram
  PLATFORM_SKU ||--o{ ORDER_ITEM : "priced as"
  ORDER ||--|{ ORDER_ITEM : contains
  ORDER ||--o| PAYMENT : "paid via"
  ORDER ||--o{ EMAIL_EVENT : "notifies"
  ORDER_ITEM ||--o| AUDIT_JOB : "runs"
  AUDIT_JOB ||--o{ ARTIFACT : "produces"
  AUDIT_JOB ||--o{ SCRAPE_SNAPSHOT : "may persist"

  PLATFORM_SKU {
    string id PK "youtube|tiktok|threads|x|facebook|instagram"
    string name
    int price_idr "same list price Phase 1"
    boolean active
  }

  ORDER {
    uuid id PK
    string guest_email
    string status "pending_payment|paid|processing|ready|partial_failed|failed"
    string currency "IDR"
    int total_idr
    string midtrans_order_id UK
    timestamptz created_at
    timestamptz paid_at
  }

  ORDER_ITEM {
    uuid id PK
    uuid order_id FK
    string platform_sku_id FK
    string profile_url
    string profile_check_status "ok|private|unreachable"
    int profile_post_count_hint "nullable soft signal"
    string status "pending|queued|running|succeeded|failed"
    string fail_reason "nullable"
  }

  PAYMENT {
    uuid id PK
    uuid order_id FK
    string provider "midtrans"
    string provider_txn_id
    string method "qris|card|ewallet|bank|other"
    string status "pending|settlement|deny|expire|cancel"
    int amount_idr
    jsonb raw_webhook "nullable audit"
    timestamptz updated_at
  }

  AUDIT_JOB {
    uuid id PK
    uuid order_item_id FK
    string status "queued|running|succeeded|failed"
    int attempt
    timestamptz started_at
    timestamptz finished_at
    string error_summary "nullable"
    jsonb metrics_meta "methods versions"
  }

  ARTIFACT {
    uuid id PK
    uuid audit_job_id FK
    string kind "pdf|xlsx"
    string storage_backend "local|r2"
    string storage_key
    string content_type
    bigint bytes
    timestamptz created_at
  }

  SCRAPE_SNAPSHOT {
    uuid id PK
    uuid audit_job_id FK
    string kind "profile|posts|comments|raw"
    string storage_key "optional raw JSON"
    jsonb payload "or null if file-only"
    timestamptz created_at
  }

  EMAIL_EVENT {
    uuid id PK
    uuid order_id FK
    string kind "receipt|report_ready"
    string to_email
    string provider_message_id "nullable"
    string status "queued|sent|failed"
    timestamptz sent_at
  }
```

---

## 2. Status machines (short)

### Order.status

`pending_payment` → `paid` → `processing` → `ready`  
Branches: `partial_failed` (some items failed), `failed` (payment never settled / order abandoned).

### OrderItem.status

`pending` → `queued` → `running` → `succeeded` | `failed`

### Payment.status

Align with Midtrans notification statuses; only `settlement` (or equivalent success) creates paid Order + enqueues jobs.

---

## 3. What is *not* stored (Phase 1)

| Omitted | Why |
|---------|-----|
| User / password | Guest checkout |
| Cart table | Cart in browser localStorage |
| Download tokens | Artifacts attached to email (not link portal) |
| Full Midtrans UI session | Snap handles checkout UI |

---

## 4. Storage (Phase 1 launch)

- **DB:** SQLite WAL (`./data/snapbrand.db`); migrate to Postgres later if needed.  
- **Files:** local disk under `./data/artifacts/…`; `Artifact.storage_key` = relative path.  
- **Raw scrape JSON:** `./data/scrapes/{job_id}/…` with **14-day TTL** cleanup.  
- **Email:** Resend reads artifact files from disk when sending report-ready.
