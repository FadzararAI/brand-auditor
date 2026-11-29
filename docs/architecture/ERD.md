# SnapBrand — ERD (Phase 1 draft)

**Status:** Draft aligned with [ADR 0001](../adr/0001-phase1-backend-stack.md) (FastAPI + SQLite + local disk + Resend + table-polled worker).  
**Related:** [SEQUENCE.md](./SEQUENCE.md) · [../flows/SYSTEM_FLOW.md](../flows/SYSTEM_FLOW.md) · [../requirements/REQUIREMENTS.md](../requirements/REQUIREMENTS.md)

Guest checkout Phase 1: no `User` / account tables required. Guest identity is **email on Order**.

---

## 1. Entity map (flowchart — GitHub-friendly)

```mermaid
flowchart TD
  SKU[PLATFORM_SKU] -->|priced as| ITEM[ORDER_ITEM]
  ORD[ORDER] -->|contains| ITEM
  ORD -->|paid via| PAY[PAYMENT]
  ORD -->|notifies| MAIL[EMAIL_EVENT]
  ITEM -->|runs| JOB[AUDIT_JOB]
  JOB -->|produces| ART[ARTIFACT]
  JOB -->|may persist| SNAP[SCRAPE_SNAPSHOT]
```

## 1b. Entity details (reference table)

| Entity | Key fields |
|--------|------------|
| **PLATFORM_SKU** | id (youtube/tiktok/…), name, price_idr, active |
| **ORDER** | id, guest_email, status, currency, total_idr, midtrans_order_id, created_at, paid_at |
| **ORDER_ITEM** | id, order_id, platform_sku_id, profile_url, profile_check_status, status, fail_reason |
| **PAYMENT** | id, order_id, provider, provider_txn_id, method, status, amount_idr, raw_webhook |
| **AUDIT_JOB** | id, order_item_id, status, attempt, started_at, finished_at, error_summary, metrics_meta |
| **ARTIFACT** | id, audit_job_id, kind pdf\|xlsx, storage_backend, storage_key, content_type, bytes |
| **SCRAPE_SNAPSHOT** | id, audit_job_id, kind, storage_key, payload |
| **EMAIL_EVENT** | id, order_id, kind receipt\|report_ready, to_email, provider_message_id, status, sent_at |

<details>
<summary>Optional Mermaid erDiagram (may not render on all GitHub Mermaid builds)</summary>

```mermaid
erDiagram
  PLATFORM_SKU ||--o{ ORDER_ITEM : prices
  ORDER ||--|{ ORDER_ITEM : contains
  ORDER ||--o| PAYMENT : pays
  ORDER ||--o{ EMAIL_EVENT : notifies
  ORDER_ITEM ||--o| AUDIT_JOB : runs
  AUDIT_JOB ||--o{ ARTIFACT : produces
  AUDIT_JOB ||--o{ SCRAPE_SNAPSHOT : snapshots
```

</details>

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
