---
name: nc-ticket-comment
description: Write a comment or reply for a NetCourier Jira ticket (NC-NNNN) or a Bugzilla bug (Bug NNNNN) - fixed, not a bug, works as designed, needs info, analysis or feasibility before development, or a reply to support, QA, the product team or a customer. Use when asked to "write a reply", "give reply for Bug ...", "write a ticket comment", "reply to this comment", or to shorten or simplify one. Not for code comments, commit messages or changelog entries.
---

# NetCourier ticket comment

Write a comment the user pastes into Jira or Bugzilla. Readers are QA, support, the product team and customers, not developers. Draft only: never post, edit tickets or send anything unless asked.

## 1. Gather the facts first
- Read the ticket text and the latest comments. If the ticket has already decided something (for example at a Product Team meeting), reply to that decision instead of repeating it.
- Base every claim on what was actually found or changed in this session, or on the code. Do not guess.
- Be honest about testing. Say what was tested (unit tests, Cypress, ncdev1, compared with the old screen) and what was not. Never say "tested" or "verified" when it wasn't.
- If a fact you need is missing (version, release, commit, which tenant), ask for it or leave a clear `<placeholder>`. Do not invent it.

## 2. Pick the type and its shape
Start with a bold one-line heading: `**Bug 15563: Fixed**` or `**NC-8347: Technical analysis**`.

| Type | Content |
|---|---|
| Fixed | Cause in one or two sentences, what changed, where it applies (screen, PDF, export, client portal, back office), which release, how to check it |
| Not a bug / Works as designed | Why, in plain words, with what the system or the old screen does. Say how to get the behaviour they want (for example a setting), if there is a way |
| Needs info | Exactly what is needed (steps, tenant, job number, screenshot, version), as a short numbered list |
| Analysis / feasibility | How it works today, the proposed approach, impact (database, screens, integrations), numbered questions to confirm, each with our recommended answer, and status (for example "on hold") |
| Reply to a person | `Hi <names>,` … `Kind regards,` `Habib`. Answer their question first |

## 3. House style
- **Short.** Keep it to a few lines where possible. The user nearly always asks for it shorter: write the short version first.
- **Plain words.** No class or method names, file paths, SQL, stack traces or internal jargon. Name the screen, the button or the field the reader sees. Keep technical names only when the reader must act on them (for example a template placeholder such as `genBarcode($job.jobCode)`, or a setting name).
- **Concrete examples** from the ticket (job number, HAWB, postcode, "9 destinations split 3/3/3/0") instead of abstract descriptions.
- **Correct earlier comments openly:** "not glare, as I said in Comment 43".
- **Name side effects** the reader must handle: templates to update, settings to change, a service that needs an upgrade, data that stays as it was.
- **Bold labels** (`**Cause:**`, `**Fix:**`, `**To verify:**`) and short bullets. No tables unless comparing several items. No emojis.
- **British English,** we/our for the team.

## 4. Output
- Give the comment ready to paste, between `---` lines, and nothing else around it except one line about anything left as a placeholder or not verified.
- If asked "in short", "in very short" or "in simple words", rewrite the whole comment from the start in that style. Do not only trim the end.
- For several bugs in a row ("next one"), give one comment per bug, each with its own heading.

## Examples

**Fixed, simple words**
```
**Bug 15563: Fixed**

The rate card sometimes left the last column empty. Destinations are now shared out evenly across the columns, so no column is blank. Services with only a few destinations show just the columns they need. This is fixed on screen and in the PDF.
```

**Not a bug**
```
**Bug 15564: Not a bug**

The CSV does include every service's rates. It has one row per destination and one column per service, the same layout as the sample CSV in the spec. The run in the video priced only one destination (E10), so the CSV had just one row.
```

**Reply to people**
```
Hi Sam, Alex,

**Scanning issue:** the email barcode image was drawn with uneven bar widths, which made scanning unreliable. This is fixed: the bars now have exact widths and scan consistently.

**`$job.jobCodeBarcode`:** removed as requested. Please use `genBarcode($job.jobCode)`.

The fix will be in the next 28.x patch.

Kind regards,
Habib
```
