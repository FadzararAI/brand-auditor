# SnapBrand

## Purpose

SnapBrand sells social media brand audits. Customers choose a platform, submit a public profile URL at guest checkout, and receive a **PDF audit report** by email. The report assesses how the brand is performing and recommends practical steps to grow. An Excel workbook with the supporting public data accompanies each report.

## Users

- Primary: brand owners, marketers, and agencies who want to understand how a brand is performing on social media and what to improve next.
- Situation: evaluating presence on YouTube, TikTok, Threads, X, Facebook, and/or Instagram before planning next actions.

## Jobs

- Choose one or more platform packages (same list price per SKU) and pay as guest (email required).
- Enter brand Profile URLs for purchased platforms at checkout (pre-pay public/reachable check).
- Receive the PDF audit report and its supporting Excel workbook by email after all purchased audits finish.

## Mechanism

After payment through Midtrans Snap, socfeed and socmeta collect the public profile, up to 20 of its most recent public posts, and available public comments on those posts. The audit assesses profile, content, and engagement patterns, then recommends growth steps based on the findings. Derived metrics follow `docs/requirements/METRICS_JUSTIFICATION.md`.

## Constraints

- No login required for Phase 1 checkout (accounts reserved for Phase 2).
- Estimates for missing Instagram static views must be labeled, never presented as native Insights.
- No in-app progress/results UI in Phase 1 (email delivery only).
- Stack for the website is **undecided** (delegated until engineering phase).

## Platform

web

## Assumptions (inferred from product brief + IA decisions)

- Guest email is enough to deliver the artifacts as attachments.
- One Order can include multiple platform audits. Each successful platform audit gets its own PDF report and supporting XLSX workbook.
- Cart persists in browser localStorage until successful pay.
- Phase 2 adds accounts and order history.
