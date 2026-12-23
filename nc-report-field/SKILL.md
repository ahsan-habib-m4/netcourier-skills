---
name: nc-report-field
description: Add a column or filter to the NetCourier Custom Job Report (back office JOBREPORT exporter and both client portal job reports) across all repos without breaking saved reports. Use for tickets like "add X to the custom job report".
---

# Add a Custom Job Report field

Reference changes: NC-8368 (column and filter) and NC-8451 (column only). Read them first: `git log --all --no-merges --grep=NC-8451 -p` in each repo.

## The rule that matters
Saved reports are merged by POSITION. New `JobReportHeader` values and new `getArguments()` entries go LAST. Never insert, reorder or remove. A new field must not change any existing report.

## Confirm first
Column, filter or both? Back office only, or portal too? What should blank, deleted and unknown values show?

## Changes, in dependency order
1. **netcourier-models**: `model/enums/JobReportHeader.java`, new value last, with its message code.
2. **netcourier-api**: `service/exporter/JobReportImpl.java`, value mapping; for a filter, also the argument and SQL.
3. **netcourier-online**: both `online/controller/JobReportController.java` and `online/portal/controller/JobReportController.java`.
4. **Labels** (`jobreport.col.<field>.label`):
   - netcourier-data and netcourier-online: `WEB-INF/messages/messages.properties`, `_de`, `_ar`
   - netcourier-exchange: `l10n/messages.properties`, `_de` (Latin-1, keep the encoding)
   - netcourier-cloud: `netcourier-flow-service` `messages.properties`
5. `ChangeLog.txt` in the repos that keep one, in the existing format.

## Performance
- Check whether the value is already in the row (back office selects `cs.*`) before adding SQL.
- Load lookup lists once per run, and only when the column is selected. Never query per row.
- Avoid new joins: the report SQL already has about 42 and is slow to plan.
- Apply a filter's SQL only when it has a value, and use bound or existing safe list handling.

## Verify
- Back office: table, CSV, TAB, TXT. Portal (old and new screens): picker, table, CSV, PDF.
- Values and filter counts match the database.
- Existing saved reports open and run unchanged.
- Blank, deleted and unknown values.
- HTML in values must be escaped in the portal table.
- Hard refresh after JS changes. The portal CSV replaces commas with spaces; this is existing behaviour.

Leave everything uncommitted on the current branch. No explanatory code comments. Report changed files per repo, tests run, and the merge order (models first).
