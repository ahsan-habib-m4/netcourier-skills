---
name: ncdev1-cypress
description: Run or write NetCourier Cypress UI tests (netcourier-ui-tests) against the local ncdev1 dev box. Use when asked to run UI tests, verify a back office or client portal screen on ncdev1, or add a Cypress spec.
---

# Cypress on ncdev1

Repo: `netcourier-ui-tests`. Specs: `cypress/tests/back-office/<screen>/` and `cypress/tests/client-portal/<screen>/`, with fixtures under the matching `cypress/fixtures/` folder.

## Environment
- `.env` needs `CY_BASE_URL=http://ncdev1.nc.local:12001` and `CY_LOGIN_PATH=/app`. Plain `/` returns 503 from haproxy.
- Back office is `/app` (screens under `/netcourier-data/`), client portal is `/online`, REST is `/netcourier-rs`.
- Credentials are in `cypress.env.json`. Never open, print or commit it or `.env`. If login fails, ask the user to check them.
- Never point a run at a host other than ncdev1 without asking.

## Before running
1. Check the site is up: `curl -s -o /dev/null -w '%{http_code}' http://ncdev1.nc.local:12001/app`. A redirect or 200 is fine. On 5xx, stop and report.
2. Read the spec. If it creates, edits or deletes data, say what it changes.
3. After each run, `uploadReports` sends reports to S3 when `CY_AWS_S3_BUCKET` is set. For local runs, prefix the command with `CY_AWS_S3_BUCKET=` to turn that off, unless the user wants the upload.

## Run
`CY_AWS_S3_BUCKET= npx cypress run --spec "<spec>" --browser electron`

Run only the relevant specs first. `testIsolation` is off, so tests in a spec share state: run the whole spec, not one test from the middle.

## On failure
1. Read the error and the screenshot in `cypress/screenshots`.
2. Decide which it is: product bug, test bug, test data, or environment.
3. Do not add fixed waits or weaken assertions to get a pass.
4. After JS changes, rule out a stale static file (hard refresh) first.

## Writing specs
Copy the structure of a nearby spec and reuse existing `cypress/support` commands. Use unique test data names, and clean up what the spec creates.

Report: specs run, pass/fail counts, cause of each failure, data left on ncdev1. Do not commit.
