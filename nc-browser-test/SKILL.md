---
name: nc-browser-test
description: Test a NetCourier change by hand in Claude Desktop's built-in browser against ncdev1 (back office and client portal), using few screenshots, and report pass or fail. Use when asked to test, check, verify or retest a screen, ticket or fix in the browser. For repeatable Cypress specs use ncdev1-cypress.
---

# Browser testing on ncdev1

Needs the `mcp__Claude_Browser__*` tools. If they are missing, say so and offer `ncdev1-cypress`.

## Pages (http://ncdev1.nc.local:12001)
| Screen | Path |
|---|---|
| Back office entry | `/app` (plain `/` returns 503) |
| BO job | `/netcourier-data/booking-ng/<jobId>` |
| BO reports and exports | `/netcourier-data/exporter/JOBREPORT`, `/JOBTRACK`, `/POD` |
| Portal address manager | `/online/portal/addressmanager` |
| Portal Controller | `/online/portal/controller/outbound`, `/inbound` |
| Portal booking | `/online/portal/booking/product/01` |
| Portal job report, job import | `/online/portal/jobreport`, `/online/portal/import/job` |
| Old portal equivalents | `/online/jobreport`, `/online/import/job`, `/online/booking/product/01` |

## Rules
- Test only on ncdev1 unless the user names another site.
- The user signs in. If a login page appears, open it, ask them to sign in, and wait. Never type, read or ask for credentials.
- Test only the screen or ticket asked for. Note other problems; do not chase or fix them.
- Ask before changing shared settings, profiles, countries, zones or database rows, and before anything that could email, print or call a live supplier.
- Do not restart apps, publish the theme or run Maven unless asked.

## 1. Plan
Read the ticket or diff. List the cases in a few lines: main path, one failure, one edge case, and existing behaviour that must not change. Check whether both BO and CP, and both old and new portal screens, are affected.

## 2. Make sure the new code is loaded
- **JS and CSS** are live, but the browser caches them for days at the same URL. Refetch the changed file with `cache: 'reload'`, reload the page, then confirm the new code is in it.
- **Templates, Java and message files** need an app restart. If one changed, ask whether the app was restarted.
- **Theme** changes come from the CDN and need publishing. To preview one, inject the rule after the theme stylesheet and say it was only a preview.

Do not report a failure until this is confirmed.

## 3. Test cheaply
Screenshots are the main cost, so choose in this order:
1. `find` to locate elements, `get_page_text` to read a page.
2. `javascript_tool` returning only the values needed: text, counts, classes, computed styles. Never return whole HTML.
3. `read_network_requests` and `read_console_messages`, filtered, for save and load problems.
4. A screenshot only to judge layout, for the final evidence, or when the other checks disagree. Zoom to the area instead of repeating full pages.

Use real clicks and typing for the behaviour under test. JavaScript is for reading results; a value set by script does not prove the screen works. Wait for a visible result, not a fixed time. Batch steps when no decision is needed between them.

## 4. Check
- The value on screen matches what was saved: reload, then look again.
- No new console errors or failed requests.
- **When layout changed:** light and dark mode, mobile width, both portal menu layouts, and Arabic if direction matters. Restore the original settings afterwards.
- **Lists:** sort, filter, page 2, empty result, and a name containing `&`.
- **Forms:** required fields, cancel, save, edit again, keyboard focus.
- **Reports:** screen, CSV and PDF agree, and an existing saved report still opens.
- **Dates:** the ncdev1 server may run in a different time zone from the tenant. Check that before calling a time wrong.

## 5. Test data
Create only what is needed, with the ticket number in the name. Keep a list of what was created or changed. Archive it if the user wants it removed.

## 6. When something fails
Repeat it once. Then decide: stale file, missing restart, test data, existing behaviour, or a real bug. Compare with master's code before blaming the change. Give the root cause before suggesting a fix.

## Report
Result first, then one line per case: case, pass / fail / not run, evidence. Then failures with cause, what was not tested, and data left on ncdev1. If the user has a QA workbook, ask before editing it.
