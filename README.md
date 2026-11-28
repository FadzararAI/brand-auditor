# brand-auditor

Private product layer on top of the social scrapers:

- [socmeta](https://github.com/FadzararAI/socmeta) — Post Extract + Comment Threads
- [socfeed](https://github.com/FadzararAI/socfeed) — Profile Feeds + Keyword / Hashtag Discovery (ongoing)

## Intent

Website for customers to buy per-platform brand audits, submit Profile URLs after guest checkout, and download an XLSX (Profile / Posts / Comments) for later strategy/PDF work.

## Stage-1 documentation & design

Start here: **[docs/README.md](docs/README.md)** · visual tokens: **[DESIGN.md](DESIGN.md)**

- Strategist: metrics justification + requirements handoff  
- Developer: user/system flows + sitemap  
- FigCraft: port **7979**, [docs/ia/brand-auditor-wireframes.figcraft](docs/ia/brand-auditor-wireframes.figcraft)  
  - page **Wireframes Complete** = greyscale IA (front page, products, cart, checkout, …)  
  - page **UI Design** = colored mockups ([DESIGN.md](DESIGN.md))

## Setup (scaffold CLI)

```bash
python -m venv .venv
.\.venv\Scripts\activate
pip install -e .
# local scrapers while iterating:
pip install -e ../socmeta -e ../socfeed
```

## Status

Stage-1: documentation + IA. Scrapers remain in socmeta / socfeed; this repo will own brand workflows, storage, and reporting next.
