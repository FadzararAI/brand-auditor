# Metrics justification — impressions & reach

**Role:** Digital Strategist → Developer  
**Product:** SnapBrand Phase 1 PDF brand audit and supporting XLSX
**Version:** 2026-11-28  
**Status:** Chosen for implementation

---

## 1. Definitions

| Term | Meaning |
|------|---------|
| Impressions | Total times a post was displayed (repeat views count again) |
| Reach | Unique accounts that saw the post at least once |
| Views | Platform-reported play/display count when published (used as impressions when present) |
| Frequency | `impressions / reach` (average displays per unique account) |
| Estimate | Derived number when the platform does not publish views/reach for this post |

Rule: `reach ≤ impressions`. If a formula breaks that, it is invalid.

---

## 2. When we do **not** estimate

If the scraper returns a numeric `views` (or equivalent play count):

- `impressions = views`
- `impressions_method = views`

This covers YouTube, TikTok, Reels/video surfaces, and any IG media that exposes views publicly.

---

## 3. Problem: Instagram static / image / carousel

Logged-out (and often public) Instagram **image and carousel** posts typically expose likes and comments, **not** views. Phase 1 uses impressions-like fields for rollups and for the PDF performance assessment, with estimates clearly labeled.

We compared industry practice and rejected “fake precision without a label.”

---

## 4. Impressions candidates (static IG)

| ID | Approach | Verdict |
|----|----------|---------|
| C0 | Leave blank (`unavailable`) | Rejected as the sole approach because it prevents some rollups in the PDF audit. |
| C1 | Flat `followers × 3%` | **Rejected** — folklore “~3% reach”; ignores size and format. Socialinsider-style IG reach rates vary by brand size and have been declining YoY; 3% is not a universal impressions rate |
| C2 | Flat `followers × 15%` | **Rejected** — early one-size rule (e.g. early Roster). Overstates large accounts |
| C3 | Tiered impressions-per-follower by **follower size** for IG/FB **Posts** | **Chosen** — same family of method used by Roster after they moved off flat 15%; matches organic decay as accounts grow |
| C4 | ~15% followers ± likes adjustment (LoudCrowd-style) | Deferred — useful refinement later when we validate against Insights; adds complexity without a published closed-form table we can copy exactly |
| C5 | likes × constant only | **Rejected** — confuses engagement with distribution |

### Chosen impressions formula (no views)

```
tier = bucket(followers)
impressions = round(followers × IMPRESSIONS_PER_FOLLOWER[tier])
impressions_method = estimated_followers_tier
```

**IG / FB feed Posts — impressions per follower** (Roster published medians):

| Follower tier | Impressions / follower |
|---------------|------------------------|
| Pico (&lt;1k) | 0.76 |
| Nano (1k–10k) | 0.36 |
| Micro (10k–100k) | 0.18 |
| Mid-tier (100k–500k) | 0.11 |
| Mega (500k+) | 0.05 |

**Why not 3%?**  
3% sits near some **reach-rate** headlines for mid/large brands, not a stable **impressions** rate for all static posts. Pico/nano accounts often see far higher organic distribution %; mega accounts far lower. A flat 3% systematically mis-audits both ends.

**Why tiered posts table (not Reels/Stories)?**  
Static image/carousel maps to **Posts**, not Reels. Reels rows in the same research set show different ratios (often higher uniqueness / different impressions-per-follower). Using Reels rates for a photo would overstate.

**Transparency:** every estimated row must set `impressions_method` and an `estimate_note`. Never present as Meta Insights.

