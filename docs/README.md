# SnapBrand — stage-1 documentation

Planning and IA only. Payment, audit workers, and report generation are implementation work.

## Documents

| Doc | Owner | Purpose |
|-----|--------|---------|
| [requirements/METRICS_JUSTIFICATION.md](./requirements/METRICS_JUSTIFICATION.md) | Digital Strategist | Why tiered IG static impressions; why not 75%/80% reach |
| [requirements/REQUIREMENTS.md](./requirements/REQUIREMENTS.md) | Digital Strategist → Developer | Public data, derived metrics, PDF audit and supporting XLSX |
| [flows/USER_FLOW.md](./flows/USER_FLOW.md) | Developer | Customer journey + sequence |
| [flows/SYSTEM_FLOW.md](./flows/SYSTEM_FLOW.md) | Developer | Order → Midtrans → data collection → audit → email |
| [architecture/ARCHITECTURE.md](./architecture/ARCHITECTURE.md) | Developer | Full architecture diagrams (context → deploy) |
| [architecture/ERD.md](./architecture/ERD.md) | Developer | Phase 1 data model |
| [architecture/SEQUENCE.md](./architecture/SEQUENCE.md) | Developer | Backend flows (GitHub-friendly flowcharts) |
| [adr/0001-phase1-backend-stack.md](./adr/0001-phase1-backend-stack.md) | Developer | FastAPI + SQLite + local disk + Resend |
| [../GLOSSARY.md](../GLOSSARY.md) | Shared | Domain terms |
| [ia/SITEMAP.md](./ia/SITEMAP.md) | UI/UX | IA index + FigCraft Wireframes page |
| [ia/sitemaps/](./ia/sitemaps/) | UI/UX | Home, About, Contact, Products, Checkout |
| [ia/UX_RESEARCH.md](./ia/UX_RESEARCH.md) | UI/UX | UX laws + references |
| [ia/FIGCRAFT.md](./ia/FIGCRAFT.md) | UI/UX | FigCraft working rules |
| [brand/COPY.md](./brand/COPY.md) | Brand Writer | Short product copy EN/ID |
| [../DESIGN.md](../DESIGN.md) | Design | Color, type, layout tokens |
| [../PRODUCT.md](../PRODUCT.md) | Product | Jobs, constraints, assumptions |

## Decisions (Phase 1)

- Guest checkout: email + profile URLs per ordered platform (six SKUs)
- Pre-pay: block private or unreachable profiles. Fewer than 20 public posts warrants a warning and checkout can continue.
- Pay: Midtrans Snap after Checkout (method wireframes = IA reference)
- Same list price per platform SKU (`Rp xxx.xxx` until set)
- Deliverable: **one PDF brand audit and one supporting Excel workbook per successful platform**, emailed after all jobs finish.
- Two emails: receipt after pay · report-ready with attachments
- Cart: localStorage; clear after successful pay
- No in-app progress/results UI in Phase 1
- Accounts and order history are Phase 2.
- Impressions/reach: see METRICS_JUSTIFICATION (not flat 3%; not fixed 80% reach)
- Desktop + Mobile (390) wireframes; EN IA labels (ID site duplicate later)

## FigCraft

File: [ia/brand-auditor-wireframes.figcraft](./ia/brand-auditor-wireframes.figcraft) · control port **7979**
