# brand-auditor

## Purpose

Customers buy per-platform social audits, submit public Profile URLs after guest checkout, and receive an XLSX of profile, recent posts, and comments for brand performance review. A PDF strategy report is planned later.

## Users

- Primary: brand owners, marketers, and agencies who need a structured public social snapshot without connecting Insights accounts.
- Situation: evaluating presence on YouTube, TikTok, Threads, X, Facebook, and/or Instagram before planning next actions.

## Jobs

- Choose one or more platform packages and pay as guest (email required).
- Submit brand Profile URLs for purchased platforms.
- Download XLSX (Profile / Posts / Comments) with engagement and justified impressions/reach fields.

## Mechanism

Public scrapers (socfeed + socmeta) collect profile, ~20 posts, and comments. Derived metrics follow `docs/requirements/METRICS_JUSTIFICATION.md`.

## Constraints

- No login required for Phase 1 checkout (accounts reserved for Phase 2).
- Estimates for missing Instagram static views must be labeled, never presented as native Insights.
- Stack for the website is **undecided** (delegated until engineering phase).

## Platform

web

## Assumptions (inferred from product brief)

- Guest email is enough to deliver the artifact.
- One Order can include multiple platforms as cart line items.
- Phase 2 adds mandatory accounts and PDF narrative reports.
