# SnapBrand

Private product layer on top of the social scrapers:

- [socmeta](https://github.com/FadzararAI/socmeta) — Post Extract + Comment Threads
- [socfeed](https://github.com/FadzararAI/socfeed) — Profile Feeds + Keyword / Hashtag Discovery (ongoing)

## Intent

Website for customers to buy social media brand audits by platform, submit public profile URLs at guest checkout, and pay through Midtrans Snap. Each completed audit is delivered by email as a **PDF performance assessment with growth recommendations**, accompanied by an Excel workbook containing the supporting profile, post, and comment data.

## Stage-1 documentation & design

Start here: **[docs/README.md](docs/README.md)** · visual tokens: **[DESIGN.md](DESIGN.md)** · product notes: **[PRODUCT.md](PRODUCT.md)**

| Area | Path |
|------|------|
| Metrics justification | [docs/requirements/METRICS_JUSTIFICATION.md](docs/requirements/METRICS_JUSTIFICATION.md) |
| Requirements handoff | [docs/requirements/REQUIREMENTS.md](docs/requirements/REQUIREMENTS.md) |
| User / system flows | [docs/flows/](docs/flows/) |
| Sitemap + page IA | [docs/ia/SITEMAP.md](docs/ia/SITEMAP.md) |
| Full architecture | [docs/architecture/ARCHITECTURE.md](docs/architecture/ARCHITECTURE.md) |
| FigCraft wireframes | [docs/ia/brand-auditor-wireframes.figcraft](docs/ia/brand-auditor-wireframes.figcraft) (port **7979**) |

The FigCraft file includes **Wireframes** for the information architecture and **UI Design · Desktop & Mobile** for the designed purchase flow and sample PDF report preview.

## Setup (scaffold CLI)

```bash
python -m venv .venv
.\.venv\Scripts\activate
pip install -e .
# local scrapers while iterating:
pip install -e ../socmeta -e ../socfeed
```

## Status

Stage-1: documentation + IA complete. Scrapers remain in socmeta / socfeed; this repo will own brand workflows, storage, and reporting next.
