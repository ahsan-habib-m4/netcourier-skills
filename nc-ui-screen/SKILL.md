---
name: nc-ui-screen
description: Build, change or review a NetCourier v2 screen (back office v2 in netcourier-data, client portal in netcourier-online) with the metafour-ui-v2 theme, Thymeleaf, Bootstrap 5.3, jQuery and DataTables. Use for any UI, layout, modal, table, form, SCSS or label change on these screens. Not for legacy screens (span6, control-group) or mafv2 (React).
---

# NetCourier v2 screens

## Where things live
| | Back office (BO) | Client portal (CP) |
|---|---|---|
| Repo | netcourier-data | netcourier-online |
| Pages | `WEB-INF/pages/v2/` | `WEB-INF/pages/portal/` |
| Fragments | `pages/v2/fragments/` | `pages/portal/fragments/` |
| Stylesheet | `metafour-ui-bo.<code>` | `metafour-ui-cp.<code>` |

The theme is `metafour-ui-v2/Admin` (Bootstrap 5.3 on Hyper creative), loaded from the CDN. `Hyper/` and `Docs/` are legacy and not built.

## Before coding
1. Open a similar v2 screen in the same app and copy its structure. For a portal list screen, start from `pages/portal/addresses/addressmanager/address.html`.
2. Look for an existing fragment, theme class or JS helper before writing one.
3. Change only what was asked. Do not restyle headers, padding or nearby elements.

## Where styling goes, in this order
1. Bootstrap utilities in the template.
2. An existing theme class: `form-sections`, `form-section`, `form-section-title`, `form-row-break`, `table-select-tint`.
3. The theme, for anything shared by BO and CP or by several screens. Ask before a theme change nobody requested. Read `Admin/src/assets/scss/README.md` first.
4. Screen CSS, only for what has no utility and belongs to one screen.

Theme SCSS files use CRLF: keep the line endings. A theme change must be published with or before the apps that use it; say so in the report.

## Settled design rules
- **Tables:** `table table-sm table-striped table-hover align-middle w-100`. Selected rows use the theme tint with no blue left bar.
- **Row buttons:** `btn-outline-secondary`. Only delete, archive and cancel use `btn-outline-danger`, or `text-danger` in a More menu.
- **Page buttons:** one primary button per page. Save and Create stay primary in modals.
- **Switches:** Bootstrap `form-check form-switch`, as on the booking screen. Not Hyper `data-switch`.
- **Loading:** `LoadingOverlay.showOn` / `hideOn` in the clicked button, never full screen.
- **Messages:** `showToast`. Use the shared confirmation modal for discard and delete.
- **Accessibility:** every input has a label; keyboard focus is visible and returns to the opener when a modal closes.

## Server and script rules
- All visible text comes from message keys. Add en, de and ar in the app's `WEB-INF/messages`.
- Include the CSRF field in forms, as existing forms do.
- Escape user data put into HTML by script. Check whether the server already encoded it, to avoid showing `&amp;`.
- Resource URLs use `__${release_version}__`.
- If the same form exists in BO and CP, check whether both need the change.

## Verify
- Theme compile, from `metafour-ui-v2/Admin`, for both `cp.m4` and `bo.m4`: `./node_modules/.bin/sass --load-path=node_modules --load-path=. --quiet-deps src/assets/scss/brand/metafour-ui-cp.m4.scss <scratch>/out.css`
- Light and dark mode, mobile width, and Arabic (RTL) when layout changed.
- Portal: both the left-menu and top-menu layouts.
- Templates need an ncdev1 restart. JS and CSS are live but cached for days: hard reload first.

Leave changes uncommitted and add no explanatory comments. Report files changed per repo, what was checked, what was not, and any release order.
