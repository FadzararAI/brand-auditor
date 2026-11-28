# brand-auditor

Private product layer on top of the social scrapers:

- [socmeta](https://github.com/FadzararAI/socmeta) — Post Extract + Comment Threads
- [socfeed](https://github.com/FadzararAI/socfeed) — Profile Feeds + Keyword / Hashtag Discovery (ongoing)

## Intent

Audit a brand’s public social presence: profiles, recent posts, engagement, comments, and (later) follower snapshots over time.

## Setup

```bash
python -m venv .venv
# Windows
.\.venv\Scripts\activate
pip install -e .
```

Local editable scrapers (recommended while iterating):

```bash
pip install -e ../socmeta -e ../socfeed
# optional TikTok Discovery
pip install -e "../socfeed[search]" && playwright install chromium
```

## Status

Scaffold only. Scrapers live in socmeta / socfeed; this repo will own brand workflows, storage, and reporting.