**Source:** [Roster — Reach and impression estimates](https://docs.getroster.com/reach-and-impression-estimates)  
**Supporting context:** [LoudCrowd IG impressions](https://help.loudcrowd.com/en/articles/11370284-how-loudcrowd-calculates-instagram-impressions); [Socialinsider reach stats](https://www.socialinsider.io/blog/social-media-reach/).

---

## 5. Reach candidates (75% vs 80% vs evidence)

| ID | Formula | Verdict |
|----|---------|---------|
| R1 | `reach = 0.80 × impressions` | **Rejected as default** — implies frequency ≈ 1.25; too unique-heavy for typical feed posts |
| R2 | `reach = 0.75 × impressions` | **Rejected as default** — frequency ≈ 1.33; same family of problem |
| R3 | `reach = 0.50 × impressions` | Acceptable only as a coarse views→reach bridge; not best when we already have tier reach rates |
| R4 | `reach = impressions / ~2.8` (~36%) using feed IPR | Consistent with Roster **impressions-per-reach ~2.5–3.1** for IG/FB Posts, but stacks on estimated impressions |
| R5 | Estimate reach from **reach-per-follower tier** (same table family) | **Chosen when impressions were estimated** |
| R6 | Split: views platforms vs estimated IG static | **Chosen overall policy** |

### Why 75% / 80% fail as universal rules

- By definition, `reach / impressions = 1 / frequency`.
- 80% ⇒ frequency 1.25; 75% ⇒ frequency 1.33.
- Industry commentary on a “healthy” reach-to-impressions band often cites roughly **40–60%** reach/impressions (higher repeat exposure) — see [Later — Reach vs impressions](https://later.com/blog/reach-vs-impressions/).
- Roster’s IG/FB **Posts** column **Impressions per Reach ≈ 2.53–3.12** ⇒ reach is about **32–40% of impressions**, not 75–80%.
- 75–80% is closer to **low-frequency** surfaces (Stories-like single pass in Roster’s table: IPR ≈ 1.05–1.16) than to feed posts.

So for SnapBrand: **do not ship “reach = 80% of impressions”** (or 75%) as the global rule. It understates frequency on feed content and overstates unique reach.

### Chosen reach formulas

**A. Impressions came from real views**

```
reach = round(impressions / FREQUENCY_FEED)
reach_method = ratio_of_impressions
```

Use `FREQUENCY_FEED = 2.8` (mid of Roster Posts IPR ~2.5–3.1)  
⇒ `reach ≈ 0.357 × impressions` (~36%), **not** 75/80%.

Exception — TikTok (and similar view-only surfaces with no unique reach): follow industry practice of setting `reach = impressions`, `reach_method = equated_to_views`, with a sheet note that the platform does not publish unique reach (Roster documents this for TikTok).

**B. Impressions were estimated for IG/FB static (C3)**

Do **not** do `0.8 × estimated_impressions` (double estimation). Use the same research table’s **reach per follower**:

| Follower tier | Reach / follower |
|---------------|------------------|
| Pico (&lt;1k) | 0.24 |
| Nano (1k–10k) | 0.13 |
| Micro (10k–100k) | 0.06 |
| Mid-tier (100k–500k) | 0.03 |
| Mega (500k+) | 0.03 |

```
reach = round(followers × REACH_PER_FOLLOWER[tier])
reach_method = estimated_followers_tier
```

Then enforce `reach = min(reach, impressions)` if rounding ever inverts the pair.

---

## 6. Worked examples

**Example 1 — IG static, 25,000 followers (Micro)**  
- impressions = round(25000 × 0.18) = **4,500** (`estimated_followers_tier`)  
- reach = round(25000 × 0.06) = **1,500** (`estimated_followers_tier`)  
- implied frequency = 4500/1500 = 3.0 (aligned with Posts IPR)

Vs flat 3% impressions = 750 (undercounts micro feed distribution in this table).  
Vs reach = 80% of 4500 = 3,600 (overstates unique reach vs table).

**Example 2 — TikTok video, 12,000 views**  
- impressions = 12,000 (`views`)  
- reach = 12,000 (`equated_to_views`) — platform has no unique reach in our model

**Example 3 — YouTube video, 50,000 views**  
- impressions = 50,000 (`views`)  
- reach = round(50000 / 2.8) = **17,857** (`ratio_of_impressions`)

---

## 7. Engagement (unchanged, non-estimated)

```
total_engagement = likes + comments + shares + reposts + bookmarks
```

Treat missing metric fields as `0` for the sum only; still store nulls in raw columns so the sheet shows what the platform omitted.

Engagement is **never** used as a substitute for impressions in stage-1 (C5 rejected).

---

## 8. Decision summary for Developer

| Case | impressions | impressions_method | reach | reach_method |
|------|-------------|--------------------|-------|--------------|
| `views` present (most video) | `views` | `views` | `round(views / 2.8)` | `ratio_of_impressions` |
| TikTok `views` present | `views` | `views` | `views` | `equated_to_views` |
| IG/FB static, no views | `round(followers × tier_imp)` | `estimated_followers_tier` | `round(followers × tier_reach)` | `estimated_followers_tier` |
| No followers and no views | empty | `unavailable` | empty | `unavailable` |

XLSX Posts sheet must include `impressions_method`, `reach_method`, and `estimate_note` pointing at this document version.

---

## 9. Review triggers

Revisit this justification when:

- Meta exposes public views for static posts more reliably  
- We gain connected Insights samples for calibration (then consider LoudCrowd-style likes adjustment)  
- Roster (or peer) republishes updated tier medians  

Until then, ship the tier tables and method columns above.
