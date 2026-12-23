---
name: nc-feature-design
description: Turn a NetCourier ticket, spec or idea into a short feature design before coding - scope, affected repos, tenants and saved data, API and DDL changes, time zones, release order, rollback, risks and PR breakdown. Use when asked to design, plan, scope, estimate or assess the impact of a NetCourier feature, or to challenge an existing design. Not for small fixes with an obvious single-repo change.
---

# NetCourier feature design

Produce a design the CTO, manager and architect can approve in five minutes. Do not write or change code while designing.

## 1. Understand
1. Read the ticket, its comments and the linked spec. The spec sets the scope: do not add to it.
2. Write the problem in one sentence, who has it, and how success will be measured.
3. List what is unclear. Ask only questions whose answers change the design, together, each with a recommended answer. Mark the rest as assumptions.

## 2. Find the impact in the code
Search every repo; do not rely on memory. Cite `file:line` for each claim about existing behaviour, and say when something was not checked.

- **Existing capability:** is there a service, setting, report column or fragment that already does part of this?
- **Every surface:** back office (old and v2), client portal (old and new), `rs` API, exchange, flow service, exports, PDF, emails, handheld.
- **Shared code:** `models`, `ng` and `api` reach most apps. List the callers of anything changed there.
- **Saved data:** saved reports (merged by position), templates, import formats, stored settings, existing rows with null values.
- **Integrations:** carriers, customer API users, webhooks.

## 3. Decide
Compare at most three options, including the smallest change and doing nothing. Recommend one, with the trade-off it accepts.

Cover each point, or write "no impact" and why:
- **Tenants:** default for existing tenants, and whether a tenant property is needed (pattern: `localtime.enabled`, default off).
- **Data:** DDL in `netcourier/nc_extra_ddy.sql`, safe to run twice, and safe while old code is still running. Backfill size, locks, indexes.
- **API:** additive only. Name any contract change and who uses it.
- **Access:** which users may do this, and where the server checks that the record belongs to their client. Hiding a button is not a check.
- **Time:** for each date, whether it is in the collection, delivery or courier zone.
- **Failure:** duplicate requests, timeouts, partial saves across services, concurrent edits.
- **Performance:** expected rows, queries per request, new joins. Ask for an `EXPLAIN` on large tables.
- **Labels:** en, de and ar.
- **Support:** what is logged (tenant and job ID, no personal data), and how support can tell it is working.

## 4. Plan delivery
- **PRs:** small slices that can each be merged safely, with repo and dependency.
- **Release order:** DDL, then `models`, `ng`, `api`, then the apps. Theme with or before the apps. Confirm the order from the poms.
- **Release branch:** if it must be ported, check that the helpers and columns it needs exist there.
- **Rollback:** how to turn it off, and what happens to data already written.
- **Tests:** unit tests for the rules, plus the manual cases that matter.
- **Estimate:** a range with the assumptions behind it, only if asked. Never invent one without a basis.

## Output
One to two pages:

1. **Summary:** problem, recommendation, main risk
2. **Scope:** in, out
3. **Current behaviour,** with file references
4. **Design:** changes per repo, data, API, settings
5. **Impact:** tenants, saved data, integrations, access, time zones, performance
6. **Delivery:** PRs, release order, rollback, tests
7. **Risks and open questions,** each with an owner or a recommended answer

For a formal document, follow the headings of the existing "Software Design Document" files in `workspace21`, and use the docx skill.

## Before finishing
Argue against the design: what breaks for an existing tenant, what happens if the release stops halfway, and what is the simplest thing that would do. Change the design or record the risk.

Then stop and wait for approval. Do not start coding, create tickets or post to Jira unless asked.
