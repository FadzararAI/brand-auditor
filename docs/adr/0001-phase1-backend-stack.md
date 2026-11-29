# ADR 0001 — Phase 1 backend stack (single VPS)

**Status:** Accepted  
**Date:** 2026-11-29

## Context

SnapBrand Phase 1 needs: Midtrans pay → background audit (socfeed/socmeta) → PDF+XLSX → email. One simple VPS; minimize moving parts for first launch.

## Decision

| Concern | Choice | Notes |
|---------|--------|--------|
| API | **FastAPI** (Python) | Same language as socfeed/socmeta |
| Worker | **Separate process** on same VPS; **poll `audit_jobs` table** | No Redis required for v1 |
| DB | **SQLite (WAL)** for first launch | Lighter than Postgres on one box; upgrade path → Postgres |
| Files | **Local disk** (`./data/artifacts/…`) even in “prod” v1 | R2/S3 later |
| Raw scrape JSON | Local disk, **14-day TTL** (cron/cleanup) | Not emailed |
| Email | **Resend** (simple API + attachments) | From/reply-to support@… |
| PDF | **HTML → PDF** (WeasyPrint preferred; Playwright fallback) | Template-driven |
| Proxy | **Not in v1** | Add when platforms block |
| Pay | **Midtrans Snap** webhook → mark paid → enqueue jobs | |

### Optimal layout on one VPS

```text
snapbrand-api   (uvicorn FastAPI)     :8000
snapbrand-worker (python -m …worker)  polls DB for queued jobs
Caddy/nginx     TLS + static frontend
./data/
  snapbrand.db
  artifacts/{order_id}/{item_id}/report.pdf
  artifacts/{order_id}/{item_id}/data.xlsx
  scrapes/{job_id}/*.json   (TTL 14d)
```

Worker loop: `SELECT … FOR UPDATE SKIP LOCKED` equivalent on SQLite via `BEGIN IMMEDIATE` + status flip `queued→running`, run socfeed/socmeta, write files, mark succeeded/failed, when all items terminal send report-ready email.

### Why not Redis/Celery yet

Extra daemon + ops. Table-backed queue is enough at low order volume. Add **RQ + Redis** (or arq) when job volume or multi-worker scale needs it.

### Why SQLite not Postgres for launch

One writer-friendly WAL DB, zero managed DB cost, backups = copy file. Move to **Postgres** when you need concurrent writers, external backups, or a second app server.

## Consequences

- Back up `./data` (DB + artifacts) as part of VPS snapshots.
- Attachment email size grows with platforms per order — keep soft cap (e.g. 6 SKUs max already).
- Local disk means vertical disk growth; plan R2 migration before retention becomes painful.
