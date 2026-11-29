# Requirements handoff — Digital Strategist → Developer

**From:** Digital Strategist  
**To:** Developer (stage-1 SnapBrand)  
**Depends on:** [METRICS_JUSTIFICATION.md](./METRICS_JUSTIFICATION.md)  
**Date:** 2026-11-28

Implement reporting and scrape contracts exactly as below. Do not invent alternate impressions/reach math without updating the justification doc first.

---

## 1. Product unit

One paid **Order** contains one or more **Platform Line Items** (YouTube, TikTok, Threads, X, Facebook, Instagram). Each item has a public **Profile URL**, an audit job, and, on success, a PDF report with a supporting Excel workbook.

- Checkout: **guest** with email + profile URLs (Phase 2: mandatory account).
- Pay: **Midtrans Snap** after Checkout.
- Deliverable: **a PDF brand audit and supporting XLSX workbook per successful platform**, attached to one report-ready email.
- Pricing: **same list price** per platform SKU.

---

## 2. Scrape scope per platform

For each Profile URL on an ordered platform:

1. **Profile** — username, display name, followers, profile URL, platform.
2. **Posts** — up to **20** of the most recent public posts.
3. **Comments** — available public top-level comments on those posts. Replies can be added later.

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

## 5. Report and data deliverables

### PDF brand audit

- Identify the brand profile, platform, audit date, and scope, including how many recent posts and comments were available for review.
- Assess performance using the public profile, recent content, available engagement metrics, and recurring themes in comments. Explain what is working and what could improve.
- Recommend practical steps to grow on that platform. Tie each recommendation to a specific finding and cite supporting posts where useful.
- Label estimates when used and explain gaps in coverage. Limit conclusions to what the reviewed public data can support.

### Supporting XLSX workbook

### Sheet `Profile`

One row (this file is already scoped to one platform).

Suggested columns: `order_id`, `platform`, `profile_url`, `username`, `display_name`, `followers`, `posts_scraped`, `scrape_status`, `scraped_at`.

### Sheet `Posts`

Up to 20 rows for that platform.

Suggested columns: `order_id`, `platform`, `post_url`, `post_id`, `post_date`, `caption`, `likes`, `comments`, `shares`, `reposts`, `bookmarks`, `views`, `total_engagement`, `impressions`, `impressions_method`, `reach`, `reach_method`, `estimate_note`, `status`.

### Sheet `Comments`

One row per comment.

Suggested columns: `order_id`, `platform`, `post_url`, `comment_date`, `comment_username`, `comment_text`, `comment_likes` (if any).

---

## 6. Customer-facing rules for Developer UX copy

- Label estimated impressions/reach as **estimates**, never “Insights”.
- Phase 1 delivery: email the **PDF audit and supporting XLSX workbook** for each successful platform. Note any unsuccessful platform audits in the same email.
- Guest checkout: collect email and profile URLs. Block private or unreachable profiles before payment. If the internal check finds fewer than 20 public posts, allow checkout and use a general warning about limited activity.
- Describe the assessment, growth recommendations, and deliverables in customer-facing copy. Keep collection limits and internal methods in the implementation documentation.
- Reserve Login/Register for Phase 2.

---

## 7. Out of scope (stage-1)

- Keyword / hashtag Discovery  
- Follower history (1 / 3 / 6 months)  
- Mandatory accounts  
- In-app results / progress UI (email delivery only)

---

## 8. Acceptance for reporting logic

Developer has met Strategist requirements when:

1. Views → impressions path works.  
2. IG static without views uses tier tables + method columns.  
3. Reach is **not** hardcoded to 75%/80% of impressions.  
4. The PDF covers performance and recommends growth steps supported by evidence from the public audit.
5. The supporting XLSX has Profile, Posts, and Comments sheets with the fields above.
6. The report-ready email includes both attachments for each successful platform and explains any failed items.
