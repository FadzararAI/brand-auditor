# Requirements handoff — Digital Strategist → Developer

**From:** Digital Strategist  
**To:** Developer (stage-1 brand-auditor)  
**Depends on:** [METRICS_JUSTIFICATION.md](./METRICS_JUSTIFICATION.md)  
**Date:** 2026-11-28

Implement reporting and scrape contracts exactly as below. Do not invent alternate impressions/reach math without updating the justification doc first.

---

## 1. Product unit

One paid **Order** → one or more **Platform Line Items** (YouTube, TikTok, Threads, X, Facebook, Instagram) → customer submits a **Profile URL** per purchased platform → scrape job → **XLSX** artifact (3 sheets).

- Checkout: **guest** with email (Phase 2: mandatory account).
- Deliverable now: **XLSX download**. PDF interpretive report is Phase 2 only.

---

## 2. Scrape scope per platform

For each Profile URL on an ordered platform:

1. **Profile** — username, display name, followers, profile URL, platform.
2. **Posts** — most recent **20** public posts.
3. **Comments** — public comments from those 20 posts (top-level; replies optional later).

Use existing scrapers:

- Profile + recent posts list: **socfeed**
- Per-post enrich (full metrics) + comments: **socmeta**

---

## 3. Post metrics (raw)

Capture when the platform publishes them:

| Field | Notes |
|-------|--------|
| `url`, `id`, `post_date`, `caption` | Required when post exists |
| `likes`, `comments` | Counts |
| `shares` | TikTok, Facebook, Threads when present |
| `reposts` | X, Threads when present |
| `bookmarks` | TikTok saves, X bookmarks when present |
| `views` | When published (video/reel surfaces). Often **missing** on IG static/image |

### Platform expectation matrix

| Platform | likes | comments | shares | reposts | bookmarks | views (typical) |
|----------|:-----:|:--------:|:------:|:-------:|:---------:|:----------------:|
| YouTube | ✓ | ✓ | — | — | — | ✓ |
| TikTok | ✓ | ✓ | ✓ | — | ✓ (saves) | ✓ |
| Threads | ✓ | ✓ | ✓ | ✓ | — | partial / often missing |
| X | ✓ | ✓ | — | ✓ | ✓ | ✓ |
| Facebook | ✓ | ✓ | ✓ | — | — | ✓ (video/reel); thinner on text |
| Instagram | ✓ | ✓ | — | — | — | ✓ reels; **often missing on static/carousel** |

---

## 4. Derived fields (must implement)

### 4.1 Total engagement

```
total_engagement = (likes or 0) + (comments or 0) + (shares or 0) + (reposts or 0) + (bookmarks or 0)
```

Keep raw nulls in their columns; only coerce to 0 inside the sum.

### 4.2 Impressions & reach

Follow [METRICS_JUSTIFICATION.md](./METRICS_JUSTIFICATION.md) §8:

| Case | impressions | impressions_method | reach | reach_method |
|------|-------------|--------------------|-------|--------------|
| `views` present (default video) | `views` | `views` | `round(views / 2.8)` | `ratio_of_impressions` |
| TikTok `views` present | `views` | `views` | `views` | `equated_to_views` |
| IG/FB static, no views, followers known | `round(followers × tier_imp)` | `estimated_followers_tier` | `round(followers × tier_reach)` | `estimated_followers_tier` |
| Else | empty | `unavailable` | empty | `unavailable` |

**Tier tables (IG/FB Posts):**

| Tier | Followers | Imp / follower | Reach / follower |
|------|-----------|----------------|------------------|
| Pico | &lt; 1_000 | 0.76 | 0.24 |
| Nano | 1_000–9_999 | 0.36 | 0.13 |
| Micro | 10_000–99_999 | 0.18 | 0.06 |
| Mid | 100_000–499_999 | 0.11 | 0.03 |
| Mega | ≥ 500_000 | 0.05 | 0.03 |

Enforce `reach = min(reach, impressions)` when both are numeric.

`estimate_note`: short string, e.g. `See METRICS_JUSTIFICATION.md v2026-11-28`.

**Rejected for implementation:** flat 3% of followers; global `reach = 0.75|0.80 × impressions`.

---

## 5. XLSX contract (3 sheets)

### Sheet `Profile`

One row per scraped platform on the order.

Suggested columns: `order_id`, `platform`, `profile_url`, `username`, `display_name`, `followers`, `posts_scraped`, `scrape_status`, `scraped_at`.

### Sheet `Posts`

Up to 20 rows × platforms.

Suggested columns: `order_id`, `platform`, `post_url`, `post_id`, `post_date`, `caption`, `likes`, `comments`, `shares`, `reposts`, `bookmarks`, `views`, `total_engagement`, `impressions`, `impressions_method`, `reach`, `reach_method`, `estimate_note`, `status`.

### Sheet `Comments`

One row per comment.

Suggested columns: `order_id`, `platform`, `post_url`, `comment_date`, `comment_username`, `comment_text`, `comment_likes` (if any).

---

## 6. Customer-facing rules for Developer UX copy

- Label estimated impressions/reach as **estimates**, never “Insights”.
- Results page Phase 1: **Download XLSX** primary; “PDF report — coming later” secondary.
- Guest checkout: collect email for delivery; reserve Login/Register for Phase 2.

---

## 7. Out of scope (stage-1)

- Keyword / hashtag Discovery  
- Follower history (1 / 3 / 6 months)  
- PDF narrative strategies  
- Mandatory accounts  
- Payment-provider choice (abstract “PaymentProvider” is enough for flow docs)

---

## 8. Acceptance for reporting logic

Developer has met Strategist requirements when:

1. Views → impressions path works.  
2. IG static without views uses tier tables + method columns.  
3. Reach is **not** hardcoded to 75%/80% of impressions.  
4. XLSX has Profile / Posts / Comments sheets with the fields above.
